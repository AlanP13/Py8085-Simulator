; 14_unpack_bcd.asm
; Unpacks packed BCD byte into two digits
; 4200H = packed BCD
; 4300H = LSD (lower digit)
; 4301H = MSD (higher digit)

        LDA 4200H
        ANI 0FH
        STA 4300H           ; store lower digit

        LDA 4200H
        ANI F0H
        RRC
        RRC
        RRC
        RRC                 ; shift upper nibble down
        STA 4301H           ; store higher digit
        HLT
