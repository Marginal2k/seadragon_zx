	display $, " ", /D, $, "                Размер=", /D, EndSprites - $, " Sprites.zx"
;вычисляет адрес таблицы для заполнения буферов спрайтов
;он зависит от X, его знака и от Y
;Затем делается переход на процедуру заполнения буферов спрайтов
;IN:	c - X в пикселах
;	d - Y в пикселах
;	b - знак X
;OUT:	hl - адрес таблицы
;	изменяет только a и hl
GetSSTable ;{
	ld a,c	;X
	ld l,low TablePrnSS

	cp #F8
	jr c,_1GetSSTable	;<240 нет клиппинга
	
	inc l
	bit OBJECT_FLAGS_BIT_SIGN_X,b	;знак X
	jr z,_1GetSSTable	;клиппинг справа
	
	;клиппинг слева
	inc l
	ld c,0

_1GetSSTable
	ld h,high TablePrnSS	;указатель (high) адреса таблицы заполнения буферов спрайтов
	ld l,(hl)	;получили указатель на клиппинг для Y=0

	;вычисляем теперь для нужного Y
	ld a,d		;Y
	and 7
	add a,l
	ld l,a		;l - указатель на таблицу
	
	ld l,(hl)	;берем адрес самой таблицы

	jp OperateObjectSaveSpriteTable	
;}
	

;вычисляет адрес таблицы для заполнения буферов спрайтов
;он зависит от X, его знака и от Y
;Затем делается переход на процедуру заполнения буферов спрайтов
;IN:	c - X в пикселах
;	b - знак X
;OUT:	hl - адрес таблицы
;	изменяет только a и hl
GetHSTable ;{
	ld a,c	;X
	ld l,low TablePrnHS

	cp #F8
	jr c,_1GetHSTable	;<240 нет клиппинга
	
	inc l
	bit OBJECT_FLAGS_BIT_SIGN_X,b	;знак X
	jr z,_1GetHSTable	;клиппинг справа
	
	;клиппинг слева
	inc l
	ld c,0

_1GetHSTable
	ld h,high TablePrnHS	;указатель (high) адреса таблицы заполнения буферов спрайтов
	ld l,(hl)	;берем адрес самой таблицы

	jp OperateObjectSaveSpriteTable	
;}	
	
;вычисляет адрес таблицы для заполнения буферов спрайтов
;он зависит от X, его знака и от Y
;Затем делается переход на процедуру заполнения буферов спрайтов
;IN:	c - X в пикселах
;	d - Y в пикселах
;	
;OUT:	hl - адрес таблицы
;	изменяет только a и hl
GetTSTable ;{
	ld a,c	;X
	ld l,low TablePrnTS

	cp #F8
	jr c,_1GetTSTable	;<240 нет клиппинга
	
	inc l
_1GetTSTable
	ld h,high TablePrnTS	;указатель (high) адреса таблицы заполнения буферов спрайтов
	ld l,(hl)	;получили указатель на клиппинг для Y=0

	;вычисляем теперь для нужного Y
	ld a,d		;Y
	and 7
	add a,l
	ld l,a		;l - указатель на таблицу
	
	ld l,(hl)	;берем адрес самой таблицы

	jp OperateObjectSaveSpriteTable	
;}


;вычисляет адрес таблицы для заполнения буферов спрайтов
;он зависит от X, его знака и от Y
;Затем делается переход на процедуру заполнения буферов спрайтов
;IN:	c - X в пикселах
;	d - Y в пикселах
;	b - знак X
;OUT:	hl - адрес таблицы
;	c  - X обработанный к нулю
;	изменяет только a и hl
GetDSTable ;{
	ld a,c	;X
	ld l,low TablePrnDS

	cp #F0
	jr c,_1GetDSTable	;<240 нет клиппинга
	
	inc l
	cp #F8
	jr c,_2GetDSTable	;>=240 and <248 клиппинг справа 1 знак

	inc l			;>=248 ;клиппинг справа 2 знака

_2GetDSTable
	bit OBJECT_FLAGS_BIT_SIGN_X,b	;знак X
	jr z,_1GetDSTable	;клиппинг справа
	
	;клиппинг слева
	inc l
	inc l
	ld c,0

_1GetDSTable
	ld h,high TablePrnDS	;указатель (high) адреса таблицы заполнения буферов спрайтов
	ld l,(hl)	;получили указатель на клиппинг для Y=0

	;вычисляем теперь для нужного Y
	ld a,d		;Y
	and 7
	add a,l
	ld l,a		;l - указатель на таблицу
	
	ld l,(hl)	;берем адрес самой таблицы

	jp OperateObjectSaveSpriteTable
;}

