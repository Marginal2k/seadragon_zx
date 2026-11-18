


;Сегменты процедур печати тайлов Single и Double
;Обрезка справа 2 знака
;Обрезка справа 1 знак
;Без обрезки
;Обрезка слева 1 знак
;Обрезка слева 2 знака
;Переход на завершение разбора буфера тайлов
;Всего 6 сегментов

;Точки входа процедур в каждом сегменте располагаются в одинаковых адресах
;1-я точка для Single тайла
;2-я точка для Double тайла
	display $, ' свободно ', /D, PrnLeft2ClipProcedures - $, ' байт перед PrnLeft2ClipProcedures'
	ALIGN 256
	display $, " ", /D, $, "                Размер=", /D, EndModuleTiles - $, " Tiles.zx"
PrnLeft2ClipProcedures ;{
;1-я точка
;in:sp - адрес данных для печати
PrnNullSingleTile ;{
	pop de	;d - адрес (low) экрана, e - адрес (low) тайла
	ret
;}	

;устанавливает банки по нужным адресам 
;во всех процедурах печати тайлов
;в зависимости от ShiftCount
SetBanksForTiles ;{
	;корректируем процедуры печати тайлов. 
	;Т.к. на 0-м сдвиге последний знак тайла печатать не надо
	;На 0-м сдвиге тайлы будут печататься укороченно на 1 знак
	ld a,(ShiftCount)
	and 7
	ld b,a
CommandForEnableSimpleTile
	jr nz,_3SetBanksForTiles	;jr nz - разрешено, jr - запрещено

_1SetBanksForTiles
	ld a,#C9	;ret	;настройка с укорочением
	ld (Command1ForClipDoubleTile),a
	ld (Command1ForClipSingleTile),a
	ld (Command0ForClipSingleTile),a
	ld (Command0ForClipDoubleTile),a
	jr _2SetBanksForTiles

_3SetBanksForTiles	;настройка без укорочения
	ld a,#7B	;ld a,e
	ld (Command1ForClipDoubleTile),a
	ld (Command1ForClipSingleTile),a
	
	ld a,#1C	;inc e
	ld (Command0ForClipSingleTile),a
	ld (Command0ForClipDoubleTile),a


_2SetBanksForTiles
	ld a,b	
	add a,high TilesSingle0	;получили банк тайлов Single на этом сдвиге
	
	ld (SingleBank0+1),a
	ld (SingleBank1+1),a
	ld (SingleBank2+1),a

	add a,8
	ld (DoubleBank0+1),a
	ld (DoubleBank1+1),a
	ld (DoubleBank2+1),a
	ld (DoubleBank3+1),a
	ld (DoubleBank4+1),a
	ret
;}

	include "sound/AYSoundEffectsTable.asm"	;Без выравнивания.	Медленно	;только основная память	
	
	ifdef ENABLE_BEEPER_MUSIC
;IN:	de - SONGSTART
;	bc - PERCSTART
PlayBeepSong ;{
	DI

	push de
	push bc
	xor a	;SOUND_EFFECT_EVENT_STOP_EFFECT
	call SoundEffectEvent	
	pop bc
	pop de
	
	ld hl,(InterruptProcedure)
	push hl
	ld hl,PLAYER_ISR
	ld (InterruptProcedure),hl
	call PLAY_MUSIC
	pop hl
	ld (InterruptProcedure),hl
	;xor a
	;ld (LastKeyboard),a
	ret
;}
	endif	




	display $, ' свободно ', /D, PrnLeft2ClipDoubleTile - $, ' байт перед PrnLeft2ClipDoubleTile'
	ALIGN 128
	if high $ != high PrnLeft2ClipProcedures
		assert 0
		display 'Процедура PrnLeft2ClipDoubleTile находится вне сегмента PrnLeft2ClipProcedures'
	endif
	
;2-я точка
;in:sp - адрес данных для печати
PrnLeft2ClipDoubleTile ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(176 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop de	;d - адрес (low) экрана, e - адрес (low) тайла
Command1ForClipDoubleTile	
	ld a,e	;#7B	;либо здесь будет ret
	;ret	;#C9	
	add a,ZNAK_SIZE*2
	ld e,a	;пропустили знаки данных

	ld l,d
DoubleBank2
	ld d,high TilesDouble0
	ld h,b	
	MacroPrnSymbol
	ret
;}
;}
	include "data/RobotControlData3.asm"	;Без выравнивания.	Медленно
	include "input/CheatKeys.asm"			;Без выравнивания.	Медленно


	
	display $, ' свободно ', /D, PrnLeft1ClipProcedures - $, ' байт перед PrnLeft1ClipProcedures'
	ALIGN 256
	if (high $ - high PrnLeft2ClipProcedures)!=1	
		assert 0
		display 'Ошибка! Перекрытие процедур PrnLeft1ClipProcedures'
	endif
	
