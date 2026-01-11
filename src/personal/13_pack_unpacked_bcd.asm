; 13_pack_unpacked_bcd.asm
; Packs two unpacked BCD digits into one byte
; 4200H = least significant digit (0-9)
; 4201H = most significant digit (0-9)
; 4300H = packed BCD result

        LDA 4201H
        RLC
        RLC
        RLC
        RLC                 ; move MSD into upper nibble
        ANI F0H
        MOV C,A

        LDA 4200H
        ANI 0FH
        ADD C
        STA 4300H
        HLT
