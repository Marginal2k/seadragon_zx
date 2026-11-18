	display $, " ", /D, $, "                Размер=", /D, EndEngine - $, " Engine.zx"

ConfigCurrentLevel ;{
	ld a,(Level)
;}

;сконфигурируем выставя задержки в цикле Engine
;IN:	a - Level
ConfigLevel ;{
	ld e,a
	ld d,0
	ld hl,DelaysForLevels - 1
	add hl,de
	ld a,(hl)
	ld (LevelDelay + 1),a
	ret
;}

;Ожидание прерывания с обработкой бипера
WaitInterrupt ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	ld a,102/BEEP_SFX_TIMER_TACTS_KOEF	;учитываем отработанное время
	call TrySFXPlayer4
	ld a,(de)
	ld a,(de)	;лишняя задержка на несколько тактов чтобы выровнять под коэффициент BEEP_SFX_TIMER_TACTS_KOEF
	endif	

	bit VARIABLES_FLAGS_BIT_INTERRUPT_PROCESSED,(iy + IDX_VARIABLES_FLAGS)
	jr z,WaitInterrupt	;ждем прерывание

	res VARIABLES_FLAGS_BIT_INTERRUPT_PROCESSED,(iy + IDX_VARIABLES_FLAGS)
	ret
;}

;Ожидание прерывания с обработкой бипера и Вызов движка в зависимости от задержки LevelDelayCount
WaitInterruptAndEngine;{
	call WaitInterrupt

	;вычислим что нужно делать, идти на цикл, или снова ждать прерывание
LevelDelayCount
	ld a,#00
LevelDelay
	add a,0
	ld (LevelDelayCount + 1),a
	jr c,WaitInterruptAndEngine

	;jr Engine	
;}

