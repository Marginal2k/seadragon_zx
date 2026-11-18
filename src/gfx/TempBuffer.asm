
;Теневой промежуточный буфер под атрибуты экрана 
;(используется для скрытого вывода ландшафта)
	display $, ' свободно ', /D, StringBuffer - $, ' байт перед StringBuffer'
	ALIGN 256
	display $, " ", /D, $, "                Размер=", /D, EndTempBuffer - $, " TempBuffer.zx"
;Буфер для печати строки 32 символа
;Печать идет построчно 32 байта
;должен быть выровнен по 256
StringBuffer
	if StringBuffer mod 256 !=0
		assert 0
		display "Ошибка! StringBuffer должен быть выровнен по 256"
	endif

;Данные для записи управления
;Формат:
;- байт контрола
;- количество повторнений (если 0, то конец данных)
RobotControlRecordngData
	db 0
	
	;display $, ' свободно ', /D, ScreenAtrBuffer - $, ' байт перед ScreenAtrBuffer'
	ALIGN 64	;т.к. первые 2 знакострочки не используются, то выравниваем чтобы буфер начинался с #5820
ScreenAtrBuffer
	ds NUMBER_OF_ZNAKOLINES * SCREEN_WIDTH, 0
	
EndTempBuffer
