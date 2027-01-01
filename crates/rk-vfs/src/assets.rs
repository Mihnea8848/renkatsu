// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Runtime access to bundles through the index: open by virtual path, find
//! assets by name, follow references between objects and bundles.

use crate::index::{norm, BundleLoc, Index};
use anyhow::{anyhow, Context, Result};
use parking_lot::Mutex;
use rk_unityfs::objects::{AudioClip, Mesh, Texture2D};
use rk_unityfs::objects::{ShaderPass, ShaderProp};
use rk_unityfs::{class, Bundle, ObjectInfo, PPtr, SerializedFile, UObject, UValue};
use std::any::Any;
use std::collections::{HashMap, HashSet};
use std::io::Read;
use std::sync::{Arc, OnceLock, Weak};

pub struct AssetFile {
    pub cab: String,
    pub vpath: String,
    pub sf: SerializedFile,
    /// The same when the bundle is closed and opened again, and never that
    /// of another file.
    id: usize,
    container: Arc<Bundle>,
    /// Where the bundle is, for the files stored beside it.
    loc: BundleLoc,
}

pub struct LoadedBundle {
    pub vpath: String,
    pub mod_idx: Option<u32>,
    pub files: Vec<Arc<AssetFile>>,
    /// Lowercase asset name (file stem of the container path) to objects.
    names: HashMap<String, Vec<(usize, i64)>>,
    /// The text assets by their own lowercase name, worked out when one is
    /// first asked for.
    texts: OnceLock<HashMap<String, Vec<(usize, i64)>>>,
}

impl LoadedBundle {
    /// The text assets of a name, in the order the bundle has them.
    pub fn texts(&self, name: &str) -> Vec<String> {
        let texts = self.texts.get_or_init(|| {
            let mut out: HashMap<String, Vec<(usize, i64)>> = HashMap::new();
            for (at, f) in self.files.iter().enumerate() {
                for info in f.sf.objects_of(class::TEXT_ASSET) {
                    if let Some(name) = f.sf.name(info) {
                        out.entry(name.to_ascii_lowercase())
                            .or_default()
                            .push((at, info.path_id));
                    }
                }
            }
            out
        });
        let found = texts.get(&name.to_ascii_lowercase()).into_iter().flatten();
        found
            .filter_map(|&(at, id)| {
                let sf = &self.files[at].sf;
                let text: UObject = sf.read(sf.object(id)?).ok()?;
                text.str("m_Script").map(str::to_owned)
            })
            .collect()
    }
}

/// A decoded-on-demand object inside a loaded file.
#[derive(Clone)]
pub struct ObjRef {
    pub file: Arc<AssetFile>,
    pub info: ObjectInfo,
}

impl ObjRef {
    pub fn class_id(&self) -> i32 {
        self.info.class_id
    }
    pub fn read(&self) -> Result<UObject> {
        Ok(self.file.sf.read(&self.info)?)
    }
    pub fn name(&self) -> String {
        self.file.sf.name(&self.info).unwrap_or_default()
    }
    /// Identity usable as a cache key.
    pub fn key(&self) -> (usize, i64) {
        (self.file.id, self.info.path_id)
    }
}

/// Virtual path plus the mod it comes from (`None` for the game).
type BundleKey = (String, Option<u32>);

/// How much of the bundles nobody uses any more stays in memory, for the
/// next character that wants them.
const IDLE: usize = 512 << 20;

/// The bundles that are open, with their bytes in memory and when each was
/// last asked for.
#[derive(Default)]
struct Loaded {
    bundles: HashMap<BundleKey, (Arc<LoadedBundle>, usize, u64)>,
    asked: u64,
    /// Every bundle opened so far, the closed ones too: its number, and what
    /// whoever opens it holds, so that two threads open it once.
    known: HashMap<BundleKey, (usize, Arc<Mutex<()>>)>,
}

impl Loaded {
    fn get(&mut self, key: &BundleKey) -> Option<Arc<LoadedBundle>> {
        self.asked += 1;
        let (bundle, _, last) = self.bundles.get_mut(key)?;
        *last = self.asked;
        Some(bundle.clone())
    }

    fn number(&mut self, key: &BundleKey) -> (usize, Arc<Mutex<()>>) {
        let next = self.known.len();
        self.known
            .entry(key.clone())
            .or_insert_with(|| (next, Default::default()))
            .clone()
    }

