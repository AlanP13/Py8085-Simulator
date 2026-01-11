; 05_add_two_8bit_bcd_numbers.asm
; Adds two BCD numbers

; 7050 = first
; 7051 = second
; 7052 = LSB
; 7053 = MSB

        LXI H,7050H
        MVI C,00H
        MOV A,M
        INX H
        ADD M
        DAA
        JNC AHEAD
        INR C
AHEAD:  INX H
        MOV M,A
        INX H
        MOV M,C
        HLT
