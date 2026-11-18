
;данные для инициализации объектов
;по 4 байта на каждый объект
;0,1	- адрес процедуры заполнения  буферов спрайтов
;2,3	- адрес процедуры вычисления адреса таблицы заполнения буферов спрайтов
;4,5	- адрес процедуры вычисления адреса спрайта
;6,7	- адрес процедуры обработки объекта
;8	- количестов очков за уничтожение

	display $, ' свободно ', /D, ObjectInitData - $, ' байт перед ObjectInitData'
	ALIGN 256
	display $, " ", /D, $, "                Размер=", /D, EndObjectInitData - $, " ObjectInitData.zx"
	
;Должен начинаться обязательно с начала сегмента
ObjectInitData ;{
	;TYPE_OBJECT_NULL
	dw 0
	dw 0
	dw 0
	dw 0

	;TYPE_OBJECT_GUN
	dw FillSpriteBuffers
	dw GetDSTable
	dw GetAdrSpriteGun
	dw OperateGun

	;TYPE_OBJECT_EMPTY
	dw FillRepeatedSpriteBuffers
	dw GetSSTable
	dw GetAdrSpriteSEmpty
	dw OperateSEmpty

	;TYPE_OBJECT_EXPLO
	dw FillSpriteBuffers
	dw GetDSTable
	dw GetAdrSpriteExplosion
	dw OperateExplosion

	;TYPE_OBJECT_CRUISER_LEFT
	dw FillSpriteBuffers
	dw GetDSTable
	dw GetAdrSpriteCruiserLeft
	dw OperateCruiserLeft

	;TYPE_OBJECT_CRUISER_RIGHT
	dw FillSpriteBuffers
	dw GetDSTable
	dw GetAdrSpriteCruiserRight
	dw OperateCruiserRight

	;TYPE_OBJECT_LASER
	dw FillSpriteBuffers
	dw GetDSTable
	dw GetAdrSpriteLaser
	dw OperateLaser

	;TYPE_OBJECT_BEAM_BODY
	dw FillRepeatedSpriteBuffers
	dw GetSSTable
	dw GetAdrSpriteBeamBody
	dw OperateBeamBody

	;TYPE_OBJECT_ROCK
	dw FillSpriteBuffers
	dw GetDSTable
	dw GetAdrSpriteRock
	dw OperateRock

	;TYPE_OBJECT_TORPEDO
	dw FillTwoBuffers
	dw GetTSTable
	dw GetAdrSpriteTorpedo
	dw OperateTorpedo

	;TYPE_OBJECT_SUBMARINE
	dw FillTwoBuffers
	dw GetQSTable
	dw GetAdrSpriteSubmarine
	dw OperateSubmarine

	;TYPE_OBJECT_DETONATION	
	dw FillSpriteBuffers
	dw GetDSTable
	dw GetAdrSpriteExplosion
	dw OperateDetonation

	;пузырьки TYPE_OBJECT_BUBBLE
	dw FillTwoBuffers
	dw GetBSTable
	dw GetAdrSpriteBubble
	dw OperateBubble

	;бокс для пусковой установки TYPE_OBJECT_BOX
	dw FillSpriteBuffers
	dw GetDSTable
	dw GetAdrSpriteBox
	dw OperateBox

	;мина	TYPE_OBJECT_MINE_FLOAT
	dw FillSpriteBuffers
	dw GetDSTable
	dw GetAdrSpriteMineFloat
	dw OperateMineFloat

	;мина	TYPE_OBJECT_MINE_HAWSER
	dw FillSpriteBuffers
	dw GetDSTable
	dw GetAdrSpriteMineHawser
	dw OperateMineHawser

	;щит TYPE_OBJECT_SHIELD
	dw FillSpriteBuffers
	dw GetDSTable
	dw GetAdrSpriteShield
	dw OperateShield

	;реактор TYPE_OBJECT_REACTOR
	dw FillSpriteBuffers
	dw GetDSTable
	dw GetAdrSpriteReactor
	dw OperateReactor

	;пусковая установка TYPE_OBJECT_LAUNCHER
	dw FillSpriteBuffers
	dw GetDSTable
	dw GetAdrSpriteLauncher
	dw OperateLauncher

	;бомба корабля	TYPE_OBJECT_BOMB
	dw FillSpriteBuffers
	dw GetSSTable
	dw GetAdrSpriteBomb
	dw OperateBomb

	;пуля ракетной установки TYPE_OBJECT_MISSILE
	dw FillTwoBuffers
	dw GetBSTable
	dw GetAdrSpriteMissle
	dw OperateMissile

	;TYPE_OBJECT_BULLET
	dw FillSpriteBuffers
	dw GetSSTable
	dw GetAdrSpriteBullet
	dw OperateBullet

	;борт щита TYPE_OBJECT_BOARD
	dw FillRepeatedSpriteBuffers
	dw GetSSTable
	dw GetAdrSpriteBoard
	dw OperateBoard

	;трос	TYPE_OBJECT_HAWSER
	dw FillRepeatedSpriteBuffers
	dw GetHSTable
	dw GetAdrSpriteHawser
	dw OperateHawser

	if high ($ - 1) != high ObjectInitData
		assert 0
		display "Переполнение параметров инициализации объектов"
	endif
	display $
;}

EndObjectInitData
