; 15_exchange_two_memory_blocks.asm
; Exchanges two 5-byte blocks

; Block1: 7050..7054
; Block2: 7060..7064
; C = 05 counter

        LXI H,7050H
        LXI D,7060H
        MVI C,05H

REPEAT: MOV B,M             ; temp = block1 byte
        LDAX D              ; A = block2 byte
        MOV M,A             ; block1 <- block2
        MOV A,B             ; A = old block1
        STAX D              ; block2 <- old block1

        INX H
        INX D
        DCR C
        JNZ REPEAT

        HLT
