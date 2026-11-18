
	display $, ' свободно ', /D, SpritesPtr - $, ' байт перед SpritesPtr'
	ALIGN 16
	display $, " ", /D, $, "                Размер=", /D, EndSpriteData - $, " SpriteData.zx"
	
SpritesPtr
MineHawser
	dw Mine8, Mine9, Mine10, Mine11
	dw Mine12, Mine13, Mine14, Mine15
	
	ALIGN 16
Explosion 
	dw Explosion0, Explosion1, Explosion2, Explosion3
	dw Explosion4, Explosion5, Explosion6, Explosion7

	ALIGN 16
SEmpty 
	dw SEmpty0, SEmpty1, SEmpty2, SEmpty3
	dw SEmpty4, SEmpty5, SEmpty6, SEmpty7

	ALIGN 16
Bullet 
	dw Bullet0, Bullet1, Bullet2, Bullet3
	dw Bullet4, Bullet5, Bullet6, Bullet7

	ALIGN 32
Submarine 
	dw Submarine00
	dw Submarine10
	dw Submarine20
	dw Submarine30
	dw Submarine40
	dw Submarine50
	dw Submarine60
	dw Submarine70

	dw Submarine01
	dw Submarine11
	dw Submarine21
	dw Submarine31
	dw Submarine41
	dw Submarine51
	dw Submarine61
	dw Submarine71
	
	ALIGN 32
Gun 
	dw Gun0, Gun1, Gun2, Gun3
	dw Gun4, Gun5, Gun6, Gun7
	dw Gun8, Gun9, Gun10, Gun11
	dw Gun12, Gun13, Gun14, Gun15

	ALIGN 16
MineFloat 
	dw Mine0, Mine1, Mine2, Mine3
	dw Mine4, Mine5, Mine6, Mine7

	ALIGN 16
Hawser	 
	dw Hawser0, Hawser1, Hawser2, Hawser3
	dw Hawser4, Hawser5, Hawser6, Hawser7

	ALIGN 16
Bomb 
	dw Bomb0, Bomb1, Bomb2, Bomb3
	dw Bomb4, Bomb5, Bomb6, Bomb7

	ALIGN 16
Board 
	dw Board0, Board1, Board2, Board3
	dw Board4, Board5, Board6, Board7

	ALIGN 16
CruiserRight 
	dw CruiserRight0, CruiserRight1, CruiserRight2, CruiserRight3
	dw CruiserRight4, CruiserRight5, CruiserRight6, CruiserRight7

	ALIGN 16
CruiserLeft 
	dw CruiserLeft0, CruiserLeft1, CruiserLeft2, CruiserLeft3
	dw CruiserLeft4, CruiserLeft5, CruiserLeft6, CruiserLeft7

	ALIGN 32
Laser 
	dw Laser0, Laser1, Laser2, Laser3
	dw Laser4, Laser5, Laser6, Laser7
	dw Laser8, Laser9, Laser10, Laser11
	dw Laser12, Laser13, Laser14, Laser15

	ALIGN 16
Beam 
	dw Beam0, Beam1, Beam2, Beam3
	dw Beam4, Beam5, Beam6, Beam7

	ALIGN 16
Torpedo 
	dw Torpedo0, Torpedo1, Torpedo2, Torpedo3
	dw Torpedo4, Torpedo5, Torpedo6, Torpedo7

	ALIGN 16
Rock 
	dw Rock0, Rock1, Rock2, Rock3
	dw Rock4, Rock5, Rock6, Rock7

	ALIGN 16
Reactor 
	dw Reactor0, Reactor1, Reactor2, Reactor3
	dw Reactor4, Reactor5, Reactor6, Reactor7

	ALIGN 16
Shield 
	dw Shield0, Shield1, Shield2, Shield3
	dw Shield4, Shield5, Shield6, Shield7
	
	ALIGN 16
RockFalling
	dw Rock8, Rock9, Rock10, Rock11
	dw Rock12, Rock13, Rock14, Rock15

	ALIGN 16
