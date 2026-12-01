;Отправка команд General Sound (вызываются из Sound.asm: GsSample, GsStop, GsPos).
;Перед командой ждём, пока GS примет предыдущую (бит 0 порта #BB): иначе
;команда, посланная сразу после другой (например, остановка музыки #32 сразу
;после эффекта #39), может потеряться - так было и в релизе 2010 года.

;IN:	a - данные (порт #B3), c - команда (порт #BB), на стеке - bc вызывающего
GsSend ;{
	call GsWait
	out (179),a
	ld a,c
	out (187),a
	pop bc
	ret
;}

;IN:	a - команда без данных
;OUT:	a сохраняется
GsCmd ;{
	call GsWait
	out (187),a
	ret
;}

;Ждёт, пока GS заберёт команду, но не дольше ~40 мс (GS завис - игра идёт дальше).
;Регистры сохраняются.
GsWait ;{
	push af
	push bc
	ld bc,#0010
_1GsWait
	in a,(187)
	rrca
	jr nc,_2GsWait
	djnz _1GsWait
	dec c
	jr nz,_1GsWait
_2GsWait
	pop bc
	pop af
	ret
;}