    fn insert(&mut self, key: BundleKey, bundle: Arc<LoadedBundle>) {
        let packed = bundle.files.first().map_or(0, |f| f.container.held());
        let held = packed + bundle.files.iter().map(|f| f.sf.held()).sum::<usize>();
        self.asked += 1;
        self.bundles.insert(key, (bundle, held, self.asked));
    }

    /// Lets go of the bundles asked for longest ago until those that are
    /// idle hold no more than `keep` bytes, and returns them.
    fn trim(&mut self, keep: usize, idle: impl Fn(&Arc<LoadedBundle>) -> bool) -> Vec<Arc<LoadedBundle>> {
        let mut resting: Vec<(u64, usize, BundleKey)> = self
            .bundles
            .iter()
            .filter(|(_, (bundle, held, _))| *held > 0 && idle(bundle))
            .map(|(key, (_, held, last))| (*last, *held, key.clone()))
            .collect();
        resting.sort_unstable();
        let mut held: usize = resting.iter().map(|(_, held, _)| held).sum();
        let mut gone = Vec::new();
        for (_, size, key) in resting {
            if held <= keep {
                break;
            }
            held -= size;
            gone.extend(self.bundles.remove(&key).map(|(bundle, ..)| bundle));
        }
        gone
    }
}

pub struct Assets {
    pub index: Arc<Index>,
    loaded: Mutex<Loaded>,
    by_cab: Mutex<HashMap<String, Arc<AssetFile>>>,
    /// Where each file opened so far is, by its lowercase CAB name. The
    /// index only has those of the game.
    places: Mutex<HashMap<String, (String, BundleLoc)>>,
    /// The shaders' names read so far. A shader is parsed whole to read its
    /// name, and a map asks for one with every object.
    shader_names: Mutex<HashMap<(String, i64), Option<String>>>,
    /// What characters made of an object and still use, for the others.
    shared: Mutex<HashMap<(usize, i64), Weak<dyn Any + Send + Sync>>>,
    /// MaterialEditor shaders looked up so far, by name.
    me_shaders: Mutex<HashMap<String, Option<MeShaderInfo>>>,
    /// Shaders in MaterialEditor's own embedded bundles, read once.
    me_builtin: std::sync::OnceLock<HashMap<String, ShaderParts>>,
    /// Bodies offered to the Uncensor Selector plugin, read on first use.
    uncensors: std::sync::OnceLock<crate::uncensor::Uncensors>,
}

/// Passes and declared properties of a shader.
type ShaderParts = (Vec<ShaderPass>, Vec<ShaderProp>);

/// A shader MaterialEditor can switch a material to.
#[derive(Debug, Clone)]
pub struct MeShaderInfo {
    pub passes: Vec<ShaderPass>,
    /// The properties the shader declares, with their default values.
    pub props: Vec<ShaderProp>,
    /// Queue MaterialEditor forces on the material, from the shader's XML entry.
    pub queue: Option<i32>,
    /// Defaults from the XML entry: name, type and value, as written.
    pub defaults: Vec<(String, String, String)>,
}

/// Where a source of a bundle path stands when an asset is looked for:
/// the mod the request comes from, then the other zipmods, then the game.
/// Sideloader answers a load from a bundle path with a zipmod's bundle at
/// that path when it holds the asset, also when the path is one of the
/// game's own (`RedirectHook`, `BundleManager.TryGetObjectFromName`), so a
/// zipmod that ships `chara/mm_base.unity3d` replaces the materials in it.
fn source_rank(source_mod: Option<u32>, prefer_mod: Option<u32>) -> u8 {
    match source_mod {
        Some(_) if source_mod == prefer_mod => 0,
        Some(_) => 1,
        None => 2,
    }
}

/// Unity bundles stored inside a file, found by their signature. The size
/// in each header bounds the bundle.
fn embedded_bundles(bytes: &[u8]) -> Vec<Bundle> {
    const SIG: &[u8] = b"UnityFS\0";
    let mut out = Vec::new();
    let mut at = 0;
    while let Some(off) = bytes[at..].windows(SIG.len()).position(|w| w == SIG) {
        let start = at + off;
        at = start + SIG.len();
        // Signature, format version (4 bytes), two version strings, then the size.
        let mut p = at + 4;
        for _ in 0..2 {
            match bytes.get(p..).and_then(|r| r.iter().position(|&b| b == 0)) {
                Some(n) => p += n + 1,
                None => return out,
            }
        }
        let Some(size) = bytes
            .get(p..p + 8)
            .map(|b| u64::from_be_bytes(b.try_into().unwrap()) as usize)
        else {
            return out;
        };
        let Some(slice) = bytes.get(start..start.saturating_add(size)) else {
            continue;
        };
        if let Ok(b) = Bundle::from_bytes(slice.to_vec()) {
            out.push(b);
            at = start + size;
        }
    }
    out
}

