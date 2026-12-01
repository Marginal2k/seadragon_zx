; ZX Spectrum Next: the DAC instead of General Sound (TR-DOS loader only).
;
; The NXP player (src/nxp: ProTracker replayer + mixer, zxnDMA -> SpecDrum DAC)
; and the GS module come from the .PAK in the monoblock (OFS_NXP), the sound
; effects from the same GS data parts as for GS (unpacked by sd_gs, DecodeOnly).
; Everything is read with #3D13 - no esxDOS / NextZXOS calls; Next memory is
; taken at fixed 8K pages (NXP_RUN and up, below the pages of the .trd runtime).
;
; Pages: NXP_RUN.. module patterns and samples (NXP_NRUN), then the music page,
; 2 code pages, finetune, period table, 2 volume pages, then the effect samples.

NXP_RUN		= 32
NXP_PRES	= NXP_RUN + NXP_NRUN
NXP_PC0		= NXP_PRES + 1
NXP_PC1		= NXP_PRES + 2
NXP_PFT		= NXP_PRES + 3
NXP_PPER	= NXP_PRES + 4
NXP_PVOL0	= NXP_PRES + 5
NXP_PVOL1	= NXP_PRES + 6
NXP_SFX0	= NXP_PRES + 7
NXP_HDR		= #8000			;заголовок .PAK (буфер картинки уже свободен)
NXP_MUSIC_VOL	= #28			;громкость модуля, как на GS (gsloader_module.asm);
					;эффекты всегда играют с громкостью 64 (mixer.asm)
NXP_SECTORS	= (PACKED_NXP_SIZE + 255) / 256

