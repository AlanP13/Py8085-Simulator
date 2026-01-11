; 07_add_block_using_dad.asm
; Adds a block of 8-bit numbers into a 16-bit sum using DAD

; 7050 = size (N)
; 7051... = data bytes
; result stored after block (LSB then MSB)

        XRA A
        LXI B,0000H         ; BC = addend (C will hold each byte)
        LXI D,0000H         ; DE = running 16-bit sum

        LXI H,7050H
        MOV A,M             ; A = counter (N)

REPEAT: INX H
        MOV C,M             ; C = current byte

        XCHG                ; HL <-> DE  (HL becomes sum)
        DAD B               ; HL = HL + BC
        XCHG                ; DE becomes updated sum again

        DCR A
        JNZ REPEAT

        INX H
        MOV M,E             ; store LSB
        INX H
        MOV M,D             ; store MSB
        HLT