/// Serialized files of a bundle that parse.
fn files_of(bundle: &Bundle) -> Vec<SerializedFile> {
    bundle
        .nodes
        .iter()
        .filter(|n| n.is_serialized())
        .filter_map(|n| SerializedFile::parse(bundle.read_node(n).ok()?).ok())
        .collect()
}

/// Every shader in some files, by its Unity name.
fn shaders_in<'a>(files: impl IntoIterator<Item = &'a SerializedFile>) -> HashMap<String, ShaderParts> {
    let mut out = HashMap::new();
    for sf in files {
        for info in sf.objects_of(class::SHADER) {
            let Ok(v) = sf.read_until(info, "m_ParsedForm") else {
                continue;
            };
            if let Some(name) = rk_unityfs::objects::shader_name(&v) {
                out.entry(name).or_insert_with(|| shader_parts(&v));
            }
        }
    }
    out
}

fn shader_parts(v: &UObject) -> ShaderParts {
    (
        rk_unityfs::objects::shader_passes(v),
        rk_unityfs::objects::shader_props(v),
    )
}

fn stem(path: &str) -> String {
    let file = path.rsplit('/').next().unwrap_or(path);
    file.rsplit_once('.').map(|(s, _)| s).unwrap_or(file).to_lowercase()
}

impl Assets {
    pub fn new(index: Arc<Index>) -> Self {
        Self {
            index,
            loaded: Default::default(),
            by_cab: Default::default(),
            places: Default::default(),
            shader_names: Default::default(),
            shared: Default::default(),
            me_shaders: Default::default(),
            me_builtin: Default::default(),
            uncensors: Default::default(),
        }
    }

    fn open(&self, vpath: &str, loc: &BundleLoc) -> Result<Arc<LoadedBundle>> {
        let key = (vpath.to_string(), loc.mod_idx);
        if let Some(b) = self.loaded.lock().get(&key) {
            return Ok(b);
        }
        let (id, opening) = self.loaded.lock().number(&key);
        let _opening = opening.lock();
        if let Some(b) = self.loaded.lock().get(&key) {
            return Ok(b);
        }
        let bundle = match loc.mod_idx {
            None => {
                let root = self
                    .index
                    .roots
                    .get(loc.root as usize)
                    .ok_or_else(|| anyhow!("{vpath} is in a folder that is not indexed"))?;
                Bundle::open(root.join(&loc.path))?
            }
            Some(m) => {
                let zip_path = self.index.game_dir.join(&self.index.mods[m as usize].path);
                let mut zip = zip::ZipArchive::new(std::fs::File::open(&zip_path)?)?;
                let mut entry = zip.by_name(&loc.path)?;
                let mut bytes = Vec::with_capacity(entry.size() as usize);
                entry.read_to_end(&mut bytes)?;
                Bundle::from_bytes(bytes)?
            }
        };
        let bundle = Arc::new(bundle);
        let mut files = Vec::new();
        for n in bundle.nodes.iter().filter(|n| n.is_serialized()) {
            let sf = SerializedFile::open(&bundle, n)?;
            files.push(Arc::new(AssetFile {
                cab: n.path.to_lowercase(),
                vpath: vpath.to_string(),
                sf,
                id: (id << 16) + files.len(),
                container: bundle.clone(),
                loc: loc.clone(),
            }));
        }
        let mut names: HashMap<String, Vec<(usize, i64)>> = HashMap::new();
        for (fi, f) in files.iter().enumerate() {
            for o in f.sf.objects_of(class::ASSET_BUNDLE) {
                let Ok(ab) = f.sf.read(o) else { continue };
                for e in ab.array("m_Container").unwrap_or_default() {
                    let (Some(path), Some(p)) = (
                        e.get("first").and_then(UValue::as_str),
                        e.get("second").and_then(|s| s.get("asset")).and_then(UValue::as_pptr),
                    ) else {
                        continue;
                    };
                    if p.file_id == 0 {
                        names.entry(stem(path)).or_default().push((fi, p.path_id));
                    }
                }
            }
        }
        let lb = Arc::new(LoadedBundle {
            vpath: vpath.to_string(),
            mod_idx: loc.mod_idx,
            files,
            names,
            texts: OnceLock::new(),
        });
        let mut places = self.places.lock();
        for f in &lb.files {
            places
                .entry(f.cab.clone())
                .or_insert_with(|| (vpath.to_string(), loc.clone()));
        }
        drop(places);
        let mut cabs = self.by_cab.lock();
        for f in &lb.files {
            cabs.entry(f.cab.clone()).or_insert_with(|| f.clone());
        }
        let mut loaded = self.loaded.lock();
        loaded.insert(key, lb.clone());
        // Characters that still use something of a file find it there.
        let used: HashSet<usize> = {
            let shared = self.shared.lock();
            let alive = shared.iter().filter(|(_, made)| made.strong_count() > 0);
            alive.map(|((file, _), _)| *file).collect()
        };
        // Held here and in `by_cab` alone.
        let idle = |b: &Arc<LoadedBundle>| {
            let free = |f: &Arc<AssetFile>| Arc::strong_count(f) <= 2 && !used.contains(&f.id);
            Arc::strong_count(b) == 1 && b.files.iter().all(free)
        };
        let gone = loaded.trim(IDLE, idle);
        if !gone.is_empty() {
            cabs.retain(|_, f| !gone.iter().any(|b| b.files.iter().any(|g| Arc::ptr_eq(f, g))));
        }
        Ok(lb)
    }

