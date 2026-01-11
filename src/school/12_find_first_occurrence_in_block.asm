; 12_find_first_occurrence_in_block.asm
; Finds the first occurrence of a number in a block

; 7050 = target number
; 7051 = size (N)
; 7052... = data block
; D = 01H if found, 00H if not found (as in your notes)
; HL = FFFFH if not found (as in your notes)

        MVI D,00H
        LXI H,7050H
        MOV A,M             ; A = target
        INX H
        MOV C,M             ; C = size

REPEAT: INX H
        CMP M
        JNZ NOTFOUND
        MVI D,01H
        JMP STOP

NOTFOUND:
        DCR C
        JNZ REPEAT
        LXI H,0FFFFH        ; not found case

STOP:   HLT
