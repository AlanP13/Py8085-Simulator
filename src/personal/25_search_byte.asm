; 25_search_byte.asm
; Searches for byte in C in 50-byte list starting at 2000H
; If found: stores address in 2200H-2201H
; If not found: stores 0000H

        LXI H,2000H
        MVI B,32H            ; 50 decimal

BACK:   MOV A,M
        CMP C
        JZ  FOUND

        INX H
        DCR B
        JNZ BACK

        LXI H,0000H
        SHLD 2200H
        JMP END

FOUND:  SHLD 2200H

END:    HLT
