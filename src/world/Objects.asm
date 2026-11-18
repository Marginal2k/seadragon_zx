	display $, " ", /D, $, "                Размер=", /D, EndObjects - $, " Objects.zx"
ClearObjectData ;{
	ld hl,ObjectData
	xor a
_1ClearObjectData	
	ld (hl),a
	inc l
	jr nz,_1ClearObjectData
	ret
;}

;IN:	bc - XY подлодки
CreateSubmarine ;{
	;устанавливаем мышь
	ld l,b	;L=new X-axis
	ld h,c	;H=new Y-axis
	call KOREKCE
	;устанавливаем параметры и вызываем процедуру создания объекта
	ld a,TYPE_OBJECT_SUBMARINE	;тип объекта (0, 4, 8...)
	ex af,af'
	ld a,c
	ld c,b	;X
	ld b,0	;флаги
	ld d,a	;Y
	ld e,b	;==0 параметр
	ld hl,SubmarineData	;адрес, где нужно создать
	jp CreateObject
;}

;добавляет объекты в массив ObjectData при достижении X ландшафта
ObjectsForward ;{
;текущий указатель на объекты в ландшафте
PtrObjectsLandscape	= $ + 1
	ld hl,#0000
	if PtrObjectsLandscape >= #C000
		assert 0
		display "Ошибка! Переменная PtrObjectsLandscape находится не в основной памяти"
	endif	
	ld a,(ScreenXLo)

_1ObjectsForward
	cp (hl)
	ret nz

	push af

	inc l	;встали на тип объекта

	ld b,(hl)	;тип объекта
	inc l
	ld d,(hl)	;Y
	inc l
	ld e,(hl)	;параметр
	inc hl
	xor a
	ex af,af'
	;ld a,b
	;ld bc,256 - 1	;флаги, X
	ld a,(LandscapeSpeed)
	neg
	ld c,a	 ;X
	ld a,b
	ld b,0	;флаги
	
	push hl
	call CreateObjectBeforeObject
	pop hl
	ld (PtrObjectsLandscape),hl
	pop af
	jr _1ObjectsForward
;}

;прокручивает объекты вхолостую при достижении X ландшафта
;IN:	(ScreenXLo)
;	(PtrObjectsLandscape)
ObjectsSkip ;{
	ld hl,(PtrObjectsLandscape)
	ld a,(ScreenXLo)

_1ObjectsSkip
	cp (hl)
	ret nz

	inc l
	inc l
	inc l
	inc hl
	ld (PtrObjectsLandscape),hl
	jr _1ObjectsSkip
;}

;возвращает адрес свободного места до объекта [a]
;поиск ведется с места перед объектом к началу ObjectData
;IN:	a - адрес объекта, перед которым ищется место
;OUT:	carry - нет места
GetFreeSpaceBeforeObject ;{
	sub OBJECT_SIZE
	ld l,a
;}

;IN:	l - адрес объекта, с которого начинается поиск свободного места
;OUT:	carry - нет места	
GetFreeSpace ;{
	ld h,high ObjectData

_1GetFreeSpace	
	ld a,(hl)
	or a
	ret z	;нашли!
	ld a,l
	sub OBJECT_SIZE
	ret c
	ld l,a
	jr _1GetFreeSpace
;}

;;возвращает адрес свободного места до объекта [a], но после объетка [h]
;;поиск ведется с места перед объектом к началу ObjectData
;;IN:	a - адрес объекта, перед которым ищется место
;;	h - адрес объекта, после которого ищется место
;;OUT:	carry - нет места
;GetFreeSpaceBeforeAfterObjects ;{
;	push hl
;	call GetFreeSpaceBeforeObject
;	jr c,_1GetFreeSpaceBeforeAfterObjects
;	
;	;проверим условие размещения в массиве
;	pop af
;	cp l
;	ccf
;	ret
;	
;_1GetFreeSpaceBeforeAfterObjects
;	pop hl
;	ret	
;;}

;Создает объект перед объектом [a], но после объекта [h]
;IN:
;	a' - тип объекта
;	b - флаги
;	c - X
;	d - Y
;	e - параметр
;	h - адрес объекта, после которого ищется место
;	l - адрес объекта, с которого начинается поиск свободного места
;OUT:	carry - нет места
CreateObjectBeforeAfterObjects ;{
	push hl
	;находим адрес свободного места
	call GetFreeSpace	;hl
	jr c,_1CreateObject	;вообще нет места. Снимаем пару со стека и выходим
	
	;проверим условие размещения после объекта [h]
	pop af
	cp l
	jr c,CreateObject
	scf
	ret
;}

;Создает объект перед объектом [a]
;IN:
;	a - тип объекта
;	a' - адрес объекта, перед которым нужно создать
;	b - флаги
;	c - X
;	d - Y
;	e - параметр
;OUT:	hl - указывает на объект
;	carry - объект не создан. Нет места
CreateObjectBeforeObject ;{
	ex af,af'
	;находим адрес свободного места
	call GetFreeSpaceBeforeObject	;hl
	ret c
;}

;Создает объект в адресе [l]
;не изменяет переменную количество повторов спрайта по вертикали
;IN:
;	a' - тип объекта
;	b - флаги
;	c - X
;	d - Y
;	e - параметр
;	hl - адрес, где нужно создать
;OUT:	hl - указывает на объект
CreateObject ;{
	;ld h,high ObjectData		;hl - полный адрес
	ex af,af'
	push hl
	ld (hl),a	;тип объекта
	inc l
	ld (hl),c	;X
	inc l
	ld (hl),b	;флаги
	inc l
	ld (hl),e	;параметр
	inc l
	ld (hl),d	;Y
_1CreateObject	
	pop hl
	or a
	ret
;}

;IN:	a' - адрес объекта
ReplaceWithEmptyObject ;{
	ex af,af'
	ld l,a
	ld a,TYPE_OBJECT_EMPTY
	ld e,1
;}

;Заменяет объект новым
;IN:	l - адрес объекта
;	a - тип объекта, который будет
;	e - параметр
;OUT:	hl - на 3
;	a' - не меняет
ReplaceWithNewObject ;{
	ld h,high ObjectData	;hl - адрес объекта
	ld (hl),a
	inc l	;на 1
	inc l	;на 2
	inc l	;на 3

	;параметр
	ld (hl),e
	ret
;}

;вместо объекта вставляем взрыв
;IN:	a' - адрес объекта
;OUT:	a' - не меняет
ReplaceWithExplosionObject ;{
	ld e,OBJECT_EXPLOSION_DURATION
;}	

ReplaceWithExplosionObjectDuration ;{
	ex af,af'
	ld l,a
	ex af,af'


;IN:	l - адрес объекта
;ReplaceWithExplosionObjectHL 
	;заменяем на взрыв
	ld a,d
	and %11111110
	ld d,a	;выравниваем координату, т.к. вывод предусмотрен только на четные линии
	ld a,TYPE_OBJECT_EXPLO	;тип объекта
	jr ReplaceWithNewObject
;}

ObjectShiftDouble ;{
	ld l,DOUBLE_SPRITE_MIN_X + 1
;}

;Сдвигает объект в соответствии со скоростью сдвига экрана
;Если объект уходит за левый край экрана, то удаляет его
;IN:	b - флаги
;	c - X
;	l - допустимая миниальная координата при отрицательном X
;OUT:	NOT CARRY если объект удален
;	b - флаги после приращения
;	c - X после приращения
;	изменяет h
ObjectShift ;{
	ld a,(LandscapeSpeed)
	ld h,a
;}

;Вычитает приращение от координаты X объекта
;IN:	b - флаги
;	c - X объекта
;	h - вычитаемое приращение
;	l - допустимая миниальная координата при отрицательном X
;OUT:	CARRY - если приращение допустимо
;	b - вычисленные флаги
;	c - X прирощенный
;	Если приращение не допустимо, то удаляет объект
ObjectSubXCoordinate ;{
	;делаем приращение X
	ld a,c
	sub h
	ld c,a
	jr nc,_1ObjectSubXCoordinate

	;получилась отрицательная координата X
	set OBJECT_FLAGS_BIT_SIGN_X,b

_1ObjectSubXCoordinate
	scf
	;если координата отрицательная, то проверим ушел ли объект за экран
	bit OBJECT_FLAGS_BIT_SIGN_X,b
	ret z	;успех.

	cp l	;SPRITE_MIN_X + 1
	ccf
	ret c	;успех
	
	;не успех
;}

;Удаляем объект
;IN:	a' - адрес объекта
;OUT:	NOT CARRY
;	hl - на начале объекта
DeleteObject ;{
	ex af,af'
	ld l,a
	ld h,high ObjectData
	xor a
	ld (hl),a
	ret
;}

;Прибавляет приращение к координате X объекта
;;IN:	b - флаги
;	c - X объекта
;	a - прибавляемое приращение
;OUT:	CARRY - если приращение допустимо и выполнено
;	b - вычисленные флаги
;	c - X прирощенный в случае успеха
ObjectAddXCoordinate ;{
	;делаем приращение X
	add a,c
	ccf
	jr c,_2ObjectAddXCoordinate	;успех

	;если координата положительная, то возвращаем успех
	bit OBJECT_FLAGS_BIT_SIGN_X,b
	ret z	;не успех. CARRY уже сброшен
	;получилась положительная координата X
	res OBJECT_FLAGS_BIT_SIGN_X,b
	scf
_2ObjectAddXCoordinate	;успех. CARRY уже взведен
	ld c,a
	ret
;}

;Делает приращение к координате Y объекта
;IN:	d - Y
;	l - минимально допустимая координата Y
;	h - максимально допустимая координата Y
;	a - прибавляемое приращение
;OUT:	CARRY - если приращение допустимо
;	d - Y прирощенный
ObjectYCoordinate ;{
	;делаем приращение Y
	add a,d

	cp l
	jr c,_2ObjectYCoordinate
	
	cp h
	jr nc,_1ObjectYCoordinate

	ld d,a
	ret

_1ObjectYCoordinate
	ld d,h	
	ret

_2ObjectYCoordinate	
	ld d,l
	or a
	ret
;}

;Делает приращение к координате X объекта
;IN:	c - X
;	b - флаги
;	l - допустимая миниальная координата при отрицательном X
;	a - прибавляемое приращение
;OUT:	CARRY - если приращение допустимо
;	c - X прирощенный
;	если приращение не допустимо, то объект удаляется
ObjectXCoordinate ;{
	rla	;знак приращения
	jr c,_4ObjectXCoordinate	;отрицательное

	;приращение положительное
	rra
	call ObjectAddXCoordinate	
	jr nc,DeleteObject
	ret
	
_4ObjectXCoordinate	;отрицательное приращение
	rra
	neg
	ld h,a
	jr ObjectSubXCoordinate
;}

