	display $, " ", /D, $, "                Размер=", /D, EndKeysForSinclair - $, " KeysForSinclair.zx"
; Данные управляющих клавиш:
; первое число - старший байт порта
; второе число - маска бита
; третье - код направления (аналогично кодам джойстика)
KeysForSinclair
	db #EF,	%00000001,	CONTROL_FIRE  ;0 - огонь
	db #EF,	%00000010,	CONTROL_UP    ;9 - вверх
	db #EF,	%00000100,	CONTROL_DOWN  ;8 - вниз
	db #EF,	%00001000,	CONTROL_RIGHT ;7 - вправо
	db #EF,	%00010000,	CONTROL_LEFT  ;6 - влево
	
EndKeysForSinclair	
