	display $, " ", /D, $, "                Размер=", /D, EndRobotControlData3 - $, " RobotControlData3.zx"

RobotControlData3
	incbin "demo/RobotControl3.bin"
	dw 0	;и вместо него вставляем терминатор
EndRobotControlData3
