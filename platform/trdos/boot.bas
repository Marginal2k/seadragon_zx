# TR-DOS boot: load and start the machine-code loader (src/loader/Loader.asm)
10 CLEAR VAL "{START_ORG-1}": RANDOMIZE USR VAL "15619": REM : LOAD "SEADRAG" CODE
20 RANDOMIZE USR VAL "{LOADER_ORG}"
