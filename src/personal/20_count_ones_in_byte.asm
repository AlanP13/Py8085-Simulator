; 20_count_ones_in_byte.asm
; Counts number of 1 bits in a byte
; Assumes byte is in D (per your snippet) and result count stored in B

        MVI B,00H           ; count = 0
        MVI C,08H           ; 8 bits

BACK:   MOV A,D
        RAR                 ; bit -> CY
        MOV D,A
        JNC SKIP
        INR B
SKIP:   DCR C
        JNZ BACK
        HLT
