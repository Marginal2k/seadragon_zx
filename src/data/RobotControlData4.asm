	display $, " ", /D, $, "                Размер=", /D, EndRobotControlData4 - $, " RobotControlData4.zx"

RobotControlData4
	incbin "demo/RobotControl4.bin"
	dw 0	;и вместо него вставляем терминатор
EndRobotControlData4
