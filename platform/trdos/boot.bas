# TR-DOS boot: the REM line holds the boot stub (src/loader/DiskLayout.asm),
# line 20 starts it wherever the program is (PROG + 5). Saved with autostart.
!autostart 10
10 REM {BIN:boot_stub_trdos.C}
20 RANDOMIZE USR (PEEK VAL "23635"+VAL "256"*PEEK VAL "23636"+VAL "5")