Launcher
	dw Launcher0, Launcher1, Launcher3, Launcher2
LauncherTop
	dw Launcher4, Launcher5, Launcher7, Launcher6

	ALIGN 16
Bubble
	dw Bubble0, Bubble1, Bubble2, Bubble3
	dw Bubble4, Bubble5, Bubble6, Bubble7

	ALIGN 8
Missle
	dw Missle0, Missle2, Missle4, Missle6


;Спрайт воздуха ;{
	ALIGN 8
Air0
	db %00000000
	db %10000000
	db %11000000
	db %11100000
	db %11110000
	db %11111000
	db %11111100
	db %11111110
;}

;Спрайт торпеды (взрывчасть, спрайт) ;{
Torpedo0
	db %00000011, %11111110
	db %00000000, %00000000
Torpedo1
	db %00000001, %01111111
	db %10000000, %00000000
Torpedo2
	db %00000000, %00111111
	db %11000000, %10000000
Torpedo3
	db %00000000, %00011111
	db %01100000, %11000000
Torpedo4
	db %00000000, %00001111
	db %00110000, %11100000
Torpedo5
	db %00000000, %00000111
	db %00011000, %11110000
Torpedo6
	db %00000000, %00000011
	db %00001100, %11111000
Torpedo7
	db %00000000, %00000001
	db %00000110, %11111100
;}

;Спрайт сталактита змейкой (маска, спрайт) ;{
Rock0
	incbin "sprites/Rock.bin"
Rock1	= Rock0 + DOUBLE_SPRITE_SIZE
Rock2	= Rock1 + DOUBLE_SPRITE_SIZE
Rock3	= Rock2 + DOUBLE_SPRITE_SIZE
Rock4	= Rock3 + DOUBLE_SPRITE_SIZE
Rock5	= Rock4 + DOUBLE_SPRITE_SIZE
Rock6	= Rock5 + DOUBLE_SPRITE_SIZE
Rock7	= Rock6 + DOUBLE_SPRITE_SIZE
Rock8	= Rock7 + DOUBLE_SPRITE_SIZE
Rock9	= Rock8 + DOUBLE_SPRITE_SIZE
Rock10	= Rock9 + DOUBLE_SPRITE_SIZE
Rock11	= Rock10 + DOUBLE_SPRITE_SIZE
Rock12	= Rock11 + DOUBLE_SPRITE_SIZE
Rock13	= Rock12 + DOUBLE_SPRITE_SIZE
Rock14	= Rock13 + DOUBLE_SPRITE_SIZE
Rock15	= Rock14 + DOUBLE_SPRITE_SIZE
;}

;Спрайт щита змейкой (маска, спрайт) ;{
Shield0
	incbin "sprites/Shield.bin"
Shield1	= Shield0 + DOUBLE_SPRITE_SIZE
Shield2	= Shield1 + DOUBLE_SPRITE_SIZE
Shield3	= Shield2 + DOUBLE_SPRITE_SIZE
Shield4	= Shield3 + DOUBLE_SPRITE_SIZE
Shield5	= Shield4 + DOUBLE_SPRITE_SIZE
Shield6	= Shield5 + DOUBLE_SPRITE_SIZE
Shield7	= Shield6 + DOUBLE_SPRITE_SIZE

;}


;Спрайт пусковой установки (маска, спрайт) ;{
Launcher0
	incbin "sprites/Launcher.bin"
Launcher1	= Launcher0 + DOUBLE_SPRITE_SIZE
Launcher2	= Launcher1 + DOUBLE_SPRITE_SIZE
Launcher3	= Launcher2 + DOUBLE_SPRITE_SIZE
Launcher4	= Launcher3 + DOUBLE_SPRITE_SIZE
Launcher5	= Launcher4 + DOUBLE_SPRITE_SIZE
Launcher6	= Launcher5 + DOUBLE_SPRITE_SIZE
Launcher7	= Launcher6 + DOUBLE_SPRITE_SIZE
;}

