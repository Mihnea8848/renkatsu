// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi's character cards (`Character.HumanData`). The container is
//! Koikatsu's: a PNG, product number 100, the mark `【ACChara】`, a version,
//! the face picture, a MessagePack block header and the blocks. The blocks
//! are AiComi's own and are kept here as MessagePack values with typed
//! readers for what Renkatsu uses; every value stays in AiComi's terms.
//!
//! Blocks: `Custom` (face and body, two length-prefixed parts),
//! `Coordinate` (four outfits of five length-prefixed parts: clothes,
//! accessories, face makeup, hair, body makeup), `Parameter`, `Status`,
//! `Graphic` (ramp, shadow depth, line width), `About` and the game's own
//! blocks, which are kept raw.

use crate::reader::Reader;
use crate::{dec, map_get, png_len, BlockInfo, CardError, Result, Value};
use std::path::Path;

/// The mark AiComi writes after the product number.
pub const MARK: &str = "【ACChara】";
/// The same in its outfit files.
pub const OUTFIT_MARK: &str = "【ACClothes】";

/// One outfit (`HumanDataCoordinate`).
#[derive(Debug, Clone)]
pub struct AicomiCoordinate {
    /// `HumanDataClothes`: `parts[8]` (top, bottom, bra, shorts, gloves,
    /// pantyhose, socks, shoes), `subPartsId`, cover and hide options.
    pub clothes: Value,
    /// `HumanDataAccessory`: `parts[40]`.
    pub accessory: Value,
    /// `HumanDataFaceMakeup`: eyeshadow, cheek, lip, paints.
    pub face_makeup: Value,
    /// `HumanDataHair`: `parts[4]` (back, front, side, option), gloss.
    pub hair: Value,
    /// `HumanDataBodyMakeup`: nails and paints.
    pub body_makeup: Value,
}

#[derive(Debug, Clone)]
pub struct AicomiCard {
    pub product_no: i32,
    pub version: String,
    pub image_len: usize,
    pub face_png: Vec<u8>,
    /// What plugins keep with the card: a zip in a chunk of its picture
    /// (Fishbone's `fsBN`).
    pub extension: Option<Vec<u8>>,
    pub blocks: Vec<BlockInfo>,
    /// `HumanDataFace`.
    pub face: Value,
    /// `HumanDataBody`.
    pub body: Value,
    pub coordinates: Vec<AicomiCoordinate>,
    pub parameter: Value,
    pub status: Value,
    /// `HumanDataGraphic`: `RampID`, `ShadowDepth`, `LineWidth`.
    pub graphic: Value,
    pub about: Value,
    /// Blocks not read here (`GameParameter_AC`, `GameInfo_AC`, ...), as
    /// stored, for a later export.
    pub other: Vec<(String, Vec<u8>)>,
}

/// True when the bytes are an AiComi card (with or without its picture).
pub fn is_aicomi(file: &[u8]) -> bool {
    has_mark(file, MARK)
}

/// True when the bytes are an AiComi outfit file.
pub fn is_aicomi_outfit(file: &[u8]) -> bool {
    has_mark(file, OUTFIT_MARK)
}

fn has_mark(file: &[u8], mark: &str) -> bool {
    let start = png_len(file).unwrap_or(0);
    let after = &file[start.min(file.len())..];
    let head = &after[..after.len().min(64)];
    head.windows(mark.len()).any(|w| w == mark.as_bytes())
}

/// The contents of the first chunk of that kind in a PNG.
fn png_chunk<'a>(png: &'a [u8], kind: &[u8; 4]) -> Option<&'a [u8]> {
    let mut pos = 8;
    loop {
        let head = png.get(pos..pos + 8)?;
        let len = u32::from_be_bytes(head[..4].try_into().ok()?) as usize;
        if head[4..] == *kind {
            return png.get(pos + 8..pos + 8 + len);
        }
        pos += len + 12;
    }
}

