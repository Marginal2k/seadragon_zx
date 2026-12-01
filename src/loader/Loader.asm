; Sea Dragon machine-code loader.
;
; Assembled several times from SeaDragon.asm, once per medium:
;   LOADER_TRDOS    - monoblock: everything lies in sectors right after the loader;
;                     the start is taken from #5CF4, data are read with #3D13 / C=5
;   LOADER_OPUS     - Opus Discovery monoblock, no GS: the loader itself comes in the
;                     BASIC part, the data follow it at 512-byte boundaries of the FILE,
;                     so the same file works on SD (18 x 256) and DD (10 x 512) disks;
;                     the start is taken from the WD1770 registers, the geometry from
;                     the anchor sector, data are read byte-exact with od_read
;                     (lib/opuslib.asm); from the Opus ROM only #1708 / #1748 / #0066
;   LOADER_MGT      - MGT +D / DISCiPLE monoblock with the GS data: the loader comes in
;                     the BASIC part, the data follow it with the TR-DOS offsets; the
;                     file is found in the catalogue, the sectors computed (or the chain
;                     walked) and read with the direct WD1772 driver (lib/pdio.asm)
;   LOADER_TAPE     - headerless tape blocks in a fixed order, cut into TAPE_CHUNK pieces
;   LOADER_TAPE_GS  - (with LOADER_TAPE) the tape also carries the General Sound data
;
; Everything except the loader and the GS uploader is packed with ZX0.
;
; Memory while loading:
;   #4000  screen                  #5F00  stub with the ZX0 depacker (+ stack below it)
;   #6000  this loader (< #7000)   #7000  packed 128K page / GS uploader (sd_gs)
;   #7400  GS data part (unpacked, <= 16000 bytes; the packed copy goes to the top of memory)
;   #8000  picture for the reveal  #9B00  reveal map (768)   #A000  packed picture
;   main block: packed data at the end of #6000..MainBlockEnd, unpacked in place
;
; Steps:
;   1. blue screen with the title; load the picture, reveal it with a wave
;      (random direction every time);
;   2. detect 128K and General Sound; with GS: load the uploader and send the
;      module and samples to GS (no questions asked);
;   3. load and unpack the 128K pages 3, 1, 4, 6 at #C000 (disk: 128K only;
;      tape: always, the blocks cannot be skipped);
;   4. load the packed main block; the stub below #6000 unpacks it over the
;      loader, tells the game whether GS is ready (AvailableDevices) and starts it.
; A progress bar under the picture shows the amount loaded (in 256-byte units).

LOADER_STUB	= #5F00
	ifdef LOADER_OPUS
GS_PLAN		EQU GsPlanNone		;GS на Opus не закачивается
	else
GS_PLAN		EQU @GSL.GsPlan
	endif
BAR_ADDRESS	= #53E7		;знакоместо (23, 7), пиксельная строка 3
BAR_CELLS	= 18		;ширина в знакоместах (колонки 7..24 картинки пусты)
MAIN_PACKED_ADDR = MainBlockEnd + PACKED_MAIN_DELTA - PACKED_MAIN_SIZE	;распаковка на месте

	org LOADER_ORG
LoaderStart
	di
	ld sp,LOADER_STUB
	ei
	ifdef LOADER_OPUS
	;ПЗУ Opus только что загрузило BASIC-часть: регистры дорожки и сектора
	;WD1770 указывают на её последний сектор, PIA - на дисковод и сторону
	di
	call #1708			;Opus в память
	ld a,(PIA_A)
	and 3
	jr z,_1OpusBase
	ld (od_unit),a			;дисковод, с которого загрузились
_1OpusBase
	ld a,(PIA_A)
	and #10
	jr z,_2OpusBase
	ld a,1				;сторона 1
_2OpusBase
	ld (OpusSide),a
	ld hl,FDC_SEC
	ld c,(hl)
	dec hl
	ld b,(hl)
	ld (OpusPos),bc			;(запомнить ДО чтения якоря)
	call od_init
	;геометрия - из якорного сектора (дорожка 0, сектор 0): байты 2, 3, 4
_3OpusBase
	ld a,(od_unit)
	ld c,0
	call od_select
	ld hl,5
	ld (od_cnt16),hl
	ld bc,0
	ld de,OpusAnchor
	call od_rsec
	ld hl,0
	ld (od_cnt16),hl
	jr c,_3OpusBase
	ld a,(OpusAnchor+2)
	ld (od_tps),a
	ld a,(OpusAnchor+3)
	ld (od_spt),a
	ld a,(OpusAnchor+4)		;биты 7-6: 01 - 256 байт, 10 - 512
	rlca
	rlca
	and 3
	ld (od_spg),a
	ld bc,(OpusPos)
	ld a,(OpusSide)
	call od_p2b			;hl = блок последнего сектора BASIC-части
	inc hl
	ld a,(od_spg)
	dec a
	jr nz,_4OpusBase		;DD: BASIC-часть кончается на границе 512 байт файла
