	module AYMusic
	display $, " ", /D, $, "                Размер=", /D, EndAYMusic - $, " AYMusic.zx"

	ifdef ENABLE_AY_MUSIC
	include "lib/AYPlayer.asm"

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
