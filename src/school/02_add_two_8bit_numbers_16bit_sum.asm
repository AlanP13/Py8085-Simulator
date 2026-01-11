; 02_add_two_8bit_numbers_16bit_sum.asm
; Adds two 8-bit numbers, stores 16-bit result

; 7050 = first number
; 7051 = second number
; 7052 = LSB result
; 7053 = MSB result

        LXI H,7050H
        MVI C,00H       ; C = MSB (carry)
        MOV A,M
        INX H
        ADD M
        JNC AHEAD
        INR C
AHEAD:  STA 7052H
        MOV A,C
        STA 7053H
        HLT
