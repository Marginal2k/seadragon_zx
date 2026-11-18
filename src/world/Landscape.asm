	display $, " ", /D, $, "                Размер=", /D, EndLandscape - $, " Landscape.zx"
;инициализация ландшафта
;Запускать только 1 раз! в начале
;сохраняет координаты X тайлов в отдельной области памяти LandscapeXCoordinates
InitLandscape ;{
	;пробегаемся по данным ландшафта
	;и сохраняем каждый 4 байт
	ld hl,Landdata + 3
	ld de,LandscapeXCoordinates
_1InitLandscape
	ldi
	inc hl
	inc hl
	inc hl

	push hl
	ld bc,EndLanddata
	and a
	sbc hl,bc
	pop hl
	jr c,_1InitLandscape
	;ret
;}

;инициализация ландшафта
;Запускать только 1 раз! в начале
;сохраняет координаты X тайлов в отдельной области памяти LandscapeXCoordinates
InitLandscapeAtr ;{
	;пробегаемся по данным ландшафта
	;и сохраняем каждый 2 байт
	ld hl,LanddataAtr + 1
	ld de,LandscapeAtrXCoordinates
_1InitLandscapeAtr
	ldi
	inc hl

	push hl
	ld bc,EndLanddataAtr
	and a
	sbc hl,bc
	pop hl
	jr c,_1InitLandscapeAtr
	ret
;}


;OUT:	bc - адрес начала строки ландшафта
;	de - адрес начала знакостроки экрана
;	hl - на след.
GetAdrOfZnakoline ;{
	ld e,(hl)
	inc l		
	ld d,(hl)	;de - адрес начала знакостроки экрана
	inc l		

	ld c,(hl)
	inc l
	ld b,(hl)	;bc - адрес строки ландшафта
	inc l

	;inc l		;пропуск адреса буфера спрайтов
	;inc l		;пропуск адреса буфера спрайтов

	;inc l		;пропуск адреса перехода
	;inc l		;пропуск адреса перехода
			;встали на след указатель начала строки
	ret
;}

;пробегается по ландшафту 
;0) Восстанавливает координаты X тайлов
;1) Копируем исходные указатели начал строк в рабочие указатели
;2) устанавливает адреса в правое знакоместо экрана
;4) записывает адрес процедуры печати тайла (младший байт только с взведенным флагом бит 0) 
StartLandscape ;{
	;пробегаемся по данным ландшафта
	;0) Восстанавливает координаты X тайлов
	ld de,Landdata + 3
	ld hl,LandscapeXCoordinates
_5StartLandscape
	ldi
	inc de
	inc de
	inc de

	push hl
	ld hl,EndLanddata
	and a
	sbc hl,de
	pop hl
	jr nc,_5StartLandscape

	;1) Копируем исходные указатели начал строк в рабочие указатели
	ld bc,NUMBER_OF_ZNAKOLINES*256 + 255
	ld hl,InitialLinePtrs	;указатель на исходные указатели начала строк
	ld de,LeftLandPtrs+2	;укзатель на указатели

_2StartLandscape	
	ldi
	ldi
	
	inc de	;пропуск адрес экрана правого края
	inc de	;пропуск адрес экрана правого края
	
	;inc de	;пропуск сохраненного sp
	;inc de	;пропуск сохраненного sp
	
	djnz _2StartLandscape	


	;пробегается по ландшафту 
	ld b,NUMBER_OF_ZNAKOLINES
	ld hl,LeftLandPtrs	;укзатель на указатели начал строк
	
	;цикл по строкам
_1StartLandscape
	push bc
	
	;возьмем данные для текущей строки данных
	call GetAdrOfZnakoline	;bc,de,hl
;OUT:	bc - адрес начала строки ландшафта
;	de - адрес начала знакостроки экрана
;	hl - на след.

	push hl
	push de
	push bc
	;возьмем данные для следующей строки
	call GetAdrOfZnakoline	;bc,de,hl
	;нас интересует только адрес следующей строки данных
	ld (_3StartLandscape+1),bc
	pop bc
	pop de
	pop hl
	
	;цикл по тайлам в строке
