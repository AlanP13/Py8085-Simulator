; 14_count_even_and_odd_in_block.asm
; Counts even and odd numbers in a block

; 7050 = size (N)
; 7051... = data block
; store results after the block:
;   (after block)   = odd count
;   (after block+1) = even count

        XRA A
        MOV D,A             ; D = odd count
        MOV E,A             ; E = even count

        LXI H,7050H
        MOV C,M             ; C = size

REPEAT: INX H
        MOV A,M
        RRC                 ; LSB -> CY
        JNC EVEN
        INR D               ; odd
        JMP AHEAD
EVEN:   INR E               ; even
AHEAD:  DCR C
        JNZ REPEAT

        INX H
        MOV M,D             ; store odd count
        INX H
        MOV M,E             ; store even count
        HLT
