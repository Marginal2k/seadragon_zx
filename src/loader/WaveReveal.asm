; Screen reveal by a running sine wave in a random direction (8 directions),
; with random phase and number of crests.
; Effect 09 "wave (water)" from the zx-reveal-effects collection, adapted:
; no "show old picture / wait key", picture taken from REVEAL_PICTURE,
; work map at REVEAL_WORK (768 bytes).
;
; IN:	REVEAL_PICTURE - new picture (6912 bytes, standard screen layout)
; T = s*KROW + sintab[(w*FX + phase0) & 63]: s - along the motion, w - across.

REVEAL_ATTRS	= 22528
REVEAL_FRAMES	= 23672
REVEAL_NEWATTR	= REVEAL_PICTURE + 6144
REVEAL_BMPOFF	= REVEAL_PICTURE - 16384
REVEAL_BAND	= 6
burnT		= REVEAL_WORK

WaveReveal
        call rnd_params
        call gen_map
        jp reveal_wave

col_foam: db 127              ; гребень/пена
col_mid:  db 109              ; тело волны
col_deep: db 73               ; основание

; rnd_params: случайные направление, сдвиг, число горбов
rnd_params:
        call seed_lfsr8
        call rp_next2
        ld a,(rp_lfsr8)
        and 7                   ; направление 0..7
        ld (wave_dir),a
        ; HL = dirtab + dir*6
        ld l,a
        ld h,0
        add hl,hl               ; *2
        ld e,l
        ld d,h
        add hl,hl               ; *4
        add hl,de               ; *6
        ld de,dirtab
        add hl,de
        ld de,dir_s0
        ld bc,6
        ldir                    ; скопировать 6 приращений
        ld a,(wave_dir)
        cp 4
        jr c,rp_card
        ld a,3                  ; диагональ: KROW=3
        ld (krow),a
        call rp_next2
        ld a,(rp_lfsr8)
        and 1
        add a,2                 ; FX 2..3
        ld (fx),a
        jr rp_ph
rp_card:
        ld a,4                  ; прямые: KROW=4
        ld (krow),a
        call rp_next2
        ld a,(rp_lfsr8)
        and 3
        add a,3                 ; FX 3..6
        ld (fx),a
rp_ph:
        call rp_next2
        ld a,(rp_lfsr8)
        and 63
        ld (phase0),a
        ret

gen_map:
        xor a
        ld (gm_tmax),a
        ld a,(dir_s0)
        ld (s_row),a
        ld a,(dir_w0)
        ld (w_row),a
        ld hl,burnT
        ld d,0                  ; y
gm_y:
        ld a,(s_row)
        ld (s_cur),a
        ld a,(w_row)
        ld (w_cur),a
        ld e,0                  ; x
gm_x:
        ld a,(krow)
        ld b,a
        ld a,(s_cur)
        call mulAB              ; A = s_cur*KROW
        ld (sval),a
        ld a,(fx)
        ld b,a
        ld a,(w_cur)
        call mulAB              ; A = w_cur*FX (по модулю 256 - для &63 корректно)
        ld b,a
        ld a,(phase0)
        add a,b
        and 63
        ld c,a
        ld b,0
        push hl
        ld hl,sintab
        add hl,bc
        ld a,(hl)               ; sintab[фаза]
        pop hl
        ld c,a
        ld a,(sval)
        add a,c                 ; T = s*KROW + sin
        ld (hl),a
        ld c,a
        ld a,(gm_tmax)
        cp c
        jr nc,gm_nm
        ld a,c
        ld (gm_tmax),a
gm_nm:
        ld a,(dir_dsx)
        ld b,a
        ld a,(s_cur)
        add a,b
        ld (s_cur),a
        ld a,(dir_dwx)
        ld b,a
        ld a,(w_cur)
        add a,b
        ld (w_cur),a
        inc hl
        inc e
        ld a,e
        cp 32
        jr nz,gm_x
        ld a,(dir_dsy)
        ld b,a
        ld a,(s_row)
        add a,b
        ld (s_row),a
        ld a,(dir_dwy)
        ld b,a
        ld a,(w_row)
        add a,b
        ld (w_row),a
        inc d
        ld a,d
        cp 24
        jp nz,gm_y
        ret

