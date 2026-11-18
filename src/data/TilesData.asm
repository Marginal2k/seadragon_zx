
	display $, ' свободно ', /D, low (256 - low $), ' байт перед Tiles'
	ALIGN 256
	display $, " ", /D, $, "                Размер=", /D, EndTilesData - $, " TilesData.zx"
;спрайты тайлов
Tiles ;{
		incbin "tiles/Tiles.bin"
TilesSingle0 = Tiles
TilesDouble0 = Tiles + 256*8*1

EndTiles
;}

EndTilesData