    /// Drops every loaded bundle. Zipmod bundles are held in memory, so
    /// long runs over many characters call this between them.
    pub fn clear(&self) {
        self.loaded.lock().bundles.clear();
        self.by_cab.lock().clear();
    }

    /// All sources of a virtual bundle path, zipmods first. A bundle that
    /// fails to open is skipped.
    pub fn bundles(&self, vpath: &str) -> Vec<Arc<LoadedBundle>> {
        let vpath = norm(vpath);
        let Some(locs) = self.index.bundles.get(&vpath) else {
            return Vec::new();
        };
        locs.iter().filter_map(|l| self.open(&vpath, l).ok()).collect()
    }

    /// Sources of `vpath` in the order an asset is looked for in them; see
    /// `source_rank`.
    fn sources(&self, vpath: &str, prefer_mod: Option<u32>) -> Vec<Arc<LoadedBundle>> {
        let mut all = self.bundles(vpath);
        all.sort_by_key(|b| source_rank(b.mod_idx, prefer_mod));
        all
    }

    /// Finds an asset by name, as the game's `LoadAsset(bundle, name)` does.
    /// `prefer_mod` is the mod the request comes from, searched first.
    pub fn find(&self, vpath: &str, name: &str, class_id: Option<i32>, prefer_mod: Option<u32>) -> Option<ObjRef> {
        let want = stem(name);
        let sources = self.sources(vpath, prefer_mod);
        for b in &sources {
            if let Some(hits) = b.names.get(&want) {
                for &(fi, id) in hits {
                    let f = &b.files[fi];
                    if let Some(info) = f.sf.object(id) {
                        if class_id.is_none_or(|c| c == info.class_id) {
                            return Some(ObjRef {
                                file: f.clone(),
                                info: *info,
                            });
                        }
                    }
                }
            }
        }
        // Not a named asset: fall back to scanning object names.
        let class_id = class_id?;
        for b in &sources {
            for f in &b.files {
                for info in f.sf.objects_of(class_id) {
                    if f.sf.name(info).is_some_and(|n| n.eq_ignore_ascii_case(name)) {
                        return Some(ObjRef {
                            file: f.clone(),
                            info: *info,
                        });
                    }
                }
            }
        }
        None
    }

    /// Follows a reference from an object in `from`.
    pub fn deref(&self, from: &Arc<AssetFile>, p: PPtr) -> Option<ObjRef> {
        if p.is_null() {
            return None;
        }
        let file = if p.file_id == 0 {
            from.clone()
        } else {
            let ext = from.sf.externals.get(p.file_id as usize - 1)?;
            let cab = ext.file_name().to_lowercase();
            let known = self.by_cab.lock().get(&cab).cloned();
            match known {
                Some(f) => f,
                None => {
                    let place = self.places.lock().get(&cab).cloned();
                    let opened = match place {
                        Some((vpath, loc)) => vec![self.open(&vpath, &loc).ok()?],
                        None => self.bundles(self.index.cabs.get(&cab)?),
                    };
                    let found = self.by_cab.lock().get(&cab).cloned();
                    found.or_else(|| opened.iter().flat_map(|b| &b.files).find(|f| f.cab == cab).cloned())?
                }
            }
        };
        let info = *file.sf.object(p.path_id)?;
        Some(ObjRef { file, info })
    }

