; 16_right_shift_8bit_by4.asm
; Shifts an 8-bit value right by 4 bits (data in C)

        MOV A,C
        RAR
        RAR
        RAR
        RAR
        MOV C,A
        HLT
