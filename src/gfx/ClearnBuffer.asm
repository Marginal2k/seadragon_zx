	display $, ' свободно ', /D, ClearnBuffer0 - $, ' байт перед ClearnBuffer0'	
	ALIGN 512	;выравниваем чтобы старший адрес был четным
	display $, " ", /D, $, "                Размер=", /D, EndClearnBuffer - $, " ClearnBuffer.zx"
;Чистящий буфер
;Соответственно байт по адресу 1 есть адрес свободного места в буфере
ClearnBuffer0
	db 1
	dw RestoreSPAndReturn
	ds 256-3, 0
		
ClearnBuffer1	
	db 1
	dw RestoreSPAndReturn
	ds 256-3, 0

EndClearnBuffer