;вычисляет адрес таблицы для заполнения буферов спрайтов
;он зависит от X, его знака и от Y
;Затем делается переход на процедуру заполнения буферов спрайтов
;IN:	
;	d - Y в пикселах
;	
;OUT:	hl - адрес таблицы
;	изменяет только a и hl
GetQSTable ;{
	ld hl,TablePrnQS ;указатель адреса таблицы заполнения буферов спрайтов

_1GetQSTable
	;вычисляем теперь для нужного Y
	ld a,d		;Y
	and 7
	add a,l
	ld l,a		;l - указатель на таблицу
	
	ld l,(hl)	;берем адрес самой таблицы

	jp OperateObjectSaveSpriteTable		
;}

;вычисляет адрес таблицы для заполнения буферов спрайтов
;он зависит от X, его знака и от Y
;Затем делается переход на процедуру заполнения буферов спрайтов
;IN:	
;	d - Y в пикселах
;	
;OUT:	hl - адрес таблицы
;	изменяет только a и hl
GetBSTable ;{
	ld hl,TablePrnBS ;указатель адреса таблицы заполнения буферов спрайтов
	jr _1GetQSTable
;}

;печать для Y=2
PrnDSY2Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(451 + 558 + 192 + 10)/BEEP_SFX_TIMER_TACTS_KOEF	;1201
	ex af,af'
	endif	
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jr _1PrnDSY2Znak1
;}

;печать для Y=6
PrnDSY6Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(199 +558 + 444 + 10)/BEEP_SFX_TIMER_TACTS_KOEF	;1201
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jr _2PrnDSY2Znak1
;}

;продолжение печати для Y=2
PrnDSY2Znak1;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	inc e
	inc e

	;влево
	MacroPrnByteMaskedDoubleInc
	dec e
	MacroPrnByteDoubleDec
	dec e
	MacroPrnByteMaskedDoubleInc
	
	inc d
_1PrnDSY2Znak1	
	;вправо
	MacroPrnByteMaskedDoubleInc
	inc e
	MacroPrnByteDoubleDec
	inc e
	MacroPrnByteMaskedDoubleInc
	
	inc d

	;влево
	MacroPrnByteMaskedDoubleInc
	dec e
	MacroPrnByteDoubleDec
	dec e
	MacroPrnByteMaskedDoubleInc
	
	inc d

_2PrnDSY2Znak1
	;вправо
	MacroPrnByteMaskedDoubleInc
	inc e
_3PrnDSY2Znak1	
	MacroPrnByteDoubleDec
	inc e
	MacroPrnByteMaskedDoubleInc
	
	ld sp,ix
	ret
;}

;продолжение печати для Y=6
PrnDSY6Znak1 = PrnDSY2Znak1

;окончание печати для Y=2
PrnDSY2Znak2 ;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	inc e
	inc e

	jr _1PrnDSY0Znak0
;}

;печать для Y=0
PrnDSY0Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(565 + 565 + 10)/BEEP_SFX_TIMER_TACTS_KOEF	;1130
	ex af,af'
	endif

	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	;вправо
	MacroPrnByteMaskedDoubleInc
	inc e
	MacroPrnByteDoubleDec
	inc e
	MacroPrnByteMaskedDoubleInc
	
	inc d

_3PrnDSY0Znak0
	;влево
	MacroPrnByteMaskedDoubleInc
	dec e
	MacroPrnByteDoubleDec
	dec e
	MacroPrnByteMaskedDoubleInc
	
	inc d

_2PrnDSY0Znak0
	;вправо
	MacroPrnByteMaskedDoubleInc
	inc e
	MacroPrnByteDoubleDec
	inc e
	MacroPrnByteMaskedDoubleInc
	
	inc d

_1PrnDSY0Znak0
	;влево
	MacroPrnByteMaskedDoubleInc
	dec e
_5PrnDSY0Znak0	
	MacroPrnByteDoubleDec
	dec e
_4PrnDSY0Znak0	
	MacroPrnByteMaskedDoubleInc
	
	ld sp,ix
	ret
;}

;окончание печати для Y=0
PrnDSY0Znak1 = PrnDSY0Znak0

;окончание печати для Y=6
PrnDSY6Znak2 ;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl
	
	inc e
	inc e
	
	jr _3PrnDSY0Znak0
;}

;печать для Y=4
PrnDSY4Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(325 + 565 + 325 + 10)/BEEP_SFX_TIMER_TACTS_KOEF	;1215
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl
	
	jr _2PrnDSY0Znak0
;}

;продолжение печати для Y=4
PrnDSY4Znak1 = PrnDSY0Znak0

;окончание печати для Y=4
PrnDSY4Znak2 = PrnDSY4Znak0 


;окончание печати для Y=6, клиппинг слева 1 знак
PrnDSLeft1ClipY6Znak2 ;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl
	
	inc e
	;inc e
	jr _3PrnDSLeft1ClipY0Znak0
;}

