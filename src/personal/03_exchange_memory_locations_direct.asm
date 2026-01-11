; 03_exchange_memory_locations_direct.asm
; Exchanges contents of 2000H and 4000H using direct addressing

        LDA 2000H
        MOV B,A
        LDA 4000H
        STA 2000H
        MOV A,B
        STA 4000H
        HLT
