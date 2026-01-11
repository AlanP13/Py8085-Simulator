; 02_store_8bit_data_indirect.asm
; Stores 8-bit data into memory using indirect addressing

        LXI H,4000H
        MVI M,52H
        HLT
