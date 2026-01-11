; 09_add_two_memory_locations_store_16bit.asm
; Adds 8-bit values at 4000H and 4001H
; Stores 16-bit result at 4002H (LSB) and 4003H (MSB)

        LXI H,4000H
        MOV A,M
        INX H
        ADD M
        INX H
        MOV M,A             ; store LSB at 4002H

        MVI A,00H
        ADC A               ; add carry into A (A becomes 00 or 01)
        INX H
        MOV M,A             ; store MSB at 4003H
        HLT
