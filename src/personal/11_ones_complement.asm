; 11_ones_complement.asm
; Finds 1's complement of byte at 4400H and stores at 4300H

        LDA 4400H
        CMA
        STA 4300H
        HLT
