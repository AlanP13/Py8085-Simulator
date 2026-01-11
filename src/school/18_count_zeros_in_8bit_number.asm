; 18_count_zeros_in_8bit_number.asm
; Counts number of zeros in an 8-bit number

; 7050 = number
; result stored at 7051

        LXI H,7050H
        MOV A,M
        MVI B,00H           ; zero counter
        MVI C,08H           ; 8 bits

REPEAT: RRC
        JC  SKIP            ; if bit = 1, skip
        INR B               ; else zero found
SKIP:   DCR C
        JNZ REPEAT

        INX H
        MOV M,B
        HLT