_4StartLandscape
	;Устанавливаем адрес (high) печати тайла на EndParseTileBufferProcedures
	inc bc	;встали на адрес (high) печати тайла
	ld a,high EndParseTileBufferProcedures
	ld (bc),a
	inc bc	;встали на адрес тайла

	;взводим флаг
	ld a,(bc)
	or #01
	ld (bc),a	

	inc bc	;встали на X тайла
	inc bc	;встали на след.тайл

	push hl
	
	;проверим пробежали ли всю строку
	;для этого из указателя след строки вычитаем указатель текущей
_3StartLandscape	
	ld hl,#0000
	scf
	sbc hl,bc	

	pop hl
	jr nc,_4StartLandscape	;продолжаем с этой строкой

	;переход на след строку
	pop bc
	djnz _1StartLandscape
	ret
;}

;пробегается по атирбутам ландшафта
;0) Восстанавливает координаты X тайлов
;1) Копируем исходные указатели начал строк в рабочие указатели
;2) Пробегается по данным и взводит флаг в атрибуте
StartAtrLandscape ;{
	;0) Восстанавливает координаты X тайлов
	ld de,LanddataAtr + 1
	ld hl,LandscapeAtrXCoordinates
_5StartLandscapeAtr
	ldi
	inc de

	push hl
	ld hl,EndLanddataAtr
	and a
	sbc hl,de
	pop hl
	jr nc,_5StartLandscapeAtr

	;1) Копируем исходные указатели начал строк в рабочие указатели
	ld bc,NUMBER_OF_ZNAKOLINES*256 + 255
	ld hl,InitialLineAtrPtrs	;указатель на указатели начала строк
	ld de,LeftLandAtrPtrs	;укзатель на указатели

_1StartAtrLandscape	
	inc de	;пропуск адрес экрана правого края
	inc de	;пропуск адрес экрана правого края

	ldi
	ldi
	
	inc de	;пропуск адреса перехода
	inc de	;пропуск адреса перехода
	
	djnz _1StartAtrLandscape

	;2) Пробегается по данным и взводит флаг в атрибуте
	ld hl,LanddataAtr
	ld de,EndLanddataAtr
_2StartAtrLandscape
	set 7,(hl)
	inc hl
	inc hl
	push hl
	and a
	sbc hl,de
	pop hl
	jr c,_2StartAtrLandscape

	ret
;}

;прокручивает карту вхолостую до заданного X 
;IN:	bc - X ландшафта до которой нужно встать
;	(ScreenX)
MapSkip ;{
	ld a,b
	or c
	ret z
_1MapSkip	
	push bc
	call ShiftLandscape
	call ShiftAndPrnAtrLandscape
	call ObjectsSkip
	
	ld hl,(ScreenX)
	inc hl
	ld (ScreenX),hl
	and a
	pop bc
	sbc hl,bc
	ret z
	jr _1MapSkip
;}

;смещает адреса начала атрострок указателей LeftLandAtrPtrs
;IN:	d - смещение
OffsetAtrAddresses ;{
	ld b,NUMBER_OF_ZNAKOLINES
	ld hl,LeftLandAtrPtrs + 1
_1OffsetAtrAddresses
	ld a,(hl)
	add a,d
	ld (hl),a
	ld a,l
	add a,6
	ld l,a
	djnz _1OffsetAtrAddresses
	ret
;}

;IN:	hl - указатель на LandscapeAreas
;OUT:	указатели, 
;	(ScreenX), 
;	инициализированное, но не обязательно включенное управление от робота
StartMapFromArea ;{
	ld (LastAreaPtr),hl
	call GetLandscapeAreaData	;bc,de,hl
;}		

