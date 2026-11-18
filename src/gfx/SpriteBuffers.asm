
;буферы спрайтов для каждой строки 
;последний байт - это адрес начала буфера
;первые 2 строки не используются. Можно их использовать для чего-то еще
;SpriteBuffer00	ds SIZE_OF_SPRITE_BUFFER - 3,0	;не исппльзуется для вывода, но используется для заполнения
;		dw EndParseSpriteBuffer
;		db SIZE_OF_SPRITE_BUFFER*1 - 3
;
;SpriteBuffer01	ds SIZE_OF_SPRITE_BUFFER - 3,0	;не исппльзуется для вывода, но используется для заполнения
;		dw EndParseSpriteBuffer
;		db SIZE_OF_SPRITE_BUFFER*2 - 3
;		
	ALIGN 128
	display $, " ", /D, $, "                Размер=", /D, EndSpriteBuffers - $, " SpriteBuffers.zx"
	display $, ' свободно ', /D, SpriteBuffer02 - $, ' байт перед SpriteBuffer02'
SpriteBuffer02	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer02 + SIZE_OF_SPRITE_BUFFER*1 - 3

;SpriteBuffers = SpriteBuffer02 - SIZE_OF_SPRITE_BUFFER*2 

SpriteBuffer03	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		ifdef WAVES
		dw PrnWaves0
		else
		dw EndParseSpriteBuffer
		endif
		db low SpriteBuffer03 + SIZE_OF_SPRITE_BUFFER*2 - 3

SpriteBuffer04	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		ifdef WAVES
		dw PrnWaves1	
		else
		dw EndParseSpriteBuffer
		endif
		db low SpriteBuffer04 + SIZE_OF_SPRITE_BUFFER*1 - 3

SpriteBuffer05	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer05 + SIZE_OF_SPRITE_BUFFER*2 - 3

SpriteBuffer06	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer06 + SIZE_OF_SPRITE_BUFFER*1 - 3

SpriteBuffer07	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer07 + SIZE_OF_SPRITE_BUFFER*2 - 3

SpriteBuffer08	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer08 + SIZE_OF_SPRITE_BUFFER*1 - 3

SpriteBuffer09	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer09 + SIZE_OF_SPRITE_BUFFER*2 - 3

SpriteBuffer10	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer10 + SIZE_OF_SPRITE_BUFFER*1 - 3

SpriteBuffer11	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer11 + SIZE_OF_SPRITE_BUFFER*2 - 3

SpriteBuffer12	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer12 + SIZE_OF_SPRITE_BUFFER*1 - 3

SpriteBuffer13	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer13 + SIZE_OF_SPRITE_BUFFER*2 - 3

SpriteBuffer14	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer14 + SIZE_OF_SPRITE_BUFFER*1 - 3

SpriteBuffer15	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer15 + SIZE_OF_SPRITE_BUFFER*2 - 3

SpriteBuffer16	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer16 + SIZE_OF_SPRITE_BUFFER*1 - 3

SpriteBuffer17	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer17 + SIZE_OF_SPRITE_BUFFER*2 - 3

SpriteBuffer18	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer18 + SIZE_OF_SPRITE_BUFFER*1 - 3

SpriteBuffer19	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer19 + SIZE_OF_SPRITE_BUFFER*2 - 3

SpriteBuffer20	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw EndParseSpriteBuffer
		db low SpriteBuffer20 + SIZE_OF_SPRITE_BUFFER*1 - 3

SpriteBuffer21	ds SIZE_OF_SPRITE_BUFFER - 3, 0
		dw RestoreSPAndReturn
		db low SpriteBuffer21 + SIZE_OF_SPRITE_BUFFER*2 - 3

;SpriteBuffer22	ds SIZE_OF_SPRITE_BUFFER - 3, 0
;		dw RestoreSPAndReturn
;		db SIZE_OF_SPRITE_BUFFER*1 - 3	;не исппльзуется для вывода, но используется для заполнения
;		
;SpriteBuffer23	ds SIZE_OF_SPRITE_BUFFER - 3, 0
;		dw RestoreSPAndReturn
;		db SIZE_OF_SPRITE_BUFFER*2 - 3	;не исппльзуется для вывода, но используется для заполнения
EndSpriteBuffers
;}

