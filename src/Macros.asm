	display $, " ", /D, $, "                Размер=", /D, EndMacros - $, " Macros.zx"

;	;ищем свободное место в ObjectData
;	MACRO MacroGetFreeSpaceInObjectData
;	ld hl,ObjectData
;2
;	ld a,(hl)
;	or a
;	jr z,1F	;нашли!
;	ld a,l
;	add a,OBJECT_SIZE
;	ld l,a
;	jr 2B
;1	
;	ENDM

;расчет адреса реального экрана по пиксельным координатам DE;XY
;D-X, E-Y
;OUT:HL = указатель на линию
;     A = X в знакоместах
	MACRO MacroGetAdrScreenAE
        LD HL,ScreenTable ;10
        LD D,0 ;7
        ADD HL,DE ;11
        ADD HL,DE ;11
;теперь с координатой X
        RRA 
        RRA 
        RRA 
        AND %00011111 ;/8
        ENDM

;	MACRO MacroGetAdrScreen ;{
;        LD A,D ;4
;        MacroGetAdrScreenAE
;        ENDM
;;}

;;возвращает Z если D совпадает с контролом
;       MACRO MacroTestControl
;        LD A,(ControlState)
;        AND D
;        CP D
;       ENDM 
	;возвращает Z если D совпадает с контролом


	;печать символа дублированием каждой строчки 8 раз
	;IN:	a - данные
	;	hl - адрес экрана
	;использует: hl, a
	macro MacroPrnStripSymbol
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	ld (hl),a
	endm	


	;печать символа с дублированием четной строки
	;IN:	sp - адрес данных
	;	hl - адрес экрана
	;использует: de, hl, sp
	macro MacroPrnSymbolPop2
	pop de		;10
	ld (hl),e	;7
	inc h		;4
	ld (hl),e	;7
	inc h		;4
	ld (hl),d	;7
	inc h		;4
	ld (hl),d	;7
	inc h		;4=54+40=94+13djnz=107
	
	pop de
	ld (hl),e
	inc h
	ld (hl),e
	inc h
	ld (hl),d
	inc h
	ld (hl),d
	endm

	;IN:	de - адрес данных
	;	hl - адрес экрана
	;OUT:	de - последний адрес данных
	macro MacroPrnSymbol
	ld a,(de)	;7
	ld (hl),a	;7
	inc h		;4
	ld (hl),a	;7
	inc h		;4=31*4=124
	inc e		;4

	ld a,(de)
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	inc e

	ld a,(de)
	ld (hl),a
	inc h
	ld (hl),a
	inc h
	inc e

	ld a,(de)
	ld (hl),a
	inc h
	ld (hl),a
	endm

        ;DE-адрес экрана
        ;HL-адрес спрайта
	MACRO MacroPrnByteMasked2
	ld a,(de)	;7
	and (hl)	;7
	inc l		;4
	or (hl)		;7
	ld (de),a	;7=32
	ENDM 	

	;de - адрес символа
	;hl - адрес экрана
	macro MacroPrnChar 
	dup 7
	ld a,(de)
	inc e
	ld (hl),a
	inc h
	edup
	ld a,(de)
	ld (hl),a
	endm

	;sp - адрес спрайта
	;de - адрес экрана
	MACRO MacroPrnByteMaskedDoubleInc
	pop bc			;10
	ld a,(de)		;7
	and c			;4
	or b			;4
	ld (de),a		;7
	inc d			;4
	ld (de),a		;7=43
	ENDM


	;sp - адрес спрайта
	;de - адрес экрана
	MACRO MacroPrnByteDoubleDec
	pop af			;10
	ld (de),a		;7
	dec d			;4
	ld (de),a		;7
	ENDM
	
	
        ;DE-адрес экрана
       macro PrnByteMaskedPop
		pop bc			;10
		ld a,(de)		;7
		and c			;4
		or b			;4
		ld (de),a		;7=32
       endm
       	
       	
       		
        ;DE-адрес экрана
        ;HL-адрес спрайта
       MACRO PrnByteOr
		inc hl	;пропускаем маску
		ld a,(de)
		or (hl)
		ld (de),a
		inc hl
       ENDM        		

        ;DE-адрес экрана
        ;HL-адрес спрайта
       MACRO PrnByteAnd2
		ld a,(de)	;7
		and (hl)	;7
		ld (de),a	;7
		inc d		;4
		inc hl		;6=31
       ENDM        		

	;IN:	de-адрес экрана
	;	hl-адрес спрайта
	;	c - накопление
	;OUT:	c - накопление
	MACRO MacroTestAndPrnByteXor
	ld a,(de)
	and (hl)
	or c
	ld c,a
	ld a,(de)
	xor (hl)
	ld (de),a
	ENDM



        ;de-адрес экрана
        ;hl-адрес спрайта
       MACRO MacroPrnByteXor
	ld a,(de)       ;7
	xor (hl)        ;7
	ld (de),a       ;7
       ENDM 
       
        ;hl-адрес экрана
        ;de-адрес спрайта
       MACRO MacroPrnByteDEXorHL
	ld a,(de)       ;7
	xor (hl)        ;7
	ld (hl),a       ;7
       ENDM  
      
        ;hl-адрес экрана
        ;de-адрес спрайта
       MACRO MacroPrnByte
	ld a,(de)
	ld (hl),a
       ENDM         
       
	;IN:	hl-адрес экрана
	;	de-адрес спрайта
	;	c - накопление
	;OUT:	c - накопление
	MACRO MacroTestAndPrnByteDEXorHL
	ld a,(de)
	and (hl)
	or c
	ld c,a
	ld a,(de)
	xor (hl)
	ld (hl),a
	ENDM
       
       MACRO MacroPrnByteXor2
	xor a		;!
	ld (de),a	;!
       ENDM        
	

       
       
       	
	macro MacroClear3Right
	ld (hl),a
	inc l
	ld (hl),a
	inc l
	ld (hl),a	
	endm

	macro MacroClear4Right
	ld (hl),a
	inc l
	MacroClear3Right	
	endm

	macro MacroClear5Right
	ld (hl),a
	inc l
	MacroClear4Right	
	endm
	
	macro MacroClear3Left
	ld (hl),a
	dec l
	ld (hl),a
	dec l
	ld (hl),a	
	endm

	macro MacroClear4Left
	ld (hl),a
	dec l
	MacroClear3Left	
	endm

	macro MacroClear5Left
	ld (hl),a
	dec l
	MacroClear4Left	
	endm	
	
	;переходим к след буферу
	;IN:hl  - адрес где-то внутри текущего буфера
	;OUT:hl - адрес начала след. буфера
       MACRO MacroNextSpriteBuffer2
	ld a,l
	add a,SIZE_OF_SPRITE_BUFFER
	jr nc,1F
	inc h
