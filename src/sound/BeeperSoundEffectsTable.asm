	display $, " ", /D, $, "                Размер=", /D, EndBeeperSoundEffectsTable - $, " BeeperSoundEffectsTable.zx"
	
	ifdef ENABLE_BEEPER_SOUND_EFFECTS
;Таблица для вычисления адреса данных эффекта по его номеру
;Должно целиком умещаться в 1 сегменте вместе с данными для плеера, но не обязательно с начала сегмента
BeeperSoundEffectsTable	;таблица адресов звуков для каждого звукового события
;звуковые события по порядку
	db low sfxNone		;SOUND_EFFECT_EVENT_STOP_EFFECT
	db low sfxNone		;SOUND_EFFECT_EVENT_IGNORE_EFFECT
	db low sfxNone		;SOUND_EFFECT_EVENT_LAST_EFFECT
	db low sfxTorpedoLaunch	;SOUND_EFFECT_EVENT_TORPEDO_LAUNCH		
	db low sfxNone		;SOUND_EFFECT_EVENT_SUBMARINE_DETONATE		
	db low sfxExplosion	;SOUND_EFFECT_EVENT_OVERWATER_EXPLOSION		
	db low sfxNone		;SOUND_EFFECT_EVENT_MINE_START			
	db low sfxGunFire	;SOUND_EFFECT_EVENT_GUN_FIRE			
	db low sfxNone		;SOUND_EFFECT_EVENT_SUBMARINE_EMERGENCE		
	db low sfxLaser		;SOUND_EFFECT_EVENT_AIR_ALARM			
	db low sfxExplosion	;SOUND_EFFECT_EVENT_UNDERWATER_EXPLOSION		
	db low sfxLaser		;SOUND_EFFECT_EVENT_LASER_FIRE			
	db low sfxNone		;SOUND_EFFECT_EVENT_ROCK_START			
	db low sfxBombDrop	;SOUND_EFFECT_EVENT_BOMB_START			
	db low sfxNone		;SOUND_EFFECT_EVENT_LEVEL_START			
	db low sfxTorpedoLaunch	;SOUND_EFFECT_EVENT_MENU_CLICK			
	db low sfxNone		;SOUND_EFFECT_EVENT_SUBMARINE_COLLISION		
	db low sfxNone		;SOUND_EFFECT_EVENT_SONAR			
	db low sfxExplosion	;SOUND_EFFECT_EVENT_ROCK_EXPLOSION		
	db low sfxExplosion	;SOUND_EFFECT_EVENT_BULLET_EXPLOSION		
	db low sfxExplosion	;SOUND_EFFECT_EVENT_SHIELD_EXPLOSION		
	db low sfxShield	;SOUND_EFFECT_EVENT_SHIELD_HIT			
	db low sfxExplosion	;SOUND_EFFECT_EVENT_LAUNCHER_EXPLOSION		
	db low sfxShield	;SOUND_EFFECT_EVENT_LAUNCHER_HIT		
	db low sfxGunFire	;SOUND_EFFECT_EVENT_LAUNCHER_FIRE		
	db low sfxExplosion	;SOUND_EFFECT_EVENT_MISSLE_EXPLOSION		
	db low sfxNone		;SOUND_EFFECT_EVENT_REACTOR_EXPLOSION		

	;сами данные для плеера		
sfxExplosion
	db %11001100
	db %10001100
	db %01001110
	db %11010110
	db %10110101
	db %10101000
	db %00101000
	db %10010000
	db %10000101
	db %10001000
	db %00010000
	db %01000100
	db %00000001
sfxNone	
	db 0
sfxBombDrop
	db %10101010
	db %11001100
	db %11110000
	db 0
sfxGunFire
	db %10100000
	db 0
sfxTorpedoLaunch
	db %10101010
	db %10101010
	db %10101010
	db %10101010
	db 0
sfxLaser
	db %01010110
	db %10000111
sfxShield
	db %10000111
	db %00001111

	db %10000011
	db %10110000
	db 0
	
	if high $ != high BeeperSoundEffectsTable
	assert 0
	display 'Таблица BeeperSoundEffectsTable находится вне одного сегмента'
	endif
	
	endif

EndBeeperSoundEffectsTable
