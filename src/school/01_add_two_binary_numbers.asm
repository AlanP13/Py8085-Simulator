; 01_add_two_binary_numbers.asm
; Adds a constant to a number stored in memory

        LXI H,7050H     ; Point to first number
        MOV A,M         ; Load number into A
        ADI 05H         ; Add 05H
        INX H           ; Point to result location
        MOV M,A         ; Store result
        HLT
