; 17_right_shift_16bit_by1.asm
; Shifts a 16-bit value right by 1 bit (data in BC)

        MOV A,B
        RAR
        MOV B,A

        MOV A,C
        RAR
        MOV C,A

        HLT