1	and 256-SIZE_OF_SPRITE_BUFFER	
	ld l,a
       ENDM
       	
       	
;перейдем на след знакоместо
;IN:	bc - адрес экрана произвольный
;OUT:	bc - адрес экрана след знакоместа
;	меняет только a
       MACRO MacroDownZnakBC 
	ld a,b
	and %11111000
	ld b,a
	
	ld a,c
	add a,#20
	ld c,a
	jr nc,1F
	
	ld a,b
	add a,8
	ld b,a
1
       ENDM

       MACRO MacroDownZnakoline
	ld a,c
	add a,#20
	ld c,a
	jr nc,1F
	
	ld a,b
	add a,8
	ld b,a
1
       ENDM

       	
	MACRO MacroAddDEA2
	add a,e	
	ld e,a
	jr nc,1F
	inc d
1	
	ENDM
	
	MACRO MacroAddHLA	;5 байт
	add a,l
	ld l,a
	jr nc,1F	
	inc h	
1	
	ENDM	
	
	macro MacroCloseBuffer
	;берем адрес свободного места в буфере
	ld l,(hl)
	;записываем адрес процедуры-терминатора
	ld (hl),e
	inc l
	ld (hl),d
	endm
	
	macro MacroPrintFreeSpace p_label, p_labelname
	display $, " свободно ", /D, p_label - $, " байт перед ", p_labelname
	endm

	;Y - в знакоместах
	;X - в знакоместах
	;Line - номер пиксельной строчки в знакоместе
	macro MacroDWAddressScreen p_y, p_x, p_line
	
	if p_y<8
	dw #4000 + (#20 * (p_y - 0)) + p_x + (p_line * 256)
	endif

	if p_y>=8 and p_y<16
	dw #4800 + (#20 * (p_y - 8)) + p_x + (p_line * 256)
	endif

	if p_y>=16
	dw #5000 + (#20 * (p_y - 16)) + p_x + (p_line * 256)
	endif

	endm

	macro MacroDefineByteForPlayer p_byteforplayer
	db (%11110000 & (p_byteforplayer<<4)) | (p_byteforplayer>>4)
	endm
	
