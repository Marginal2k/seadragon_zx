; Opus Discovery monoblock layout. Included inside the Opus loader module
; (LoaderOpus). The OFS_* below count 512-byte units of the file: every block
; starts on a 512-byte boundary, so the same file works on SD (256-byte
; sectors) and DD (512-byte sectors) disks, copied as a file.
;
;   run (BASIC)   10 RANDOMIZE USR VAL "PEEK 23627+256*PEEK 23628"; the variables
;                 area holds BootStubOpus followed by the whole loader. The Opus
;                 ROM loads it (RUN or LOAD *"m";1;"run"); the stub copies the
;                 loader to LOADER_ORG and starts it.
;   data          the blocks below, from the sector right after the BASIC part.
;                 The loader takes that position from the WD1770 track/sector
;                 registers, which still point at the last sector the ROM read
;                 (same on Opus ROM v1.2, v2.2, v2.22, EXCOM 2.28, QuickDOS 2.31).
; The catalogue entry of "run" covers the BASIC part and all the data.

OPUS_SEC	= 512			;(units of the offsets, not the disk's sector)
OFS_SCREEN	EQU 0
OFS_MAIN	EQU OFS_SCREEN + (PACKED_SCREEN_SIZE + OPUS_SEC - 1) / OPUS_SEC
OFS_P3		EQU OFS_MAIN + (PACKED_MAIN_SIZE + OPUS_SEC - 1) / OPUS_SEC
OFS_P1		EQU OFS_P3 + (PACKED_P3_SIZE + OPUS_SEC - 1) / OPUS_SEC
OFS_P4		EQU OFS_P1 + (PACKED_P1_SIZE + OPUS_SEC - 1) / OPUS_SEC
OFS_P6		EQU OFS_P4 + (PACKED_P4_SIZE + OPUS_SEC - 1) / OPUS_SEC
OFS_GS		EQU 0			;(General Sound data are not on the Opus disks)
