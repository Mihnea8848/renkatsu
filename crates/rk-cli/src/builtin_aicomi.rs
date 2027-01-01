// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Building AiComi's vanilla character content, built into Renkatsu
//! beside Koikatsu's, from an AiComi install.
//!
//! It holds the base game's character bundles in `lib/chara`, the maker's
//! presets, animations and lists in `lib/custom`, the map with the colour
//! table of the game's picture, and every bundle these need. What is the base game's is decided from its own lists of bundles
//! (see [`crate::aicomi_content`]), which leaves out add-on sets and mods.
//! A bundle needs the bundles that hold the CAB files its serialized files
//! refer to, wherever they lie in `lib`.

use crate::aicomi_content::Content;
use crate::package::{publish, Release};
use anyhow::{ensure, Context, Result};
use rayon::prelude::*;
use rk_packages::manifest::{folder, Manifest, FORMAT};
use rk_packages::pack::Pack;
use rk_packages::size_text;
use rk_unityfs::{Bundle, SerializedFile};
use std::collections::{BTreeMap, BTreeSet, HashMap};
use std::path::Path;

/// The version of the built-in AiComi content this build makes.
const VERSION: &str = "1.2.0";
/// The release the built-in AiComi content would be uploaded to. Nothing
/// is uploaded until AiComi's terms are checked.
const RELEASE: &str = "https://github.com/Mihnea8848/renkatsu/releases/download/aicomi-content-1";

/// Whether the bundle at `rel`, its path under `lib`, is one the content
/// asks for by itself.
pub fn wanted(rel: &str) -> bool {
    let lower = rel.to_ascii_lowercase();
    let file = lower.rsplit('/').next().unwrap_or(&lower);
    lower.starts_with("chara/")
        || (lower.starts_with("custom/") && !lower[7..].contains('/') && file.starts_with("presets_"))
        || lower.starts_with("custom/animation/")
        || lower.starts_with("custom/list/")
        || lower == rk_chara::aicomi::COLOR_TABLE
}

/// The CAB a serialized file's reference names, lower case:
/// `archive:/CAB-0123/CAB-0123` names `cab-0123`. References to Unity's
/// own resources name none.
fn cab_of(external: &str) -> Option<String> {
    let last = external.rsplit('/').next()?.to_ascii_lowercase();
    last.starts_with("cab-").then_some(last)
}

/// The CABs the serialized files of the bundle at `path` refer to.
fn needs(path: &Path) -> Result<Vec<String>> {
    let bundle = Bundle::open(path)?;
    let mut cabs = Vec::new();
    for node in bundle.nodes.iter().filter(|n| n.is_serialized()) {
        let file = SerializedFile::parse(bundle.read_node(node)?)?;
        cabs.extend(file.externals.iter().filter_map(|e| cab_of(&e.path)));
    }
    Ok(cabs)
}

/// A path under `lib` with forward slashes.
fn rel(lib: &Path, path: &Path) -> String {
    path.strip_prefix(lib)
        .unwrap_or(path)
        .to_string_lossy()
        .replace('\\', "/")
}