;печать для Y=0, клиппинг слева 1 знак
PrnDSLeft1ClipY0Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(419 + 419 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	;inc e	;пропуск знака экрана

	inc d

	;вправо
	pop bc	;пропуск знака спрайта
	MacroPrnByteDoubleDec
	inc e
	MacroPrnByteMaskedDoubleInc
	
	inc d

_3PrnDSLeft1ClipY0Znak0
	;влево
	MacroPrnByteMaskedDoubleInc
	dec e
	MacroPrnByteDoubleDec
	pop bc	;пропуск знака спрайта
	
	inc d
	inc d

_2PrnDSLeft1ClipY0Znak0
	inc d

	;вправо
	pop bc	;пропуск знака спрайта
	MacroPrnByteDoubleDec
	inc e
	MacroPrnByteMaskedDoubleInc
	
	inc d

_1PrnDSLeft1ClipY0Znak0
	;влево
	MacroPrnByteMaskedDoubleInc
	dec e
	MacroPrnByteDoubleDec
	
	ld sp,ix
	ret
;}

;окончание печати для Y=0, клиппинг слева 1 знак
PrnDSLeft1ClipY0Znak1 = PrnDSLeft1ClipY0Znak0

;печать для Y=2, клиппинг слева 1 знак
PrnDSLeft1ClipY2Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(362 + 432 + 141 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	inc d
	jr _1PrnDSLeft1ClipY2Znak1
;}

;продолжение печати для Y=2, клиппинг слева 1 знак
PrnDSLeft1ClipY2Znak1;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	;inc e
	inc e

	;влево
	MacroPrnByteMaskedDoubleInc
	dec e
	MacroPrnByteDoubleDec
	pop bc	;пропуск знака спрайта
	
	inc d
	inc d
	inc d
	
_1PrnDSLeft1ClipY2Znak1	
	;вправо
	pop bc	;пропуск знака спрайта
	MacroPrnByteDoubleDec
	inc e
	MacroPrnByteMaskedDoubleInc
	
	inc d

	;влево
	MacroPrnByteMaskedDoubleInc
	dec e
	MacroPrnByteDoubleDec
	pop bc	;пропуск знака спрайта
	
	inc d
	inc d

_2PrnDSLeft1ClipY2Znak1	
	inc d

	;вправо
	pop bc	;пропуск знака спрайта
	jp _3PrnDSY2Znak1
;}

;окончание печати для Y=2, клиппинг слева 1 знак
PrnDSLeft1ClipY2Znak2 ;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	inc e
	jr _1PrnDSLeft1ClipY0Znak0
;}

;печать для Y=4, клиппинг слева 1 знак
PrnDSLeft1ClipY4Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(245 + 419 + 245 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jr _2PrnDSLeft1ClipY0Znak0
;}

;продолжение печати для Y=4, клиппинг слева 1 знак
PrnDSLeft1ClipY4Znak1 = PrnDSLeft1ClipY0Znak0

;окончание печати для Y=4, клиппинг слева 1 знак
PrnDSLeft1ClipY4Znak2 = PrnDSLeft1ClipY4Znak0

;печать для Y=6, клиппинг слева 1 знак
PrnDSLeft1ClipY6Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(176 + 432 + 327 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jr _2PrnDSLeft1ClipY2Znak1
;}

;продолжение печати для Y=6, клиппинг слева 1 знак
PrnDSLeft1ClipY6Znak1 = PrnDSLeft1ClipY2Znak1


;печать для Y=0, клиппинг слева 2 знак
PrnDSLeft2ClipY0Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(319 + 319 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	;вправо
	pop bc	;пропуск знака спрайта
	pop bc	;пропуск знака спрайта
	MacroPrnByteMaskedDoubleInc
	
	inc d

_3PrnDSLeft2ClipY0Znak0
	;влево
	MacroPrnByteMaskedDoubleInc
	pop bc	;пропуск знака спрайта
	pop bc	;пропуск знака спрайта
	
	inc d

_2PrnDSLeft2ClipY0Znak0
	;вправо
	pop bc	;пропуск знака спрайта
	pop bc	;пропуск знака спрайта
	MacroPrnByteMaskedDoubleInc
	
	inc d

	jp _4PrnDSY0Znak0
;}

;окончание печати для Y=0, клиппинг слева 2 знак
PrnDSLeft2ClipY0Znak1 = PrnDSLeft2ClipY0Znak0

;печать для Y=2, клиппинг слева 2 знак
PrnDSLeft2ClipY2Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(284 + 324 + 103 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jr _1PrnDSLeft2ClipY2Znak1
;}

;продолжение печати для Y=2, клиппинг слева 2 знак
PrnDSLeft2ClipY2Znak1;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	;влево
	MacroPrnByteMaskedDoubleInc
	pop bc	;пропуск знака спрайта
	pop bc	;пропуск знака спрайта
	
	inc d

