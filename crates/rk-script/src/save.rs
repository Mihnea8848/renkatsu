// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The save file: a header, metadata as JSON, and the story's state as a
//! pickle (see python/_rk_save.py, which loads it with a restricted
//! unpickler).
//!
//! ```text
//! "RKSAVE1\n"  u32 LE length  JSON  u64 LE length  pickle
//! ```
//!
//! The metadata can be read without touching the pickle, so a save list
//! can show saves without loading them.

use crate::ids::StmtId;

const MAGIC: &[u8; 8] = b"RKSAVE1\n";

/// What a save says about itself.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct SaveMeta {
    /// The statement the story was in.
    pub statement: StmtId,
    /// That statement's line, for a save list.
    pub line: String,
    /// The Renkatsu and Python versions that made it.
    pub renkatsu: String,
    pub python: String,
    /// What the story tells of it (`renpy.slot_json`).
    pub info: serde_json::Value,
}

/// A save: its metadata and the pickled state.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct SaveFile {
    pub meta: SaveMeta,
    pub state: Vec<u8>,
}

impl SaveFile {
    pub fn to_bytes(&self) -> Vec<u8> {
        let meta = serde_json::json!({
            "format": 1,
            "statement": self.meta.statement.as_str(),
            "line": self.meta.line,
            "renkatsu": self.meta.renkatsu,
            "python": self.meta.python,
            "info": self.meta.info,
        })
        .to_string();
        let mut out = Vec::with_capacity(MAGIC.len() + 12 + meta.len() + self.state.len());
        out.extend_from_slice(MAGIC);
        out.extend_from_slice(&(meta.len() as u32).to_le_bytes());
        out.extend_from_slice(meta.as_bytes());
        out.extend_from_slice(&(self.state.len() as u64).to_le_bytes());
        out.extend_from_slice(&self.state);
        out
    }

    /// Reads a save. The error says what is wrong with it.
    pub fn from_bytes(bytes: &[u8]) -> Result<SaveFile, String> {
        let bad = |what: &str| format!("This is not a Renkatsu save: {what}.");
        let rest = bytes
            .strip_prefix(MAGIC.as_slice())
            .ok_or_else(|| bad("its header is wrong"))?;
        let (len, rest) = rest.split_first_chunk::<4>().ok_or_else(|| bad("it is cut short"))?;
        let len = u32::from_le_bytes(*len) as usize;
        if rest.len() < len {
            return Err(bad("it is cut short"));
        }
        let (meta, rest) = rest.split_at(len);
        let meta: serde_json::Value = serde_json::from_slice(meta).map_err(|_| bad("its metadata is not JSON"))?;
        if meta.get("format").and_then(|f| f.as_u64()) != Some(1) {
            return Err("This save was made by a newer Renkatsu.".into());
        }
        let text = |key: &str| meta.get(key).and_then(|v| v.as_str()).map(str::to_string);
        let (len, rest) = rest.split_first_chunk::<8>().ok_or_else(|| bad("it is cut short"))?;
        let len = u64::from_le_bytes(*len) as usize;
        if rest.len() != len {
            return Err(bad("its length is wrong"));
        }
        Ok(SaveFile {
            meta: SaveMeta {
                statement: StmtId::new(&text("statement").ok_or_else(|| bad("it names no statement"))?),
                line: text("line").unwrap_or_default(),
                renkatsu: text("renkatsu").unwrap_or_default(),
                python: text("python").unwrap_or_default(),
                info: meta.get("info").cloned().unwrap_or_default(),
            },
            state: rest.to_vec(),
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn saves_read_back() {
        let save = SaveFile {
            meta: SaveMeta {
                statement: StmtId::new("start:abc:0"),
                line: "e \"Hi.\"".into(),
                renkatsu: "0.4.2".into(),
                python: "3.12.16".into(),
                info: serde_json::json!({"_save_name": "Day one"}),
            },
            state: vec![1, 2, 3],
        };
        let bytes = save.to_bytes();
        assert_eq!(SaveFile::from_bytes(&bytes).unwrap(), save);
        assert!(SaveFile::from_bytes(&bytes[..bytes.len() - 1])
            .unwrap_err()
            .contains("length"));
        assert!(SaveFile::from_bytes(b"PK\x03\x04").unwrap_err().contains("header"));
    }
}