;проверяет точку на попадание в прямоугольник, 
; левая верхняя точка которого задается координатами объекта, который находится по адресу hl
;IN:	c - X точки
;	d - Y точки
;	b - ширина прямоугольника
;	e - высота прямоугольника
;	hl - адрес объекта. (hl + 1) - X объекта, (hl + 4) - Y объекта
;OUT:	NOT CARRY если точка вне прямоугольника
TestCollision ;{
	;Для начала надо бы проверить на отрицательность координаты X объекта
	; но такое встречается достаточно редко, поэтому игнорируем
	;bit 7,(hl)
	;перемещаемся на X
	inc l
	ld a,(hl)	;X прямоугольника
	cp c
	ret nc	;X прямоугольника больше координаты X точки
	add a,b	;прибавляем к X прямоугольника его ширину
	jr c,_1TestCollision	;прямоугольник частично за правым краем экрана, значит X точки попадает в прямоугольник
	cp c
	ccf
	ret nc	;X точки за правым краем прямоугольника

_1TestCollision
	;перемещаемся на Y
	inc l
	inc l
	inc l
	ld a,(hl)	;Y прямоугольника
	dec a
	cp d
	ret nc	;;Y прямоугольника больше координаты Y точки
	add a,e	;прибавляем к Y прямоугольника его высоту
	cp d
	ccf
	ret
;}

;-------------------------------------------------------------------------------
;Обработка объектов и вычисление адреса спрайта
;IN:	a' - адрес объекта
;	c - X
;	b - флаги
;	e - параметр
;	d - Y
;OUT:	hl - адрес спрайта
ProceduresOperateObject

OperateReactor ;{
	;проверяем на уничтожение
	bit OBJECT_FLAGS_BIT_REACTOR_IS_DETONATING,b
	jr nz,_1OperateReactor	;уже детонирует

	call ObjectShiftDouble
	ret nc
	
	bit OBJECT_FLAGS_BIT_DELETE,b
	ret z

	;push de
	;ld de,OBJECT_REACTOR_SCORE
	;call AddToScore
	;pop de	
		
	;создаем объект-детонацию взрывов
	ld e,OBJECT_DETONATION_DURATION
	ld a,TYPE_OBJECT_DETONATION
	call CreateObjectBeforeObject

	ld a,SOUND_EFFECT_EVENT_REACTOR_EXPLOSION
	call nc,SoundEffectEvent

	;Переводим в режим детонации
	set OBJECT_FLAGS_BIT_REACTOR_IS_DETONATING,b
	ld e,OBJECT_REACTOR_DETONATION_DURATION
	;ret
	
	;обрабатываем режим детонации
	;По окончании мультяшки переходим на след. уровень
_1OperateReactor
	dec e
	jr nz,SaveVariablesAndOperateNextObject
	set VARIABLES_FLAGS_BIT_LEVEL_COMPLETE,(iy + IDX_VARIABLES_FLAGS)
;}

SaveVariablesAndOperateNextObject ;{
	;выодить спрайт не нужно. 
	;Просто снимаем адреса переходов	
	;и переходим к обработке следующего
	call OperateObjectSaveVariables
	pop hl
	pop hl
	pop hl
	pop hl
	jp OperateNextObject
;}

OperateSubmarine ;{
	;проверяем на уничтожение
	bit OBJECT_FLAGS_BIT_SUBMARINE_IS_DETONATING,b
	jp nz,_11OperateSubmarine	;уже детонирует

	;воздух
	ld a,d
	cp SUBMARINE_MIN_Y + 1
;воздух
Air	= $ + 1
	ld h,MAX_AIR
	if Air >= #C000
		assert 0
		display "Ошибка! Переменная Air находится не в основной памяти"
	endif
	jr nc,_13OperateSubmarine	;нужно уменьшить

_18OperateSubmarine
	ld a,#00
	add a,AIR_GROW_SPEED
	ld (_18OperateSubmarine + 1),a
	jp nc,_12OperateSubmarine ;прибавляем воздух только на определённых кадрах
	
	;прибавляем воздух
	ld a,h
	;and %11111110
	;inc a	
	add a,low (-MAX_AIR)		;-75
	sbc a,low (-1 - MAX_AIR)	;-1-75	
	cp AIR_WARNING + 1
	call z,ColorAirNormal
	cp AIR_ALARM
	call z,ColorAirWarning

	jr _14OperateSubmarine

;уменьшаем воздух
;IN:	e - воздух
_13OperateSubmarine	
	ld a,#00
	add a,AIR_DECREASE_SPEED	;256/8
	ld (_13OperateSubmarine + 1),a
	jr nc,_12OperateSubmarine ;уменьшаем воздух только на определённых кадрах
	
	ld a,h
	;dec a
	sub 1
	adc a,0
	cp AIR_WARNING
	call z,ColorAirWarning
	;cp AIR_ALARM
	;call z,ColorAirAlarm

_14OperateSubmarine	;сохраняем и печатаем воздух
	ld (Air),a
	or a
	push de
	push bc
	push af
	call PrnAirTail
	pop af
	pop bc
	pop de
	jr z,_10OperateSubmarine	;кончился воздух
	
_12OperateSubmarine
	ld a,e
	or a
	jr z,_19OperateSubmarine	;нет столкновения

_10OperateSubmarine ;{
	bit VARIABLES_FLAGS_BIT_INVISIBILITY,(iy + IDX_VARIABLES_FLAGS)
	jr nz,_19OperateSubmarine

	;переводим подлодку в режим детонации
	ld a,b
	or 1<<OBJECT_FLAGS_BIT_SUBMARINE_IS_DETONATING | OBJECT_SUBMARINE_MASK_FOR_DETONATION_DELAY
	ld b,a
	
	push bc
	push de
	;проверяем 6 точек подлодки
	call TestObjectCollision

	ld a,c
	sub SUBMARINE_WIDTH*8/2	;16
	ld c,a
	call TestObjectCollision

	ld a,c
	add a,SUBMARINE_WIDTH*8	;32
	ld c,a
	call TestObjectCollision

	ld a,d
	add a,SUBMARINE_HEIGHT
	ld d,a
	call TestObjectCollision

	ld a,c
	sub SUBMARINE_WIDTH*8/2	;16
	ld c,a
	call TestObjectCollision

	ld a,c
	sub SUBMARINE_WIDTH*8/2	;16
	ld c,a
	call TestObjectCollision
	
	pop de
	pop bc
	
	;создаем объект-детонацию взрывов
	ld a,d
	and %11111110	;вывод предусмотрен только на четные Y
	ld d,a

	xor a
	ex af,af'
	ld a,TYPE_OBJECT_DETONATION
	ld e,OBJECT_DETONATION_DURATION
	call CreateObjectBeforeObject

	ld a,SOUND_EFFECT_EVENT_SUBMARINE_DETONATE
	jp nc,SoundEffectEvent	
	
	;обрабатываем режим детонации
	;По окончании мультяшки теряем жизнь
_11OperateSubmarine
	dec b
	ld a,b
	and OBJECT_SUBMARINE_MASK_FOR_DETONATION_DELAY
	;ret nz
	jr nz,_16OperateSubmarine
	set VARIABLES_FLAGS_BIT_LOST_LIFE,(iy + IDX_VARIABLES_FLAGS)
	;ret
_16OperateSubmarine	
	jp SaveVariablesAndOperateNextObject
;}

_19OperateSubmarine
	;ld e,0	;параметр
	call CalculateSubmarineCoordinates

	;Подлодка на поверхности?
	push af
	ld a,d
	cp SUBMARINE_MIN_Y
	jr nz, _17OperateSubmarine
	;Подлодка на поверхности.
	;Если прошлая координата Y была не такая же,
	;то инициируем событие высплытия
	cp l
	ld a,SOUND_EFFECT_EVENT_SUBMARINE_EMERGENCE
	call nz,SoundEffectEvent	
_17OperateSubmarine	
	pop af
	ret z	;нет стрелбы

	;Стрельба.
	;выпускаем торпеду
	push bc
	push de
	
	ld a,c
	add a,SUBMARINE_TO_TORPEDO_DELTA_X
	ld c,a	;X

	ld a,d
	add a,SUBMARINE_TO_TORPEDO_DELTA_Y
	ld d,a	;Y

	;ld e,0	;параметр
	ld b,OBJECT_TORPEDO_MAX_COLLISIONS | OBJECT_TORPEDO_MAX_BUBBLES | OBJECT_TORPEDO_DELAY_DELTA	;флаги
	ld a,low TorpedosDataEnd
	ex af,af'
	ld a,TYPE_OBJECT_TORPEDO	;тип объекта (0, 4, 8...)
	call CreateObjectBeforeObject

	ld a,SOUND_EFFECT_EVENT_TORPEDO_LAUNCH
	call nc,SoundEffectEvent
	
	pop de
	pop bc
	ret

;}

;Вычисление координат подлодки в зависимости от контрола
;IN:	d - Y старая
;	c - X старая
;OUT:	d - Y новая
;	c - X новая
;	l - Y старая
;	NOT ZERRO - стрельба
CalculateSubmarineCoordinates ;{
	ld l,d	;запомним Y
	bit VARIABLES_FLAGS_BIT_DEMO,(iy + IDX_VARIABLES_FLAGS)
	jr nz,_11CalculateSubmarineCoordinates
;выбранное управление
ControlDevice = $ + 1
	ld a,#01
	if ControlDevice >= #C000
		assert 0
		display "Ошибка! Переменная ControlDevice находится не в основной памяти"
	endif
	cp CONTROL_DEVICE_MOUSE
	jr z,_5CalculateSubmarineCoordinates

_11CalculateSubmarineCoordinates
	;обработка от байта контрола (ControlState)
	;обрабатываем координаты
	ld a,(ControlState)
	push af	;запомним на стеке байт контрола
	rra
	jr nc,_1CalculateSubmarineCoordinates
	inc c	;X+1
_1CalculateSubmarineCoordinates
	rra
	jr nc,_2CalculateSubmarineCoordinates
	dec c	;X-1
_2CalculateSubmarineCoordinates
	rra
	jr nc,_3CalculateSubmarineCoordinates
	inc d	;Y+1
_3CalculateSubmarineCoordinates
	rra
	jr nc,_4CalculateSubmarineCoordinates
	dec d	;Y-1
_4CalculateSubmarineCoordinates
	
	;проверяем на край
	ld a,c	;X
	cp SUBMARINE_MAX_X
	jr c,_6CalculateSubmarineCoordinates
	ld c,SUBMARINE_MAX_X

_6CalculateSubmarineCoordinates
	cp SUBMARINE_MIN_X
	jr nc,_7CalculateSubmarineCoordinates
	ld c,SUBMARINE_MIN_X

_7CalculateSubmarineCoordinates
	ld a,d	;Y
	cp SUBMARINE_MAX_Y
	jr c,_8CalculateSubmarineCoordinates
	ld d,SUBMARINE_MAX_Y

_8CalculateSubmarineCoordinates
	cp SUBMARINE_MIN_Y
	jr nc,_9CalculateSubmarineCoordinates
	ld d,SUBMARINE_MIN_Y

_9CalculateSubmarineCoordinates
	;проверяем стрельбу
	pop af
	AND 1<<CONTROL_BIT_FIRE
	ret

	;обработка координат от мыши, а стрельбы от (ControlState)
_5CalculateSubmarineCoordinates 
	ld hl,(COORD)	;l - X, h - Y
	ld c,l
	ld l,d
	ld d,h
	bit CONTROL_BIT_FIRE,(iy + IDX_VARIABLES_CONTROL_STATE)
	ret
;}

