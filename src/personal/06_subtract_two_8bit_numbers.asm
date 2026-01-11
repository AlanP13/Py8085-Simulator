; 06_subtract_two_8bit_numbers.asm
; Subtracts (4001H) from (4000H), stores result at 4002H

        LXI H,4000H
        MOV A,M
        INX H
        SUB M
        INX H
        MOV M,A
        HLT
