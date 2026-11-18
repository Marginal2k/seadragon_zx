	display $, " ", /D, $, "                Размер=", /D, EndKeysForMouse - $, " KeysForMouse.zx"
; Данные управляющих клавиш:
; первое число - старший байт порта
; второе число - маска бита
KeysForMouse
	db #FD,	#08
	db #FD,	#01
	db #FB, #08
	db #FB, #04
	db #BF, #02
EndKeysForMouse
