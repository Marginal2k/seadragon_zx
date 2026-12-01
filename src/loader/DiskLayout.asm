; TR-DOS monoblock layout, in sectors from the start of the data (the sector
; right after the loader). build.py places the files at exactly these offsets
; (platform/trdos/disk.txt); GS parts follow OFS_GSDATA (offsets in GsPlan).
;
;   SEADRAG.B   BASIC: REM with BootStub + RANDOMIZE USR to it
;   loader      LOADER_TRDOS_SECTORS sectors, read by BootStub to LOADER_ORG
;   data        the blocks below; PACKED_* sizes come from build/gen/Packed.asm

OFS_SCREEN	EQU 0
OFS_MAIN	EQU OFS_SCREEN + (PACKED_SCREEN_SIZE + 255) / 256
OFS_P3		EQU OFS_MAIN + (PACKED_MAIN_SIZE + 255) / 256
OFS_P1		EQU OFS_P3 + (PACKED_P3_SIZE + 255) / 256
OFS_P4		EQU OFS_P1 + (PACKED_P1_SIZE + 255) / 256
OFS_P6		EQU OFS_P4 + (PACKED_P4_SIZE + 255) / 256
OFS_GS		EQU OFS_P6 + (PACKED_P6_SIZE + 255) / 256
OFS_NXP		EQU OFS_GS + (GSL.EndGsUploader - GSL.GSLoader + 255) / 256	;ZX Spectrum Next: плеер NXP и модуль (.PAK)
OFS_GSDATA	EQU OFS_NXP + (PACKED_NXP_SIZE + 255) / 256

LOADER_TRDOS_SECTORS EQU (LoaderTrdos.LoaderEnd - LoaderTrdos.LoaderStart + 255) / 256

; Started from the REM line of SEADRAG.B (position independent): reads the
; loader from the sectors right after the BASIC part and runs it.
	org #5F00		;адрес не важен: код перемещаемый
BootStub
	ld de,(#5CF4)		;сектор за последним прочитанным (за BASIC-частью)
	ld hl,LOADER_ORG
	ld bc,LOADER_TRDOS_SECTORS * 256 + 5
	call #3D13
	jp LOADER_ORG
BootStubEnd
	SAVEBIN "boot_stub_trdos.C", BootStub, BootStubEnd - BootStub
