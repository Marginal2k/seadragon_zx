	display $, " ", /D, $, "                Размер=", /D, EndRobotControlData2 - $, " RobotControlData2.zx"


RobotControlData2
	incbin "demo/RobotControl2.bin"
	dw 0	;и вместо него вставляем терминатор
EndRobotControlData2
