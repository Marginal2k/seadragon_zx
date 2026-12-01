; NXP: ProTracker MOD player for the ZX Spectrum Next (DAC, zxnDMA, 31250 Hz).
; Constants shared by the host (nxpsetup.asm, your code), the music page
; overlay (nxpres.asm) and the player code (nxpcode.asm). See README.md.
;
; The music page is an 8K RAM page that the host keeps at MMU 1 (#2000-#3FFF)
; while music plays. It is a copy of the ROM's #2000-#3FFF with
;   #3400-#37FF  the DMA ring buffer (1K): the DMA reads it all the time
;   #3800-#3CFF  nxpres.asm: entry points, variables, its stack
; (#386E holds JP #02BF, as NextZXOS's ROM 3 has: its IM 1 routine calls it).
; Why MMU 1: while the mixer runs it maps its own pages at MMU 2-7, and the DMA
; must always see the ring.

; --- entry points in the music page (call them with the page at MMU 1) --------
NXP_SIG     EQU #3A01           ; "NX"
NXP_LOAD    EQU #3A03           ; A = module id: load it (TR-DOS), build its tables. CF: error
NXP_PLAY    EQU #3A06           ; play the loaded module from the start
NXP_STOP    EQU #3A09           ; stop (silence is mixed on)
NXP_VOL     EQU #3A0C           ; A = master volume 0-64
NXP_FRAME   EQU #3A0F           ; once a frame, interrupts off (from your interrupt handler)
NXP_PAUSE   EQU #3A12           ; the DMA stops (before the music page leaves MMU 1)
NXP_RESUME  EQU #3A15           ; the DMA goes on (after it is back)
; SeaDragon additions
NXP_SFX     EQU #3A18           ; A = sound effect 1-32 (SFX_TABLE), on its own mixer voice
NXP_POS     EQU #3A1B           ; A = song position: play the module from there
NXP_PAGE    EQU #3A1E           ; A = 128K page (bits 0-2): to #C000 with NEXTREG (not #7FFD)

; --- variables in the music page ---------------------------------------------
R_PC0       EQU #3901           ; pages of the player code (#C000-#FFFF while it runs)
R_PC1       EQU #3902
R_PFT       EQU #3903           ; finetune tables page (its top is the stack of the calls)
R_READY     EQU #3904           ; a module is loaded
R_IM        EQU #3905           ; the host's interrupt mode: 1 or 2 (restored after a call)
R_PAUSED    EQU #3906           ; NXP_PAUSE stopped the DMA
R_ARG2      EQU #3907           ; SeaDragon: the argument of NXP_SFX / NXP_POS

NXP_RES     EQU #3800           ; the overlay: #3800-#3CFF
NXP_RESLEN  EQU #0500

; --- the player code (16K, its own two pages, runs at #C000) ------------------
B_INIT      EQU #C000
B_UPLOAD    EQU #C003
B_CMD       EQU #C006
B_VOL       EQU #C009
B_FRAME     EQU #C00C
B_RESUME    EQU #C00F
B_PARAMS    EQU #C012           ; nxpsetup.asm fills these in before B_INIT:
B_HANDLE    EQU B_PARAMS+0      ;   handle of the .PAK file (kept open)
B_PRES      EQU B_PARAMS+1      ;   pages: the music page
B_PC0       EQU B_PARAMS+2      ;   code
B_PC1       EQU B_PARAMS+3
B_PFT       EQU B_PARAMS+4      ;   finetune tables
B_PPER      EQU B_PARAMS+5      ;   period table
B_PVOL0     EQU B_PARAMS+6      ;   volume tables
B_PVOL1     EQU B_PARAMS+7
B_PRUN      EQU B_PARAMS+8      ;   patterns, then samples (contiguous pages)
B_PBASE     EQU B_PARAMS+9      ;   SeaDragon: logical TR-DOS sector of unit 0 of the .PAK (2)

; --- SeaDragon: sound effects, filled in by the loader (in the code page at #E000)
SFX_TABLE   EQU #F600           ; 32 x 8: address (3, 21-bit), length (2), step (2), volume
SFX_PRIO    EQU #F5C0           ; 32 x 1: priority (a higher one may cut a playing effect)
SFX_SIL     EQU #F5BD           ; address (3) of a byte of silence (#80): where an effect ends
SFX_N       EQU 32

; --- the .PAK file (tools/mkpak.py): 256-byte units, everything 512-aligned ----
;   +0  "NX"
;   +2  version (1), 0
;   +4  overlay: unit (2), bytes (2)
;   +8  code: unit (2), 512-byte blocks (1)
;   +11 finetune tables: unit (2), blocks (1)
;   +14 period tables, 8 x 8K (by video timing): unit (2)
;   +16 pages for patterns and samples (the largest module)
;   +17 modules, 5 bytes each: id (1-255), unit (2), blocks, gain*256; 0 ends
H_RES       EQU 4
H_CODE      EQU 8
H_FT        EQU 11
H_PER       EQU 14
H_NRUN      EQU 16
H_MODS      EQU 17
NXP_PAGES   EQU 7               ; pages besides the run: music page, 2 code, ft, per, 2 vol