/// Builds the built-in AiComi content from the AiComi install at `game`,
/// or the folder `RENKATSU_AICOMI_DIR` names, into `out`, or only says
/// what it would hold.
pub fn build(game: Option<&Path>, out: &Path, list_only: bool, part_size: Option<u64>, jobs: usize) -> Result<()> {
    let content = Content::open(game)?;
    println!("{}", content.summary());
    let lib = content.lib.clone();
    let mut files = Vec::new();
    rk_core::walk_files(&lib, "unity3d", &mut files);
    files.sort();

    // Which bundle holds each CAB.
    let held: Vec<(String, Vec<String>)> = files
        .par_iter()
        .filter_map(|p| {
            let bundle = Bundle::open(p).ok()?;
            let cabs = bundle
                .nodes
                .iter()
                .map(|n| n.path.to_ascii_lowercase())
                .filter(|n| n.starts_with("cab-") && !n.contains('.'))
                .collect();
            Some((rel(&lib, p), cabs))
        })
        .collect();
    let mut holder: HashMap<String, String> = HashMap::new();
    for (bundle, cabs) in &held {
        for cab in cabs {
            holder.entry(cab.clone()).or_insert_with(|| bundle.clone());
        }
    }
    println!(
        "{} bundles in {} hold {} CAB files",
        files.len(),
        lib.display(),
        holder.len()
    );

    let mut take: BTreeSet<String> = held
        .iter()
        .map(|(r, _)| r.clone())
        .filter(|r| wanted(r) && content.is_base(r))
        .collect();
    let mut todo: Vec<String> = take.iter().cloned().collect();
    let mut unknown: BTreeSet<String> = BTreeSet::new();
    let mut followed: BTreeSet<String> = BTreeSet::new();
    while let Some(bundle) = todo.pop() {
        for cab in needs(&lib.join(&bundle)).with_context(|| format!("reading {bundle}"))? {
            followed.insert(cab.clone());
            match holder.get(&cab) {
                Some(dep) => {
                    ensure!(
                        content.is_base(dep),
                        "{bundle} needs {dep}, which is not the base game's"
                    );
                    if take.insert(dep.clone()) {
                        println!("taken because {bundle} needs it: {dep}");
                        todo.push(dep.clone());
                    }
                }
                None => {
                    unknown.insert(cab);
                }
            }
        }
    }
    for cab in &unknown {
        println!("no bundle holds {cab}, which a bundle refers to");
    }
    let outside = followed
        .iter()
        .filter_map(|cab| holder.get(cab))
        .collect::<BTreeSet<_>>()
        .into_iter()
        .filter(|b| !wanted(b))
        .count();
    println!(
        "the bundles refer to {} CAB files, held by {} bundles of their own and {outside} more",
        followed.len(),
        followed
            .iter()
            .filter_map(|cab| holder.get(cab))
            .collect::<BTreeSet<_>>()
            .len()
            - outside
    );

    let manifest = Manifest {
        format: FORMAT,
        id: rk_core::BUILTIN_AICOMI.to_owned(),
        name: "AiComi".to_owned(),
        version: VERSION.to_owned(),
        kind: rk_packages::BUILTIN_KIND.to_owned(),
        description: "AiComi's own bodies, faces, hair, clothes and accessories, with the maker's presets, poses and \
                      lists."
            .to_owned(),
        requires_renkatsu: rk_packages::APP_VERSION.to_owned(),
        source: "AiComi by ILLGAMES: the base game's data, without add-on sets, mods or voices".to_owned(),
        default_card: None,
        contents: BTreeMap::from([("bundles".to_owned(), take.len() as u64)]),
    };
    let mut pack = Pack::new(manifest);
    let mut bytes = 0u64;
    let mut by_folder: BTreeMap<String, (usize, u64)> = BTreeMap::new();
    for bundle in &take {
        let path = lib.join(bundle);
        let size = path.metadata()?.len();
        bytes += size;
        // The folder it lies in, one or two deep: `chara`, `chara/body`.
        let parts: Vec<&str> = bundle.split('/').collect();
        let top = parts[..parts.len().saturating_sub(1).min(2)].join("/");
        let entry = by_folder.entry(top).or_default();
        entry.0 += 1;
        entry.1 += size;
        pack.add_file(&format!("{}/{bundle}", folder::LIB), &path)?;
    }
    for (top, (count, size)) in &by_folder {
        println!("  {top:<24} {count:>5} bundles  {:>9}", size_text(*size));
    }
    println!(
        "AiComi: {} bundles, {} before compression",
        take.len(),
        size_text(bytes)
    );
    if list_only {
        return Ok(());
    }
    publish(
        &pack,
        &Release {
            gives: "AiComi characters are built without an AiComi install.",
            release: RELEASE,
            list: "crates/rk-packages/builtin.toml",
        },
        out,
        part_size,
        jobs,
        bytes,
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_base_games_character_bundles_and_the_makers_lists_are_asked_for() {
        assert!(wanted("chara/co_top_000_00.unity3d"));
        assert!(wanted("chara/list/customshape.unity3d"));
        assert!(wanted("chara/body/bo_body_000_00.unity3d"));
        assert!(wanted("custom/presets_f_00.unity3d"));
        assert!(wanted("custom/animation/custom_pose_f.unity3d"));
        assert!(wanted("custom/list/list_00.unity3d"));
        // The numbers at the end are parts of the game, not add-on sets:
        // the head its characters have is `head_02`.
        assert!(wanted("chara/head/head_02.unity3d"));
        assert!(wanted("chara/co_top_000_01.unity3d"));
        // The colour table of ARP's picture.
        assert!(wanted("env/sc/000_01/7.unity3d"));
        // The rest of the game is not.
        assert!(!wanted("custom/sub/presets_x.unity3d"));
        assert!(!wanted("map/scene/school.unity3d"));
    }

    #[test]
    fn a_reference_names_its_cab() {
        assert_eq!(cab_of("archive:/CAB-0a1b/CAB-0a1b").as_deref(), Some("cab-0a1b"));
        assert_eq!(cab_of("Library/unity default resources"), None);
        assert_eq!(cab_of("Resources/unity_builtin_extra"), None);
    }
}
