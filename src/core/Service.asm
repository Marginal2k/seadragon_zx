	display $, " ", /D, $, "                Размер=", /D, EndService - $, " Service.zx"

;Вызвать процедуру DE в странице a
;По окончании восстановить страницу которая была до этого
;Изменяет bc
ProcedureInPage ;{
	ld b,a
CurrentPage	= $ + 1
	ld a,#00
	if CurrentPage >= #C000
		assert 0
		display "Ошибка! Переменная CurrentPage находится не в основной памяти"
	endif
	push af
	ld a,b
	call SaveAndSetPage
	
	ld (_1Procedure + 1),de
_1Procedure
	call #0000
	
	pop af
	;jr SaveAndSetPage
;}

;IN:	a - значение для вывода в порт
SaveAndSetPage ;{
	if $ >= #C000
		assert 0
		display 'Процедура переключения страниц находится не в основной памяти'
	endif	
	ld (CurrentPage),a
;}

SetPage ;{
	if $ >= #C000
		assert 0
		display 'Процедура переключения страниц находится не в основной памяти'
	endif	
	ld bc,#7FFD
	out (c),a
	ret	
;}

ClearScreen ;{
;	DI
;	ld (RestoreSPAndReturn+1),sp
;	ld hl,#5B00
;	ld sp,hl
;	ld h,l
;	ld bc,(6912)/2 + 256
;_1ClearScreen
;	push hl
;	dec c
;	jr nz,_1ClearScreen
;	djnz _1ClearScreen
;	jp RestoreSPAndReturn

;	ld de,16385
;	ld hl,16384
;	ld bc,6911
;	ld (hl),l
;	ldir

	;от #5AFF вниз до #4000 (раньше - пока байт пишется, то есть до ПЗУ; на Next
	;в #2000-#3FFF ОЗУ с музыкальной страницей - стирать её нельзя)
	ld hl,#5AFF
_1ClearScreen
	ld (hl),0
	dec hl
	bit 6,h
	jr nz,_1ClearScreen
	ret
;}

;процедура деления по модулю
;вместе с процедурой вызова ;
;рандомайзера. на входе в А
;указываешь максимальное число диапазона
;в котором нужно получить рнд.
;на выходе рнд от нуля до макс..
rand_ ;{
	LD      D,0
	LD      BC,(rnd)
	LD      H,C
	LD      L,#FD
	LD      A,B
	OR      A
	SBC     HL,BC
	SBC     A,D
	SBC     HL,BC
	SBC     A,D
	LD      E,A
	SBC     HL,DE
	JR      NC,r1
	INC     HL
r1	LD      (rnd),HL
	RET
rnd	DW      0
	
DivMod16	LD      A,16	;DE / BC: DE = quotient, HL = remainder
	LD      HL,0
m0	RL      E
	RL      D
	RL      L
	RL      H
	SBC     HL,BC
	JR      NC,m1
	ADD     HL,BC
m1	CCF
	DEC     A
	JR      NZ,m0
	RET
;}

;A=range - число будет в границах от 0 до range-1
;OUT:	CARRY сброшен
;	ZERO взведен если результат = 0
Random ;{
	push bc
	push de
	push hl
	push af
	call rand_
	pop af
	ld c,a
	ld b,0
	ex de,hl
	call DivMod16
	ld a,l
	pop hl
	pop de
	pop bc
	or a
	ret 
;}

;возврат с восстановлением стека
RestoreSPAndReturn ;{
	ld sp,#0000	
;EnableInterruptsAndReturn
	EI
	ret
;}

PrnDigit ;{
	and %00001111
	add a,"0"
;}

;IN:	a - символ
;	(LastCharAddr) - адрес экрана
;OUT:	(LastCharAddr) - адрес экрана след символа
PrnChar ;{
	push bc
	push de
	push hl
	
	;расчитываем адрес данных символа
	ld h,#00
	ld l,a
	add hl,hl
	add hl,hl
	add hl,hl	;*8
	ld de,(23606)
	add hl,de
        ex de,hl
;Адрес экрана последнего напечатанного символа        
LastCharAddr	= $ + 1
        ld hl,#0000
	if LastCharAddr >= #C000
		assert 0
		display "Ошибка! Переменная LastCharAddr находится не в основной памяти"
	endif
        inc l
        ld (LastCharAddr),hl
        dec l
	
	ld b,8
_1PrnChar	
	ld a,(de)
	inc e
	ld (hl),a
	inc h
	djnz _1PrnChar
	
	pop hl
	pop de
	pop bc
	ret
;}


