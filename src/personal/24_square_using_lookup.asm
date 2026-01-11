; 24_square_using_lookup.asm
; Squares numbers using lookup table
; 6100H = source list
; 6200H = lookup table (index = number)
; 7000H = result list

        LXI H,6200H          ; lookup table
        LXI D,6100H          ; source
        LXI B,7000H          ; destination

BACK:   LDAX D               ; get number
        MOV L,A              ; index into table
        MOV A,M              ; get square
        STAX B               ; store result

        INX D
        INX B

        MOV A,C
        CPI 05H              ; assume 5 numbers
        JNZ BACK

        HLT