fn floats(v: Option<&Value>) -> Vec<f32> {
    v.and_then(Value::as_array)
        .map(|a| a.iter().map(|x| x.as_f64().unwrap_or(0.0) as f32).collect())
        .unwrap_or_default()
}

fn value(bytes: &[u8], block: &'static str) -> Result<Value> {
    rmpv::decode::read_value(&mut &bytes[..]).map_err(dec(block))
}

/// The length-prefixed MessagePack parts of a block.
fn parts(bytes: &[u8], block: &'static str) -> Result<Vec<Value>> {
    let mut r = Reader::new(bytes);
    let mut out = Vec::new();
    while r.remaining() > 0 {
        out.push(value(r.len_bytes(block)?, block)?);
    }
    Ok(out)
}

impl AicomiCoordinate {
    fn parse(bytes: &[u8]) -> Result<Self> {
        let mut p = parts(bytes, "Coordinate")?.into_iter();
        let mut next = || p.next().unwrap_or(Value::Nil);
        Ok(Self {
            clothes: next(),
            accessory: next(),
            face_makeup: next(),
            hair: next(),
            body_makeup: next(),
        })
    }
}

/// An outfit file (`HumanDataCoordinate.SaveFile`): the product number, the
/// mark, a version, the sex, a name and the outfit.
#[derive(Debug, Clone)]
pub struct AicomiOutfit {
    pub name: String,
    pub coordinate: AicomiCoordinate,
    /// As `AicomiCard::extension`.
    pub extension: Option<Vec<u8>>,
}

impl AicomiOutfit {
    /// The outfit's name, read without the rest.
    pub fn name_in(file: &[u8]) -> Result<String> {
        Self::head(&mut Reader::new(&file[png_len(file).unwrap_or(0)..]))
    }

    /// Everything up to the name, which it returns.
    fn head(r: &mut Reader) -> Result<String> {
        r.i32("product number")?;
        let mark = r.string("marker")?;
        if mark != OUTFIT_MARK {
            return Err(CardError::Marker(mark));
        }
        r.string("version")?;
        r.u8("sex")?;
        r.string("name")
    }

    pub fn parse(file: &[u8]) -> Result<Self> {
        let image_len = png_len(file).unwrap_or(0);
        let mut r = Reader::new(&file[image_len..]);
        Ok(Self {
            name: Self::head(&mut r)?,
            coordinate: AicomiCoordinate::parse(r.len_bytes("coordinate")?)?,
            extension: png_chunk(&file[..image_len], b"fsBN").map(<[u8]>::to_vec),
        })
    }
}

impl AicomiCard {
    pub fn load(path: impl AsRef<Path>) -> Result<Self> {
        Self::parse(&std::fs::read(path)?)
    }

    /// Reads a card file, or the same data without a picture in front (the
    /// game's preset characters are stored that way).
    pub fn parse(file: &[u8]) -> Result<Self> {
        let image_len = png_len(file).unwrap_or(0);
        let mut r = Reader::new(&file[image_len..]);
        let product_no = r.i32("product number")?;
        let mark = r.string("marker")?;
        if mark != MARK {
            return Err(CardError::Marker(mark));
        }
        let version = r.string("version")?;
        let face_png = r.len_bytes("face image")?.to_vec();
        let header = value(r.len_bytes("block header")?, "header")?;
        let data_len = r.i64("data size")? as usize;
        let data = r.bytes(data_len.min(r.remaining()), "block data")?;
        let blocks: Vec<BlockInfo> = map_get(&header, "lstInfo")
            .and_then(Value::as_array)
            .map(Vec::as_slice)
            .unwrap_or_default()
            .iter()
            .map(|i| BlockInfo {
                name: map_get(i, "name").and_then(Value::as_str).unwrap_or("").to_owned(),
                version: map_get(i, "version").and_then(Value::as_str).unwrap_or("").to_owned(),
                pos: map_get(i, "pos").and_then(Value::as_u64).unwrap_or(0),
                size: map_get(i, "size").and_then(Value::as_u64).unwrap_or(0),
            })
            .collect();
        let block = |name: &str| -> Option<Result<&[u8]>> {
            let b = blocks.iter().find(|b| b.name == name)?;
            Some(
                data.get(b.pos as usize..(b.pos + b.size) as usize)
                    .ok_or(CardError::Eof("block")),
            )
        };
        let need = |name: &'static str| block(name).unwrap_or(Err(CardError::MissingBlock(name)));
        let optional = |name: &'static str| -> Result<Value> {
            match block(name) {
                Some(b) => value(b?, name),
                None => Ok(Value::Nil),
            }
        };

