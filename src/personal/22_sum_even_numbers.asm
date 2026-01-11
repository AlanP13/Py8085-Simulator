; 22_sum_even_numbers.asm
; Sums even numbers in list
; 2200H = count
; 2201H = list start
; result stored at 2210H (8-bit)

        LDA 2200H
        MOV C,A
        MVI B,00H            ; sum = 0
        LXI H,2201H

BACK:   MOV A,M
        ANI 01H
        JNZ SKIP             ; skip odd

        MOV A,B
        ADD M
        MOV B,A

SKIP:   INX H
        DCR C
        JNZ BACK

        MOV A,B
        STA 2210H
        HLT
