	display $, " ", /D, $, "                Размер=", /D, EndKeysForCursor - $, " KeysForCursor.zx"

; Данные управляющих клавиш:
; первое число - старший байт порта
; второе число - маска бита
; третье - код направления (аналогично кодам джойстика)
KeysForCursor
	db #EF,	%00001000,	CONTROL_UP    ;7 - вверх
	db #EF,	%00010000,	CONTROL_DOWN  ;6 - вниз
	db #F7,	%00010000,	CONTROL_LEFT  ;5 - влево
	db #EF,	%00000100,	CONTROL_RIGHT ;8 - вправо
	db #EF,	%00000001,	CONTROL_FIRE  ;0 - огонь
	
EndKeysForCursor	