PrnDoubleDigit ;{
	and %00001111
	add a,"0"
;}

;IN:	a - символ
;	(LastCharAddr) - адрес экрана
;OUT:	(LastCharAddr) - адрес экрана след символа
PrnDoubleChar ;{
	push bc
	push de
	push hl
	ld h,#00
	ld l,a
	add hl,hl
	add hl,hl
	add hl,hl	;*8
	ld de,(23606)
	add hl,de
        ex de,hl
        
        ld hl,(LastCharAddr)
        inc l
        inc l
        ld (LastCharAddr),hl
        dec l
	
	ld b,8
_1PrnDoubleChar	
	ld a,(de)
	inc e
	push de
	ld c,a
	
	dup 4
	rla
	rl e
	rl c
	rl e
	edup

	dup 4
	rla
	rl d
	rl c
	rl d
	edup
	
	ld (hl),d
	dec l
	ld (hl),e
	inc l
	inc h
	pop de
	djnz _1PrnDoubleChar
	
	pop hl
	pop de
	pop bc
	ret
;}
	
;IN:	hl - адрес экрана атрибутов
;	a - атрибут
;	b - сколько раз
PrnAtr ;{
	ld (hl),a
	inc l
	djnz PrnAtr	;=23
	ret
;}

_1PrnString ;код 22 - установка адреса экрана ;{
	inc hl
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld (LastCharAddr),de
;}

