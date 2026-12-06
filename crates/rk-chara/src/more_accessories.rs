// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: GPL-3.0-or-later

//! Accessory slots beyond the game's twenty, saved by the MoreAccessories
//! plugin. Recent versions write them straight into the card's accessory
//! list. Older ones keep them in an XML document, one set per outfit, which
//! is what this module reads.

use rk_card::{AccessoryPart, Array2, ExtData, Value};
use std::collections::HashMap;

pub const KEY: &str = "moreAccessories";

/// Extra accessories per outfit index, in slot order after the first twenty.
pub fn read(ext: &ExtData) -> HashMap<usize, Vec<AccessoryPart>> {
    let mut out = HashMap::new();
    let Some(Value::String(xml)) = ext.get(KEY).and_then(|p| p.data.get("additionalAccessories")) else {
        return out;
    };
    let Some(Ok(doc)) = xml.as_str().map(roxmltree::Document::parse) else {
        return out;
    };
    for set in doc.root_element().children().filter(|n| n.has_tag_name("accessorySet")) {
        let Some(outfit) = set.attribute("type").and_then(|t| t.parse::<usize>().ok()) else {
            continue;
        };
        let parts: Vec<AccessoryPart> = set
            .children()
            .filter(|n| n.has_tag_name("accessory"))
            .map(|n| part(&n))
            .collect();
        out.insert(outfit, parts);
    }
    out
}

/// An outfit file's accessories, as `OnActualCoordLoad` leaves them:
/// version 2 wrote every slot into the list itself; older versions keep
/// the slots past twenty in a flat XML list (version 1 also cuts the list
/// to twenty first).
pub fn file_list(ext: &ExtData, parts: &[AccessoryPart]) -> Vec<AccessoryPart> {
    let mut list = parts.to_vec();
    let Some(plugin) = ext.get(KEY).filter(|p| p.version != 2) else {
        return list;
    };
    if plugin.version == 1 {
        list.truncate(20);
    }
    list.resize_with(list.len().max(20), AccessoryPart::default);
    let Some(Value::String(xml)) = plugin.data.get("additionalAccessories") else {
        return list;
    };
    if let Some(Ok(doc)) = xml.as_str().map(roxmltree::Document::parse) {
        list.extend(
            doc.root_element()
                .children()
                .filter(|n| n.is_element())
                .map(|n| part(&n)),
        );
    }
    list
}

/// Drops the card's XML set of an outfit whose slots now all stand in its
/// list (`crate::coordinate_file`).
pub fn set_outfit(card: &mut ExtData, m: &crate::coordinate_file::Merge) {
    let Some(Value::String(xml)) = card.get(KEY).and_then(|p| p.data.get("additionalAccessories")) else {
        return;
    };
    let Some(text) = xml.as_str() else { return };
    let Ok(doc) = roxmltree::Document::parse(text) else {
        return;
    };
    let wanted = m.outfit.to_string();
    let Some(range) = doc
        .root_element()
        .children()
        .find(|n| n.has_tag_name("accessorySet") && n.attribute("type") == Some(wanted.as_str()))
        .map(|n| n.range())
    else {
        return;
    };
    let mut kept = text.to_owned();
    kept.replace_range(range, "");
    if let Some(data) = card.get_mut(KEY) {
        data.data
            .insert("additionalAccessories".into(), Value::String(kept.into()));
    }
}

fn part(n: &roxmltree::Node) -> AccessoryPart {
    let num = |name: &str, default: f32| n.attribute(name).and_then(|v| v.parse::<f32>().ok()).unwrap_or(default);
    // addMoveRCx: R is the move target, C is position, rotation or scale.
    let mut moves = Vec::with_capacity(6);
    for r in 0..2 {
        for c in 0..3 {
            let default = if c == 2 { 1.0 } else { 0.0 };
            moves.push(["x", "y", "z"].map(|axis| num(&format!("addMove{r}{c}{axis}"), default)));
        }
    }
    AccessoryPart {
        kind: n.attribute("type").and_then(|v| v.parse().ok()).unwrap_or(120),
        id: n.attribute("id").and_then(|v| v.parse().ok()).unwrap_or(0),
        parent_key: n.attribute("parentKey").unwrap_or("").to_string(),
        add_move: Array2(2, 3, moves),
        color: (0..4)
            .map(|i| ["r", "g", "b", "a"].map(|ch| num(&format!("color{i}{ch}"), 1.0)))
            .collect(),
        hide_category: n.attribute("hideCategory").and_then(|v| v.parse().ok()).unwrap_or(0),
        no_shake: n.attribute("noShake") == Some("true"),
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use rk_card::PluginData;

    fn ext(version: i64, xml: &str) -> ExtData {
        let mut p = PluginData {
            version,
            ..Default::default()
        };
        p.data.insert("additionalAccessories".into(), Value::String(xml.into()));
        let mut ext = ExtData::new();
        ext.insert(KEY.into(), p);
        ext
    }

    fn acc(id: i32) -> AccessoryPart {
        AccessoryPart {
            kind: 122,
            id,
            ..Default::default()
        }
    }

    #[test]
    fn a_files_old_list_continues_after_twenty() {
        let xml = r#"<additionalAccessories><accessory type="124" id="7" parentKey="a_n_neck"/><accessory type="120"/></additionalAccessories>"#;
        let parts = vec![acc(1); 25];
        // Version 1 cuts the list to twenty, then appends the XML.
        let list = file_list(&ext(1, xml), &parts);
        assert_eq!(list.len(), 22);
        assert_eq!((list[20].kind, list[20].id), (124, 7));
        assert!(list[21].is_empty());
        // Version 2 left a stale XML behind: the list is all there is.
        assert_eq!(file_list(&ext(2, xml), &parts).len(), 25);
        assert_eq!(file_list(&ExtData::new(), &parts[..3]).len(), 3);
    }

    #[test]
    fn a_cards_set_is_dropped_by_outfit() {
        let xml = r#"<moreAccessories><accessorySet type="0"><accessory type="124" id="1"/></accessorySet><accessorySet type="1"><accessory type="124" id="2"/></accessorySet></moreAccessories>"#;
        let mut card = ext(1, xml);
        let m = crate::coordinate_file::Merge {
            outfit: 0,
            outfits: 2,
            whole: true,
            clothes: [true; 9],
            moves: Vec::new(),
        };
        set_outfit(&mut card, &m);
        let sets = read(&card);
        assert!(!sets.contains_key(&0));
        assert_eq!(sets[&1][0].id, 2);
    }
}
