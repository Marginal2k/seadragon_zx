
;Указатели на начала строк видимого ландшафта в Landdata
	display $, ' свободно ', /D, low (256 - low $), ' байт перед LeftLandPtrs'
	ALIGN 256
	display $, " ", /D, $, "                Размер=", /D, EndLandPtrs - $, " LandPtrs.zx"
LeftLandPtrs ;{
		dw #405F			;адрес знакостроки экрана
		dw 0				;адрес начала строки ландшафта

		dw #407F
		dw 0				;адрес начала строки ландшафта

		dw #409F
		dw 0				;адрес начала строки ландшафта

		dw #40BF
		dw 0				;адрес начала строки ландшафта

		dw #40DF
		dw 0				;адрес начала строки ландшафта

		dw #40FF
		dw 0				;адрес начала строки ландшафта

		dw #481F
		dw 0				;адрес начала строки ландшафта

		dw #483F
		dw 0				;адрес начала строки ландшафта

		dw #485F
		dw 0				;адрес начала строки ландшафта

		dw #487F
		dw 0				;адрес начала строки ландшафта

		dw #489F
		dw 0				;адрес начала строки ландшафта

		dw #48BF
		dw 0				;адрес начала строки ландшафта

		dw #48DF
		dw 0				;адрес начала строки ландшафта

		dw #48FF
		dw 0				;адрес начала строки ландшафта

		dw #501F
		dw 0				;адрес начала строки ландшафта

		dw #503F
		dw 0				;адрес начала строки ландшафта

		dw #505F
		dw 0				;адрес начала строки ландшафта

		dw #507F
		dw 0				;адрес начала строки ландшафта

		dw #509F
		dw 0				;адрес начала строки ландшафта

		dw #50BF
		dw 0				;адрес начала строки ландшафта
	
		dw EndLanddata			;1 дополнительный указатель
		dw EndLanddata			;1 дополнительный указатель
;}

;Указатели на начала строк видимого ландшафта в LanddataAtr
;Формат:
;0,1 - адрес начала строки атрибутов ландшафта
;2,3   - адрес экрана правого края
;4,5 - =ShiftAtrLandscape (или =EndShiftAndPrnAtrLandscape для последней строки)      
	;ALIGN 256	;в данном случае закомментировано, т.к. целиком попадает в пред. сегмент
LeftLandAtrPtrs ;{
	dw #585F
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #587F
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #589F
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #58BF
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #58DF
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #58FF
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #591F
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #593F
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #595F
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #597F
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #599F
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #59BF
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #59DF
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #59FF
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #5A1F
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #5A3F
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #5A5F
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #5A7F
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #5A9F
	dw 0
	dw BeginShiftAndPrnAtrLandscape

	dw #5ABF
	dw 0
	dw RestoreSPAndReturn
;}

EndLandPtrs
