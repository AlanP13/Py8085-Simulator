; 17_reverse_block_in_place.asm
; Reverses a block of 10 bytes in place (7050..7059)

        MVI C,05H           ; only 5 swaps needed
        LXI H,7050H
        LXI D,7059H

REPEAT: LDAX D              ; A = last
        MOV B,A
        MOV A,M             ; A = first
        STAX D              ; last = first
        MOV M,B             ; first = last

        INX H
        DCX D
        DCR C
        JNZ REPEAT

        HLT
