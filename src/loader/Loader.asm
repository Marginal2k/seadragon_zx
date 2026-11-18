; Sea Dragon machine-code loader.
;
; Assembled several times from SeaDragon.asm, once per medium:
;   LOADER_TRDOS    - files are looked up in the TR-DOS catalogue by name
;   LOADER_TAPE     - headerless tape blocks in a fixed order, cut into TAPE_CHUNK pieces
;   LOADER_TAPE_GS  - (with LOADER_TAPE) the tape also carries the General Sound data
;
; Memory while loading:
;   #4000  screen                  #5F00  final stub (+ stack below it)
;   #6270  GS uploader (sd_gs)     #6700  GS data part (unpacked, <= 16000 bytes)
;   #8000  picture for the reveal  #9B00  reveal map (768)
;   #B000  this loader (< #BF00)   #BF00  TR-DOS catalogue sector
;   packed GS part: moved to the very top of memory before unpacking (>= #C000)
;
; Steps:
;   1. load the picture, reveal it with a wave (random direction every time);
;   2. detect 128K and General Sound; with GS: load the uploader and send the
;      module and samples to GS (no questions asked);
;   3. load the 128K pages 3, 1, 4, 6 at #C000 (disk: 128K only; tape: always,
;      the blocks cannot be skipped) and the main block at #6000;
;      the 4K of the main block that covers this loader (#B000-#BFFF) is loaded
;      last, by a small stub copied below #6000;
;   4. the stub tells the game whether GS is ready (AvailableDevices) and starts it.
; A progress bar under the picture shows the amount loaded (in 256-byte units).

LOADER_STUB	= #5F00
BAR_ADDRESS	= #53E7		;знакоместо (23, 7), пиксельная строка 3
BAR_CELLS	= 18		;ширина в знакоместах (колонки 7..24 картинки пусты)
MAIN_LOW_SIZE	= LOADER_ORG - START_ORG		;до загрузчика
MAIN_HIGH_SIZE	= MainBlockEnd - #C000			;после загрузчика

	org LOADER_ORG
LoaderStart
	di
	ld sp,LOADER_STUB
	ei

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
	ld de,REVEAL_PICTURE
	call LoadFile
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
	ld de,#C000
	call LoadFile
	pop hl
	ld de,FILE_ENTRY_SIZE
	add hl,de
	jr NextPage
PagesDone

	;--- основной блок: всё, кроме 4K под загрузчиком
	ld a,DEFAULT_PAGE
	call SetPage
	call LoadMain

	;--- заглушка ниже #6000 догружает #B000-#BFFF и запускает игру
	ld a,(GsReady)
	and 1<<VARIABLES_SOUND_DEVICE_BIT_GS
	ld (StubCode + StubGs - LOADER_STUB + 1),a
	ld hl,StubCode
	ld de,LOADER_STUB
	ld bc,StubCodeEnd - StubCode
	ldir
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
	push hl
	ld hl,9
	add hl,de
	ld a,(hl)			;младший байт длины
	inc hl
	ld b,(hl)			;старший
	inc hl
	ex de,hl			;de -> след. запись
	pop hl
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
;IN:	hl - запись файла (8 байт имени + 1 байт типа + 2 байта длины), de - адрес
LoadFile
	push de
	call FindFile
	pop hl
	jr ReadSectors

;Основной блок: секторы 0..79 -> #6000, 96..конец -> #C000, 80..95 - заглушке
LoadMain
	ld hl,FileMain
	call FindFile			;de - позиция, b - секторов
	ld a,b
	sub MAIN_LOW_SIZE / 256 + 16
	push af				;секторов после загрузчика
	ld b,MAIN_LOW_SIZE / 256
	ld hl,START_ORG
	call ReadSectors		;de - позиция сразу после прочитанного
	ld (StubCode + StubPosition - LOADER_STUB + 1),de
	ld a,16
	call AdvancePosition
	pop af
	ld b,a
	ld hl,#C000
	call ReadSectors
	ld a,16				;последние 4K считаем сразу
	jp ProgressAdd

;Поиск файла в каталоге
;IN:	hl - запись файла
;OUT:	d - дорожка, e - сектор, b - число секторов
FindFile
	ld (FileName),hl
	ld de,0				;d - дорожка 0, e - сектор каталога 0..7
_1FindFile
	push de
	ld hl,CATALOG_BUFFER
	ld bc,#0105			;b - 1 сектор, c - 5: чтение секторов
	call #3D13
	pop de
	ld ix,CATALOG_BUFFER
	ld b,16
_2FindFile
	ld a,(ix+0)
	or a
	jr z,FileNotFound		;конец каталога
	push bc
	push de
	push ix
	pop hl
	ld de,(FileName)
	ld b,9
_3FindFile
	ld a,(de)
	cp (hl)
	jr nz,_4FindFile
	inc hl
	inc de
	djnz _3FindFile
	pop de
	pop bc
	ld b,(ix+13)
	ld e,(ix+14)
	ld d,(ix+15)
	ret
_4FindFile
	pop de
	pop bc
	push de
	ld de,16
	add ix,de
	pop de
	djnz _2FindFile
	inc e
	ld a,e
	cp 8
	jr c,_1FindFile
FileNotFound
	ld a,2				;красный бордюр: файла нет на диске
	out (#FE),a
	di
	halt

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

FileName	dw 0

;Заглушка: копируется в LOADER_STUB
StubCode
	disp LOADER_STUB
StubPosition
	ld de,#0000
	ld hl,LOADER_ORG
	ld bc,#1005			;16 секторов
	call #3D13
StubGs
	ld a,#00
	ld (AvailableDevices),a
	jp Start
	ent
StubCodeEnd
	endif

;--------------------------------------------------------------------------------
	ifdef LOADER_TAPE
;Загрузка блоками по TAPE_CHUNK байт (каждый - отдельный блок без заголовка).
;IN:	hl - запись файла (8 байт имени + 1 байт типа + 2 байта длины), de - адрес
LoadFile
	push de
	ld de,9
	add hl,de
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

;Основной блок на ленте: куски до загрузчика, куски после него, кусок #B000 - последним
LoadMain
	ld hl,START_ORG
	ld de,MAIN_LOW_SIZE
	call LoadRange
	ld hl,#C000
	ld de,MAIN_HIGH_SIZE
	call LoadRange
	ld a,16
	jp ProgressAdd

;Заглушка: копируется в LOADER_STUB
StubCode
	disp LOADER_STUB
	ld ix,LOADER_ORG
	ld de,TAPE_CHUNK
	ld a,#FF
	scf
	call #0556
	jr c,StubGs
	rst 8
	db #1A
StubGs
	ld a,#00
	ld (AvailableDevices),a
	jp Start
	ent
StubCodeEnd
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

Is128	db 0
GsReady	db 0		;GS найден - закачиваем
GsLoad	db 0		;данные GS читаются (с GS или с ленты с данными GS)
Done	dw 0
Scale	dw 0

;Файлы: 8 байт имени, 1 байт типа, 2 байта длины
FILE_ENTRY_SIZE	= 11
FileScreen	db "sd_scr  C"
		dw 6912
FileGsUploader	db "sd_gs   C"
		dw @GSL.EndGsUploader - @GSL.GSLoader
FileMain	db "sd_main C"
		dw MainBlockEnd - START_ORG
;Страницы 128K в порядке загрузки: номер страницы, файл
PageList
		db AY_MUSIC_PAGE
		db "sd_p3   C"
		dw AYMusicPageEnd - #C000
		db AY_SOUND_PAGE
		db "sd_p1   C"
		dw AYSoundPageEnd - #C000
		db IO_PAGE
		db "sd_p4   C"
		dw IOPageEnd - #C000
		db AY_MELODY_PAGE
		db "sd_p6   C"
		dw AYMelodyPageEnd - #C000
		db #FF

LoaderEnd
	if LoaderEnd > CATALOG_BUFFER
		assert 0
		display "Ошибка: загрузчик не помещается в #B000-#BEFF"
	endif
	if LOADER_ORG != START_ORG + 5 * TAPE_CHUNK || MainBlockEnd <= #C000
		assert 0
		display "Ошибка: загрузчик должен занимать ровно 6-й кусок основного блока"
	endif
