; 04_add_two_4byte_numbers.asm
; Adds two 4-byte numbers

        STC
        CMC             ; Clear carry

        LXI H,7050H     ; First number
        LXI D,7060H     ; Second number
        LXI B,7070H     ; Result
        MVI A,04H       ; 4 bytes counter
        STA 704FH

REPEAT: LDAX D
        ADC M
        STAX B

        INX H
        INX D
        INX B

        LDA 704FH
        DCR A
        STA 704FH
        JNZ REPEAT

        JNC SKIP
        MVI A,01H
        STAX B
SKIP:   HLT