        let mut custom = parts(need("Custom")?, "Custom")?.into_iter();
        let face = custom.next().ok_or(CardError::Eof("Custom/face"))?;
        let body = custom.next().ok_or(CardError::Eof("Custom/body"))?;

        let outfits = value(need("Coordinate")?, "Coordinate")?;
        let mut coordinates = Vec::new();
        for outfit in outfits.as_array().map(Vec::as_slice).unwrap_or_default() {
            let bytes = match outfit {
                Value::Binary(b) => b.as_slice(),
                _ => return Err(CardError::Eof("Coordinate")),
            };
            coordinates.push(AicomiCoordinate::parse(bytes)?);
        }
        const READ: [&str; 6] = ["Custom", "Coordinate", "Parameter", "Status", "Graphic", "About"];
        let other = blocks
            .iter()
            .filter(|b| !READ.contains(&b.name.as_str()))
            .filter_map(|b| Some((b.name.clone(), block(&b.name)?.ok()?.to_vec())))
            .collect();
        Ok(Self {
            product_no,
            version,
            image_len,
            face_png,
            extension: png_chunk(&file[..image_len], b"fsBN").map(<[u8]>::to_vec),
            face,
            body,
            coordinates,
            parameter: optional("Parameter")?,
            status: optional("Status")?,
            graphic: optional("Graphic")?,
            about: optional("About")?,
            other,
            blocks,
        })
    }

    /// `HumanDataBody.shapeValueBody`: 40 slider values, 0 to 1.
    pub fn body_shape(&self) -> Vec<f32> {
        floats(map_get(&self.body, "shapeValueBody"))
    }

    /// `HumanDataFace.shapeValueFace`: 51 slider values, 0 to 1.
    pub fn face_shape(&self) -> Vec<f32> {
        floats(map_get(&self.face, "shapeValueFace"))
    }

    pub fn face_int(&self, key: &str) -> Option<i64> {
        map_get(&self.face, key)?.as_i64()
    }

    pub fn face_floats(&self, key: &str) -> Vec<f32> {
        floats(map_get(&self.face, key))
    }

    pub fn body_int(&self, key: &str) -> Option<i64> {
        map_get(&self.body, key)?.as_i64()
    }

    pub fn body_floats(&self, key: &str) -> Vec<f32> {
        floats(map_get(&self.body, key))
    }

    /// `Parameter.sex`: 0 male, 1 female.
    /// A block not read here, by its name.
    pub fn block(&self, name: &str) -> Option<Value> {
        let (_, bytes) = self.other.iter().find(|(n, _)| n == name)?;
        rmpv::decode::read_value(&mut &bytes[..]).ok()
    }

    pub fn sex(&self) -> u8 {
        map_get(&self.parameter, "sex")
            .and_then(Value::as_u64)
            .map_or(1, |n| n as u8)
    }

    /// `Parameter.lastname` and `firstname`, family name first as the game
    /// shows it.
    pub fn full_name(&self) -> String {
        let part = |k| map_get(&self.parameter, k).and_then(Value::as_str).unwrap_or("").trim();
        [part("lastname"), part("firstname")]
            .into_iter()
            .filter(|p| !p.is_empty())
            .collect::<Vec<_>>()
            .join(" ")
    }

    /// The outfit the character wears (`Status.coordinateType`).
    pub fn worn_outfit(&self) -> usize {
        map_get(&self.status, "coordinateType")
            .and_then(Value::as_u64)
            .map_or(0, |n| n as usize)
            .min(self.coordinates.len().saturating_sub(1))
    }

    /// `Graphic.RampID`.
    pub fn ramp_id(&self) -> Option<i64> {
        map_get(&self.graphic, "RampID")?.as_i64()
    }

    /// `Graphic.ShadowDepth`, 0 to 1.
    pub fn shadow_depth(&self) -> Option<f32> {
        map_get(&self.graphic, "ShadowDepth")?.as_f64().map(|v| v as f32)
    }

    /// `Graphic.LineWidth`, 0 to 1.
    pub fn line_width(&self) -> Option<f32> {
        map_get(&self.graphic, "LineWidth")?.as_f64().map(|v| v as f32)
    }
}