;Определение Next (способ RCL: пользовательский регистр #7F хранит всё,
;что в него записано; порты #243B/#253B на других машинах не декодируются)
;OUT:	a = 1, NZ - Next; a = 0, Z - нет
DetectNext
	ld bc,#243B
	ld a,#7F
	out (c),a
	ld bc,#253B
	ld d,255
_1DetectNext
	out (c),d
	nop
	in a,(c)
	cp d
	jr nz,_2DetectNext
	dec d
	jr nz,_1DetectNext
	ld a,1
	or a
	ret
_2DetectNext
	xor a
	ret

;Плеер NXP: музыкальная страница, код, таблицы, модуль. Ставит 28 МГц.
;OUT:	CY - не вышло (тогда звука DAC нет)
NxpSetup
	;в режиме SPECTRUM часть портов Next может быть выключена: zxnDMA (#6B, NR #82 бит 5)
	;и ЦАП SpecDrum (#DF, NR #84 бит 7) нужны плееру
	ld a,#82
	call ReadNextReg
	or %00100000
	NEXTREG_A #82
	ld a,#84
	call ReadNextReg
	or %10000000
	NEXTREG_A #84
	ld de,0				;заголовок
	ld b,1
	ld hl,NXP_HDR
	call NxpRead
	ld hl,(NXP_HDR)
	ld de,"N" + "X" * 256
	or a
	sbc hl,de
	scf
	ret nz
	;музыкальная страница: копия ПЗУ #2000-#3FFF и оверлей плеера
	ld a,NXP_PRES
	NEXTREG_A #57
	ld hl,#2000
	ld de,#E000
	ld bc,#2000
	ldir
	ld de,(NXP_HDR + H_RES)
	ld a,(NXP_HDR + H_RES + 3)	;байт -> секторов (оверлей - #500 байт)
	ld b,a
	ld a,(NXP_HDR + H_RES + 2)
	or a
	jr z,_1NxpSetup
	inc b
_1NxpSetup
	ld hl,#E000 + NXP_RES - #2000
	call NxpRead
	ld a,NXP_PC0
	ld (#E000 + R_PC0 - #2000),a
	ld a,NXP_PC1
	ld (#E000 + R_PC1 - #2000),a
	ld a,NXP_PFT
	ld (#E000 + R_PFT - #2000),a
	ld a,1				;пока грузимся - IM 1
	ld (#E000 + R_IM - #2000),a
	;код плеера - #C000-#FFFF
	ld a,NXP_PC0
	NEXTREG_A #56
	ld a,NXP_PC1
	NEXTREG_A #57
	ld de,(NXP_HDR + H_CODE)
	ld a,(NXP_HDR + H_CODE + 2)
	add a,a
	ld b,a
	ld hl,#C000
	call NxpRead
	ld hl,(BaseSector)
	ld de,OFS_NXP
	add hl,de
	ld (NxpParams + B_PBASE - B_PARAMS),hl
	ld hl,NxpParams
	ld de,B_PARAMS
	ld bc,NxpParamsEnd - NxpParams
	ldir
	call B_INIT			;заголовок, таблицы finetune и периодов (через #3D13)
	push af
	NEXTREG_N #54,4			;B_INIT оставил в MMU4 свою страницу
	pop af
	ret c
	NEXTREG_N 7,3			;28 МГц: микшеру нужно
	ld a,NXP_SECTORS / 2
	call ProgressAdd
	;модуль
	ld a,NXP_PRES
	NEXTREG_A #51
	ld a,1
	call NXP_LOAD
	push af
	ld a,NXP_MUSIC_VOL		;музыка тише эффектов, как на GS
	call NXP_VOL
	call NXP_PAUSE			;DMA стоит, пока в MMU1 снова ПЗУ
	NEXTREG_N #51,#FF
	ld a,NXP_SECTORS - NXP_SECTORS / 2
	call ProgressAdd
	pop af
	ret

NxpParams
	db 0				;B_HANDLE: не используется
	db NXP_PRES, NXP_PC0, NXP_PC1, NXP_PFT, NXP_PPER, NXP_PVOL0, NXP_PVOL1, NXP_RUN
	dw 0				;B_PBASE
NxpParamsEnd

;a - номер регистра Next -> a - значение
ReadNextReg
	ld bc,#243B
	out (c),a
	inc b
	in a,(c)
	ret

;B секторов .PAK от единицы DE в HL (без индикатора)
NxpRead
	push hl
	ld hl,(BaseSector)
	add hl,de
	ld de,OFS_NXP
	add hl,de
	call LogicalToTrackSector
	pop hl
	ld c,5
	jp #3D13

;Сэмплы эффектов: части GS из плана GSL.GsPlan распаковываются и подряд
;копируются в страницы Next с NXP_SFX0; таблица эффектов плеера заполняется
;по таблице GSL.SOUNDS_TABLE (нота, громкость, приоритет - как для GS).
UploadSfx
	ld a,NXP_SFX0
	ld (SfxPage),a
	ld hl,0
	ld (SfxOff),hl
	xor a
	ld (SfxIndex),a
	ld hl,@GSL.SOUNDS_TABLE
	ld (SfxParams),hl
	ld hl,@GSL.GsPlan
_1UploadSfx
	ld a,(hl)			;0 - модуль, 1 - сэмпл, #FF - конец
	inc hl
	cp #FF
	jp z,_9UploadSfx
	ld b,(hl)			;частей
	inc hl
	or a
	jr nz,_2UploadSfx
	;модуль: на Next играет NXP из .PAK - части пропускаем
_3UploadSfx
	inc hl
	inc hl
	inc hl
	inc hl
	djnz _3UploadSfx
	jr _1UploadSfx
_2UploadSfx
	push hl
	call SfxAddress			;начало сэмпла
	ld (SfxStart),hl
	ld (SfxStart + 2),a
	ld hl,0
	ld (SfxLen),hl
	pop hl
_4UploadSfx
	push bc
	push hl
	NEXTREG_N #56,0			;распаковщик переносит сжатые данные в верх памяти:
	NEXTREG_N #57,1			;там должны быть свободные страницы (банк 0)
	ld de,GENERAL_SOUND_LOADER_DATA
	call LoadFile
	call @GSL.GSLoader + 12		;DecodeOnly: hl - данные, de - длина
	push hl
	ld hl,(SfxLen)
	add hl,de
	ld (SfxLen),hl
	pop hl
	call CopyToNext
	pop hl
	ld de,FILE_ENTRY_SIZE
	add hl,de
	pop bc
	djnz _4UploadSfx
	push hl
	call SfxEntry
	pop hl
	jr _1UploadSfx
_9UploadSfx
	;байт тишины - туда уходит голос эффекта, когда эффект кончился
	call SfxAddress
	ld (SfxStart),hl
	ld (SfxStart + 2),a
	ld a,(SfxPage)
	NEXTREG_A #56
	ld hl,(SfxOff)
	ld de,#C000
	add hl,de
	ld (hl),#80
	ld a,NXP_PC1
	NEXTREG_A #57
	ld hl,SfxStart
	ld de,SFX_SIL
	ld bc,3
	ldir
	ret

;Запись таблицы эффектов для сэмпла (SfxIndex)
SfxEntry
	;параметры из SOUNDS_TABLE: номер, блоки (3 байта) до DATA_BLOCKS_END, нота, громкость, приоритет, 2 байта
	ld hl,(SfxParams)
	inc hl
_1SfxEntry
	ld a,(hl)
	inc hl
	cp DATA_BLOCKS_END
	jr z,_2SfxEntry
	inc hl
	inc hl
	jr _1SfxEntry
_2SfxEntry
	ld a,(hl)			;нота
	inc hl
	ld c,(hl)			;громкость
	inc hl
	ld b,(hl)			;приоритет
	inc hl
	inc hl
	inc hl
	ld (SfxParams),hl
	push bc
	ld l,a				;шаг микшера по ноте
	ld h,0
	add hl,hl
	ld de,NxpNoteStep
	add hl,de
	ld e,(hl)
	inc hl
	ld d,(hl)
	ld (SfxStep),de
	pop bc
	ld a,c
	ld (SfxVol),a
	;в таблицу плеера (страница кода #E000-#FFFF)
	ld a,NXP_PC1
	NEXTREG_A #57
	ld a,(SfxIndex)
	ld l,a
	ld h,0
	ld de,SFX_PRIO
	add hl,de
	ld (hl),b
	ld l,a
	ld h,0
	add hl,hl
	add hl,hl
	add hl,hl
	ld de,SFX_TABLE
	add hl,de
	ex de,hl
	ld hl,SfxStart			;адрес (3), длина (2), шаг (2), громкость (1)
	ld bc,8
	ldir
	ld hl,SfxIndex
	inc (hl)
	ret

;OUT:	hl, a - 21-битный адрес текущего места в памяти Next (hl - младшие 16 бит)
SfxAddress
	ld a,(SfxPage)
	ld l,a
	ld h,0
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl			;hl = страница * 32: биты 5..15 адреса >> 8
	ld a,h				;старший байт 21-битного адреса
	ld h,l
	ld l,0
	ld de,(SfxOff)
	add hl,de
	ret

;Копирует de байт из hl в память Next (SfxPage:SfxOff), страница за страницей
CopyToNext
	ld a,d
	or e
	ret z
	ld (SfxLeft),de
	ld (SfxSrc),hl
	ld a,(SfxPage)
	NEXTREG_A #56
	ld hl,#2000
	ld bc,(SfxOff)
	or a
	sbc hl,bc			;hl - свободно в странице
	ld de,(SfxLeft)
	or a
	sbc hl,de
	jr nc,_1CopyToNext		;помещается: копируем всё (de)
	add hl,de
	ex de,hl			;de - сколько поместится
_1CopyToNext
	ld b,d
	ld c,e
	ld hl,(SfxLeft)
	or a
	sbc hl,bc
	ld (SfxLeft),hl
	ld hl,(SfxOff)
	push hl
	add hl,bc
	ld (SfxOff),hl
	pop hl
	ld de,#C000
	add hl,de
	ex de,hl			;de - куда
	ld hl,(SfxSrc)
	ldir
	ld (SfxSrc),hl
	ld hl,(SfxOff)
	ld a,h
	cp #20
	jr c,_2CopyToNext
	ld hl,SfxPage
	inc (hl)
	ld hl,0
	ld (SfxOff),hl
_2CopyToNext
	ld hl,(SfxSrc)
	ld de,(SfxLeft)
	jr CopyToNext

SfxSrc		dw 0
SfxPage		db 0
SfxOff		dw 0
SfxLeft		dw 0
SfxIndex	db 0
SfxParams	dw 0
SfxStart	ds 3		;\ порядок - как в записи таблицы эффектов плеера
SfxLen		dw 0		; |
SfxStep		dw 0		; |
SfxVol		db 0		;/

	include "NxpNotes.asm"	;NxpNoteStep: шаг микшера для нот 0..95 (генерирует build.py)
