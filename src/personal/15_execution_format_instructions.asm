; 15_execution_format_instructions.asm
; Example: main program calls a subroutine that manipulates registers/memory
; (From your worksheet's "execution format of instructions" section)

        ORG 4000H

MAIN:   LXI SP,27FFH
        LXI H,2000H
        LXI B,1020H
        CALL SUBR
        HLT

        ORG 4100H

SUBR:   PUSH B
        PUSH H
        LXI B,4080H
        LXI H,4090H
        SHLD 2200H
        DAD B
        POP H
        POP B
        RET
