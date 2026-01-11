from __future__ import annotations

from dataclasses import dataclass, field
from typing import Dict, List, Optional, Set, Tuple

from .assembler import Program, parse_number, resolve_operand, REGPAIR_MAP

def _u8(x: int) -> int:
    return x & 0xFF

def _u16(x: int) -> int:
    return x & 0xFFFF

@dataclass
class Flags:
    Z: int = 0  # zero
    S: int = 0  # sign
    P: int = 0  # parity
    CY: int = 0 # carry
    AC: int = 0 # aux carry (not fully used here)

    def as_byte(self) -> int:
        # 8085 flag register format: S Z 0 AC 0 P 1 CY
        return (
            (self.S << 7) |
            (self.Z << 6) |
            (self.AC << 4) |
            (self.P << 2) |
            (1 << 1) |
            (self.CY)
        )

    def set_szp(self, value: int):
        v = _u8(value)
        self.Z = 1 if v == 0 else 0
        self.S = 1 if (v & 0x80) else 0
        # parity: 1 if even number of 1 bits
        ones = bin(v).count("1")
        self.P = 1 if (ones % 2 == 0) else 0

@dataclass
class CPU8085:
    mem: bytearray = field(default_factory=lambda: bytearray(65536))
    reg: Dict[str, int] = field(default_factory=lambda: {r: 0 for r in ["A","B","C","D","E","H","L"]})
    flags: Flags = field(default_factory=Flags)
    SP: int = 0xFFFE
    PC: int = 0x0000

    halted: bool = False

    instr_map: Dict[int, Tuple[str, List[str]]] = field(default_factory=dict)
    pc_to_index: Dict[int, int] = field(default_factory=dict)
    labels: Dict[str, int] = field(default_factory=dict)
    breakpoints: Set[int] = field(default_factory=set)

    def reset(self):
        self.mem[:] = b"\x00" * 65536
        for k in self.reg:
            self.reg[k] = 0
        self.flags = Flags()
        self.SP = 0xFFFE
        self.PC = 0x0000
        self.halted = False
        self.instr_map.clear()
        self.pc_to_index.clear()
        self.labels.clear()
        self.breakpoints.clear()

    def load_program(self, prog: Program):
        self.instr_map = {ins.addr: (ins.op, ins.args) for ins in prog.instrs}
        self.pc_to_index = {ins.addr: i for i, ins in enumerate(prog.instrs)}
        self.labels = prog.labels
        self.PC = prog.origin
        self.halted = False

    # --- Helpers (register pairs, memory via M) ---
    def _hl(self) -> int:
        return (self.reg["H"] << 8) | self.reg["L"]

    def _set_hl(self, v: int):
        v = _u16(v)
        self.reg["H"] = (v >> 8) & 0xFF
        self.reg["L"] = v & 0xFF

    def _read_r8(self, r: str) -> int:
        r = r.upper()
        if r == "M":
            return self.mem[self._hl()]
        return self.reg[r]

    def _write_r8(self, r: str, v: int):
        r = r.upper()
        v = _u8(v)
        if r == "M":
            self.mem[self._hl()] = v
        else:
            self.reg[r] = v

    def _get_rp(self, rp: str) -> int:
        rp = rp.upper()
        if rp == "SP":
            return self.SP
        hi, lo = REGPAIR_MAP[rp]  # B->BC, D->DE, H->HL
        return (self.reg[hi] << 8) | self.reg[lo]

    def _set_rp(self, rp: str, v: int):
        rp = rp.upper()
        v = _u16(v)
        if rp == "SP":
            self.SP = v
            return
        hi, lo = REGPAIR_MAP[rp]
        self.reg[hi] = (v >> 8) & 0xFF
        self.reg[lo] = v & 0xFF

    def _push(self, v16: int):
        v16 = _u16(v16)
        self.SP = _u16(self.SP - 1)
        self.mem[self.SP] = (v16 >> 8) & 0xFF
        self.SP = _u16(self.SP - 1)
        self.mem[self.SP] = v16 & 0xFF

    def _pop(self) -> int:
        lo = self.mem[self.SP]
        self.SP = _u16(self.SP + 1)
        hi = self.mem[self.SP]
        self.SP = _u16(self.SP + 1)
        return (hi << 8) | lo

    # --- Flagged arithmetic ---
    def _add(self, x: int, carry: int = 0):
        a = self.reg["A"]
        res = a + _u8(x) + carry
        self.flags.CY = 1 if res > 0xFF else 0
        self.reg["A"] = _u8(res)
        self.flags.set_szp(self.reg["A"])

    def _sub(self, x: int, borrow: int = 0):
        a = self.reg["A"]
        res = a - _u8(x) - borrow
        self.flags.CY = 1 if res < 0 else 0  # in 8085, CY used as borrow
        self.reg["A"] = _u8(res)
        self.flags.set_szp(self.reg["A"])

    def _cmp(self, x: int):
        a = self.reg["A"]
        res = a - _u8(x)
        self.flags.CY = 1 if res < 0 else 0
        self.flags.set_szp(_u8(res))

    def _daa(self):
        # Practical DAA for many student programs (BCD add)
        a = self.reg["A"]
        correction = 0
        cy = self.flags.CY

        if (a & 0x0F) > 9:
            correction |= 0x06
        if (a > 0x99) or cy:
            correction |= 0x60

        res = a + correction
        self.flags.CY = 1 if res > 0xFF else 0
        self.reg["A"] = _u8(res)
        self.flags.set_szp(self.reg["A"])

    # --- Execution ---
    def step(self) -> str:
        if self.halted:
            return "HLT"

        if self.PC in self.breakpoints:
            return f"BREAK @ {self.PC:04X}"

        if self.PC not in self.instr_map:
            self.halted = True
            return f"NO_INSTR @ {self.PC:04X} (halt)"

        op, args = self.instr_map[self.PC]
        raw_args = [resolve_operand(a, self.labels) for a in args]
        self._exec(op, raw_args)
        return f"{self.PC:04X}: {op} {', '.join(args)}"

    def run(self, max_steps: int = 200000) -> str:
        steps = 0
        while not self.halted and steps < max_steps:
            if self.PC in self.breakpoints:
                return f"BREAK @ {self.PC:04X}"
            self.step()
            steps += 1
        if steps >= max_steps:
            return f"STOP (max_steps={max_steps})"
        return "HALT"

    def _jump(self, addr: int):
        self.PC = _u16(addr)

    def _next(self):
        self.PC = _u16(self.PC + 1)

    def _exec(self, op: str, args: List[str]):
        op = op.upper()

        # --- pseudo op ---
        if op == "ORG":
            self._jump(parse_number(args[0]))
            return

        # --- control ---
        if op == "HLT":
            self.halted = True
            return

        if op == "JMP":
            self._jump(parse_number(args[0]))
            return
        if op == "JZ":
            if self.flags.Z == 1:
                self._jump(parse_number(args[0])); return
            self._next(); return
        if op == "JNZ":
            if self.flags.Z == 0:
                self._jump(parse_number(args[0])); return
            self._next(); return
        if op == "JC":
            if self.flags.CY == 1:
                self._jump(parse_number(args[0])); return
            self._next(); return
        if op == "JNC":
            if self.flags.CY == 0:
                self._jump(parse_number(args[0])); return
            self._next(); return

        if op == "CALL":
            ret = _u16(self.PC + 1)
            self._push(ret)
            self._jump(parse_number(args[0]))
            return
        if op == "RET":
            self._jump(self._pop())
            return

        # --- data movement ---
        if op == "MOV":
            dst, src = args[0], args[1]
            self._write_r8(dst, self._read_r8(src))
            self._next(); return

        if op == "MVI":
            r, imm = args[0], parse_number(args[1])
            self._write_r8(r, imm)
            self._next(); return

        if op == "LXI":
            rp, imm = args[0].upper(), parse_number(args[1])
            self._set_rp(rp, imm)
            self._next(); return

        if op == "LDA":
            addr = parse_number(args[0])
            self.reg["A"] = self.mem[addr]
            self._next(); return

        if op == "STA":
            addr = parse_number(args[0])
            self.mem[addr] = self.reg["A"]
            self._next(); return

        if op == "LHLD":
            addr = parse_number(args[0])
            lo = self.mem[addr]
            hi = self.mem[_u16(addr + 1)]
            self.reg["L"] = lo
            self.reg["H"] = hi
            self._next(); return

        if op == "SHLD":
            addr = parse_number(args[0])
            self.mem[addr] = self.reg["L"]
            self.mem[_u16(addr + 1)] = self.reg["H"]
            self._next(); return

        if op == "LDAX":
            rp = args[0].upper()
            addr = self._get_rp(rp)
            self.reg["A"] = self.mem[addr]
            self._next(); return

        if op == "STAX":
            rp = args[0].upper()
            addr = self._get_rp(rp)
            self.mem[addr] = self.reg["A"]
            self._next(); return

        if op == "XCHG":
            # swap HL and DE
            h, l = self.reg["H"], self.reg["L"]
            self.reg["H"], self.reg["L"] = self.reg["D"], self.reg["E"]
            self.reg["D"], self.reg["E"] = h, l
            self._next(); return

        # --- register pair ops ---
        if op == "INX":
            rp = args[0].upper()
            self._set_rp(rp, self._get_rp(rp) + 1)
            self._next(); return

        if op == "DCX":
            rp = args[0].upper()
            self._set_rp(rp, self._get_rp(rp) - 1)
            self._next(); return

        if op == "DAD":
            rp = args[0].upper()
            hl = self._hl()
            addv = self._get_rp(rp)
            res = hl + addv
            self.flags.CY = 1 if res > 0xFFFF else 0
            self._set_hl(res)
            self._next(); return

        # --- arithmetic / logic ---
        if op == "XRA":
            # XRA r or XRA A (common "XRA A" to clear A)
            src = args[0].upper() if args else "A"
            self.reg["A"] = _u8(self.reg["A"] ^ self._read_r8(src))
            self.flags.CY = 0
            self.flags.set_szp(self.reg["A"])
            self._next(); return

        if op == "ADD":
            self._add(self._read_r8(args[0]), carry=0)
            self._next(); return

        if op == "ADC":
            self._add(self._read_r8(args[0]), carry=self.flags.CY)
            self._next(); return

        if op == "ADI":
            self._add(parse_number(args[0]), carry=0)
            self._next(); return

        if op == "SUB":
            self._sub(self._read_r8(args[0]), borrow=0)
            self._next(); return

        if op == "SBB":
            self._sub(self._read_r8(args[0]), borrow=self.flags.CY)
            self._next(); return

        if op == "SUI":
            self._sub(parse_number(args[0]), borrow=0)
            self._next(); return

        if op == "ANI":
            self.reg["A"] = _u8(self.reg["A"] & parse_number(args[0]))
            self.flags.CY = 0
            self.flags.set_szp(self.reg["A"])
            self._next(); return

        if op == "CPI":
            self._cmp(parse_number(args[0]))
            self._next(); return

        if op == "CMP":
            self._cmp(self._read_r8(args[0]))
            self._next(); return

        if op == "INR":
            r = args[0].upper()
            v = _u8(self._read_r8(r) + 1)
            self._write_r8(r, v)
            self.flags.set_szp(v)
            self._next(); return

        if op == "DCR":
            r = args[0].upper()
            v = _u8(self._read_r8(r) - 1)
            self._write_r8(r, v)
            self.flags.set_szp(v)
            self._next(); return

        # --- rotates & misc ---
        if op == "RRC":
            a = self.reg["A"]
            self.flags.CY = a & 1
            self.reg["A"] = _u8((a >> 1) | (self.flags.CY << 7))
            self._next(); return

        if op == "RAR":
            a = self.reg["A"]
            new_cy = a & 1
            self.reg["A"] = _u8((a >> 1) | (self.flags.CY << 7))
            self.flags.CY = new_cy
            self._next(); return

        if op == "RLC":
            a = self.reg["A"]
            self.flags.CY = 1 if (a & 0x80) else 0
            self.reg["A"] = _u8(((a << 1) & 0xFF) | self.flags.CY)
            self._next(); return

        if op == "CMA":
            self.reg["A"] = _u8(~self.reg["A"])
            self._next(); return

        if op == "DAA":
            self._daa()
            self._next(); return

        if op == "STC":
            self.flags.CY = 1
            self._next(); return

        if op == "CMC":
            self.flags.CY = 0 if self.flags.CY else 1
            self._next(); return

        if op == "PUSH":
            rp = args[0].upper()
            if rp == "PSW":
                v = (self.reg["A"] << 8) | self.flags.as_byte()
                self._push(v)
            else:
                v = self._get_rp(rp)
                self._push(v)
            self._next(); return

        if op == "POP":
            rp = args[0].upper()
            v = self._pop()
            if rp == "PSW":
                self.reg["A"] = (v >> 8) & 0xFF
                f = v & 0xFF
                self.flags.S = 1 if (f & 0x80) else 0
                self.flags.Z = 1 if (f & 0x40) else 0
                self.flags.AC = 1 if (f & 0x10) else 0
                self.flags.P = 1 if (f & 0x04) else 0
                self.flags.CY = 1 if (f & 0x01) else 0
            else:
                self._set_rp(rp, v)
            self._next(); return

        # If we reach here: unsupported op
        self.halted = True
        raise NotImplementedError(f"Unsupported opcode: {op} {args}")

    # --- inspection helpers ---
    def regs_dump(self) -> str:
        hl = self._hl()
        de = (self.reg["D"] << 8) | self.reg["E"]
        bc = (self.reg["B"] << 8) | self.reg["C"]
        return (
            f"A={self.reg['A']:02X}  B={self.reg['B']:02X} C={self.reg['C']:02X}  "
            f"D={self.reg['D']:02X} E={self.reg['E']:02X}  H={self.reg['H']:02X} L={self.reg['L']:02X}\n"
            f"BC={bc:04X} DE={de:04X} HL={hl:04X} SP={self.SP:04X} PC={self.PC:04X}\n"
            f"FLAGS: S={self.flags.S} Z={self.flags.Z} P={self.flags.P} CY={self.flags.CY}"
        )

    def mem_dump(self, addr: int, length: int = 16) -> str:
        addr = _u16(addr)
        end = _u16(addr + length)
        chunk = self.mem[addr:addr+length]
        hexs = " ".join(f"{b:02X}" for b in chunk)
        return f"{addr:04X}: {hexs}"
