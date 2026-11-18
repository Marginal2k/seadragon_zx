	display $, " ", /D, $, "                Размер=", /D, EndDasBoot - $, " DasBoot.zx"

SONGSTART:        DEFW      PAT0
                  DEFW      PAT1
                  DEFW      PAT2
                  DEFW      PAT3
                  DEFW      PAT4
                  DEFW      PAT5
                  DEFW      PAT15
                  DEFW      PAT6
                  DEFW      PAT7
                  DEFW      PAT8
                  DEFW      PAT9
                  DEFW      PAT4
                  DEFW      PAT5
                  DEFW      PAT16
                  DEFW      PAT10
                  DEFW      PAT11
                  DEFW      PAT10
                  DEFW      PAT11
                  DEFW      PAT6
                  DEFW      PAT7
                  DEFW      PAT8
                  DEFW      PAT9
                  DEFW      PAT12
LOOPSTART:        DEFW      PAT14
                  DEFW      $0000
                  DEFW      LOOPSTART

PAT0:     DEFW  PAT0C2
     DEFB $81,10
     DEFB 30,176
     DEFB $80
PAT0C2:
     DEFB $81,1
     DEFB 18,22
     DEFB 25,22
     DEFB 26,22
     DEFB 33,110
     DEFB $80
PAT1:     DEFW  PAT1C2
     DEFB $81,10
     DEFB 30,176
     DEFB $80
PAT1C2:
     DEFB $81,1
     DEFB 18,22
     DEFB 25,22
     DEFB 26,22
     DEFB 32,110
     DEFB $80
PAT2:     DEFW  PAT2C2
     DEFB $81,10
     DEFB 30,176
     DEFB $80
PAT2C2:
     DEFB $81,1
     DEFB 18,22
     DEFB 25,22
     DEFB 26,22
     DEFB 31,110
     DEFB $80
PAT3:     DEFW  PAT3C2
     DEFB $81,10
     DEFB 30,176
     DEFB $80
PAT3C2:
     DEFB $81,1
     DEFB 18,22
     DEFB 25,22
     DEFB 26,22
     DEFB 30,110
     DEFB $80
PAT4:     DEFW  PAT4C2
     DEFB $81,10
     DEFB 18,88
     DEFB 25,88
     DEFB $81,8
     DEFB 28,176
     DEFB $80
PAT4C2:
     DEFB $81,1
     DEFB 21,33
     DEFB 20,11
     DEFB 18,11
     DEFB 20,11
     DEFB 21,11
     DEFB 25,11
     DEFB 28,33
     DEFB 27,11
     DEFB 25,11
     DEFB 27,11
     DEFB 28,11
     DEFB 32,11
     DEFB $81,4
     DEFB 35,176
     DEFB $80
PAT5:     DEFW  PAT5C2
     DEFB $81,10
     DEFB 20,88
     DEFB 27,88
     DEFB $81,8
     DEFB 30,88
     DEFB $80
PAT5C2:
     DEFB $81,1
     DEFB 23,33
     DEFB 22,11
     DEFB 20,11
     DEFB 22,11
     DEFB 23,11
     DEFB 27,11
     DEFB 30,33
     DEFB 29,11
     DEFB 27,11
     DEFB 29,11
     DEFB 30,11
     DEFB 34,11
     DEFB $81,4
     DEFB 37,88
     DEFB $80
PAT6:     DEFW  PAT6C2
     DEFB $81,10
     DEFB 30,176
     DEFB $80
PAT6C2:
     DEFB $81,1
     DEFB 18,22
     DEFB 25,22
     DEFB 26,22
     DEFB 33,110
     DEFB $80
PAT7:     DEFW  PAT7C2
     DEFB $81,10
     DEFB 30,176
     DEFB $80
PAT7C2:
     DEFB $81,1
     DEFB 18,22
     DEFB 25,22
     DEFB 26,22
     DEFB 32,110
     DEFB $80
