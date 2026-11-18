	module AYMelody

	display $, " ", /D, $, "                Размер=", /D, EndAYMelody - $, " AYMelody.zx"

	include "lib/AYPlayer.asm"

@AYModuleOutro	
;	incbin "Das boot_davos (Without 24).pt3"
;	incbin "Das boot_sergant.pt3"	
;	incbin "FbYtErmx.pt3"
	incbin "music/ay/Gimn.pt3"
	
EndAYMelody
	endmodule
