	display $, " ", /D, $, "                Размер=", /D, EndAYSound - $, " AYSound.zx"

	ifdef ENABLE_AY_SOUND_EFFECTS
	include "lib/ayfxplay.asm"
AYSoundEffectsBank
	incbin "sfx/ayEffects.afb"
	endif
EndAYSound
