# Tape boot: load and start the machine-code loader (src/loader/Loader.asm)
!autostart 10
10 CLEAR VAL "{START_ORG-1}": LOAD "" CODE : RANDOMIZE USR VAL "{LOADER_ORG}"
