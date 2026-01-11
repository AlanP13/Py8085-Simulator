; 08_subtract_absolute_difference.asm
; Subtracts two numbers and stores absolute difference

; 7050 = first number
; 7051 = second number
; result stored at 7052

        LXI H,7050H
        MOV A,M
        INX H
        SUB M               ; A = (7050) - (7051)
        JC  AHEAD           ; if borrow, take 2's complement to make it positive
        JMP STORE

AHEAD:  CMA
        ADI 01H

STORE:  INX H
        MOV M,A
        HLT