/// Reads one field of a MessagePack map as floats (colours, vectors).
pub fn field_floats(v: &Value, key: &str) -> Vec<f32> {
    floats(map_get(v, key))
}

/// The `parts` array of a clothes, hair or accessory part.
pub fn parts_of(v: &Value) -> &[Value] {
    map_get(v, "parts")
        .and_then(Value::as_array)
        .map(Vec::as_slice)
        .unwrap_or_default()
}

#[cfg(test)]
mod tests {
    use super::*;

    fn mp(v: &Value) -> Vec<u8> {
        let mut out = Vec::new();
        rmpv::encode::write_value(&mut out, v).unwrap();
        out
    }

    fn s(v: &str) -> Value {
        Value::from(v)
    }

    fn map(entries: Vec<(&str, Value)>) -> Value {
        Value::Map(entries.into_iter().map(|(k, v)| (s(k), v)).collect())
    }

    /// A card without a picture made of these blocks.
    fn file_of(blocks: &[(&str, Vec<u8>)]) -> Vec<u8> {
        let mut data = Vec::new();
        let mut info = Vec::new();
        for (name, b) in blocks {
            info.push(map(vec![
                ("name", s(name)),
                ("version", s("0.0.0")),
                ("pos", (data.len() as u64).into()),
                ("size", (b.len() as u64).into()),
            ]));
            data.extend_from_slice(b);
        }
        let header = mp(&map(vec![("lstInfo", Value::Array(info))]));
        let mut file = 100i32.to_le_bytes().to_vec();
        for t in [MARK, "0.0.0"] {
            file.push(t.len() as u8);
            file.extend_from_slice(t.as_bytes());
        }
        file.extend_from_slice(&0i32.to_le_bytes());
        file.extend_from_slice(&(header.len() as i32).to_le_bytes());
        file.extend_from_slice(&header);
        file.extend_from_slice(&(data.len() as i64).to_le_bytes());
        file.extend_from_slice(&data);
        file
    }

    fn card_bytes() -> Vec<u8> {
        fn lp(parts: &[Vec<u8>]) -> Vec<u8> {
            parts
                .iter()
                .flat_map(|p| (p.len() as i32).to_le_bytes().into_iter().chain(p.iter().copied()))
                .collect()
        }
        let face = map(vec![
            ("shapeValueFace", Value::Array(vec![0.25f32.into(); 51])),
            ("headId", 2.into()),
        ]);
        let body = map(vec![("shapeValueBody", Value::Array(vec![0.5f32.into(); 40]))]);
        let custom = lp(&[mp(&face), mp(&body)]);
        let outfit = lp(&[
            mp(&map(vec![("parts", Value::Array(vec![map(vec![("id", 70.into())])]))])),
            mp(&map(vec![])),
            mp(&map(vec![])),
            mp(&map(vec![("parts", Value::Array(vec![map(vec![("id", 47.into())])]))])),
            mp(&map(vec![])),
        ]);
        let coordinate = mp(&Value::Array(vec![Value::Binary(outfit)]));
        let status = mp(&map(vec![("coordinateType", 0.into())]));
        let graphic = mp(&map(vec![("RampID", 2.into()), ("ShadowDepth", 0.5f32.into())]));
        let blocks = [
            ("Custom", custom),
            ("Coordinate", coordinate),
            ("Status", status),
            ("Graphic", graphic),
        ];
        file_of(&blocks)
    }

