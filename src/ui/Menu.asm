	display $, " ", /D, $, "                Размер=", /D, EndMenu - $, " Menu.zx"

;Нажали на пункт меню Sinclair
SinclairControlItemClick ;{
	ld hl,KeysForSinclair	;адрес таблицы для процедуры KeysScan
	ld a,CONTROL_DEVICE_SINCLAIR
	jr _1KeyboardControlItemClick
;}

;Нажали на пункт меню Cursor
CursorControlItemClick ;{
	ld hl,KeysForCursor	;адрес таблицы для процедуры KeysScan
	ld a,CONTROL_DEVICE_CURSOR
	jr _1KeyboardControlItemClick
;}

MouseControlItemClick ;{
	ld a,CONTROL_DEVICE_MOUSE
	ld hl,MouseScan		;адрес процедуры опроса управления
	jr _1KempstonControlItemClick	
;}

;Нажали на пункт меню Kempston
KempstonControlItemClick ;{
	ld a,CONTROL_DEVICE_KEMPSTON
	ld hl,KempstonScan	;адрес процедуры опроса управления
_1KempstonControlItemClick	
	ld (ControlSetup1 + 1),hl
	jr _2KeyboardControlItemClick
;}

;Нажали на пункт меню Keyboard
KeyboardControlItemClick ;{
	ld a,CONTROL_DEVICE_KEYBOARD
	ld hl,KeysForKeyboard	;адрес таблицы для процедуры KeysScan
_1KeyboardControlItemClick	
	ld (ControlSetup2 + 1),hl
	ld hl,KeysScan		;адрес процедуры опроса управления
	ld (ControlSetup1 + 1),hl
_2KeyboardControlItemClick
	;jr ChangeControlAndPause
;}

;Сохраняет номер выбранного управления и мигает выбранным пунктом меню
;Затем печатает главное меню
;IN:	a - номер управления
ChangeControlAndPause ;{
	ld (ControlDevice),a

	;бибикаем 
	;ld a,SOUND_EFFECT_EVENT_MENU_CLICK
	;call SoundEffectEvent
	call MenuClickEffect
	
	;Пауза на несколько фреймов
	ld b,PAUSE_FOR_HIGHLIGHT_CONTROL
_1ChangeControlAndPause
	push bc

	;перекрашиваем пункт меню в зависимости от счетчика
	bit 2,b
	ld b,MENU_HIGHLIGHT_COLOR
	jr nz,_2ChangeControlAndPause
	ld b,MENU_COLOR
_2ChangeControlAndPause
	ld a,(ControlDevice)
	call ColorMenuItem	

	call WaitInterruptAndEngine

	pop bc
	djnz _1ChangeControlAndPause
	call PrnMainMenu
	jp MainMenuLoop
;}




;Нажали на пункт меню
ControlsItemClick ;{
	;ld a,SOUND_EFFECT_EVENT_MENU_CLICK
	;call SoundEffectEvent
	call MenuClickEffect
	
	
	ld hl,MenuControlString
	call PrnString

	push hl
	call CheckForMouseEnable
	pop hl
	inc hl
	call z,PrnString

_1ControlsItemClick	
	call EngineMenu	;ждем нажатия клавиши
	
	ld a,b
	cp #F7	;Сравниваем с портом левого ряда цифровых клавиш
	jr nz,_2ControlsItemClick
	
	ld a,c	;маска клавиш
	rra
	jr c,KeyboardControlItemClick	;"1"
	rra
	jr c,SinclairControlItemClick	;"2"
	rra
	jr c,CursorControlItemClick	;"3"
	rra
	jr c,KempstonControlItemClick	;"4"

	;jr DefineKeysItemClick 	;"5"


;Вызывает процедуру переопределения клавиш
DefineKeysItemClick ;{
	;ld a,SOUND_EFFECT_EVENT_MENU_CLICK
	;call SoundEffectEvent
	call MenuClickEffect
	;jr DefineKeys
;}

;заполняет таблицы KeysForKeyboard и KeysForKempston
DefineKeys ;{
	ld hl,StringDefineKeys	;указатель на строку для печати
	ld b,CONTROL_NUMBER_OF_KEYBOARD_KEYS + CONTROL_NUMBER_OF_KEMPSTON_KEYS
	ld de,KeysForKeyboard	;указатель куда складывать считанную информацию
_3DefineKeys
	push bc
	
	push de
	call PrnString
	pop de
	
	push hl
DefineKeysLoop
	push de
	call EngineMenu
	pop de
	
	;проверяем на дублирование
	ld hl,KeysForKeyboard
_1DefineKeys	
	push hl
	or a
	sbc hl,de
	pop hl
	jr z,_4DefineKeys	;окончили проверку
	
	ld a,(hl)
	inc hl
	cp b
	jr nz,_5DefineKeys	;переходим к след.
	ld a,(hl)
	cp c
	jr z,DefineKeysLoop	;совпадение! Сканируем снова	
_5DefineKeys
	inc hl
	inc hl			;переходим к след. информации о клавише
	jr _1DefineKeys

_4DefineKeys	
	ex de,hl
	
	;записываем чего считали
	ld (hl),b
	inc hl
	ld (hl),c
	inc hl
	inc hl
	ex de,hl

	;ld a,SOUND_EFFECT_EVENT_MENU_CLICK
 	;call SoundEffectEvent
 	call MenuClickEffect
	
	pop hl
	inc hl	;переходим к след строке для печати
	
	pop bc
	djnz _3DefineKeys

	jr ControlsItemClick
;}
	
_2ControlsItemClick	
	
	cp #EF
	jr nz,_1ControlsItemClick
	call CheckForMouseEnable
	jr nz,_1ControlsItemClick
	bit 4,c				;"6"
	jr z,_1ControlsItemClick	
	jp MouseControlItemClick
;}