;Спрайт реактора змейкой (маска, спрайт) ;{
Reactor0
	incbin "sprites/Reactor.bin"
Reactor1	= Reactor0 + DOUBLE_SPRITE_SIZE
Reactor2	= Reactor1 + DOUBLE_SPRITE_SIZE
Reactor3	= Reactor2 + DOUBLE_SPRITE_SIZE
Reactor4	= Reactor3 + DOUBLE_SPRITE_SIZE
Reactor5	= Reactor4 + DOUBLE_SPRITE_SIZE
Reactor6	= Reactor5 + DOUBLE_SPRITE_SIZE
Reactor7	= Reactor6 + DOUBLE_SPRITE_SIZE

;}

;Спрайт луча от лазера змейкой (маска, спрайт) ;{
Beam0
	incbin "sprites/Beam.bin"
Beam1	= Beam0 + SINGLE_SPRITE_SIZE
Beam2	= Beam1 + SINGLE_SPRITE_SIZE
Beam3	= Beam2 + SINGLE_SPRITE_SIZE
Beam4	= Beam3 + SINGLE_SPRITE_SIZE
Beam5	= Beam4 + SINGLE_SPRITE_SIZE
Beam6	= Beam5 + SINGLE_SPRITE_SIZE
Beam7	= Beam6 + SINGLE_SPRITE_SIZE
;}

;Спрайт борта щита змейкой (маска, спрайт) ;{
Board0
	incbin "sprites/Board.bin"
Board1	= Board0 + SINGLE_SPRITE_SIZE
Board2	= Board1 + SINGLE_SPRITE_SIZE
Board3	= Board2 + SINGLE_SPRITE_SIZE
Board4	= Board3 + SINGLE_SPRITE_SIZE
Board5	= Board4 + SINGLE_SPRITE_SIZE
Board6	= Board5 + SINGLE_SPRITE_SIZE
Board7	= Board6 + SINGLE_SPRITE_SIZE
;}

;Спрайт лазера змейкой (маска, спрайт) ;{
Laser0
	incbin "sprites/Laser.bin"
Laser1	= Laser0 + DOUBLE_SPRITE_SIZE
Laser2	= Laser1 + DOUBLE_SPRITE_SIZE
Laser3	= Laser2 + DOUBLE_SPRITE_SIZE
Laser4	= Laser3 + DOUBLE_SPRITE_SIZE
Laser5	= Laser4 + DOUBLE_SPRITE_SIZE
Laser6	= Laser5 + DOUBLE_SPRITE_SIZE
Laser7	= Laser6 + DOUBLE_SPRITE_SIZE
Laser8	= Laser7 + DOUBLE_SPRITE_SIZE
Laser9	= Laser8 + DOUBLE_SPRITE_SIZE
Laser10	= Laser9 + DOUBLE_SPRITE_SIZE
Laser11	= Laser10 + DOUBLE_SPRITE_SIZE
Laser12	= Laser11 + DOUBLE_SPRITE_SIZE
Laser13	= Laser12 + DOUBLE_SPRITE_SIZE
Laser14	= Laser13 + DOUBLE_SPRITE_SIZE
Laser15	= Laser14 + DOUBLE_SPRITE_SIZE
;}

;Спрайт левой части крейсера змейкой (маска, спрайт) ;{
CruiserLeft0
	incbin "sprites/CruiserL.bin"
CruiserLeft1	= CruiserLeft0 + DOUBLE_SPRITE_SIZE
CruiserLeft2	= CruiserLeft1 + DOUBLE_SPRITE_SIZE
CruiserLeft3	= CruiserLeft2 + DOUBLE_SPRITE_SIZE
CruiserLeft4	= CruiserLeft3 + DOUBLE_SPRITE_SIZE
CruiserLeft5	= CruiserLeft4 + DOUBLE_SPRITE_SIZE
CruiserLeft6	= CruiserLeft5 + DOUBLE_SPRITE_SIZE
CruiserLeft7	= CruiserLeft6 + DOUBLE_SPRITE_SIZE
;}

