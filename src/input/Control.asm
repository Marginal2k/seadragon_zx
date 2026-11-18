	display $, " ", /D, $, "                Размер=", /D, EndControl - $, " Control.zx"
ControlInput ;{
	call ControlScan      ;читаем данные из портов
	ld (ControlByte),a
	ret
;}

;переносит ControlByte в ControlState учитывая неповторяемые клавиши
;т.е. если прошлый опрос был нажат огонь и опять нажали огонь, 
;то в итоге огня не будет 
;OUT:	CARRY - если управленяет робот и его данные закончились
ReadControl ;{
ControlByteOld	= $ + 1
ControlByte	= $ + 2
	ld bc,#0000	;b - new, c - old

	ld a,b
	ld (ControlByteOld),a
	ld a,c

	;для прыжка нужно чтобы огонь был до этого отпущен
	and CONTROL_FIRE|CONTROL_SOUND|CONTROL_ABORT|CONTROL_PAUSE
	cpl
	and b

	ld (ControlState),a	

	bit VARIABLES_FLAGS_BIT_DEMO,(iy + IDX_VARIABLES_FLAGS)
	ret z
;}

;Затирает ControlState данными управления роботом
;OUT:	CARRY - если данные закончились или нажата любая клавиша
ReadRobotControl ;{
	call KeyboardScan
	ld b,a
	ld a,(ControlByte)
	or b
	jr nz,_3ReadRobotControl	;что-то нажали

RobotControlDataPtr = $ + 1	
	ld hl,#0000
	if RobotControlDataPtr >= #C000
		assert 0
		display "Ошибка! Переменная RobotControlDataPtr находится не в основной памяти"
	endif
	ld b,(hl)	;Байт контрола
	inc hl
	ld a,(hl)	;Байт повторений
	or a
	jr z,_3ReadRobotControl	;данные закончились
RobotControlDataCounter = $ + 1
	ld a,#00
	if RobotControlDataCounter >= #C000
		assert 0
		display "Ошибка! Переменная RobotControlDataCounter находится не в основной памяти"
	endif
	cp (hl)
	jr z,_1ReadRobotControl	;переходим на след.
	
	;увеличиваем счетчик
	inc a
	ld (RobotControlDataCounter),a

_2ReadRobotControl	
	;сохраняем в ControlState
	ld a,(ControlState)
	and #FF xor ((1<<CONTROL_BIT_RIGHT) | (1<<CONTROL_BIT_LEFT) | (1<<CONTROL_BIT_DOWN) | (1<<CONTROL_BIT_UP) | (1<<CONTROL_BIT_FIRE))
	or b
	ld (ControlState),a
	ret
	
_1ReadRobotControl
	;переходим на след.
	inc hl
	call StartRobotControl
	jr _2ReadRobotControl
	
_3ReadRobotControl	;данные закончились
	scf
	ret	
;}

;инициализирует управление от робота
;IN:	hl - адрес данных для управления
StartRobotControl ;{
	ld (RobotControlDataPtr),hl

	;обнуляем счетчик
	ld a,1
	ld (RobotControlDataCounter),a
	ret
;}

; Подпрограмма чтения данных из портов клавиатуры или джойстика
;OUT:	a - байт состояния нажатий
ControlScan ;{
	ld c,#FE	;младший байт адреса порта
ControlSetup1
	call KeysScan	;или здесь будет KempstonScan или MouseScan

	ld hl,KeysForKempston	;адрес блока данных клавиатуры
	ld d,CONTROL_NUMBER_OF_KEMPSTON_KEYS
	jr ControlTableScan
;}	

;опрос клавиш в зависимости от настроенного адрес таблицы опроса
;число опрашиваемых клавиш = CONTROL_NUMBER_OF_KEYBOARD_KEYS
;IN:	c - #FE
;	(ControlSetup2 + 1) - адрес таблицы для опроса
;OUT:	a - коллектор накопления
;	e - коллектор накопления
;	c - #FE
KeysScan ;{
	ld de,256 * CONTROL_NUMBER_OF_KEYBOARD_KEYS + 0
ControlSetup2
	ld hl,KeysForKeyboard	;или здесь будет KeysForSinclair или KeysForCursor
	jr ControlTableScan	
;}

