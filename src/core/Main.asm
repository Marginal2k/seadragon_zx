	display $, " ", /D, $, "                Размер=", /D, EndMain - $, " Main.zx"

;Инициализация и переход в меню
;ВНИМАНИЕ! процедура InitLandscape запускать нужно только 1 раз
Init	;{
	DI
	call DetectSoundDevices

	ld a,#10 | AY_MUSIC_PAGE
	ld (MusicPage),a
	ld a,#10 | AY_SOUND_PAGE
	ld (SoundEffectPage),a
	
	MacroSaveAndSetPage DEFAULT_PAGE
	call NextInit		;ZX Spectrum Next: звук DAC (на остальных машинах ничего не делает)
	
	ld hl,Font - 256
	ld (23606),hl
	
	ld (SavedIY),iy
	ld sp,INIT_SP
	ld iy,Variables

	call InitLandscape

	;собствено ставим прерывание
	LD A,#BE
	LD      I,A
	IM      2

	xor a
	out	(#fe),a

	EI 
	
	ifdef ENABLE_AY_SOUND_EFFECTS
	ld hl,AYSoundEffectsBank
	ld de,AFXX.Init
	ld a,(SoundEffectPage)
	call ProcedureInPage
	endif

	ifdef ENABLE_AY_MUSIC
	
	ld hl,AYModuleMain
	ld de,AYMusic.AYPlayer + 3
	ld a,(MusicPage)
	call ProcedureInPage	
	endif
	ld a,MUSIC_EVENT_STOP_MUSIC
	call MusicEvent

	jp MainMenu
;}

;Определяет доступные звуковые устройства и выбирает лучшее по умолчанию.
;Бипер есть всегда; AY - если есть 128K (AY-плееры и эффекты лежат в доп. страницах,
;на 48K вместо них стоят заглушки RET); бит GS ставит загрузчик.
DetectSoundDevices ;{
	ld bc,#7FFD
	ld hl,#FFFF		;свободный байт в страницах 0 и 1
	ld a,#10 | DEFAULT_PAGE
	out (c),a
	ld (hl),#55
	ld a,#10 | AY_SOUND_PAGE
	out (c),a
	ld (hl),#AA
	ld a,#10 | DEFAULT_PAGE
	out (c),a
	ld a,(AvailableDevices)
	and 1<<VARIABLES_SOUND_DEVICE_BIT_GS
	or 1<<VARIABLES_SOUND_DEVICE_BIT_BEEPER
	bit 0,(hl)		;#55 - страницы разные, есть 128K; #AA - 48K
	jr z,_1DetectSoundDevices
	or 1<<VARIABLES_SOUND_DEVICE_BIT_AY
_1DetectSoundDevices
	ld (AvailableDevices),a
	;лучшее доступное устройство: старший установленный бит
	ld b,1<<VARIABLES_SOUND_DEVICE_BIT_GS
_2DetectSoundDevices
	ld c,a
	and b
	jr nz,_3DetectSoundDevices
	ld a,c
	srl b
	jr _2DetectSoundDevices
_3DetectSoundDevices
	ld (MusicDevice),a
	ld (SoundDevice),a
	ret
;}

;Обнуляет переменные игрока и начинает уровень
StartGame ;{
	ld a,MAX_LIVES
	ld (Lives1UP),a
	call Init1UP
	res VARIABLES_FLAGS_BIT_DEMO,(iy + IDX_VARIABLES_FLAGS)	
;}	

;Запускает игру с начала карты
StartLevel ;{	
	xor a	;SOUND_EFFECT_EVENT_STOP_EFFECT
	call SoundEffectEvent

	ld a,SOUND_EFFECT_EVENT_LEVEL_START
	call SoundEffectEvent
	;call PauseSome

	ifdef ENABLE_ROBOT_CONTROL_RECORDING
	ld hl,LandscapeAreas + LANDSCAPE_AREA_DATA_LENGTH * LANDSCAPE_AREA_FOR_ROBOT_RECORDING
	else
	ld hl,LandscapeAreas + LANDSCAPE_AREA_DATA_LENGTH * 1	;6	;1
	endif
;}

;Запускает игру с начала области
;IN:	hl - указатель на данные об области LandscapeAreas
StartArea ;{
	call StartMapFromArea

	ld a,MAX_AIR
	ld (Air),a
	call PrnAir

	ld a,1
	call SetLandscapeSpeed
	
	;сбрасываем флаги, принадлежащие игровому состоянию
	ld a,(Flags)
	and #FF xor ((1<<VARIABLES_FLAGS_BIT_LOST_LIFE) | (1<<VARIABLES_FLAGS_BIT_LEVEL_COMPLETE) | (1<<VARIABLES_FLAGS_BIT_LAUNCHERS_ACTIVATED) | (1<<VARIABLES_FLAGS_BIT_GAME_PAUSE))
	ld (Flags),a

	call WaitAnyControl

	xor a
	ld (ControlState),a

	;устанавливаем мышь еще раз. 
	;Т.к. пока ждали нажатия любого контрола мышь могли переметить
	call SetMouse

	ld a,1
	call SetLandscapeSpeed

	ifdef ENABLE_ROBOT_CONTROL_RECORDING
	call InitRobotControlRecording
	endif
	
	;jp GameLoop	
;}

GameLoop ;{

	bit VARIABLES_FLAGS_BIT_GAME_PAUSE,(iy + IDX_VARIABLES_FLAGS)
	call z,WaitInterruptAndEngine

	call ReadControl
	jp c,MainMenu
	call CheckCheat
	
	ifdef ENABLE_ROBOT_CONTROL_RECORDING
	call RobotControlRecording
	endif
	
	ld a,(ControlState)
	rla
	;ifdef DEBUG
	;call c,StartStopLandscape
	;else
	call c,GamePause
	;endif
	rla
	jp c,MainMenu
	rla
	call c,EnableDisableMusic

	ld a,(Flags)
	rla	;VARIABLES_FLAGS_BIT_LOST_LIFE
	jr c,SubmarineCrash
	rla	;VARIABLES_FLAGS_BIT_LEVEL_COMPLETE
	jr c,LevelComplete	
	;jr LevelComplete	

	ld a,(SubmarineFlags)
	bit OBJECT_FLAGS_BIT_SUBMARINE_IS_DETONATING,a
	ld a,0
	call nz,SetLandscapeSpeed

	ld a,(Air)
	cp AIR_ALARM
	jr nc,GameLoop
	
	call AirAlarmSound
	call AirAlarmColor
	jr GameLoop
;}

SubmarineCrash ;{
	ifdef ENABLE_ROBOT_CONTROL_RECORDING
	call SaveRobotControlRecordingData
	endif
	bit VARIABLES_FLAGS_BIT_DEMO,(iy + IDX_VARIABLES_FLAGS)
	jp nz,MainMenu
	
	dec (iy + IDX_VARIABLES_LIVES_1UP)
	jr z,GameOverFail

	ld hl,(LastAreaPtr)
	jr StartArea
;}	

;Процедура анимирования успешного завершения уровня
;Если уровень последний,   то делается переход на завершение игры
;Иначе увеличивает уровень и  делается переход на старт уровня
LevelComplete ;{
	ld b,PAUSE_BEFORE_NEXT_LEVEL
	call Pause

	call ClearScreen

	ld a,(Level)
	cp MAX_LEVEL
	ld a,#10 | IO_PAGE
	jr z,_3LevelComplete
	
	ld de,LevelCompleteJump
	call ProcedureInPage
	jp StartLevel

_3LevelComplete
	ld de,GameOverSuccessJump
	call ProcedureInPage
	;jr GameOverFail
;}

;Игра окончена по потери всех жизней
GameOverFail ;{
	xor a	;MUSIC_EVENT_STOP_MUSIC
	call MusicEvent
	call OperateHiScoore
	jp MainMenu
;}





;Обработка нажатия клавиши [PAUSE]
GamePause ;{
	call SetMouse

	ld hl,SetLandscapeSpeed
	ld a,(Flags)
	bit VARIABLES_FLAGS_BIT_INVISIBILITY,a
	jr nz,_1GamePause

	ld b,0
	xor 1<<VARIABLES_FLAGS_BIT_GAME_PAUSE
	bit VARIABLES_FLAGS_BIT_GAME_PAUSE,a
	jr nz,_3GamePause
	inc b
_3GamePause	
	ld (Flags),a
	ld a,b
	jp (hl)
	
_1GamePause	
	ld hl,StartStopLandscape
	res VARIABLES_FLAGS_BIT_GAME_PAUSE,a
	jr _3GamePause

;}


EndMain
