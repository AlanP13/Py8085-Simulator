from __future__ import annotations

import argparse
from pathlib import Path

from .assembler import assemble
from .cpu import CPU8085
from .assembler import parse_number

HELP = """Commands:
  load <path>               Load and assemble an .asm file
  run [max_steps]           Run until HLT/breakpoint (default max_steps=200000)
  step [n]                  Step 1 (or n) instructions
  regs                      Show registers + flags
  mem <addr> [len]          Dump memory (hex), e.g. mem 7050H 32
  setmem <addr> <byte>      Set memory byte, e.g. setmem 7050H 2A
  bp <addr>                 Toggle breakpoint at address
  bps                       List breakpoints
  pc <addr>                 Set PC
  reset                     Reset CPU + memory
  templates                 List asm files in ../src/school and ../src/personal
  loadtpl <school|personal> <name_part>
                            Load a template by fuzzy match, e.g. loadtpl school bubble
  help                      Show this help
  quit                      Exit
"""

def _find_repo_templates() -> dict:
    # simulator/ is sibling of src/
    base = Path(__file__).resolve().parents[2]
    school = base / "src" / "school"
    personal = base / "src" / "personal"
    return {"school": school, "personal": personal}

def list_templates():
    roots = _find_repo_templates()
    out = []
    for k, p in roots.items():
        out.append(f"[{k}] {p}")
        if p.exists():
            files = sorted(p.glob("*.asm"))
            for f in files:
                out.append(f"  - {f.name}")
        else:
            out.append("  (missing)")
    return "\n".join(out)

def fuzzy_load(kind: str, needle: str) -> Path:
    roots = _find_repo_templates()
    root = roots.get(kind.lower())
    if not root or not root.exists():
        raise FileNotFoundError(f"Template folder not found: {root}")
    needle_l = needle.lower()
    matches = [f for f in root.glob("*.asm") if needle_l in f.name.lower()]
    if not matches:
        raise FileNotFoundError(f"No match for '{needle}' in {root}")
    return matches[0]

def load_file(cpu: CPU8085, path: str):
    p = Path(path).expanduser().resolve()
    text = p.read_text(encoding="utf-8", errors="replace")
    prog = assemble(text, default_origin=0x0000)
    cpu.load_program(prog)
    return f"Loaded {p.name} (origin={cpu.PC:04X}, instrs={len(prog.instrs)})"

def repl():
    cpu = CPU8085()
    print("sim8085 — 8085-ish assembler+sim (subset) | type 'help'")
    while True:
        try:
            line = input("8085> ").strip()
        except (EOFError, KeyboardInterrupt):
            print()
            break
        if not line:
            continue

        parts = line.split()
        cmd = parts[0].lower()
        args = parts[1:]

        try:
            if cmd in ("quit","exit"):
                break
            elif cmd == "help":
                print(HELP)
            elif cmd == "reset":
                cpu.reset()
                print("OK reset")
            elif cmd == "templates":
                print(list_templates())
            elif cmd == "loadtpl":
                if len(args) < 2:
                    print("Usage: loadtpl <school|personal> <name_part>")
                    continue
                path = fuzzy_load(args[0], " ".join(args[1:]))
                print(load_file(cpu, str(path)))
            elif cmd == "load":
                if not args:
                    print("Usage: load <path>")
                    continue
                print(load_file(cpu, " ".join(args)))
            elif cmd == "run":
                max_steps = int(args[0]) if args else 200000
                print(cpu.run(max_steps=max_steps))
            elif cmd == "step":
                n = int(args[0]) if args else 1
                for _ in range(n):
                    msg = cpu.step()
                    if msg.startswith("BREAK") or cpu.halted:
                        print(msg)
                        break
                else:
                    print("OK")
            elif cmd == "regs":
                print(cpu.regs_dump())
            elif cmd == "mem":
                if not args:
                    print("Usage: mem <addr> [len]")
                    continue
                addr = parse_number(args[0])
                ln = int(args[1]) if len(args) > 1 else 16
                print(cpu.mem_dump(addr, ln))
            elif cmd == "setmem":
                if len(args) != 2:
                    print("Usage: setmem <addr> <byte>")
                    continue
                addr = parse_number(args[0])
                b = parse_number(args[1]) & 0xFF
                cpu.mem[addr] = b
                print("OK")
            elif cmd == "setmems":
                if len(args) < 2:
                    print("Usage: setmems <addr> <b1> <b2> ...")
                    continue
                addr = parse_number(args[0]) & 0xFFFF
                bytes_in = [parse_number(x) & 0xFF for x in args[1:]]
                for i, b in enumerate(bytes_in):
                    cpu.mem[(addr + i) & 0xFFFF] = b
                print(f"OK wrote {len(bytes_in)} bytes")
            elif cmd == "bp":
                if len(args) != 1:
                    print("Usage: bp <addr>")
                    continue
                addr = parse_number(args[0]) & 0xFFFF
                if addr in cpu.breakpoints:
                    cpu.breakpoints.remove(addr)
                    print(f"bp cleared @ {addr:04X}")
                else:
                    cpu.breakpoints.add(addr)
                    print(f"bp set @ {addr:04X}")
            elif cmd == "bps":
                if not cpu.breakpoints:
                    print("(none)")
                else:
                    print("Breakpoints:", ", ".join(f"{b:04X}" for b in sorted(cpu.breakpoints)))
            elif cmd == "pc":
                if len(args) != 1:
                    print("Usage: pc <addr>")
                    continue
                cpu.PC = parse_number(args[0]) & 0xFFFF
                cpu.halted = False
                print(f"PC={cpu.PC:04X}")
            else:
                print("Unknown command. type 'help'")
        except Exception as e:
            print(f"ERR: {e}")

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--load", help="Load an asm file then enter REPL")
    ns = ap.parse_args()

    if ns.load:
        cpu = CPU8085()
        print(load_file(cpu, ns.load))
        print(cpu.regs_dump())
        # Enter interactive after load
        repl()
    else:
        repl()
