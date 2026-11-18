	display $, " ", /D, $, "                Размер=", /D, EndLandscapeAreas - $, " LandscapeAreas.zx"
;Координата X начала области ландшафта
;и координаты лодки для старта
;и номер музыального события
;Можно располагать хоть где
LandscapeAreas	;{
		dw LANDSCAPE_X_AREA0
		db 0, 0
		dw 0
		db MUSIC_EVENT_PAUSE_MUSIC

		dw LANDSCAPE_X_AREA1
		db SUBMARINE_MIN_Y, SUBMARINE_MIN_X	;+6=0
		dw RobotControlData1
		db MUSIC_EVENT_GAME_AREA1

		dw LANDSCAPE_X_AREA2
		db SUBMARINE_MIN_Y, SUBMARINE_MIN_X
		dw RobotControlData2
		db MUSIC_EVENT_GAME_AREA2

		dw LANDSCAPE_X_AREA3
		db SUBMARINE_MIN_Y + 8*3, SUBMARINE_MIN_X	; + 16*5
		dw RobotControlData3
		db MUSIC_EVENT_GAME_AREA3

		dw LANDSCAPE_X_AREA4
		db SUBMARINE_MIN_Y, SUBMARINE_MIN_X + 16*6
		dw RobotControlData4
		db MUSIC_EVENT_GAME_AREA4

		dw LANDSCAPE_X_AREA5
		db SUBMARINE_MIN_Y, SUBMARINE_MIN_X + 8*13
		dw RobotControlData5
		db MUSIC_EVENT_GAME_AREA5

		dw LANDSCAPE_X_AREA6
		db SUBMARINE_MIN_Y, SUBMARINE_MIN_X + 16*6
		dw RobotControlData6
		db MUSIC_EVENT_GAME_AREA6

		dw LANDSCAPE_LENGTH + SCREEN_WIDTH
		db SUBMARINE_MIN_Y, SUBMARINE_MIN_X
		dw 0
		db MUSIC_EVENT_GAME_AREA7
;}

EndLandscapeAreas
