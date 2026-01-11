; 18_left_shift_16bit_by1.asm
; Shifts 16-bit value left by 1 bit (data in HL)
; Uses DAD H (HL = HL + HL) => left shift by 1

        DAD H
        HLT
