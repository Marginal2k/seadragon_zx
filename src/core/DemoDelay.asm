	display $, " ", /D, $, "                Размер=", /D, EndDemoDelay - $, " DemoDelay.zx"
DemoDelay
	db DEMO_ANY_KEY_WAITING_LEVEL1
	db DEMO_ANY_KEY_WAITING_LEVEL2
	db DEMO_ANY_KEY_WAITING_LEVEL3
	db DEMO_ANY_KEY_WAITING_LEVEL4

	if high ($ - 1) != high DemoDelay
		assert 0
		display "Константы задержек для Demo не в одном сегменте"
	endif
EndDemoDelay