PrnLeft1ClipProcedures ;{
;1-я точка
;in:sp - адрес данных для печати
PrnLeft1ClipSingleTile ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(176 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop de	;d - адрес (low) экрана, e - адрес (low) тайла
Command1ForClipSingleTile
	ld a,e	;#7B	;либо здесь будет ret
	;ret	;#C9
	add a,ZNAK_SIZE
	ld e,a
	ld l,d
SingleBank1
	ld d,high TilesSingle0
	ld h,b	
	MacroPrnSymbol
	ret
;}

	include "sound/BeeperSoundEffectsTable.asm"	;Без выравнивания.	Медленно	;только основная память	
	include "sound/GeneralSoundEffectsTable.asm"	;Без выравнивания.	Медленно	;только основная память	

	display $, ' свободно ', /D, PrnLeft1ClipDoubleTile - $, ' байт перед PrnLeft1ClipDoubleTile'
	ALIGN 128
	if high $ != high PrnLeft1ClipProcedures
		assert 0
		display 'Процедура PrnLeft1ClipDoubleTile находится вне сегмента PrnLeft1ClipProcedures'
	endif
;2-я точка
;in:sp - адрес данных для печати
PrnLeft1ClipDoubleTile ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(325 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop de	;d - адрес (low) экрана, e - адрес (low) тайла
	ld l,d
DoubleBank1
	ld d,high TilesDouble0
	ld a,e
	add a,ZNAK_SIZE
	ld e,a	;пропустили знаки данных
	jp _1PrnNoClipDoubleTile
;}
;}
	include "data/RobotControlData2.asm"	;Без выравнивания.	Медленно
	include "data/RobotControlData4.asm"	;Без выравнивания.	Медленно

	display $, ' свободно ', /D, PrnNoClipProcedures - $, ' байт перед PrnNoClipProcedures'
	ALIGN 256
	if (high $ - high PrnLeft1ClipProcedures)!=1	
		assert 0
		display 'Ошибка! Перекрытие процедур PrnNoClipProcedures'
	endif

PrnNoClipProcedures ;{
;1-я точка
;in:sp - адрес данных для печати
PROCEDURE_FOR_PRINT_LEFT_STRIP_TILE
PROCEDURE_FOR_PRINT_RIGHT_STRIP_TILE
PrnSingleTile
PrnNoClipSingleTile ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(300 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop de	;d - адрес (low) экрана, e - адрес (low) тайла
	ld l,d
SingleBank0
	ld d,high TilesSingle0	;Получили de - адрес данных тайла
	ld h,b			;Получили hl - адрес экрана
	MacroPrnSymbol
Command0ForClipSingleTile
	inc e	;#1C;	;либо здесь будет ret
	;ret	;#C9
	inc l
	ld h,b	
	MacroPrnSymbol
	ret
;}
	include "data/RobotControlData1.asm"	;Без выравнивания.	Медленно

	display $, ' свободно ', /D, PrnDoubleTile - $, ' байт перед PrnDoubleTile'
	ALIGN 128
	if high $ != high PrnNoClipProcedures
		assert 0
		display 'Процедура PrnDoubleTile находится вне сегмента PrnNoClipProcedures'
	endif	
PrnDoubleTile
;2-я точка
;in:sp - адрес данных для печати
PrnNoClipDoubleTile ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(436 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop de	;d - адрес (low) экрана, e - адрес (low) тайла
	ld l,d
DoubleBank0
	ld d,high TilesDouble0
	ld h,b
	MacroPrnSymbol
	inc e
	inc l

_1PrnNoClipDoubleTile
	ld h,b
	MacroPrnSymbol
Command0ForClipDoubleTile
	inc e	;#1C	;либо здесь будет ret
	;ret	;#C9
	inc l

_2PrnNoClipDoubleTile	
	ld h,b
	MacroPrnSymbol
	ret
;}
;}

	include "data/RobotControlData5.asm"	;Без выравнивания.	Медленно

	display $, ' свободно ', /D, PrnRight1ClipProcedures - $, ' байт перед PrnRight1ClipProcedures'
	ALIGN 256
	if (high $ - high PrnNoClipProcedures)!=1	
		assert 0
		display 'Ошибка! Перекрытие процедур PrnRight1ClipProcedures'
	endif
	
