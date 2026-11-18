	display $, " ", /D, $, "                Размер=", /D, EndStringsMissionComplete - $, " StringsMissionComplete.zx"

MissionCompleteString
	db 22
	MacroDWAddressScreen STRING_WELL_DONE_Y + 2, STRING_WELL_DONE_X - 4, 0
	db "MISSION COMPLETE"
	db 22
	MacroDWAddressScreen STRING_WELL_DONE_Y + 2 + 1, STRING_WELL_DONE_X - 4, 0
	;db "YOU ARE PROMOTED NEXT RANK"
	db "YOU HAVE BEEN PROMOTED TO"
	db 22
	MacroDWAddressScreen STRING_WELL_DONE_Y + 2 + 2, STRING_WELL_DONE_X - 4, 0
	db "THE "
	db 0
	db " RANK"
	db #00

;		db 'Greetings captain!'
EndStringsMissionComplete
