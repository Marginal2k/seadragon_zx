; NXP: the MOD player code (16K, runs at #C000-#FFFF in its own two pages; see
; nxp.inc). The ProTracker replayer and the MOD loader are NXMOD by KevB aka
; 9bitcolor and em00k (github.com/em00k/NXMod-src); the output is a mixer of our
; own (mixer.asm): four channels into one byte, 31250 Hz, sent to the SpecDrum DAC
; by the zxnDMA from the ring buffer at #3400, as in the ZX Spectrum Next MOD
; player by Mike Dailly (github.com/mikedailly/mod_player).
;
; Called through the music page (nxpres.asm):
;   B_UPLOAD  A = module id: the module is loaded from the .PAK file, its volume
;             tables are built
;   B_CMD     #31 play, #32 stop
;   B_VOL     A = master volume
;   B_FRAME   once a frame
        DEVICE ZXSPECTRUMNEXT
        INCLUDE "nxp.inc"
        INCLUDE "equates.inc"
        INCLUDE "hardware.inc"

; SeaDragon: no esxDOS - the .PAK lies in the TR-DOS monoblock and is read by
; sectors through #3D13 (vf_seek / vf_read below)


        ORG #C000
        JP b_init               ; B_INIT
        JP b_upload             ; B_UPLOAD
        JP b_cmd                ; B_CMD
        JP b_vol                ; B_VOL
        JP b_frame              ; B_FRAME
        JP b_resume             ; B_RESUME
        ASSERT $ == B_PARAMS
nxm_handle      DB 0
nxm_pres        DB 0
nxm_pc0         DB 0
nxm_pc1         DB 0
nxm_pft         DB 0
nxm_pper        DB 0
nxm_pvol0       DB 0
nxm_pvol1       DB 0
nxm_prun        DB 0
nxm_pbase       DW 0            ; SeaDragon: logical TR-DOS sector of unit 0 of the .PAK

nxm_playing     DB 0
sfx_on          DB 0            ; SeaDragon: the effect voice is playing
sfx_prio        DB 0
nxm_master      DB 64
nxm_gain        DB 0
nxm_base        DS 3            ; module position in the .PAK file (bytes)
gv_v            DB 0

; ---------------------------------------------------------------------------
; Read BC bytes at unit DE of the .PAK file to HL. CF on error.
nx_read:
        PUSH HL
        PUSH BC
        LD C,D
        LD D,E
        LD E,0
        LD B,E
        LD IX,0                 ; from the start
        CALL vf_seek
        POP BC
        POP IX
        JR vf_read

; ---------------------------------------------------------------------------
; SeaDragon: the .PAK as a "file" in the TR-DOS monoblock, with the calling
; convention of esxDOS F_SEEK / F_READ (the NXMOD loader is left as it is).
; Sectors are read with #3D13 (C=5): the ROM must be at MMU 0-1 and the TR-DOS
; system variables at #5C00 - MMU 2 is set to bank 5 for the call.
vf_pos          DS 3            ; position in the file
vf_csec         DW #FFFF        ; sector in vf_buf

; BC:DE = offset, IXL = mode: 0 from the start, 1 forward, 2 back. NC.
vf_seek:
        LD A,IXL
        OR A
        JR NZ,.rel
        LD (vf_pos),DE
        LD A,C
        LD (vf_pos+2),A
        OR A
        RET
.rel:   LD HL,(vf_pos)
        CP 2
        LD A,(vf_pos+2)
        JR Z,.back
        ADD HL,DE
        ADC A,C
        JR .set
.back:  OR A
        SBC HL,DE
        SBC A,C
.set:   LD (vf_pos),HL
        LD (vf_pos+2),A
        OR A
        RET

; IX = where to, BC = bytes. Out: BC = bytes read, NC.
vf_read:
        PUSH BC
        PUSH IX
        POP HL
.lp:    LD A,B
        OR C
        JP Z,.done
        LD A,(vf_pos)
        OR A
        JR NZ,.part
        OR B
        JR Z,.part
        ; whole sectors straight to the destination
        PUSH BC
        PUSH HL
        CALL vf_lsec            ; DE = sector of the position
        POP HL
        PUSH HL
        CALL vf_trd             ; B sectors to HL
        POP HL
        POP BC
        LD A,H
        ADD A,B
        LD H,A
        LD A,(vf_pos+1)
        ADD A,B
        LD (vf_pos+1),A
        JR NC,.nc
        LD A,(vf_pos+2)
        INC A
        LD (vf_pos+2),A