;Спрайт правой части крейсера змейкой (маска, спрайт) ;{
CruiserRight0
	incbin "sprites/CruiserR.bin"
CruiserRight1	= CruiserRight0 + DOUBLE_SPRITE_SIZE
CruiserRight2	= CruiserRight1 + DOUBLE_SPRITE_SIZE
CruiserRight3	= CruiserRight2 + DOUBLE_SPRITE_SIZE
CruiserRight4	= CruiserRight3 + DOUBLE_SPRITE_SIZE
CruiserRight5	= CruiserRight4 + DOUBLE_SPRITE_SIZE
CruiserRight6	= CruiserRight5 + DOUBLE_SPRITE_SIZE
CruiserRight7	= CruiserRight6 + DOUBLE_SPRITE_SIZE
;}

;Спрайт бомбы змейкой (маска, спрайт) ;{
Bomb0
	incbin "sprites/Bomb.bin"
Bomb1 = Bomb0 + SINGLE_SPRITE_SIZE
Bomb2 = Bomb1 + SINGLE_SPRITE_SIZE
Bomb3 = Bomb2 + SINGLE_SPRITE_SIZE
Bomb4 = Bomb3 + SINGLE_SPRITE_SIZE
Bomb5 = Bomb4 + SINGLE_SPRITE_SIZE
Bomb6 = Bomb5 + SINGLE_SPRITE_SIZE
Bomb7 = Bomb6 + SINGLE_SPRITE_SIZE	
;}

;;Спрайт троса змейкой (маска, спрайт) ;{
;Hawser0
;Hawser1 = Hawser0 + SINGLE_SPRITE_SIZE
;Hawser2 = Hawser1 + SINGLE_SPRITE_SIZE
;Hawser3 = Hawser2 + SINGLE_SPRITE_SIZE
;Hawser4 = Hawser3 + SINGLE_SPRITE_SIZE
;Hawser5 = Hawser4 + SINGLE_SPRITE_SIZE
;Hawser6 = Hawser5 + SINGLE_SPRITE_SIZE
;Hawser7 = Hawser6 + SINGLE_SPRITE_SIZE
;;}

;Спрайт троса без маски Обыкновенный построчный ;{
TEMP1	= %0001000000000000
TEMP2	= %0010000000000000

Hawser0
	db high (TEMP1>>0)
	db low (TEMP1>>0)
	db high (TEMP2>>0)
	db low (TEMP2>>0)
;	db high (TEMP1>>0)
;	db low (TEMP1>>0)
;	db high (TEMP2>>0)
;	db low (TEMP2>>0)
Hawser1
	db high (TEMP1>>1)
	db low (TEMP1>>1)
	db high (TEMP2>>1)
	db low (TEMP2>>1)
;	db high (TEMP1>>1)
;	db low (TEMP1>>1)
;	db high (TEMP2>>1)
;	db low (TEMP2>>1)
Hawser2
	db high (TEMP1>>2)
	db low (TEMP1>>2)
	db high (TEMP2>>2)
	db low (TEMP2>>2)
;	db high (TEMP1>>2)
;	db low (TEMP1>>2)
;	db high (TEMP2>>2)
;	db low (TEMP2>>2)
Hawser3
	db high (TEMP1>>3)
	db low (TEMP1>>3)
	db high (TEMP2>>3)
	db low (TEMP2>>3)
;	db high (TEMP1>>3)
;	db low (TEMP1>>3)
;	db high (TEMP2>>3)
;	db low (TEMP2>>3)
Hawser4
	db high (TEMP1>>4)
	db low (TEMP1>>4)
	db high (TEMP2>>4)
	db low (TEMP2>>4)
;	db high (TEMP1>>4)
;	db low (TEMP1>>4)
;	db high (TEMP2>>4)
;	db low (TEMP2>>4)
Hawser5
	db high (TEMP1>>5)
	db low (TEMP1>>5)
	db high (TEMP2>>5)
	db low (TEMP2>>5)
;	db high (TEMP1>>5)
;	db low (TEMP1>>5)
;	db high (TEMP2>>5)
;	db low (TEMP2>>5)
Hawser6
	db high (TEMP1>>6)
	db low (TEMP1>>6)
	db high (TEMP2>>6)
	db low (TEMP2>>6)
;	db high (TEMP1>>6)
;	db low (TEMP1>>6)
;	db high (TEMP2>>6)
;	db low (TEMP2>>6)
Hawser7
	db high (TEMP1>>7)
	db low (TEMP1>>7)
	db high (TEMP2>>7)
	db low (TEMP2>>7)
;	db high (TEMP1>>7)
;	db low (TEMP1>>7)
;	db high (TEMP2>>7)
;	db low (TEMP2>>7)
;}

