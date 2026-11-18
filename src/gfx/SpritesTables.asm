

	display $, ' свободно ', /D, TablePrnDS - $, ' байт перед TablePrnDS'
	ALIGN 256
	display $, " ", /D, $, "                Размер=", /D, EndSpritesTables - $, " SpritesTables.zx"
	
;Данные для заполнения буфера в зависимости от Y и клиппинга для спрайта двойной ширины
TablePrnDS ;{
		db low DSNoClip
		db low DSRight1Clip
		db low DSRight2Clip
		db low DSLeft2Clip
		db low DSLeft1Clip
	
DSNoClip	db low DSY0, low DSY0, low DSY2, low DSY2
		db low DSY4, low DSY4, low DSY6, low DSY6
DSRight1Clip	db low DSRight1ClipY0, low DSRight1ClipY0, low DSRight1ClipY2, low DSRight1ClipY2
		db low DSRight1ClipY4, low DSRight1ClipY4, low DSRight1ClipY6, low DSRight1ClipY6
DSRight2Clip	db low DSRight2ClipY0, low DSRight2ClipY0, low DSRight2ClipY2, low DSRight2ClipY2
		db low DSRight2ClipY4, low DSRight2ClipY4, low DSRight2ClipY6, low DSRight2ClipY6
DSLeft2Clip	db low DSLeft2ClipY0, low DSLeft2ClipY0, low DSLeft2ClipY2, low DSLeft2ClipY2
		db low DSLeft2ClipY4, low DSLeft2ClipY4, low DSLeft2ClipY6, low DSLeft2ClipY6
DSLeft1Clip	db low DSLeft1ClipY0, low DSLeft1ClipY0, low DSLeft1ClipY2, low DSLeft1ClipY2
		db low DSLeft1ClipY4, low DSLeft1ClipY4, low DSLeft1ClipY6, low DSLeft1ClipY6

;массивы для заполнения буфера в зависимости от Y и клиппинга
;Формат:
;0,1 - адрес процедуры
;2   - приращение для адреса спрайта

	;печать для Y=0,2,4,6 клиппинг слева 2 знак
DSLeft2ClipY0
	dw PrnDSLeft2ClipY0Znak0
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSLeft2ClipY0Znak1
	db 0

DSLeft2ClipY2
	dw PrnDSLeft2ClipY2Znak0
	db 3*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSLeft2ClipY2Znak1
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSLeft2ClipY2Znak2
	db 0

DSLeft2ClipY4
	dw PrnDSLeft2ClipY4Znak0
	db 2*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSLeft2ClipY4Znak1
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSLeft2ClipY4Znak2
	db 0

DSLeft2ClipY6
	dw PrnDSLeft2ClipY6Znak0
	db 1*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSLeft2ClipY6Znak1
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSLeft2ClipY6Znak2
	db 0
	
	;печать для Y=0,2,4,6 клиппинг слева 1 знак
DSLeft1ClipY0
	dw PrnDSLeft1ClipY0Znak0
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSLeft1ClipY0Znak1
	db 0

DSLeft1ClipY2
	dw PrnDSLeft1ClipY2Znak0
	db 3*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSLeft1ClipY2Znak1
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSLeft1ClipY2Znak2
	db 0

DSLeft1ClipY4
	dw PrnDSLeft1ClipY4Znak0
	db 2*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSLeft1ClipY4Znak1
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSLeft1ClipY4Znak2
	db 0

DSLeft1ClipY6
	dw PrnDSLeft1ClipY6Znak0
	db 1*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSLeft1ClipY6Znak1
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSLeft1ClipY6Znak2
	db 0
		
	;печать для Y=0,2,4,6
DSY0
	dw PrnDSY0Znak0
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSY0Znak1
	db 0

DSY2	
	dw PrnDSY2Znak0
	db 3*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSY2Znak1
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSY2Znak2
	db 0

DSY4
	dw PrnDSY4Znak0
	db 2*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSY4Znak1
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSY4Znak2
	db 0

DSY6
	dw PrnDSY6Znak0
	db 1*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSY6Znak1
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSY6Znak2
	db 0

	;печать для Y=0,2,4,6 клиппинг справа 1 знак
DSRight1ClipY0
	dw PrnDSRight1ClipY0Znak0
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSRight1ClipY0Znak1
	db 0

DSRight1ClipY2
	dw PrnDSRight1ClipY2Znak0
	db 3*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSRight1ClipY2Znak1
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSRight1ClipY2Znak2
	db 0

DSRight1ClipY4
	dw PrnDSRight1ClipY4Znak0
	db 2*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSRight1ClipY4Znak1
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSRight1ClipY4Znak2
	db 0

DSRight1ClipY6
	dw PrnDSRight1ClipY6Znak0
	db 1*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSRight1ClipY6Znak1
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSRight1ClipY6Znak2
	db 0

	;печать для Y=0,2,4,6 клиппинг справа 2 знак
DSRight2ClipY0
	dw PrnDSRight2ClipY0Znak0
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSRight2ClipY0Znak1
	db 0
	
DSRight2ClipY2
	dw PrnDSRight2ClipY2Znak0
	db 3*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSRight2ClipY2Znak1
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSRight2ClipY2Znak2
	db 0

DSRight2ClipY4
	dw PrnDSRight2ClipY4Znak0
	db 2*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSRight2ClipY4Znak1
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSRight2ClipY4Znak2
	db 0

DSRight2ClipY6
	dw PrnDSRight2ClipY6Znak0
	db 1*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSRight2ClipY6Znak1
	db 4*DOUBLE_SPRITE_WIDTH*2
	dw PrnDSRight2ClipY6Znak2
	db 0
;}	


