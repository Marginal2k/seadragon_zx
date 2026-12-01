; NXP: the part of the player that lives in the music page (#3800-#3CFF of the
; page at MMU 1; the rest of the page is a copy of the ROM). See nxp.inc.
;
; NXP_LOAD / PLAY / STOP / VOL save all registers (AF: see each), map the player
; code at #C000-#FFFF and the finetune page at #A000 (the top 256 bytes of it are
; the stack: TR-DOS is called from there), call the player and put the host's
; pages back. Interrupts are off during the call; when TR-DOS enables them, they
; go to an EI : RET in the finetune page (I = #BD, IM 2). After the call: I as
; it was, IM from R_IM, interrupts as they were.

        DEVICE ZXSPECTRUMNEXT
        INCLUDE "nxp.inc"

MM2     EQU #52
MM5     EQU #55
MM6     EQU #56
MM7     EQU #57
DMAPORT EQU #6B
SHIELD  EQU #BD                 ; I during a call: #BDFF in the finetune page -> EI : RET at #BDBD

        MACRO NREGA reg         ; NEXTREG reg,A
        DB #ED, #92, reg
        ENDM

        MACRO R_REST            ; the host's pages back (no stack used)
        LD A,(r_mm+0)
        NREGA #52
        LD A,(r_mm+1)
        NREGA #53
        LD A,(r_mm+2)
        NREGA #54
        LD A,(r_mm+3)
        NREGA #55
        LD A,(r_mm+4)
        NREGA #56
        LD A,(r_mm+5)
        NREGA #57
        ENDM

        ORG NXP_RES
        DS #386E-$,0            ; #3800-#38FE: the stack of NXP_FRAME, but
        JP #02BF                ; #386E: as in NextZXOS's ROM 3 (its IM 1 routine calls it)
        DS #3901-$,0
        ASSERT $ == R_PC0
        DB 0,0,0,0              ; R_PC0, R_PC1, R_PFT, R_READY
        DB 2                    ; R_IM
        DB 0                    ; R_PAUSED
        DB 0                    ; R_ARG2
r_sp:   DW 0
r_isp:  DW 0
r_bc:   DW 0
r_de:   DW 0
r_hl:   DW 0
r_arg:  DB 0
r_ent:  DB 0
r_mm:   DS 6                    ; MMU 2-7 of the host

; MMU 2-7 -> r_mm (A, BC, E, HL)
r_save: LD HL,r_mm
        LD A,MM2
.l:     LD BC,#243B
        OUT (C),A
        INC B
        IN E,(C)
        LD (HL),E
        INC HL
        INC A
        CP MM7+1
        JR NZ,.l
        RET

r_call: ; A = low byte of the entry at #C0xx, (r_arg) = its argument
        LD (r_ent),A
        LD A,I
        PUSH AF                 ; I, IFF2 (on the caller's stack)
        DI
        LD (r_bc),BC
        LD (r_de),DE
        LD (r_hl),HL
        CALL r_save
        LD (r_sp),SP
        LD A,(R_PFT)
        NREGA MM5
        LD A,(R_PC0)
        NREGA MM6
        LD A,(R_PC1)
        NREGA MM7
        LD SP,#C000             ; #BF00-#BFFF of the finetune page
        PUSH IX
        PUSH IY
        EXX
        PUSH BC
        PUSH DE
        PUSH HL
        EXX
        EX AF,AF'
        PUSH AF
        EX AF,AF'
        LD A,SHIELD
        LD I,A
        IM 2
        LD A,(r_ent)
        LD L,A
        LD H,#C0
        LD A,(r_arg)
        CALL .jp
        DI
        EX AF,AF'
        POP AF
        EX AF,AF'
        EXX
        POP HL
        POP DE
        POP BC
        EXX
        POP IY
        POP IX
        R_REST
        LD SP,(r_sp)
        LD BC,(r_bc)
        LD DE,(r_de)
        LD HL,(r_hl)
        POP AF
        PUSH AF
        LD I,A
        LD A,(R_IM)
        CP 1
        JR Z,.im1
        IM 2
        JR .im
.im1:   IM 1
.im:    POP AF
        RET PO
        EI
        RET
.jp:    JP (HL)
        ASSERT $ <= #3A01

        DS NXP_SIG-$,0
        DB "NX"
        JP r_load               ; NXP_LOAD
        JP r_play               ; NXP_PLAY
        JP r_stop               ; NXP_STOP
        JP r_vol                ; NXP_VOL
        JP r_frame              ; NXP_FRAME
        JP r_pause              ; NXP_PAUSE
        JP r_resume             ; NXP_RESUME
        JP r_sfx                ; NXP_SFX
        JP r_pos                ; NXP_POS
r_page: AND 7                   ; NXP_PAGE: 128K page -> MMU 6-7
        ADD A,A
        NREGA MM6
        INC A
        NREGA MM7
        RET

r_sfx:  PUSH AF
        LD (R_ARG2),A
        LD A,#39
        JR r_cmd
r_pos:  PUSH AF
        LD (R_ARG2),A
        LD A,#65
        JR r_cmd

r_load: LD (r_arg),A
        LD A,low B_UPLOAD
        CALL r_call
        LD A,(R_READY)          ; CF: not loaded
        CP 1
        RET
r_play: PUSH AF
        LD A,#31
        JR r_cmd
r_stop: PUSH AF
        LD A,#32
r_cmd:  LD (r_arg),A
        LD A,low B_CMD
        CALL r_call
        POP AF
        RET
r_vol:  PUSH AF
        LD (r_arg),A
        LD A,low B_VOL
        CALL r_call
        POP AF
        RET

r_pause:
        PUSH AF
        LD A,#83                ; DMA off
        OUT (DMAPORT),A
        LD (R_PAUSED),A         ; not 0
        POP AF
        RET
r_resume:                       ; the DMA on only if NXP_PAUSE stopped it: a #87 to a
        PUSH AF                 ; running DMA restarts its byte timing (a click)
        LD A,(R_PAUSED)
        OR A
        JR Z,.x
        XOR A
        LD (R_PAUSED),A
        LD A,(R_READY)
        OR A
        JR Z,.x
        ; SeaDragon: while paused, the system (TR-DOS runtime / NextZXOS) may have
        ; used the DMA for its own transfers: program it again (B_RESUME = mix_init)
        LD A,low B_RESUME
        CALL r_call
.x:     POP AF
        RET

;----------------------------------------------------------------------------
; NXP_FRAME: the next frame of sound, on the stack at #38FF. Interrupts off.
; All registers kept.
;----------------------------------------------------------------------------
r_frame:
        PUSH AF
        LD A,(R_READY)
        OR A
        JR Z,.out
        LD (r_isp),SP
        LD SP,#38FF
        PUSH BC
        PUSH DE
        PUSH HL
        PUSH IX
        PUSH IY
        EXX
        PUSH BC
        PUSH DE
        PUSH HL
        EXX
        EX AF,AF'
        PUSH AF
        EX AF,AF'
        CALL r_save
        LD A,(R_PC0)
        NREGA MM6
        LD A,(R_PC1)
        NREGA MM7
        CALL B_FRAME
        R_REST
        EX AF,AF'
        POP AF
        EX AF,AF'
        EXX
        POP HL
        POP DE
        POP BC
        EXX
        POP IY
        POP IX
        POP HL
        POP DE
        POP BC
        LD SP,(r_isp)
.out:   POP AF
        RET
        ASSERT $ <= #3D00
        DS #3D00-$,#FF          ; up to the font (as in the ROM)
        SAVEBIN "nxpres.bin",NXP_RES,NXP_RESLEN