;Спрайт мины змейкой (маска, спрайт) ;{
Mine0
	incbin "sprites/MineF.bin"
Mine1	= Mine0 + DOUBLE_SPRITE_SIZE
Mine2	= Mine1 + DOUBLE_SPRITE_SIZE
Mine3	= Mine2 + DOUBLE_SPRITE_SIZE
Mine4	= Mine3 + DOUBLE_SPRITE_SIZE
Mine5	= Mine4 + DOUBLE_SPRITE_SIZE
Mine6	= Mine5 + DOUBLE_SPRITE_SIZE
Mine7	= Mine6 + DOUBLE_SPRITE_SIZE

Mine8	
	incbin "sprites/MineH.bin"
Mine9	= Mine8 + DOUBLE_SPRITE_SIZE
Mine10	= Mine9 + DOUBLE_SPRITE_SIZE
Mine11	= Mine10 + DOUBLE_SPRITE_SIZE
Mine12	= Mine11 + DOUBLE_SPRITE_SIZE
Mine13	= Mine12 + DOUBLE_SPRITE_SIZE
Mine14	= Mine13 + DOUBLE_SPRITE_SIZE
Mine15	= Mine14 + DOUBLE_SPRITE_SIZE
;}

;Спрайт мины змейкой (маска, спрайт) ;{
Gun0
	incbin "sprites/Gun.bin"
Gun1	= Gun0 + DOUBLE_SPRITE_SIZE
Gun2	= Gun1 + DOUBLE_SPRITE_SIZE
Gun3	= Gun2 + DOUBLE_SPRITE_SIZE
Gun4	= Gun3 + DOUBLE_SPRITE_SIZE
Gun5	= Gun4 + DOUBLE_SPRITE_SIZE
Gun6	= Gun5 + DOUBLE_SPRITE_SIZE
Gun7	= Gun6 + DOUBLE_SPRITE_SIZE
Gun8	= Gun7 + DOUBLE_SPRITE_SIZE
Gun9	= Gun8 + DOUBLE_SPRITE_SIZE
Gun10	= Gun9 + DOUBLE_SPRITE_SIZE
Gun11	= Gun10 + DOUBLE_SPRITE_SIZE
Gun12	= Gun11 + DOUBLE_SPRITE_SIZE
Gun13	= Gun12 + DOUBLE_SPRITE_SIZE
Gun14	= Gun13 + DOUBLE_SPRITE_SIZE
Gun15	= Gun14 + DOUBLE_SPRITE_SIZE
;}

;Спрайт подлодки ;{
Submarine00
	incbin "sprites/Submarine.bin"
Submarine01 = Submarine00 + SUBMARINE_SPRITE_SIZE
Submarine10 = Submarine01 + SUBMARINE_SPRITE_SIZE
Submarine11 = Submarine10 + SUBMARINE_SPRITE_SIZE
Submarine20 = Submarine11 + SUBMARINE_SPRITE_SIZE
Submarine21 = Submarine20 + SUBMARINE_SPRITE_SIZE
Submarine30 = Submarine21 + SUBMARINE_SPRITE_SIZE
Submarine31 = Submarine30 + SUBMARINE_SPRITE_SIZE
Submarine40 = Submarine31 + SUBMARINE_SPRITE_SIZE
Submarine41 = Submarine40 + SUBMARINE_SPRITE_SIZE
Submarine50 = Submarine41 + SUBMARINE_SPRITE_SIZE
Submarine51 = Submarine50 + SUBMARINE_SPRITE_SIZE
Submarine60 = Submarine51 + SUBMARINE_SPRITE_SIZE
Submarine61 = Submarine60 + SUBMARINE_SPRITE_SIZE
Submarine70 = Submarine61 + SUBMARINE_SPRITE_SIZE
Submarine71 = Submarine70 + SUBMARINE_SPRITE_SIZE
;}