OperateRock ;{
	ld l,1	;знак приращения и минимальная координата Y
	jr OperateMineOrRock
;}

OperateMineFloat ;{
	ld l,255	;знак приращения и максимальная координата Y
;}


;Обработка обыкновенной мины либо скалы
;IN:	
;	l - знак приращения и минимальная или максимальная координата Y
;	если знак приращения + ,	то	l - минимальная координата Y
		;			иначе	l - максимальная координата Y
OperateMineOrRock ;{
	push hl
	call ObjectShiftDouble
	pop hl
	ret nc

	bit OBJECT_FLAGS_BIT_DELETE,b
	;jp nz,ReplaceWithExplosionObject
	jr nz,_2OperateMineOrRock	;взрываем мину или скалу 

	;проверим параметр
	ld a,e
	or a
	ret z

	;проверим, всплывает ли уже мина?
	bit OBJECT_FLAGS_BIT_MINE_IS_FLOATING,b
	jr nz,_5OperateMineOrRock

	;мина еще не всплывает.
	;Сравним с координатой X подлодки
	ld a,(SubmarineX)

	add OBJECT_MINE_DELTA_X_TO_SUBMARINE_FLOAT_START
	cp c
	ret c

	sub OBJECT_MINE_DELTA_X_TO_SUBMARINE_FLOAT_START + SUBMARINE_MIN_X
	cp c
	ret nc

	;Запускаем случайное число
	ld a,OBJECT_MINE_RANDOM_FLOAT
	call Random
	;or a
	ret nz

_6OperateMineOrRock
	;поплыли вверх
	set OBJECT_FLAGS_BIT_MINE_IS_FLOATING,b
	;определяем что это мина или скала по знаку
	rl l
	sbc a,a
	and SOUND_EFFECT_EVENT_MINE_START - SOUND_EFFECT_EVENT_ROCK_START
	add a,SOUND_EFFECT_EVENT_ROCK_START	
	jp SoundEffectEvent
	
_5OperateMineOrRock
	;мина уже всплывает.
	;изменяем координату Y
	push hl
	ld a,OBJECT_MINE_FLOAT_DELTA_Y	;приращение Y
	ld h,e
	bit 7,l
	jr z,_1OperateMineOrRock
	;меняем местами h и l а также знак приращения
	neg
	ld h,l
	ld l,e
	
_1OperateMineOrRock	
	call ObjectYCoordinate
	pop hl
	ret c	;всё нормально

_2OperateMineOrRock	;взрываем мину или скалу
	;определяем что это было мина или скала по знаку
	rl l
	ld a,SOUND_EFFECT_EVENT_ROCK_EXPLOSION
	jr nc,_3OperateMineOrRock	;скала

	;Мина.
	;Определим. Мина взрывается над водой?
	ld a,d	;Y
	cp MINE_MIN_Y + 1
	ld a,SOUND_EFFECT_EVENT_OVERWATER_EXPLOSION;
	jr c,_3OperateMineOrRock	;над водой
	ld a,SOUND_EFFECT_EVENT_UNDERWATER_EXPLOSION	
_3OperateMineOrRock	
	call SoundEffectEvent
	jp ReplaceWithExplosionObject
;}

OperateGun ;{
	call ObjectShiftDouble
	ret nc
	;проверим параметр
	ld a,e
	or a
	ret z	;пушка выключена

	;проверим стреляет уже ли пушка
	bit OBJECT_FLAGS_BIT_GUN_IS_SHOOTING,b
	jr nz,_1OperateGun	;уже стреляет

	;проверим, достаточно ли въехала пушка в экран, чтобы уже стрелять
	ld a,255 - OBJECT_GUN_TO_BULLET_DELTA_X
	cp c
	ret c

	;стрельба ведется периодически с задержкой между очередями
	ld a,b
	and OBJECT_GUN_MASK_FOR_QUEUE_DELAY
	jr z,_4OperateGun
	dec b
	ret

_4OperateGun	;инициализируем начало пулеметной очереди
	ld a,b	;будет 0 исключив бит знака
	or  (1<<OBJECT_FLAGS_BIT_GUN_IS_SHOOTING) or OBJECT_GUN_QUEUE_BULLETS	;Патронов=MAX, задержка=0
	ld b,a

_1OperateGun
	;проверяем задержку
	ld a,b
	and OBJECT_GUN_MASK_FOR_BULLET_DELAY	;выделяем задержку
	jr z,_3OperateGun	;выпускаем пулю

	;просто уменьшаем счетчик задержки и выходим
	ld a,b
	sub OBJECT_GUN_DELTA_BULLET_DELAY
	ld b,a
	ret

_3OperateGun
	;уменьшаем количество патронов оставшихся в обойме, инициализируем задержку
	ld a,b
	and OBJECT_GUN_MASK_FOR_BULLETS
	jr z,_6OperateGun	;обойма кончилась

	ld a,b
	dec a	;уменьшаем количество патронов в обойме
	or  OBJECT_GUN_BULLET_DELAY	;ставим задержку
	ld b,a

	;создаем объект-пулю
	push bc
	push de
	
	ld a,OBJECT_GUN_TO_BULLET_DELTA_X
	ld b,a	;флаги. В данном случае важен только флаг знака координаты X
	add a,c
	ld c,a	;X

	ld a,d
	add a,OBJECT_GUN_TO_BULLET_DELTA_Y
	ld d,a	;Y
	
	;ld e,e	;Параметр

	ld a,TYPE_OBJECT_BULLET	;тип объекта (0, 4, 8...)
	call CreateObjectBeforeObject

	ld a,SOUND_EFFECT_EVENT_GUN_FIRE
	call nc,SoundEffectEvent
	
	pop de
	pop bc
	ret

_6OperateGun
	;ставим задержку между очередями, сбрасываем флаг стрельбы
	ld a,b
	and (1<<OBJECT_FLAGS_BIT_SIGN_X)
	or OBJECT_GUN_QUEUE_DELAY
	ld b,a
	ret
;}

OperateMineHawser ;{
	call ObjectShiftDouble
	ret nc

	bit OBJECT_FLAGS_BIT_DELETE,b
	jr nz,_1OperateMineHawser
	
	;проверим есть ли уже у мины трос
	bit OBJECT_FLAGS_BIT_MINE_HAS_HAWSER,b
	ret nz	;трос уже есть. Больше делать ничего не надо.

	;нету троса
	;проверим нужно ли инициализировать трос.
	;Для этого проверим координату X
	ld a,255 - MINE_TO_HAWSER_DELTA_X
	cp c
	ret c	;мина еще не достаточно вошла в экран

	;создаем объект-трос для мины
	push bc
	push de

	;ld b,0	;флаги

	ld a,c
	add a,MINE_TO_HAWSER_DELTA_X
	ld c,a	;X

	ld a,d
	add a,DOUBLE_SPRITE_HEIGHT
	ld d,a	;Y
	
	;ld e,e	;количество повторов спрайта

	ld a,TYPE_OBJECT_HAWSER	;тип объекта
	call CreateObjectBeforeObject

	pop de
	pop bc
	set OBJECT_FLAGS_BIT_MINE_HAS_HAWSER,b
	ld e,l	;ссылка на трос
	ret

	;Удаляем-взрываем
_1OperateMineHawser
	bit OBJECT_FLAGS_BIT_MINE_HAS_HAWSER,b
	jr z,_2OperateMineHawser
	
	push hl
	ld l,e
	ld h,high ObjectData
	ld a,TYPE_OBJECT_EMPTY
	ld (hl),a
	pop hl

_2OperateMineHawser	;взрываем
	ld a,SOUND_EFFECT_EVENT_UNDERWATER_EXPLOSION
	call SoundEffectEvent
	
_3OperateMineHawser
	jp ReplaceWithExplosionObject
;}

OperateBullet ;{
	ld l,SINGLE_SPRITE_MIN_X + 1
	call ObjectShift
	ret nc

	bit OBJECT_FLAGS_BIT_DELETE,b
	jr nz,_1OperateBullet
	
	ld a,OBJECT_BULLET_DELTA_X
	call ObjectAddXCoordinate
	jp nc,DeleteObject

	ld l,1	;минимально допустимая координата Y
	ld h,e	;максимально допустимая координата Y
	ld a,OBJECT_BULLET_DELTA_Y	;прибавляемое приращение
	call ObjectYCoordinate	;NOT CARRY - если координата не допустима для вывода на экран
	ret c

	;вместо пули-объекта вставляем пустой объект
	;ld e,l	;==1 количество повторов спрайта
	jp ReplaceWithEmptyObject

_1OperateBullet	;взрываем
	ld a,SOUND_EFFECT_EVENT_BULLET_EXPLOSION
	call SoundEffectEvent
	
	jr _3OperateMineHawser
;}

OperateSEmpty = DeleteObject;{
;	jp DeleteObject
;}

OperateExplosion ;{
	;при длительном взрыве, перемещаем его правее
	ld a,e
	and #07
	jr nz,_2OperateExplosion
	ld a,c
	add a,8
	ld c,a
_2OperateExplosion

	dec e		;фаза взрыва
	ret nz
	jp DeleteObject
;}