_1PrnDSLeft2ClipY2Znak1	
	;вправо
	pop bc	;пропуск знака спрайта
	pop bc	;пропуск знака спрайта
	MacroPrnByteMaskedDoubleInc
	
	inc d

	;влево
	MacroPrnByteMaskedDoubleInc
	pop bc	;пропуск знака спрайта
	pop bc	;пропуск знака спрайта
	
	inc d

_2PrnDSLeft2ClipY2Znak1
	;вправо
	pop bc	;пропуск знака спрайта
	pop bc	;пропуск знака спрайта
	jp _4PrnDSY0Znak0
;}

;окончание печати для Y=2, клиппинг слева 2 знак
PrnDSLeft2ClipY2Znak2 ;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jp _4PrnDSY0Znak0
;}

;печать для Y=4, клиппинг слева 2 знак
PrnDSLeft2ClipY4Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(197 + 444 + 197 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jr _2PrnDSLeft2ClipY0Znak0
;}

;продолжение печати для Y=4, клиппинг слева 2 знак
PrnDSLeft2ClipY4Znak1 = PrnDSLeft2ClipY0Znak0

;окончание печати для Y=4, клиппинг слева 2 знак
PrnDSLeft2ClipY4Znak2 =  PrnDSLeft2ClipY4Znak0

;печать для Y=6, клиппинг слева 2 знак
PrnDSLeft2ClipY6Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(150 + 324 +249 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jr _2PrnDSLeft2ClipY2Znak1
;}

;продолжение печати для Y=6, клиппинг слева 2 знак
PrnDSLeft2ClipY6Znak1 = PrnDSLeft2ClipY2Znak1

;окончание печати для Y=6, клиппинг слева 2 знак
PrnDSLeft2ClipY6Znak2 ;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl
	
	jr _3PrnDSLeft2ClipY0Znak0
;}

;печать для Y=4, клиппинг справа 1 знак
PrnDSRight1ClipY4Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(269 + 443 + 269 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl
	jr _2PrnDSRight1ClipY0Znak0
;}

;печать для Y=0, клиппинг справа 1 знак
PrnDSRight1ClipY0Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(443 + 443 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	;вправо
	MacroPrnByteMaskedDoubleInc
	inc e
	MacroPrnByteDoubleDec
	pop bc	;пропуск знака спрайта

	inc d	
	inc d
	
_3PrnDSRight1ClipY0Znak0	
	inc d

	;влево
	pop bc	;пропуск знака спрайта
	MacroPrnByteDoubleDec
	dec e
	MacroPrnByteMaskedDoubleInc
	
	inc d

_2PrnDSRight1ClipY0Znak0
	;вправо
	MacroPrnByteMaskedDoubleInc
	inc e
	MacroPrnByteDoubleDec
	pop bc	;пропуск знака спрайта
	
	inc d
	inc d
	
_1PrnDSRight1ClipY0Znak0	
	inc d

	;влево
	pop bc	;пропуск знака спрайта
	jp _5PrnDSY0Znak0
;}

;окончание печати для Y=0, клиппинг справа 1 знак
PrnDSRight1ClipY0Znak1 = PrnDSRight1ClipY0Znak0


;печать для Y=2, клиппинг справа 1 знак
PrnDSRight1ClipY2Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(338 + 408 + 165 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl
	
	jr _1PrnDSRight1ClipY2Znak1
;}

;окончание печати для Y=6, клиппинг справа 1 знак
PrnDSRight1ClipY6Znak2 ;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl
	
	inc e
	jr _3PrnDSRight1ClipY0Znak0
;}

;продолжение печати для Y=2, клиппинг справа 1 знак
PrnDSRight1ClipY2Znak1;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	inc e
	inc d


	;влево
	pop bc	;пропуск знака спрайта
	MacroPrnByteDoubleDec
	dec e
	MacroPrnByteMaskedDoubleInc
	
	inc d
	
_1PrnDSRight1ClipY2Znak1	
	;вправо
	MacroPrnByteMaskedDoubleInc
	inc e
	MacroPrnByteDoubleDec
	pop bc	;пропуск знака спрайта
	
	inc d
	inc d
	inc d

	;влево
	pop bc	;пропуск знака спрайта
	MacroPrnByteDoubleDec
	dec e
	MacroPrnByteMaskedDoubleInc
	
	inc d

_2PrnDSRight1ClipY2Znak1
	;вправо
	MacroPrnByteMaskedDoubleInc
	inc e
	MacroPrnByteDoubleDec
	
	ld sp,ix
	ret
;}

;окончание печати для Y=2, клиппинг справа 1 знак
PrnDSRight1ClipY2Znak2 ;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	inc e
	jr _1PrnDSRight1ClipY0Znak0
;}

