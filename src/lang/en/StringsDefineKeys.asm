	display $, " ", /D, $, "                Размер=", /D, EndStringDefineKeys - $, " StringDefineKeys.zx"

;Строки для подсказки чего нажимать
;Должны быть все вместе нераздельно
StringDefineKeys	
			db 22
			MacroDWAddressScreen MENU_WINDOW_Y + 0,MENU_WINDOW_X, 0
			db "  PRESS   "
			db 22
			MacroDWAddressScreen MENU_WINDOW_Y + 1,MENU_WINDOW_X, 0
			db "          "
			db 22
			MacroDWAddressScreen MENU_WINDOW_Y + 2,MENU_WINDOW_X, 0
			db "A KEY FOR "
			db 22
			MacroDWAddressScreen MENU_WINDOW_Y + 3,MENU_WINDOW_X, 0
			db "          "
			db 22
			MacroDWAddressScreen MENU_WINDOW_Y + 4,MENU_WINDOW_X, 0
			db "   UP     "
			db 22
			MacroDWAddressScreen MENU_WINDOW_Y + 5,MENU_WINDOW_X, 0
			db "               ", #00
	
			db 22
			MacroDWAddressScreen MENU_WINDOW_Y + 4,MENU_WINDOW_X, 0
			db "  DOWN    ", #00
			db 22
			MacroDWAddressScreen MENU_WINDOW_Y + 4,MENU_WINDOW_X, 0
			db "  LEFT    ", #00
			db 22
			MacroDWAddressScreen MENU_WINDOW_Y + 4,MENU_WINDOW_X, 0
			db "  RIGHT   ", #00
			db 22
			MacroDWAddressScreen MENU_WINDOW_Y + 4,MENU_WINDOW_X, 0
			db "  FIRE    ", #00
			db 22
			MacroDWAddressScreen MENU_WINDOW_Y + 4,MENU_WINDOW_X, 0
			db "  PAUSE   ", #00
			db 22
			MacroDWAddressScreen MENU_WINDOW_Y + 4,MENU_WINDOW_X, 0
			db "SOUND MUTE", #00
			db 22
			MacroDWAddressScreen MENU_WINDOW_Y + 4,MENU_WINDOW_X, 0
			db "ABORT GAME", #00

EndStringDefineKeys