OperateCruiserLeft ;{
	bit OBJECT_FLAGS_BIT_CRUISER_LEFT_IS_MOVING,b
	jr z,_4OperateCruiserLeft

	;проверим задержку
	ld a,(FrameCount)
	and OBJECT_CRUISER_LEFT_MOVE_DELAY
	jr nz,_4OperateCruiserLeft
	
	;узнаем направление
	bit OBJECT_FLAGS_BIT_CRUISER_LEFT_MOVE_DIRECTION,b
	jr nz,_3OperateCruiserLeft	;влево

	;вправо
	inc c
	ld a,c
	cp OBJECT_CRUISER_LEFT_MAX_X
	jr c,_4OperateCruiserLeft	;продолжаем обработку	

	;меняем направление на "влево"
	set OBJECT_FLAGS_BIT_CRUISER_LEFT_MOVE_DIRECTION,b
	
_3OperateCruiserLeft
	;влево
	dec c
	jr nz,_4OperateCruiserLeft	;продолжаем обработку
	
	;меняем направление на "вправо"
	res OBJECT_FLAGS_BIT_CRUISER_LEFT_MOVE_DIRECTION,b

_4OperateCruiserLeft
	;сдвигаем
	call ObjectShiftDouble
	jr nc,_5OperateCruiserLeft	;удален

	;проверяем есть ли правая часть
	bit OBJECT_FLAGS_BIT_CRUISER_LEFT_HAVE_CRUISER_RIGHT,b
	jr nz,_6OperateCruiserLeft
	
	;нету. Проверим нужно ли ее создавать
	ld a,c
	cp 255 - (DOUBLE_SPRITE_WIDTH - 1) * 8
	ret nc	;рано ещё

	;по параметру выставляем признак движется не движется, а также признак существования правой части
	ld b,1<<OBJECT_FLAGS_BIT_CRUISER_LEFT_HAVE_CRUISER_RIGHT	;флаги
	bit OBJECT_PARAMETER_BIT_CRUISER_LEFT_IS_MOVING,e
	jr z,_8OperateCruiserLeft
	ld b,(1<<OBJECT_FLAGS_BIT_CRUISER_LEFT_HAVE_CRUISER_RIGHT) | (1<<OBJECT_FLAGS_BIT_CRUISER_LEFT_IS_MOVING) | (1<<OBJECT_FLAGS_BIT_CRUISER_LEFT_MOVE_DIRECTION)	;флаги
_8OperateCruiserLeft	

	;Создаем такую же левую часть, 
	;а на место этой ставим правую часть (это нужно для корректности 
	;последовательности обработки)
	push de

	;создаем левую часть
	ex af,af'
	ld e,a	;Параметр - ссылка
	ex af,af'
	ld a,TYPE_OBJECT_CRUISER_LEFT	;тип объекта (0, 4, 8...)
	call CreateObjectBeforeObject
	
	;заменяем на правую часть
	;;расчет координаты X делать не надо, т.к. её расчитывает левая часть

	ld l,e	;восстановили адрес объекта
	ld a,TYPE_OBJECT_CRUISER_RIGHT
	call ReplaceWithNewObject
	pop de
	ret
	
_6OperateCruiserLeft
	;управляем положением правой части
	ld l,e
	ld h,high ObjectData
	inc l		;на X правой части
	ld a,c
	add a,(DOUBLE_SPRITE_WIDTH - 1) * 8
	ld (hl),a
	ret
	
_5OperateCruiserLeft
	;объект удален
	;Пусть теперь правая часть управляет своим положением сама
	ld l,e
	ld h,high ObjectData
	inc l
	inc l	;на флаги правой части
	res OBJECT_FLAGS_BIT_CRUISER_RIGHT_CONTROLLED_BY_CRUISER_LEFT,(hl)	
	ret
;}

OperateCruiserRight ;{
	bit OBJECT_FLAGS_BIT_CRUISER_RIGHT_CONTROLLED_BY_CRUISER_LEFT,b
	call z,ObjectShiftDouble

	;проверим счетчик задержку между отдельными глубинными бомбами
	ld a,(FrameCount)
	and OBJECT_CRUISER_RIGHT_BOMB_DELAY
	ret nz
	
_2OperateCruiserRight
	;проверим параметр - докуда долетают глубинные бомбы
	ld a,e
	and OBJECT_CRUISER_PARAMETER_MASK_FOR_PARAMETER
	ret z	;они вообще не выпускаются

	;проверим в случае отрицательной координаты
	;можно ли выпускать бомбу
	bit OBJECT_FLAGS_BIT_SIGN_X,b
	jr z,_3OperateCruiserRight
	
	ld a,c
	cp SINGLE_SPRITE_MIN_X + 1
	ret c
		
_3OperateCruiserRight		
	;выпускаем бомбу глубинную
	;создаем объект-бомбу глубинную
	;ret
	push bc
	push de
	ld a,b
	and 1<<OBJECT_FLAGS_BIT_SIGN_X
	ld b,a	;флаги
	;ld c,c	;X

	ld a,d
	add a,OBJECT_CRUISER_RIGHT_TO_BOMB_DELTA_Y
	ld d,a	;Y

	;ld e,e	;Параметр
	ld a,TYPE_OBJECT_BOMB	;тип объекта (0, 4, 8...)
	call CreateObjectBeforeObject
	pop de
	pop bc

	ld a,SOUND_EFFECT_EVENT_BOMB_START
	call nc,SoundEffectEvent

	ret
;}	

OperateHawser ;{
	ld l,SINGLE_SPRITE_MIN_X + 1
	call ObjectShift
	ret nc
	
	bit OBJECT_FLAGS_BIT_DELETE,b
	ret z
	
	;взрываем связанную с тросом мину
	;Для этого придется перебрать все мины с тросом,
	;т.к. ссылка на мину не хранится
	ex af,af'
	push bc
	ld c,a	;адрес троса
	ld hl,SubmarineData + OBJECT_SIZE

_1OperateHawser
	ld a,(hl)
	cp TYPE_OBJECT_MINE_HAWSER
	jr nz,_2OperateHawser

	inc l	;встали на X
	inc l	;встали на флаги
	ld b,l
	bit OBJECT_FLAGS_BIT_MINE_HAS_HAWSER,(hl)
	jr z,_3OperateHawser	;у мины нету троса
	
	inc l	;встали на параметр
	ld a,c
	cp (hl)
	ld l,b	;встали на флаги
	jr nz,_4OperateHawser	;не та мина

	;помечаем для удаления мину с тросом
	set OBJECT_FLAGS_BIT_DELETE,(hl)

_4OperateHawser
_3OperateHawser
	dec l
	dec l
_2OperateHawser
	ld a,l
	add a,OBJECT_SIZE
	ld l,a
	jr nz,_1OperateHawser
	pop bc
	ret
	
;}

OperateLaser ;{
	call ObjectShiftDouble
	ret nc

	;проверим достаточно ли лазер въехал в экран, чтобы пускать луч
	;Для этого проверим координату X
	ld a,c
	cp 255 - LASER_TO_BEAM_DELTA_X
	ret nc	;еще не достаточно вошла в экран
	
	;А также проверим в случае отрицательной координаты
	bit OBJECT_FLAGS_BIT_SIGN_X,b
	jr z,_2OperateLaser
	
	;координата отрицаельная
	cp #F0 + LASER_TO_BEAM_DELTA_X
	ret c
;	jr _2OperateLaser

_2OperateLaser
	;проверим задержку между отдельными выстрелами
	ld a,b
	and OBJECT_LASER_MASK_FOR_DELAY
	jr z,_1OperateLaser	;пускаем луч
	dec b
	ret

;пускаем луч
_1OperateLaser
	push de

	ld e,a	;0	;Параметр
	;ставим задержку для след.
	ld a,b
	or OBJECT_LASER_DELAY
	ld b,a

	push bc

	;создаем объект-луч
	and 1<<OBJECT_FLAGS_BIT_SIGN_X
	ld b,a	;флаги

	ld a,c
	add a,(DOUBLE_SPRITE_WIDTH-1)/4*8+4
	ld c,a	;X
	
	ld a,d
	add a,DOUBLE_SPRITE_HEIGHT
	ld d,a	;Y
	
	ld a,TYPE_OBJECT_BEAM_BODY	;тип объекта (0, 4, 8...)
	call CreateObjectBeforeObject

	ld a,SOUND_EFFECT_EVENT_LASER_FIRE
	call nc,SoundEffectEvent
		
	pop bc
	pop de
	ret
;}

;OperateBeamBody ;{
;	ld l,SINGLE_SPRITE_MIN_X + 1
;	call ObjectShift
;	ret nc
;
;	;проверим уменьшается или увеличивается луч
;	bit OBJECT_FLAGS_BIT_BEAM_IS_DECREASE,b
;	jr nz,_2OperateBeamBody
;
;	;Увеличивается
;	;проверим дорос ли луч до всей длины
;	ld a,e
;	cp OBJECT_BEAM_BODY_MAX_LENGTH
;	jr z,_3OperateBeamBody
;	;увеличиваем длину луча
;	inc e
;	ret
;
;_3OperateBeamBody
;	set OBJECT_FLAGS_BIT_BEAM_IS_DECREASE,b
;	ret
;	
;_2OperateBeamBody 
;	;Уменьшается
;	;уменьшаем его длину
;	dec e
;	jp z,ReplaceWithEmptyObject
;	
;	;создаем пустой объект. Он будет затирать конец тела луча
;	push de
;	ld e,1	;Количество повторов спрайта
;	ex af,af'
;	push af
;	ex af,af'
;	ld a,TYPE_OBJECT_EMPTY
;	call CreateObjectBeforeObject
;	pop af
;	ex af,af'
;	pop de
;
;	;изменяем координату Y луча
;	ld hl,200*256	;минимально допустимая координата Y ;максимально допустимая координата Y
;	ld a,OBJECT_BEAM_DELTA_Y	;прибавляемое приращение
;	call ObjectYCoordinate	;NOT CARRY - если координата не допустима для вывода на экран
;	ret c
;	jp DeleteObject
;;}

OperateBeamBody ;{
	ld l,SINGLE_SPRITE_MIN_X + 1
	call ObjectShift
	ret nc

	;проверим уменьшается или увеличивается луч
	bit OBJECT_FLAGS_BIT_BEAM_IS_DECREASE,b
	jr nz,_2OperateBeamBody

	;Увеличивается
	;проверим дорос ли луч до всей длины
	ld a,e
	cp OBJECT_BEAM_BODY_MAX_LENGTH
	jr z,_3OperateBeamBody
	;увеличиваем длину луча
	inc e
	ret

_3OperateBeamBody
	set OBJECT_FLAGS_BIT_BEAM_IS_DECREASE,b
	ret
	
_2OperateBeamBody 
	;Уменьшается
	
	;создаем пустой объект. Он будет затирать конец тела луча
	push de
	ld e,1	;Количество повторов спрайта
	ex af,af'	;сохраним адрес объекта
	push af		;сохраним адрес объекта
	ex af,af'	;сохраним адрес объекта
	ld a,TYPE_OBJECT_EMPTY
	call CreateObjectBeforeObject	;carry - объект не создан. Нет места
	ex af,af'	;восстановим адрес объекта
	pop af		;восстановим адрес объекта
	ex af,af'	;восстановим адрес объекта
	pop de
	ret c	;объект не создан. Нет места. Ждем пока оно появится

	;уменьшаем длину луча
	dec e
	jp z,ReplaceWithEmptyObject

	;изменяем координату Y луча
	ld hl,200*256	;минимально допустимая координата Y ;максимально допустимая координата Y
	ld a,OBJECT_BEAM_DELTA_Y	;прибавляемое приращение
	call ObjectYCoordinate	;NOT CARRY - если координата не допустима для вывода на экран
	ret c
	jp DeleteObject

;}

