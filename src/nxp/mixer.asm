; --------------------------------------------------------------------------
; NXP: Paula replaced by a mixer + zxnDMA.
;
; The NXMOD player (PLAYER.ASM) is kept as it is: it sets the AUDx registers
; (21-bit sample address, length, loop, 16-bit period step for 31250Hz,
; volume) and its tick (mod_ctc2) is called every 71 3/7 samples, as the
; CTC2 timer did (437.5Hz at 31250Hz output).
;
; Output: 31250Hz (875000 / 28: the DMA clock scales with the video timing
; just as the CTC, so NXMOD's period tables fit), mono, 8-bit, to the
; SpecDrum port by the DMA from a 1K ring buffer, auto-restarting. The main
; loop reads how far the DMA got and mixes up to LEAD samples ahead of it.
;
; Four channels are summed into one signed byte with saturation (an overflow
; gives 127 or -128): the volume tables give signed (s - 128) * vol / 64 * GAIN,
; the piece starts at 0 and is turned to unsigned (XOR 128) when mixed.
; --------------------------------------------------------------------------

RING	equ	$3400		; 1K, 256-byte aligned: in the music page at MMU 1 (always mapped)
MIXMAX	equ	72
	ifndef	DITEST
DITEST	equ	0
	endif
	ifndef	USEFAST
USEFAST	equ	1
	endif		; the longest piece (samples between player ticks)
RINGLEN	equ	1024
LEAD	equ	720		; mix this far ahead of the DMA (a frame is ~624)
DMAPORT	equ	$6B
PRESCALER	equ	28		; 875000 / 28 = 31250Hz
VOLPAGE	equ	2		; signed volume tables, 64 x 256 bytes, 8K pages 2-3

mix_w	dw	0		; write offset in the ring
mix_tick	db	71		; samples to the next player tick
mix_tfrac	db	0		; 3/7 accumulator
mix_n	db	0		; samples in the current piece

mix_dma_prog:
	db	$C3,$C7,$CA
	db	$7D		; R0: A -> B, address and length follow
	dw	RING
	dw	RINGLEN
	db	$54,$02		; R1: port A memory, increment
	db	$68,$22		; R2: port B I/O, fixed, prescaler follows
	db	PRESCALER
	db	$CD		; R4: continuous, port B address follows
	dw	$FFDF		; SpecDrum
	db	$A2		; R5: auto restart at the end of the block (bit 5)
	db	$BB,$08
	db	$CF,$B3,$87	; load, force ready, enable
mix_dma_len	equ	$-mix_dma_prog

; --------------------------------------------------------------------------

mix_init:	di
	nextreg	INTEN1,0	; no CTC interrupts (NXMOD's timers are not used)
	nextreg	INTDM0,0	; and nothing may stop the DMA for an interrupt:
	nextreg	INTDM1,0	; with interrupts disabled (as in the mixer, or a
	nextreg	INTDM2,0	; game) the DMA would wait for them
	ld	hl,RING		; silence
	ld	de,RING+1
	ld	bc,RINGLEN-1
	ld	(hl),128
	ldir
	xor	a
	ld	(mix_w),a
	ld	(mix_w+1),a
	ld	(mix_tfrac),a
	ld	a,71
	ld	(mix_tick),a
	ld	hl,mix_dma_prog
	ld	b,mix_dma_len
	ld	c,DMAPORT
	otir
	ret			; NXP: interrupts stay off

; HL = bytes the DMA has sent in this round of the ring
mix_dma_pos:	ld	a,$BB		; read mask: byte counter
	out	(DMAPORT),a
	ld	a,$06
	out	(DMAPORT),a
	ld	a,$A7		; start the read sequence
	out	(DMAPORT),a
	in	a,(DMAPORT)
	ld	l,a
	in	a,(DMAPORT)
	ld	h,a
	ret

; --------------------------------------------------------------------------
; Wait for the frame (raster line 192), then mix what the DMA needs.

mix_vsync:	ld	a,$1F		; raster line LSB
	ld	bc,$243B
	out	(c),a
	inc	b
.w1:	in	a,(c)
	cp	192
	jr	z,.w1
.w2:	in	a,(c)
	cp	192
	jr	nz,.w2
	; fall through

mix_frame:
	if	DITEST
	di
	endif
	call	mix_dma_pos
	ld	de,LEAD
	add	hl,de		; target
	ld	de,(mix_w)
	xor	a
	sbc	hl,de
	ld	a,h
	and	(RINGLEN-1)>>8
	ld	h,a		; HL = samples to mix
.more:	ld	a,h
	or	l
	jp	z,mix_end
	push	hl
	; piece = min(left, to the next tick, to the next 256-byte boundary of the ring)
	ld	a,(mix_tick)
	ld	c,a
	ld	b,0
	ld	a,h
	or	a
	jr	nz,.t1
	ld	a,l
	cp	c
	jr	nc,.t1
	ld	c,l
.t1:	ld	a,(mix_w)	; to the 256-byte boundary: 256 - low byte
	neg
	jr	z,.t2		; 0: a whole 256
	cp	c
	jr	nc,.t2
	ld	c,a
.t2:	ld	a,c
	ld	(mix_n),a
	call	mix_piece
	; ring position
	ld	a,(mix_n)
	ld	e,a
	ld	d,0
	ld	hl,(mix_w)
	add	hl,de
	ld	a,h
	and	(RINGLEN-1)>>8
	ld	h,a
	ld	(mix_w),hl
	; player tick
	ld	a,(mix_n)
	ld	b,a
	ld	a,(mix_tick)
	sub	b
	jr	nz,.nt
	ld	a,(mix_tfrac)	; 71 3/7: three of seven are 72
	add	a,3
	ld	c,71
	cp	7
	jr	c,.f
	sub	7
	inc	c
.f:	ld	(mix_tfrac),a
	ld	a,c
	ld	(mix_tick),a
	ld	a,(nxm_playing)	; NXP: no ticks while stopped (silence is mixed)
	or	a
	call	nz,mod_ctc2
	jr	.nx
.nt:	ld	(mix_tick),a
.nx:	pop	hl
	ld	a,(mix_n)
	ld	e,a
	ld	d,0
	xor	a
	sbc	hl,de
	jr	.more
mix_end:	ret

; --------------------------------------------------------------------------
; Mix (mix_n) samples of all channels at the ring offset (mix_w).

mix_piece:	ld	a,(mix_n)	; silence first (unrolled, 2 bytes a sample)
	ld	e,a
	ld	d,2
	mul	d,e
	ld	hl,mix_clr_end
	or	a
	sbc	hl,de
	ld	(.cj+1),hl
	ld	hl,(mix_w)
	ld	de,RING
	add	hl,de
	ld	e,0
.cj:	jp	0
mix_cont:	ld	a,(nxm_pvol0)	; NXP: the volume tables of this module
	nextreg	MM4,a
	ld	a,(nxm_pvol1)
	nextreg	MM5,a
	ld	ix,mod_audchan1temp
	ld	a,(DMACON)
	ld	b,4
.ch:	push	bc
	rrca
	push	af
	call	c,mix_channel
	pop	af
	ld	de,64
	add	ix,de
	pop	bc
	djnz	.ch
	ld	a,(sfx_on)	; SeaDragon: the sound effect voice, always at full
	or	a		; master volume (as on GS: effects 64, module #28)
	jr	z,.nosfx
	ld	a,(nxm_master)
	push	af
	ld	a,64
	ld	(nxm_master),a
	ld	ix,mod_sfxchan
	call	mix_channel
	pop	af
	ld	(nxm_master),a
.nosfx:	ld	a,(mix_n)	; signed -> unsigned for the DAC (unrolled, 4 bytes a sample)
	ld	e,a
	ld	d,4
	mul	d,e
	ld	hl,mix_flp_end
	or	a
	sbc	hl,de
	ld	(.fj+1),hl
	ld	hl,(mix_w)
	ld	de,RING
	add	hl,de
	ld	c,$80
.fj:	call	0
	ret

; IX = channel structure (n_AUDX* fields)
mix_channel:	ld	a,(mix_n)
	ld	iyl,a
	ld	hl,(mix_w)
	ld	de,RING
	add	hl,de
	ld	(mix_rp),hl
	ld	a,(ix+n_AUDXVOL)	; NXP: * master volume (NXP_VOL), 0..64
	ld	e,a
	ld	a,(nxm_master)
	ld	d,a
	mul	d,e		; DE = vol * master
	ld	a,e
	rlca
	rlca
	and	3
	ld	e,a
	ld	a,d
	add	a,a
	add	a,a
	or	e		; / 64
	cp	64
	jr	c,.v
	ld	a,63
.v:	add	a,$80		; table MSB ($8000 + vol*256)
	ld	(mix_vol),a
.seg:	ld	a,(ix+n_AUDXLEN)	; nothing left: to the loop first
	or	(ix+n_AUDXLEN+1)
	jp	z,.loop
	call	mix_map		; DE = sample pointer, sample mapped at $4000
	; fast path: the sample cannot end in this run (one output sample takes
	; at most one input sample), so no length checks
	if	USEFAST
	ld	a,(ix+n_AUDXLEN+1)
	or	a
	jp	nz,mix_fast
	ld	a,iyl
	cp	(ix+n_AUDXLEN)
	jp	c,mix_fast
	endif
	ld	(mix_start),de
	exx
	ld	l,(ix+n_AUDXCNT)
	ld	h,(ix+n_AUDXCNT+1)
	ld	c,(ix+n_AUDXRES)
	ld	b,(ix+n_AUDXRES+1)
	ld	e,(ix+n_AUDXLEN)
	ld	d,(ix+n_AUDXLEN+1)
	exx
	ld	hl,(mix_rp)
	ld	a,(mix_vol)
	ld	b,a
.lp:	ld	a,(de)
	ld	c,a
	ld	a,(bc)
	add	a,(hl)
	jp	po,$+7		; overflow: 127 (C=0) or -128 (C=1)
	ld	a,$7F
	adc	a,0
	ld	(hl),a
	inc	hl
	exx
	add	hl,bc
	jr	c,.adv
	exx
	dec	iyl
	jr	nz,.lp
	ld	(mix_rp),hl
	jp	mix_store
.adv:	dec	de		; length left
	ld	a,d
	or	e
	exx
	inc	de
	jr	z,.end
	dec	iyl
	jr	nz,.lp
	ld	(mix_rp),hl
	jp	mix_store
.end:	ld	(mix_rp),hl	; the sample (or its loop) ended
	call	mix_store
	dec	iyl
	ret	z
.loop:	ld	a,ixh		; SeaDragon: the effect voice has no loop - it stops
	cp	high mod_sfxchan
	jr	nz,.lp2
	ld	a,ixl
	cp	low mod_sfxchan
	jr	nz,.lp2
	xor	a
	ld	(sfx_on),a
	ret
.lp2:	ld	a,(ix+n_AUDXLPL)
	ld	(ix+n_AUDXLCL),a
	ld	a,(ix+n_AUDXLPL+1)
	ld	(ix+n_AUDXLCL+1),a
	ld	a,(ix+n_AUDXLPH)
	ld	(ix+n_AUDXLCH),a
	ld	a,(ix+n_AUDXLOP)
	ld	(ix+n_AUDXLEN),a
	ld	a,(ix+n_AUDXLOP+1)
	ld	(ix+n_AUDXLEN+1),a
	or	(ix+n_AUDXLOP)
	jp	nz,.seg
	inc	(ix+n_AUDXLEN)	; a loop of 0 would never end
	jp	.seg

mix_rp	dw	0
mix_start	dw	0

; IYL samples, no sample end inside: unrolled, UNIT (18) bytes a sample.
; DE = sample, BC = ring, H = volume table, IX = fraction, SP = step.
mix_fast:	ld	(mix_start),de
	ld	a,iyl
	ld	e,a
	ld	d,UNIT
	mul	d,e		; DE = n * UNIT
	ld	hl,mix_unr_end
	or	a
	sbc	hl,de
	ld	(mix_jp+1),hl	; entry
	ld	l,(ix+n_AUDXCNT)
	ld	h,(ix+n_AUDXCNT+1)
	ld	(mix_cnt),hl
	ld	l,(ix+n_AUDXRES)
	ld	h,(ix+n_AUDXRES+1)
	ld	(mix_step),hl
	ld	de,(mix_start)
	ld	bc,(mix_rp)
	ld	a,(mix_vol)
	ld	h,a
	push	ix
	di
	ld	(mix_sp),sp
	ld	ix,(mix_cnt)
	ld	sp,(mix_step)
mix_jp:	jp	0
mix_unr:
	dup	MIXMAX
	ld	a,(de)
	ld	l,a
	ld	a,(bc)
	add	a,(hl)
	jp	po,$+7
	ld	a,$7F
	adc	a,0
	ld	(bc),a
	inc	c
	add	ix,sp
	jr	nc,$+3
	inc	de
	edup
mix_unr_end:
UNIT	equ	(mix_unr_end-mix_unr)/MIXMAX
	ld	sp,(mix_sp)
	nop			; NXP: was EI
	ld	(mix_cnt),ix
	pop	ix
	ld	hl,(mix_cnt)
	ld	(ix+n_AUDXCNT),l
	ld	(ix+n_AUDXCNT+1),h
	ld	(mix_rp),bc
	ex	de,hl		; LEN -= fetched, location += fetched
	ld	de,(mix_start)
	or	a
	sbc	hl,de
	ld	a,(ix+n_AUDXLCL)
	add	a,l
	ld	(ix+n_AUDXLCL),a
	ld	a,(ix+n_AUDXLCL+1)
	adc	a,h
	ld	(ix+n_AUDXLCL+1),a
	ld	a,(ix+n_AUDXLCH)
	adc	a,0
	ld	(ix+n_AUDXLCH),a
	ld	a,(ix+n_AUDXLEN)
	sub	l
	ld	(ix+n_AUDXLEN),a
	ld	a,(ix+n_AUDXLEN+1)
	sbc	a,h
	ld	(ix+n_AUDXLEN+1),a
	ret

; a piece never crosses a 256-byte boundary of the ring: INC L
mix_clr:	dup	256
	ld	(hl),e
	inc	l
	edup
mix_clr_end:	jp	mix_cont
mix_flp:	dup	256
	ld	a,(hl)
	xor	c
	ld	(hl),a
	inc	l
	edup
mix_flp_end:	ret

mix_sp	dw	0
mix_cnt	dw	0
mix_step	dw	0
mix_vol	db	0

; 21-bit sample address -> pages at $4000-$7FFF, DE = pointer
mix_map:	ld	e,(ix+n_AUDXLCL+1)
	ld	d,(ix+n_AUDXLCH)
	ld	b,5
	bsrl	de,b		; 8K page
	ld	a,e
	nextreg	MM2,a
	inc	a
	nextreg	MM3,a
	ld	a,(ix+n_AUDXLCL+1)
	and	$1F
	or	$40
	ld	d,a
	ld	e,(ix+n_AUDXLCL)
	ret

; after a run: location += samples fetched, CNT and LEN back. DE = pointer.
mix_store:	ex	de,hl
	ld	de,(mix_start)
	or	a
	sbc	hl,de		; fetched
	ld	a,(ix+n_AUDXLCL)
	add	a,l
	ld	(ix+n_AUDXLCL),a
	ld	a,(ix+n_AUDXLCL+1)
	adc	a,h
	ld	(ix+n_AUDXLCL+1),a
	ld	a,(ix+n_AUDXLCH)
	adc	a,0
	ld	(ix+n_AUDXLCH),a
	exx
	ld	(ix+n_AUDXCNT),l
	ld	(ix+n_AUDXCNT+1),h
	ld	(ix+n_AUDXLEN),e
	ld	(ix+n_AUDXLEN+1),d
	exx
	ret
mix_code_end:

