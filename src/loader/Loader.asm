; Sea Dragon machine-code loader.
;
; Assembled several times from SeaDragon.asm, once per medium:
;   LOADER_TRDOS    - monoblock: everything lies in sectors right after the loader;
;                     the start is taken from #5CF4, data are read with #3D13 / C=5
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
BAR_ADDRESS	= #53E7		;знакоместо (23, 7), пиксельная строка 3
BAR_CELLS	= 18		;ширина в знакоместах (колонки 7..24 картинки пусты)
MAIN_PACKED_ADDR = MainBlockEnd + PACKED_MAIN_DELTA - PACKED_MAIN_SIZE	;распаковка на месте

	org LOADER_ORG
LoaderStart
	di
	ld sp,LOADER_STUB
	ei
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
	ld a,(Is128)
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

	call ProgressInit

	ld a,(GsLoad)
	or a
	call nz,UploadGs

	;--- страницы 128K
	ifdef LOADER_TRDOS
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

;--------------------------------------------------------------------------------
;Закачка в GS по плану GSL.GsPlan (лежит в загруженном sd_gs).
;Если (GsReady) = 0, части только читаются (лента с данными GS на машине без GS).
UploadGs
	ld a,10
	call CallGs			;+0 InitLoader (смещение 10 - 10)
	ld hl,@GSL.GsPlan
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
	ld a,(GsLoad)
	or a
	jr z,_2ProgressInit
	ld de,@GSL.GsPlan
_1ProgressInit
	ld a,(de)			;тип
	inc de
	cp #FF
	jr z,_2ProgressInit
	ld a,(de)			;число частей
	inc de
	ld b,a
_3ProgressInit
	push bc
	call AddUnits			;hl += единицы файла (de - запись), de -> след. запись
	pop bc
	djnz _3ProgressInit
	jr _1ProgressInit
_2ProgressInit
	ex de,hl			;de - сумма
	ld a,(Is128)
	ifdef LOADER_TRDOS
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
	add hl,de			;логический сектор = дорожка * 16 + сектор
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
	jp Start
	include "lib/dzx0_standard.asm"
	ent
StubCodeEnd

Is128	db 0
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
	if MAIN_PACKED_ADDR < LoaderEnd
		assert 0
		display "Ошибка: сжатый основной блок налезает на загрузчик"
	endif
