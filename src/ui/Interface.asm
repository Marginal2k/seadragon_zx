	display $, " ", /D, $, "                Размер=", /D, EndInterface - $, " Interface.zx"

ColorAirWarning ;{
	ld l,+(COLOR_BLACK * 8 + COLOR_MAGENTA)
	jr ColorAir
;}

ColorAirNormal	;{
	ld l,+(COLOR_BLACK * 8 + COLOR_GREEN)
;}

;IN:	l - цвет
ColorAir ;{
	push af
	push bc
	ld a,l
	ld hl,#5800 + AIR_Y * SCREEN_WIDTH	;#5800 + ((NUMBER_OF_ZNAKOLINES+NUMBER_OF_PASS_ZNAKOLINES) * SCREEN_WIDTH)
	ld b,SCREEN_WIDTH
	call PrnAtr
	pop bc
	pop af
	ret
;}

;Печать всего воздуха
PrnAir ;{
	;Выводим надпись
	ld hl,AirString
	call PrnString

	;Печатаем бар
	ld a,(Air)
	rra
	rra
	rra
	and %00011111	;/8
	ld c,a

	ld hl,#0000
	ORG $ - 2
	MacroDWAddressScreen AIR_Y, AIR_X + AIR_STRING_LENGTH, (8 - AIR_HEIGHT + 1) / 2
	ld d,h
	ld a,#FF

_3PrnAir
	ld b,AIR_HEIGHT
	ld h,d

_2PrnAir
	ld (hl),a
	inc h
	djnz _2PrnAir
	
	inc l
	dec c
	jr nz,_3PrnAir
	
	;красим
	call ColorAirNormal	
;}


;Печать только хвоста воздуха
;IN:	a - воздух
PrnAirTail ;{
	ld a,(Air)
	ld b,a
	and 7
	ld hl,Air0
	add a,l
	ld l,a
	ld d,(hl)	;;значение спрайта байта справа
	
	;вычисляем адрес экрана
	ld a,b
	rra
	rra
	rra
	and %00011111	;/8
	ld e,#FF	;значение спрайта байта слева
	jr nz,_1PrnAirTail
	inc e		;значение спрайта байта слева
	
_1PrnAirTail	
	ld hl,#0000
	ORG $-2
	MacroDWAddressScreen AIR_Y, AIR_X + AIR_STRING_LENGTH, (8 - AIR_HEIGHT + 1) / 2

	add a,l
	ld (_1AirAlarmColor + 1),a
	ld l,a
	ld c,h
	
	;выводим
	ld a,d
	and %01111111
	jr nz,_2PrnAirTail

	or e
	jr z,_2PrnAirTail
	
	;выводим байт слева
	dec l
	ld b,AIR_HEIGHT
_3PrnAirTail
	ld (hl),e
	inc h
	djnz _3PrnAirTail
	inc l
	
	;выводим байт справа
_2PrnAirTail	
	ld h,c
	ld b,AIR_HEIGHT
_4PrnAirTail
	ld (hl),d
	inc h
	djnz _4PrnAirTail
	ret
;}

AirAlarmColor ;{	
	ld a,(FrameCount)
	and %00000111
	ret nz
	;Тревога! Цвет постоянно перекрашиваем
_1AirAlarmColor	
	ld hl,#5A00
	ld a,l
	and #1F
	ld b,a
_6AirAlarmColor	
	ld a,COLOR_RED | COLOR_BRIGHT
	xor COLOR_YELLOW xor COLOR_RED 
	ld (_6AirAlarmColor + 1),a
	
_5AirAlarmColor	
	ld (hl),a
	dec l
	djnz _5AirAlarmColor
	ret
;}
		
;Печатает надписи статуса вверху экрана
PrnStatus ;{
	call PrnLives

	ld hl,HiScoreString
	call PrnString
	ld de,HiScore + 2
	ld b,3
	call PrnDoubleNumberHigh
	
	call PrnScore
	
	;красим
	ld hl,#5800
	ld a,COLOR_BLACK * 8 + COLOR_WHITE
	ld b,SCREEN_WIDTH
	call PrnAtr
	ld a,COLOR_BLACK * 8 + COLOR_YELLOW
	ld b,HI_SCORE_X
	call PrnAtr
	ld a,   +(COLOR_BLACK * 8 + COLOR_MAGENTA)	;COLOR_BRIGHT
	ld b,SCREEN_WIDTH - HI_SCORE_X
	jp PrnAtr
;}

PrnScore ;{
	ld hl,Score1UPString
	call PrnString
	ld b,3
	ld de,Score1UP + 2
	jp PrnDoubleNumberLow
	;jp PrnDoubleNumberHigh
;}

PrnLives ;{
	ld hl,Lives1UPString
	call PrnString
	ld de,Lives1UP
	ld b,1
	jp PrnNumberLow	
;}
EndInterface