.nc:    LD B,0
        JR .lp
.part:  PUSH BC
        PUSH HL
        CALL vf_lsec
        LD HL,(vf_csec)
        OR A
        SBC HL,DE
        JR Z,.cached
        LD (vf_csec),DE
        LD HL,vf_buf
        LD B,1
        CALL vf_trd
.cached:
        POP DE                  ; destination
        POP BC                  ; bytes left
        LD A,(vf_pos)           ; k = min(256 - offset, left)
        NEG                     ; 256 - offset (0 = 256)
        PUSH BC
        LD C,A
        LD B,0
        OR A
        JR NZ,.k
        INC B
.k:     POP HL                  ; HL = left
        PUSH HL
        OR A
        SBC HL,BC
        JR NC,.kk
        POP BC                  ; left < k: k = left
        PUSH BC
.kk:    LD A,(vf_pos)
        LD L,A
        LD H,high vf_buf
        PUSH BC                 ; k
        LDIR                    ; DE += k
        POP BC
        LD HL,(vf_pos)          ; position += k
        ADD HL,BC
        LD (vf_pos),HL
        JR NC,.nc2
        LD A,(vf_pos+2)
        INC A
        LD (vf_pos+2),A
.nc2:   POP HL                  ; left -= k
        OR A
        SBC HL,BC
        LD B,H
        LD C,L
        EX DE,HL                ; HL = destination
        JP .lp
.done:  POP BC
        OR A
        RET

; DE = logical TR-DOS sector of the position
vf_lsec:
        LD DE,(vf_pos+1)
        LD HL,(nxm_pbase)
        ADD HL,DE
        EX DE,HL
        RET

; B sectors from logical sector DE to HL: #3D13 C=5 with IY = #5C3A, bank 5 at MMU 2
vf_trd:
        PUSH IY
        LD A,#52
        LD (vf_mm),A
        PUSH BC
        LD BC,#243B
        OUT (C),A
        INC B
        IN A,(C)
        POP BC
        LD (vf_mm),A
        NEXTREG MM2,10
        LD A,E                  ; DE -> track D, sector E
        AND 15
        PUSH AF
        SRL D
        RR E
        SRL D
        RR E
        SRL D
        RR E
        SRL D
        RR E
        LD D,E
        POP AF
        LD E,A
        LD C,5
        LD IY,#5C3A
        CALL #3D13
        DI                      ; TR-DOS may enable them
        LD A,(vf_mm)
        NEXTREG MM2,A
        POP IY
        RET
vf_mm   DB 0

