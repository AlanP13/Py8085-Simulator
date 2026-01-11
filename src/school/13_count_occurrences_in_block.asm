; 13_count_occurrences_in_block.asm
; Counts how many times a number occurs in a block

; 7050 = target
; 7051 = size (N)
; 7052... = data block
; D = count result

        MVI D,00H
        LXI H,7050H
        MOV A,M             ; A = target
        INX H
        MOV C,M             ; counter = size

REPEAT: INX H
        CMP M
        JNZ SKIP
        INR D               ; found -> increment count
SKIP:   DCR C
        JNZ REPEAT
        HLT