PrnRight1ClipProcedures ;{
;1-я точка
	jp PrnNoClipSingleTile

	include "data/RobotControlData6.asm"	;Без выравнивания.	Медленно
	include "input/KeysForSinclair.asm"	;Без выравнивания.	Медленно	;только основная память	
	include "input/KeysForCursor.asm"	;Без выравнивания.	Медленно	;только основная память	
	
	display $, ' свободно ', /D, PrnRight1ClipDoubleTile - $, ' байт перед PrnRight1ClipDoubleTile'
	ALIGN 128
	if high $ != high PrnRight1ClipProcedures
		assert 0
		display 'Процедура PrnRight1ClipDoubleTile находится вне сегмента PrnRight1ClipProcedures'
	endif		
;2-я точка
;in:sp - адрес данных для печати
PrnRight1ClipDoubleTile ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(300 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop de	;d - адрес (low) экрана, e - адрес (low) тайла
	ld l,d
DoubleBank3
	ld d,high TilesDouble0
	ld h,b
	MacroPrnSymbol

	inc e
	inc l

	ld h,b
	MacroPrnSymbol
	ret
;}
;}
	include "sound/BeepFX.asm"		;Без выравнивания.	Быстро;	;только основная память	

SetBorderForDebug ;{
	ld a,(SubmarineParameter)
	or a	
	ld a,COLOR_BLUE
	jr z,_1SetBorderForDebug
	ld a,COLOR_RED
_1SetBorderForDebug
;	SBC A,A
;	AND COLOR_BLUE | COLOR_RED
;	XOR COLOR_BLUE
	out	(#fe),a
	;endif
	ret
;}

	display $, ' свободно ', /D, PrnRight2ClipProcedures - $, ' байт перед PrnRight2ClipProcedures'
	ALIGN 256
	if (high $ - high PrnRight1ClipProcedures)!=1	
		assert 0
		display 'Ошибка! Перекрытие процедур PrnRight2ClipProcedures'
	endif
PrnRight2ClipProcedures ;{


;1-я точка
;in:sp - адрес данных для печати
PrnRight1ClipSingleTile ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(161 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop de	;d - адрес (low) экрана, e - адрес (low) тайла
	ld l,d
SingleBank2
	ld d,high TilesSingle0
	ld h,b	
	MacroPrnSymbol
	ret
;}

	include "sound/BeeperMusicTable.asm"		;Без выравнивания.	Медленно	;только основная память	
	include "sound/GeneralSoundMusicTable.asm"	;Без выравнивания.	Медленно	;только основная память	
	include "sound/AYMusicTable.asm"		;Без выравнивания.	Медленно	;только основная память	
	include "input/KeysForKeyboard.asm"		;Без выравнивания.	Медленно	;только основная память	
	include "core/DemoDelay.asm"

	display $, ' свободно ', /D, PrnRight2ClipDoubleTile - $, ' байт перед PrnRight2ClipDoubleTile'
	ALIGN 128
	if high $ != high PrnRight2ClipProcedures
	assert 0
	display 'Процедура PrnRight2ClipDoubleTile находится вне сегмента PrnRight2ClipProcedures'
	endif	
;2-я точка
;in:sp - адрес данных для печати
PrnRight2ClipDoubleTile ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(161 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop de	;d - адрес (low) экрана, e - адрес (low) тайла
	ld l,d
DoubleBank4
	ld d,high TilesDouble0
	ld h,b
	MacroPrnSymbol
	ret
;}
;}
	include "StringsMenu.asm"	;Без выравнивания.	Медленно

;OUT:	ZERRO - полное совпадение
CheckForMouseEnable ;{
	;сравниваем выбранные клавиши с волшебными
	ld hl,KeysForKeyboard
	ld de,KeysForMouse
	ld b,CONTROL_NUMBER_OF_KEYBOARD_KEYS
_1CheckForMouseEnable
	ld a,(de)
	cp (hl)
	ret nz
	inc de
	inc hl
	ld a,(de)
	cp (hl)
	ret nz
	inc hl
	inc hl
	inc de
	djnz _1CheckForMouseEnable
	ret
;}

	display $, ' свободно ', /D, EndParseTileBufferProcedures - $, ' байт перед EndParseTileBufferProcedures'
	ALIGN 256
	if (high $ - high PrnRight2ClipProcedures)!=1	
		assert 0
		display 'Ошибка! Перекрытие процедур EndParseTileBufferProcedures'
	endif
	
EndParseTileBufferProcedures ;{
;1-я точка
	jp EndParseTileBuffer

	include "StringsControls.asm"		;Без выравнивания.	Медленно
	
	include "world/ObjectScore.asm"



	display $, ' свободно ', /D, EndParseTileBuffer - $, ' байт перед EndParseTileBuffer'
	ALIGN 128
;2-я точка
EndParseTileBuffer ;{
	ld sp,0000	;10
	pop bc		;адрес начала знакостроки экрана
	pop hl		;10
	ld (EndParseTileBuffer + 1),sp	;20
	ld l,(hl)
	ld sp,hl	;6 = 36	;загружаем адрес буфера спрайтов
	ret			;разбор буфера спрайтов для этой строки
;}	
;}


EndModuleTiles
