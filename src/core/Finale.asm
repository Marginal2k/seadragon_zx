	module IO
	display $, " ", /D, $, "                Размер=", /D, EndIO - $, " IO.zx"
	ret			;+0
	ret
	ret
	ret			;+3
	ret
	ret			;+5
	ret
	ret
	ret			;+8
	ret
	ret
;LevelCompleteJump	
	jp LevelCompleteFull	;+11
;GameOverSuccessJump	
	jp GameOverSuccessFull	;+14

@LevelCompleteFull ;{
	ld hl,FlagUsaScreen
	call DepackScreen

	ld a,#10 | DEFAULT_PAGE
	ld de,LevelComleteTiny
	jp ProcedureInPage
;}
	
@GameOverSuccessFull ;{
	ld hl,FlagUsaScreen
	call DepackScreen
	
	ld a,#10 | DEFAULT_PAGE
	ld de,GameOverSuccessTiny
	call ProcedureInPage

	call ClearScreen
	call WaitAnyKeyUp
	;распаковываем картинку
	ld hl,GameOverScreen
	call DepackScreen
	
	DI
	ld a,#10 | AY_MELODY_PAGE
	ld (MusicPage),a
	ld a,MUSIC_EVENT_GAME_OVER_SUCCESS
	call MusicEvent
	EI

	bit VARIABLES_MUSIC_DEVICE_BIT_BEEPER,(iy + IDX_VARIABLES_MUSIC_DEVICE)
	ld b,PAUSE_BEFORE_TITLES
	call z,Pause

	;Финальные титры
	ld hl,FontFull - 256
	ld (23606),hl	

	;Устанавливаем атрибуты в буфере StringBuffer
	ld hl,StringBuffer + 256
	ld de,StringBuffer + 256 + 1
	ld a,COLOR_RED
	ld (hl),a
	ld bc,32
	ldir

	ld hl,TitlesText

_2GameOverSuccessFull	
	ld a,(hl)
	or a
	jr z,_3GameOverSuccessFull	;конец текста
	
	call DrawTitlesString
	push hl
	
	ld b,8
_1GameOverSuccessFull
	push bc
	call ScrollWindow
	pop bc
	djnz _1GameOverSuccessFull
	
	call ScrollAttr
	pop hl
	jr _2GameOverSuccessFull

_3GameOverSuccessFull

	ld b,PAUSE_AFTER_TITLES
	call Pause


	ld a,#10 | AY_MUSIC_PAGE
	ld (MusicPage),a
	
	ld hl,Font - 256
	ld (23606),hl
	
	ret
;}	

;Печатает строку в буфере StringBuffer
;строка заканчивается #0D #0A
;IN:	hl - адрес строки
;OUT:	hl - след. адрес строки
DrawTitlesString ;{
	push hl
	
;	;очищаем буфер
	ld hl,StringBuffer
	push hl
	ld de,StringBuffer + 1
	ld bc,32*8 - 1
	xor a
	ld (hl),a
	ldir
	
	pop de	;адрес для печати
	pop hl	;адрес строки
	
_2DrawTitlesString
	ld a,(hl)
	cp #0D
	jr z,_1DrawTitlesString
	
	call DrawChar
	inc hl
	jr _2DrawTitlesString	

_1DrawTitlesString
	inc hl
	inc hl
	ret
;}

;Печать символа в буфере StringBuffer	
;IN:	a - символ
;	de - адрес печати
;OUT:	de - след. адрес печати
;	hl - не изм.
DrawChar ;{
	push hl
	push de
	;расчитываем адрес данных символа
	ld h,#00
	ld l,a
	add hl,hl
	add hl,hl
	add hl,hl	;*8
	ld bc,(23606)
	add hl,bc
        
        ld b,8
        ld c,32
_1DrawChar 
	ld a,(hl)
	inc l
	ld (de),a
	ld a,e
	add a,c
	ld e,a
	djnz _1DrawChar
	
	pop de
	inc e
	pop hl
        ret
;}

;Скроллинг аттрубутов из StringBuffer
ScrollAttr ;{
	ld hl,#5800 + 32
	ld de,#5800
	ld bc,768 - 32
	ldir

	ld hl,StringBuffer + 256	
	ld bc,32
	ldir
	ret
;}

;IN:	hl - сжатая картинка
DepackScreen ;{
	ld de,#4000
	jr MEGALZ_DEPACK
;}
	include "lib/megalz_dec40.asm"
	
;LoseStringFull	db 22
;		MacroDWAddressScreen 12, 8, 0	
;		db "FULL CONGRALATIONS"
;		db #00	
;
;StringGameOverFull
;		db 22
;		MacroDWAddressScreen 12, 8, 0	
;		db "FULL GAME OVER"
;		db #00	



	ALIGN 8
FontFull
;	incbin "Fonts\ant1_fm.fnt"	;Трафаретный. Низкий	Претендент №2
	incbin "fonts/main.fnt"	;Трафаретный	Претендент №3 Но не очень...

;	incbin "Fonts\MS-DOS_k.fnt"

TitlesText
		incbin "Titles.txt"
		db #00
	
;	ifndef DISABLE_RECOMPILE_DATA
;	lua PASS1
;		sj.shellexec ("..//MegaLZ//EXE//Win32//megaLZ.exe ..//Screens//FlagUSSR.scr")
;		sj.shellexec ("..//MegaLZ//EXE//Win32//megaLZ.exe ..//Screens//FlagUSA.scr")
;	endlua
;	endif

GameOverScreen
		incbin "FlagUSSR.scr.mlz"

	
FlagUsaScreen		
		incbin "FlagUSA.scr.mlz"
		
EndIO		
	endmodule
	
	