OperateBomb ;{
;	jp DeleteObject
	
	ld l,SINGLE_SPRITE_MIN_X + 1
	call ObjectShift
	ret nc

;	dec c
;	ld a,c
;	cp 5
;	jp c,DeleteObject
	
	bit OBJECT_FLAGS_BIT_DELETE,b
	jr nz,_2OperateBomb

	;т.к. dY=2 то прирращение нужно делать через раз
	ld a,(FrameCount)
	and %00000001
	ret z

	ld l,a	;1	;минимально допустимая координата Y
	ld h,e	;максимально допустимая координата Y
	ld a,OBJECT_BOMB_DELTA_Y	;прибавляемое приращение
	call ObjectYCoordinate	;NOT CARRY - если координата не допустима для вывода на экран
	ret c

_2OperateBomb
	;взрываем
	push bc
	
	;удаляем объект, т.к. будем корректировать координату для взрыва
	call DeleteObject	;ReplaceWithNewObject

	;корректируем X
	ld a,c
	sub 7
	ld c,a
	jr nc,_1OperateBomb
	set OBJECT_FLAGS_BIT_SIGN_X,b
_1OperateBomb	

	ld a,l	;адрес удаленного объекта
	ex af,af'
	ld a,TYPE_OBJECT_EXPLO	;тип объекта
	ld e,OBJECT_EXPLOSION_DURATION
	call CreateObjectBeforeObject

	ld a,SOUND_EFFECT_EVENT_UNDERWATER_EXPLOSION
	call nc,SoundEffectEvent

	pop bc
	
	ret
;}

OperateTorpedo ;{
	;проверяем количество ещё не выпущенных пузырьков
	ld a,b
	and OBJECT_TORPEDO_BUBBLE_MASK
	jr z,_5OperateTorpedo
	
	;проверяем можно ли их выпускать
	ld a,(LandscapeSpeed)
	or a
	jr z,_5OperateTorpedo
	
	ld a,d
	cp BUBBLE_MIN_Y + BUBBLE_SPRITE_HEIGHT+3
	jr c,_5OperateTorpedo
	
	;проверяем задержку на выпуск пузырьков
	ld a,b
	sub OBJECT_TORPEDO_DELAY_DELTA
	ld b,a
	and OBJECT_TORPEDO_DELAY_MASK
	jr nz,_5OperateTorpedo

	;ставим задержку для след.
	ld a,b
	or OBJECT_TORPEDO_DELAY_MASK

	;уменьшаем количество выпущенных пузырьков
	sub OBJECT_TORPEDO_BUBBLE_DELTA
	ld b,a
	
	;создаем объект-пузырьки если их немного
	push de

	;ld a,d
	;sub 3
	;ld d,a
	dec d
	dec d
	dec d
	
	ld hl,(low XorObjectsData - OBJECT_SIZE)*256 + low XorObjectsDataEnd - OBJECT_SIZE
	ld a,TYPE_OBJECT_BUBBLE	;	TYPE_OBJECT_BOMB	;тип объекта (0, 4, 8...)
	ex af,af'
	call CreateObjectBeforeAfterObjects
	ld a,lx
	ex af,af'	
	
	pop de
	
_5OperateTorpedo
	ld a,e	;IDX_OBJECT_PARAMETER здесь хранится накопление пересекающихся пикселей при печати
	or a
	jr z,_1OperateTorpedo	;нет столкновения
	;Если четное количество пикселей, то - столкновение.
	;иначе увеличиваем счетчик столкновений единичного пикселя
	;и если он достиг предела, то - столкновение
	jp PE,_2OperateTorpedo	;столкновение!
	;счетчик находится в байте-флаге
	dec b
	ld a,b
	and OBJECT_TORPEDO_COLLISIONS_MASK
	jr z,_2OperateTorpedo	;столкновение! т.к. счетчик достиг предела
	jr _6OperateTorpedo	

_1OperateTorpedo
	;Столкновения не было
	;ставим счетчик в исходное состояние
	ld a,b	
	or OBJECT_TORPEDO_MAX_COLLISIONS	
	ld b,a

_6OperateTorpedo
	call ObjectShift

	ld a,OBJECT_TORPEDO_DELTA_X
	call ObjectAddXCoordinate
	ret c

_3OperateTorpedo
	;;Уменьшаем количество торпед на экране
	jp DeleteObject

_2OperateTorpedo
	;торпеда встретила препятствие
	;найдем с чем же столкнулась
	push bc
	ld a,c
	add a,7	;поправка на длину торпеды
	ld c,a
	call TestObjectCollision
	pop bc
	;jr nc,_3OperateTorpedo

	jr _3OperateTorpedo
;}

;Проверяет точку на попадание в прямоугольник объекта.
;Проверяются все объекты в массиве, которые взрываются
;Помечает объект, который попал, для удаления и начисляет за него очки
;IN:	c - X точки
;	d - Y точки
;OUT:	CARRY - точка попала в прямоугольник
;	hl - адрес объекта в который попала точка
TestObjectCollision ;{
	;проверим на столкновение
	;цикл по всем объектам
	ld hl,SubmarineData + OBJECT_SIZE
_7TestObjectCollision
	ld a,(hl)
	cp TYPE_OBJECT_MINE_FLOAT	;всё что дальше обыкновенной мины подрываемо
	jr nc,_8TestObjectCollision

_9TestObjectCollision
	ld a,l
	add a,OBJECT_SIZE
	ld l,a
	jr nz,_7TestObjectCollision
	and a	;не успех
	ret	

_8TestObjectCollision
	;проверяем с объектом hl
	;push bc
	push de
	push hl

	ld b,16	;ширина прямоугольника
	ld e,16	;высота прямоугольника
	;cp TYPE_OBJECT_BOMB
	;jr c,_4TestObjectCollision
	;ld b,8	;ширина объекта2 hl
	cp TYPE_OBJECT_BOARD
	jr c,_4TestObjectCollision
	;берем высоту прямоугольника из параметра объекта
	;ld e,2 * BOARD_HEIGHT + DOUBLE_SPRITE_HEIGHT;высота объекта2 hl
	push hl
	inc l
	inc l
	inc l
	ld a,(hl)
	;CARRY уже сброшен
	rla
	rla
	rla	;высота в знакоместах * 8
	ld e,a
	pop hl

_4TestObjectCollision
	call TestCollision

	pop hl
	pop de
	;pop bc
	jr nc,_9TestObjectCollision
	
	;нашли с чем столкнулся
	;Добавляем очки
	ld a,(hl)
	call AddToScoreObject
	
	;помечаем для удаления-взрывания
	inc l
	inc l
	set OBJECT_FLAGS_BIT_DELETE,(hl)
	scf	
	ret	;успех
;}

OperateDetonation ;{
	dec e	;фаза взрыва
	jp z,DeleteObject	;_1OperateDetonation	;заканчиваем мультяшку

	ld a,e
	and %00000011
	ret nz

	;создаем объект-взрыв
	push bc
	push de

	;координаты сгенерируем случайно
	ld a,OBJECT_DETONATION_RANDOM_X
	call Random
	sub OBJECT_DETONATION_RANDOM_X/2
	jr c,_2OperateDetonation	;нужно вычесть

	call ObjectAddXCoordinate
	jr _3OperateDetonation
	
_2OperateDetonation
	;вычитаем
	neg
	ld h,a
	call ObjectSubXCoordinate 
	jr nc,_4OperateDetonation
	
_3OperateDetonation
	ld a,OBJECT_DETONATION_RANDOM_Y
	call Random

	sub OBJECT_DETONATION_RANDOM_Y/2
	and %11111110	;вывод предусмотрен только на четные Y
	ld hl,SPRITE_MAX_Y*256 + SPRITE_MIN_Y
	call ObjectYCoordinate

	ld e,OBJECT_EXPLOSION_DURATION
	ld a,TYPE_OBJECT_EXPLO
	call CreateObjectBeforeObject
	
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	ld a,SOUND_EFFECT_EVENT_UNDERWATER_EXPLOSION
	call nc,SoundEffectEvent
	endif
		
_4OperateDetonation
	pop de
	pop bc
	ret
;}	

OperateShield ;{
	call ObjectShiftDouble
	ret nc

	bit OBJECT_FLAGS_BIT_SHIELD_HAS_BOARD,b
	jr z,_1OperateShield	;нету бортов

	;есть борта
	;проверим попадание торпеды в броню
	bit OBJECT_FLAGS_BIT_DELETE,b
	jr z,_2OperateShield
	
	;Попало!
	res OBJECT_FLAGS_BIT_DELETE,b

_3OperateShield	
	ld a,SOUND_EFFECT_EVENT_SHIELD_HIT
	call SoundEffectEvent

	;как только торпеда попала в щит сигнализируем пусковым установкам активироваться
	set VARIABLES_FLAGS_BIT_LAUNCHERS_ACTIVATED,(iy + IDX_VARIABLES_FLAGS)
	;Уменьшаем броню и если она закончилась уничтожаем
	dec b
	ld a,b
	and OBJECT_SHIELD_ARMOR_MASK
	ret nz	;есть ещё пока
	;Броня кончилась
	;удаляем борта, а сам щит взрываем
	ld h,high ObjectData
	ld l,e	;ссылка на борт
	ld a,TYPE_OBJECT_EMPTY
	ld (hl),a
	push de
	ld de,OBJECT_SHIELD_SCORE
	call AddToScore
	pop de

	ld a,SOUND_EFFECT_EVENT_SHIELD_EXPLOSION
	call SoundEffectEvent
	
	jp ReplaceWithExplosionObject
		
_2OperateShield		
	;проверим попала ли в борта торпеда
	ld h,high ObjectData
	ld l,e	;ссылка на борт
	inc l
	inc l
	bit OBJECT_FLAGS_BIT_DELETE,(hl)	;флаги
	ret z	;нет не попала
	
	;попала.
	res OBJECT_FLAGS_BIT_DELETE,(hl)
	jr _3OperateShield	;Обрабатываем попадание
	
_1OperateShield	
	;нету бортов
	;проверим, достаточно ли въехал в экран, чтобы рисовать борты
	;проверим нужно ли инициализировать борты.
	;Для этого проверим координату X
	ld a,255 - SHIELD_TO_BOARD_DELTA_X
	cp c
	ret c	;щит  еще не достаточно вошёл в экран

	;инициализируем флаг выезжания пусковых установок
	res VARIABLES_FLAGS_BIT_LAUNCHERS_ACTIVATED,(iy + IDX_VARIABLES_FLAGS)
	
	;создаем такой же объект-щит, 
	;а на место этого ставим объект-борт
	;это нужно для корректности последовательности отрисовки
	;push de
	;push bc

	;создаем
	;Устанавливаем броню в MAX
	;ld a,b
	;or OBJECT_SHIELD_ARMOR_MAX | (1<<OBJECT_FLAGS_BIT_SHIELD_HAS_BOARD)
	;ld b,a
	ld b,OBJECT_SHIELD_ARMOR_MAX | (1<<OBJECT_FLAGS_BIT_SHIELD_HAS_BOARD)
	ex af,af'
	ld e,a	;Параметр - ссылка
	ex af,af'
	ld a,TYPE_OBJECT_SHIELD
	call CreateObjectBeforeObject

	;pop bc
	ld l,e	;восстановили адрес объекта
	;pop de

	;заменяем
	;ld b,0	;флаги

	ld a,c
	add a,SHIELD_TO_BOARD_DELTA_X
	ld c,a	;X

	ld a,d
	sub BOARD_HEIGHT
	ld d,a	;Y

	ld a,TYPE_OBJECT_BOARD
	ld e,2 * BOARD_HEIGHT/8 + DOUBLE_SPRITE_HEIGHT/8 	;количество повторов спрайта
	call ReplaceWithNewObject

	ret	
;}

