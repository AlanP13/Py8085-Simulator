; 10_subtract_two_16bit_numbers.asm
; Subtracts 16-bit number at 4002H-4003H from 4000H-4001H
; Stores result at 4004H-4005H

        LHLD 4000H
        XCHG                ; DE = first number
        LHLD 4002H          ; HL = second number

        MOV A,E
        SUB L
        MOV L,A

        MOV A,D
        SBB H
        MOV H,A

        SHLD 4004H
        HLT
