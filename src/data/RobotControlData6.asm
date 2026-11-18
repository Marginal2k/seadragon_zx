	display $, " ", /D, $, "                Размер=", /D, EndRobotControlData6 - $, " RobotControlData6.zx"

RobotControlData6
	incbin "demo/RobotControl6.bin"
	dw 0	;и вместо него вставляем терминатор
EndRobotControlData6
