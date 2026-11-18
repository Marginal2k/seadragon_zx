	display $, " ", /D, $, "                Размер=", /D, EndSubmarine - $, " Submarine.zx"


ClearY5SubmarineZnak0 ;{
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	ld b,3
	call Clear2RightBegin

	pop hl	;адрес экрана

	inc l	;начальное смещение
	
	ld b,2
	call Clear2Left
	
	inc l
	
	ld b,6
	jr Clear5Left
;}

ClearY6SubmarineZnak0 ;{
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	ld b,2
	call Clear2RightBegin

	pop hl	;адрес экрана

	ld b,3
	call Clear2Right
	
	inc l
	
	ld b,5
	call Clear5Left

	pop hl	;адрес экрана

	dec l	;начальное смещение
	dec l	;начальное смещение

	;ld b,1
	inc b
	jr Clear5Right
;}

ClearY7SubmarineZnak0 ;{
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	ld b,1
	call Clear2RightBegin

	pop hl	;адрес экрана

	inc l	;начальное смещение

	ld b,4
	call Clear2Left
	
	inc l
	
	ld b,4
	call Clear5Left

	pop hl	;адрес экрана

	inc l	;начальное смещение
	inc l	;начальное смещение
	
	ld b,2
	jr Clear5Left
;}

Clear5RightBegin ;{
	xor a
;}

Clear5Right ;{
	;вправо
	ld (hl),a
	inc l
	ld (hl),a
	inc l
	ld (hl),a
	inc l
	ld (hl),a
	inc l
	ld (hl),a

	inc h

	djnz Clear5Left
	ret
;}	

Clear5LeftBegin ;{
	xor a
;}

Clear5Left ;{
	;влево
	ld (hl),a
	dec l
	ld (hl),a
	dec l
	ld (hl),a
	dec l
	ld (hl),a
	dec l
	ld (hl),a

	inc h

	djnz Clear5Right
	ret
;}

ClearY0SubmarineZnak0 ;{
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	ld b,5
	call Clear2RightBegin

	inc l
	
	ld b,3
	call Clear5Left

	pop hl	;адрес экрана

	dec l	;начальное смещение
	dec l	;начальное смещение

	ld b,3
	jr Clear5Right
;}

ClearY1SubmarineZnak0 ;{
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	ld b,5
	call Clear2RightBegin

	inc l

	ld b,2
	call Clear5Left

	pop hl	;адрес экрана

	inc l	;начальное смещение
	inc l	;начальное смещение

	ld b,4
	jr Clear5Left
;}

ClearY2SubmarineZnak0 ;{
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	ld b,5
	call Clear2RightBegin

	inc l

	;ld b,1
	inc b
	call Clear5Left
	
	pop hl	;адрес экрана

	dec l	;начальное смещение
	dec l	;начальное смещение

	ld b,5
	jr Clear5Right
;}

ClearY3SubmarineZnak0 ;{
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	ld b,5
	call Clear2RightBegin

	pop hl	;адрес экрана

	inc l	;начальное смещение
	inc l	;начальное смещение
	
	ld b,6
	jr Clear5Left
;}

ClearY4SubmarineZnak0 ;{
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	ld b,4
	call Clear2RightBegin

	pop hl	;адрес экрана

	;ld b,1
	inc b
	call Clear2Right
	
	inc l
		
	ld b,6
	jr Clear5Left
;}


PrnSubmarineLine0
PrnSubmarineLine2 
PrnSubmarineLine4 ;{
	;2 вправо
	MacroTestAndPrnByteDEXorHL
	inc de
	inc l
	MacroTestAndPrnByteDEXorHL
	inc de
;}
	
PrnSubmarineNextLine ;{
	inc h

	dec b	;счетчик строк
	ret nz
	
	pop hl	;снимаем адрес возврата от call
	ret	;переход на PrnSubmarineSaving
;}

PrnSubmarineLine1
PrnSubmarineLine3 ;{
	;2 влево
	MacroPrnByteDEXorHL
	inc de
	dec l
	MacroPrnByteDEXorHL
	inc de

	jr PrnSubmarineNextLine
;}	

PrnSubmarineLine6
PrnSubmarineLine8 
PrnSubmarineLine10 ;{
	;5 вправо
	MacroTestAndPrnByteDEXorHL
	inc de
	inc l
	MacroPrnByte
	inc de
	inc l
	MacroPrnByte
	inc de
	inc l
	MacroTestAndPrnByteDEXorHL
	inc de
	inc l
	MacroTestAndPrnByteDEXorHL	
	inc de

	jr PrnSubmarineNextLine
;}