;	macro MacroPlaySample
;	out (179),a
;	ld a,#39
;	out (187),a
;	endm	


	macro MacroSaveAndSetPage p_page
	if $ >= #C000
		assert 0
		display 'Вызов процедуры переключения страниц находится не в основной памяти'
	endif
	ld a,#10 | p_page
	call SaveAndSetPage
	endm
	
	macro MacroSetPage p_page
	if $ >= #C000
		assert 0
		display 'Вызов процедуры переключения страниц находится не в основной памяти'
	endif
	ld a,#10 | p_page
	call SetPage
	endm
		
	macro MacroPlayGSSample
	out (179),a
	ld a,#39
	out (187),a	
	endm
	
	macro MacroStopGSModule
	ld a,#32
	out (187),a
	endm
	
	;IN:	a - номер модуля
	macro MacroStartGSModule2
	out (179),a
	ld a,#31
	out (187),a
	endm	
	
	;IN:	a - номер позиции
	macro MacroJumpGSModulePosition
	out (179),a
	ld a,#65
	out (187),a
	endm	
	
	macro MacroCopyLineSP p_spsource, p_spdestination
	;display SPSource, ' ', SPDestination
	;display SPSource + 16, ' ', SPDestination + 16
	ld sp,p_spsource
	pop af
	pop bc
	pop de
	pop hl
	exx
	ex af,af'
	pop af
	pop bc
	pop de
	pop hl

	ld sp,p_spdestination
	push hl
	push de
	push bc
	push af
	exx
	ex af,af'
	push hl
	push de
	push bc
	push af
	
	ld sp,p_spsource + 16
	pop af
	pop bc
	pop de
	pop hl
	exx
	ex af,af'
	pop af
	pop bc
	pop de
	pop hl

	ld sp,p_spdestination + 16
	push hl
	push de
	push bc
	push af
	exx
	ex af,af'
	push hl
	push de
	push bc
	push af	
	endm
		
	;YSource - в пикселях
	;YDestination - в пикселях
	macro MacroCopyLine p_ysource, p_ydestination

	;display /D, YSource, ' ', /D,YDestination

	if p_ysource<64
SourceAdr	= #4000
	else
	if p_ysource<128
SourceAdr	= #4800
	else
	if p_ysource<192
SourceAdr	= #5000
	else
SourceAdr	= StringBuffer
	endif
	endif
	endif
	
	if p_ydestination<64
DestinationAdr	= #4000
	else
	if p_ydestination<128
DestinationAdr	= #4800
	else
	if p_ydestination<192
DestinationAdr	= #5000
	else
DestinationAdr	= StringBuffer
	endif
	endif
	endif	
	
	if p_ysource<192	
SourceAdr	= SourceAdr + (#20 * ((p_ysource mod 64)/8)) + ((p_ysource mod 8)* 256)
	else
SourceAdr	= SourceAdr + ((p_ysource - 192) * 32)
	endif

	if p_ydestination<192	
DestinationAdr	= DestinationAdr + (#20 * ((p_ydestination mod 64)/8)) + ((p_ydestination mod 8)* 256) + 16
	else
DestinationAdr	= DestinationAdr + ((p_ydestination - 192) * 32) + 16
	endif
	
	MacroCopyLineSP SourceAdr, DestinationAdr
	
	endm

EndMacros

	;ZX Spectrum Next (без --zxnext): NEXTREG reg,n и NEXTREG reg,A
	macro NEXTREG_N p_reg, p_val
	db #ED, #91, p_reg, p_val
	endm

	macro NEXTREG_A p_reg
	db #ED, #92, p_reg
	endm