PAT8:     DEFW  PAT8C2
     DEFB $81,10
     DEFB 30,176
     DEFB $80
PAT8C2:
     DEFB $81,1
     DEFB 18,22
     DEFB 25,22
     DEFB 26,22
     DEFB 31,110
     DEFB $80
PAT9:     DEFW  PAT9C2
     DEFB $81,10
     DEFB 30,176
     DEFB $80
PAT9C2:
     DEFB $81,1
     DEFB 18,22
     DEFB 25,22
     DEFB 26,22
     DEFB 30,110
     DEFB $80
PAT10:     DEFW  PAT10C2
     DEFB $81,1
     DEFB 6,11
     DEFB 6,11
     DEFB 6,11
     DEFB 6,11
     DEFB 6,11
     DEFB 6,11
     DEFB 6,11
     DEFB 6,11
     DEFB 13,11
     DEFB 13,11
     DEFB 13,11
     DEFB 13,11
     DEFB 13,11
     DEFB 13,11
     DEFB 13,11
     DEFB 13,11
     DEFB 16,11
     DEFB 16,11
     DEFB 16,11
     DEFB 16,11
     DEFB 16,11
     DEFB 16,11
     DEFB 28,11
     DEFB 16,11
     DEFB 16,11
     DEFB 16,11
     DEFB 16,11
     DEFB 16,11
     DEFB 16,11
     DEFB 16,11
     DEFB 28,11
     DEFB 16,11
     DEFB $80
PAT10C2:
     DEFB $81,10
     DEFB 21,33
     DEFB 20,11
     DEFB 18,11
     DEFB 20,11
     DEFB 21,11
     DEFB 25,11
     DEFB 28,33
     DEFB 27,11
     DEFB 25,11
     DEFB 27,11
     DEFB 28,11
     DEFB 32,11
     DEFB $81,20
     DEFB 35,176
     DEFB $80
PAT11:     DEFW  PAT11C2
     DEFB $81,1
     DEFB 8,11
     DEFB 8,11
     DEFB 8,11
     DEFB 8,11
     DEFB 8,11
     DEFB 8,11
     DEFB 8,11
     DEFB 8,11
     DEFB 15,11
     DEFB 15,11
     DEFB 15,11
     DEFB 15,11
     DEFB 15,11
     DEFB 15,11
     DEFB 15,11
     DEFB 15,11
     DEFB 18,11
     DEFB 18,11
     DEFB 18,11
     DEFB 18,11
     DEFB 18,11
     DEFB 18,11
     DEFB 18,11
     DEFB 30,11
     DEFB 18,11
     DEFB 18,11
     DEFB 18,11
     DEFB 18,11
     DEFB 18,11
     DEFB 18,11
     DEFB 30,11
     DEFB 18,11
     DEFB $80
PAT11C2:
     DEFB $81,10
     DEFB 23,33
     DEFB 22,11
     DEFB 20,11
     DEFB 22,11
     DEFB 23,11
     DEFB 27,11
     DEFB 30,33
     DEFB 29,11
     DEFB 27,11
     DEFB 29,11
     DEFB 30,11
     DEFB 34,11
     DEFB $81,20
     DEFB 37,176
     DEFB $80
PAT12:     DEFW  PAT12C2
     DEFB $81,1
     DEFB 30,56
     DEFB $80
PAT12C2:
     DEFB $81,1
     DEFB 18,56
     DEFB $80
PAT14:     DEFW  PAT14C2
     DEFB 130,14
     DEFB $80
PAT14C2:
     DEFB 130,14
     DEFB $80
PAT15:     DEFW  PAT15C2
     DEFB 131,88
     DEFB $80
PAT15C2:
     DEFB 131,88
     DEFB $80
PAT16:     DEFW  PAT16C2
     DEFB 131,88
     DEFB $80
PAT16C2:
     DEFB 131,88
     DEFB $80
