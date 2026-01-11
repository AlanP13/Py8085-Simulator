; 12_twos_complement.asm
; Finds 2's complement of byte at 4200H and stores at 4300H

        LDA 4200H
        CMA
        ADI 01H
        STA 4300H
        HLT
