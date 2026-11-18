	display $, " ", /D, $, "                Размер=", /D, EndStringGameOverSuccess - $, " StringGameOverSuccess.zx"
StringGameOverSuccess
	;db 22
	;MacroDWAddressScreen STRING_GAME_OVER_SUCCESS_Y, STRING_GAME_OVER_SUCCESS_X, 0
	;db 'CONGRATULATIONS!'
	;db 'GAME OVER'
		
	db 22
	MacroDWAddressScreen STRING_WELL_DONE_Y, STRING_WELL_DONE_X - 3, 0
	db "CONGRATULATIONS, "
	db 0
	db 22
	MacroDWAddressScreen STRING_WELL_DONE_Y + 2, STRING_WELL_DONE_X - 4, 0
	db "YOU'RE AN AMERICAN HERO NOW"
	db 22
	MacroDWAddressScreen STRING_WELL_DONE_Y + 3, STRING_WELL_DONE_X - 4, 0
	db "EVERYTHING JUST AS PLANNED"
	db 22
	MacroDWAddressScreen STRING_WELL_DONE_Y + 4, STRING_WELL_DONE_X - 4, 0
	db "AWAIT FURTHER ORDERS"
	db #00
EndStringGameOverSuccess
