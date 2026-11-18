
	module GSL

	

	ifdef CONSTANTS
	else
	include "Constants.asm"
	endif

	org GENERAL_SOUND_LOADER_START
	display $, " ", /D, $, "                Размер=", /D, EndGeneralSoundLoader - $, " GeneralSoundLoader.zx"
	
GSLoader
	jr InitLoader		;+0 общая подготовка
	jr InitModuleUpload	;+2 подготовка для загрузки частей очередного модуля
	jr EndModuleUpload	;+4 авершение загрузки очередного модуля

	jr InitSampleUpload	;+6 подготовка для загрузки частей очередного сэмпла
	jr EndSampleUpload	;+8 завершение загрузки очередного сэмпла

	jr DecodeAndUpload	;+10 декодирование куска и отправка его в канал

	
InitLoader ;{
	CALL 	RESET_GS

	LD	A, #40
	CALL	SET_SAMPLES_VOLUME

	ld hl,MODULE_TABLE
	ld (InitModuleUpload + 1),hl

	ld hl,SOUNDS_TABLE
	ld (InitSampleUpload + 1),hl

	ret
;}
	
InitModuleUpload ;{
	LD    	HL,#0000	;берем начало блока данных для очередного модуля
	jr	INIT_MODUPLOAD	;открываем канал для приема данных
;}

EndModuleUpload	;{
	;прокручиваем данные о блоках вхолостую
	ld hl,(InitModuleUpload + 1)
_1EndModuleUpload	
	ld a,(hl)	;число секторов
	inc hl
	cp DATA_BLOCKS_END
	jr z,_2EndModuleUpload
	inc hl
	inc hl
	jr _1EndModuleUpload

_2EndModuleUpload
	CALL	END_DATAUPLOAD
	
	CALL	SET_MODULE_PARAMETERS
	
	ld (InitModuleUpload + 1),hl
	ret
;}

InitSampleUpload ;{
	ld hl,#0000	;берем начало блока данных для очередного сэмпла
	LD    	A,(HL)	;GET SAMPLE NUMBER.				
	jr	INIT_SAMPLEUPLOAD	;открываем канал
;}

;завершение загрузки очередного сэмпла
EndSampleUpload	;{
	;прокручиваем данные о блоках вхолостую
	ld hl,(InitSampleUpload + 1)
	inc hl
_1EndSampleUpload	
	ld a,(hl)	;число секторов
	inc hl
	cp DATA_BLOCKS_END
	jr z,_2EndSampleUpload
	inc hl
	inc hl
	jr _1EndSampleUpload

_2EndSampleUpload
	CALL	END_DATAUPLOAD
	
	CALL	SET_SAMPLE_PARAMETERS
	
	ld (InitSampleUpload + 1),hl
	ret
;}

DecodeAndUpload ;{
	ifdef PACKER_MEGALZ
	;вначале вычислим длину запакованных данных
	ld de,#0000
	ld hl,GENERAL_SOUND_LOADER_DATA
	push hl	;GENERAL_SOUND_LOADER_DATA

	push de	;#0000

	push hl	;GENERAL_SOUND_LOADER_DATA
	call MLZP.MEGALZ_PREVIEW	
	pop de	;GENERAL_SOUND_LOADER_DATA
	
	push hl	;hl - адрес за последним байтом
	or a
	sbc hl,de	;получили длину запакованных данных
	ld b,h
	ld c,l
	pop hl	;hl - адрес за последним байтом
	
	pop de	;#0000
	inc bc
	lddr
	
	;теперь распаковываем
	inc de
	ex de,hl	;hl - куда перебросили
	pop de		;GENERAL_SOUND_LOADER_DATA
	push de		;GENERAL_SOUND_LOADER_DATA
	call MEGALZ_DEPACK
	else
	;блок ZX0: 2 байта длины упакованных данных, затем сами данные
	ld hl,GENERAL_SOUND_LOADER_DATA
	ld c,(hl)
	inc hl
	ld b,(hl)
	inc hl
	add hl,bc
	dec hl		;hl - последний байт упакованных данных
	ld de,#FFFF
	lddr		;переносим упакованные данные в конец памяти
	inc de
	ex de,hl	;hl - куда перебросили
	ld de,GENERAL_SOUND_LOADER_DATA
	push de		;GENERAL_SOUND_LOADER_DATA
	call dzx0_standard
	endif
	pop hl		;GENERAL_SOUND_LOADER_DATA
	ex de,hl
	or a
	sbc hl,de			;GET PART SIZE (BYTES)
	ex de,hl	;de - длина распакованного блока, hl=GENERAL_SOUND_LOADER_DATA

	push hl
	push de
	call DeltaDecode
	pop de
	pop hl
				;SEND UNPACKED DATA TO GS
	jr UploadData
;}

INIT_MODUPLOAD ;{
			LD    	A,#30				;SEND COMMAND FOR MODULE UPLOAD
			CALL	SENDCOMMAND
			
			LD    	A,#D1				;OPEN CHANNEL FOR DATA SEND
			jr	SENDCOMMAND
;}

