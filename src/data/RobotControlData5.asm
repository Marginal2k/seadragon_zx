	display $, " ", /D, $, "                Размер=", /D, EndRobotControlData5 - $, " RobotControlData5.zx"

RobotControlData5
	incbin "demo/RobotControl5.bin"
	dw 0	;и вместо него вставляем терминатор
EndRobotControlData5
