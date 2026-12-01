	display $, " ", /D, $, "                Размер=", /D, EndSound - $, " Sound.zx"



StopSoundEffectEvent ;{
	ifdef ENABLE_AY_SOUND_EFFECTS
	bit VARIABLES_SOUND_DEVICE_BIT_AY,(iy + IDX_VARIABLES_SOUND_DEVICE)	
	ret z
	xor a			;выбираем первый AY
	ld (EnableAFXPlayer),a	;выключаем плеер
	;выключаем AY (выбор первого чипа - внутри, без прерываний)
	ld de,AFXStopTS
	ld a,(SoundEffectPage)
	call ProcedureInPage
	endif
	ret
;}

;IN:	a - номер звукового события
;	изменяет только a и hl
SoundEffectEvent ;{
	or a	;SOUND_EFFECT_EVENT_STOP_EFFECT
	jr z,StopSoundEffectEvent
	;bit VARIABLES_FLAGS_BIT_MUTE,(iy + IDX_VARIABLES_FLAGS)
	;ret nz	
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	bit VARIABLES_SOUND_DEVICE_BIT_BEEPER,(iy + IDX_VARIABLES_SOUND_DEVICE)
	jr z, _1SoundEffectEvent
	push af
	;вычисляем hl адрес звука
	ld hl,BeeperSoundEffectsTable
	add a,l
	ld l,a
	ld l,(hl)
	call sfxStart
	pop af
_1SoundEffectEvent		
	endif

	ifdef ENABLE_AY_SOUND_EFFECTS
	bit VARIABLES_SOUND_DEVICE_BIT_AY,(iy + IDX_VARIABLES_SOUND_DEVICE)
	jr z, _2SoundEffectEvent
	push af
	push de
	push bc
	push ix
	;вычисляем номер AY-эффекта по номеру звукового события
	ld hl,AYSoundEffectsTable
	add a,l
	ld l,a
	ld (EnableAFXPlayer),a	;включаем плеер
;	DI
	
	ld l,(hl)
	ld de,AFXX.Install
	ld a,(SoundEffectPage)
	call ProcedureInPage
		
;	EI
	pop ix
	pop bc
	pop de
	pop af
_2SoundEffectEvent
	endif

	ifdef ENABLE_GENERAL_SOUND_EFFECTS
	bit VARIABLES_SOUND_DEVICE_BIT_GS,(iy + IDX_VARIABLES_SOUND_DEVICE)
	ret z
	;вычисляем номер сэмпла
	ld hl,GeneralSoundEffectsTable
	add a,l
	ld l,a
	ld a,(hl)
	jp GsSample
	else
	ret
	endif	
;}

;IN:	a - 0
;	ZERRO
StopMusicEvent ;{
	ifdef ENABLE_BEEPER_MUSIC
	bit VARIABLES_MUSIC_DEVICE_BIT_BEEPER,(iy + IDX_VARIABLES_MUSIC_DEVICE)
	jr z,_2StopMusicEvent
	ld (LastMusicEvent),a
_2StopMusicEvent
	endif
	
	ifdef ENABLE_GENERAL_SOUND_MUSIC
	bit VARIABLES_MUSIC_DEVICE_BIT_GS,(iy + IDX_VARIABLES_MUSIC_DEVICE)
	jr z,_1StopMusicEvent

	call GsStop		;a - #32

	;xor a
	ld (LastGSTrekPosition),a	;надеюсь с позиции #32 не начинается ни один трек

_1StopMusicEvent
	endif
	
	ifdef ENABLE_AY_MUSIC
PauseMusicEvent
	bit VARIABLES_MUSIC_DEVICE_BIT_AY,(iy + IDX_VARIABLES_MUSIC_DEVICE)
	ret z

	xor a	;надеюсь что указатель 0 не соврадет с каким нибудь модулем
	ld (LastAYModulePtr),a
	ld (EnableAYPlayer),a	;выключаем плеер
	
	;выключаем AY (выбор второго чипа - внутри, без прерываний)
	ld de,AYMusic.StopTS
	ld a,(MusicPage)
	jp ProcedureInPage
	else
	ret
	endif
;}

ContinueMusicEvent ;{
	bit VARIABLES_FLAGS_BIT_MUTE,(iy + IDX_VARIABLES_FLAGS)
	ret nz

	ifdef ENABLE_BEEPER_MUSIC
	bit VARIABLES_MUSIC_DEVICE_BIT_BEEPER,(iy + IDX_VARIABLES_MUSIC_DEVICE)
;LastBeeperMusicEvent = $ + 1
	ld a,(LastMusicEvent)
	call nz,BeeperMusicEvent
	endif	
	

	ifdef ENABLE_AY_MUSIC
	bit VARIABLES_MUSIC_DEVICE_BIT_AY,(iy + IDX_VARIABLES_MUSIC_DEVICE)
	ret z
	ld a,h	;много надеюсь
	ld (EnableAYPlayer),a
	
	endif

	ret
;}	

EnableDisableMusic ;{
	ld a,(Flags)
	xor 1<<VARIABLES_FLAGS_BIT_MUTE
	ld (Flags),a
	and 1<<VARIABLES_FLAGS_BIT_MUTE
LastMusicEvent = $ + 1
	ld a,#00
	if LastMusicEvent >= #C000
		assert 0
		display "Ошибка! Переменная LastMusicEvent находится не в основной памяти"
	endif
	jr z,_1EnableDisableMusic
	xor a	;MUSIC_EVENT_STOP_MUSIC
_1EnableDisableMusic	
	;jp MusicEvent
;}