;продолжение печати для Y=4, клиппинг справа 1 знак
PrnDSRight1ClipY4Znak1 = PrnDSRight1ClipY0Znak0

;окончание печати для Y=4, клиппинг справа 1 знак
PrnDSRight1ClipY4Znak2 = PrnDSRight1ClipY4Znak0

;печать для Y=6, клиппинг справа 1 знак
PrnDSRight1ClipY6Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(152 + 408 + 351 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl
	
	jr _2PrnDSRight1ClipY2Znak1
;}

;продолжение печати для Y=6, клиппинг справа 1 знак
PrnDSRight1ClipY6Znak1 = PrnDSRight1ClipY2Znak1


;печать для Y=0, клиппинг справа 2 знак
PrnDSRight2ClipY0Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(339 + 339 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	;вправо
	MacroPrnByteMaskedDoubleInc
	pop bc	;пропуск знака спрайта
	pop bc	;пропуск знака спрайта

	inc d

_3PrnDSRight2ClipY0Znak0
	;влево
	pop bc	;пропуск знака спрайта
	pop bc	;пропуск знака спрайта
	MacroPrnByteMaskedDoubleInc
	
	inc d

_2PrnDSRight2ClipY0Znak0
	;вправо
	MacroPrnByteMaskedDoubleInc
	pop bc	;пропуск знака спрайта
	pop bc	;пропуск знака спрайта
	
	inc d

_1PrnDSRight2ClipY0Znak0
	;влево
	pop bc	;пропуск знака спрайта
	pop bc	;пропуск знака спрайта
	jp _4PrnDSY0Znak0
;}

;окончание печати для Y=0, клиппинг справа 2 знак
PrnDSRight2ClipY0Znak1 = PrnDSRight2ClipY0Znak0

;печать для Y=2, клиппинг справа 2 знак
PrnDSRight2ClipY2Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(264 + 304 + 135 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl
	
	jr _1PrnDSRight2ClipY2Znak1
;}

;продолжение печати для Y=2, клиппинг справа 2 знак
PrnDSRight2ClipY2Znak1;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl


	;влево
	pop bc	;пропуск знака спрайта
	pop bc	;пропуск знака спрайта
	MacroPrnByteMaskedDoubleInc
	
	inc d
	
_1PrnDSRight2ClipY2Znak1	
	;вправо
	MacroPrnByteMaskedDoubleInc
	pop bc	;пропуск знака спрайта
	pop bc	;пропуск знака спрайта
	
	inc d

	;влево
	pop bc	;пропуск знака спрайта
	pop bc	;пропуск знака спрайта
	MacroPrnByteMaskedDoubleInc
	
	inc d

	jp _4PrnDSY0Znak0
;}

;окончание печати для Y=2, клиппинг справа 2 знак
PrnDSRight2ClipY2Znak2 ;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jr _1PrnDSRight2ClipY0Znak0
;}

;печать для Y=4, клиппинг справа 2 знак
PrnDSRight2ClipY4Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(217 + 339 + 217 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jr _2PrnDSRight2ClipY0Znak0
;}

;продолжение печати для Y=4, клиппинг справа 2 знак
PrnDSRight2ClipY4Znak1 = PrnDSRight2ClipY0Znak0

;окончание печати для Y=4, клиппинг справа 2 знак
PrnDSRight2ClipY4Znak2 = PrnDSRight2ClipY4Znak0

;печать для Y=6, клиппинг справа 2 знак
PrnDSRight2ClipY6Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(118 + 304 + 269 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jp _4PrnDSY0Znak0
;}

;продолжение печати для Y=6, клиппинг справа 2 знак
PrnDSRight2ClipY6Znak1 = PrnDSRight2ClipY2Znak1

;окончание печати для Y=6, клиппинг справа 2 знак
PrnDSRight2ClipY6Znak2 ;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl
	
	jr _3PrnDSRight2ClipY0Znak0
;}


;---------------------------------------------------
;SingleSprite
;---------------------------------------------------
;окончание печати для Y=6
PrnSSY6Znak1 ;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	inc e

	jr _3PrnSSY0Znak0
;}

;печать для Y=0
PrnSSY0Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(453 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	;вправо
	MacroPrnByteMaskedDoubleInc
	dec d
	inc e
	MacroPrnByteMaskedDoubleInc
	
	inc d

_3PrnSSY0Znak0
	;влево
	MacroPrnByteMaskedDoubleInc
	dec d
	dec e
	MacroPrnByteMaskedDoubleInc
	
	inc d

_2PrnSSY0Znak0
	;вправо
	MacroPrnByteMaskedDoubleInc
	dec d
	inc e
	MacroPrnByteMaskedDoubleInc
	
	inc d

_1PrnSSY0Znak0
	;влево
	MacroPrnByteMaskedDoubleInc
	dec d
	dec e
	MacroPrnByteMaskedDoubleInc
	
	ld sp,ix
	ret
;}