;Процедура движка обработки и отрисовки
Engine ;{
	bit VARIABLES_FLAGS_BIT_INVISIBILITY,(iy + IDX_VARIABLES_FLAGS)
	call nz,SetBorderForDebug
	call ProcessClearnBuffer

;На 0-м сдвиге, двигаем и печатаем атрибуты ландшафта
_5Engine;{
	ld a,(ShiftCount)
	and 7
	jr nz,_1Engine
	ld a,(LandscapeSpeed)
	or a
	call nz,ShiftAndPrnAtrLandscape
;}
	
_1Engine
	;обнуляем коллизию лодки
	xor a
	ld (SubmarineParameter),a

	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	ld a,1600/BEEP_SFX_TIMER_TACTS_KOEF	;учитываем отработанное время (усредненное по 8 кадрам)
	call TrySFXPlayer4
	endif	

	call SetBanksForTiles
	call PrnScreen


	call ExchangeClearnBuffers
	call ClearBuffers
	call OperateObjects
CommandForEnablePrintBuffers
	or a
	call c,ClearBuffers
	call CloseBuffers


	ld a,(LandscapeSpeed)
	or a
	jr z,_2Engine
	;На 0-м сдвиге 
	;вдвигаем объекты
	;Двигаем ландшафт на знакоместо
	;Изменяем координату X правого края видимого окна в ландшафте
	ld a,(ShiftCount)
	and 7
	jr nz,_2Engine
	
	call ObjectsForward
	call ShiftMap

;Изменяем ShiftCount в соответствии со скоростью
_2Engine ;{
;	ld a,(LandscapeSpeed)			;13
;	or a					;4
;	jr z,_4Engine				;7
;	dec (iy + IDX_VARIABLES_SHIFT_COUNT)	;19=43
	ld a,(ShiftCount)
	sub (iy + IDX_VARIABLES_LANDSCAPE_SPEED)
	ld (ShiftCount),a
;}

;Изредка издаем звук сонара 
_4Engine	;{
	ld a,(FrameCount)
	;and %01111111
	or a
	jr nz,_3Engine
	ld a,SONAR_SOUND_RANDOM
	call Random
	ld a,SOUND_EFFECT_EVENT_SONAR
	call z,SoundEffectEvent
;}

;Увеличиваем счетчик кадров
_3Engine ;{
	inc (iy + IDX_VARIABLES_FRAME_COUNT)
;}

	bit VARIABLES_FLAGS_BIT_INVISIBILITY,(iy + IDX_VARIABLES_FLAGS)
	ret z

	;ifdef DEBUG
	xor a
	out	(#fe),a
	;endif	
	ret
;}

;Меняет местами чистящий буфер предназначенный для вывода на экран
;с чистящим буфером предназначенный для заполнения
ExchangeClearnBuffers ;{
	ld a,(_1ProcessClearnBuffer + 2)

	ld (_1ClearClearnBuffer + 2),a
	ld (CloseClearnBuffer + 2),a
	ld (_1FillTwoBuffers + 2),a

	xor #01
	ld (_1ProcessClearnBuffer + 2),a

	ret
;}

ClearAllBuffers ;{
	call ClearBuffers
	call CloseBuffers
	call ExchangeClearnBuffers
	call ClearBuffers
	jp CloseBuffers
;}	

;очистка буферов спрайтов установкой адреса начала буфера в исходное
ClearBuffers ;{
;	ld a,low SpriteBuffer02 + SIZE_OF_SPRITE_BUFFER - 3
;;	ld (SpriteBuffer00 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer02 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer04 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer06 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer08 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer10 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer12 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer14 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer16 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer18 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer20 + SIZE_OF_SPRITE_BUFFER - 1),a
;;	ld (SpriteBuffer22 + SIZE_OF_SPRITE_BUFFER - 1),a
;	
;	add a,SIZE_OF_SPRITE_BUFFER
;;	ld (SpriteBuffer01 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer03 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer05 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer07 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer09 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer11 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer13 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer15 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer17 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer19 + SIZE_OF_SPRITE_BUFFER - 1),a
;	ld (SpriteBuffer21 + SIZE_OF_SPRITE_BUFFER - 1),a
;;	ld (SpriteBuffer23 + SIZE_OF_SPRITE_BUFFER - 1),a
;
;;Очистка текущего чистящего буфера
;;ClearClearnBuffer
;	ld a,1
;_1ClearClearnBuffer
;	ld (ClearnBuffer0),a
	

	ld a,low SpriteBuffer02 + SIZE_OF_SPRITE_BUFFER - 3
	ld hl,SpriteBuffer02 + SIZE_OF_SPRITE_BUFFER - 1
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a

	ld hl,SpriteBuffer03 + SIZE_OF_SPRITE_BUFFER - 1
	add a,SIZE_OF_SPRITE_BUFFER

	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a

	
;Очистка текущего чистящего буфера
;ClearClearnBuffer
	ld a,1
_1ClearClearnBuffer
	ld (ClearnBuffer0),a
	
	ret
;}

;Запись адреса процедуры-терминатора в конец всех буферов,
;а также сохраненного sp
CloseBuffers ;{
	;Запись адреса процедуры-терминатора в конец чистящего буфера
CloseClearnBuffer
	ld hl,ClearnBuffer0
	ifdef WAVES
	ld de,ClearWaves
	else
	ld de,RestoreSPAndReturn
	endif
	MacroCloseBuffer
	ret
;}

;печать видимой части ландшафта
;IN:	LeftLandPtrs
PrnScreen ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;ld a,2300/BEEP_SFX_TIMER_TACTS_KOEF	;учитываем отработанное время
	;call TrySFXPlayer2
	;инициализируем счетчик отработанного времени
	;т.к. он проверяется только после вывода всей знакостроки,
	;но копится при выводе каждого спрайта
	xor a
	ex af,af'	;==0
	endif

	DI
	ld (RestoreSPAndReturn+1),sp
	ld sp,LeftLandPtrs	;sp - Указатель на указатели начал видимой части строк
	ld hl,SpriteBufferPtrs
	ld (EndParseTileBuffer + 1),hl
	jr _1PrnScreen

EndParseSpriteBuffer
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	dec sp
	dec sp

	;учитываем время на переход след. знакострочку
	ex af,af'
	call TrySFXPlayer4

	xor a
	ex af,af'	;==0

	endif
	
SavedSPForEndParseSpriteBuffer
	ld sp,0000	;10
_1PrnScreen
	pop bc		;адрес конца знакостроки экрана
	pop hl		;10
	ld (SavedSPForEndParseSpriteBuffer + 1),sp	;20
	ld sp,hl	;6 = 56	;загружаем адрес буфера тайлов
	ret			;разбираем буфер тайлов
;}
	
;Разбор чистящего буфера
ProcessClearnBuffer ;{
	DI
	ld (RestoreSPAndReturn+1),sp
	
	;Расчитаем начало буфера
_1ProcessClearnBuffer	
	ld sp,ClearnBuffer0 + 1
	ret
;}

EndEngine