OperateBoard = OperateHawser;{
;}

OperateLauncher ;{
	bit OBJECT_FLAGS_BIT_LAUNCHER_IS_READY,b
	jr nz,_1OperateLauncher	;уже готова к стрельбе

	;Выезжаем по вертикали
	;Но с определенной задержкой
	ld a,(FrameCount)
	and %00000111
	ret nz
	
	;выезжает
	ld a,2
	bit OBJECT_FLAGS_BIT_LAUNCHER_ON_BOTTOM,b
	jr z,_3OperateLauncher
	neg
_3OperateLauncher
	add a,d
	ld d,a

	inc b
	ld a,b
	and %00000111
	ret nz
	
_5OperateLauncher	;полностью выехала
	set OBJECT_FLAGS_BIT_LAUNCHER_IS_READY,b
	;set OBJECT_FLAGS_BIT_LAUNCHER_IS_VERTICAL,b
	;удаляем бокс
	ld a,e
	ex af,af'
	;количество брони ставим в MAX, а задержку в MIN
	ld e,OBJECT_LAUNCHER_SHIELD_MASK | 1
	jp DeleteObject
	
_1OperateLauncher	;готова к стрельбе
	;проверим попадание торпеды в броню
	bit OBJECT_FLAGS_BIT_DELETE,b
	jr z,_15OperateLauncher

	;Попало!
	ld a,SOUND_EFFECT_EVENT_LAUNCHER_HIT
	call SoundEffectEvent
		
	;Уменьшаем броню и если она закончилась уничтожаем
	res OBJECT_FLAGS_BIT_DELETE,b
	ld a,e
	sub OBJECT_LAUNCHER_SHIELD_DELTA
	ld e,a
	jr nc,_15OperateLauncher
	;Броня кончилась
	push de
	ld de,OBJECT_LAUNCHER_SCORE
	call AddToScore
	pop de

	ld a,SOUND_EFFECT_EVENT_LAUNCHER_EXPLOSION
	call SoundEffectEvent
	
	ld e,OBJECT_EXPLOSION_DURATION * 2
	jp ReplaceWithExplosionObjectDuration
	
_15OperateLauncher
	;пауза между отдельными выстрелами
	ld a,(FrameCount)
	and %00000111
	ret nz
	dec e		
	ld a,e
	and OBJECT_LAUNCHER_FIRE_DELAY_MASK
	ret nz
	
	;Рандомизим начало следующего выстрела
	ld a,OBJECT_LAUNCHER_FIRE_RANDOM
	call Random
	;ld a,0
	add a,OBJECT_LAUNCHER_FIRE_MIN_PAUSE
	or e	;сейчас в 4 младших битах нули
	ld e,a	;задержка до след. выстрела
	
	;обнуляем частично флаги
	ld a,b
	and (1<<OBJECT_FLAGS_BIT_SIGN_X) | (1<<OBJECT_FLAGS_BIT_LAUNCHER_ON_BOTTOM) | (1<<OBJECT_FLAGS_BIT_LAUNCHER_IS_READY) | (1<<OBJECT_FLAGS_BIT_DELETE)
	ld b,a
	;ld h,a
	
	;создаем объект-пулю пусковой установки
	push de
	push bc

	;Пуля движется по прямой. Поэтому реализуем алгоритм Брезенхэма,
	;Но dX или dY приводим по модулю к 16
	;А также заранее расчитываем приращение для ошибки error
	;За счет этого сравнивать и уменьшать error будет не нужно
	;а условие шага по неприоритетному направлению 
	;будет флаг CARRY в после приращения error
	;накапливаемую error храним в регистре [e] в старших 4 разрядах
	;приращение для error храним в регистре [b] в младших 4 разрядах

	;Точка вылета пули
	ld a,d
	bit OBJECT_FLAGS_BIT_LAUNCHER_ON_BOTTOM,b
	jr z,_2OperateLauncher
	add a,2	;пушка снизу
_2OperateLauncher
	add a,4
	ld d,a

	ld a,c
	add a,8
	ld c,a
	
	;проинициализируем флаги	
	ld b,0	;1<<OBJECT_FLAGS_BIT_MISSILE_SIGN_DELTA_Y

	;вычислим признак OBJECT_FLAGS_BIT_MISSILE_IS_VERTICAL 
	;а также вычислим dX и dY
	ld a,(SubmarineX)
	sub 8
	sub c
	jr nc,_4OperateLauncher	;X подлодки больше
	neg
_4OperateLauncher
	ld l,a	;dX

	ld a,(SubmarineY)
	sub d
	jr nc,_6OperateLauncher	;Y подлодки больше
	neg
	set OBJECT_FLAGS_BIT_MISSILE_SIGN_DELTA_Y,b
	;bit OBJECT_FLAGS_BIT_LAUNCHER_ON_BOTTOM,h
	;jr z,_16OperateLauncher
_6OperateLauncher
	ld h,a	;dY
	
	;делим dX на dY вычитаением в цикле. 
	ld e,0	;Результат деления и есть приращение для error
	
	;ld a,h
	cp l
	jr c,_7OperateLauncher	;dX>dY
	
	;dY>dX. Приоритетное направление - вертикальное
	set OBJECT_FLAGS_BIT_MISSILE_IS_VERTICAL,b
	;меняем местами dX и dY
	;ld a,h
	ld h,l
	ld l,a
	jr _12OperateLauncher

_7OperateLauncher
	;dX>dY. Приоритетное направление - горизонтальное
	;res OBJECT_FLAGS_BIT_MISSILE_IS_VERTICAL,b
	
	;bit OBJECT_FLAGS_BIT_MISSILE_SIGN_DELTA_Y,b
	
	ld a,l
_12OperateLauncher
	rra
	rra
	rra
	rra
	and %00001111	;/16
	jr z,_8OperateLauncher
	ld l,a
	ld a,h
_10OperateLauncher
	inc e
	sub l
	jr nc,_10OperateLauncher
	dec e
	
_8OperateLauncher
	ld a,e
	cp 16
	jr c,_11OperateLauncher
	ld a,15	;MAX не должен превышать
_11OperateLauncher
	or b
	ld b,a
	
	;создаем
	ld e,OBJECT_MISSLE_DELAY_MASK
	xor a
	ex af,af'
	ld a,TYPE_OBJECT_MISSILE	;тип объекта
	call CreateObjectBeforeObject

	ld a,SOUND_EFFECT_EVENT_LAUNCHER_FIRE
	call nc,SoundEffectEvent
		
_16OperateLauncher	
	ld a,b
	;перенесем некоторые расчитанные флаги пули во флаги пусковой установки
	and OBJECT_MISSILE_INCREMENT_MASK
	bit OBJECT_FLAGS_BIT_MISSILE_IS_VERTICAL,b
	pop bc
	pop de
	jr z,_14OperateLauncher
	set OBJECT_FLAGS_BIT_LAUNCHER_IS_VERTICAL,b
_14OperateLauncher	
	cp 6	;15/2
	ret nc
	set OBJECT_FLAGS_BIT_LAUNCHER_IS_ANGLE,b
	ret	
;}

OperateBox ;{
	bit OBJECT_FLAGS_BIT_BOX_IS_OPENING,b
	ret nz	;процесс выезжания пусковых установок уже запущен

	;Но выезжать можно только когда ландшафт доехал до конца
	ld a,(ScreenXLo)
	cp low LANDSCAPE_LENGTH
	jp nz,ObjectShiftDouble	;рано еще выезжать. Просто сдвигаем.
	
	;иначе проверяем сигнал активации выезжания
	bit VARIABLES_FLAGS_BIT_LAUNCHERS_ACTIVATED,(iy + IDX_VARIABLES_FLAGS)
	ret z

	;создаем такой же объект-бокс, 
	;а на место этого ставим объект-пусковую установку
	;это нужно для корректности последовательности отрисовки
	ld a,c
	and #F8	;выравниваем координату X
	ld c,a
	
	;создаем
	ex af,af'
	push af	;запомним адрес изначального объекта
	ex af,af'
	set OBJECT_FLAGS_BIT_BOX_IS_OPENING,b
	ld a,TYPE_OBJECT_BOX
	call CreateObjectBeforeObject

	;заменяем
	rr e	;в младшем бите хранится флаг вверхяя-нижняя
	sbc a,a
	and (1<<OBJECT_FLAGS_BIT_LAUNCHER_ON_BOTTOM) - 0
	ld b,a	;флаги	
	ld e,l	;Параметр - ссылка
	pop af	;адрес изначального объекта
	ld l,a	;восстановили адрес объекта
	ld a,TYPE_OBJECT_LAUNCHER
	jp ReplaceWithNewObject
;}

OperateMissile ;{
	bit OBJECT_FLAGS_BIT_DELETE,b
	jr nz,_11OperateMissile
	;jp nz,ReplaceWithExplosionObject

	;выделяем задержку на вылетание из ствола
	ld a,e
	and OBJECT_MISSLE_DELAY_MASK
	jr z,_8OperateMissile	;задержка уже закончилась

	ld a,(FrameCount)
	and %0000011
	jr nz,_10OperateMissile	;уменьшаем задержку только через несколько кадров
	
	;sub OBJECT_MISSLE_DELAY_DELTA
	dec e
	;ld e,a
_10OperateMissile
	ld a,e
	and OBJECT_MISSLE_DELAY_MASK
	;jr z,_7OperateMissile	;задержка заканчивается
	cp OBJECT_MISSLE_DELAY_PRN
	;jp nc,SaveVariablesAndOperateNextObject	;печатать не надо
	;надо уже печатать
	;ret
	
_7OperateMissile
	;задержка заканчивается
	;Обнуляем биты коллизии
	ld a,e
	;and %11110011
	and #FF xor (1<<BUBBLE_SPRITE_BIT_COLLISION_UP | 1<<BUBBLE_SPRITE_BIT_COLLISION_DOWN)
	ld e,a
	;ret
	
_8OperateMissile	
	;задержка уже кончилась
	;Проверяем коллизию
	bit OBJECT_FLAGS_BIT_MISSILE_SIGN_DELTA_Y,b
	jr z,_9OperateMissile
	;пуля летит вверх. Проверяем бит коллизии верха
	bit BUBBLE_SPRITE_BIT_COLLISION_UP,e
	jr z,_5OperateMissile
	jr _6OperateMissile
	
_9OperateMissile
	;пуля летит вниз. Проверяем бит коллизии низа
	bit BUBBLE_SPRITE_BIT_COLLISION_DOWN,e
	jr nz,_6OperateMissile
	

_5OperateMissile

	ld l,2	;приращение по Y
	bit OBJECT_FLAGS_BIT_MISSILE_SIGN_DELTA_Y,b
	jr z,_3OperateMissile
	ld l,-2	;приращение по Y

_3OperateMissile	
	ld a,b
	and OBJECT_MISSILE_INCREMENT_MASK	;выделяем приращение задержки для неприоритетного перемещения
	rla
	rla	
	rla	
	rla	;*16
	;Чем больше приращение error, тем чаще приращение неприоритетного направления
	
	bit OBJECT_FLAGS_BIT_MISSILE_IS_VERTICAL,b
	jr z,_1OperateMissile	;преемущественно горизонтальное перемещение
	;jr c,_1OperateMissile	;преемущественно горизонтальное перемещение

	;преемущественно вертикальное перемещение
	add a,e
	ld e,a	;накапливаемая error
	jr nc,_2OperateMissile	;приращение неприоритетного направления делать пока не надо
	;Делаем приращение неприоритетного направления
	ld a,c
	sub 2
	jr c,_6OperateMissile
	ld c,a
_2OperateMissile
	;безусловно делаем приращение Y
	ld a,l
	ld hl,22*8 * 256 + 16	;h - максимально допустимая координата Y	;l - минимально допустимая координата Y
	call ObjectYCoordinate
	ret c
_6OperateMissile	
	jp DeleteObject

_1OperateMissile
	;преемущественно горизонтальное перемещение
	add a,e
	ld e,a	;накапливаемая error
	jr nc,_4OperateMissile	;приращение неприоритетного направления делать пока не надо
	;Делаем приращение неприоритетного направления
	ld a,l
	ld hl,22*8 * 256 + 16	;h - максимально допустимая координата Y	;l - минимально допустимая координата Y
	call ObjectYCoordinate 	
	jr nc,_6OperateMissile

_4OperateMissile
	;безусловно делаем приращение X
	ld a,c
	sub 2
	jr c,_6OperateMissile
	ld c,a	
	ret
	
_11OperateMissile	
	ld a,SOUND_EFFECT_EVENT_MISSLE_EXPLOSION
	call SoundEffectEvent
	jp ReplaceWithExplosionObject
;}

