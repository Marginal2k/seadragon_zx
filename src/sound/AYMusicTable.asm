	display $, " ", /D, $, "                Размер=", /D, EndAYMusicTable - $, " AYMusicTable.zx"

	ifdef ENABLE_AY_MUSIC
;Таблица для вычисления адреса AY-модуля по номеру музыкального события
AYMusicTable
				;музыкальные события
	db 0			;MUSIC_EVENT_STOP_MUSIC
	db 0			;MUSIC_EVENT_PAUSE_MUSIC
	db 0			;MUSIC_EVENT_CONTINUE_MUSIC
	db low AYModulePtrOutro	;MUSIC_EVENT_GAME_OVER_SUCCESS
	db low AYModulePtrMain	;MUSIC_EVENT_MENU
	db low AYModulePtrMain	;MUSIC_EVENT_LEVEL_COMPLETE
	db 0			;MUSIC_EVENT_GAME_OVER_FAIL
	db low AYModulePtr1	;MUSIC_EVENT_GAME_AREA1
	db low AYModulePtr1	;MUSIC_EVENT_GAME_AREA2
	db low AYModulePtr2	;MUSIC_EVENT_GAME_AREA3
	db low AYModulePtr2	;MUSIC_EVENT_GAME_AREA4
	db low AYModulePtr3	;MUSIC_EVENT_GAME_AREA5
	db low AYModulePtr3	;MUSIC_EVENT_GAME_AREA6
	db low AYModulePtr3	;MUSIC_EVENT_GAME_AREA7
	db low AYModulePtr3	;MUSIC_EVENT_GAME_AREA8

AYModulePtrMain
	dw AYModuleMain	
AYModulePtr1
	dw AYModule1
AYModulePtr2
	dw AYModule2
AYModulePtr3
	dw AYModule3
AYModulePtrOutro
	dw AYModuleOutro
	
	if high $ != high AYMusicTable
	assert 0
	display 'Таблица AYMusicTable находится вне одного сегмента'
	endif
		
	endif

EndAYMusicTable
