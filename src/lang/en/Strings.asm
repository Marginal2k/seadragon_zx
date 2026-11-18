	display $, " ", /D, $, "                Размер=", /D, EndStrings - $, " Strings.zx"

DelaysForLevels	;Чем больше задержка тем меньше скорость
		db 152
		db 128
		db 80		
		db 0

;Строка уровня сложности
;Должны быть все вместе нераздельно
LevelString
		db 22
		MacroDWAddressScreen MAIN_MENU_WINDOW_Y + 4, MAIN_MENU_WINDOW_X + 8, 0
		db #00
LevelStringRank	db "YEOMAN ",#00
		db "ENSIGN ",#00
		db "CAPTAIN",#00
		db "ADMIRAL",#00


AirString	db 22
		MacroDWAddressScreen AIR_Y, AIR_X, 0
		db "AIR:", #00

Lives1UPString	db 22
		MacroDWAddressScreen LIVES_1UP_Y, LIVES_1UP_X + 1, 0
		db "  []:", #00

Score1UPString	db 22
		MacroDWAddressScreen SCORE_1UP_Y, SCORE_1UP_X, 0
		db #00

HiScoreString	db 22
		MacroDWAddressScreen HI_SCORE_Y, HI_SCORE_X + 1, 0
		db "HIGH SCORE"
		db 22
		MacroDWAddressScreen HI_SCORE_Y+1, HI_SCORE_X, 0
		db #00

EndStrings
