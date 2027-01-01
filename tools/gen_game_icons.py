#!/usr/bin/env python3
# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0
"""Makes the font of the icons that `icon` and `place` name.

Usage: gen_game_icons.py FOLDER

Each line of crates/rk-script/src/icons.txt has a name and where the icon is
from: `author/icon` for FOLDER/author/icon.svg, as the archive of
https://game-icons.net has them, or `own` for the ones drawn below. The icon
of the first line is at U+E900, and the others follow in their order.
Output: crates/rk-studio/assets/fonts/game-icons.ttf. Needs fonttools.
"""
import re
import sys
from pathlib import Path

from fontTools.fontBuilder import FontBuilder
from fontTools.misc.transform import Transform
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import parse_path

EM = 512
FIRST = 0xE900
OWN = {
    "quest": "M198 44 Q256 12 314 44 L290 324 H222 Z M256 372 a56 56 0 1 0 .1 0 Z",
    "ask": "M112 190 C104 84 176 24 262 24 C350 24 410 78 410 156 C410 220 372 252 334 280"
    " C304 302 296 314 296 344 H212 C208 288 232 258 270 232 C300 212 316 194 316 164"
    " C316 128 294 106 260 106 C222 106 200 134 204 190 Z M254 384 a52 52 0 1 0 .1 0 Z",
    "love": "M256 470 C150 384 32 292 32 172 C32 96 88 44 152 44 C196 44 234 66 256 104"
    " C278 66 316 44 360 44 C424 44 480 96 480 172 C480 292 362 384 256 470 Z",
}


def path(name, source, folder):
    if source == "own":
        return OWN[name]
    svg = (folder / (source + ".svg")).read_text()
    # The first path is the black square behind the icon.
    square, *paths = re.findall(r'\bd="([^"]+)"', svg)
    assert square == "M0 0h512v512H0z", source
    return " ".join(paths)


def main():
    repo = Path(__file__).resolve().parent.parent
    lines = (repo / "crates/rk-script/src/icons.txt").read_text().split("\n")
    glyphs = {".notdef": TTGlyphPen(None).glyph()}
    for line in filter(None, lines):
        name, source = line.split()
        pen = TTGlyphPen(None)
        # Fonts count upwards, and pictures downwards.
        flipped = TransformPen(Cu2QuPen(pen, 0.5), Transform(1, 0, 0, -1, 0, EM))
        parse_path(path(name, source, Path(sys.argv[1])), flipped)
        glyphs[name] = pen.glyph()
    names = list(glyphs)
    font = FontBuilder(EM, isTTF=True)
    font.setupGlyphOrder(names)
    font.setupCharacterMap({FIRST + i: name for i, name in enumerate(names[1:])})
    font.setupGlyf(glyphs)
    font.setupHorizontalMetrics({name: (EM, glyphs[name].xMin if name != ".notdef" else 0) for name in names})
    font.setupHorizontalHeader(ascent=EM, descent=0)
    font.setupOS2(sTypoAscender=EM, sTypoDescender=0, sTypoLineGap=0, usWinAscent=EM, usWinDescent=0)
    font.setupNameTable({
        "familyName": "Renkatsu Game Icons",
        "styleName": "Regular",
        "copyright": "Icons by Delapouite, Lorc and Caro Asercion from game-icons.net, CC BY 3.0,"
        " made into a font; exclamation mark, question mark and heart by Mihnea8848.",
        "licenseInfoURL": "https://creativecommons.org/licenses/by/3.0/",
    })
    font.setupPost()
    font.font["head"].created = font.font["head"].modified = 0
    font.font.recalcTimestamp = False
    font.save(repo / "crates/rk-studio/assets/fonts/game-icons.ttf")


main()
