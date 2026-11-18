	display $, " ", /D, $, "                Размер=", /D, EndKeysForKeyboard - $, " KeysForKeyboard.zx"
; Данные управляющих клавиш:
; первое число - старший байт порта
; второе число - маска бита
; третье - код направления (аналогично кодам джойстика)
KeysForKeyboard
	db #FB,	%00000001,	CONTROL_UP    ;Q - вверх
	db #FD,	%00000001,	CONTROL_DOWN  ;A - вниз
	db #DF,	%00000010,	CONTROL_LEFT  ;O - влево
	db #DF,	%00000001,	CONTROL_RIGHT ;P - вправо
	db #7F,	%00000001,	CONTROL_FIRE  ;SP- огонь
KeysForKempston
;	db #FB,	%00001000,	CONTROL_PAUSE ;R - пауза
;	db #FD,	%00000010,	CONTROL_SOUND ;S - звук
;	db #BF,	%00000010,	CONTROL_ABORT ;L - выход
	db #BF,	%00010000,	CONTROL_PAUSE ;H - пауза
	db #FD,	%00000010,	CONTROL_SOUND ;S - звук
	db #FB,	%00010000,	CONTROL_ABORT ;T - выход	
EndKeysForKeyboard