    /// Reads a mesh, its vertices from the file beside it where they lie
    /// there.
    pub fn mesh(&self, obj: &ObjRef) -> Result<Mesh> {
        let mesh = obj.read()?;
        let Some(s) = Mesh::stream(&mesh) else {
            return Ok(Mesh::read(&mesh)?);
        };
        let container = &obj.file.container;
        let node = container
            .node(s.file_name())
            .ok_or_else(|| anyhow!("mesh stream {} not in bundle", s.path))?;
        let vertices = container.read_range(node.offset + s.offset, s.size)?;
        Ok(Mesh::read_streamed(&mesh, Some(&vertices))?)
    }

    /// What `make` makes of an object, made once for everyone who uses it at
    /// the same time.
    pub fn shared<T: Any + Send + Sync>(&self, obj: &ObjRef, make: impl FnOnce() -> Result<T>) -> Result<Arc<T>> {
        let find =
            |shared: &HashMap<_, Weak<dyn Any + Send + Sync>>| shared.get(&obj.key())?.upgrade()?.downcast().ok();
        if let Some(found) = find(&self.shared.lock()) {
            return Ok(found);
        }
        let made = Arc::new(make()?);
        let mut shared = self.shared.lock();
        if let Some(found) = find(&shared) {
            return Ok(found);
        }
        shared.retain(|_, made| made.strong_count() > 0);
        let any: Arc<dyn Any + Send + Sync> = made.clone();
        shared.insert(obj.key(), Arc::downgrade(&any));
        Ok(made)
    }

    /// Reads a Texture2D and its pixel data as stored, every mip level
    /// after the other, without decoding it.
    pub fn texture_raw(&self, obj: &ObjRef) -> Result<(Texture2D, Vec<u8>)> {
        let mut tex = Texture2D::read(&obj.read()?)?;
        let raw = match &tex.stream {
            None => std::mem::take(&mut tex.data),
            Some(s) => {
                let node = obj
                    .file
                    .container
                    .node(s.file_name())
                    .ok_or_else(|| anyhow!("texture {}: stream {} not in bundle", tex.name, s.path))?;
                obj.file.container.read_range(node.offset + s.offset, s.size)?
            }
        };
        Ok((tex, raw))
    }

    /// Reads an AudioClip and its sample data as stored: an FSB5 bank, or
    /// the Ogg stream a few mods put there. The data is in a node of the
    /// same bundle (`archive:/CAB-…/CAB-….resource`, as voices are) or in
    /// the `.resource` file beside the bundle (`../abdata/….resource`, as
    /// effects and music are).
    pub fn audio_bytes(&self, obj: &ObjRef) -> Result<(AudioClip, Vec<u8>)> {
        let clip = AudioClip::read(&obj.read()?)?;
        let r = clip
            .resource
            .as_ref()
            .ok_or_else(|| anyhow!("audio clip {} holds no samples", clip.name))?;
        let bytes = if r.path.starts_with("archive:") {
            let node = obj
                .file
                .container
                .node(r.file_name())
                .ok_or_else(|| anyhow!("audio clip {}: {} not in bundle", clip.name, r.path))?;
            obj.file.container.read_range(node.offset + r.offset, r.size)?
        } else {
            self.beside(&obj.file, &r.path, r.offset, r.size)
                .with_context(|| format!("audio clip {}", clip.name))?
        };
        Ok((clip, bytes))
    }

