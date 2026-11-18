
;Указатели на буферы спрайтов и адреса начал знакострок
	display $, ' свободно ', /D, SpriteBufferPtrs0 - $, ' байт перед SpriteBufferPtrs0'
	ALIGN 256
	display $, " ", /D, $, "                Размер=", /D, EndSpriteBufferPtrs - $, " SpriteBufferPtrs.zx"
SpriteBufferPtrs0 ;{
	dw #4040			;адрес знакостроки экрана
	dw SpriteBuffer02 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #4040			;адрес знакостроки экрана
	dw SpriteBuffer02 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

SpriteBufferPtrs 
	dw #4040			;адрес знакостроки экрана
	dw SpriteBuffer02 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #4060
	dw SpriteBuffer03 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #4080
	dw SpriteBuffer04 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #40A0
	dw SpriteBuffer05 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #40C0
	dw SpriteBuffer06 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #40E0
	dw SpriteBuffer07 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #4800
	dw SpriteBuffer08 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #4820
	dw SpriteBuffer09 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #4840
	dw SpriteBuffer10 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #4860
	dw SpriteBuffer11 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #4880
	dw SpriteBuffer12 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #48A0
	dw SpriteBuffer13 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #48C0
	dw SpriteBuffer14 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #48E0
	dw SpriteBuffer15 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #5000
	dw SpriteBuffer16 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #5020
	dw SpriteBuffer17 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #5040
	dw SpriteBuffer18 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #5060
	dw SpriteBuffer19 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #5080
	dw SpriteBuffer20 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера

	dw #50A0
	dw SpriteBuffer21 + SIZE_OF_SPRITE_BUFFER - 1		;адрес указателя начала буфера
;}

EndSpriteBufferPtrs
