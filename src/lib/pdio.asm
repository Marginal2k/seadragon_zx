; ---------------------------------------------------------------------------
; pdio.asm - direct WD1772 driver for the +D and the DISCiPLE (no DOS, no ROM)
;
; The FDC ports answer whether the interface memory is paged in or not, so
; this code runs from main RAM (or from the interface RAM) and needs neither
; the DOS nor any ROM: it keeps working after a game has thrown G+DOS out,
; with any ROM paged (128K) and with IY in use.
;
; Configuration (DEFINE before the INCLUDE):
;   PD_IF    0 = interface chosen at run time (pd_detect / pd_setif),
;            1 = +D only, 2 = DISCiPLE only (no patch tables)
;   PD_WRITE 1 = writing (pd_wsec, pd_save)
;   PD_FILES 1 = catalogue and files (pd_find, pd_open, pd_load, pd_save)
;   PD_BUF   address of a 512-byte buffer (catalogue, pd_save)
;   PD_SBUF  the sector buffer every read goes through (default PD_BUF); with
;            PD_FAST it must be uncontended memory too
;   PD_FAST  (DEFINE) where to copy the byte loops (~60 bytes, uncontended:
;            >= #8000) when the driver itself lives in #4000-#7FFF; pd_init
;            (called by pd_detect) copies them
;   PD_RETRY retries per sector (8), PD_RATE step rate (WD1772: 0 = 6 ms,
;            1 = 12 ms (default, as G+DOS: some drives - and emulators that
;            model the mechanics - miss steps at 6-8 ms), 2 = 2 ms, 3 = 3 ms)
;
; Disk addresses as G+DOS has them: D = track (0..79, +128 = side 1),
; E = sector (1..10). Files are chains: every 512-byte sector carries 510
; data bytes, then the next track and sector (0,0 = the last sector).
;
; Every routine: NC = ok; CY = error, A = FDC status (bit 4 not found / seek,
; 3 CRC, 2 lost data, 6 write protected), #FF = timeout (no disc / drive),
; #FE = file not found, #FD = end of file / file too short.
; Interrupts are off during a transfer; the IFF found is restored.
; ---------------------------------------------------------------------------

        IFNDEF PD_IF
        DEFINE PD_IF 0
        ENDIF
        IFNDEF PD_WRITE
        DEFINE PD_WRITE 1
        ENDIF
        IFNDEF PD_FILES
        DEFINE PD_FILES 1
        ENDIF
        IFNDEF PD_SBUF
        DEFINE PD_SBUF PD_BUF           ; the sector buffer: uncontended memory
        ENDIF
        IFNDEF PD_RETRY
        DEFINE PD_RETRY 8
        ENDIF
        IFNDEF PD_RATE
        DEFINE PD_RATE 1
        ENDIF

        IF PD_IF == 2
P_ST    EQU #1B                         ; DISCiPLE
P_TR    EQU #5B
P_SE    EQU #9B
P_DA    EQU #DB
P_CT    EQU #1F
        ELSE
P_ST    EQU #E3                         ; +D (and the default of PD_IF 0)
P_TR    EQU #EB
P_SE    EQU #F3
P_DA    EQU #FB
P_CT    EQU #EF
        ENDIF

; ---------------------------------------------------------------- variables
pd_drive:  db 1                         ; drive 1 or 2 for every call
pd_pos:    db 1, 4                      ; stream position: sector, track (LD DE,(pd_pos))
pd_ofs:    dw 0                         ; stream: offset in that sector (0..509)
pd_lraw:   db 0, 0                      ; link of the last sector read: track, sector
pd_head:   db #FF, #FF                  ; head cylinder per drive, #FF = unknown
pd_last:   db 0                         ; drive selected last
        IF PD_IF == 2
pd_ctl:    db #10, #01, #00, #02        ; control port: base, drive 1, drive 2, side
        ELSE
pd_ctl:    db #00, #01, #02, #80
        ENDIF
pd_c1:     dw 0                         ; pd_sect: bytes to skip
pd_c2:     dw 512                       ; pd_sect: bytes to store
pd_sec:    dw 0
pd_dst:    dw 0
pd_try:    db 0
pd_iff:    db 0
pd_stat:   db 0

        IF PD_IF == 0
; ---------------------------------------------------------------------------
; pd_setif  A = 0 +D, 1 DISCiPLE: port numbers and control-port bits
pd_setif:
        push af
        push hl
        push de
        push bc
        ld hl,pd_tab_d
        or a
        jr z,.p
        ld hl,pd_tab_s
.p      ld de,pd_ctl
        ld bc,4
        ldir                            ; base, drive 1, drive 2, side bits
        ld de,pd_patch
.n      ld a,(de)                       ; patch list: address, port index
        ld c,a
        inc de
        ld a,(de)
        ld b,a
        inc de
        or c
        jr z,.x
        ld a,(de)
        inc de
        push hl
        add a,l
        ld l,a
        jr nc,.q
        inc h
.q      ld a,(hl)
        ld (bc),a
        pop hl
        jr .n
.x      ld a,#FF
        ld (pd_head),a
        ld (pd_head+1),a
        pop bc
        pop de
        pop hl
        pop af
        or a
        ret
;              base drv1 drv2 side  ST   DA   TR   SE   CT
pd_tab_d:  db #00, #01, #02, #80, #E3, #FB, #EB, #F3, #EF
pd_tab_s:  db #10, #01, #00, #02, #1B, #DB, #5B, #9B, #1F
pd_patch:  dw pd_cmd.x_st1+1 : db 0
           dw pd_wait.x_st2+1 : db 0
           dw pd_wait.x_st3+1 : db 0
           dw pd_sect.x_st4+1 : db 0
           dw pd_rxd.x_st15+1 : db 0
           dw pd_rxd.x_st16+1 : db 0
           dw pd_rxd.x_da7+1 : db 1
           dw pd_rxd.x_da8+1 : db 1
        IF PD_WRITE
           dw pd_wsec.x_st7+1 : db 0
           dw pd_tx.x_st8+1 : db 0
           dw pd_tx.x_st13+1 : db 0
           dw pd_tx.x_st14+1 : db 0
           dw pd_tx.x_da5+1 : db 1
           dw pd_wsec.x_se2+1 : db 3
        ENDIF
           dw pd_seek.x_da1+1 : db 1
           dw pd_seek.x_tr1+1 : db 2
           dw pd_sect.x_se1+1 : db 3
           dw pd_seek.x_ct1+1 : db 4
           dw 0
pd_tab_ofs = 4                          ; port bytes follow the 4 control bytes
        ENDIF

; ---------------------------------------------------------------------------
; pd_detect -> A = 0 +D, 1 DISCiPLE (pd_setif done), CY = no interface found.
; Writes two patterns to an FDC sector register and reads them back (the
; register is restored). Only with PD_IF 0.
        IF PD_IF == 0
pd_detect:
        call pd_init                    ; (the patch table points into the copy)
        ld c,#F3
        call .try
        ld a,0
        jp z,pd_setif
        ld c,#9B
        call .try
        ld a,1
        jp z,pd_setif
        scf
        ret
.try    in e,(c)                        ; Z = this FDC's sector register holds data
        ld a,#A5                        ; (the WD1772 commits a register write a few
        out (c),a                       ; microseconds later: wait before reading back)
        call .dl
        in a,(c)
        cp #A5
        jr nz,.no
        cpl
        out (c),a
        call .dl
        in a,(c)
        cp #5A