    /// Bytes of a file stored beside a bundle, such as its `.resource`:
    /// by the path below `abdata` the object names, else by its file name
    /// in the bundle's own folder.
    fn beside(&self, file: &AssetFile, source: &str, offset: u64, size: u64) -> Result<Vec<u8>> {
        use std::io::{Seek, SeekFrom};
        let source = source.replace('\\', "/");
        let below = source
            .to_lowercase()
            .find("abdata/")
            .map(|i| source[i + "abdata/".len()..].to_owned());
        let name = source.rsplit('/').next().unwrap_or(&source);
        let swap_name = |path: &str| match path.rsplit_once('/') {
            Some((dir, _)) => format!("{dir}/{name}"),
            None => name.to_owned(),
        };
        let loc = &file.loc;
        let mut bytes = vec![0u8; size as usize];
        match loc.mod_idx {
            None => {
                let root = self
                    .index
                    .roots
                    .get(loc.root as usize)
                    .ok_or_else(|| anyhow!("{} is in a folder that is not indexed", file.vpath))?;
                let path = below
                    .map(|b| root.join(b))
                    .filter(|p| p.is_file())
                    .unwrap_or_else(|| root.join(swap_name(&loc.path)));
                let mut f = std::fs::File::open(&path).with_context(|| format!("opening {}", path.display()))?;
                f.seek(SeekFrom::Start(offset))?;
                f.read_exact(&mut bytes)
                    .with_context(|| format!("reading {}", path.display()))?;
            }
            Some(m) => {
                let zip_path = self.index.game_dir.join(&self.index.mods[m as usize].path);
                let mut zip = zip::ZipArchive::new(std::fs::File::open(&zip_path)?)?;
                // The entry the object names, under the folder the bundle's
                // virtual path starts in, else beside the bundle.
                let by_vpath = below.and_then(|b| {
                    let at = loc.path.to_lowercase().rfind(&file.vpath)?;
                    Some(format!("{}{b}", &loc.path[..at]))
                });
                let entry_name = by_vpath
                    .filter(|n| zip.index_for_name(n).is_some())
                    .unwrap_or_else(|| swap_name(&loc.path));
                let mut entry = zip.by_name(&entry_name)?;
                std::io::copy(&mut (&mut entry).take(offset), &mut std::io::sink())?;
                entry.read_exact(&mut bytes)?;
            }
        }
        Ok(bytes)
    }

    /// Reads a Texture2D and decodes it to RGBA8 (rows bottom-up).
    pub fn texture(&self, obj: &ObjRef) -> Result<(Texture2D, Vec<u8>)> {
        let (tex, raw) = self.texture_raw(obj)?;
        let pixels = tex.decode_rgba8(&raw)?;
        Ok((tex, pixels))
    }

    /// The size in bytes of the file `bundle_file` gives, without reading
    /// it.
    pub fn bundle_size(&self, vpath: &str) -> Option<u64> {
        let locs = self.index.bundles.get(&norm(vpath))?;
        let loc = locs.iter().find(|l| l.mod_idx.is_none()).or_else(|| locs.first())?;
        match loc.mod_idx {
            None => {
                let root = self.index.roots.get(loc.root as usize)?;
                Some(root.join(&loc.path).metadata().ok()?.len())
            }
            Some(m) => {
                let zip_path = self.index.game_dir.join(&self.index.mods.get(m as usize)?.path);
                let mut zip = zip::ZipArchive::new(std::fs::File::open(&zip_path).ok()?).ok()?;
                let entry = zip.by_name(&loc.path).ok()?;
                Some(entry.size())
            }
        }
    }

    /// The file of the bundle at `vpath` as it is stored, to copy it: the
    /// copy in the game or a package before a zipmod's, as maps are read.
    /// Gives a reader and the size in bytes.
    pub fn bundle_file(&self, vpath: &str) -> Result<(Box<dyn Read + Send>, u64)> {
        let vpath = norm(vpath);
        let locs = self
            .index
            .bundles
            .get(&vpath)
            .ok_or_else(|| anyhow!("no bundle {vpath}"))?;
        let loc = locs
            .iter()
            .find(|l| l.mod_idx.is_none())
            .or_else(|| locs.first())
            .ok_or_else(|| anyhow!("no bundle {vpath}"))?;
        match loc.mod_idx {
            None => {
                let root = self
                    .index
                    .roots
                    .get(loc.root as usize)
                    .ok_or_else(|| anyhow!("{vpath} is in a folder that is not indexed"))?;
                let path = root.join(&loc.path);
                let file = std::fs::File::open(&path).with_context(|| format!("opening {}", path.display()))?;
                let size = file.metadata()?.len();
                Ok((Box::new(file), size))
            }
            Some(m) => {
                let zip_path = self.index.game_dir.join(&self.index.mods[m as usize].path);
                let mut zip = zip::ZipArchive::new(std::fs::File::open(&zip_path)?)?;
                let mut entry = zip.by_name(&loc.path)?;
                let mut bytes = Vec::with_capacity(entry.size() as usize);
                entry.read_to_end(&mut bytes)?;
                let size = bytes.len() as u64;
                Ok((Box::new(std::io::Cursor::new(bytes)), size))
            }
        }
    }

    /// Name of the shader a material uses, following the reference.
    pub fn shader_name(&self, from: &Arc<AssetFile>, shader: PPtr) -> Option<String> {
        let obj = self.deref(from, shader)?;
        let key = (obj.file.cab.clone(), obj.info.path_id);
        if let Some(name) = self.shader_names.lock().get(&key) {
            return name.clone();
        }
        let read = obj.file.sf.read_until(&obj.info, "m_ParsedForm").ok();
        let name = read.and_then(|v| rk_unityfs::objects::shader_name(&v));
        self.shader_names.lock().insert(key, name.clone());
        name
    }

