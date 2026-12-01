; Sea Dragon - ZX Spectrum 128K game (c) 2010 Andrew Zhiglov
;
; Main assembly file: memory layout and output binaries.
; Assembled by build.py with sjasmplus; the produced binaries are packed into
; a disk/tape image by the platform layer (platform/*).

	DEVICE ZXSPECTRUM128

	include "Constants.asm"
	include "Macros.asm"
	include "Packed.asm"
	include "nxp/nxp.inc"		;ZX Spectrum Next: точки входа плеера NXP (DAC)		;размеры сжатых блоков (build/gen, пишет build.py)

;----------------------------------------------------------
; General Sound uploader, run by the loader before the game is loaded (sd_gs.C)
	include "gsloader/GeneralSoundLoader.asm"

;----------------------------------------------------------
; Main code, page DEFAULT_PAGE + low memory (sd_main.C)
	page DEFAULT_PAGE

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

	include "sound/GsCommand.asm"	;Без выравнивания.	Медленно	;только основная память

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
AYMusicPageEnd
	display $, ' свободно ', /D,  65536 - FreeMem6, ' в конце страницы AY_MUSIC_PAGE'
	SAVEBIN "sd_p3.C", #C000, $-#C000


;----------------------------------------------------------
	org #C000
	page AY_SOUND_PAGE
	include "sound/AYSound.asm"
	include "gfx/ScrollWindow.asm"

FreeMem5
AYSoundPageEnd
	display $, ' свободно ', /D,  65536 - FreeMem5, ' в конце страницы AY_SOUND_PAGE'
	SAVEBIN "sd_p1.C", #C000, $-#C000


;----------------------------------------------------------
	org #C000
	page IO_PAGE
	include "core/Finale.asm"	

FreeMem2
IOPageEnd
	display $, ' свободно ', /D,  65536 - FreeMem2, ' в конце страницы IO_PAGE'
	SAVEBIN "sd_p4.C", #C000, $-#C000


;----------------------------------------------------------
	org #C000
	page AY_MELODY_PAGE
	include "sound/AYMelody.asm"

FreeMem3
AYMelodyPageEnd
	display $, ' свободно ', /D,  65536 - FreeMem3, ' в конце страницы AY_MELODY_PAGE'
	SAVEBIN "sd_p6.C", #C000, $-#C000	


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
	include "core/NextInit.asm"





FreeMem7
MainBlockEnd
	display $, ' свободно ', /D,  65536 - FreeMem7, ' байт в конце страницы DEFAULT_PAGE'

	SAVEBIN "sd_main.C", START_ORG, $-START_ORG

	page DEFAULT_PAGE
	SAVESNA "SeaDragon.sna", Start

;----------------------------------------------------------
; Machine-code loaders (one per medium), see loader/Loader.asm
	include "loader/DiskLayout.asm"

	DEFINE LOADER_TRDOS
	module LoaderTrdos
	include "loader/Loader.asm"
	endmodule
	SAVEBIN "loader_trdos.C", LoaderTrdos.LoaderStart, LoaderTrdos.LoaderEnd - LoaderTrdos.LoaderStart
	UNDEFINE LOADER_TRDOS

; Opus Discovery: one file "run" for both formats, "SD" = 40 x 1 x 18 x 256 and
; "DD" = 80 x 2 x 10 x 512 (the data sit at 512-byte boundaries of the file; the
; loader reads the geometry from the anchor sector). No General Sound data (like
; SeaDragon.tap). The BASIC part of "run" carries a 15-byte stub (made by
; build.py) + the loader in its variables area.
	DEFINE LOADER_OPUS

	module LoaderOpus
	include "loader/DiskLayoutOpus.asm"
	include "loader/Loader.asm"
	endmodule
	SAVEBIN "loader_opus.C", LoaderOpus.LoaderStart, LoaderOpus.LoaderEnd - LoaderOpus.LoaderStart

	UNDEFINE LOADER_OPUS

; MGT +D / DISCiPLE (G+DOS, GDOS, Uni-DOS): one BASIC file "SeaDragon"; its
; variables area carries the 15-byte stub + this loader (as on the Opus), the data
; follow the BASIC part in the same file with the TR-DOS offsets (DiskLayout.asm,
; GsPlan), General Sound data included. The loader finds its file in the catalogue
; and reads it with the direct WD1772 driver lib/pdio.asm.
	DEFINE LOADER_MGT
	module LoaderMgt
	include "loader/Loader.asm"
	endmodule
	SAVEBIN "loader_mgt.C", LoaderMgt.LoaderStart, LoaderMgt.LoaderEnd - LoaderMgt.LoaderStart
	UNDEFINE LOADER_MGT


	DEFINE LOADER_TAPE
	module LoaderTape
	include "loader/Loader.asm"
	endmodule
	SAVEBIN "loader_tape.C", LoaderTape.LoaderStart, LoaderTape.LoaderEnd - LoaderTape.LoaderStart

	DEFINE LOADER_TAPE_GS
	module LoaderTapeGs
	include "loader/Loader.asm"
	endmodule
	SAVEBIN "loader_tape_gs.C", LoaderTapeGs.LoaderStart, LoaderTapeGs.LoaderEnd - LoaderTapeGs.LoaderStart
	UNDEFINE LOADER_TAPE_GS
	UNDEFINE LOADER_TAPE
