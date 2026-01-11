; 19_bubble_sort_block.asm
; Bubble sorts a block of numbers in ascending order

; 7050 = size (N)
; 7051... = data

        LXI H,7050H
        MOV C,M             ; outer loop count
        DCR C

OUTER:  LXI H,7051H
        MOV D,C             ; inner loop count

INNER:  MOV A,M
        MOV B,M
        INX H
        CMP M
        JC  NOSWAP

        ; swap
        MOV A,M
        MOV M,B
        DCX H
        MOV M,A
        INX H

NOSWAP: DCR D
        JNZ INNER

        DCR C
        JNZ OUTER

        HLT
