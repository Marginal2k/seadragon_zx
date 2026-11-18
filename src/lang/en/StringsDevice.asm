	display $, " ", /D, $, "                Размер=", /D, EndStringsDevice - $, " StringsDevice.zx"


;‘ва®Є  ¤Ґў ©б  ¬г§лЄЁ
;„®«¦­л Ўлвм ўбҐ ў¬ҐбвҐ ­Ґа §¤Ґ«м­®
MusicDeviceString
		db 22
		MacroDWAddressScreen MAIN_MENU_WINDOW_Y + 2, MAIN_MENU_WINDOW_X + 8, 0
		db #00
DeviceString		
		db "OFF",#00
		db "BP ",#00
		db "AY ",#00
		db "GS ",#00
		db #00

SoundDeviceString
		db 22
		MacroDWAddressScreen MAIN_MENU_WINDOW_Y + 3, MAIN_MENU_WINDOW_X + 8, 0
		db #00
EndStringsDevice
