	display $, " ", /D, $, "                Размер=", /D, EndStringsMenu - $, " StringsMenu.zx"

;Строки для главного меню
;Должны быть все вместе нераздельно
MainMenuString	
	db 22
	MacroDWAddressScreen MAIN_MENU_WINDOW_Y + 0, MAIN_MENU_WINDOW_X, 0
	db "          "
	db 22
	MacroDWAddressScreen MAIN_MENU_WINDOW_Y + 1, MAIN_MENU_WINDOW_X, 0
	db "1 CONTROLS"
	db 22
	MacroDWAddressScreen MAIN_MENU_WINDOW_Y + 2, MAIN_MENU_WINDOW_X, 0
	db "2 MUSIC:"
	db 22
	MacroDWAddressScreen MAIN_MENU_WINDOW_Y + 3, MAIN_MENU_WINDOW_X, 0
	db "3 SOUND:"
	db 22
	MacroDWAddressScreen MAIN_MENU_WINDOW_Y + 4, MAIN_MENU_WINDOW_X, 0
	db "4 LEVEL:"
	db 22
	MacroDWAddressScreen MAIN_MENU_WINDOW_Y + 5, MAIN_MENU_WINDOW_X, 0
	db "0 START  "
	db #00

EndStringsMenu
