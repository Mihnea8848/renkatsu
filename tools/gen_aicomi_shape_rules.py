# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0
#
# Writes AiComi's slider rules (crates/rk-chara/data/aicomi_shape_*.rules)
# in the rule language of crates/rk-chara/src/shape.rs.
#
# ShapeBodyInfoFemale.UpdateCorrect and ShapeHeadInfoFemale.Update are long
# straight runs of "fetch a source, combine, write a bone". This follows the
# machine code of an installed game with formulas in place of numbers, so
# every channel the game writes comes out with the formula it is written by.
# Needs objdump. The addresses are those of the game version named below.
#
# usage: gen_aicomi_shape_rules.py <game folder> <out dir>
import re
import struct
import subprocess
import sys
from pathlib import Path

VERSION = "AiComi with GameAssembly.dll of 0x%x bytes"
BODY = (0x1808813F0, 0x80E0)
HEAD = (0x18088C4F0, 0x2D6D)

# Helpers the two functions call.
ARITHMETIC = {0x1800038C0: "+", 0x180003890: "*", 0x180003880: "-"}
SOURCE = 0x18088A320
# The other body type's correction. This type has none: a bone of zeros.
CORRECTION = 0x18088A3F0
BONE = 0x18088A380
BONE_AND_SOURCE = 0x1808AFF40
SCALED = 0x180524240
LOSSY_SCALE = 0x18369FD20
SETTERS = {
    0x1826C03C0: "px", 0x1826C0490: "py", 0x1826C0570: "pz", 0x1826C0640: "p",
    0x1826C0C00: "rx", 0x1826C0D70: "ry", 0x1826C0EF0: "rz", 0x1826C1060: "r",
    0x1826C1140: "sx", 0x1826C1210: "sy", 0x1826C12F0: "sz", 0x1826C13C0: "s",
}
# Where the program keeps the engine's own functions once it has them.
GET_POSITION, SET_POSITION, SET_SCALE = 0x184CF8930, 0x184CF8938, 0x184CF8980

CHANNELS = [g + a for g in "prs" for a in "xyz"]
FIELDS = {0x10 + 4 * i: c for i, c in enumerate(CHANNELS)}
WIDE = {"eax": "rax", "ebx": "rbx", "ecx": "rcx", "edx": "rdx", "esi": "rsi", "edi": "rdi", "ebp": "rbp"}
WIDE.update({f"r{n}d": f"r{n}" for n in range(8, 16)})
FORMULA = ("num", "src", "keep", "parent", "-", "+", "*", "/", "neg")


class Program:
    def __init__(self, path):
        self.path = path
        self.data = path.read_bytes()
        pe = struct.unpack_from("<I", self.data, 0x3C)[0]
        count, optional = struct.unpack_from("<H", self.data, pe + 6)[0], struct.unpack_from("<H", self.data, pe + 20)[0]
        self.base = struct.unpack_from("<Q", self.data, pe + 48)[0]
        table = pe + 24 + optional
        self.sections = [struct.unpack_from("<4I", self.data, table + 40 * i + 8) for i in range(count)]

    def word(self, address):
        rva = address - self.base
        for _, start, size, raw in self.sections:
            if start <= rva < start + size:
                return struct.unpack_from("<I", self.data, raw + rva - start)[0]
        return None

    def listing(self, start, length):
        text = subprocess.run(
            ["objdump", "-d", "-M", "intel", "--no-show-raw-insn", f"--start-address={start:#x}",
             f"--stop-address={start + length:#x}", str(self.path)],
            capture_output=True, text=True, check=True).stdout
        rows = re.findall(r"^\s*([0-9a-f]+):\s+(\S.*?)\s*$", text, re.M)
        return [(int(a, 16), code) for a, code in rows]


def enums(game):
    """Field names of the game's enums, by the enum's name."""
    data = next(game.glob("*_Data/il2cpp_data/Metadata/global-metadata.dat")).read_bytes()
    head = struct.unpack_from("<60i", data, 8)
    strings, fields, (types, size) = head[4], head[22], head[38:40]

    def text(at):
        at += strings
        return data[at:data.index(b"\0", at)].decode()

    found = {}
    for at in range(types, types + size, 88):
        row = struct.unpack_from("<16i8H2I", data, at)
        name = text(row[0])
        if name in ("SrcName", "DstName", "BoneName"):
            names = [text(struct.unpack_from("<i", data, fields + 12 * (row[8] + i))[0]) for i in range(row[18])]
            found.setdefault(name, []).append(names[1:])
    return found


