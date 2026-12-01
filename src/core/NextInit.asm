; ZX Spectrum Next: General Sound replaced by the DAC (the NXP MOD player with
; the sound effect voice, src/nxp). The loader puts the player and the samples
; into Next memory and leaves the music page number in NextMusicPage; on other
; machines it stays 0 and nothing here runs.
; Lives in page 0 (#C000+): called from Init after DEFAULT_PAGE is set.

NextMusicPage	db 0

NextInit ;{
	ld a,(NextMusicPage)
	or a
	ret z
	db #ED,#92,#51		;NEXTREG #51,A: музыкальная страница в MMU1 - с этого момента всегда
	ld a,2			;игра работает в IM 2
	ld (R_IM),a
	;страницы - через NEXTREG: запись в #7FFD на Next ставит ПЗУ в MMU0/1
	ld a,#C3
	ld (SetPage),a
	ld hl,NXP_PAGE
	ld (SetPage + 1),hl
	;звук General Sound - на плеер NXP
	ld (GsSample),a
	ld hl,NXP_SFX
	ld (GsSample + 1),hl
	ld (GsStopOut),a
	ld hl,NXP_STOP
	ld (GsStopOut + 1),hl
	ld (GsPos),a
	ld hl,NXP_POS
	ld (GsPos + 1),hl
	;кадр микшера - из обработчика прерываний
	ld a,#CD
	ld (NxpFrameSlot),a
	ld hl,NXP_FRAME
	ld (NxpFrameSlot + 1),hl
	;в меню вместо GS - DAC
	ld hl,"D" + "A" * 256
	ld (DeviceStringGS),hl
	ld a,"C"
	ld (DeviceStringGS + 2),a
	jp NXP_RESUME
;}
