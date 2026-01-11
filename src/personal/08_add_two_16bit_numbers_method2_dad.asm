; 08_add_two_16bit_numbers_method2_dad.asm
; Adds 16-bit number at 4000H-4001H to 4002H-4003H using DAD
; Stores result at 4004H-4005H

        LHLD 4000H
        XCHG                ; DE = first number
        LHLD 4002H          ; HL = second number
        DAD D               ; HL = HL + DE
        SHLD 4004H
        HLT
