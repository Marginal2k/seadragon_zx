	display $, " ", /D, $, "                Размер=", /D, EndBeeperMusicTable - $, " BeeperMusicTable.zx"
	
	ifdef ENABLE_BEEPER_MUSIC
;Таблица для вычисления номера модуля бипера по номеру музыкального события
;Должно целиком умещаться в 1 сегменте, но не обязательно с начала сегмента
BeeperMusicTable
;музыкальные события
	db low BeeperMusicStopMusic	;MUSIC_EVENT_STOP_MUSIC
	db low BeeperMusicStopMusic	;MUSIC_EVENT_PAUSE_MUSIC
	db low BeeperMusicStopMusic	;MUSIC_EVENT_CONTINUE_MUSIC
	db low BeeperMusicDasBoot	;MUSIC_EVENT_GAME_OVER_SUCCESS
	db low BeeperMusicDasBoot	;MUSIC_EVENT_MENU
	db low BeeperMusicDasBoot	;MUSIC_EVENT_LEVEL_COMPLETE
	db low BeeperMusicStopMusic	;MUSIC_EVENT_GAME_OVER_FAIL
	db low BeeperMusicStopMusic	;MUSIC_EVENT_GAME_AREA1
	db low BeeperMusicStopMusic	;MUSIC_EVENT_GAME_AREA2
	db low BeeperMusicStopMusic	;MUSIC_EVENT_GAME_AREA3
	db low BeeperMusicStopMusic	;MUSIC_EVENT_GAME_AREA4
	db low BeeperMusicStopMusic	;MUSIC_EVENT_GAME_AREA5
	db low BeeperMusicStopMusic	;MUSIC_EVENT_GAME_AREA6
	db low BeeperMusicStopMusic	;MUSIC_EVENT_GAME_AREA7
	db low BeeperMusicStopMusic	;MUSIC_EVENT_GAME_AREA8

;таблица адресов мелодий бипера 
;по 4 байта на мелодию
BeeperMusicStopMusic
	dw 0
	dw 0
BeeperMusicDasBoot
	dw SONGSTART
	dw PERCSTART
	
	if high $ != high BeeperMusicTable
	assert 0
	display 'Таблица BeeperMusicTable находится вне одного сегмента'
	endif
		
	endif

EndBeeperMusicTable
