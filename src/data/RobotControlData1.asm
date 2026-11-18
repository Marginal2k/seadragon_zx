	display $, " ", /D, $, "                Размер=", /D, EndRobotControlData1 - $, " RobotControlData1.zx"

RobotControlData1
	incbin "demo/RobotControl1.bin"
	dw 0	;и вместо него вставляем терминатор

EndRobotControlData1
