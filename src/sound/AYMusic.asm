	module AYMusic
	display $, " ", /D, $, "                Размер=", /D, EndAYMusic - $, " AYMusic.zx"

	ifdef ENABLE_AY_MUSIC
	include "lib/AYPlayer.asm"

;Остановка музыки. Музыка играет на втором AY (TurboSound; на одном AY
;выбор чипа игнорируется). Выбор чипа и запись в регистры не должны
;разрываться прерыванием - в нём выбирается другой чип.
StopTS
	ld a,i			;P/V = IFF2
	push af
	di
	ld bc,#FFFD
	ld a,#FE		;второй AY
	out (c),a
	call AYPlayer + 8
	pop af
	ret po
	ei
	ret

@AYModuleMain
	incbin "music/ay/DasBoot_davos.pt3"
	;incbin "Das boot_dia.pt3"


@AYModule1
	incbin "music/ay/DasBoot_dia_a.pt3"	


@AYModule2
	incbin "music/ay/DasBoot_dia_b.pt3"


@AYModule3
	incbin "music/ay/DasBoot_sergant.pt3"	
	
	;incbin "Adventurer09_13.pt3"
	;incbin "FbYtErmx.pt3"
	;incbin "BitFants.!m.pt3"
	;incbin "PrObA_10.!m.pt3"
	endif

EndAYMusic
	endmodule