INIT_SAMPLEUPLOAD ;{
	OUT   	(179),A				;SET SAMPLE NUMBER
	
	LD    	A,#38				;SEND COMMAND FOR SAMPLE UPLOAD
	CALL	SENDCOMMAND
	
	LD    	A,#D1				;OPEN CHANNEL FOR DATA SEND
	jr	SENDCOMMAND
;}

;закрытие канала
END_DATAUPLOAD ;{
	LD    	A,#D2				;CLOSE CHANNEL FOR DATA SEND
	jr	SENDCOMMAND
;}



;/-------------------------------------------------------------------------------------------/			
SET_SAMPLE_NOTE ;{
			OUT   	(179),A
			
			LD	A,#40
			jr	SENDCOMMAND
;}

;/-------------------------------------------------------------------------------------------/			
SET_SAMPLE_VOLUME ;{
			OUT   	(179),A
			
			LD	A,#41
			jr	SENDCOMMAND
;}

;/-------------------------------------------------------------------------------------------/			
SET_SAMPLE_PRIORITY ;{
			OUT   	(179),A
			
			LD	A,#45
			jr	SENDCOMMAND
;}

;/-------------------------------------------------------------------------------------------/			
SET_SAMPLE_SEEKFIRST ;{
			OUT   	(179),A
			
			LD	A,#46
			jr	SENDCOMMAND
;}

SET_SAMPLE_PARAMETERS ;{
							;GET SAMPLE NOTE
			LD	A,(HL)	
			INC	HL
			CALL	SET_SAMPLE_NOTE
			
							;GET SAMPLE VOLUME
			LD	A,(HL)	
			INC	HL	
			CALL	SET_SAMPLE_VOLUME
			
							;GET SAMPLE PRIORITY
			LD	A,(HL)	
			INC	HL
			CALL	SET_SAMPLE_PRIORITY
			
							;GET SAMPLE SEEKFIRST
			LD	A,(HL)	
			INC	HL
			CALL	SET_SAMPLE_SEEKFIRST
			
							;GET SAMPLE SEEKLAST
			LD	A,(HL)	
			INC	HL
			;jr	SET_SAMPLE_SEEKLAST
;}

;/-------------------------------------------------------------------------------------------/			
SET_SAMPLE_SEEKLAST ;{
			OUT   	(179),A
			
			LD	A,#47
			jr	SENDCOMMAND
;}

;IN:	hl - данные
;	de - длина
;OUT:	декодированные данные на месте старых
DeltaDecode ;{
	ld c,0
_1DeltaDecode	
	ld a,(hl)
	add c
	ld c,a
	ld (hl),a
	inc hl
	dec de
	ld a,e
	or d
	jr nz,_1DeltaDecode
	ret
;}

;;IN:	hl - данные
;;	de - длина
;UPLOADDATA ;{
;UPLOADATA_WAIT
;	IN    	A,(187)
;	RLCA
;	JR    	C,UPLOADATA_WAIT
;	
;	LD    	A,(HL)
;	OUT   	(179),A
;	INC   	HL
;	DEC   	E			
;	jr    	NZ,UPLOADATA_WAIT	
;	DEC   	D
;	JP    	P,UPLOADATA_WAIT
;	RET	
;;}

;IN:	hl - данные
;	de - длина
UploadData ;{
	in a,(187)
	rlca
	jr c,UploadData
	
	ld a,(hl)
	out (179),a
	inc hl
	dec de
	ld a,d
	or e
	jr nz,UploadData
	ret	
;}

RESET_GS ;{
			LD    	A,#F4
			jr	SENDCOMMAND
;}

SET_SAMPLES_VOLUME ;{
			OUT   	(179),A
			
			LD	A,#2B
			jr	SENDCOMMAND
;}
	
SENDCOMMAND ;{
			OUT   	(187),A	
SENDCOMMAND2		
			IN    	A,(187)
			RRCA
			JR    	C,SENDCOMMAND2
			RET
;}

SET_MODULE_PARAMETERS ;{
							;GET MODULE VOLUME
			LD	A,(HL)	
			INC	HL	
			jr	SET_MODULE_VOLUME
;}
			
SET_MODULE_VOLUME ;{
			OUT   	(179),A
			
			LD	A,#2A
			jr	SENDCOMMAND
;}
	
	include "gsloader/gsloader_module.asm"
	include "gsloader/gsloader_sounds.asm"
	
	ifdef PACKER_MEGALZ
	include "lib/megalz_dec40.asm"
	include "lib/megalz_dec40m.asm"
	else
	include "lib/dzx0_standard.asm"
	endif

	display "Длина GS Loader:", /D,  $-GSLoader
	if $ > GENERAL_SOUND_LOADER_DATA
		assert 0
		display "Программы загрузчика перекрыла данные"
	endif
	
	SAVEBIN "seadrag2.C",  GSLoader, $-GSLoader

EndGeneralSoundLoader	
	endmodule
	