OperateBubble ;{
	bit BUBBLE_SPRITE_BIT_COLLISION_UP,e
	jr nz,_1OperateBubble	;удаляем

	;приращение координаты X
	ld a,(LandscapeSpeed)
	ld h,a
	ld a,c
	sub h
	jr c,_1OperateBubble	;удаляем
	ld c,a
	
	;приращение по Y через раз
	ld a,(FrameCount)
	and %00000010
	ret z

	ld a,-1	;прибавляемое приращение
	ld hl,255*256 + BUBBLE_MIN_Y	;h - максимально допустимая координата Y, l - минимально допустимая координата Y
	call ObjectYCoordinate	
	ret c	;всё нормально
_1OperateBubble	
	jp DeleteObject
;}

;--------------------------------------------------------------
;Вычисление адреса спрайта для объекта
ProceduresGetAdrSprite

GetAdrSpriteLauncher ;{
	;номер спрайта определяем по последней выпущенной пуле
	
	ld hl,Launcher
	xor a	;номер спрайта
	bit OBJECT_FLAGS_BIT_LAUNCHER_ON_BOTTOM,b
	jr nz,_1GetAdrSpriteLauncher
	add a,4	;номер спрайта

_1GetAdrSpriteLauncher
	bit OBJECT_FLAGS_BIT_LAUNCHER_IS_READY,b
	jr z,_1GetAdrSpriteMineHawser

	bit OBJECT_FLAGS_BIT_LAUNCHER_IS_VERTICAL,b
	jr z,_2GetAdrSpriteLauncher
	inc a
	inc a
	
_2GetAdrSpriteLauncher
	bit OBJECT_FLAGS_BIT_LAUNCHER_IS_ANGLE,b
	jr nz,_1GetAdrSpriteMineHawser
	inc a
	jr _1GetAdrSpriteMineHawser
;}

GetAdrSpriteHawser ;{
	ld hl,Hawser
	jr _1GetAdrSpriteMineHawser
;}

GetAdrSpriteBullet ;{
	ld hl,Bullet
	jr _1GetAdrSpriteMineHawser
;}

GetAdrSpriteBomb ;{
	ld hl,Bomb
	jr _1GetAdrSpriteMineHawser
;}

GetAdrSpriteBoard ;{
	ld hl,Board
	jr _1GetAdrSpriteMineHawser
;}

GetAdrSpriteBeamTail ;{
;}

GetAdrSpriteSEmpty ;{
	ld hl,SEmpty
	jr _1GetAdrSpriteMineHawser
;}

GetAdrSpriteGun ;{
	ld hl,Gun
_1GetAdrSpriteGun	
	and #0F
	jr _2GetAdrSpriteMineHawser
;}

GetAdrSpriteExplosion ;{
	ld a,e	;фаза взрыва
	ld hl,Explosion
	jr _1GetAdrSpriteMineHawser
;}

GetAdrSpriteCruiserLeft ;{
	ld hl,CruiserLeft
	jr _1GetAdrSpriteMineHawser
;}

GetAdrSpriteCruiserRight ;{
	ld hl,CruiserRight
	jr _1GetAdrSpriteMineHawser
;}

GetAdrSpriteShield ;{
	ld hl,Shield
	jr _1GetAdrSpriteMineHawser
;}

GetAdrSpriteMineFloat ;{
	ld hl,MineFloat
	bit OBJECT_FLAGS_BIT_MINE_IS_FLOATING,b
	jr nz, _1GetAdrSpriteMineHawser
	jr _3GetAdrSpriteMineHawser
;}

GetAdrSpriteMineHawser ;{
_3GetAdrSpriteMineHawser	
	ld hl,MineHawser
_1GetAdrSpriteMineHawser
	and 7
_2GetAdrSpriteMineHawser
	rla
_4GetAdrSpriteMineHawser
;расчитывает адрес спрайта
;IN:	a - порядковый номер*2
;	l - указатель (low) группы спрайтов
;OUT:	
	add a,l
	ld l,a
	push de
	ld e,(hl)
	inc l
	ld d,(hl)
	pop hl		;восстанавливаем de
	ex de,hl	;восстанавливаем de
	ld (AdrSprite + 1),hl
	ret		;jp GetSpriteTable
;}

GetAdrSpriteLaser ;{
	ld hl,Laser
	and #0F
	jr _2GetAdrSpriteMineHawser
;}

GetAdrSpriteBeamBody ;{
	ld hl,Beam
	jr _1GetAdrSpriteMineHawser
;}

GetAdrSpriteRock ;{
	ld hl,Rock
	bit OBJECT_FLAGS_BIT_ROCK_IS_FALLING,b
	jr z,_1GetAdrSpriteMineHawser
	ld hl,RockFalling
	jr _1GetAdrSpriteMineHawser
;}

GetAdrSpriteSubmarine ;{

	ld hl,Submarine
	and %00000111
	bit 2,(iy  + IDX_VARIABLES_FRAME_COUNT)
	jr z,_2GetAdrSpriteMineHawser
	or  %00001000
	jr _2GetAdrSpriteMineHawser
;}

GetAdrSpriteBox ;{
	ld hl,Box0
	ld (AdrSprite + 1),hl
	ret
;}

GetAdrSpriteTorpedo ;{
	ld hl,Torpedo
	jr _1GetAdrSpriteMineHawser
;}

GetAdrSpriteReactor ;{
	ld hl,Reactor
	jr _1GetAdrSpriteMineHawser
;}

GetAdrSpriteBubble ;{
	ld hl,Bubble
	jr _1GetAdrSpriteMineHawser
;}

GetAdrSpriteMissle ;{
	ld hl,Missle
	and %00000110
	jr _4GetAdrSpriteMineHawser
;}

;Обработка всех объектов в массиве ObjectData
;Вычисление адресов и координат спрайтов и Заполнение ими буферов спрайтов
OperateObjects ;{
	ld hl,ObjectData

_1OperateObjects
	ld a,(hl)	;адрес (младший байт) процедуры обработки объекта
	or a
	jr nz,OperateObject

	ld a,l
_2OperateObjects	
	add a,OBJECT_SIZE
	ret z
	ld l,a
	jr _1OperateObjects
;}

;Оперирование одним объектом
;IN:	a - тип объекта
;	l - адрес объекта
OperateObject ;{
	ld c,l	;сохраним адрес объекта
	;составляем стек вызовов подпрограмм
	ld l,a
	ld h,high ObjectInitData
	ld e,(hl)
	inc l
	ld d,(hl)
	inc l
	push de	;Fill

	ld e,(hl)
	inc l
	ld d,(hl)
	inc l
	push de	;GetSpriteTable

	ld e,(hl)
	inc l
	ld d,(hl)
	inc l
	push de	;GetAdrSprite

	ld de,OperateObjectSaveVariables
	push de	;адрес возврата из OperateObject
	
	ld e,(hl)
	inc l
	ld d,(hl)
	push de	;OperateObject

	ld h,high ObjectData
	ld l,c	;hl адрес объекта

	ld a,l
	ld lx,a		;lx - адрес объекта
	ex af,af'	;a' - адрес объекта
	
	;оперируем объектом
	;для начала загрузим переменные объекта
	inc l
	ld c,(hl)	;X
	inc l
	ld b,(hl)	;флаги
	inc l
	ld e,(hl)	;параметр
	inc l
	ld d,(hl)	;Y
	ret	;call ProceduresOperateObject выполняем обработку
;}	

;заполнение буферов спрайтов
;Формат буфера:
;0,1 - адрес процедуры
;2,3 - адрес спрайта
;4,5 - адрес экрана
;6,7 - сохраненный sp
;IN:	;a' - указатель на адреса начал знакострок и адреса буферов спрайтов для след знакостроки
;	de - адрес спрайта
;	bc - адрес экрана
;	hl - адрес буфера спрайтов
;	hl'- адрес таблицы для заполнения спрайта
;	b' - количество повторов последней знакостроки этого спрайта по вертикали сверху вниз
;	a  - ==0 должно
FillSpriteBuffers ;{
	;загружаем адрес перехода
	xor (FillSpriteBuffersExit - FillSpriteBuffersCommandForRepeat - 2) xor (FillSpriteBuffersExitRepeat - FillSpriteBuffersCommandForRepeat - 2)
;}

