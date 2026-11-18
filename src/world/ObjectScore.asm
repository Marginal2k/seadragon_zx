	display $, " ", /D, $, "                Размер=", /D, EndObjectScore - $, " ObjectScore.zx"

;Таблица очков за попадание в объекты (не за уничтожение!)
;За уничтожение объектов очки прописаны в процедурах управления объектами
;Хранится число делённое на 2 для 1 уровня
ObjectScore
;	;TYPE_OBJECT_NULL
;	db #00
;	db #00
;
;	;TYPE_OBJECT_GUN
;	db #00
;	db #00
;
;	;TYPE_OBJECT_EMPTY
;	db #00
;	db #00
;
;	;TYPE_OBJECT_EXPLO
;	db #00
;	db #00
;
;	;TYPE_OBJECT_CRUISER_LEFT
;	db #00
;	db #00
;
;	;TYPE_OBJECT_CRUISER_RIGHT
;	db #00
;	db #00
;
;	;TYPE_OBJECT_LASER
;	db #00
;	db #00
;
;	;TYPE_OBJECT_BEAM_BODY
;	db #00
;	db #00
;
;	;TYPE_OBJECT_ROCK
;	db #00
;	db #00
;
;	;TYPE_OBJECT_TORPEDO
;	db #00
;	db #00
;
;	;TYPE_OBJECT_SUBMARINE
;	db #00
;	db #00
;	
;	;TYPE_OBJECT_DETONATION	
;	db #00
;	db #00
;
;	;пузырьки TYPE_OBJECT_BUBBLE
;	db #00
;	db #00
;
;	;бокс для пусковой установки TYPE_OBJECT_BOX
;	db #00
;	db #00

	;мина	TYPE_OBJECT_MINE_FLOAT
	db #25	
	db #00	;25 Очков

	;мина	TYPE_OBJECT_MINE_HAWSER
	db #30	
	db #00	;30 очков

	;щит TYPE_OBJECT_SHIELD
	db #10	
	db #00	;10 очков

	;реактор TYPE_OBJECT_REACTOR
	db #50
	db #02	;250 очков!

	;пусковая установка TYPE_OBJECT_LAUNCHER
	db #10	
	db #00	;10 очков	
;	db #50
;	db #01	;150 очков!

	;бомба корабля	TYPE_OBJECT_BOMB
	db #00
	db #01	;100 очков!

	;пуля ракетной установки TYPE_OBJECT_MISSILE
	db #05	
	db #00	;5 очков

	;TYPE_OBJECT_BULLET
	db #00
	db #00	;0 очков

	;борт щита TYPE_OBJECT_BOARD
	db #05	
	db #00	;5 очков!

	;трос	TYPE_OBJECT_HAWSER
	db #00
	db #00	; очков!

	if high ($ - 1) != high ObjectScore
		assert 0
		display "Ошибка! Данные очков за объекты не в одном сегменте"
	endif
	
EndObjectScore
	
