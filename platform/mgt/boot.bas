# MGT boot (the file "SeaDragon", loaded by LOAD d1"SeaDragon" or by the "auto" file).
# The variables area holds the 15-byte stub (made by build.py) followed by the whole
# machine-code loader; VARS (23627) points at the stub, so the listing is one line.
# PEEK inside the VAL string must be a token (\xBE), not letters.
!autostart 10
!vars {BINHEX:boot_mgt.C}
10 RANDOMIZE USR VAL "\xBE23627+256*\xBE23628"
