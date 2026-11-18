	display $, " ", /D, $, "                Размер=", /D, EndCheckCheat - $, " CheckCheat.zx"
;проверяем на чит
;IN:	a - ControlState
CheckCheat ;{
;Указатель на комбинацию клавиш для активации cheat mode
CheatKeysPtr = $ + 1
	ld hl,#0000
	cp (hl)
	jr z,_3CheckCheat	;совпадение.

	;несовпадение
	or a
	ret z	;Ненажатую клавишу игнорируем
	ld a,(hl)
	or a
	ret z	;Ожидаем отпускания, т.е совпадения. Игнорируем.

_4CheckCheat	;сбрасываем всё в начало
	ld hl,CheatKeys
_2CheckCheat	
	ld (CheatKeysPtr),hl
	or a
	ret

_3CheckCheat
	;Очередная клавиша совпала. Проверяем на конец комбинации
	inc hl
	ld a,(hl)
	inc a
	jr nz,_2CheckCheat	;еще не конец
	
	;Ура!
	;инвертируем cheat-mode
	ld a,(Flags)
	xor 1<<VARIABLES_FLAGS_BIT_INVISIBILITY
	ld (Flags),a
	;jr z,_5CheckCheat
	call Init1UP
	call PrnScore
	set VARIABLES_HIGH_FLAGS_BIT_DISABLE_SCORE,(iy + IDX_VARIABLES_HIGH_FLAGS)

;_5CheckCheat	
		
	ld a,SOUND_EFFECT_EVENT_LEVEL_START
	call SoundEffectEvent
	ld a,(#5800 + AIR_Y * SCREEN_WIDTH)
	xor %00000010
	ld l,a
	call ColorAir
	;res VARIABLES_FLAGS_BIT_GAME_PAUSE,(iy + IDX_VARIABLES_FLAGS)
	jr _4CheckCheat
	
	
;}

EndCheckCheat