    /// Bytes of a loose PNG a zipmod ships in place of a bundle texture.
    /// Sideloader looks for these before it looks in any bundle.
    pub fn png(&self, vpath: &str, name: &str) -> Option<Vec<u8>> {
        let loc = self.index.pngs.get(&crate::index::png_key(vpath, name))?;
        let zip_path = self.index.game_dir.join(&self.index.mods[loc.mod_idx? as usize].path);
        let mut zip = zip::ZipArchive::new(std::fs::File::open(zip_path).ok()?).ok()?;
        let mut entry = zip.by_name(&loc.path).ok()?;
        let mut bytes = Vec::with_capacity(entry.size() as usize);
        entry.read_to_end(&mut bytes).ok()?;
        Some(bytes)
    }

    /// Name, passes and declared properties of the shader a material uses.
    pub fn shader_info(
        &self,
        from: &Arc<AssetFile>,
        shader: PPtr,
    ) -> Option<(String, Vec<ShaderPass>, Vec<ShaderProp>)> {
        let obj = self.deref(from, shader)?;
        let v = obj.file.sf.read_until(&obj.info, "m_ParsedForm").ok()?;
        let name = rk_unityfs::objects::shader_name(&v)?;
        let (passes, props) = shader_parts(&v);
        Some((name, passes, props))
    }

    /// The shader MaterialEditor uses for `name`: one a zipmod offers, or
    /// one of the game shaders MaterialEditor carries in its own file.
    pub fn me_shader(&self, name: &str) -> Option<MeShaderInfo> {
        if let Some(hit) = self.me_shaders.lock().get(name) {
            return hit.clone();
        }
        let found = match self.index.me_shaders.get(name) {
            Some(entry) => {
                let obj = entry
                    .asset
                    .as_deref()
                    .and_then(|a| self.find(&entry.bundle, a, Some(class::SHADER), entry.mod_idx));
                let parts = match obj {
                    Some(obj) => obj
                        .file
                        .sf
                        .read_until(&obj.info, "m_ParsedForm")
                        .ok()
                        .map(|v| shader_parts(&v)),
                    // Without an asset name it is loaded by its shader name.
                    None => self
                        .sources(&entry.bundle, entry.mod_idx)
                        .first()
                        .and_then(|b| shaders_in(b.files.iter().map(|f| &f.sf)).remove(name)),
                };
                parts.map(|(passes, props)| MeShaderInfo {
                    passes,
                    props,
                    queue: entry.queue,
                    defaults: entry.defaults.clone(),
                })
            }
            None => self.me_builtin().get(name).map(|(passes, props)| MeShaderInfo {
                passes: passes.clone(),
                props: props.clone(),
                queue: None,
                defaults: Vec::new(),
            }),
        };
        self.me_shaders.lock().insert(name.to_string(), found.clone());
        found
    }

    fn me_builtin(&self) -> &HashMap<String, ShaderParts> {
        self.me_builtin.get_or_init(|| {
            let Some(dll) = find_file(
                &self.index.game_dir.join("BepInEx").join("plugins"),
                "KK_MaterialEditor.dll",
            ) else {
                return HashMap::new();
            };
            let Ok(bytes) = std::fs::read(dll) else {
                return HashMap::new();
            };
            let mut out = HashMap::new();
            for b in embedded_bundles(&bytes) {
                for (k, v) in shaders_in(&files_of(&b)) {
                    out.entry(k).or_insert(v);
                }
            }
            out
        })
    }

    /// The bodies zipmods offer to the Uncensor Selector plugin.
    pub fn uncensors(&self) -> &crate::uncensor::Uncensors {
        self.uncensors
            .get_or_init(|| crate::uncensor::Uncensors::load(&self.index))
    }

    pub fn mod_guid(&self, mod_idx: Option<u32>) -> Option<&str> {
        mod_idx.map(|m| self.index.mods[m as usize].guid.as_str())
    }
}

/// First file with this name under `dir`, searched depth first.
fn find_file(dir: &std::path::Path, name: &str) -> Option<std::path::PathBuf> {
    let mut entries: Vec<_> = std::fs::read_dir(dir).ok()?.filter_map(|e| e.ok()).collect();
    entries.sort_by_key(|e| e.file_name());
    for e in &entries {
        if e.file_name().to_string_lossy().eq_ignore_ascii_case(name) {
            return Some(e.path());
        }
    }
    entries
        .iter()
        .filter(|e| e.file_type().is_ok_and(|t| t.is_dir()))
        .find_map(|e| find_file(&e.path(), name))
}

