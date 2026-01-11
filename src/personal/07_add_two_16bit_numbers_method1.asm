; 07_add_two_16bit_numbers_method1.asm
; Adds 16-bit number at 4000H-4001H to 4002H-4003H
; Stores result at 4004H-4005H

        LHLD 4000H          ; HL = first number (LSB at 4000H)
        XCHG                ; DE = first number
        LHLD 4002H          ; HL = second number

        MOV A,E             ; low byte add
        ADD L
        MOV L,A

        MOV A,D             ; high byte add with carry
        ADC H
        MOV H,A

        SHLD 4004H
        HLT
