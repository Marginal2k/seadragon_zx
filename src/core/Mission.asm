	display $, " ", /D, $, "                Размер=", /D, EndMission - $, " Mission.zx"


;Текущая страница должна совпадать с той, где хранятся строки сообщений
;Сокращенная версия процедуры завершения уровня
LevelComleteTiny ;{
	ld a,COLOR_WHITE | COLOR_BRIGHT
	call PrnAtrHalfScreen
	
	ld hl,StringsWellDone
	call PrnString
	call PrnAndIncLevel

	ld hl,MissionCompleteString
	call PrnString
	push hl
	ld a,(Level)
	call PrnLevel	
	;допечатываем троку 
	pop hl
	inc hl	
	call PrnString
	
_1LevelComplete	
	inc (iy + IDX_VARIABLES_LIVES_1UP)
	ld a,MUSIC_EVENT_LEVEL_COMPLETE	
	jp MusicEventAndWaitAnyKey
;}

;Сокращенная версия процедуры завершения игры
GameOverSuccessTiny ;{
	ld a,COLOR_RED | COLOR_BRIGHT
	call PrnAtrHalfScreen
	ld hl,StringGameOverSuccess
	call PrnString
	call PrnAndIncLevel
	;допечатываем троку 
	call PrnString
	
	ld a,MUSIC_EVENT_GAME_OVER_SUCCESS
	jr _1LevelComplete
;}

;IN:	a - color
PrnAtrHalfScreen ;{
	ld b,256/2 - 32
	ld hl,#5980+32	; + (STRING_WELL_DONE_Y * SCREEN_WIDTH)
	call PrnAtr
	inc h
	ld b,255
	jp PrnAtr
;}

PrnAndIncLevel ;{
	push hl
	
	ld a,(Level)
	call PrnLevel
	call IncLevel

	;допечатываем троку 
	pop hl
	inc hl
	ret
;}
EndMission
