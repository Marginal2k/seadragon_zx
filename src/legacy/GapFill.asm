; Contents of unused gaps (ALIGN / ORG holes) in seadrag8.C.
; sjasmplus 1.07 did not clear memory, so these holes in the original release
; contain leftovers of data assembled earlier (GS samples, DOS image).
; The bytes are never executed or read by the game; they are kept only so that
; the build reproduces the 2010 release byte-for-byte.
; Build with --define NO_GAP_FILL (build.py --no-gap-fill) to leave them zeroed.

	ORG #63F7	; 9 bytes
	db #31,#3E,#B0,#FF,#00,#00,#00,#00,#41
	ORG #6401	; 63 bytes
	db #4C,#34,#38,#FF,#31,#32,#38,#46,#61,#73,#74,#53,#6C,#6F,#77,#40
	db #2D,#53,#43,#52,#45,#45,#4E,#43,#CD,#D9,#65,#DD,#21,#A5,#62,#CD
	db #71,#69,#DD,#21,#76,#61,#C3,#35,#6B,#3E,#17,#CD,#F1,#6D,#21,#00
	db #C0,#18,#03,#21,#00,#A5,#22,#50,#64,#CD,#21,#6E,#CD,#33,#69
	ORG #66F8	; 8 bytes
	db #07,#CE,#13,#FF,#E3,#E2,#06,#FC
	ORG #79C7	; 1 bytes
	db #FB
	ORG #93AF	; 81 bytes
	db #5B,#FC,#5C,#F2,#CA,#34,#64,#38,#85,#9B,#FF,#3F,#6C,#ED,#C5,#3E
	db #3E,#8F,#DD,#EA,#0A,#E3,#C0,#FE,#34,#E3,#D1,#4D,#00,#DB,#F3,#6A
	db #CF,#D7,#D2,#4A,#3F,#D1,#83,#BD,#3C,#EE,#88,#99,#E5,#FE,#23,#46
	db #AC,#F6,#E5,#E0,#CB,#CF,#14,#9A,#FC,#B9,#7E,#9C,#1A,#BC,#71,#3C
	db #C6,#22,#BD,#F1,#79,#47,#11,#E3,#C1,#E4,#E9,#9D,#78,#EB,#07,#69
	db #5C
	ORG #94FA	; 6 bytes
	db #F3,#BF,#51,#9B,#DA,#99
	ORG #95EA	; 22 bytes
	db #CC,#53,#E8,#5E,#3C,#E6,#BB,#D8,#B3,#DF,#8D,#D4,#4D,#B3,#CC,#D1
	db #FD,#A3,#A9,#C2,#73,#8A
	ORG #967E	; 2 bytes
	db #DB,#B6
	ORG #96F8	; 8 bytes
	db #51,#61,#A4,#1E,#EC,#E0,#2F,#EA
	ORG #977A	; 6 bytes
	db #E9,#D2,#79,#10,#F7,#A3
	ORG #97FF	; 1 bytes
	db #FB
	ORG #987F	; 1 bytes
	db #5F
	ORG #997F	; 1 bytes
	db #A3
	ORG #99FA	; 6 bytes
	db #68,#B4,#CE,#FD,#3E,#DF
	ORG #9A7B	; 5 bytes
	db #ED,#71,#16,#1A,#A2
	ORG #9AFE	; 2 bytes
	db #10,#70
	ORG #9B7E	; 2 bytes
	db #3C,#A4
	ORG #9BAC	; 84 bytes
	db #3E,#70,#AD,#38,#3C,#FC,#5A,#98,#E5,#C0,#C0,#06,#9F,#17,#C0,#97
	db #1F,#DA,#42,#E9,#EF,#1F,#F3,#F6,#29,#87,#9F,#9F,#B7,#D7,#94,#1C
	db #BF,#3D,#71,#76,#1E,#CA,#D7,#71,#E8,#C7,#A2,#F0,#2F,#A3,#88,#60
	db #4B,#B5,#0A,#C3,#8C,#43,#94,#C8,#FF,#7F,#FB,#AD,#8C,#B6,#B3,#5F
	db #48,#FD,#36,#ED,#97,#FC,#01,#AD,#1F,#65,#77,#18,#AE,#EA,#04,#23
	db #5B,#BA,#CE,#20
	ORG #B32C	; 84 bytes
	db #FA,#12,#FF,#F5,#03,#36,#F4,#BE,#EB,#24,#35,#FF,#1B,#EA,#C0,#CF
	db #05,#26,#3C,#20,#FF,#DF,#E1,#14,#09,#D2,#D7,#10,#1F,#85,#01,#FD
	db #FF,#D9,#02,#35,#17,#EF,#05,#F5,#C0,#FF,#DC,#1E,#50,#34,#DA,#B9
	db #E9,#28,#FF,#36,#12,#E4,#CA,#D3,#0A,#39,#33,#FF,#09,#DC,#C8,#D9
	db #22,#38,#17,#F6,#FF,#BC,#D3,#2F,#32,#F0,#F4,#13,#00,#FF,#E5,#11
	db #22,#E3,#D6,#17
	ORG #BDB5	; 8 bytes
	db #F0,#FF,#E7,#0B,#0D,#FC,#F7,#EA
	ORG #BDFD	; 3 bytes
	db #F1,#E0,#05
	ORG #BFFB	; 5 bytes
	db #05,#1B,#13,#F7,#F3
	ORG #C099	; 103 bytes
	db #09,#F4,#FA,#E0,#12,#06,#EA,#7E,#01,#14,#0E,#FE,#F8,#04,#B9,#EB
	db #16,#FF,#19,#EB,#F0,#1A,#13,#EA,#EF,#11,#FC,#06,#F9,#02,#0F,#03
	db #E8,#0F,#0D,#10,#F2,#ED,#03,#0C,#F7,#E0,#F4,#0A,#17,#4C,#E4,#02
	db #14,#E0,#7D,#00,#13,#F1,#E4,#F7,#17,#3F,#EE,#FC,#09,#FF,#ED,#F9
	db #FF,#1E,#1A,#E2,#D0,#03,#2A,#20,#FA,#AF,#F3,#E1,#3F,#FD,#1C,#F8
	db #E4,#E3,#0F,#27,#38,#E7,#06,#73,#00,#18,#ED,#FF,#F8,#16,#18,#F2
	db #EB,#05,#04,#FD,#FF,#11,#19
	ORG #C148	; 184 bytes
	db #14,#16,#FC,#05,#F5,#FE,#0F,#09,#ED,#30,#31,#10,#EE,#F0,#08,#02
	db #7F,#FB,#03,#07,#04,#FE,#F4,#98,#05,#3F,#F8,#02,#62,#01,#02,#60
	db #08,#00,#85,#EA,#3C,#62,#0B,#09,#08,#7C,#FB,#F1,#69,#01,#34,#95
	db #0B,#76,#4F,#76,#11,#05,#F9,#E6,#89,#E8,#17,#FF,#1C,#02,#E0,#E3
	db #0E,#28,#0F,#EE,#C9,#EF,#FD,#0E,#6B,#3F,#EC,#F4,#F1,#EF,#08,#1C
	db #F1,#FC,#F5,#07,#03,#20,#05,#52,#04,#51,#FE,#18,#BF,#E9,#FA,#16
	db #0B,#EE,#D7,#05,#1D,#3D,#93,#07,#F2,#D6,#E3,#74,#DD,#7F,#FC,#E5
	db #FD,#17,#CF,#13,#09,#32,#EA,#E8,#F9,#85,#0D,#FD,#E1,#EB,#F0,#07
	db #71,#03,#FB,#F8,#A7,#04,#E5,#09,#EA,#FF,#E9,#F7,#0F,#1C,#10,#F1
	db #DE,#F5,#13,#08,#F9,#C8,#02,#0A,#C5,#70,#0F,#3C,#F8,#FD,#05,#0E
	db #6F,#F3,#F0,#03,#0B,#30,#6A,#EE,#44,#FD,#0E,#0A,#02,#FF,#FE,#FD
	db #6B,#68,#F7,#0E,#FE,#03,#ED,#FC
	ORG #C258	; 8 bytes
	db #FD,#FE,#14,#39,#05,#83,#90,#F8
	ORG #E7CE	; 2 bytes
	db #00,#00