class Walk:
    """Follows one function; `out` holds a formula by bone and channel."""

    def __init__(self, program, function, sources, bones):
        self.program, self.sources, self.bones = program, sources, bones
        self.regs = {"rsp": ("stack", 0), "rcx": ("this",)}
        self.cells, self.out = {}, {}
        self.run(program.listing(*function))

    def address(self, operand):
        m = re.search(r"\[rip\+(0x[0-9a-f]+)\]\s+# (0x[0-9a-f]+)", operand)
        if m:
            return ("global", int(m[2], 16))
        m = re.search(r"\[(\w+)([+-]0x[0-9a-f]+)?\]", operand)
        if not m:
            return None
        base, offset = self.regs.get(m[1]), int(m[2] or "0", 16)
        return (*base, offset) if base else None

    def read(self, operand):
        if "[" not in operand:
            if re.match(r"-?0x[0-9a-f]+$|\d+$", operand):
                return ("int", int(operand, 0))
            return self.regs.get(WIDE.get(operand, operand))
        at = self.address(operand)
        if at is None:
            return None
        double = operand.startswith("QWORD")
        if at[0] == "stack":
            at = at[1] + at[2]
            low = self.cells.get(at)
            return ("two", low, self.cells.get(at + 4)) if double and low and low[0] in FORMULA else low
        if at[0] == "source":
            name = FIELDS.get(at[2])
            low = ("src", self.sources[at[1]], name)
            return ("two", low, ("src", self.sources[at[1]], FIELDS[at[2] + 4])) if double else low
        if at[0] == "zeros":
            return ("two", ("num", 0.0), ("num", 0.0)) if double else ("num", 0.0)
        if at[0] == "vector":
            return at[1][at[2] // 4]
        if at[0] == "global":
            if operand.startswith("DWORD"):
                return ("num", struct.unpack("<f", struct.pack("<I", self.program.word(at[1]) or 0))[0])
            return at
        return None

    def write(self, operand, value):
        if "[" not in operand:
            self.regs[WIDE.get(operand, operand)] = value
            return
        at = self.address(operand)
        if at and at[0] == "stack":
            at = at[1] + at[2]
            pair = value[1:] if value and value[0] == "two" else (value,)
            for i, v in enumerate(pair):
                self.cells[at + 4 * i] = v

    def put(self, bone, channel, value):
        assert bone[0] == "bone" and value, (bone, channel, value)
        if value[0] == "int":
            value = ("num", struct.unpack("<f", struct.pack("<I", value[1]))[0])
        if value[0] != "keep":
            self.out.setdefault(self.bones[bone[1]], {})[channel] = value

    def vector(self, pointer):
        return [self.cells.get(pointer[1] + 4 * i) for i in range(3)]

    def call(self, target):
        regs = self.regs
        result = None
        if target in ARITHMETIC:
            regs["xmm0"] = (ARITHMETIC[target], regs["xmm0"], regs["xmm1"])
            return
        if target == SOURCE:
            result = ("source", regs["rdx"][1])
        elif target == CORRECTION:
            result = ("zeros",)
        elif target == BONE:
            self.cells[regs["r8"][1]] = ("bone", regs["rdx"][1])
        elif target == BONE_AND_SOURCE:
            self.cells[regs["r8"][1]] = ("bone", regs["rdx"][1])
            self.cells[regs["r9"][1]] = ("source", regs["rdx"][1])
        elif target == SCALED:
            result = ("vector", [("*", v, regs["xmm2"]) for v in self.vector(regs["rdx"])])
        elif target == LOSSY_SCALE:
            result = ("vector", [("parent", a) for a in "xyz"])
        elif target in SETTERS:
            channel = SETTERS[target]
            for i, c in enumerate([channel] if len(channel) == 2 else [channel + a for a in "xyz"]):
                self.put(regs["rcx"], c, regs[f"xmm{i + 1}"])
        elif target == ("global", GET_POSITION):
            for i in range(3):
                self.cells[regs["rdx"][1] + 4 * i] = ("keep",)
        elif target in (("global", SET_POSITION), ("global", SET_SCALE)):
            for a, v in zip("xyz", self.vector(regs["rdx"])):
                self.put(regs["rcx"], ("p" if target[1] == SET_POSITION else "s") + a, v)
        for name in ["rcx", "rdx", "r8", "r9", "r10", "r11"] + [f"xmm{i}" for i in range(6)]:
            regs[name] = None
        regs["rax"] = result

    def run(self, code):
        until, other_type = 0, False
        for address, line in code:
            if address < until:
                continue
            op, _, rest = line.partition(" ")
            args = [a.strip() for a in rest.split(",", 1)]
            if op == "push":
                self.regs["rsp"] = ("stack", self.regs["rsp"][1] - 8)
            elif op == "sub" and args[0] == "rsp":
                self.regs["rsp"] = ("stack", self.regs["rsp"][1] - int(args[1], 16))
            elif op == "test":
                other_type = False
            elif op == "cmp":
                at = self.address(args[0])
                other_type = bool(at) and at[0] == "this" and at[1] == 0x38
            elif op == "jmp" or (op == "jne" and not other_type):
                # Every other check is for a thing that is there.
                until = max(until, int(args[0].split()[0], 16))
            elif op in ("mov", "movss", "movsd", "movaps", "movups"):
                self.write(args[0], self.read(args[1]))
            elif op == "lea":
                at = self.address(args[1])
                known = at and at[0] in ("stack", "int")
                self.write(args[0], (at[0], at[1] + at[2]) if known else None)
            elif op in ("xor", "xorps") and args[0] == args[1]:
                self.write(args[0], ("int", 0) if op == "xor" else ("num", 0.0))
            elif op == "xorps":
                self.write(args[0], ("neg", self.read(args[0])))
            elif op in ("addss", "subss", "mulss", "divss"):
                sign = {"add": "+", "sub": "-", "mul": "*", "div": "/"}[op[:3]]
                self.write(args[0], (sign, self.read(args[0]), self.read(args[1])))
            elif op == "call":
                target = args[0].split()[0]
                self.call(int(target, 16) if target.startswith("0x") else self.regs.get(target))


def simple(e):
    if e[0] in ("num", "src", "parent"):
        return e
    if e[0] == "neg":
        return ("neg", simple(e[1]))
    op, a, b = e[0], simple(e[1]), simple(e[2])
    zero, one = ("num", 0.0), ("num", 1.0)
    if (op == "+" and b == zero) or (op == "*" and b == one):
        return a
    if (op == "+" and a == zero) or (op == "*" and a == one):
        return b
    return (op, a, b)


def shown(e, inner=False):
    if e[0] == "num":
        return f"{e[1]:.9g}"
    if e[0] == "src":
        return f"s.{e[1]}.{e[2]}"
    if e[0] == "neg":
        return f"-{shown(e[1], True)}"
    text = f"{shown(e[1], e[0] in '*/' and e[1][0] in '+-')} {e[0]} {shown(e[2], e[2][0] in '+-*/' and e[0] != '+')}"
    return f"({text})" if inner else text


def rules(which, out, size):
    lines = ["# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)",
             "# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0",
             f"# AiComi {which}: slider formulas, followed through the code of an installed",
             "# game by tools/gen_aicomi_shape_rules.py; do not edit.",
             "# " + VERSION % size]
    for bone, channels in out.items():
        lines.append(f"bone {bone}")
        own = ("src", bone, "sx")
        parent = [("/", ("parent", "y"), ("parent", a)) for a in "xyz"]
        if [simple(channels.get(c, own)) for c in ("sx", "sy", "sz")] == \
                [("+", ("-", own, ("num", 1.0)), parent[0]), parent[1], parent[2]]:
            lines.append(f"  headscale = {shown(own)}")
            channels = {c: e for c, e in channels.items() if c[0] != "s"}
        lines += [f"  {c} = {shown(simple(channels[c]))}" for c in CHANNELS if c in channels]
    return "\n".join(lines) + "\n"


def main():
    game, out = Path(sys.argv[1]).expanduser(), Path(sys.argv[2])
    program, names = Program(game / "GameAssembly.dll"), enums(game)
    pick = lambda name, first: next(n for n in names[name] if n[0] == first)
    head = pick("BoneName", "cf_J_FaceBase")
    walks = {
        "body": Walk(program, BODY, pick("SrcName", "cf_a_height"), pick("DstName", "cf_n_height")),
        "head": Walk(program, HEAD, head, head),
    }
    for which, walk in walks.items():
        (out / f"aicomi_shape_{which}.rules").write_text(rules(which, walk.out, len(program.data)))
        print(which, len(walk.out), "bones,", sum(map(len, walk.out.values())), "channels")


main()