;IN:	a - номер музыкального события
MusicEvent ;{
	or a
	jr z,StopMusicEvent
	dec a
	jr z,PauseMusicEvent
	dec a
	jr z,ContinueMusicEvent
	
	inc a
	inc a
	ld (LastMusicEvent),a

	
	bit VARIABLES_FLAGS_BIT_MUTE,(iy + IDX_VARIABLES_FLAGS)
	ret nz

	ifdef ENABLE_BEEPER_MUSIC
	bit VARIABLES_MUSIC_DEVICE_BIT_BEEPER,(iy + IDX_VARIABLES_MUSIC_DEVICE)
	call nz,BeeperMusicEvent
	endif	

	bit VARIABLES_FLAGS_BIT_DEMO,(iy + IDX_VARIABLES_FLAGS)
	ret nz
	
	ifdef ENABLE_AY_MUSIC
	bit VARIABLES_MUSIC_DEVICE_BIT_AY,(iy + IDX_VARIABLES_MUSIC_DEVICE)
	jr z,_4MusicEvent
	push af
	;Вычислим адрес модуля по номеру музыкального события
	ld hl,AYMusicTable
	add a,l
	ld l,a		;hl - указатель на указатель
	ld l,(hl)	;hl - указатель адреса модуля
	
	;проверим не играет ли уже этот модуль
LastAYModulePtr = $ + 1
	ld a,#00
	if LastAYModulePtr >= #C000
		assert 0
		display "Ошибка! Переменная LastAYModulePtr находится не в основной памяти"
	endif
	cp l
	jr z,_1MusicEvent	;уже играет. Игнорируем запуск

	ld a,l
	ld (LastAYModulePtr),a	;В данном случае сохраняем младший байт указателя на модуль. Старший равен high AYMusicTable
	ld (EnableAYPlayer),a	;включаем плеер
	;берем сам адрес модуля
	ld a,(hl)
	inc l
	ld h,(hl)
	ld l,a
	ld de,AYMusic.AYPlayer + 3
	ld a,(MusicPage)
	call ProcedureInPage

	EI
_1MusicEvent	
	pop af

_4MusicEvent
	endif

	ifdef ENABLE_GENERAL_SOUND_MUSIC
	bit VARIABLES_MUSIC_DEVICE_BIT_GS,(iy + IDX_VARIABLES_MUSIC_DEVICE)
	ret z
	
	;вычисляем позицию в модуле по номеру музыкального события
	ld hl,GeneralSoundMusicTable
	add a,l
	ld l,a
	ld a,(hl)
	
	;проверим не играет ли уже этот трек
LastGSTrekPosition = $ + 1
	ld l,#FF
	if LastGSTrekPosition >= #C000
		assert 0
		display "Ошибка! Переменная LastGSTrekPosition находится не в основной памяти"
	endif
	cp l
	ret z	;уже играет. Игнорируем запуск	
	
	ld (LastGSTrekPosition),a	;Сохраняем позицию в модуле
	inc a	;позицию #FF игнорируем
	ret z
	dec a
	;ld c,a
	;запускаем модуль под номером 1
	;ld a,1
	;MacroStartGSModule
	;jp StartAndJumpGSModule
	jp GsPos
	else
	ret	
	endif

;}

;Команды General Sound (сама отправка - в GsCommand.asm, здесь места нет).
;На ZX Spectrum Next (DAC) NextInit пишет в начало каждой JP на плеер NXP:
;те же события играет программный микшер.
;IN:	a - номер сэмпла
GsSample ;{
	push bc			;Next: JP NXP_SFX
	ld c,#39
	jp GsSend
;}

;OUT:	a - #32
GsStop ;{
	ld a,#32
GsStopOut
	jp GsCmd		;Next: JP NXP_STOP (a сохраняется)
;}

;IN:	a - позиция в модуле
GsPos ;{
	push bc			;Next: JP NXP_POS
	ld c,#65
	jp GsSend
;}

;процедура выбора нужного AY
aySelChip ;{
	if $ >= #C000
		assert 0
		display 'Процедура выбора нужного AY находится не в основной памяти'
	endif	
	ld bc,#fffd
	xor b
	out (c),a
	ret
;}

;IN:	a - номер музыкального события
BeeperMusicEvent ;{
	;ld (LastBeeperMusicEvent),a
	cp MAX_BEEPER_MUSIC_EVENT
	ret nc	;старшие события игнорируем

	push af

	;вычисляем указатель для SONGSTART и PERCSTART по номеру музыкального события
	ld hl,BeeperMusicTable
	add a,l
	ld l,a
	ld l,(hl)

;IN:	hl - указатель на SONGSTART и PERCSTART
;TryBeepSong ;{
	;берем SONGSTART и PERCSTART
	ld e,(hl)
	inc hl
	ld a,(hl)
	or a
	ld d,a
	inc hl
	ld c,(hl)
	inc hl
	ld b,(hl)
	call nz,PlayBeepSong	;Если адрес мелодии 0, то не надо запускать
;}
	pop af
	ret
;}


EndSound