    #[test]
    fn reads_the_blocks_of_a_card_without_picture() {
        let bytes = card_bytes();
        assert!(is_aicomi(&bytes));
        let c = AicomiCard::parse(&bytes).unwrap();
        assert_eq!(c.face_shape().len(), 51);
        assert_eq!(c.face_int("headId"), Some(2));
        assert_eq!(c.body_shape(), vec![0.5; 40]);
        assert_eq!(c.coordinates.len(), 1);
        let top = &parts_of(&c.coordinates[0].clothes)[0];
        assert_eq!(map_get(top, "id").and_then(Value::as_i64), Some(70));
        assert_eq!(
            map_get(&parts_of(&c.coordinates[0].hair)[0], "id").and_then(Value::as_i64),
            Some(47)
        );
        assert_eq!(c.ramp_id(), Some(2));
        assert_eq!(c.shadow_depth(), Some(0.5));
        assert_eq!(c.worn_outfit(), 0);
    }

    #[test]
    fn an_outfit_file_is_read() {
        let mut file = 200i32.to_le_bytes().to_vec();
        let text = |t: &str, file: &mut Vec<u8>| {
            file.push(t.len() as u8);
            file.extend_from_slice(t.as_bytes());
        };
        text(OUTFIT_MARK, &mut file);
        text("0.0.0", &mut file);
        file.push(1);
        text("Rain", &mut file);
        let part = mp(&map(vec![("id", 7.into())]));
        let parts: Vec<u8> = (0..5)
            .flat_map(|_| {
                (part.len() as i32)
                    .to_le_bytes()
                    .into_iter()
                    .chain(part.iter().copied())
            })
            .collect();
        file.extend_from_slice(&(parts.len() as i32).to_le_bytes());
        file.extend_from_slice(&parts);
        assert!(is_aicomi_outfit(&file) && !is_aicomi(&file));
        let outfit = AicomiOutfit::parse(&file).unwrap();
        assert_eq!(outfit.name, "Rain");
        assert_eq!(AicomiOutfit::name_in(&file).unwrap(), "Rain");
        assert_eq!(
            map_get(&outfit.coordinate.body_makeup, "id").and_then(Value::as_i64),
            Some(7)
        );
        assert!(matches!(AicomiOutfit::parse(&card_bytes()), Err(CardError::Marker(_))));
    }

    #[test]
    fn the_name_and_sex_are_read_without_the_rest() {
        let name = |v: &str| Value::from(v);
        let parameter = map(vec![
            ("lastname", name("Hino")),
            ("firstname", name("Aoi")),
            ("sex", 0u64.into()),
        ]);
        let bytes = file_of(&[("Custom", vec![0; 9]), ("Parameter", mp(&parameter))]);
        let read = crate::Card::name_in(&mut std::io::Cursor::new(&bytes)).unwrap();
        assert_eq!(read, "Hino Aoi");
    }

    #[test]
    fn a_koikatsu_card_is_not_an_aicomi_card() {
        let mut bytes = 100i32.to_le_bytes().to_vec();
        let mark = "【KoiKatuChara】";
        bytes.push(mark.len() as u8);
        bytes.extend_from_slice(mark.as_bytes());
        assert!(!is_aicomi(&bytes));
        assert!(matches!(AicomiCard::parse(&bytes), Err(CardError::Marker(_))));
    }
}
