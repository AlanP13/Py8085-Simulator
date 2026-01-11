; 16_transfer_block_reverse_order.asm
; Copies a block in reverse order to another location

; 7050 = size (N)
; 7051... = source block
; destination starts at 7061

        LXI H,7050H
        MOV C,M             ; C = size
        MVI B,00H

        DAD B               ; HL = 7050 + BC -> points to last source element
        XCHG                ; DE = source pointer (last element)

        LXI H,7061H         ; HL = destination pointer

REPEAT: LDAX D              ; get source byte (from end)
        MOV M,A             ; store to destination
        DCX D               ; move backward in source
        INX H               ; move forward in destination
        DCR C
        JNZ REPEAT

        HLT