;печать для Y=2
PrnSSY2Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(260 + 160 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	;вправо
	MacroPrnByteMaskedDoubleInc
	dec d
	inc e
	MacroPrnByteMaskedDoubleInc
	
	inc d


	;влево
	MacroPrnByteMaskedDoubleInc
	dec d
	dec e
	MacroPrnByteMaskedDoubleInc
	
	inc d

_1PrnSSY2Znak0
	;вправо
	MacroPrnByteMaskedDoubleInc
	dec d
	inc e
	MacroPrnByteMaskedDoubleInc
	
	ld sp,ix
	ret	
;}

;окончание печати для Y=2
PrnSSY2Znak1;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	inc e

	jr _1PrnSSY0Znak0
;}

;печать для Y=4
PrnSSY4Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(269 + 269 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl
	
	jr _2PrnSSY0Znak0
;}

;окончание печати для Y=4
PrnSSY4Znak1 = PrnSSY4Znak0

;печать для Y=6
PrnSSY6Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(171 + 356 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jr _1PrnSSY2Znak0
;}


;окончание печати для Y=6 клиппинг слева 1 знак
PrnSSLeft1ClipY6Znak1 ;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jr _3PrnSSLeft1ClipY0Znak0
;}

;печать клиппинг слева 2 знака
PrnSSLeft2Clip ;{
 	;ничего печатать не надо, т.к. спрайт уже далеко за левым краем экрана
	pop hl	;адрес спрайта
	pop hl	;адрес экрана
	pop hl	;сохраненный sp
	ret 	
;}

;печать для Y=0 клиппинг слева 1 знак
PrnSSLeft1ClipY0Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(279 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	pop bc
	;вправо
	MacroPrnByteMaskedDoubleInc
	
	inc d

_3PrnSSLeft1ClipY0Znak0
	;влево
	MacroPrnByteMaskedDoubleInc
	
	inc d


	pop bc
_2PrnSSLeft1ClipY0Znak0
	pop bc
	;вправо
	MacroPrnByteMaskedDoubleInc
	
	inc d

_1PrnSSLeft1ClipY0Znak0
	;влево
	MacroPrnByteMaskedDoubleInc
	
	ld sp,ix
	ret
;}

;печать для Y=2 клиппинг слева 1 знак
PrnSSLeft1ClipY2Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(232 + 105 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	pop bc
	
	;вправо
	MacroPrnByteMaskedDoubleInc
	
	inc d

	;влево
	MacroPrnByteMaskedDoubleInc
	
	inc d
	pop bc

_1PrnSSLeft1ClipY2Znak0
	pop bc
	;вправо
	MacroPrnByteMaskedDoubleInc
	
	ld sp,ix
	ret	
;}

;окончание печати для Y=2 клиппинг слева 1 знак
PrnSSLeft1ClipY2Znak1;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jr _1PrnSSLeft1ClipY0Znak0
;}

;печать для Y=4 клиппинг слева 1 знак
PrnSSLeft1ClipY4Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(177 + 177 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl
	
	jr _2PrnSSLeft1ClipY0Znak0
;}

;окончание печати для Y=4 клиппинг слева 1 знак
PrnSSLeft1ClipY4Znak1 = PrnSSLeft1ClipY4Znak0

;печать для Y=6 клиппинг слева 1 знак
PrnSSLeft1ClipY6Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(130 + 219 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jr _1PrnSSLeft1ClipY2Znak0
;}


;окончание печати для Y=6 клиппинг справа 1 знак
PrnSSRight1ClipY6Znak1 ;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jr _3PrnSSRight1ClipY0Znak0
;}

;печать для Y=0 клиппинг справа 1 знак
PrnSSRight1ClipY0Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(289 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	;вправо
	MacroPrnByteMaskedDoubleInc
	inc d

	pop bc	

_3PrnSSRight1ClipY0Znak0
	pop bc
	;влево
	MacroPrnByteMaskedDoubleInc
	inc d


_2PrnSSRight1ClipY0Znak0
	;вправо
	MacroPrnByteMaskedDoubleInc
	pop bc
	
	inc d

_1PrnSSRight1ClipY0Znak0
	pop bc
	;влево
	MacroPrnByteMaskedDoubleInc
	
	ld sp,ix
	ret
;}

;печать для Y=2 клиппинг справа 1 знак
PrnSSRight1ClipY2Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(222 + 115 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	
	;вправо
	MacroPrnByteMaskedDoubleInc
	pop bc
	
	inc d

	pop bc
	;влево
	MacroPrnByteMaskedDoubleInc
	
	inc d

_1PrnSSRight1ClipY2Znak0
	;вправо
	MacroPrnByteMaskedDoubleInc
	
	ld sp,ix
	ret	
;}

