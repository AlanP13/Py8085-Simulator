; 06_add_block_of_bcd_numbers.asm
; Adds a block of BCD numbers

; 7050 = size (N)
; 7051... = BCD data
; result stored after block (LSB, MSB)

        XRA A
        MOV B,A             ; B = MSB (carry accumulator)
        LXI H,7050H
        MOV C,M             ; C = counter

REPEAT: INX H
        ADD M
        JNC AHEAD
        INR B
AHEAD:  DAA                 ; decimal adjust after each add
        DCR C
        JNZ REPEAT

        INX H
        MOV M,A             ; store LSB
        INX H
        MOV A,B
        DAA                 ; adjust MSB as BCD as well
        MOV M,A             ; store MSB
        HLT
