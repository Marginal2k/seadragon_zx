# Opus Discovery boot ("run", loaded by RUN or LOAD *"m";1;"run").
# The variables area holds a 15-byte stub (made by build.py) followed by the whole
# machine-code loader; VARS (23627) points at the stub, so the listing is one line.
# PEEK inside the VAL string must be a token (\xBE), not letters.
!autostart 10
!vars {BINHEX:boot_opus.C}
10 RANDOMIZE USR VAL "\xBE23627+256*\xBE23628"