PERCSTART:   DEFW      DRM0
             DEFW      DRM1
             DEFW      DRM2
             DEFW      DRM3
             DEFW      DRM4
             DEFW      DRM5
             DEFW      DRM15
             DEFW      DRM6
             DEFW      DRM7
             DEFW      DRM8
             DEFW      DRM9
             DEFW      DRM4
             DEFW      DRM5
             DEFW      DRM16
             DEFW      DRM10
             DEFW      DRM11
             DEFW      DRM10
             DEFW      DRM11
             DEFW      DRM6
             DEFW      DRM7
             DEFW      DRM8
             DEFW      DRM9
             DEFW      DRM12
PERCLOOP:    DEFW      DRM14
             DEFW      $0000
             DEFW      PERCLOOP

DRM0:
     DEFB 133,176
     DEFB $80
DRM1:
     DEFB 133,176
     DEFB $80
DRM2:
     DEFB 133,176
     DEFB $80
DRM3:
     DEFB 133,176
     DEFB $80
DRM4:
     DEFB 133,$FF
     DEFB 133,97
     DEFB $80
DRM5:
     DEFB 133,$FF
     DEFB 133,9
     DEFB $80
DRM6:
     DEFB 130,11
     DEFB 130,22
     DEFB 130,11
     DEFB 130,22
     DEFB 130,22
     DEFB 130,11
     DEFB 130,22
     DEFB 130,11
     DEFB 130,22
     DEFB 130,22
     DEFB $80
DRM7:
     DEFB 130,11
     DEFB 130,22
     DEFB 130,11
     DEFB 130,22
     DEFB 130,11
     DEFB 129,11
     DEFB 130,11
     DEFB 130,22
     DEFB 130,11
     DEFB 130,22
     DEFB 130,22
     DEFB $80
DRM8:
     DEFB 130,11
     DEFB 130,22
     DEFB 130,11
     DEFB 130,22
     DEFB 130,22
     DEFB 130,11
     DEFB 130,22
     DEFB 130,11
     DEFB 130,22
     DEFB 130,22
     DEFB $80
DRM9:
     DEFB 130,11
     DEFB 130,22
     DEFB 130,11
     DEFB 130,22
     DEFB 130,11
     DEFB 129,11
     DEFB 130,11
     DEFB 130,22
     DEFB 130,11
     DEFB 130,22
     DEFB 130,22
     DEFB $80
DRM10:
     DEFB 129,22
     DEFB 130,22
     DEFB 129,11
     DEFB 129,11
     DEFB 130,22
     DEFB 129,22
     DEFB 130,22
     DEFB 129,11
     DEFB 129,11
     DEFB 130,11
     DEFB 129,11
     DEFB 129,22
     DEFB 130,22
     DEFB 129,11
     DEFB 129,11
     DEFB 130,22
     DEFB 129,22
     DEFB 130,22
     DEFB 129,11
     DEFB 129,11
     DEFB 130,11
     DEFB 129,11
     DEFB $80
DRM11:
     DEFB 129,22
     DEFB 130,22
     DEFB 129,11
     DEFB 129,11
     DEFB 130,22
     DEFB 129,22
     DEFB 130,22
     DEFB 129,11
     DEFB 129,11
     DEFB 130,11
     DEFB 129,11
     DEFB 129,22
     DEFB 130,22
     DEFB 129,11
     DEFB 129,11
     DEFB 130,22
     DEFB 129,22
     DEFB 130,11
     DEFB 129,11
     DEFB 130,11
     DEFB 129,11
     DEFB 130,11
     DEFB 130,11
     DEFB $80
DRM12:
     DEFB 130,56
     DEFB $80
DRM14:
     DEFB 133,14
     DEFB $80
DRM15:
     DEFB 133,88
     DEFB $80
DRM16:
     DEFB 130,11
     DEFB 130,22
     DEFB 131,11
     DEFB 130,11
     DEFB 130,11
     DEFB 131,11
     DEFB 131,11
     DEFB $80

EndDasBoot
