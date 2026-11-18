	display $, " ", /D, $, "                Размер=", /D, EndStringAbout - $, " StringAbout.zx"

;Строки для About
;Должны быть все вместе нераздельно
StringsAbout

StringsAbout1		db 22
			MacroDWAddressScreen ABOUT_Y, 0, 0
			db "       BY ANDREW ZHIGLOV        "
			db #00
;			db 22
;			MacroDWAddressScreen ABOUT_Y, 0, 0
;			db " ORIGINAL GAME BY: TODD SOLOMON "
;			db "             2010               "
;			db #00
			db 22
			MacroDWAddressScreen ABOUT_Y, 0, 0
			db "         SELECT LEVEL...        "
			db #00
StringsAbout3		db 22
			MacroDWAddressScreen ABOUT_Y, 0, 0
			db " PRESS START... "
			db #00

EndStringAbout
