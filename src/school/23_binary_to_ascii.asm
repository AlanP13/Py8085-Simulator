; 23_binary_to_ascii.asm
; Converts a byte into two ASCII hex digits

; 7050 = input byte
; 7051 = ASCII low nibble
; 7052 = ASCII high nibble

        LXI H,7050H
        MOV A,M
        MOV B,A             ; keep original

        ; low nibble
        ANI 0FH
        CPI 0AH
        JC  LOWNUM
        ADI 07H
LOWNUM: ADI 30H
        INX H
        MOV M,A             ; store ASCII low nibble

        ; high nibble
        MOV A,B
        RRC
        RRC
        RRC
        RRC
        ANI 0FH
        CPI 0AH
        JC  HIGHNUM
        ADI 07H
HIGHNUM:ADI 30H
        INX H
        MOV M,A             ; store ASCII high nibble

        HLT
