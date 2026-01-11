; 19_complement_flag_register.asm
; Complements the flag register by pushing/popping PSW

        PUSH PSW            ; save A+flags
        POP  H              ; flags now in L
        MOV A,L
        CMA                 ; complement flags byte
        MOV L,A
        PUSH H
        POP  PSW            ; restore complemented flags
        HLT
