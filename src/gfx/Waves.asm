	display $, " ", /D, $, "                Размер=", /D, EndWaves - $, " Waves.zx"

	ifdef WAVES
WaveData ;{
	db %00000001
	db %01010100

	db %00000100
	db %01010001

	db %01010001
	db %00000100

	db %01000101
	db %00010000


	db %00010000
	db %01000101

	db %01000000
	db %00010101

	db %00010101
	db %01000000

	db %01010100
	db %00000001


;	db %00000001
;	db %01010100
;
;	db %00000100
;	db %01010001
;
;	db %01010001
;	db %00000100
;
;	db %01010100
;	db %00000001
;
;	db %00000001
;	db %01010100
;
;	db %00000100
;	db %01010001
;
;	db %01010001
;	db %00000100
;
;	db %01010100
;	db %00000001
	if high ($-1) != high WaveData
		assert 0
		display 'Спрайт Wave находится вне одного сегмента'
	endif
;}

PrnWaves0 ;{
	;расчитаем байт волн
	ld a,(FrameCount)
	;ld a,(ShiftCount)
	rra
	rra
	rra
	and %00000111
	rla
	ld hl,WaveData
	add a,l
	ld l,a

	ld e,(hl)
	ld d,e

	inc l
	ld a,(hl)
	ld (PrnWaves1 + 1),a

	ld sp,#4760 + 32
	dup 16
	push de
	edup

	
	ld sp,SpriteBuffer03 + 10
	jp EndParseSpriteBuffer
;}

PrnWaves1 ;{
	ld e,#00
	ld d,e

	ld sp,#4080 + 32
	dup 16
	push de
	edup

	ld sp,SpriteBuffer04 + 10
	jp EndParseSpriteBuffer

;}

ClearWaves ;{
	;очистим волны
	ld hl,0
	ld sp,#4760 + 32
	dup 16
	push hl
	edup

	ld sp,#4080 + 32
	dup 16
	push hl
	edup

	jp RestoreSPAndReturn
;}

;
;PrnWaves0 ;{
;	ld sp,SpriteBuffer03 + 10
;	jp EndParseSpriteBuffer
;;}
;
;PrnWaves1 ;{
;	;расчитаем байт волн
;	ld a,(FrameCount)
;	rra
;	rra
;	rra
;	and %00000111
;	rla
;	ld hl,WaveData
;	add a,l
;	ld l,a
;
;	ld c,(hl)
;	inc l
;	ld b,(hl)
;
;
;	ld sp,SpriteBuffer04 + 10
;	ld a,#FF
;	call TestAndPrnWaves
;	jp EndParseSpriteBuffer
;
;;}
;
;ClearWaves ;{
;	;очистим волны
;	ld sp,SpriteBuffer04 + 10
;	ld bc,#0000
;	ld a,#FF
;	call TestAndPrnWaves
;
;	jp RestoreSPAndReturn
;;}
;
;
;TestAndPrnWaves ;{
;	;ld bc,%0101010000000001
;	ld hl,$4760
;	ld de,$4080
;	DUP 31
;	 cp (hl)
;	 jr z,$+6
;	 ld (hl),c
;	 ex de,hl
;	 ld (hl),b
;	 ex de,hl
;	 inc e
;	 inc l
;	EDUP
;	cp (hl)
;	ret z
;	ld (hl),c
;	ex de,hl
;	ld (hl),b
;	ret
;;}

	endif

EndWaves
	
