	display $, " ", /D, $, "                Размер=", /D, EndAYSound - $, " AYSound.zx"

	ifdef ENABLE_AY_SOUND_EFFECTS
	include "lib/ayfxplay.asm"

;Остановка эффектов на первом AY (см. AYMusic.StopTS)
AFXStopTS
	ld a,i			;P/V = IFF2
	push af
	di
	ld bc,#FFFD
	ld a,#FF		;первый AY
	out (c),a
	call AFXX.Stop
	pop af
	ret po
	ei
	ret
AYSoundEffectsBank
	incbin "sfx/ayEffects.afb"
	endif
EndAYSound
