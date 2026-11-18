	display $, " ", /D, $, "                Размер=", /D, EndDemo - $, " Demo.zx"
StartDemo ;{
	call Init1UP

	;вычисляем адрес данных о случайной области
	ld a,LANDSCAPE_AREA_COUNT
	call Random
	inc a
	ld b,a
	ld hl,LandscapeAreas
	ld de,LANDSCAPE_AREA_DATA_LENGTH
_1StartDemo
	add hl,de
	djnz _1StartDemo

	set VARIABLES_FLAGS_BIT_DEMO,(iy + IDX_VARIABLES_FLAGS)

	jp StartArea
	;jr StartGame
;}


;Проверяет счетчик простоя и 
;OUT:	ZERRO - если пришло время запускать Demo
CheckForDemoStart ;{
	ld a,(FrameCount)
	or a
	ret nz
	
	ld a,(Level)
	dec a
	
	ld hl,DemoDelay
	add a,l
	ld l,a	;(hl) - задержка для уровня Level
	
	;счетчик фреймов со времени последнего нажатия клавиши в меню
MenuAnyKeyWaiting = $ + 1	
	ld a,#00
;	if MenuAnyKeyWaiting >= #C000
;		assert 0
;		display "Ошибка! Переменная MenuAnyKeyWaiting находится не в основной памяти"
;	endif
	inc a
;MaxDemoAnyKeyWaiting
	cp (hl)	;DEMO_ANY_KEY_WAITING_BEEPER	;MAX_DEMO_ANY_KEY_WAITING
_1CheckForDemoStart	
	ld (MenuAnyKeyWaiting),a
	ret
;}
EndDemo
	
