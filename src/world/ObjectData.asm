;Сегмент данных о текущих объектах
	display $, ' свободно ', /D, low (256 - low $), ' байт перед ObjectData'
	ALIGN 256
	display $, " ", /D, $, "                Размер=", /D, EndObjectData - $, " ObjectData.zx"
ObjectData ;{
	;торпеды
TorpedosData
	ds OBJECT_SUBMARINE_MAX_TORPEDOS * OBJECT_SIZE, 0
TorpedosDataEnd

XorObjectsData
	;XOR объекты
	ds OBJECT_NUMBER_OF_XOR_OBJECTS * OBJECT_SIZE, 0
XorObjectsDataEnd

	;подлодка
SubmarineData
	db 0
SubmarineX
	db 0
SubmarineFlags
	db 0
SubmarineParameter
	db 0
SubmarineY
	db 0

	db 0
	db 0
	db 0
SubmarineDataEnd

MissleData
	ds OBJECT_NUMBER_OF_MISSLE_OBJECTS * OBJECT_SIZE, 0
MissleDataEnd

;OtheObjectsData

	ALIGN 256
EndObjectData	
;}

