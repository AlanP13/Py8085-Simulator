; 21_display_flags_using_stack.asm
; Demonstrates flags using stack + PSW

        LXI SP,7050H        ; stack pointer
        LXI B,0000H
        PUSH B              ; push 0000
        POP  PSW            ; A=00, flags=00

        MVI A,00H
        PUSH PSW            ; push A+flags (flags unaffected)

        XRA A               ; sets Z=1, P=1 (and clears A)
        PUSH PSW            ; push with updated flags

        HLT