.no     out (c),e
        ret
.dl     push bc
        ld b,8                          ; ~30 us
        djnz $
        pop bc
        ret
        ENDIF

; ---------------------------------------------------------------------------
; pd_seek   D = track (+128 side 1): select the drive and side, move the head.
; Preserves BC, DE, HL.
pd_seek:
        push hl
        push bc
        ld a,(pd_drive)
        cp 2
        ld a,(pd_ctl+1)
        jr nz,.d1
        ld a,(pd_ctl+2)
.d1     ld hl,pd_ctl
        or (hl)
        bit 7,d
        jr z,.s0
        ld hl,pd_ctl+3
        or (hl)
.s0
.x_ct1:  out (P_CT),a
        ld a,(pd_drive)
        ld hl,pd_last
        cp (hl)
        ld (hl),a
        jr z,.same
        ld bc,9000                      ; a new drive: ~100 ms to settle
.dl     dec bc
        ld a,b
        or c
        jr nz,.dl
.same   call pd_hptr
        ld a,(hl)
        inc a
        jr nz,.known
        ld a,%00000000+PD_RATE          ; restore
        call pd_cmd
        jr c,.ret
        ld (hl),0
.known  ld a,(hl)
.x_tr1:  out (P_TR),a                    ; track register = where this drive's head is
        ld a,d
        and #7F
        cp (hl)
        jr z,.ret                       ; NC
