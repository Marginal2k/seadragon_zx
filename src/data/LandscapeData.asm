	
	ALIGN 4
	display $, " ", /D, $, "                Размер=", /D, EndLandscapeData - $, " LandscapeData.zx"
;формат для 1 тайла:
;0 - адрес (Lo) процедуры печати тайла
;1 - адрес (Hi) процедуры печати тайла 
;2 - адрес тайла
;3 - X тайла в ландшафте или
;    или адрес экрана
;Отдельно хранятся 20 указателей на начало всех 20 строк в куче
InitialLinePtrs
Landscape
	incbin "landscape/Landscape.bin"
Landdata=Landscape+NUMBER_OF_ZNAKOLINES*2
EndLanddata

	if (EndLandscapeXCoordinates - LandscapeXCoordinates) != 1+((EndLanddata - Landdata)/4)
		assert 0
		display 'Ошибка: Размер зарезервированной области на координаты тайлов ландшафта неточен'
		display 'укажите ds ', /D, 1+((EndLanddata - Landdata)/4), ' в модуле LandscapeXCoordinates.zx'
	endif


	;пересчитываем относительные указатели в абсолютные
	ORG InitialLinePtrs
	lua ALLPASS
	for i= 1 ,_c("NUMBER_OF_ZNAKOLINES"), 1 do
		_pc ("	dw Landdata+"..tostring(  sj.get_byte(sj.current_address)+sj.get_byte(sj.current_address+1)*256  )  )
	end
	endlua
	
;4) записывает адрес процедуры печати тайла (младший байт только)
;5) записывает вместо номера тайла его адрес (младший байт)
	lua ALLPASS 
	
	--;возвращает младший адрес процедуры печати тайла по его коду
	function GetAddressOfProcedureForPrintTile(tileCode)
		--;берем группу
		group = _c(tileCode .. " and %11100000")
		code =  _c(tileCode .. " and %00011111")
		if group == 1*32 then
			adrOfProcedure = _c("low PrnSingleTile")
			size = _c("SINGLE_TILE_SIZE")
		else
			adrOfProcedure = _c("low PrnDoubleTile") 
			size = _c("DOUBLE_TILE_SIZE")
		end
		
		adrOfTile = size * code
		
		return adrOfProcedure, adrOfTile
	end
	
	linePtr = _c("InitialLinePtrs")
	nextLinePtr = linePtr + 2

	addressLine = sj.get_byte(linePtr) + sj.get_byte(linePtr+1)*256
	nextAddressLine = sj.get_byte(nextLinePtr) + sj.get_byte(nextLinePtr+1)*256

	for i= 1 ,_c("NUMBER_OF_ZNAKOLINES"), 1 do
		while addressLine<nextAddressLine do
			adrOfProcedure = 0
			adrOfTile = 0
			adrOfProcedure, adrOfTile = GetAddressOfProcedureForPrintTile(	sj.get_byte(addressLine+2)	)
			_pc("	ORG "..(addressLine))
			_pc("	db "..adrOfProcedure)
			_pc("	ORG "..(addressLine + 2))
			_pc("	db low "..adrOfTile)
			addressLine = addressLine + 4
		end
		
		linePtr = nextLinePtr
		nextLinePtr = linePtr + 2

		addressLine = nextAddressLine
		
		if nextLinePtr < _c("Landdata") then
			nextAddressLine = sj.get_byte(nextLinePtr) + sj.get_byte(nextLinePtr+1)*256
		else
			nextAddressLine = _c("EndLanddata")
		end
	end
	
	endlua
	ORG EndLanddata
EndLandscapeData
