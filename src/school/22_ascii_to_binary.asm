; 22_ascii_to_binary.asm
; Converts two ASCII hex digits (e.g., '3','F') into one byte

; 7050 = ASCII digit 1 (low nibble in your sheet)
; 7051 = ASCII digit 2 (high nibble)
; 7052 = output byte

        LXI H,7050H
        MOV A,M
        SUI 30H             ; '0' -> 0
        CPI 0AH
        JC  NUM1
        SUI 07H             ; 'A'..'F' adjustment
NUM1:   MOV B,A             ; save low nibble

        INX H
        MOV A,M
        SUI 30H
        CPI 0AH
        JC  NUM2
        SUI 07H
NUM2:   RRC
        RRC
        RRC
        RRC                 ; move to high nibble position

        ADD B
        STA 7052H
        HLT
