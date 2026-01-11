; 27_separate_even_numbers.asm
; Copies even numbers from a 50-byte list into another list
;
; 2200H = source list start (50 numbers)
; 2300H = destination list start

        LXI H,2200H
        LXI D,2300H
        MVI C,32H            ; 50 numbers

BACK:   MOV A,M
        ANI 01H
        JNZ SKIP             ; odd -> skip

        MOV A,M
        STAX D               ; store even number
        INX D

SKIP:   INX H
        DCR C
        JNZ BACK

        HLT