;окончание печати для Y=2 клиппинг справа 1 знак
PrnSSRight1ClipY2Znak1;{
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jr _1PrnSSRight1ClipY0Znak0
;}

;печать для Y=4 клиппинг справа 1 знак
PrnSSRight1ClipY4Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(187 + 187 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl
	
	jr _2PrnSSRight1ClipY0Znak0
;}

;окончание печати для Y=4 клиппинг справа 1 знак
PrnSSRight1ClipY4Znak1 = PrnSSRight1ClipY4Znak0

;печать для Y=6 клиппинг справа 1 знак
PrnSSRight1ClipY6Znak0 ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(120 + 229 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl

	jr _1PrnSSRight1ClipY2Znak0
;}


;------------------------------------------
;H спрайт (выводятся только в Y=0 знакостроки)
;без маски обыкновенный построчный спрайт шириной 2
;-----------------------------------------
PrnHS ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(261 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp	;14
	ld sp,hl
	ex de,hl

	pop de
	ld (hl),e
	inc l
	ld (hl),d
	inc h
	ld (hl),d
	dec l
	ld (hl),e
	inc h

	pop bc
	ld (hl),c
	inc l
	ld (hl),b
	inc h
	ld (hl),b
	dec l
	ld (hl),c
	inc h

	;pop de
	ld (hl),e
	inc l
	ld (hl),d
	inc h
	ld (hl),d
	dec l
	ld (hl),e
	inc h

	;pop bc
	ld (hl),c
	inc l
	ld (hl),b
	inc h
	ld (hl),b
	dec l
	ld (hl),c
	
	ld sp,ix	;10
	ret
;}

PrnHSLeft1Clip ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(173 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl
	ex de,hl

	pop de
	ld (hl),d
	inc h
	ld (hl),d
	inc h

	pop bc
	ld (hl),b
	inc h
	ld (hl),b
	inc h

	;pop de
	ld (hl),d
	inc h
	ld (hl),d
	inc h

	;pop bc
	ld (hl),b
	inc h
	ld (hl),b
	
	ld sp,ix
	ret
;}

PrnHSRight1Clip ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	;увеличиваем сквозной счетчик
	ex af,af'
	add a,(173 + 10)/BEEP_SFX_TIMER_TACTS_KOEF
	ex af,af'
	endif
	pop hl	;адрес спрайта
	pop de	;адрес экрана
	pop ix	;сохраненный sp
	ld sp,hl
	ex de,hl

	pop de
	ld (hl),e
	inc h
	ld (hl),e
	inc h

	pop bc
	ld (hl),c
	inc h
	ld (hl),c
	inc h

	;pop de
	ld (hl),e
	inc h
	ld (hl),e
	inc h

	;pop bc
	ld (hl),c
	inc h
	ld (hl),c
	
	ld sp,ix
	ret
;}

;---------------------------------------------------
;TorpedoSprite
;---------------------------------------------------
;печать торпеды
ClearTSRight1Clip ;{
	pop de	;адрес спрайта
	pop hl	;адрес экрана

_1ClearTSRight1Clip
	inc de	;пропускаем взрывчасть
	
	MacroPrnByteDEXorHL
	ret
;}

ClearTS ;{
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	inc de	;пропускаем взрывчасть
	
	MacroPrnByteDEXorHL

	inc de
	inc l
	jr _1ClearTSRight1Clip	
;}

PrnTS ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	pop hl	;адрес экрана
	
	ld a,(de)	;взрывчасть
	and (hl)
	or c
	ld c,a
	inc de

	MacroPrnByteDEXorHL	;сам спрайт

	inc de
	inc l
	
	jr _1PrnTSRight1Clip
;}

PrnTSRight1Clip ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	pop hl	;адрес экрана
_1PrnTSRight1Clip	
	ld a,(de)	;взрывчасть
	and (hl)
	or c
	ld c,a

	inc de
	MacroPrnByteDEXorHL

_2PrnTSRight1Clip
	ld l,b		;адрес объекта на 4
	ld h,high ObjectData
	ld (hl),c	;параметр
	ret
;}

;---------------------------------------------------
;BubbleSprite
;---------------------------------------------------
;печать пузырьков


TestBSUpRight ;{
	;проверяем коллизию верхней строки
	inc l
;}	

TestBSUp	;{
	ld a,(hl)
	dec l
	inc h
	or a
	ret z
	;взводим бит 0
	set BUBBLE_SPRITE_BIT_COLLISION_UP,c
	ret
;}

TestBSDownRight ;{
	;проверяем коллизию верхней строки
	inc l
;}	

TestBSDown	;{
	ld a,(hl)
	;dec l
	;inc h
	or a
	ret z
	;взводим бит 1
	set BUBBLE_SPRITE_BIT_COLLISION_DOWN,c
	ret
;}