; mulAB: A = (A * B) & 255  (B - множитель, портит B,C)
mulAB:
        ld c,a
        ld a,b
        or a
        ld a,0
        ret z
mul_l:
        add a,c
        djnz mul_l
        ret

reveal_wave:
        xor a
        ld (anim_t),a
ba_frame:
        ld a,(anim_t)
        ld b,a
        ld hl,burnT
        ld de,0
ba_cell:
        ld a,b
        sub (hl)
        jr c,ba_skip
        cp REVEAL_BAND
        jr c,ba_glow
        jr nz,ba_skip
        push hl
        push de
        ld b,d
        ld c,e
        call copy_cell
        pop de
        pop hl
        ld a,(anim_t)
        ld b,a
        jr ba_next
ba_glow:
        cp 2
        jr c,ba_foam
        cp 4
        jr c,ba_mid
        ld a,(col_deep)
        jr ba_set
ba_mid:
        ld a,(col_mid)
        jr ba_set
ba_foam:
        ld a,(col_foam)
ba_set:
        ld c,a
        push hl
        ld hl,REVEAL_ATTRS
        add hl,de
        ld (hl),c
        pop hl
ba_next:
ba_skip:
        inc hl
        inc de
        ld a,d
        cp 3
        jr nz,ba_cell
        call anim_delay
        ld a,(anim_t)
        inc a
        ld (anim_t),a
        ld c,a
        ld a,(gm_tmax)
        add a,REVEAL_BAND
        cp c
        jr nc,ba_frame
        ret

copy_cell:
        ld hl,REVEAL_ATTRS
        add hl,bc
        push hl
        ld hl,REVEAL_NEWATTR
        add hl,bc
        ld a,(hl)
        pop hl
        ld (hl),a
        ld a,b
        add a,a
        add a,a
        add a,a
        add a,$40
        ld h,a
        ld l,c
        push hl
        ld de,REVEAL_BMPOFF
        add hl,de
        ex de,hl
        pop hl
        ld b,8
cc_l:
        ld a,(de)
        ld (hl),a
        inc h
        inc d
        djnz cc_l
        ret

rp_next2:
        ld a,(rp_lfsr8)
        srl a
        jr nc,rn2_skip
        xor $B8
rn2_skip:
        ld (rp_lfsr8),a
        ret

seed_lfsr8:
        ld a,r
        ld b,a
        ld a,(REVEAL_FRAMES)
        xor b
        ld b,a
        ld a,r
        xor b
        or 0
        jr nz,sl8_nz
        inc a
sl8_nz:
        ld (rp_lfsr8),a
        ret

anim_delay:
        push af
        push bc
        push de
        ld de,400
ad_l:   dec de
        ld a,d
        or e
        jr nz,ad_l
        pop de
        pop bc
        pop af
        ret

; таблица направлений: s0,w0,dsx,dsy,dwx,dwy  (-1 = 255)
dirtab:
        db 0,0,0,1,1,0            ; вниз
        db 23,0,0,255,1,0         ; вверх
        db 0,0,1,0,0,1            ; вправо
        db 31,0,255,0,0,1         ; влево
        db 0,23,1,1,1,255         ; вниз-вправо
        db 31,54,255,1,255,255    ; вниз-влево
        db 23,0,1,255,1,1         ; вверх-вправо
        db 54,31,255,255,255,1    ; вверх-влево

sintab:
        db 9,10,11,12,12,13,14,15,15,16,16,17,17,18,18,18
        db 18,18,18,18,17,17,16,16,15,15,14,13,12,12,11,10
        db 9,8,7,6,6,5,4,3,3,2,2,1,1,0,0,0
        db 0,0,0,0,1,1,2,2,3,3,4,5,6,6,7,8

anim_t:   db 0
gm_tmax:  db 0
wave_dir: db 0
krow:     db 4
fx:       db 4
phase0:   db 0
sval:     db 0
s_row:    db 0
w_row:    db 0
s_cur:    db 0
w_cur:    db 0
dir_s0:   db 0
dir_w0:   db 0
dir_dsx:  db 0
dir_dsy:  db 0
dir_dwx:  db 0
dir_dwy:  db 0
rp_lfsr8: db 0
