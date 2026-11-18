; Sea Dragon - ZX Spectrum 128K game (c) 2010 Andrew Zhiglov
;
; Main assembly file: memory layout and output binaries.
; Assembled by build.py with sjasmplus; the produced binaries are packed into
; a disk/tape image by the platform layer (platform/*).

	DEVICE ZXSPECTRUM128

	include "Constants.asm"
	include "Macros.asm"

;----------------------------------------------------------
; General Sound uploader, runs once from the BASIC loader (seadrag2.C)
	include "gsloader/GeneralSoundLoader.asm"

;----------------------------------------------------------
; Main code, page DEFAULT_PAGE + low memory (seadrag8.C)
	page DEFAULT_PAGE
	ifndef NO_GAP_FILL
	include "legacy/GapFill.asm"
	endif

	ORG START_ORG

	include "gfx/ClearnBuffer.asm"	;Выравнивание 512.	Медленно	Полные 2 сегмента
	include "world/ObjectInitData.asm"	;Выравнивание 256.	Медленно
	include "sound/Sound.asm"		;Без выравнивания.	Медленно	;только основная память	
	include "gfx/TempBuffer.asm"		;Выравнивание 256.	Медленно	;только основная память	
	include "world/LandscapeAreas.asm"	;Без выравнивания.	Медленно
	include "world/LandPtrs.asm"		;Выравнивание 256.	Медленно
	include "core/LevelDelays.asm"
	include "Strings.asm"		;Без выравнивания.	Медленно
	include "ui/Menu.asm"		;Без выравнивания.	Медленно
	include "StringsAbout.asm"	;Без выравнивания.	Медленно
	include "input/Control.asm"		;Без выравнивания.	Медленно	;только основная память	
	include "world/Landscape.asm"		;Без выравнивания.	Медленно
	include "world/LandscapeXCoordinates.asm";Без выравнивания.	Медленно
	include "core/Service.asm"		;Без выравнивания.	Медленно	;только основная память	
	include "StringsDefineKeys.asm"	;Без выравнивания.	Медленно
	include "world/ObjectsLandscape.asm"	;Выравнивание 4.	Медленно
	include "gfx/Font.asm"		;Выравнивание 8.	Медленно	;только основная память	
	include "ui/Interface.asm"		;Без выравнивания.	Медленно
	ifdef ENABLE_BEEPER_MUSIC
	include "lib/Beepola.asm"		;Без выравнивания.	Быстро		;только основная память	
	include "music/beeper/DasBoot.asm"		;Без выравнивания.	Быстро		;только основная память	
	endif
	include "core/Engine.asm"		;Без выравнивания.	Медленно
	include "core/Main.asm"		;Без выравнивания.	Медленно

	include "world/Submarine.asm"		;Без выравнивания.	Быстро, но можно медлено
	include "world/Objects.asm"		;Без выравнивания.	Быстро		;только основная память	
	include "gfx/SpritesTables.asm"	;Выравнивание 256.	Быстро
	include "gfx/Tiles.asm"		;Выравнивание 256.	Быстро		;только основная память	


IncLevel ;{
	ld a,(Level)
	cp MAX_LEVEL
	jr c,_1IncLevel
	xor a
_1IncLevel
	inc a
	ld (Level),a
	jp ConfigLevel
;}

AirAlarmSound ;{
	ld a,(FrameCount)
	and %00011111
	ret nz
	ld a,(SubmarineFlags)
	bit OBJECT_FLAGS_BIT_SUBMARINE_IS_DETONATING,a
	ret nz
	ld a,SOUND_EFFECT_EVENT_AIR_ALARM
	jp SoundEffectEvent
;}

	include "data/TilesData.asm"		;Выравнивание 256.	Быстро		Полные 16 сегментов
	
	include "gfx/Sprites.asm"		;Без выравнивания.	Быстро
	include "gfx/SpriteBuffers.asm"	;Выравнивание 128.	Быстро		Полные 10 сегментов
	include "StringsDevice.asm"
	
;	display $, " свободно ", /D, #BDBD - $, " ВРЕМЕННО"

;Устанавливает мышь в соответствии с координатами подлодки
SetMouse ;{
	ld a,(SubmarineX)
	ld l,a	;L=new X-axis
	ld a,(SubmarineY)
	ld h,a	;H=new Y-axis
	jp KOREKCE
;}

;играет музыку a и в случае необходимости ждет нажатия клавиши
MusicEventAndWaitAnyKey ;{
	call MusicEvent
	bit VARIABLES_FLAGS_BIT_MUTE,(iy + IDX_VARIABLES_FLAGS)
	jr nz,_1MusicEventAndWaitAnyKey
	bit VARIABLES_MUSIC_DEVICE_BIT_BEEPER,(iy + IDX_VARIABLES_MUSIC_DEVICE)
	ret nz
_1MusicEventAndWaitAnyKey	
	jp WaitAnyKey	
;}
	

		
FreeMem4
        ORG #BDBD
        display $, " свободно ", /D, $-FreeMem4, " байт перед командой JP INTERR"
	if FreeMem4 > $
		assert 0
		display "Ошибка: Перекрытие команды JR INTERR"
	endif	
InterruptProcedure = $ + 1
        JP INTERR
Start
	jp Init
;AboutString
;	db "GAME BY ANDREW ZHIGLOV", 0	;26
	include "core/CheckCheat.asm"		;Без выравнивания.	Медленно	;только основная память	

FreeMem1
        ORG #BE00
        display $, " свободно ", /D, $-FreeMem1, " байт перед таблицей вектора прерываний"
	if FreeMem1 > $
		assert 0
		display "Ошибка: Перекрытие таблицы вектора прерываний"
	endif		
VectorInterr
        ;вектор прерываний
        DUP 257
         DB #BD
        EDUP 
	include "lib/KMouse.asm"	;Без выравнивания.	Медленно	;только основная память	
	include "core/Interrupt.asm"						;Без выравнивания.	Медленно	;только основная память	
	include "core/Variables.asm"		;Без выравнивания.	Медленно	;только основная память	

FreeMem8
	display $, " свободно ", /D,  #C000 - FreeMem8, " байт после таблицы вектора прерываний"
	if FreeMem8 > #C000
		assert 0
		display "Ошибка: Перекрытие пространства страницы"
	endif		


;----------------------------------------------------------
	org #C000
	page AY_MUSIC_PAGE
	include "sound/AYMusic.asm"

FreeMem6
	display $, ' свободно ', /D,  65536 - FreeMem6, ' в конце страницы AY_MUSIC_PAGE'
	SAVEBIN "seadrag4.C", #C000, $-#C000


;----------------------------------------------------------
	org #C000
	page AY_SOUND_PAGE
	include "sound/AYSound.asm"
	include "gfx/ScrollWindow.asm"

FreeMem5
	display $, ' свободно ', /D,  65536 - FreeMem5, ' в конце страницы AY_SOUND_PAGE'
	SAVEBIN "seadrag5.C", #C000, $-#C000


;----------------------------------------------------------
	org #C000
	page IO_PAGE
	include "core/Finale.asm"	

FreeMem2
	display $, ' свободно ', /D,  65536 - FreeMem2, ' в конце страницы IO_PAGE'
	SAVEBIN "seadrag6.C", #C000, $-#C000


;----------------------------------------------------------
	org #C000
	page AY_MELODY_PAGE
	include "sound/AYMelody.asm"

FreeMem3
	display $, ' свободно ', /D,  65536 - FreeMem3, ' в конце страницы AY_MELODY_PAGE'
	SAVEBIN "seadrag7.C", #C000, $-#C000	


;----------------------------------------------------------
	org #C000
	page DEFAULT_PAGE
	;зарезервировано на случай отсутствия памяти 128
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
LevelCompleteJump	
	jp LevelComleteTiny	;+11
GameOverSuccessJump	
	jp GameOverSuccessTiny	;+14

	include "gfx/ShiftLandscape.asm"	;Без выравнивания.	Быстро
	include "world/ObjectData.asm"		;Выравнивание 256.	Быстро		Полный 1 сегмент
	include "gfx/SpriteBufferPtrs.asm"	;Выравнивание 256.	быстро
	include "data/SpriteData.asm"		;Выравнивание 16.	Быстро	
	include "data/LandscapeAtrData.asm"	;Выравнивание 2.	Быстро	
	include "data/LandscapeData.asm"	;Выравнивание 4.	Быстро	
	include "core/Demo.asm"
	include "gfx/Waves.asm"
	include "core/Mission.asm"
	include "StringsGameOverSuccess.asm"	;Без выравнивания.	Медленно
	include "StringsWellDone.asm"	;Без выравнивания.	Медленно
	include "StringsMissionComplete.asm"
	include "input/KeysForMouse.asm"





FreeMem7
	display $, ' свободно ', /D,  65536 - FreeMem7, ' байт в конце страницы DEFAULT_PAGE'

	SAVEBIN "seadrag8.C", START_ORG, $-START_ORG

	page DEFAULT_PAGE
	SAVESNA "SeaDragon.sna", Start
