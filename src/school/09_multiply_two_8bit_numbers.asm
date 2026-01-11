; 09_multiply_two_8bit_numbers.asm
; Multiplies two 8-bit numbers using repeated addition

; 7050 = multiplicand (used as counter)
; 7051 = multiplier
; 7052 = LSB result
; 7053 = MSB result

        XRA A
        MOV B,A             ; MSB
        LXI H,7050H
        MOV C,M             ; counter = first number
        INX H               ; point to second number

REPEAT: ADD M               ; add second number to A
        JNC AHEAD
        INR B
AHEAD:  DCR C
        JNZ REPEAT

        INX H               ; 7052
        MOV M,A             ; store LSB
        INX H               ; 7053
        MOV M,B             ; store MSB
        HLT
