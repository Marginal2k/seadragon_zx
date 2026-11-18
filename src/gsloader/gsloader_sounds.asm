; This table describes the sizes and structure of sound effects to be uploaded into GS.
; Each effect is divided into blocks (see GS_PART_SIZE in build.py), delta-encoded and packed (ZX0, or MegaLZ in the release build)
;
; Table data format for each sound:
;
; DB	effect number
;
; DB	size of packed block 1		(disc sectors) 
; DW	size of unpacked block 1	(bytes) 
;
; ...
;
; DB	size of packed block N		(disc sectors) 
; DW	size of unpacked block N	(bytes) 
;
; DB	BLOCKSEND - end of current sound data marker
;
; DB	sample play note	[00..5F]
; DB	sample play volume	[00..40]
; DB	sample play priority	[01..FE]
; DB	sample play seekfirst	[00001111]
; DB	sample play seeklast	[00001111]
;
; DB	#ff - end of sounds table marker
;

SOUNDS_TABLE
;/-------------------------------------------------------------------------------------------/
;01.raw
				DB	1

				DB	21
				DW	10000
				DB	2
				DW	2144
				DB	DATA_BLOCKS_END
				DB	63
				DB	48
				DB	120
				DB	%00000001
				DB	%00001101
;/-------------------------------------------------------------------------------------------/
;02.raw
				DB	2

				DB	35
				DW	10000
				DB	36
				DW	10000
				DB	32
				DW	10000
				DB	26
				DW	10000
				DB	9
				DW	5969
				DB	DATA_BLOCKS_END
				DB	64
				DB	64
				DB	160
				DB	%00000001
				DB	%00001001
;/-------------------------------------------------------------------------------------------/
;03.raw
				DB	3

				DB	35
				DW	10000
				DB	43
				DW	10000
				DB	24
				DW	6120
				DB	DATA_BLOCKS_END
				DB	57
				DB	56
				DB	150
				DB	%00001000
				DB	%00001101
;/-------------------------------------------------------------------------------------------/
;04.raw
				DB	4

				DB	26
				DW	10000
				DB	1
				DW	288
				DB	DATA_BLOCKS_END
				DB	61
				DB	56
				DB	120
				DB	%00001000
				DB	%00001101
;/-------------------------------------------------------------------------------------------/
;05.raw
				DB	5

				DB	16
				DW	4240
				DB	DATA_BLOCKS_END
				DB	69
				DB	64
				DB	120
				DB	%00001000
				DB	%00001000
;/-------------------------------------------------------------------------------------------/
;06.raw
				DB	6

				DB	38
				DW	10000
				DB	9
				DW	3136
				DB	DATA_BLOCKS_END
				DB	#35
				DB	64
				DB	140
				DB	%00000001
				DB	%00001001
;/-------------------------------------------------------------------------------------------/
;07.raw
				DB	7

				DB	27
				DW	7920
				DB	DATA_BLOCKS_END
				DB	#35
				DB	48
				DB	170
				DB	%00000001
				DB	%00001001
;/-------------------------------------------------------------------------------------------/
;08.raw
				DB	8

				DB	21
				DW	9591
				DB	DATA_BLOCKS_END
				DB	#35
				DB	64
				DB	130
				DB	%00001000
				DB	%00001101
;/-------------------------------------------------------------------------------------------/
;09.raw
				DB	9

				DB	33
				DW	10000
				DB	28
				DW	10000
				DB	18
				DW	10000
				DB	13
				DW	10000
				DB	4
				DW	4513
				DB	DATA_BLOCKS_END
				DB	#47
				DB	48
				DB	130
				DB	%00001001
				DB	%00001101
;/-------------------------------------------------------------------------------------------/
;10.raw
				DB	10

				DB	28
				DW	7680
				DB	DATA_BLOCKS_END
				DB	57
				DB	64
				DB	120
				DB	%00001000
				DB	%00001101
;/-------------------------------------------------------------------------------------------/
;11.raw
				DB	11

				DB	33
				DW	10000
				DB	18
				DW	8689
				DB	DATA_BLOCKS_END
				DB	#3c
				DB	48
				DB	110
				DB	%00001000
				DB	%00001101
;/-------------------------------------------------------------------------------------------/
;12.raw
				DB	12

				DB	32
				DW	10000
				DB	19
				DW	10000
				DB	1
				DW	1028
				DB	DATA_BLOCKS_END
				DB	#41
				DB	64
				DB	130
				DB	%00001000
				DB	%00001001
;/-------------------------------------------------------------------------------------------/
;13.raw
				DB	13

				DB	31
				DW	10000
				DB	10
				DW	6632
				DB	DATA_BLOCKS_END
				DB	#47
				DB	64
				DB	130
				DB	%00001000
				DB	%00001101
;/-------------------------------------------------------------------------------------------/
;14.raw
				DB	14

				DB	41
				DW	10000
				DB	26
				DW	8953
				DB	DATA_BLOCKS_END
				DB	58
				DB	56
				DB	170
				DB	%00001001
				DB	%00001001
;/-------------------------------------------------------------------------------------------/
;15.raw
				DB	15

				DB	28
				DW	10000
				DB	15
				DW	10000
				DB	5
				DW	4244
				DB	DATA_BLOCKS_END
				DB	65
				DB	64
				DB	190
				DB	%00001001
				DB	%00001001
;/-------------------------------------------------------------------------------------------/
;16.raw
				DB	16

				DB	24
				DW	10000
				DB	22
				DW	10000
				DB	9
				DW	7840
				DB	DATA_BLOCKS_END
				DB	68
				DB	64
				DB	170
				DB	%00001000
				DB	%00001101
;/-------------------------------------------------------------------------------------------/
;17.raw
				DB	17

				DB	28
				DW	9973
				DB	DATA_BLOCKS_END
				DB	60
				DB	64
				DB	150
				DB	%00001000
				DB	%00001101
;/-------------------------------------------------------------------------------------------/
;18.raw
				DB	18

				DB	37
				DW	10000
				DB	21
				DW	10000
				DB	10
				DW	8204
				DB	DATA_BLOCKS_END
				DB	71
				DB	64
				DB	170
				DB	%00001000
				DB	%00001101
;/-------------------------------------------------------------------------------------------/
;19.raw
				DB	19

				DB	26
				DW	8320
				DB	DATA_BLOCKS_END
				DB	50
				DB	64
				DB	150
				DB	%00001000
				DB	%00001101
;/-------------------------------------------------------------------------------------------/
;20.raw
				DB	20

				DB	28
				DW	10000
				DB	20
				DW	10000
				DB	3
				DW	2588
				DB	DATA_BLOCKS_END
				DB	60
				DB	64
				DB	190
				DB	%00001000
				DB	%00001001
				DB	DATA_TABLE_END