;Данные для заполнения буфера в зависимости от Y и клиппинга для спрайта одинарной ширины
TablePrnTS ;{
	db low TSNoClip
	db low TSRight1Clip
	
TSNoClip	
	db low TSY, low TSY, low TSY, low TSY
	db low TSY, low TSY, low TSY, low TSY
TSRight1Clip	
	db low TSYRight1Clip, low TSYRight1Clip, low TSYRight1Clip, low TSYRight1Clip
	db low TSYRight1Clip, low TSYRight1Clip, low TSYRight1Clip, low TSYRight1Clip
		
	;печать для Y=0,1,2,3,4,5,6,7
TSY
	dw ClearTS
	db 0
	dw PrnTS

TSYRight1Clip
	dw ClearTSRight1Clip
	db 0
	dw PrnTSRight1Clip
;}	


;Данные для заполнения буфера в зависимости от Y и клиппинга для спрайта одинарной ширины
TablePrnHS ;{
	db low HSNoClip
	db low HSRight1Clip
	db low HSLeft1Clip

HSNoClip
	dw PrnHS
	db 0

HSRight1Clip
	dw PrnHSRight1Clip
	db 0

HSLeft1Clip
	dw PrnHSLeft1Clip
	db 0
;}

	if $ - TablePrnDS > 256
		assert 0
		display $, ' Таблица заполнения DS спрайтов превысила 256 байт'
	endif	

	display $, ' свободно ', /D, TablePrnSS - $, ' байт перед TablePrnSS'
	ALIGN 256
;Данные для заполнения буфера в зависимости от Y и клиппинга для спрайта одинарной ширины
TablePrnSS ;{
	db low SSNoClip
	db low SSRight1Clip
	db low SSLeft1Clip

SSNoClip	
	db low SSY0, low SSY0, low SSY2, low SSY2
	db low SSY4, low SSY4, low SSY6, low SSY6
SSRight1Clip	
	db low SSRight1ClipY0, low SSRight1ClipY0, low SSRight1ClipY2, low SSRight1ClipY2
	db low SSRight1ClipY4, low SSRight1ClipY4, low SSRight1ClipY6, low SSRight1ClipY6
SSLeft1Clip	
	db low SSLeft1ClipY0, low SSLeft1ClipY0, low SSLeft1ClipY2, low SSLeft1ClipY2
	db low SSLeft1ClipY4, low SSLeft1ClipY4, low SSLeft1ClipY6, low SSLeft1ClipY6


	;печать для Y=0,2,4,6 клиппинг слева 1 знак
SSLeft1ClipY0
	dw PrnSSLeft1ClipY0Znak0
	db 0

SSLeft1ClipY2
	dw PrnSSLeft1ClipY2Znak0
	db 3*SINGLE_SPRITE_WIDTH*2
	dw PrnSSLeft1ClipY2Znak1
	db 0

SSLeft1ClipY4
	dw PrnSSLeft1ClipY4Znak0
	db 2*SINGLE_SPRITE_WIDTH*2
	dw PrnSSLeft1ClipY4Znak1
	db 0

SSLeft1ClipY6
	dw PrnSSLeft1ClipY6Znak0
	db 1*SINGLE_SPRITE_WIDTH*2
	dw PrnSSLeft1ClipY6Znak1
	db 0
		
	;печать для Y=0,2,4,6
SSY0
	dw PrnSSY0Znak0
	db 0

SSY2	
	dw PrnSSY2Znak0
	db 3*SINGLE_SPRITE_WIDTH*2
	dw PrnSSY2Znak1
	db 0

SSY4
	dw PrnSSY4Znak0
	db 2*SINGLE_SPRITE_WIDTH*2
	dw PrnSSY4Znak1
	db 0

SSY6
	dw PrnSSY6Znak0
	db 1*SINGLE_SPRITE_WIDTH*2
	dw PrnSSY6Znak1
	db 0

	;печать для Y=0,2,4,6 клиппинг справа 1 знак
SSRight1ClipY0
	dw PrnSSRight1ClipY0Znak0
	db 0

SSRight1ClipY2
	dw PrnSSRight1ClipY2Znak0
	db 3*SINGLE_SPRITE_WIDTH*2
	dw PrnSSRight1ClipY2Znak1
	db 0

SSRight1ClipY4
	dw PrnSSRight1ClipY4Znak0
	db 2*SINGLE_SPRITE_WIDTH*2
	dw PrnSSRight1ClipY4Znak1
	db 0

SSRight1ClipY6
	dw PrnSSRight1ClipY6Znak0
	db 1*SINGLE_SPRITE_WIDTH*2
	dw PrnSSRight1ClipY6Znak1
	db 0
;}

