; 26_add_two_6digit_packed_bcd.asm
; Adds two 6-digit decimal numbers stored in PACKED BCD form.
;
; Assumptions (typical in 8085 labs):
; - Number1: 3 packed-BCD bytes at 6000H..6002H (LSB first)
; - Number2: 3 packed-BCD bytes at 6100H..6102H (LSB first)
; - Result : 3 packed-BCD bytes at 6200H..6202H (LSB first)
; - Any final carry beyond 6 digits is ignored (or you can store it separately).

        LXI H,6000H          ; ptr to number1 (LSB)
        LXI D,6100H          ; ptr to number2 (LSB)
        LXI B,6200H          ; ptr to result (LSB)
        MVI C,03H            ; 3 bytes = 6 digits

        STC
        CMC                  ; CY = 0

BACK:   LDAX D               ; A = byte from number2
        ADC M                ; A = A + (number1 byte) + CY
        DAA                  ; BCD adjust (CY updated appropriately)
        STAX B               ; store result byte

        INX H
        INX D
        INX B
        DCR C
        JNZ BACK

        HLT