OpusPadu
	ld de,0				;SD: 0/1 - данные с ближайшей границы 512 (build.py вписывает)
	add hl,de
_4OpusBase
	ld (BaseBlock),hl
	call #1748			;Opus из памяти
	ei
	endif
	ifdef LOADER_MGT
	;DOS (G+DOS, GDOS, Uni-DOS) только что загрузила BASIC-часть. Дальше - прямой
	;драйвер WD1772 (lib/pdio.asm): +D или DISCiPLE определяется по портам, свой
	;файл ищется в каталоге (дисковод 1, затем 2)
	call MgtWarmRun
	call pd_detect
	ld (MgtIface),a			;0 - +D, 1 - DISCiPLE
_1MgtBase
	ld hl,MgtName
	call pd_find			;ix - запись каталога, de - первый сектор
	jr nc,_2MgtBase
	ld a,(pd_drive)
	xor 3				;1 <-> 2
	ld (pd_drive),a
	dec a
	jr nz,_1MgtBase
	ld a,2				;нет ни на одном: красный бордюр, ищем снова
	out (#FE),a
	jr _1MgtBase
_2MgtBase
	ld (MgtFirst),de
	ld (MgtCur),de
	push ix
	pop hl
	ld bc,212			;длина из заголовка = BASIC-часть с переменными
	add hl,bc
	ld e,(hl)
	inc hl
	ld d,(hl)
	ld hl,9				;данные - сразу за заголовком и BASIC-частью
	add hl,de
	ld (MgtBase),hl
	ld de,(MgtFirst)
	call MgtIndex
	ld (MgtFirstIdx),hl
	;файл непрерывен (обычный случай)? Тогда сектор любого смещения вычисляется;
	;иначе - обход по цепочке (MgtSeek)
	push ix
	pop de
	ld b,(ix+11)			;число секторов (старший байт первым)
	ld c,(ix+12)
	ld a,1
	ld (MgtContig),a
_3MgtBase
	ld a,b
	or c
	jr z,_5MgtBase
	push hl
	push de
	ld a,l				;бит hl карты занятости (+15 записи)
	and 7
	push af
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	add hl,de
	ld de,15
	add hl,de
	pop af
	ld e,a
	ld a,(hl)
	inc e
_4MgtBase
	dec e
	jr z,_6MgtBase
	rrca
	jr _4MgtBase
_6MgtBase
	pop de
	pop hl
	rrca
	jr nc,_7MgtBase			;сектор не принадлежит файлу: файл разорван
	inc hl
	dec bc
	jr _3MgtBase
_7MgtBase
	xor a
	ld (MgtContig),a
_5MgtBase
	endif
	ifdef LOADER_TRDOS
	;сектор сразу за загрузчиком - начало данных моноблока
	ld de,(#5CF4)
	ld l,d
	ld h,0
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	ld a,l
	or e
	ld l,a
	ld (BaseSector),hl
	endif
	;заглушка с распаковщиком - сразу, распаковщик нужен всем
	ld hl,StubCode
	ld de,LOADER_STUB
	ld bc,StubCodeEnd - StubCode
	ldir

	;--- синий экран и бордюр, внизу название и автор
	ld a,1
	out (#FE),a
	ld a,#0F			;бордюр синий (биты 3..5), для LD-BYTES
	ld (23624),a			;BORDCR
	ld hl,#4000
	ld de,#4001
	ld bc,6144
	ld (hl),l
	ldir				;bc = 0, hl = #5800
	ld (hl),#0F			;синяя бумага, белые чернила
	ld bc,767
	ldir
	ld hl,TitleText
	ld de,#50C0 + (32 - TITLE_LEN) / 2		;строка 22
	call PrintText
	ld hl,AuthorText
	ld de,#50E0 + (32 - AUTHOR_LEN) / 2		;строка 23
	call PrintText

	;--- картинка: в буфер, затем проявление волной
	ld hl,FileScreen
	ld de,SCREEN_PACKED
	call LoadFile
	ld hl,SCREEN_PACKED
	ld de,REVEAL_PICTURE
	call dzx0_standard
	call WaveReveal

	call Detect128
	ld (Is128),a

	;--- General Sound
	ifdef LOADER_TAPE
	ifdef LOADER_TAPE_GS
	ld hl,FileGsUploader		;блоки GS на ленте есть всегда - читаем их в любом случае
	ld de,GENERAL_SOUND_LOADER_START
	call LoadFile
	ld a,(Is128)
	or a
	call nz,DetectGS
	ld (GsReady),a			;0 - GS нет: данные только прочитаем
	ld a,1
	ld (GsLoad),a
	endif
	else
	ifdef LOADER_TRDOS
	call DetectNext			;ZX Spectrum Next: вместо GS - DAC (плеер NXP)
	ld (IsNext),a
	jr z,NotNext
	ld (GsLoad),a			;индикатор: .PAK и части эффектов
	ld hl,FileGsUploader		;распаковщик частей и план
	ld de,GENERAL_SOUND_LOADER_START
	call LoadFile
	jr NoGs
NotNext
	endif
	ifndef LOADER_OPUS		;(на диске Opus данных GS нет - как на ленте без GS)
	ld a,(Is128)
	ifdef LOADER_MGT
	ld hl,MgtIface			;DISCiPLE: GS не ищем - порт #BB у них общий
	bit 0,(hl)			;(у DISCiPLE он подключает/отключает память)
	jr z,$+3
	xor a
	endif
	or a
	call nz,DetectGS
	jr z,NoGs
	ld (GsReady),a
	ld (GsLoad),a
	ld hl,FileGsUploader
	ld de,GENERAL_SOUND_LOADER_START
	call LoadFile
NoGs
	endif
	endif

	call ProgressInit

	ifdef LOADER_TRDOS
	ld a,(IsNext)
	or a
	jr z,NextSoundNo
	call NxpSetup			;плеер и модуль в память Next
	jr c,NextSoundDone		;не вышло - без звука DAC
	call UploadSfx			;сэмплы эффектов
	ld a,1<<VARIABLES_SOUND_DEVICE_BIT_GS	;в меню это устройство - DAC
	ld (GsReady),a
	ld a,NXP_PRES
	ld (StubNext + 1),a
	jr NextSoundDone
NextSoundNo
	endif
	ld a,(GsLoad)
	or a
	call nz,UploadGs
NextSoundDone

	;--- страницы 128K
	ifndef LOADER_TAPE
	ld a,(Is128)
	or a
	jr z,PagesDone			;48K: страницы не нужны
	endif
	ld hl,PageList
NextPage
	ld a,(hl)
	inc hl
	cp #FF
	jr z,PagesDone
	call SetPage
	push hl
	ld de,PAGE_PACKED
	call LoadFile
	ld hl,PAGE_PACKED
	ld de,#C000
	call dzx0_standard
	pop hl
	ld de,FILE_ENTRY_SIZE
	add hl,de
	jr NextPage
PagesDone

	;--- основной блок: сжатый - в конец своей области
	ld a,DEFAULT_PAGE
	call SetPage
	ld hl,FileMain
	ld de,MAIN_PACKED_ADDR
	call LoadFile

	;--- заглушка ниже #6000 распаковывает его поверх загрузчика и запускает игру
	ld a,(GsReady)
	and 1<<VARIABLES_SOUND_DEVICE_BIT_GS
	ld (StubGs + 1),a
	jp LOADER_STUB

;--------------------------------------------------------------------------------
;Переключает страницу 128K (ПЗУ 48 BASIC остаётся включённым)
;IN:	a - страница
SetPage
	or #10
	ld (23388),a			;BANKM
	push bc
	ld bc,#7FFD
	out (c),a
	pop bc
	ret

;OUT:	a = 0 - 48K, иначе 128K
Detect128
	ld hl,#FFFF
	ld a,DEFAULT_PAGE
	call SetPage
	ld (hl),#55
	ld a,AY_SOUND_PAGE
	call SetPage
	ld (hl),#AA
	ld a,DEFAULT_PAGE
	call SetPage
	ld a,(hl)
	and 1
	ret

	include "loader/DetectGS.asm"
	ifdef LOADER_TRDOS
	include "loader/LoaderNext.asm"
	endif

;--------------------------------------------------------------------------------
;Закачка в GS по плану GSL.GsPlan (лежит в загруженном sd_gs).
;Если (GsReady) = 0, части только читаются (лента с данными GS на машине без GS).
UploadGs
	ld a,10
	call CallGs			;+0 InitLoader (смещение 10 - 10)
	ld hl,GS_PLAN
_1UploadGs
	ld a,(hl)			;0 - модуль, 1 - сэмпл, #FF - конец
	inc hl
	cp #FF
	ret z
	push af
	add a,a
	add a,a
	add a,2+10			;+2 InitModuleUpload / +6 InitSampleUpload
	call CallGs
	ld b,(hl)			;число частей
	inc hl
_2UploadGs
	push bc
	push hl
	ld de,GENERAL_SOUND_LOADER_DATA
	call LoadFile
	ld a,10+10			;+10 DecodeAndUpload
	call CallGs
	pop hl
	ld de,FILE_ENTRY_SIZE
	add hl,de
	pop bc
	djnz _2UploadGs
	pop af
	add a,a
	add a,a
	add a,4+10			;+4 EndModuleUpload / +8 EndSampleUpload
	call CallGs
	jr _1UploadGs

;Вызов точки входа @GSL.GSLoader + (a - 10), если GS готов. Сохраняет hl.
CallGs
	sub 10
	ld e,a
	ld a,(GsReady)
	or a
	ret z
	push hl
	ld d,0
	ld hl,@GSL.GSLoader
	add hl,de
	call _jpHL
	pop hl
	ei
	ret
_jpHL	jp (hl)

;--------------------------------------------------------------------------------
;Индикатор загрузки. Единица - 256 байт (сектор).
;Total - сумма по всем файлам, что ещё будут грузиться; Scale = BAR_CELLS*8*256/Total;
;пиксели = Done*Scale/256.
ProgressInit
	ld hl,0
	ifdef LOADER_TRDOS
	ld a,(IsNext)
	or a
	jr z,$+5
	ld hl,NXP_SECTORS		;Next: ещё .PAK плеера
	endif
	ld a,(GsLoad)
	or a
	jr z,_2ProgressInit
	ld de,GS_PLAN
_1ProgressInit
	ld a,(de)			;тип
	inc de
	cp #FF
	jr z,_2ProgressInit
	ifdef LOADER_TRDOS
	ld c,a
	endif
	ld a,(de)			;число частей
	inc de
	ld b,a
	ifdef LOADER_TRDOS
	ld a,c				;Next: части модуля GS не грузятся
	or a
	jr nz,_3ProgressInit
	ld a,(IsNext)
	or a
	jr z,_3ProgressInit
_4ProgressInitNx
	inc de
	inc de
	inc de
	inc de
	djnz _4ProgressInitNx
	jr _1ProgressInit
	endif
_3ProgressInit
	push bc
	call AddUnits			;hl += единицы файла (de - запись), de -> след. запись
	pop bc
	djnz _3ProgressInit
	jr _1ProgressInit
_2ProgressInit
	ex de,hl			;de - сумма
	ld a,(Is128)
	ifndef LOADER_TAPE
	or a
	jr z,_5ProgressInit
	endif
	ld hl,PageList
_4ProgressInit
	ld a,(hl)
	inc hl
	cp #FF
	jr z,_5ProgressInit
	ex de,hl
	call AddUnits
	ex de,hl
	jr _4ProgressInit
_5ProgressInit
	ld hl,FileMain
	ex de,hl
	call AddUnits
	ex de,hl			;de - Total
	;Scale = BAR_CELLS*8*256 / Total
	ld hl,BAR_CELLS * 8 * 256
	call Div16
	ld (Scale),hl
	;пунктирная «дорожка»
	ld hl,BAR_ADDRESS
	ld a,#88
	call FillBarLine
	ld hl,BAR_ADDRESS + 256
	ld a,#22
	jp FillBarLine

;IN:	de - запись файла, hl - сумма
;OUT:	hl += (длина + 255) / 256, de -> следующая запись
AddUnits
	ex de,hl
	ld a,(hl)			;младший байт длины
	inc hl
	ld b,(hl)			;старший
	inc hl
	inc hl
	inc hl
	ex de,hl			;de -> след. запись
	add a,#FF			;CY, если младший байт не 0
	ld a,b
	adc a,0
	add a,l
	ld l,a
	ret nc
	inc h
	ret

;IN:	a - сколько единиц загружено
ProgressAdd
	push hl
	push de
	push bc
	ld hl,(Done)
	ld e,a
	ld d,0
	add hl,de
	ld (Done),hl
	ld de,(Scale)
	call Mul16			;hl = Done * Scale (не больше BAR_CELLS*8*256)
	ld a,h				;пиксели
	cp BAR_CELLS * 8
	jr c,_1ProgressAdd
	ld a,BAR_CELLS * 8
_1ProgressAdd
	ld c,a
	ld hl,BAR_ADDRESS
	call DrawBarLine
	ld a,c
	ld hl,BAR_ADDRESS + 256
	call DrawBarLine
	pop bc
	pop de
	pop hl
	ret

;IN:	a - ширина в пикселях, hl - начало строки полосы
DrawBarLine
	ld b,a
	srl b
	srl b
	srl b				;полных байт
	jr z,_2DrawBarLine
_1DrawBarLine
	ld (hl),#FF
	inc l
	djnz _1DrawBarLine
_2DrawBarLine
	and 7
	ret z
	ld b,a
	xor a
_3DrawBarLine
	scf
	rra
	djnz _3DrawBarLine
	or (hl)
	ld (hl),a
	ret

;IN:	a - байт, hl - начало строки полосы
FillBarLine
	ld b,BAR_CELLS
_1FillBarLine
	ld (hl),a
	inc l
	djnz _1FillBarLine
	ret

;hl = hl / de (без знака)
Div16
	ld a,h
	ld c,l
	ld hl,0
	ld b,16
_1Div16
	sla c
	rla
	adc hl,hl
	sbc hl,de
	jr nc,_2Div16
	add hl,de
	jr _3Div16
_2Div16
	inc c
_3Div16
	djnz _1Div16
	ld h,a
	ld l,c
	ret

;hl = hl * de (младшие 16 бит)
Mul16
	ld b,h
	ld c,l
	ld hl,0
	ld a,16
_1Mul16
	add hl,hl
	rl e
	rl d
	jr nc,_2Mul16
	add hl,bc
_2Mul16
	dec a
	jr nz,_1Mul16
	ret

;--------------------------------------------------------------------------------
	ifdef LOADER_TRDOS
;Загрузка файла целиком.
;IN:	hl - запись файла (2 байта длины, 2 байта смещения в секторах), de - адрес
LoadFile
	push de
	call FilePosition
	pop hl
	jr ReadSectors

;Позиция файла в моноблоке
;IN:	hl - запись файла
;OUT:	d - дорожка, e - сектор, b - число секторов
FilePosition
	ld a,(hl)
	inc hl
	ld b,(hl)
	inc hl
	add a,#FF			;CY, если младший байт длины не 0
	ld a,b
	adc a,0
	ld b,a
	ld e,(hl)
	inc hl
	ld d,(hl)
	ld hl,(BaseSector)
	add hl,de
;hl - логический сектор (дорожка * 16 + сектор) -> d - дорожка, e - сектор (b сохраняется)
LogicalToTrackSector
	ld a,l
	and 15
	ld e,a
	ld a,l
	srl h
	rra
	srl h
	rra
	srl h
	rra
	srl h
	rra
	ld d,a
	ret

;Чтение секторов кусками по 16 с индикатором.
;IN:	d - дорожка, e - сектор, b - число секторов, hl - адрес
;OUT:	de - позиция после прочитанного
ReadSectors
	ld a,b
	or a
	ret z
	cp 17
	jr c,_1ReadSectors
	ld a,16
_1ReadSectors
	push af
	push bc
	push de
	push hl
	ld b,a
	ld c,5
	call #3D13
	pop hl
	pop de
	pop bc
	pop af
	ld c,a				;прочитано
	add a,h
	ld h,a				;hl += c*256
	ld a,c
	call ProgressAdd
	ld a,b
	sub c
	ld b,a
	ld a,c
	call AdvancePosition
	jr ReadSectors

;de - позиция (дорожка/сектор) += a секторов
AdvancePosition
	add a,e
_1AdvancePosition
	cp 16
	jr c,_2AdvancePosition
	sub 16
	inc d
	jr _1AdvancePosition
_2AdvancePosition
	ld e,a
	ret

BaseSector	dw 0

	endif

;--------------------------------------------------------------------------------
	ifdef LOADER_OPUS
OPUS_CHUNK	= 4096			;кусок чтения (для индикатора), кратен сектору

;Загрузка файла, байт в байт: последний сектор обрезается до длины файла.
;IN:	hl - запись файла (2 байта длины, 2 байта смещения в единицах по 512), de - адрес
LoadFile
	ld (LfAddr),de
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld (LfLeft),de
	ld e,(hl)
	inc hl
	ld d,(hl)
	ld hl,(BaseBlock)
	add hl,de
	ld a,(od_spg)
	dec a
	jr nz,_0LoadFile
	add hl,de			;SD: 512 байт = 2 блока
_0LoadFile
	ld (LfBlock),hl
_1LoadFile
	ld hl,(LfLeft)
	ld a,h
	or l
	ret z
	ld de,OPUS_CHUNK		;кусок = min(осталось, OPUS_CHUNK)
	or a
	sbc hl,de
	add hl,de
	jr c,_2LoadFile
	ex de,hl
_2LoadFile
	ld (LfChunk),hl
	ld a,(od_spg)			;байт в последнем секторе куска (0 - целый)
	dec a
	ld c,a
	and h
	ld (od_tail+1),a
	ld a,l
	ld (od_tail),a
	ld de,255			;секторов = (кусок + размер - 1) / размер
	add hl,de
	ld a,h
	ld b,a
	dec c
	jr nz,_3LoadFile
	inc a				;DD: (страниц + 1) / 2
	srl a
	ld b,a
_3LoadFile
	ld hl,(LfBlock)
	ld de,(LfAddr)
	push bc
	call od_read			;возвращается с DI
	ei
	pop bc
	jr c,_errLoadFile
	ld hl,(LfBlock)
	ld e,b
	ld d,0
	add hl,de
	ld (LfBlock),hl
	ld de,(LfChunk)
	ld hl,(LfAddr)
	add hl,de
	ld (LfAddr),hl
	ld hl,(LfLeft)
	or a
	sbc hl,de
	ld (LfLeft),hl
	ld a,e				;единицы индикатора: (кусок + 255) / 256
	add a,#FF
	ld a,d
	adc a,0
	call ProgressAdd
	jr _1LoadFile
_errLoadFile
	ld a,2				;ошибка: красный бордюр, пробуем этот кусок снова
	out (#FE),a			;(od_read уже сделал свои повторы)
	jr _1LoadFile

BaseBlock	dw 0
OpusPos		dw 0
OpusSide	db 0
OpusAnchor	ds 5
LfAddr		dw 0
LfLeft		dw 0
LfBlock		dw 0
LfChunk		dw 0

	DEFINE OD_FAST 1
	DEFINE OD_SAVE 0
	DEFINE OD_FILES 0
	include "lib/opuslib.asm"
	UNDEFINE OD_FAST
	UNDEFINE OD_SAVE
	UNDEFINE OD_FILES

GsPlanNone	db #FF
	endif

;--------------------------------------------------------------------------------
	ifdef LOADER_MGT
;MGT (+D / DISCiPLE). Файл - цепочка секторов по 510 байт данных; данные моноблока
;лежат сразу за BASIC-частью с теми же смещениями (в единицах по 256 байт), что на
;TR-DOS (DiskLayout.asm, GsPlan). Смещение в файле -> номер сектора файла (/510) ->
;дорожка/сектор: вычисляется, если файл непрерывен, иначе - обход цепочки.
MGT_CHUNK	= 4096			;кусок чтения (для индикатора)
MGT_TPS		= 80			;дорожек на сторону (стандартный диск 800K)

;Загрузка файла, байт в байт.
;IN:	hl - запись файла (2 байта длины, 2 байта смещения в единицах по 256), de - адрес
LoadFile
	ld (LfRecord),hl
	ld (LfStart),de
	ld (LfAddr),de
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld (LfLeft),de
	ld e,(hl)
	inc hl
	ld d,(hl)			;de - смещение в единицах по 256
	ld hl,(MgtBase)			;c:h:l = MgtBase + de * 256
	ld a,h
	add a,e
	ld h,a
	ld a,d
	adc a,0
	ld c,a
	call Div510			;hl - сектор файла, de - смещение в нём
	push de
	call MgtSeek
	pop hl
	ld (pd_ofs),hl
_1LoadFile
	ld hl,(LfLeft)
	ld a,h
	or l
	ret z
	ld de,MGT_CHUNK			;кусок = min(осталось, MGT_CHUNK)
	or a
	sbc hl,de
	add hl,de
	jr c,_2LoadFile
	ex de,hl
_2LoadFile
	ld (LfChunk),hl
	ld b,h
	ld c,l
	ld hl,(LfAddr)
	call pd_read			;hl - за прочитанным
	jr c,_errLoadFile
	ld (LfAddr),hl
	ld de,(LfChunk)
	ld hl,(LfLeft)
	or a
	sbc hl,de
	ld (LfLeft),hl
	ld a,e				;единицы индикатора: (кусок + 255) / 256
	add a,#FF
	ld a,d
	adc a,0
	call ProgressAdd
	jr _1LoadFile
_errLoadFile
	ld a,2				;ошибка (pd_read уже повторял): красный бордюр
	out (#FE),a			;и весь файл заново (позиция внутри куска неизвестна)
	ld hl,(LfRecord)
	ld de,(LfStart)
	jp LoadFile

;hl = c:h:l / 510, de = остаток
Div510
	ld de,0
	ld b,24
_1Div510
	add hl,hl
	rl c
	rl e
	rl d
	ld a,e
	sub 510 & 255
	ld a,d
	sbc a,510 >> 8
	jr c,_2Div510
	ld d,a
	ld a,e
	sub 510 & 255
	ld e,a
	inc l
_2Div510
	djnz _1Div510
	ret

;Позиция потока pdio на сектор hl файла (0 - первый)
MgtSeek
	ld a,(MgtContig)
	or a
	jr z,_1MgtSeek
	ld de,(MgtFirstIdx)
	add hl,de
	call MgtTS
	ld (pd_pos),de
	ret
_1MgtSeek
	ld de,(MgtCurQ)			;назад: обход с начала файла
	or a
	sbc hl,de
	jr nc,_2MgtSeek
	add hl,de
	ld de,(MgtFirst)
	ld (MgtCur),de
	ld de,0
	ld (MgtCurQ),de
_2MgtSeek
	ld b,h				;bc - сколько ссылок пройти
	ld c,l
_3MgtSeek
	ld de,(MgtCur)
	ld a,b
	or c
	jr z,_4MgtSeek
	push bc
	ld hl,0				;сектор целиком в никуда, кроме ссылки
	ld (pd_c1),hl
	ld (pd_c2),hl
	call pd_sect
	pop bc
	jr c,_3MgtSeek			;(pd_sect уже повторял: пробуем ещё)
	ld a,(pd_lraw)
	ld d,a
	ld a,(pd_lraw+1)
	ld e,a
	ld (MgtCur),de
	ld hl,(MgtCurQ)
	inc hl
	ld (MgtCurQ),hl
	dec bc
	jr _3MgtSeek
_4MgtSeek
	ld (pd_pos),de
	ret

;Номер сектора в порядке выделения G+DOS: сторона 0 с дорожки 4, затем сторона 1
;IN:	d - дорожка (+128 - сторона 1), e - сектор (1..10)	OUT: hl
MgtIndex
	ld a,d
	sub 4
	bit 7,d
	jr z,_1MgtIndex
	ld a,d
	and #7F
	add a,MGT_TPS - 4
_1MgtIndex
	ld l,a
	ld h,0
	add hl,hl
	ld b,h
	ld c,l
	add hl,hl
	add hl,hl
	add hl,bc			;* 10
	ld a,e
	dec a
	add a,l
	ld l,a
	ret nc
	inc h
	ret

;Обратно: hl - номер -> d - дорожка, e - сектор
MgtTS
	ld b,4
	ld de,(MGT_TPS - 4) * 10
	or a
	sbc hl,de
	jr c,_1MgtTS
	ld b,128
	jr _2MgtTS
_1MgtTS
	add hl,de
_2MgtTS
	ld de,10
_3MgtTS
	or a
	sbc hl,de
	jr c,_4MgtTS
	inc b
	jr _3MgtTS
_4MgtTS
	add hl,de
	ld d,b
	ld e,l
	inc e
	ret

;"Горячий RUN" (только G+DOS: PATCH возвращает HL = 0): испортить контрольную сумму
;системы, чтобы RUN после кнопки RESET снова загрузил систему и auto. Интерфейс
;отключается через оба порта (+D - #E7, DISCiPLE - #BB; чужой порт не декодируется).
MgtWarmRun
	rst 8
	db #47
	ld a,h
	or l
	jr nz,_1MgtWarmRun
	ld hl,#39FF
	inc (hl)
_1MgtWarmRun
	out (#E7),a
	out (#BB),a
	ret

MgtName		db "SeaDragon "
MgtBase		dw 0			;смещение данных в файле
MgtFirst	dw 0			;первый сектор файла (e - сектор, d - дорожка)
MgtFirstIdx	dw 0
MgtContig	db 0
MgtIface	db 0
MgtCur		dw 0			;обход цепочки: текущий сектор и его номер
MgtCurQ		dw 0
LfRecord	dw 0
LfStart		dw 0
LfAddr		dw 0
LfLeft		dw 0
LfChunk		dw 0

	DEFINE PD_IF 0
	DEFINE PD_WRITE 0
	DEFINE PD_FILES 1
	;буфер сектора и циклы приёма байта - в неконкурентной памяти (иначе ULA
	;замедляет их и байты теряются): между частью GS (до #B27F) и сжатым основным
	;блоком (с MAIN_PACKED_ADDR); этот участок не занят всё время загрузки
	DEFINE PD_BUF #B290
	DEFINE PD_FAST #B490
	include "lib/pdio.asm"
	UNDEFINE PD_IF
	UNDEFINE PD_WRITE
	UNDEFINE PD_FILES
	UNDEFINE PD_BUF
	UNDEFINE PD_FAST
	endif

;--------------------------------------------------------------------------------
	ifdef LOADER_TAPE
;Загрузка блоками по TAPE_CHUNK байт (каждый - отдельный блок без заголовка).
;IN:	hl - запись файла (2 байта длины, 2 байта смещения - не используется), de - адрес
LoadFile
	push de
	ld e,(hl)
	inc hl
	ld d,(hl)
	pop hl
;IN:	hl - адрес, de - длина
LoadRange
	ld a,d
	or e
	ret z
	push hl				;адрес
	push de				;осталось
	ld hl,TAPE_CHUNK
	or a
	sbc hl,de
	jr nc,_1LoadRange		;остаток не больше куска
	ld de,TAPE_CHUNK
_1LoadRange
	pop bc
	pop hl
	push hl
	push bc
	push de				;кусок
	push hl
	pop ix
	ld a,#FF			;блок данных
	scf				;загрузка, а не проверка
	call #0556			;LD-BYTES
	jr nc,TapeError
	pop de				;кусок
	ld a,e
	add a,#FF
	ld a,d
	adc a,0
	call ProgressAdd
	pop hl				;осталось
	or a
	sbc hl,de
	ex (sp),hl			;hl - адрес, на стеке - новый остаток
	add hl,de
	pop de
	jr LoadRange
TapeError
	rst 8				;R Tape loading error
	db #1A

	endif

;Печать строки шрифтом игры (assets/fonts/main.png, символы 32..127)
;IN:	hl - строка (0 - конец), de - адрес знакоместа на экране
PrintText
	ld a,(hl)
	or a
	ret z
	push hl
	push de
	ld l,a
	ld h,0
	add hl,hl
	add hl,hl
	add hl,hl
	ld bc,LoaderFont - 32 * 8
	add hl,bc
	ld b,8
_1PrintText
	ld a,(hl)
	ld (de),a
	inc hl
	inc d
	djnz _1PrintText
	pop de
	pop hl
	inc hl
	inc e
	jr PrintText

TitleText	db "Sea Dragon", 0
TITLE_LEN	= $ - TitleText - 1
AuthorText	db "(C) 2010 Andrew Zhiglov", 0
AUTHOR_LEN	= $ - AuthorText - 1
LoaderFont	incbin "fonts/main.fnt"

	include "loader/WaveReveal.asm"

;Заглушка: копируется в LOADER_STUB в самом начале. Распаковщик ZX0 из неё
;зовёт и сам загрузчик; в конце она распаковывает основной блок на место
;(поверх загрузчика) и запускает игру.
StubCode
	disp LOADER_STUB
	ld hl,MAIN_PACKED_ADDR
	ld de,START_ORG
	call dzx0_standard
StubGs
	ld a,#00
	ld (AvailableDevices),a
StubNext
	ld a,#00			;Next: музыкальная страница NXP (0 - нет)
	ld (NextMusicPage),a
	jp Start
	include "lib/dzx0_standard.asm"
	ent
StubCodeEnd

Is128	db 0
IsNext	db 0
GsReady	db 0		;GS найден - закачиваем
GsLoad	db 0		;данные GS читаются (с GS или с ленты с данными GS)
Done	dw 0
Scale	dw 0

;Файлы: 2 байта длины, 2 байта смещения в секторах от начала данных моноблока
;(смещения - src/loader/DiskLayout.asm)
FILE_ENTRY_SIZE	= 4
FileScreen	dw PACKED_SCREEN_SIZE, OFS_SCREEN
FileGsUploader	dw @GSL.EndGsUploader - @GSL.GSLoader, OFS_GS
FileMain	dw PACKED_MAIN_SIZE, OFS_MAIN
;Страницы 128K в порядке загрузки: номер страницы, файл
PageList
		db AY_MUSIC_PAGE
		dw PACKED_P3_SIZE, OFS_P3
		db AY_SOUND_PAGE
		dw PACKED_P1_SIZE, OFS_P1
		db IO_PAGE
		dw PACKED_P4_SIZE, OFS_P4
		db AY_MELODY_PAGE
		dw PACKED_P6_SIZE, OFS_P6
		db #FF

LoaderEnd
	if LoaderEnd > PAGE_PACKED
		assert 0
		display "Ошибка: загрузчик не помещается в #6000-#6FFF"
	endif
	if StubCodeEnd - StubCode > LOADER_ORG - LOADER_STUB
		assert 0
		display "Ошибка: заглушка не помещается под загрузчиком"
	endif
	ifdef LOADER_MGT
	if MAIN_PACKED_ADDR < #B490 + pd_fast_len || GENERAL_SOUND_LOADER_DATA + 16000 > #B290
		assert 0
		display "Ошибка: циклы pdio (#B300) налезают на данные"
	endif
	endif
	if MAIN_PACKED_ADDR < LoaderEnd
		assert 0
		display "Ошибка: сжатый основной блок налезает на загрузчик"
	endif
