# TR-DOS boot. The boot stub (src/loader/DiskLayout.asm) is saved as the variables
# area, right after the program; VARS (23627) points at it, so the listing is one
# clean line. Saved with autostart.
# PEEK inside the VAL string must be a token (\xBE), not letters: VAL would take
# the letters for a variable name.
!autostart 10
!vars {BINHEX:boot_stub_trdos.C}
10 RANDOMIZE USR VAL "\xBE23627+256*\xBE23628"