PrnSubmarineLine5
PrnSubmarineLine7
PrnSubmarineLine9 ;{
	;5 влево
	MacroPrnByteDEXorHL
	inc de
	dec l
	MacroPrnByteDEXorHL
	inc de
	dec l
	MacroPrnByte
	inc de
	dec l
	MacroTestAndPrnByteDEXorHL
	inc de
	dec l
	MacroTestAndPrnByteDEXorHL
	inc de
	
	jr PrnSubmarineNextLine
;}


PrnY4SubmarineZnak0 ;{
	ld a,4
	jr PrnSubmarine
;}

PrnY4SubmarineZnak1 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	ld hl,PrnSubmarineSaving
	ex (sp),hl	;hl - адрес экрана

	ld b,7
	jr _4PrnSubmarine
;}

PrnY5SubmarineZnak0 ;{
	ld a,3
	jr PrnSubmarine
;}

PrnY5SubmarineZnak1 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	ld hl,PrnSubmarineSaving
	ex (sp),hl	;hl - адрес экрана

	inc l
	
	ld b,8
	jr _3PrnSubmarine;}

PrnY6SubmarineZnak0 ;{
	ld a,2
	jr PrnSubmarine	
;}

PrnY6SubmarineZnak1 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	ld hl,PrnSubmarineSaving
	ex (sp),hl	;hl - адрес экрана

	ld b,8
	jr _2PrnSubmarine
;}

PrnY6SubmarineZnak2 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	ld hl,PrnSubmarineSaving
	ex (sp),hl	;hl - адрес экрана

	dec l
	dec l

	ld b,1
	jr _10PrnSubmarine
;}

PrnY7SubmarineZnak0 ;{
	ld a,1
	jr PrnSubmarine	
;}

PrnY7SubmarineZnak1 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	ld hl,PrnSubmarineSaving
	ex (sp),hl	;hl - адрес экрана

	inc l
	
	ld b,8
	jr _1PrnSubmarine
;}

PrnY7SubmarineZnak2 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	ld hl,PrnSubmarineSaving
	ex (sp),hl	;hl - адрес экрана

	inc l
	inc l

	ld b,2
	jr _9PrnSubmarine
;}

;IN:	a - количество строк
PrnSubmarine ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	ld hl,PrnSubmarineSaving
	ex (sp),hl	;hl - адрес экрана

	ld b,a
	
;_0PrnSubmarine	
	call PrnSubmarineLine0
_1PrnSubmarine
	call PrnSubmarineLine1
_2PrnSubmarine
	call PrnSubmarineLine2
_3PrnSubmarine
	call PrnSubmarineLine3
_4PrnSubmarine
	call PrnSubmarineLine4
	
_5PrnSubmarine
	inc l	;смещение
	
	call PrnSubmarineLine5
_6PrnSubmarine
	call PrnSubmarineLine6
_7PrnSubmarine
	call PrnSubmarineLine7
_8PrnSubmarine	
	call PrnSubmarineLine8
_9PrnSubmarine	
	call PrnSubmarineLine9
_10PrnSubmarine	
	call PrnSubmarineLine10
	
	ret	;переход на PrnSubmarineSaving
		
PrnSubmarineSaving
	ld a,(SubmarineParameter)
	or c
	ld (SubmarineParameter),a	;параметр
	ret
;}

PrnY0SubmarineZnak0 ;{
	ld a,8
	jr PrnSubmarine
;}

PrnY0SubmarineZnak1 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	ld hl,PrnSubmarineSaving
	ex (sp),hl	;hl - адрес экрана

	dec l
	dec l

	ld b,3
	jr _8PrnSubmarine
;}

PrnY1SubmarineZnak0 ;{
	ld a,7
	jr PrnSubmarine
;}

PrnY1SubmarineZnak1 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	ld hl,PrnSubmarineSaving
	ex (sp),hl	;hl - адрес экрана

	inc l
	inc l

	ld b,4
	jr _7PrnSubmarine
;}

PrnY2SubmarineZnak0 ;{
	ld a,6
	jr PrnSubmarine
;}

PrnY2SubmarineZnak1 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	ld hl,PrnSubmarineSaving
	ex (sp),hl	;hl - адрес экрана

	dec l
	dec l

	ld b,5
	jr _6PrnSubmarine
;}

PrnY3SubmarineZnak0 ;{
	ld a,5
	jr PrnSubmarine
;}

PrnY3SubmarineZnak1 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	ld hl,PrnSubmarineSaving
	ex (sp),hl	;hl - адрес экрана

	inc l

	ld b,6
	jr _5PrnSubmarine
;}


EndSubmarine