PrnBSY4Znak1 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	push bc

	inc l
	ld b,2
	call PrnLineLeft

	call TestBSDown

	jr _1PrnBSY0Znak0
;}

PrnBSY5Znak0 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	push bc
	call TestBSUpRight
	
	ld b,2
	call PrnLineRight
	jr _1PrnBSY0Znak0
;}

PrnBSY5Znak1 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	push bc

	ld b,3
	call PrnLineRight

	call TestBSDown

	jr _1PrnBSY0Znak0
;}

PrnBSY6Znak0 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	push bc
	call TestBSUpRight
	
	ld b,1
	call PrnLineRight
	jr _1PrnBSY0Znak0
;}

PrnBSY6Znak1 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	push bc

	inc l
	ld b,4
	call PrnLineLeft

	call TestBSDown

	jr _1PrnBSY0Znak0
;}

PrnBSY7Znak0 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	call TestBSUpRight
	ld l,b
	jr _2PrnBSY0Znak0
	
;}

PrnBSY7Znak1 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	push bc
	
	ld b,5
	dec de
	call PrnLineRight

	call TestBSDown
	jr _1PrnBSY0Znak0
;}


;IN:	b - количество линий
PrnLineRight ;{
	;вправо
	MacroPrnByteDEXorHL
	inc l
	inc de
	MacroPrnByteDEXorHL
	inc de

	inc h
	djnz PrnLineLeft
	ret
;}

;IN:	b - количество линий
PrnLineLeft ;{
	;влево
	MacroPrnByteDEXorHL
	inc de
	dec l
	MacroPrnByteDEXorHL
	inc de

	inc h
	djnz PrnLineRight
	ret
;}


PrnBSY0Znak0 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	push bc
	call TestBSUpRight
	
	ld b,5
	call PrnLineRight

	call TestBSDown
_1PrnBSY0Znak0	
	pop af
	
 	;сохраняем с объединением
	ld l,a		;адрес объекта на 4
_2PrnBSY0Znak0	
	ld h,high ObjectData
	ld a,c
	or (hl)
	ld (hl),a
	ret
;}	

PrnBSY1Znak0 = PrnBSY0Znak0


PrnBSY2Znak0 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	push bc
	call TestBSUpRight
	
	ld b,5
	call PrnLineRight
	jr _1PrnBSY0Znak0
;}


PrnBSY2Znak1 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	call TestBSDownRight
	ld l,b
	jr _2PrnBSY0Znak0
;}

PrnBSY3Znak0 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	push bc
	call TestBSUpRight
	
	ld b,4
	call PrnLineRight
	jr _1PrnBSY0Znak0
;}

PrnBSY3Znak1 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	push bc

	ld b,1
	call PrnLineRight

	call TestBSDown

	jr _1PrnBSY0Znak0
;}


PrnBSY4Znak0 ;{
	pop bc	;b - адрес объекта на 4, c = 0
	pop de	;адрес спрайта
	pop hl	;адрес экрана

	push bc
	call TestBSUpRight
	
	ld b,3
	call PrnLineRight
	jr _1PrnBSY0Znak0
;}

ClearBSY0 ;{
	pop de	;адрес спрайта
	pop hl	;адрес экрана
	
	inc h
	ld b,5
	jr Clear2RightBegin
;}

ClearBSY1 = ClearBSY0

ClearBSY2 ;{
	pop de	;адрес спрайта
	pop hl	;адрес экрана
	
	inc h
	ld b,5
	call Clear2RightBegin

	pop hl
	ret
;}

ClearBSY3 ;{
	ld bc,4*256 + 1
	;jr ClearBS
;}

;IN:	b - количество строк 1-й знакостроки
;	c - количество строк 2-й знакостроки
ClearBS;{
	pop de	;адрес спрайта
	pop hl	;адрес экрана
	
	inc h
	call Clear2RightBegin

	pop hl

	ld b,c
	jr Clear2Right
;}

ClearBSY4 ;{
	ld bc,3*256 + 2
	jr ClearBS
;}

ClearBSY5 ;{
	ld bc,2*256 + 3
	jr ClearBS
;}

ClearBSY6 ;{
	ld bc,1*256 + 4
	jr ClearBS
;}


ClearBSY7 ;{
	pop de	;адрес спрайта
	pop hl	;адрес экрана
	
	pop hl

	ld b,5
	jr Clear2RightBegin
;}

Clear2Left ;{
	;влево
	ld (hl),a
	dec l
	ld (hl),a

	inc h

	djnz Clear2Right
	ret
;}	


Clear2RightBegin ;{
	xor a
;}

Clear2Right ;{
	;вправо
	ld (hl),a
	inc l
	ld (hl),a

	inc h

	djnz Clear2Left
	ret
;}	

EndSprites