/// Convenience bundle of everything needed to load content.
pub struct Game {
    pub assets: Assets,
    pub items: crate::items::ItemDb,
}

impl Game {
    pub fn open(cfg: &rk_core::Config) -> Result<Self> {
        Self::open_with(cfg, &[])
    }

    /// As [`Game::open`], with the zipmods of `extra` folders searched
    /// together with the game's own.
    pub fn open_with(cfg: &rk_core::Config, extra: &[std::path::PathBuf]) -> Result<Self> {
        Self::open_sources(&crate::index::Sources {
            game: Some(cfg.clone()),
            builtin: rk_core::builtin_koikatsu(),
            packages: Vec::new(),
            mods: extra.to_vec(),
        })
    }

    /// Opens what this user has: the Koikatsu folder when one is chosen,
    /// the built-in content, the installed packages, and the zipmods of
    /// `extra` folders. Works without the game.
    pub fn open_user(extra: &[std::path::PathBuf]) -> Result<Self> {
        Self::open_sources(&crate::index::Sources::detect(extra))
    }

    /// Content made of a few loose bundles alone, each under the virtual
    /// path it had in the game (see `Index::of_bundles`).
    pub fn of_bundles(bundles: &[(String, std::path::PathBuf)]) -> Self {
        let index = Arc::new(Index::of_bundles(bundles));
        let items = crate::items::ItemDb::build(&index);
        Self {
            assets: Assets::new(index),
            items,
        }
    }

    /// The same with mod archives behind the bundles (see
    /// `Index::add_archives`).
    pub fn of_bundles_and_mods(bundles: &[(String, std::path::PathBuf)], mods: &[std::path::PathBuf]) -> Self {
        let mut index = Index::of_bundles(bundles);
        index.add_archives(mods);
        let index = Arc::new(index);
        let items = crate::items::ItemDb::build(&index);
        Self {
            assets: Assets::new(index),
            items,
        }
    }

    /// Opens the game, the packages and the folders of mods that
    /// `sources` names.
    pub fn open_sources(sources: &crate::index::Sources) -> Result<Self> {
        let index = Arc::new(Index::load_sources(sources).context("building content index")?);
        let items = crate::items::ItemDb::build(&index);
        Ok(Self {
            assets: Assets::new(index),
            items,
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn idle_bundles_go_oldest_first_and_used_ones_stay() {
        let mut loaded = Loaded::default();
        for (name, held) in [("a", 40), ("b", 30), ("c", 20), ("used", 500), ("on disk", 0)] {
            let bundle = LoadedBundle {
                vpath: name.to_owned(),
                mod_idx: None,
                files: Vec::new(),
                names: HashMap::new(),
                texts: OnceLock::new(),
            };
            loaded.asked += 1;
            let last = loaded.asked;
            let entry = (Arc::new(bundle), held, last);
            loaded.bundles.insert((name.to_owned(), None), entry);
        }
        // Asked for again, so the last to go.
        assert!(loaded.get(&("a".to_owned(), None)).is_some());
        let gone = loaded.trim(60, |b| b.vpath != "used");
        assert_eq!(gone.iter().map(|b| b.vpath.as_str()).collect::<Vec<_>>(), ["b"]);
        assert!(loaded.trim(60, |b| b.vpath != "used").is_empty());
        assert_eq!(loaded.bundles.len(), 4);
    }

    #[test]
    fn a_bundle_has_the_same_number_when_it_is_opened_again() {
        let mut loaded = Loaded::default();
        let key = |name: &str| (name.to_owned(), None);
        let a = loaded.number(&key("a")).0;
        assert_ne!(loaded.number(&key("b")).0, a);
        loaded.bundles.clear();
        assert_eq!(loaded.number(&key("a")).0, a);
    }

    #[test]
    fn zipmods_come_before_the_game() {
        // A request from the game still finds a zipmod's bundle first.
        let mut order = [None, Some(4), Some(2)];
        order.sort_by_key(|m| source_rank(*m, None));
        assert_eq!(order, [Some(4), Some(2), None]);
        // A request from a mod looks in that mod first, the game last.
        let mut order = [None, Some(4), Some(2)];
        order.sort_by_key(|m| source_rank(*m, Some(2)));
        assert_eq!(order, [Some(2), Some(4), None]);
    }
}
