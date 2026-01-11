; 21_sort_ascending.asm
; Sorts 10 numbers starting at 2200H in ascending order (bubble sort)

        MVI B,09H            ; outer loop counter

START:  LXI H,2200H
        MVI C,09H            ; inner loop counter

BACK:   MOV A,M
        INX H
        CMP M
        JC  SKIP
        JZ  SKIP

        MOV D,M
        MOV M,A
        DCX H
        MOV M,D
        INX H

SKIP:   DCR C
        JNZ BACK

        DCR B
        JNZ START

        HLT
