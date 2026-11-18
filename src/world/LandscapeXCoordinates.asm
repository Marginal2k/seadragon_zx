	display $, " ", /D, $, "                Размер=", /D, EndXCoordinates - $, " LandscapeXCoordinates.zx"

;Сохраненные координаты X тайлов
;	display /D, 1+(EndLanddata - Landdata)/4
;LandscapeXCoordinates	ds 0+((EndLanddata - Landdata)/4), 0	;1026
LandscapeXCoordinates		ds 1349
EndLandscapeXCoordinates		

;Сохраненные координаты X атрибутов тайлов
;	display /D, 1+((EndLanddataAtr - LanddataAtr)/2)		;1773
;LandscapeAtrXCoordinates	ds 0+((EndLanddataAtr - LanddataAtr)/2), 0		;1773
LandscapeAtrXCoordinates	ds 1128
EndLandscapeAtrXCoordinates	

EndXCoordinates
