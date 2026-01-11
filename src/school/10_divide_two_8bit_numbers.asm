; 10_divide_two_8bit_numbers.asm
; Divides two 8-bit numbers using repeated subtraction

; 7050 = dividend
; 7051 = divisor
; 7052 = quotient
; 7053 = remainder

        XRA A
        MOV C,A             ; C = quotient = 0
        LXI H,7050H
        MOV A,M             ; A = dividend
        INX H               ; point to divisor

REPEAT: CMP M               ; compare A (current remainder) with divisor
        JC  STOP            ; if A < divisor, stop
        SUB M               ; A = A - divisor
        INR C               ; quotient++
        JMP REPEAT

STOP:   INX H               ; 7052
        MOV M,C             ; store quotient
        INX H               ; 7053
        MOV M,A             ; store remainder
        HLT