.x_da1:  out (P_DA),a
        ld (hl),a
        ld a,%00010100+PD_RATE          ; seek, verify
        call pd_cmd
        jr nc,.ret
        ld (hl),#FF
.ret    pop bc
        pop hl
        ret

pd_hptr:                                ; HL -> pd_head of the current drive
        ld hl,pd_head
        ld a,(pd_drive)
        cp 2
        ret nz
        inc hl
        ret

; pd_cmd    A = type I command; waits for the end. NC / CY + A = status
pd_cmd:
.x_st1:  out (P_ST),a
        push bc
        ld b,24
        djnz $
        pop bc
        call pd_wait
        ret c
        and %00011000                   ; seek error, CRC
        ret z
        scf
        ret

; pd_wait   until BUSY drops (~2 s timeout) -> A = status; CY + A=#FF timeout
pd_wait:
        push bc
        push de
        ld e,4
        ld bc,0
.w
.x_st2:  in a,(P_ST)
        rrca
        jr nc,.ok
        dec bc
        ld a,b
        or c
        jr nz,.w
        dec e
        jr nz,.w
        ld a,#D0                        ; force interrupt
.x_st3:  out (P_ST),a
        ld a,#FF
        scf
        jr .x
.ok     rlca                            ; NC
.x      pop de
        pop bc
        ret

pd_di:  ld a,i                          ; P/V = IFF2
        di
        ld a,0
        jp po,.o
        inc a
.o      ld (pd_iff),a
        ret
pd_ei:  push af
        ld a,(pd_iff)
        or a
        jr z,.o
        ei
.o      pop af
        ret

; ---------------------------------------------------------------------------
; pd_sect   read one sector: D = track, E = sector, HL = address;
;           of its bytes, skip (pd_c1) and store (pd_c2) at HL;
;           pd_c1 + pd_c2 <= 510, or pd_c1 = 0, pd_c2 = 512 (the whole sector).
;           The link (bytes 510, 511) goes to pd_lraw.
; The whole sector is read into the sector buffer PD_SBUF (uncontended
; memory, see pd_rxd) and the bytes are copied from there.
; Out: NC, HL past the stored bytes.
pd_sect:
        ld (pd_sec),de
        ld (pd_dst),hl
        call pd_di                      ; DI for seek + transfer: the DISCiPLE's
        ld a,PD_RETRY                   ; KEY-SCAN rewrites port #1F every frame
        ld (pd_try),a
.again  ld de,(pd_sec)
        call pd_seek
        jr c,.bad
        ld a,e
.x_se1:  out (P_SE),a
        ld a,#80                        ; read sector
.x_st4:  out (P_ST),a
        ld b,20                         ; ~70 us before reading the status: the
        djnz $                          ; WD1772 raises BUSY a moment after the
                                        ; command (G+DOS waits the same, LD_COM_REG)
        ld hl,(pd_c1)                   ; a whole data sector (skip 0, store 510):
        ld a,h                          ; straight to its place, as G+DOS does, so
        or l                            ; that the next sector is still caught on
        jr nz,.buf                      ; this revolution
        ld hl,(pd_c2)
        ld de,-510
        add hl,de
        ld a,h
        or l
        jr nz,.buf
        ld hl,(pd_dst)
        call pd_rxd
        jr c,.rxe
        call pd_wait
        jr c,.bad
        and %00011100
        jr nz,.bad
        ld hl,(pd_dst)
        ld de,510
        add hl,de
        or a
        jp pd_ei
.buf    ld hl,PD_SBUF
        call pd_rxd
.rxe    jr nc,.fin
        inc a
        jr z,.tmo                       ; no disc: timeout
        call pd_wait                    ; ended early: sector not found ...
        jr .bad
.tmo    dec a
        jr .bad
.fin    call pd_wait
        jr c,.bad
        and %00011100                   ; not found, CRC, lost data
        jr nz,.bad
        ld hl,(pd_lraw)                 ; the link also into the buffer (a whole
        ld (PD_SBUF + 510),hl           ; sector is copied with it)
        ld hl,PD_SBUF
        ld de,(pd_c1)
        add hl,de
        ld de,(pd_dst)
        ld bc,(pd_c2)
        ld a,b
        or c
        jr z,.nc
        ldir
.nc     ex de,hl                        ; HL past the stored bytes
        or a
        jp pd_ei                        ; NC; interrupts as they were
