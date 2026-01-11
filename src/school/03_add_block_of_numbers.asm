; 03_add_block_of_numbers.asm
; Adds a block of numbers

; 7050 = size
; 7051... = data
; result stored after block (LSB, MSB)

        XRA A
        MOV B,A         ; MSB
        LXI H,7050H
        MOV C,M         ; counter

REPEAT: INX H
        ADD M
        JNC AHEAD
        INR B
AHEAD:  DCR C
        JNZ REPEAT

        INX H
        MOV M,A         ; store LSB
        INX H
        MOV M,B         ; store MSB
        HLT
