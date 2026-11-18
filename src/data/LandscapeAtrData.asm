	display $, " ", /D, $, "                Размер=", /D, EndLandscapeAtrData - $, " LandscapeAtrData.zx"

;Атрибуты ландшафта
;Формат одной строки
;0 - значение атрибута
;1 - координата X в столбце ландшафта (младший байт)
;Отдельно хранятся 20 указателей на начало всех 20 строк в куче
	ALIGN 2
InitialLineAtrPtrs
LandscapeAtr
	incbin "landscape/LandscapeAttr.bin"
LanddataAtr=LandscapeAtr+NUMBER_OF_ZNAKOLINES*2	;0x0000E7E8	#3C #75
EndLanddataAtr

	if (EndLandscapeAtrXCoordinates - LandscapeAtrXCoordinates) != 1+((EndLanddataAtr - LanddataAtr)/2)
		assert 0
		display 'Ошибка: Размер зарезервированной области на координаты атрибутов ландшафта неточен'
		display 'укажите ds ', /D, 1+((EndLanddataAtr - LanddataAtr)/2), ' в модуле LandscapeXCoordinates.zx'
	endif

	;пересчитываем относительные указатели в абсолютные
	ORG InitialLineAtrPtrs
	lua ALLPASS
	for i= 1 ,_c("NUMBER_OF_ZNAKOLINES"), 1 do
	_pc ("	dw LanddataAtr+"..tostring(  sj.get_byte(sj.current_address)+sj.get_byte(sj.current_address+1)*256  )  )
	end
	endlua
	ORG EndLanddataAtr

EndLandscapeAtrData
