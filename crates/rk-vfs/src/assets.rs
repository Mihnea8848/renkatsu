// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Runtime access to bundles through the index: open by virtual path, find
//! assets by name, follow references between objects and bundles.

use crate::index::{norm, BundleLoc, Index};
use anyhow::{anyhow, Context, Result};
use parking_lot::Mutex;
use rk_unityfs::objects::{AudioClip, Texture2D};
use rk_unityfs::objects::{ShaderPass, ShaderProp};
use rk_unityfs::{class, Bundle, ObjectInfo, PPtr, SerializedFile, UObject, UValue};
use std::collections::HashMap;
use std::io::Read;
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::Arc;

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
    /// The memory it takes, in bytes.
    size: usize,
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

/// How much of the bundles stays open for the next one who asks, in bytes.
const KEPT: usize = 1 << 30;

/// Whoever opens the bundle holds the lock, so that two threads who want
/// the same one open it once.
type Slot = Arc<Mutex<Option<Arc<LoadedBundle>>>>;

struct Entry {
    slot: Slot,
    id: usize,
    /// When it was last asked for, counted in requests.
    used: u64,
}

/// Every bundle asked for so far. A closed one keeps its entry.
#[derive(Default)]
struct Opened {
    bundles: HashMap<BundleKey, Entry>,
    clock: u64,
}

impl Opened {
    fn slot(&mut self, key: BundleKey) -> (Slot, usize) {
        static NEXT: AtomicUsize = AtomicUsize::new(0);
        self.clock += 1;
        let entry = self.bundles.entry(key).or_insert_with(|| Entry {
            slot: Slot::default(),
            id: NEXT.fetch_add(1, Ordering::Relaxed),
            used: 0,
        });
        entry.used = self.clock;
        (entry.slot.clone(), entry.id)
    }

    fn close_all(&self) {
        for entry in self.bundles.values() {
            *entry.slot.lock() = None;
        }
    }

    /// Closes those not asked for the longest, down to `kept` bytes, but
    /// never the last one.
    fn close(&self, kept: usize) {
        let mut open: Vec<_> = self
            .bundles
            .values()
            .filter_map(|e| Some((e.used, e.slot.try_lock().filter(|b| b.is_some())?)))
            .collect();
        open.sort_unstable_by_key(|(used, _)| std::cmp::Reverse(*used));
        let mut sum = 0;
        for (i, (_, bundle)) in open.iter_mut().enumerate() {
            sum += bundle.as_ref().map_or(0, |b| b.size);
            if i > 0 && sum > kept {
                **bundle = None;
            }
        }
    }
}

pub struct Assets {
    pub index: Arc<Index>,
    loaded: Mutex<Opened>,
    /// Where each file opened so far is, by its lowercase CAB name. The
    /// index only has those of the game.
    by_cab: Mutex<HashMap<String, (String, BundleLoc)>>,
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
            me_shaders: Default::default(),
            me_builtin: Default::default(),
            uncensors: Default::default(),
        }
    }

    fn open(&self, vpath: &str, loc: &BundleLoc) -> Result<Arc<LoadedBundle>> {
        let (slot, id) = self.loaded.lock().slot((vpath.to_string(), loc.mod_idx));
        let mut open = slot.lock();
        if let Some(bundle) = &*open {
            return Ok(bundle.clone());
        }
        let bundle = self.read(vpath, loc, id)?;
        *open = Some(bundle.clone());
        drop(open);
        self.loaded.lock().close(KEPT);
        let mut cabs = self.by_cab.lock();
        for f in &bundle.files {
            cabs.entry(f.cab.clone())
                .or_insert_with(|| (vpath.to_string(), loc.clone()));
        }
        Ok(bundle)
    }

    fn read(&self, vpath: &str, loc: &BundleLoc, id: usize) -> Result<Arc<LoadedBundle>> {
        let mut size = 0;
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
                size += bytes.len();
                Bundle::from_bytes(bytes)?
            }
        };
        let bundle = Arc::new(bundle);
        let mut files = Vec::new();
        for n in bundle.nodes.iter().filter(|n| n.is_serialized()) {
            let sf = SerializedFile::parse(bundle.read_node(n)?)?;
            size += n.size as usize;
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
        Ok(Arc::new(LoadedBundle {
            vpath: vpath.to_string(),
            mod_idx: loc.mod_idx,
            files,
            names,
            size,
        }))
    }

    /// Closes every bundle.
    pub fn clear(&self) {
        self.loaded.lock().close_all();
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
            let bundles = match known {
                Some((vpath, loc)) => vec![self.open(&vpath, &loc).ok()?],
                None => self.bundles(self.index.cabs.get(&cab)?),
            };
            let mut files = bundles.iter().flat_map(|b| &b.files);
            files.find(|f| f.cab == cab)?.clone()
        };
        let info = *file.sf.object(p.path_id)?;
        Some(ObjRef { file, info })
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
        let tex = Texture2D::read(&obj.read()?)?;
        let pixels = match &tex.stream {
            None => tex.decode_rgba8(&tex.data)?,
            Some(s) => {
                let node = obj
                    .file
                    .container
                    .node(s.file_name())
                    .ok_or_else(|| anyhow!("texture {}: stream {} not in bundle", tex.name, s.path))?;
                let raw = obj.file.container.read_range(node.offset + s.offset, s.size)?;
                tex.decode_rgba8(&raw)?
            }
        };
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
        let v = obj.file.sf.read_until(&obj.info, "m_ParsedForm").ok()?;
        rk_unityfs::objects::shader_name(&v)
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
    use super::{source_rank, LoadedBundle, Opened};
    use std::sync::Arc;

    /// Opens a bundle of `size` bytes, or asks for it again.
    fn ask(opened: &mut Opened, name: &str, size: usize) -> usize {
        let (slot, id) = opened.slot((name.to_string(), None));
        slot.lock().get_or_insert_with(|| {
            Arc::new(LoadedBundle {
                vpath: name.to_string(),
                mod_idx: None,
                files: Vec::new(),
                names: Default::default(),
                size,
            })
        });
        id
    }

    fn open(opened: &Opened) -> Vec<&str> {
        let entries = opened.bundles.iter().filter(|(_, e)| e.slot.lock().is_some());
        let mut out: Vec<_> = entries.map(|((name, _), _)| name.as_str()).collect();
        out.sort();
        out
    }

    #[test]
    fn bundles_not_asked_for_the_longest_are_closed() {
        let mut opened = Opened::default();
        ask(&mut opened, "a", 40);
        let b = ask(&mut opened, "b", 40);
        opened.close(100);
        assert_eq!(open(&opened), ["a", "b"]);
        ask(&mut opened, "a", 40);
        ask(&mut opened, "c", 40);
        opened.close(100);
        assert_eq!(open(&opened), ["a", "c"]);
        // Larger than all that is kept, and still in use.
        ask(&mut opened, "d", 500);
        opened.close(100);
        assert_eq!(open(&opened), ["d"]);
        assert_eq!(ask(&mut opened, "b", 40), b);
    }

    #[test]
    fn a_bundle_being_opened_is_left_alone() {
        let mut opened = Opened::default();
        ask(&mut opened, "a", 40);
        let (slot, _) = opened.slot(("a".to_string(), None));
        let opening = slot.lock();
        ask(&mut opened, "b", 500);
        opened.close(100);
        assert!(opening.is_some());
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
