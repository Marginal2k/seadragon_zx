; NXP: NXMOD's finetune tables (FINETUNE.INC), 6K,
; for their own page (the replayer maps it at #8000).
        DEVICE ZXSPECTRUMNEXT
        ORG #8000
        INCLUDE "finetune.inc"
        ASSERT $ == #9800
        SAVEBIN "nxpft.bin",#8000,#1800