FillRepeatedSpriteBuffers ;{
	;загружаем адрес перехода
	xor (FillSpriteBuffersExitRepeat - FillSpriteBuffersCommandForRepeat - 2)
	;настраиваем адрес перехода
	ld (FillSpriteBuffersCommandForRepeat + 1),a

_1FillSpriteBuffers
	ld a,(hl)
	sub 8
	ld (hl),a
	add a,8
	ld l,a
	dec l

	;сохраненный sp
	ld (hl),h
	dec l
	ld (hl),a
	dec l
	
	;адрес экрана
	ld (hl),b
	dec l	
	ld (hl),c
	dec l
		
	;адрес спрайта
	ld (hl),d
	dec l
	ld (hl),e
	dec l	
	
	;возьмем из таблицы адрес процедуры
	exx	;hl - адрес таблицы
	ld e,(hl)
	inc l
	ld d,(hl)	;de - адрес процедуры
	inc l
	push de
	ld a,(hl)	;Приращение для адреса спрайта
	inc l
	or a
	exx
FillSpriteBuffersCommandForRepeat
	jr z,FillSpriteBuffersExitRepeat	;заканчиваем

	;прибавляем к адресу спрайта приращение
	;MacroAddDEA
	add a,e	
	ld e,a
	jr nc,_7FillSpriteBuffers
	inc d
_7FillSpriteBuffers		

	ld a,c		;временно сохраним low экрана

	;адрес процедуры
	pop bc
	ld (hl),b
	dec l
	ld (hl),c

	;переходим к след. знакостроке и буферу спрайтов
	push de
	ld h,high SpriteBufferPtrs
	ex af,af'
	ld l,a	
	inc l	;пропустили low
	ld b,(hl)	;high
	inc l
	ld e,(hl)
	inc l
	ld d,(hl)
	inc l
	ld a,l
	ex af,af'
	add a,#20
	ld c,a		;low

	ex de,hl
	pop de
	jr _1FillSpriteBuffers

	;заканчиваем без возможности повтора
FillSpriteBuffersExit 
	;заталкиваем последний адрес процедуры
	;адрес процедуры
	pop bc
	ld (hl),b
	dec l
	ld (hl),c
	;jp OperateNextObject	;переход к след. объекту
;}

;переходим к след. объекту
OperateNextObject ;{
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
	ld a,2271/BEEP_SFX_TIMER_TACTS_KOEF	;учитываем отработанное время на 1 объект (усредненное по первому экрану)
	call TrySFXPlayer4
	endif
	
	ld a,lx
	ld h,high ObjectData
	jp _2OperateObjects
;}

	;заканчиваем с возможностью повтора
FillSpriteBuffersExitRepeat ;{
	;Далее вычислять адрес спрайта не надо
	;сохраняем его на века
	ld (_4FillSpriteBuffers + 1),de	;адрес спрайта

	ld a,c		;временно сохраним low экрана

	;заталкиваем последний адрес процедуры
	;адрес процедуры
	pop de
	ld (hl),d
	dec l
	ld (hl),e

	;Далее вычислять адрес процедуры печати не надо
	;сохраняем его на века
	ld (_3FillSpriteBuffers + 1),de	;адрес процедуры

	exx
	dec b
	jr z,OperateNextObject	;переход к след. объекту
			
	;иначе повторяем для последнего адреса процедуры b раз
	ld c,a	;low экрана
_2FillSpriteBuffers
	;переходим к след. знакостроке и буферу спрайтов
	ld h,high SpriteBufferPtrs0
	ex af,af'
	ld l,a	;hl - указатель на буфера и адреса экрана
	add a,4
	ex af,af'
	
	inc l	;пропустили low

	ld d,(hl)	;d - high экрана
	inc l

	ld a,(hl)
	inc l
	ld h,(hl)
	ld l,a	;hl - адрес буфера

	ld a,c
	add a,#20
	ld c,a		;c - low экрана

	ld a,(hl)
	sub 8
	ld (hl),a
	add a,8
	ld l,a
	dec l

	;сохраненный sp
	ld (hl),h
	dec l
	ld (hl),a
	dec l
	
	;адрес экрана
	ld (hl),d
	dec l	
	ld (hl),c
	dec l
	
	;адрес спрайта
_4FillSpriteBuffers
	ld de,#0000	
	ld (hl),d
	dec l
	ld (hl),e
	dec l

	;адрес процедуры
_3FillSpriteBuffers	
	ld de,#0000
	ld (hl),d
	dec l
	ld (hl),e

	djnz _2FillSpriteBuffers	;повтор еще раз для такого же спрайта
	jr OperateNextObject
;}

;заполнение буферов спрайтов и буфера очистки
;Формат буфера:
;0,1 - адрес процедуры
;2,3 - адрес спрайта
;4,5 - адрес экрана
;6,7 - сохраненный адрес объекта
;IN:	;a' - указатель на адреса начал знакострок и адреса буферов спрайтов
;	de - адрес спрайта
;	bc - адрес экрана
;	hl - адрес буфера спрайтов
;	hl'- адрес таблицы для заполнения спрайта
;	lx - адрес объекта
FillTwoBuffers ;{
	;вначале заполним чистящий буфер
	push bc	;адрес экрана
	push de	;адрес спрайта

	;возьмем из таблицы адрес процедуры
	exx	;hl - адрес таблицы
	pop de	;адрес спрайта

	ld c,(hl)
	inc l
	ld b,(hl)	;bc - адрес процедуры Clear
	inc l

	ex (sp),hl	;на стек - адрес таблицы, hl - адрес экрана
	push hl

	;Заполняем чистящий буфер
_1FillTwoBuffers	
	ld hl,ClearnBuffer0
	ld l,(hl)

	;адрес процедуры Clear
	ld (hl),c
	inc l
	ld (hl),b
	inc l

	;адрес спрайта
	ld (hl),e
	inc l
	ld (hl),d
	inc l
	
	pop bc
	;адрес экрана
	ld (hl),c
	inc l
	ld (hl),b
	inc l	
	
	ex (sp),hl	;hl - адрес таблицы, на стек - адрес чистящего буфера
	ld a,(hl)	;Приращение для адреса спрайта
	inc l
	or a
	jr z,_3FillTwoBuffers	;заканчиваем
	
_5FillTwoBuffers	
	ld hx,a		;Приращение для адреса спрайта
	ld e,(hl)
	inc l
	ld d,(hl)	;de - адрес процедуры Prn
	inc l
	push de
	

	;Заполняем буфер спрайтов
	exx
	
	ld a,(hl)
	sub 8
	ld (hl),a
	add a,8
	ld l,a
	dec l

	;адрес экрана
	ld (hl),b
	dec l	
	ld (hl),c
	dec l

	;адрес спрайта
	ld (hl),d
	dec l
	ld (hl),e
	dec l	

	;сохраненный указатель на объект
	ld a,lx
	add a,3	
	ld (hl),a
	dec l
	xor a
	ld (hl),a
	dec l

	ld a,hx
	
	;MacroAddDEA
	add a,e	
	ld e,a
	jr nc,_6FillTwoBuffers
	inc d
_6FillTwoBuffers	
	

	ld a,c	;временно сохраним low экрана
	
	pop bc	;адрес процедуры Prn
	;адрес процедуры Prn
	ld (hl),b
	dec l
	ld (hl),c
	
	;переходим к след. знакостроке и буферу спрайтов
	push de	;адрес спрайта
	;возьмем адрес след. знакостроки и адрес след. буфера спрайтов
	ld h,high SpriteBufferPtrs
	ex af,af'
	ld l,a	
	inc l	;пропустили low
	ld b,(hl)	;high
	inc l
	ld e,(hl)
	inc l
	ld d,(hl)	;de - адрес буфера спрайтов
	inc l
	ld a,l
	ex af,af'
	add a,#20
	ld c,a		;low экрана

	ex de,hl
	pop de	;адрес спрайта
	

	
	;Продолжаем опять с заполнения чистящего буфера	
	push bc	;адрес экрана

	exx
	pop bc	;адрес экрана
	pop de	;адрес чистящего буфера
	ex de,hl	;hl - адрес чистящего буфера, de - адрес таблицы
	;В чистящий буфер теперь добавляем только адрес экрана
	;адрес экрана
	ld (hl),c
	inc l
	ld (hl),b
	inc l	
	push hl	;адрес чистящего буфера	
	ex de,hl	;hl - адрес таблицы
	ld a,(hl)	;Приращение для адреса спрайта
	inc l
	or a
	jr nz,_5FillTwoBuffers	;заканчиваем


_3FillTwoBuffers	
	;заканчиваем
	;Заполняем буфер спрайтов, закрываем чистящий буфер
	ld e,(hl)
	inc l
	ld d,(hl)	;de - адрес процедуры Prn
	push de	
	
	exx
	
	ld a,(hl)
	sub 8
	ld (hl),a
	add a,8
	ld l,a
	dec l

	;адрес экрана
	ld (hl),b
	dec l	
	ld (hl),c
	dec l

	;адрес спрайта
	ld (hl),d
	dec l
	ld (hl),e
	dec l	

	;сохраненный указатель на объект
	ld a,lx
	add a,3	
	ld (hl),a
	dec l
	xor a
	ld (hl),a
	dec l
	
	pop bc
	;заталкиваем последний адрес процедуры
	;адрес процедуры Prn
	ld (hl),b
	dec l
	ld (hl),c
	
	;закрываем чистящий буфер
	pop hl
	ld a,l	;адрес своб. места
	ld l,0	;адрес свободного места
	ld (hl),a	;сохранили адрес своб. места
	
	jp OperateNextObject	;переход к след. объекту	
;}

OperateObjectSaveVariables ;{
	;восстанавливаем адрес объекта
	ld a,lx
	ld l,a
	ld h,high ObjectData
	;сохраняем переменные
	inc l
	ld (hl),c	;X
	inc l
	ld (hl),b	;флаги
	inc l
	ld (hl),e	;параметр
	inc l
	ld (hl),d	;Y

	;IN:	b,c,d,e
	ld a,c
	ret	;call ProceduresGetAdrSprite	;de. Изменяет hl, de
	;OUT:	de - адрес спрайта
;}	

OperateObjectSaveSpriteTable ;{
	;сохраняем всё в альтернативщине
	ld a,e
	push hl
	exx
	pop hl
	ld b,a
	exx	

;узнаем адрес буфера спрайтов для строки в которой расположен верх спрайта
;и адрес экрана
;IN:	d - Y
;	c - приведенный X 
;OUT:	de - адрес буфера спрайтов для верха спрайта
;	bc - адрес экрана для верха спрайта
;	a' - указатель на адреса начал знакострок и адреса буферов спрайтов для след знакостроки
;	изменяет hl
CalculateSpriteBuffer
	ld h,high SpriteBufferPtrs
	ld a,d	;Y
	rra
	and %01111100	;Y/8*4
	ld l,a	;hl - указатель на адрес начала знакостроки

	;теперь с X
	ld a,c	;X
	rra
	rra
	rra
	and %00011111	;/8
	add a,(hl)	;получили адрес low экрана
	inc l
	ld c,a		;c - low экрана

	;теперь с Y
	ld a,d	;Y
	and #07
	add a,(hl)	;получили точный high экрана
	inc l
	ld b,a		;b - high экрана

	ld e,(hl)
	;dec e
	inc l
	ld d,(hl)	;de - адрес буфера спрайтов
	inc l
	ld a,l
	ex af,af'	;a' - указатель на адреса начал знакострок и адреса буферов спрайтов для след знакостроки

AdrSprite
	ld hl,#0000	;hl - адрес спрайта
	ex de,hl
	xor a
	ret	;jr FillTwoBuffers
;}

EndObjects
