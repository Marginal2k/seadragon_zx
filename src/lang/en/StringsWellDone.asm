	display $, " ", /D, $, "                Размер=", /D, EndStringsWellDone - $, " StringsWellDone.zx"
StringsWellDone
	db 22
	MacroDWAddressScreen STRING_WELL_DONE_Y, STRING_WELL_DONE_X, 0
	db "WELL DONE, "
	db 0

EndStringsWellDone
