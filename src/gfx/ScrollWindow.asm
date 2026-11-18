	display $, " ", /D, $, "                Размер=", /D, EndScrollWindow - $, " ScrollWindow.zx"

DELTA_ZNAK_SCROLL	= 0

ScrollWindowFast ;{
	halt
	halt

	ifdef DEBUG
	xor a
	out (254),a
	endif

	ld bc,#0290
_2ScrollWindow
	dec bc
	ld a,b
	or c
	jr nz,_2ScrollWindow

	di
	ld (RestoreSPAndReturn + 1),sp

	ifdef DEBUG
	ld a,COLOR_RED
	out (254),a
	endif
	

YTo		= SCROLL_WINDOW_Y * 8
YFrom		= YTo + 1
SourceAdr	= 0
DestinationAdr	= 0 
	dup (SCROLL_WINDOW_HEIGHT + 1) * (8/2) - DELTA_ZNAK_SCROLL*8	;чуть меньше берем строк для скролла, т.к. вначале ждали - пристраивались за лучом
	MacroCopyLine YFrom,YTo
YTo	= YTo + 1
YFrom	= YFrom + 1
	edup
	ld sp,(RestoreSPAndReturn + 1)
	ei

	ifdef DEBUG
	xor a
	out (254),a
	endif
	 
	halt
	di
	ld (RestoreSPAndReturn + 1),sp

	ifdef DEBUG
	ld a,COLOR_BLUE
	out (254),a
	endif

	dup (SCROLL_WINDOW_HEIGHT + 1) * (8/2) - 1 + DELTA_ZNAK_SCROLL*8	;чуть больше берем строк для скролла
	MacroCopyLine YFrom,YTo
YTo	= YTo + 1
YFrom	= YFrom + 1
	edup

	ifdef DEBUG
	xor a
	out (254),a
	endif

	jp RestoreSPAndReturn
;}

EndScrollWindow