;Данные для заполнения буфера в зависимости от Y и клиппинга для спрайта подлодки
TablePrnQS ;{
	db low QSY0, low QSY1, low QSY2, low QSY3
	db low QSY4, low QSY5, low QSY6, low QSY7
		
SLS0	= 2		
SLS1	= 2		
SLS2	= 2		
SLS3	= 2		
SLS4	= 2		
SLS5	= 5		
SLS6	= 5		
SLS7	= 5		
SLS8	= 5		
SLS9	= 5
SLS10	= 5		
		
	;печать для Y=0,1,2,3,4,5,6,7
QSY0
	dw ClearY0SubmarineZnak0
	db SLS0 + SLS1 + SLS2 + SLS3 + SLS4 + SLS5 + SLS6 + SLS7
	dw PrnY0SubmarineZnak0
	db 0
	dw PrnY0SubmarineZnak1

QSY1
	dw ClearY1SubmarineZnak0
	db SLS0 + SLS1 + SLS2 + SLS3 + SLS4 + SLS5 + SLS6
	dw PrnY1SubmarineZnak0
	db 0
	dw PrnY1SubmarineZnak1
	
QSY2
	dw ClearY2SubmarineZnak0
	db SLS0 + SLS1 + SLS2 + SLS3 + SLS4 + SLS5
	dw PrnY2SubmarineZnak0
	db 0
	dw PrnY2SubmarineZnak1
	
QSY3
	dw ClearY3SubmarineZnak0
	db SLS0 + SLS1 + SLS2 + SLS3 + SLS4
	dw PrnY3SubmarineZnak0
	db 0
	dw PrnY3SubmarineZnak1
	
QSY4
	dw ClearY4SubmarineZnak0
	db SLS0 + SLS1 + SLS2 + SLS3
	dw PrnY4SubmarineZnak0
	db 0
	dw PrnY4SubmarineZnak1
				
QSY5	
	dw ClearY5SubmarineZnak0
	db SLS0 + SLS1 + SLS2
	dw PrnY5SubmarineZnak0
	db 0
	dw PrnY5SubmarineZnak1

QSY6	
	dw ClearY6SubmarineZnak0
	db SLS0 + SLS1
	dw PrnY6SubmarineZnak0
	db SLS2 + SLS3 + SLS4 + SLS5 + SLS6 + SLS7 + SLS8 + SLS9
	dw PrnY6SubmarineZnak1
	db 0
	dw PrnY6SubmarineZnak2

QSY7	
	dw ClearY7SubmarineZnak0
	db SLS0
	dw PrnY7SubmarineZnak0
	db SLS1 + SLS2 + SLS3 + SLS4 + SLS5 + SLS6 + SLS7 + SLS8
	dw PrnY7SubmarineZnak1
	db 0	
	dw PrnY7SubmarineZnak2
;}	


;Данные для заполнения буфера в зависимости от Y и клиппинга для спрайта подлодки
TablePrnBS ;{
	db low BSY0, low BSY1, low BSY2, low BSY3
	db low BSY4, low BSY5, low BSY6, low BSY7
	
	;печать для Y=0,1,2,3,4,5,6,7
BSY0
	dw ClearBSY0
	db 0
	dw PrnBSY0Znak0

BSY1
	dw ClearBSY1
	db 0
	dw PrnBSY1Znak0

BSY2
	dw ClearBSY2
	db BUBBLE_SPRITE_WIDTH*5
	dw PrnBSY2Znak0
	db 0
	dw PrnBSY2Znak1
	
BSY3
	dw ClearBSY3
	db BUBBLE_SPRITE_WIDTH*4
	dw PrnBSY3Znak0
	db 0
	dw PrnBSY3Znak1

BSY4
	dw ClearBSY4
	db BUBBLE_SPRITE_WIDTH*3
	dw PrnBSY4Znak0
	db 0
	dw PrnBSY4Znak1

BSY5
	dw ClearBSY5
	db BUBBLE_SPRITE_WIDTH*2
	dw PrnBSY5Znak0
	db 0
	dw PrnBSY5Znak1

BSY6
	dw ClearBSY6
	db BUBBLE_SPRITE_WIDTH*1
	dw PrnBSY6Znak0
	db 0
	dw PrnBSY6Znak1

BSY7
	dw ClearBSY7
	db 1
	dw PrnBSY7Znak0
	db 0
	dw PrnBSY7Znak1
;}	

	if $ - TablePrnSS > 256
		assert 0
		display $, 'Таблица заполнения SS, QS, TS и HS спрайтов превысила 256 байт'
	endif
EndSpritesTables