; ---------------------------------------------------------------------------
; Once, from nxpsetup.asm (the ROM at MMU 1, MMU 4 free, interrupts off).
b_init:
        LD A,(nxm_pft)          ; page numbers into the replayer
        LD (pfx_fi1+3),A
        LD (pfx_fi2+3),A
        LD (pfx_fi3+3),A
        LD (pfx_fi4+3),A
        LD (pfx_fi5+3),A
        LD A,(nxm_pper)
        LD (pfx_pe1+3),A
        LD (pfx_pe2+3),A
        LD DE,0                 ; the header
        LD HL,nxm_hdr
        LD BC,512
        CALL nx_read
        RET C
        LD A,(nxm_pft)          ; finetune tables
        NEXTREG MM4,A
        LD DE,(nxm_hdr+H_FT)
        LD A,(nxm_hdr+H_FT+2)
        ADD A,A
        LD B,A
        LD C,0
        LD HL,#8000
        CALL nx_read
        RET C
        LD HL,#9DBD             ; the interrupt shield (nxpres.asm): #BDFF/#BE00 -> #BDBD
        LD (HL),#FB             ; EI
        INC HL
        LD (HL),#C9             ; RET
        LD A,#BD
        LD (#9DFF),A
        LD (#9E00),A
        LD A,(nxm_pper)         ; period table of the video timing
        NEXTREG MM4,A
        LD BC,#243B
        LD A,#11
        OUT (C),A
        INC B
        IN A,(C)
        AND 7
        ADD A,A                 ; * 32 units
        ADD A,A
        ADD A,A
        ADD A,A
        ADD A,A
        LD HL,(nxm_hdr+H_PER)
        ADD HL,A
        EX DE,HL
        LD HL,#8000
        LD BC,#2000
        CALL nx_read
        RET C
        LD BC,#243B             ; DACs on
        LD A,#08
        OUT (C),A
        INC B
        IN A,(C)
        OR %00001000
        OUT (C),A
        XOR A
        LD (R_READY),A
        LD (nxm_playing),A
        RET

; ---------------------------------------------------------------------------
; A = module id: load it, build its volume tables (the music page at MMU 1)
b_upload:
        LD C,A
        XOR A
        LD (nxm_playing),A
        LD (mod_enable),A
        LD (DMACON),A
        LD (R_READY),A
        LD A,#83                ; DMA off while loading
        OUT (DMAPORT),A
        LD HL,nxm_hdr+H_MODS
.f:     LD A,(HL)
        OR A
        RET Z                   ; not there: no music
        CP C
        JR Z,.got
        LD DE,5
        ADD HL,DE
        JR .f
.got:   INC HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        INC HL
        LD A,(HL)
        LD (nxm_gain),A
        XOR A
        LD (nxm_base+0),A
        LD (nxm_base+1),DE
        LD A,(nxm_prun)
        LD (mod_bank),A
        LD (pfx_pat+1),A
        NEXTREG MM1,255         ; TR-DOS (#3D13) needs the ROM at MMU 1 (this code is at #C000)
        CALL mod_load
        PUSH AF
        LD A,(nxm_pres)
        NEXTREG MM1,A
        POP AF
        CP 1
        RET NZ
        CALL genvol
        LD A,64
        LD (nxm_master),A
        LD A,1
        LD (R_READY),A
        JP mix_init

; ---------------------------------------------------------------------------
; A = #31 play (from the start), #32 stop,
; SeaDragon: #39 sound effect (R_ARG2), #65 play from song position (R_ARG2)
b_cmd:  CP #39
        JP Z,b_sfx
        LD C,0                  ; song position: 0 for #31
        CP #65
        JR NZ,.np
        LD A,(R_ARG2)
        LD C,A
        JR .pl
.np:    CP #32
        JR Z,.stop
        CP #31
        RET NZ
.pl:    LD A,(R_READY)
        OR A
        RET Z
        LD A,C
        PUSH AF
        XOR A
        LD (nxm_playing),A
        CALL mod_init
        POP AF                  ; song position
        OR A
        LD B,0
        CALL NZ,mod_set_song_position
        LD HL,4095
        LD (AUD0PER),HL         ; as NXMOD's own start (TEST.ASM)
        LD (AUD1PER),HL
        LD (AUD2PER),HL
        LD (AUD3PER),HL
        LD A,64
        LD (AUD0VOL),A
        LD (AUD1VOL),A
        LD (AUD2VOL),A
        LD (AUD3VOL),A
        LD HL,AUD0PER
        XOR A
        CALL mod_trigger_period
        LD HL,AUD1PER
        XOR A
        CALL mod_trigger_period
        LD HL,AUD2PER
        XOR A
        CALL mod_trigger_period
        LD HL,AUD3PER
        XOR A
        CALL mod_trigger_period
        LD A,AUD0EN+AUD1EN+AUD2EN+AUD3EN
        LD (DMACON),A
        LD A,1
        LD (mod_enable),A
        LD (nxm_playing),A
        RET
.stop:  XOR A
        LD (nxm_playing),A
        LD (mod_enable),A
        LD (DMACON),A
        RET

; SeaDragon: sound effect (R_ARG2) on the effect voice; one at a time, a new
; one cuts a playing one of the same or lower priority
b_sfx:  LD A,(R_ARG2)
        DEC A
        CP SFX_N
        RET NC
        LD C,A
        LD B,0
        LD HL,SFX_PRIO
        ADD HL,BC
        LD A,(sfx_on)
        OR A
        LD A,(HL)
        JR Z,.go
        LD HL,sfx_prio
        CP (HL)
        RET C                   ; lower than the playing one
.go:    LD (sfx_prio),A
        LD H,B
        LD L,C
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        LD BC,SFX_TABLE
        ADD HL,BC               ; HL = entry
        LD IX,mod_sfxchan
        LD A,(HL)
        LD (IX+n_AUDXLCL),A
        INC HL
        LD A,(HL)
        LD (IX+n_AUDXLCL+1),A
        INC HL
        LD A,(HL)
        LD (IX+n_AUDXLCH),A
        INC HL
        LD A,(HL)
        LD (IX+n_AUDXLEN),A
        INC HL
        LD A,(HL)
        LD (IX+n_AUDXLEN+1),A
        INC HL
        LD A,(HL)
        LD (IX+n_AUDXRES),A
        INC HL
        LD A,(HL)
        LD (IX+n_AUDXRES+1),A
        INC HL
        LD A,(HL)
        LD (IX+n_AUDXVOL),A
        XOR A
        LD (IX+n_AUDXCNT),A
        LD (IX+n_AUDXCNT+1),A
        LD (IX+n_AUDXLOP),A     ; no loop: the voice stops at the end
        LD (IX+n_AUDXLOP+1),A
        LD HL,(SFX_SIL)
        LD (IX+n_AUDXLPL),L
        LD (IX+n_AUDXLPL+1),H
        LD A,(SFX_SIL+2)
        LD (IX+n_AUDXLPH),A
        LD A,1
        LD (sfx_on),A
        RET

; A = volume 0-#40
b_vol:  CP 65
        JR C,.v
        LD A,64
.v:     LD (nxm_master),A
        RET

; once a frame, from the interrupt handler
b_frame:
        LD A,(R_READY)
        OR A
        RET Z
        JP mix_frame

; start the DMA again from silence
b_resume:
        LD A,(R_READY)
        OR A
        RET Z
        JP mix_init

; ---------------------------------------------------------------------------
; Volume tables (64 x 256, signed): (s - 128) * v * gain / 64, gain = nxm_gain/256,
; rounded. MMU 2-3 = the two pages.
genvol: LD A,(nxm_pvol0)
        NEXTREG MM2,A
        LD A,(nxm_pvol1)
        NEXTREG MM3,A
        LD HL,#4000
        XOR A
.v:     LD (gv_v),A
        LD E,A
        LD A,(nxm_gain)
        LD D,A
        MUL D,E                 ; DE = k = v * gain
        PUSH DE
        EXX
        POP DE                  ; DE' = k
        LD H,D
        LD L,E
        LD C,0
        LD B,7
.s:     ADD HL,HL               ; C:H:L = k * 128
        RL C
        DJNZ .s
        XOR A                   ; x = 8192 - 128 * k
        SUB L
        LD L,A
        LD A,0
        SBC A,H
        LD H,A
        LD A,0
        SBC A,C
        LD C,A
        LD A,H
        ADD A,#20
        LD H,A
        LD A,C
        ADC A,0
        LD C,A
        EXX
        LD B,0                  ; 256 samples
.e:     EXX
        LD A,H                  ; x >> 14
        RLCA
        RLCA
        AND 3
        LD B,A
        LD A,C
        ADD A,A
        ADD A,A
        OR B
        ADD HL,DE               ; x += k
        JR NC,.nc
        INC C
.nc:    EXX
        LD (HL),A
        INC HL
        DJNZ .e
        LD A,(gv_v)
        INC A
        CP 64
        JR NZ,.v
        RET

nxm_hdr DS 512

; ---------------------------------------------------------------------------
        INCLUDE "loader.asm"
        INCLUDE "mixer.asm"
code_c000_end:
        ASSERT code_c000_end <= #E000
        ORG #E000
        INCLUDE "player.asm"
DMACON  DB 0                    ; channels on (AUDxEN bits), as in NXMOD's PAULA.ASM
        DB 0
code_e000_end:
        ASSERT code_e000_end <= SFX_SIL
vf_buf   EQU #F700              ; 256 bytes, the sector cache of vf_read
file_buf EQU #F800              ; 256 bytes, the loader's buffer
        INCLUDE "player.inc"    ; channel structures at #F900
        ASSERT $ <= #FF00
        SAVEBIN "nxpcode.bin",#C000,#4000