;Опрос kempston джойстика
;OUT:	a - коллектор накопления
;	e - коллектор накопления
;	c - #FE
KempstonScan ;{
	in a,(31)	;опрашиваем порт джойстика
	and %00011111
	ld e,a		;запоминаем полученные биты
	ret
;}
	
	
;Опрос мыши (вызов драйвера)
;OUT:	a - коллектор накопления (только CONTROL_BIT_FIRE, CONTROL_BIT_SOUND, CONTROL_BIT_ABORT, CONTROL_BIT_PAUSE)
;	e - коллектор накопления (только CONTROL_BIT_FIRE, CONTROL_BIT_SOUND, CONTROL_BIT_ABORT, CONTROL_BIT_PAUSE)
;	c - #FE
;	(COORD)
MouseScan ;{
	call MOUSE
	;register A or (contrb)  = 1B new mouse buttons (D0=right button,D1=left button,D2=middle button) - 0=inactive/1=active button
	and %00000011
	ld e,0
	jr z,_1MouseScan
	ld e,1<<CONTROL_BIT_FIRE
;	rla
;	rla
;	rla
;	;rla
;	and (1<<CONTROL_BIT_FIRE)	; | (1<<CONTROL_BIT_SOUND) | (1<<CONTROL_BIT_ABORT) | (1<<CONTROL_BIT_PAUSE)
;	ld e,a
_1MouseScan
	ld c,#FE	;младший байт адреса порта
	ret
;}	

;IN:	hl - адрес таблицы для опроса
;	e - коллектор накопления
;	c - #FE
;	d - количество клавиш в таблице
;OUT:	a - коллектор накопления
;	e - коллектор накопления
;	c - #FE
;	d - #00
ControlTableScan ;{
	ld b,(hl)	;старший байт адреса порта
	inc hl
	in a,(c)	;читаем из порта
	cpl		;инвертируем биты
	and (hl)	;проверяем конкретный бит
	inc   hl
	jr    z,_3ControlTableScan
	ld    a,(hl)	;если бит установлен, читаем бит, который отвечает за эту клавишу
	or    e		; и объединяем с коллектором
	ld    e,a
_3ControlTableScan
	inc   hl
	dec d
	jr nz,ControlTableScan       ;продолжаем чтение
	ld a,e
	ret
;}

;Сканирует клавиатуру до нажатия чего либо
;OUT:	b - старший байт порта
;	a - маска нажатой клавиши
KeyboardScan ;{
	ld   bc,#FEFE
_2KeyboardScan
	in   a,(c)
	cpl
	and  %00011111
	jr nz,_1KeyboardScan	;что-то нажали
	
	rlc  b
	jr   c,_2KeyboardScan
_1KeyboardScan	
	ld (LastKeyboard),a
	ld (LastPort),bc
	ret
;}

;ждем отпускания
WaitAnyKeyUp;{
	call WaitInterrupt
	call KeyboardScan
	or a
	jr nz,WaitAnyKeyUp
	ret
;}

;OUT:	b - старший байт порта
;	a - маска нажатой клавиши
WaitAnyKey ;{
	;ждем отпускания
	call WaitAnyKeyUp
_1WaitAnyKey
	;ждем нажатия
	call WaitInterrupt
	call ReadControl
	call KeyboardScan
	or a
	ret nz
	ld a,(ControlState)
	or a
	ret nz
	jr _1WaitAnyKey	
;}

;ожидание нажатия любого контрола
WaitAnyControl ;{
	;ждем нажатия
	call ReadControl
	ld a,(ControlState)
	or a
	jr z,WaitAnyControl
	ret
;}

EndControl
