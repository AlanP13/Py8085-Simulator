; 20_palindrome_4byte_hex.asm
; Checks if 4-byte number is palindrome

; 7050..7053 = number
; 7060 = 00 if palindrome, FF if not

        XRA A
        STA 7060H           ; assume palindrome

        LXI H,7050H
        LXI D,7053H
        MVI C,02H           ; only 2 comparisons

REPEAT: MOV A,M
        RRC
        RRC
        RRC
        RRC                 ; reverse nibble order
        MOV B,A

        LDAX D
        CMP B
        JZ  OK

        MVI A,0FFH
        STA 7060H
        JMP STOP

OK:     INX H
        DCX D
        DCR C
        JNZ REPEAT

STOP:   HLT