;Главное меню
;Стартует карту с самого начала
;и обрабатывает в цикле меню
MainMenu ;{
	
	call SetLastScore
	call ConfigCurrentLevel
	
	ld hl,LandscapeAreas
	ld (LastAreaPtr),hl
	call StartMapFromArea
	
	xor a
	ld (MenuAnyKeyWaiting),a
	
	call PrnMainMenu
	call PrnAboutInit

	;ld a,MUSIC_EVENT_MENU
	;call MusicEvent

	xor a
	ld (LastKeyboard),a
	ld a,(MusicDevice)
	rra
	push af
	jr _2MusicDeviceItemClick

MainMenuLoop
	res VARIABLES_FLAGS_BIT_DEMO,(iy + IDX_VARIABLES_FLAGS)
	call EngineMenu

	ld a,b	;старший байт порта
_1MainMenu
	cp #F7	;Сравниваем с портом левого ряда цифровых клавиш
	jr nz,_6MainMenu
	
	ld a,c	;маска клавиш
	rra
	jp c,ControlsItemClick
	rra
	jr c,MusicDeviceItemClick
	rra
	jr c,SoundDeviceItemClick
	rra
	jr c,LevelItemClick 	

_6MainMenu
	cp #EF	;Сравниваем с портом правого ряда цифровых клавиш
	jr nz,MainMenuLoop

	bit 0,c			;"0"
	jr z,MainMenuLoop

StartGameItemClick
	;ld a,SOUND_EFFECT_EVENT_MENU_CLICK
	;call SoundEffectEvent
	;call MenuClickEffectAndPause
	;ld a,SOUND_EFFECT_EVENT_LEVEL_START
	;call SoundEffectEvent
	;call PauseSome
	jp StartGame
;}

;Устанавливает след. устройство вывода музыки
;и печатает его в меню
MusicDeviceItemClick ;{
	;res VARIABLES_FLAGS_BIT_MUTE,(iy + IDX_VARIABLES_FLAGS)
	xor a	;MUSIC_EVENT_STOP_MUSIC
	call MusicEvent
	ld a,(MusicDevice)
	call IncSoundDevice
	ld (MusicDevice),a
	push af
	call PrnMenuMusicDevice
	pop af
	rra
	
	push af
	call nc,MenuClickEffect

_2MusicDeviceItemClick	
	res VARIABLES_FLAGS_BIT_MUTE,(iy + IDX_VARIABLES_FLAGS)
	ld a,MUSIC_EVENT_MENU
	call MusicEvent
	pop af
	jr c,_1MusicDeviceItemClick	;BEEPER
	rra
	rra
	call nc,PauseSome	;пауза, чтобы успел сработать GS
	jr MainMenuLoop

_1MusicDeviceItemClick	
	ld bc,(LastPort + 1)	;c - старший байт порта, b - маска клавиш
	ld a,c
	ld c,b
	jr _1MainMenu
;}

;BeepAndGoToMainMenuLoop ;{
;	;ld a,SOUND_EFFECT_EVENT_MENU_CLICK
;	;call SoundEffectEvent
;	call MenuClickEffectAndPause
;	jr MainMenuLoop
;;}

;Устанавливает след. устройство вывода звуков и печатает его в меню
SoundDeviceItemClick ;{
	;res VARIABLES_FLAGS_BIT_MUTE,(iy + IDX_VARIABLES_FLAGS)
	xor a	;SOUND_EFFECT_EVENT_STOP_EFFECT
	call SoundEffectEvent
	ld a,(SoundDevice)
	call IncSoundDevice
	ld (SoundDevice),a
	call PrnMenuSoundDevice
	call MenuClickEffect
	;jr BeepAndGoToMainMenuLoop
	jr MainMenuLoop
;}

;Увеличивает уровень и печатает его в меню
LevelItemClick ;{
	call IncLevel
	call PrnMenuLevel
	call MenuClickEffect
	;jr BeepAndGoToMainMenuLoop
	jr MainMenuLoop
;}

;печатает строку девайса для вывода музыки
PrnMenuMusicDevice ;{
	;печатаем начало строки
	ld hl,MusicDeviceString
	call PrnString

	;прокручиваемся на нужную строку
	ld a,(MusicDevice)
	inc hl
_3PrnMenuMusicDevice	
	or a
	jp z,PrnString
	
_2PrnMenuMusicDevice	
	ex af,af'
	ld c,h	;много
	xor a
	cpir
	ex af,af'
	rra
	jr nc,_2PrnMenuMusicDevice

	jp PrnString

;}

;печать главного меню
PrnMainMenu ;{
	ld hl,MainMenuString
	call PrnString

	call PrnMenuLevel
	call PrnMenuMusicDevice
	;jr   PrnMenuSoundDevice
;}

;печатает строку девайса для вывода эффектов
PrnMenuSoundDevice ;{
	;печатаем начало строки
	ld hl,SoundDeviceString
	call PrnString

	;прокручиваемся на нужную строку
	ld a,(SoundDevice)
	ld hl,DeviceString
	jr _3PrnMenuMusicDevice
;}

;печатает строку уровня
;IN:	(Level) = 1,2,3 or 4
PrnMenuLevel ;{
	;печатаем начало строки
	ld hl,LevelString
	call PrnString
	ld a,(Level)
;}

;IN:	a - (Level)
PrnLevel ;{
	ld hl,LevelStringRank - 1
	ld b,a

	;прокручиваемся на нужную строку названия уровня сложности
	ld c,h	;много
	xor a
_1PrnMenuLevel
	cpir
	djnz _1PrnMenuLevel
	
	jp PrnString	
;}

;OUT:	b - старший байт порта
;	c - маска нажатой клавиши
;	выход если что-то нажали на клавиатуре
EngineMenu ;{
	call WaitInterruptAndEngine

	call PrnAboutTick

	call CheckForDemoStart
	jr z,DemoItemClick

	;ld a,(LastKeyboard)
 	ld hl,(LastKeyboard)
	;push af
	call KeyboardScan
	ld c,a

_1EngineMenu
	;pop af
	ld a,l
	or a
	jr nz, EngineMenu	;Если на прошлом сканировании что-то было нажато, 
				;то уходим опять на сканирование
	ld a,c
	or a
	jr z,EngineMenu
	
	;сбрасываем счетчик простоя если что-то нажали
	xor a
	jp _1CheckForDemoStart
;}

DemoItemClick ;{
	pop hl	;сняли адрес возврата из EngineMenu
	jp StartDemo
;}


;Печатает атрибуты на пункте меню
;IN:	a - номер пункта меню
;	b - цвет
ColorMenuItem ;{
	ld hl,#5800 + (MENU_WINDOW_Y * SCREEN_WIDTH) + MENU_WINDOW_X - SCREEN_WIDTH
	ld de,SCREEN_WIDTH
_1ColorMenuItem
	add hl,de
	dec a
	jr nz,_1ColorMenuItem
	ld a,b
	ld b,MENU_OPTION_STRING_LENGTH
	jp PrnAtr
;}


PrnAboutInit ;{
	;настраиваем на начало
	ld hl,StringsAbout
	ld (AboutStringAdr),hl
	
	;красим
	ld hl,#5800 + (ABOUT_Y * SCREEN_WIDTH)
	ld a,COLOR_ABOUT
	ld b,SCREEN_WIDTH
	call PrnAtr
	jr _3PrnAboutTick
;}

;Печатает About в зависимости от прошлой напечатанной строки About (по кругу)
;Проверяет на необходимость печати строки About и печатает её
PrnAboutTick ;{
	dec (iy + IDX_VARIABLES_ABOUT_COUNTER)
	ret nz

_3PrnAboutTick	
	;обнуляем счетчик
	ld a,MAX_ABOUT_COUNTER
	ld (AboutCounter),a
	
AboutStringAdr = $ + 1
	ld hl,StringsAbout
	ld de,StringsAbout3
	or a
	push hl
	sbc hl,de
	pop hl
	jr z,_1PrnAboutTick
	call PrnString
	inc hl

_2PrnAboutTick	
	ld (AboutStringAdr),hl
	ret
	
_1PrnAboutTick
	call PrnDoubleString
	ld hl,StringsAbout
	jr _2PrnAboutTick
;}

;Расчитывает след. звуковое устройство вывода (OFF -> BP -> AY -> GS -> OFF),
;пропуская устройства, которых нет в AvailableDevices
;IN:	a - устройство
;OUT:	a - след. устройство
;	b - испорчен
IncSoundDevice ;{
	or a
	jr nz,_1IncSoundDevice
	scf
_1IncSoundDevice	
	rla
	and (1<<VARIABLES_SOUND_DEVICE_BIT_BEEPER) or (1<<VARIABLES_SOUND_DEVICE_BIT_AY) or (1<<VARIABLES_SOUND_DEVICE_BIT_GS)
	ret z			;OFF доступен всегда
	ld b,a
	ld a,(AvailableDevices)
	and b
	ld a,b
	ret nz
	jr IncSoundDevice
;}

MenuClickEffect ;{
	ld a,SOUND_EFFECT_EVENT_MENU_CLICK
	jp SoundEffectEvent
;}

;MenuClickEffectAndPause ;{
;	call MenuClickEffect
;;}

PauseSome;{
	ld b,2
;}

;Задержка b прерываний
Pause ;{
	;push bc
	call WaitInterrupt	;AndEngine
	;pop bc
	djnz Pause
	ret
;}



EndMenu
