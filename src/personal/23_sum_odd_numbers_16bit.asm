; 23_sum_odd_numbers_16bit.asm
; Sums odd numbers in list (16-bit sum)
; 2200H = count
; 2201H = list
; result: 2300H = LSB, 2301H = MSB

        LDA 2200H
        MOV C,A
        LXI H,2201H

        MVI E,00H            ; sum low
        MVI D,00H            ; sum high

BACK:   MOV A,M
        ANI 01H
        JZ  SKIP             ; skip even

        MOV A,E
        ADD M
        MOV E,A
        JNC SKIP
        INR D

SKIP:   INX H
        DCR C
        JNZ BACK

        MOV A,E
        STA 2300H
        MOV A,D
        STA 2301H
        HLT
