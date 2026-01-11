from __future__ import annotations

import re
from dataclasses import dataclass
from typing import Dict, List, Optional, Tuple

COMMENT_RE = re.compile(r"(;|//).*$")
LABEL_RE = re.compile(r"^\s*([A-Za-z_]\w*)\s*:\s*(.*)$")
ORG_RE = re.compile(r"^\s*ORG\s+(.+)$", re.IGNORECASE)

REG8 = {"A","B","C","D","E","H","L","M"}
REG16 = {"B","D","H","SP"}  # 8085 register pairs: BC, DE, HL, SP
REGPAIR_MAP = {"B":("B","C"), "D":("D","E"), "H":("H","L")}

@dataclass
class Instr:
    addr: int
    op: str
    args: List[str]
    raw: str

@dataclass
class Program:
    origin: int
    instrs: List[Instr]
    labels: Dict[str, int]

def _strip_comment(line: str) -> str:
    return COMMENT_RE.sub("", line).rstrip()

def _tokenize_args(arg_str: str) -> List[str]:
    arg_str = arg_str.strip()
    if not arg_str:
        return []
    # Split by comma, keep hex suffix forms like 7050H, 0FFH, etc.
    return [a.strip() for a in arg_str.split(",") if a.strip()]

def parse_number(tok: str) -> int:
    """
    Supports:
      - 7050H / 0FFH (hex with H suffix)
      - 0x7050 (hex)
      - 7050 (decimal)
      - 0A / FF / 1C (bare hex tokens, common in labs)
    """
    t = tok.strip().upper()

    if t.endswith("H"):
        return int(t[:-1], 16)

    if t.startswith("0X"):
        return int(t, 16)

    # bare hex like 0A, FF, 1C (reject if it's just digits -> treat as decimal)
    hex_chars = set("0123456789ABCDEF")
    if all(c in hex_chars for c in t) and any(c in "ABCDEF" for c in t):
        return int(t, 16)

    return int(t, 10)


def assemble(text: str, default_origin: int = 0x0000) -> Program:
    lines = text.splitlines()

    # PASS 1: labels + ORG tracking
    labels: Dict[str, int] = {}
    origin = default_origin
    pc = origin
    normalized: List[Tuple[int, str, str]] = []  # (pc, op, rest/raw)

    for raw in lines:
        line = _strip_comment(raw)
        if not line.strip():
            continue

        # handle label
        m = LABEL_RE.match(line)
        if m:
            label, after = m.group(1), m.group(2)
            labels[label.upper()] = pc
            line = after.strip()
            if not line:
                continue

        # ORG
        mo = ORG_RE.match(line)
        if mo:
            pc = parse_number(mo.group(1))
            if origin == default_origin:
                origin = pc
            continue

        # instruction
        parts = line.strip().split(None, 1)
        op = parts[0].upper()
        rest = parts[1] if len(parts) > 1 else ""
        normalized.append((pc, op, rest))
        pc += 1  # pseudo-size = 1 per instruction (we're simulating at instruction level)

    # PASS 2: build instr list
    instrs: List[Instr] = []
    for addr, op, rest in normalized:
        args = _tokenize_args(rest)
        instrs.append(Instr(addr=addr, op=op, args=args, raw=f"{op} {rest}".strip()))

    return Program(origin=origin, instrs=instrs, labels=labels)

def resolve_operand(token: str, labels: Dict[str, int]) -> str:
    t = token.strip()
    up = t.upper()
    if up in labels:
        return str(labels[up])
    return t