.bad    ld (pd_stat),a
        call pd_hptr
        ld (hl),#FF                     ; restore before the next try
        ld a,(pd_stat)
        inc a
        jr z,.out                       ; #FF timeout (no disc / drive): no retries
        ld hl,pd_try
        dec (hl)
        jp nz,.again
.out    ld a,(pd_stat)
        scf
        jp pd_ei

; ---------------------------------------------------------------------------
; The byte loops, as G+DOS has them: one tight loop that waits for DRQ and
; takes the byte (~45 T-states from DRQ to the byte, ~80 a byte; a byte comes
; every 32 us = 112 T-states). So they and the sector buffer must be in
; uncontended memory (>= #8000 on a 48K: in #4000-#7FFF the ULA stretches the
; CPU while it draws the screen and bytes get lost), and every I/O keeps #00 on
; the high address lines (BC = #00xx, A = 0 before IN A,(n)): a high byte
; #40-#7F (on a 128K also #C0-#FF with an odd page in) stretches the I/O cycle.
; DEFINE PD_FAST nnnn to run the loops there (pd_init, called by pd_detect,
; copies them); PD_SBUF = the 512-byte sector buffer (default PD_BUF).
        IFDEF PD_FAST
pd_fast_src:
        DISP PD_FAST
        ENDIF
; pd_rxd    read the sector the FDC delivers: 510 bytes to HL, the link (2 bytes)
;           to pd_lraw. The wait for the first byte has a ~2 s timeout (no disc:
;           no index pulses, the WD1772 would stay BUSY for ever).
; Out: NC = all read; CY: A = #FF timeout (command forced off), or the command
;      ended before (A = 0)
pd_rxd:
.x_st15: ld bc,P_ST
        ld de,510
        exx
        ld bc,0
        ld e,4
        exx
.w      in a,(c)
        bit 1,a
        jr nz,.rd
        rrca
        jr nc,.end
        exx
        dec bc
        ld a,b
        or c
        jr nz,.w1
        dec e
        jr z,.tmo
.w1     exx
        jr .w
.l      in a,(c)
        rrca
        jr nc,.end
        rrca
        jr nc,.l
.rd     xor a
.x_da7:  in a,(P_DA)
        ld (hl),a
        inc hl
        dec de
        ld a,d
        or e
        jr nz,.l
        ld hl,pd_lraw
        ld e,2
.l2     in a,(c)
        rrca
        jr nc,.end
        rrca
        jr nc,.l2
        xor a
.x_da8:  in a,(P_DA)
        ld (hl),a
        inc hl
        dec e
        jr nz,.l2
        or a
        ret
.end    ld a,0
        scf
        ret
.tmo    exx
        ld a,#D0
.x_st16: out (P_ST),a
        ld a,#FF
        scf
        ret
        IF PD_WRITE
; pd_tx     the 512 bytes at HL to the FDC (the sector write); as pd_rxd
pd_tx:
.x_da5:  ld bc,P_DA
        ld de,512
        exx
        ld bc,0
        ld e,4
        exx
.w      xor a
.x_st8:  in a,(P_ST)
        bit 1,a
        jr nz,.wr
        rrca
        jr nc,.end
        exx
        dec bc
        ld a,b
        or c
        jr nz,.w1
        dec e
        jr z,.tmo
.w1     exx
        jr .w
.l      xor a
.x_st13: in a,(P_ST)
        rrca
        jr nc,.end
        rrca
        jr nc,.l
.wr     ld a,(hl)
        out (c),a
        inc hl
        dec de
        ld a,d
        or e
        jr nz,.l
        ret
.end    ld a,0
        scf
        ret
.tmo    exx
        ld a,#D0
.x_st14: out (P_ST),a
        ld a,#FF
        scf
        ret
        ENDIF
        IFDEF PD_FAST
        ENT
pd_fast_len = $ - pd_fast_src
        ENDIF

; pd_init   copy the byte loops to PD_FAST (when defined); call it once first
pd_init:
        IFDEF PD_FAST
        push hl
        push de
        push bc
        ld hl,pd_fast_src
        ld de,PD_FAST
        ld bc,pd_fast_len
        ldir
        pop bc
        pop de
        pop hl
        ENDIF
        ret

; ---------------------------------------------------------------------------
; pd_rsec   D = track, E = sector, HL = 512-byte buffer: the whole sector
pd_rsec:
        push de
        ld de,0
        ld (pd_c1),de
        ld de,512
        ld (pd_c2),de
        pop de
        jp pd_sect

; ---------------------------------------------------------------------------
; pd_setpos D = track, E = sector of a file's first sector: the stream starts
; there (pd_open does this for a file by name).
pd_setpos:
        ld (pd_pos),de
        ld de,0
        ld (pd_ofs),de
        ret

; pd_read   HL = address, BC = length: the next BC bytes of the stream,
;           following the chain; exact to the byte. CY A=#FD: chain ended.
pd_read:
        ld a,b
        or c
        ret z
        ld a,(pd_pos+1)                 ; track 0, sector 0 = past the end
        or a
        jr nz,.go
        ld a,(pd_pos)
        or a
        jr z,.eof
.go     push bc                         ; remaining
        push hl                         ; address
        ld de,(pd_ofs)
        ld (pd_c1),de
        ld hl,510
        or a
        sbc hl,de                       ; left in this sector
        or a
        sbc hl,bc
        jr nc,.n                        ; left >= remaining: take them all
        add hl,bc                       ; else take what is left
        ld b,h
        ld c,l
.n      ld (pd_c2),bc
        pop hl
        ld de,(pd_pos)
        call pd_sect                    ; HL advances
        pop de                          ; remaining
        ret c
        push hl
        ex de,hl
        ld bc,(pd_c2)
        or a
        sbc hl,bc
        push hl                         ; remaining after
        ld hl,(pd_ofs)
        add hl,bc
        ld (pd_ofs),hl
        ld bc,510
        or a
        sbc hl,bc
        jr nz,.same
        ld (pd_ofs),hl                  ; 0: on to the next sector
        ld a,(pd_lraw)
        ld (pd_pos+1),a
        ld a,(pd_lraw+1)
        ld (pd_pos),a
.same   pop bc
        pop hl
        jr pd_read
.eof    ld a,#FD
        scf
        ret

        IF PD_WRITE
; ---------------------------------------------------------------------------
; pd_wsec   D = track, E = sector, HL = 512 bytes to write (the last two are
;           the link: keep them when rewriting a file's sector)
pd_wsec:
        ld (pd_sec),de
        ld (pd_dst),hl
        call pd_di                      ; DI for seek + transfer (see pd_sect)
        ld a,PD_RETRY
        ld (pd_try),a
.again  ld de,(pd_sec)
        call pd_seek
        jr c,.bad
        ld a,e
.x_se2:  out (P_SE),a
        ld a,d
        and #7F
        cp 64                           ; write precompensation on the inner tracks
        ld a,#A2
        jr c,.pc
        ld a,#A0
.pc
.x_st7:  out (P_ST),a
        ld b,20                         ; ~70 us: BUSY rises a moment after the command
        djnz $
        ld hl,(pd_dst)
        call pd_tx
        jr nc,.done
        inc a
        jr z,.tmo
        call pd_wait
        jr .bad
.tmo    dec a
        jr .bad
.done   call pd_wait
        jr c,.bad
        and %01111100                   ; protected, fault, not found, CRC, lost
        jp z,pd_ei
.bad    ld (pd_stat),a
        call pd_hptr
        ld (hl),#FF
        ld a,(pd_stat)
        inc a
        jr z,.wp                        ; timeout: no retries
        dec a
        bit 6,a
        jr nz,.wp                       ; write protected: no retries
        ld hl,pd_try
        dec (hl)
        jr nz,.again
.wp     ld a,(pd_stat)
        scf
        jp pd_ei
        ENDIF

        IF PD_FILES
; ---------------------------------------------------------------------------
; pd_find   HL -> name (10 chars, space padded; case does not matter)
; Out: NC: IX -> the 256-byte directory entry (in PD_BUF), D,E = first
;      track, sector, A = slot (0..79). CY: A = #FE not found, or an error.
pd_find:
        ld (pd_fname),hl
        ld de,#0001                     ; track 0, sector 1
.sec    push de
        ld hl,PD_BUF
        call pd_rsec
        pop de
        ret c
        ld ix,PD_BUF
        call .cmp
        jr z,.found
        ld ix,PD_BUF+256
        call .cmp
        jr z,.found
        inc e
        ld a,e
        cp 11
        jr c,.sec
        ld e,1
        inc d
        ld a,d
        cp 4
        jr c,.sec
        ld a,#FE
        scf
        ret
.found  ld a,d                          ; slot = (track*10 + sector-1)*2 + half
        add a,a
        ld b,a
        add a,a
        add a,a
        add a,b                         ; track*10
        add a,e
        dec a
        add a,a
        ld b,a
        ld a,ixl
        or a
        ld a,b
        jr z,.h0
        inc a
.h0     ld d,(ix+13)
        ld e,(ix+14)
        or a
        ret
.cmp    ld a,(ix+0)                     ; Z = this entry is the name
        and #3F
        jr z,.ne
        push ix
        pop hl
        inc hl
        push de
        ld de,(pd_fname)
        ld b,10
.c      ld a,(de)
        xor (hl)
        jr z,.cn
        cp #20                          ; differ in case only, and a letter?
        jr nz,.cx
        ld a,(de)
        or #20
        cp 'a'
        jr c,.cx
        cp 'z'+1
        jr nc,.cx
.cn     inc hl
        inc de
        djnz .c
        pop de
        xor a                           ; Z
        ret
.cx     pop de
.ne     or 1                            ; NZ
        ret
pd_fname: dw 0

; ---------------------------------------------------------------------------
; pd_open   HL -> name: find the file, set the stream to its start and, for
;           BASIC / arrays / CODE / SCREEN$, read the 9-byte header to pd_hdr
;           (type, length, address, length2, autostart).
; Out: NC: A = directory type (1 BASIC, 4 CODE, 5 SNP 48K ...)
pd_open:
        call pd_find
        ret c
        ld a,(ix+0)
        and #3F
        ld (pd_type),a
        call pd_setpos
        ld a,(pd_type)
        cp 5
        jr nc,.raw
        ld hl,pd_hdr
        ld bc,9
        call pd_read
        ret c
.raw    ld a,(pd_type)
        cp 7                            ; SCREEN$ has a header too
        jr nz,.x
        ld hl,pd_hdr
        ld bc,9
        call pd_read
        ret c
        ld a,7
.x      or a
        ret
pd_type: db 0
pd_hdr:  ds 9

; pd_load   HL -> name, DE = address (0 = the file's own): a headered file,
;           exact to the byte. NC: HL = address, BC = length.
pd_load:
        push de
        call pd_open
        pop hl
        ret c
        ld a,h
        or l
        jr nz,.a
        ld hl,(pd_hdr+3)
.a      ld bc,(pd_hdr+1)
        push hl
        push bc
        call pd_read
        pop bc
        pop hl
        ret

        IF PD_WRITE
; ---------------------------------------------------------------------------
; pd_save   HL -> name, DE = address, BC = length: rewrite an EXISTING
;           headered file in place (a save slot); the directory is not
;           touched, the header is kept. CY A=#FD: the file is too short.
pd_save:
        push de
        push bc
        call pd_open                    ; the stream stands after the header
        pop bc
        pop hl                          ; HL = source
        ret c
.loop   ld a,b
        or c
        ret z
        ld de,(pd_pos)
        ld a,d
        or e
        jr z,.short
        push hl                         ; source
        push bc                         ; remaining
        ld hl,PD_BUF
        call pd_rsec                    ; the sector, with its link
        jr c,.err
        ld de,(pd_ofs)
        ld hl,510
        or a
        sbc hl,de                       ; room in this sector
        pop bc
        push bc
        or a
        sbc hl,bc
        jr nc,.all
        add hl,bc
        ld b,h
        ld c,l
.all    ld (pd_c2),bc                   ; n = min(room, remaining)
        ld hl,PD_BUF
        add hl,de
        ex de,hl                        ; DE -> buffer + offset
        pop hl                          ; remaining
        ex (sp),hl                      ; HL = source, remaining on the stack
        ldir
        ex (sp),hl                      ; source' on the stack, HL = remaining
        ld bc,(pd_c2)
        or a
        sbc hl,bc
        push hl                         ; remaining'
        ld de,(pd_pos)
        ld hl,PD_BUF
        call pd_wsec
        jr c,.err
        ld a,(PD_BUF+510)               ; on to the next sector
        ld (pd_pos+1),a
        ld a,(PD_BUF+511)
        ld (pd_pos),a
        ld hl,0
        ld (pd_ofs),hl
        pop bc
        pop hl
        jr .loop
.err    pop bc
        pop hl
        ret
.short  ld a,#FD
        scf
        ret
        ENDIF
        ENDIF
pd_end:
