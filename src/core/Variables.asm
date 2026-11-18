	display $, " ", /D, $, "                Размер=", /D, EndVariables - $, " Variables.zx"
Variables ;Переменные. Порядок важен! ;{
Flags			db 0	;1<<VARIABLES_FLAGS_BIT_INVISIBILITY	;0
HighFlags		db 0
;счетчик кадров
FrameCount		db 0
;счетчик сдвига экрана (0..7)
ShiftCount		db 1
;число пикселей на которое сдвигается экран
LandscapeSpeed		db 1

ControlState		db 0	
;ControlByteOld		db 0	
;ControlByte		db 0

;координата X правого края видимого окна в ландшафте
;ScreenX
;ScreenXLo		db 0
;ScreenXHi		db 0

;;текущий указатель на объекты в ландшафте
;PtrObjectsLandscape	dw 0

SavedIY			dw 0

;выбранное управление
;ControlDevice		db 1

;уровень сложности
;Level			db 1	;MAX_LEVEL

;Последняя опрошенное состояние полуряда клавиатуры
LastPort		dw 0
LastKeyboard		db 0

;BorderColor		db 0

;Адрес экрана последнего напечатанного символа
;LastCharAddr		dw #0000

;воздух
;Air			db MAX_AIR

;жизни
Lives1UP		db 0

;счет текущий
Score1UP		ds 4, 0

;Последний счет
LastScore1UP		ds 4, 0

;число 8 цифр 4 байта
;1 байт = 2 цифры. Старший полубайт - младшая цифра, младший полубайт - старшая цифра
;Младшему адресу - младший байт
;Старшему адресу - старший байт
HiScore			db #00,#00,#00,#00	;db #78,#56,#34,#12 ;12345678

;Очередной результат для призовой жизни
NextScoreForLive	db #00,#01,#00,#00	;ds 4, 0

;Флаги вывода музыки на девайс
;0-й - Beeper
;1-й - AY
;2-й - GS
MusicDevice		db 1	;db 1<<VARIABLES_SOUND_DEVICE_BIT_AY	;1<<VARIABLES_SOUND_DEVICE_BIT_BEEPER

;Флаги вывода звуков на девайс
;0-й - Beeper
;1-й - AY
;2-й - GS
SoundDevice		db 1	;db 1<<VARIABLES_SOUND_DEVICE_BIT_AY	;1<<VARIABLES_SOUND_DEVICE_BIT_BEEPER

;CurrentPage		db 0

;LastMusicEvent		db 0

;LastBeeperModulePtr	db 0	;
;LastAYModulePrt		db 0
;LastGSModule		db 0

;счетчик для смены надписи About
AboutCounter		db 0

;Доступные звуковые устройства (биты как в MusicDevice/SoundDevice).
;Загрузчик ставит бит GS, если закачал сэмплы в General Sound;
;Init добавляет бипер всегда и AY при наличии 128K (см. DetectSoundDevices).
AvailableDevices	db 0

;Номер страницы где находится музыкальные модули и сам проигрыватель
;MusicPage		db AY_MUSIC_PAGE
;Номер страницы где находится звуковые эффекты и сам проигрыватель
;SoundEffectPage		db AY_SOUND_PAGE

	if $ >= #C000
		assert 0
		display "Ошибка! Область переменных находится не в основной памяти"
	endif
;}
EndVariables
