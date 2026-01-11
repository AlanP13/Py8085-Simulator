; 11_split_nibbles_and_multiply.asm
; Separates low/high nibbles of an 8-bit number and multiplies them (repeated add)

; 7050 = input byte
; 7051 = low nibble
; 7052 = high nibble
; 7053 = product LSB
; 7054 = product MSB

        LXI H,7050H
        MOV A,M
        MOV B,M

        ANI 0FH             ; low nibble
        INX H               ; 7051
        MOV M,A

        MOV A,B             ; high nibble extraction
        RRC
        RRC
        RRC
        RRC
        ANI 0FH
        INX H               ; 7052
        MOV M,A

        DCX H               ; back to 7051 (low nibble)
        XRA A
        MOV B,A             ; MSB = 0
        MOV C,M             ; counter = low nibble
        INX H               ; point to high nibble at 7052

REPEAT: ADD M               ; add high nibble
        JNC AHEAD
        INR B
AHEAD:  DCR C
        JNZ REPEAT

        INX H               ; 7053
        MOV M,A             ; store LSB
        INX H               ; 7054
        MOV M,B             ; store MSB
        HLT