;Спрайт пули змейкой (маска, спрайт) ;{
Bullet0
	incbin "sprites/Bullet.bin"
Bullet1	= Bullet0 + SINGLE_SPRITE_SIZE
Bullet2	= Bullet1 + SINGLE_SPRITE_SIZE
Bullet3	= Bullet2 + SINGLE_SPRITE_SIZE
Bullet4	= Bullet3 + SINGLE_SPRITE_SIZE
Bullet5	= Bullet4 + SINGLE_SPRITE_SIZE
Bullet6	= Bullet5 + SINGLE_SPRITE_SIZE
Bullet7	= Bullet6 + SINGLE_SPRITE_SIZE
;}

;Спрайт пустого единичного спрайта змейкой (маска, спрайт) ;{
SEmpty0
	incbin "sprites/SEmpty.bin"
SEmpty1	= SEmpty0 + SINGLE_SPRITE_SIZE
SEmpty2	= SEmpty1 + SINGLE_SPRITE_SIZE
SEmpty3	= SEmpty2 + SINGLE_SPRITE_SIZE
SEmpty4	= SEmpty3 + SINGLE_SPRITE_SIZE
SEmpty5	= SEmpty4 + SINGLE_SPRITE_SIZE
SEmpty6	= SEmpty5 + SINGLE_SPRITE_SIZE
SEmpty7	= SEmpty6 + SINGLE_SPRITE_SIZE
;}

;Спрайт взрыва змейкой (маска, спрайт) ;{
Explosion0
	incbin "sprites/Explosion.bin"
Explosion1	= Explosion0 + DOUBLE_SPRITE_SIZE
Explosion2	= Explosion1 + DOUBLE_SPRITE_SIZE
Explosion3	= Explosion2 + DOUBLE_SPRITE_SIZE
Explosion4	= Explosion3 + DOUBLE_SPRITE_SIZE
Explosion5	= Explosion4 + DOUBLE_SPRITE_SIZE
Explosion6	= Explosion5 + DOUBLE_SPRITE_SIZE
Explosion7	= Explosion6 + DOUBLE_SPRITE_SIZE
;}

;Спрайт прямоугольника змейкой (маска, спрайт) ;{
Box0		ds DOUBLE_SPRITE_SIZE, #FF
;}

;Спрайт пузырьков змейкой (маска, спрайт) ;{
Bubble0
	incbin "sprites/Bubble.bin"
Bubble1	= Bubble0 + BUBBLE_SPRITE_SIZE
Bubble2	= Bubble1 + BUBBLE_SPRITE_SIZE
Bubble3	= Bubble2 + BUBBLE_SPRITE_SIZE
Bubble4	= Bubble3 + BUBBLE_SPRITE_SIZE
Bubble5	= Bubble4 + BUBBLE_SPRITE_SIZE
Bubble6	= Bubble5 + BUBBLE_SPRITE_SIZE
Bubble7	= Bubble6 + BUBBLE_SPRITE_SIZE

;}

;Спрайт пули пусковой установки змейкой (маска, спрайт) ;{
Missle0
	incbin "sprites/Missile.bin"
Missle2	= Missle0 + BUBBLE_SPRITE_SIZE
Missle4	= Missle2 + BUBBLE_SPRITE_SIZE
Missle6	= Missle4 + BUBBLE_SPRITE_SIZE
;}

EndSpriteData
