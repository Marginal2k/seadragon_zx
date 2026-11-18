; General Sound detection (procedure supplied by the project maintainer;
; tested on many devices over the years).
;   1. reset the status bits, then twice: set the data bit via the data port
;      and check it in the status port, clear it with command 0 and check that
;      both bits dropped (GS_DETECT_TRIES attempts);
;   2. command #10 (read any port): port 3 is read back twice, #AA and #55.
; Needs interrupts enabled (uses HALT).
;
; OUT:	a = 1<<VARIABLES_SOUND_DEVICE_BIT_GS, NZ - GS present
;	a = 0, Z - no GS

GS_SD		= #B3		;порт данных GS
GS_SC		= #BB		;порт команд/состояния GS
GS_WAIT_HALTS	= 3		;длительность WAIT10 в прерываниях (как в исходной процедуре)
;Число попыток. В исходной процедуре 200 (~11 с: ждать GS, который только что
;включили и который ещё загружает свою прошивку). Загрузчик работает через
;несколько секунд после старта машины, GS к этому времени готов, а без GS каждая
;попытка - 6 кадров ожидания: 10 попыток - около 1.2 с.
GS_DETECT_TRIES	= 10

DetectGS
	ei
	sub a
	out (GS_SC),a		;сброс data bit, command bit
	call GsWait10

	ld b,GS_DETECT_TRIES
_1DetectGS
	push bc
	call GsBitsTest
	pop bc
	jr z,_2DetectGS		;установка и сброс статус-битов дважды отработали - проверяем дальше
	djnz _1DetectGS
	xor a			;так и не отработало - GS нет
	ret

_2DetectGS
	call GsCheck
	inc e			;E=FF - GS есть
	jr nz,_3DetectGS
	ld a,1<<VARIABLES_SOUND_DEVICE_BIT_GS
	or a
	ret
_3DetectGS
	xor a
	ret

;Проверка на работоспособность GS
;OUT:	E=FF - GS есть
GsCheck
	ld a,#10		;команда чтения из любого порта, читаем порт 3
	ld de,#03FD		;E=#FD..#FF
	ld hl,#AA55
	ld bc,GS_SD
	out (c),d		;OUT 3
	out (GS_SC),a
	call GsWait10
	out (c),h
	call GsWait10
	in a,(c)
	cp h
	jr nz,_1GsCheck
	inc e
_1GsCheck
	out (c),d		;OUT 3
	ld a,#10
	out (GS_SC),a
	call GsWait10
	out (c),l
	call GsWait10
	in a,(c)
	call GsWait10
	cp l
	ret nz
	inc e
	ret

;OUT:	Z - биты дважды установились и сбросились
GsBitsTest
	call GsBits1
	ret nz			;NZ - биты не отработали
GsBits1
	out (GS_SD),a		;ставим data bit (#80)
	call GsWait10
	in a,(GS_SC)		;читаем data bit
	and #80
	cp #80
	ret nz			;бит не установлен - выход с NZ
	sub a
	out (GS_SC),a		;команда сброса битов
	call GsWait10
	in a,(GS_SC)
	and #81
	ret			;NZ - биты установлены (неверно), Z - сбросились

GsWait10
	push bc
	ld b,GS_WAIT_HALTS
_1GsWait10
	halt
	djnz _1GsWait10
	pop bc
	ret
