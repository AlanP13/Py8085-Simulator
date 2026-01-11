; 04_exchange_memory_locations_indirect.asm
; Exchanges contents of 2000H and 4000H using indirect addressing

        LXI H,2000H
        LXI D,4000H

        MOV B,M
        LDAX D
        MOV M,A
        MOV A,B
        STAX D
        HLT