;Устанавливает карту в начало и
;прокручивает вхолостую до заданного X
;Затем прокручивает с печатью на экран вперед
;Устанавливает скорость скролла ландшафта в 0
;Создает при необходимости подлодку
;IN:	a - номер музыкального события
;	bc - X ландшафта до которой нужно встать
;	de - XY подлодки (если Y==0 то подлодка не создается)
;	hl - адрес данных управления для робота
;OUT:	указатели, 
;	(ScreenX), 
;	инициализированное, но не обязательно включенное управление от робота
;	музыкальное событие
StartMap ;{
	push af
	push de
	push bc

	;инициализируем управление от робота
	call StartRobotControl
	
	;xor a	
	ld a,MUSIC_EVENT_PAUSE_MUSIC
	call MusicEvent
	xor a	;ld a,SOUND_EFFECT_EVENT_STOP_EFFECT
	call SoundEffectEvent
	
	;всё обнуляем
	call StartAtrLandscape
	call StartLandscape
	ld hl,ObjectsLandscape
	ld (PtrObjectsLandscape),hl
	ld hl,0
	ld (ScreenX),hl
	call ClearObjectData
	call ClearAllBuffers
	xor a
	ld (ShiftCount),a

	;переставляем вывод в теневой экран
	ld d,high ScreenAtrBuffer - #58
	call OffsetAtrAddresses

	pop bc
	call MapSkip

	call ClearScreen

	ld a,LANDSCAPE_PAGE_SCROLL_SPEED		;скорость скроллинга
	ld (LandscapeSpeed),a

	;разрешаем очищать буфер
	ld a,#00
	ORG $ - 1
	scf	
	ld (CommandForEnablePrintBuffers),a
	
	;Запрещаем вывод укороченных тайлов
	ld a,#00
	ORG $ - 1
	jr _1StartMap	;получилось ld a,[код команды jr]
	ORG $ - 1
	ld (CommandForEnableSimpleTile),a
	
	;Цикл прокручивает карту вперед на 1 экран и печатает
	ld b,SCREEN_WIDTH
_1StartMap
	push bc	
	call Engine
	pop bc
	djnz _1StartMap

	;call ObjectsForward
	;запрещаем очищать буфер
	ld a,#00
	ORG $ - 1
	or a	
	ld (CommandForEnablePrintBuffers),a

	pop bc	;XY подлодки
	ld a,c
	or b
	;создаем подлодку в точке bc
	call nz,CreateSubmarine
	
	xor a
	ld (ControlState),a
	ld (LandscapeSpeed),a

	;2 раза, потому что чистящих буфера 2
	call Engine
	call Engine
	;и еще разок чтобы создались второстепенные объекты (тросы и т.д.)
	call Engine

	;Разрешаем вывод укороченных тайлов
	ld a,#00
	ORG $ - 1
	jr nz,_1StartMap	;получилось ld a,[код команды jr nz]
	ORG $ - 1
	ld (CommandForEnableSimpleTile),a
	
	;переставляем вывод в настоящий экран
	ld d,low -(high ScreenAtrBuffer - #58)
	call OffsetAtrAddresses

	;копируем из тени в настоящий экран
	call WaitInterrupt
	ld hl,ScreenAtrBuffer
	ld de,#5800 + (NUMBER_OF_PASS_ZNAKOLINES * SCREEN_WIDTH)
	ld bc,NUMBER_OF_ZNAKOLINES * SCREEN_WIDTH
	ldir
	pop af
	call MusicEvent
	
	ld a,MUSIC_EVENT_CONTINUE_MUSIC
	call MusicEvent
	jp PrnStatus
;}

;Сдвигает ландшафт на 1 знакоместо
; но только в определенный момент сдвига пикселей ShiftCount
;Проверяет на конец ландшафта и в случае конца
;устанавливает скорость (LandscapeSpeed) в 0
;IN:	(LandscapeSpeed)
;	(ShiftCount)
;	(ScreenX)
ShiftMap ;{
;	;Работаем только с 0-м сдвигом пикселей ландшафта
;	ld a,(ShiftCount)
;	and 7
;	ret nz
;
;	ld a,(LandscapeSpeed)
;	or a
;	ret z	;скорость на нуле

	;Проверяем на конец ландшафта
	ld hl,(ScreenX)
	ld de,LANDSCAPE_LENGTH
	and a
	sbc hl,de
	jr nc,_1ShiftMap	;Конец ландшафта

	;Двигаем на 1 знакоместо
	call ShiftLandscape
	call CheckAreaArrive
	call c,MusicEvent

ScreenX		= $ + 1
ScreenXLo	= $ + 1
ScreenXHi	= $ + 2
	ld hl,#0000
	if ScreenX >= #C000
		assert 0
		display "Ошибка! Переменная ScreenX находится не в основной памяти"
	endif
	inc hl
	ld (ScreenX),hl	
	ret

_1ShiftMap	;Конец ландшафта
	xor a
	ld (LandscapeSpeed),a
	ret
;}

;;Перезапускает область ландшафта с ближайшей пройденной
;RestartArea ;{
;	;ищем точку старта, которую уже прошли
;	ld hl,(ScreenX)
;;}	
	
;Проверка достижения области ландшафта
;Проверка осуществляется на полное равенство X
;IN:	(NextLandscapeXArea)	- Следующая непройденная X области ландшафта
;	(LastAreaPtr)		- Указатель LandscapeAreas уже прошедший (т.е. == LandscapeAreas для начала карты)
;OUT если не достигли:
;	(NextLandscapeXArea)	- не изм
;	(LastAreaPtr)		- не изм
;	Флаг в NOT CARRY
;OUT если достигли:
;	(NextLandscapeXArea)	- Следующая  непройденная X области ландшафта
;	(LastAreaPtr)		- Указатель LandscapeAreas уже прошедший
;	bc - X области ландшафта которую достигли
;	de - XY подлоки для респауна в этой области ландшафта
;	hl - адрес данных управления для робота
;	a - номер музыкального события, которое сопровождает эту область ландшафта
;	Флаг в CARRY
CheckAreaArrive ;{
NextLandscapeXArea = $ + 1
	ld hl,#0000	;Следующая непройденная X ландшафта
	ld de,(ScreenX)
	or a
	sbc hl,de
	ret nz

	;Достигли очередной области ландшафта
	;Настраиваем на следующую область
	ld hl,(LastAreaPtr)	;указатель LandscapeAreas уже прошедший
	ld bc,LANDSCAPE_AREA_DATA_LENGTH
	add hl,bc
	ld (LastAreaPtr),hl
;}	

;Возвращает данные об области ландшафта
;IN:	(LastAreaPtr) - Указатель LandscapeAreas уже прошедший (т.е. == LandscapeAreas для начала карты)
;OUT:	bc - X области ландшафта
;	de - XY подлоки для респауна в этой области ландшафта
;	hl - адрес данных управления для робота
;	a - номер музыкального события, которое сопровождает эту область ландшафта
;	(NextLandscapeXArea)	- X следующей области ландшафта
GetLandscapeAreaData ;{		
LastAreaPtr = $ + 1
	ld hl,#0000	;указатель LandscapeAreas уже прошедший
	ld c,(hl)
	inc hl
	ld b,(hl)	;bc - X ландшафта
	inc hl	

	ld e,(hl)	;Y подлодки
	inc hl
	ld d,(hl)	;X подлодки
	inc hl
	
	push bc		;X ландшафта
	ld c,(hl)
	inc hl
	ld b,(hl)	;bc - адрес данных управления для робота
	inc hl
	
	ld a,(hl)	;номера музыкального события
	inc hl		;на след.
	
	;настраиваем процедуру CheckAreaArrive на след. X
	push bc		;адрес данных управления для робота
	ld c,(hl)
	inc hl
	ld b,(hl)	;bc - X ландшафта след.
	ld hl,+(SCREEN_WIDTH/2)
	add hl,bc	;корректируем на полэкрана заступа
	ld (NextLandscapeXArea),hl
	pop hl		;адрес данных управления для робота
	pop bc		;X ландшафта
	scf
	ret
;}

StartStopLandscape ;{
	ld a,(LandscapeSpeed)
	cpl
	and 1
;}

SetLandscapeSpeed ;{
	ld (LandscapeSpeed),a
	
	ret
;}

EndLandscape
