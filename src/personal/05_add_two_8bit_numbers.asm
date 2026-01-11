; 05_add_two_8bit_numbers.asm
; Adds numbers at 4000H and 4001H, stores result at 4002H

        LXI H,4000H
        MOV A,M
        INX H
        ADD M
        INX H
        MOV M,A
        HLT
