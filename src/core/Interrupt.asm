	display $, " ", /D, $, "                Размер=", /D, EndInterrupt - $, " Interrupt.zx"

;ПРОЦЕДУРА ОБРАБОТКИ ПРЕРЫВАНИЙ
INTERR ;{
NxpFrameSlot			;ZX Spectrum Next: NextInit пишет сюда CALL NXP_FRAME
	nop			;(звук DAC: следующий кадр микшера, при запрещённых прерываниях)
	nop
	nop
	PUSH    AF              ;СОХРАНЯЕМСЯ
	PUSH    HL
	PUSH    DE
	PUSH    BC
	PUSH    IX
;	PUSH    IY
	EXX 
	EX AF,AF'
	PUSH    AF
	PUSH    HL
	PUSH    DE
	PUSH    BC
	
	call ControlInput

	set VARIABLES_FLAGS_BIT_INTERRUPT_PROCESSED,(iy + IDX_VARIABLES_FLAGS)

	ifdef ENABLE_AY_MUSIC
	bit VARIABLES_MUSIC_DEVICE_BIT_AY,(iy + IDX_VARIABLES_MUSIC_DEVICE)
	jr z,_1INTERR
EnableAYPlayer = $ + 1	
	ld a,#00
	if EnableAYPlayer >= #C000
		assert 0
		display "Ошибка! Переменная EnableAYPlayer находится не в основной памяти"
	endif
	or a
	jr z,_1INTERR	;плеер выключен
	ld a,1		;выбираем второй AY
	call aySelChip
	push iy
	;тикаем
	ld de,AYMusic.AYPlayer + 5
;Номер страницы где находится музыкальные модули и сам проигрыватель
MusicPage	= $ + 1
	ld a,#00
	if MusicPage >= #C000
		assert 0
		display "Ошибка! Переменная MusicPage находится не в основной памяти"
	endif
	call ProcedureInPage

	pop iy
_1INTERR	
	endif

	ifdef ENABLE_AY_SOUND_EFFECTS
	bit VARIABLES_SOUND_DEVICE_BIT_AY,(iy + IDX_VARIABLES_SOUND_DEVICE)
	jr z,_2INTERR
EnableAFXPlayer = $  +1
	ld a,#00
	or a
	jr z,_2INTERR
	xor a			;выбираем первый AY
	call aySelChip
	;тикаем
	ld de,AFXX.Play
;Номер страницы где находится звуковые эффекты и сам проигрыватель	
SoundEffectPage	= $ + 1
	ld a,#00
	if SoundEffectPage >= #C000
		assert 0
		display "Ошибка! Переменная SoundEffectPage находится не в основной памяти"
	endif
	call ProcedureInPage
_2INTERR
	endif

_3INTERR	
	POP     BC
	POP     DE
	POP     HL
	POP     AF
	EXX 
	EX AF,AF'
;	POP     IY
	POP     IX
	POP     BC
	POP     DE
	POP     HL
	POP     AF
	EI 
	RETI
	;}

EndInterrupt