;Печать строки с разбором собственных управляющих символов
;Конец строки #00
;IN:	hl - адрес на конец строки (на #00)
PrnString ;{
	ld a,(hl)
	or a
	ret z
	
	cp 22
	jr z,_1PrnString
	
	call PrnChar
	inc hl
	jr PrnString
;}

_1PrnDoubleString ;код 22 - установка адреса экрана ;{
	inc hl
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld (LastCharAddr),de
;}
;Печать строки с разбором собственных управляющих символов
;Конец строки #00
;IN:	hl - адрес строки
PrnDoubleString ;{
	ld a,(hl)
	or a
	ret z
	
	cp 22
	jr z,_1PrnDoubleString
	
	call PrnDoubleChar
	inc hl
	jr PrnDoubleString
;}

;печатает число, хранящееся в двоично-десят виде
;Печать начинается со старшей цифры байта
;IN:	b  - число цифр/2 = число байт
;	de - адрес старшего байта числа
PrnDoubleNumberHigh ;{
;_1PrnNumber
	;расчитываем старшую цифру
	ld a,(de)
	rra
	rra
	rra
	rra
	call PrnDoubleDigit
;}

;печатает число, хранящееся в двоично-десят виде
;Печать начинается с младшей цифры байта
;IN:	b  - число цифр/2 = число байт
;	hl - адрес старшего байта числа
PrnDoubleNumberLow ;{
	;расчитываем младшую цифру
	ld a,(de)
	call PrnDoubleDigit
	
	dec de
	djnz PrnDoubleNumberHigh
		
	ret
;}

;печатает число, хранящееся в двоично-десят виде
;Печать начинается со старшей цифры байта
;IN:	b  - число цифр/2 = число байт
;	de - адрес старшего байта числа
PrnNumberHigh ;{
;_1PrnNumber
	;расчитываем старшую цифру
	ld a,(de)
	rra
	rra
	rra
	rra
	call PrnDigit
;}
;печатает число, хранящееся в двоично-десят виде
;Печать начинается с младшей цифры байта
;IN:	b  - число цифр/2 = число байт
;	hl - адрес старшего байта числа
PrnNumberLow ;{
	;расчитываем младшую цифру
	ld a,(de)
	call PrnDigit
	
	dec de
	djnz PrnNumberHigh
		
	ret
;;}

;добавляет к очкам плату за объект
;IN:	a - тип объекта
;	(Level)
AddToScoreObject ;{
	push bc
	push de
	push hl

	or a
	rra
	rra	;/4 Гасить старшие биты в данном случае не нужно, т.к. тип объекта чётен 8
	
        ld hl,ObjectScore - TYPE_OBJECT_MINE_FLOAT / 4	;За объекты до TYPE_OBJECT_MINE_FLOAT очки не хранятся
        add a,l
        ld l,a
        ld e,(hl)
        inc l
	ld d,(hl)	;плата/2 на 1 уровне

	call AddToScore

	pop hl
        pop de
        pop bc
        ret
;}

;добавляет к очкам величину de и печатает их
;IN:	(Level)
AddToScore ;{
	;Если управление от мыши, то счёт не ведется
	ld a,(ControlDevice)
	cp CONTROL_DEVICE_MOUSE
	ret z
	;Если хоть раз вошли в режим неуязвимости, то счёт не ведётся
	bit VARIABLES_HIGH_FLAGS_BIT_DISABLE_SCORE,(iy + IDX_VARIABLES_HIGH_FLAGS)
	ret nz
	
	push bc
	push hl	
	
	;Прибавляем к de цифру уровня*de
	call MulLevelDE

	;суммируем de в числу (Score1UP)
	ld hl,Score1UP
	call SumDE

	push hl
	;проверяем на призовую жизнь
	;Для этого сравниваем (Score1UP) с ранее расчитанным пороговым значением (NextScoreForLive)
	ld de,NextScoreForLive + 3
	call CompareNumbers
	jr nc,_3AddToScore

	;Расчитываем следующее значение порога
	call CalculateNextScoreForLive
	
	inc (iy + IDX_VARIABLES_LIVES_1UP)
	ld a,SOUND_EFFECT_EVENT_LEVEL_START
	call SoundEffectEvent
	call PrnLives

_3AddToScore
	pop hl

	call PrnScore
	pop hl
	pop bc 
	ret
;}

;Запоминает текущий результат в (LastScore1UP)
;сравнивает текущий результат с (HiScore)
;и присваеивает (HiScore) в случае побития
OperateHiScoore ;{
	;Запоминаем
	ld de,LastScore1UP
	ld hl,Score1UP
	ld bc,4
	push bc
	ldir

	dec hl
	ld de,HiScore+3
	push de
	push hl
	call CompareNumbers
	pop hl
	pop de
	;ld bc,4
	pop bc
	ret nc
	lddr 
	ret 
;}

;Копирует последний результат в текущий
SetLastScore ;{
	ld hl,LastScore1UP
	ld de,Score1UP
	ld bc,4
	ldir
	ret
;}

;IN:	hl - указатель (на старший байт) числа1
;	de - указатель (на старший байт) числа2
;CARRY-если число1 больше или равно числа2
CompareNumbers ;{
        LD B,4
        ;сравниваем последовательно начиная со старших байтов числа
_1CompareHiScoore
        LD A,(DE)
        CP (HL)
        RET NZ
        DEC HL
        DEC DE
        DJNZ _1CompareHiScoore
        ;AND A
        scf
        RET 
;}

ScrollWindow ;{
	ld de,ScrollWindowFast
	ld a,#10 | AY_SOUND_PAGE
	jp ProcedureInPage
;}

;суммируем de в числу (hl)
;OUT:	hl - указывает на старший байте числа
SumDE ;{
	ld a,e
	add a,(hl)
	daa
	ld (hl),a
	inc hl

	ld a,d
	adc a,(hl)
	daa
	ld (hl),a
	inc hl
	
	ld a,b	;0
	adc a,(hl)
	daa
	ld (hl),a
	inc hl

	ld a,b	;0
	adc a,(hl)
	daa
	ld (hl),a
	ret
;}

;Прибавляем к de цифру уровня*de
MulLevelDE ;{
;уровень сложности
Level	= $ + 1
	ld b,#01
	if Level >= #C000
		assert 0
		display "Ошибка! Переменная Level находится не в основной памяти"
	endif
	ld h,d
	ld l,e

;суммирует к DE HL. результат - в DE
;операнды и результат в двоично-десятичной системе
_1AddToScore
	ld a,e
	add a,l
	daa
	ld e,a
	ld a,d
	adc a,h
	daa
	ld d,a
	djnz _1AddToScore
	ret
;}

;Обнуляет текущий результат
Init1UP ;{
	bit VARIABLES_FLAGS_BIT_INVISIBILITY,(iy + IDX_VARIABLES_FLAGS)
	jr nz,Init1UPWithoutCheat
	res VARIABLES_HIGH_FLAGS_BIT_DISABLE_SCORE,(iy + IDX_VARIABLES_HIGH_FLAGS)
Init1UPWithoutCheat
	ld hl,#0000
	ld (Score1UP),hl
	ld (Score1UP + 2),hl
	ld (NextScoreForLive),hl
	ld (NextScoreForLive + 2),hl	
	;ld de,HALF_SCORE_FORE_LIVE
	;ret
;}

;Расчитываем следующее значение порога (NextScoreForLive)
CalculateNextScoreForLive ;{
	ld de,HALF_SCORE_FORE_LIVE
	;Прибавляем к de цифру уровня*de
	call MulLevelDE
	
	;суммируем de в числу (Score1UP)
	ld hl,NextScoreForLive
	jp SumDE
;}

EndService
