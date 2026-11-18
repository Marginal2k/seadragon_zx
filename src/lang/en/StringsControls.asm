	display $, " ", /D, $, "                Размер=", /D, EndStringsControl - $, " StringsControl.zx"

;Строки для подменю выбора управления
;Должны быть все вместе нераздельно
MenuControlString ;{
	db 22
	MacroDWAddressScreen CONTROL_MENU_WINDOW_Y + 0, CONTROL_MENU_WINDOW_X, 0
	db "1 KEYBOARD"
	db 22
	MacroDWAddressScreen CONTROL_MENU_WINDOW_Y + 1, CONTROL_MENU_WINDOW_X, 0
	db "2 SINCLAIR"
	db 22
	MacroDWAddressScreen CONTROL_MENU_WINDOW_Y + 2, CONTROL_MENU_WINDOW_X, 0
	db "3 CURSOR   "
	db 22
	MacroDWAddressScreen CONTROL_MENU_WINDOW_Y + 3, CONTROL_MENU_WINDOW_X, 0
	db "4 KEMPSTON "
	db 22
	MacroDWAddressScreen CONTROL_MENU_WINDOW_Y + 4, CONTROL_MENU_WINDOW_X, 0
	db "5 DEFINE       "
	db 22
	MacroDWAddressScreen CONTROL_MENU_WINDOW_Y + 5, CONTROL_MENU_WINDOW_X, 0
	db "        "
	db #00
	db 22
	MacroDWAddressScreen CONTROL_MENU_WINDOW_Y + 5, CONTROL_MENU_WINDOW_X, 0
	db "6 K-MOUSE      "
	db #00
;}

EndStringsControl
