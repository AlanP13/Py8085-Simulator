; 28_transfer_overlapping_blocks.asm
; Transfers 256 bytes from 3000H..30FFH to 3050H..314FH (overlapping)
; Must copy from the end backward.

        MVI C,0FFH           ; counter (255 -> plus the initial byte gives 256 total)
        LXI H,30FFH          ; source end
        LXI D,314FH          ; destination end

BACK:   MOV A,M
        STAX D
        DCX H
        DCX D
        DCR C
        JNZ BACK

        ; One byte remains when counter reaches 00? Depending on counter convention.
        ; If you want exactly 256 bytes, you can include a final copy here:
        MOV A,M
        STAX D

        HLT
