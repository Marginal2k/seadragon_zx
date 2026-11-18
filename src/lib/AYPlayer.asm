	display $, " ", /D, $, "                Размер=", /D, EndAYPlayer - $, " AYPlayer.zx"

AYPlayer
        LD      HL,#0000	;0
        JR      install		;3
        JP      play		;5
        JP      stop		;8
		
        DEFB    " ProTRACKER 3.x player f!x by Sage "

install ;{
	DI 
        LD      (sav_SP0+1),SP
        LD      (ia_ins0+1),HL
        LD      (ia_smp0+1),HL
        LD      (ia_smp1+1),HL
        LD      (ia_pos0+1),HL
        LD      BC,#64
        ADD     HL,BC
        LD      A,(HL)
        LD      (temp+1),A
        INC     HL
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,B
        LD      SP,HL
ia_ins0 LD      HL,0
        LD      C,#C9
        ADD     HL,BC
        LD      (Psa_beg+1),HL
        ADD     HL,DE
        LD      (Psa_lop+1),HL
        POP     BC
ia_smp0 LD      HL,0
        ADD     HL,BC
        LD      (Psa_chn+1),HL
        LD      DE,tba_smp
        LD      A,#30
ia_s0   POP     BC
ia_smp1 LD      HL,0
        ADD     HL,BC
        EX      DE,HL
        LD      (HL),E
        INC     HL
        LD      (HL),D
        INC     HL
        EX      DE,HL
        DEC     A
        JR      NZ,ia_s0

sav_SP0 LD      SP,0
        LD      A,#F0
        LD      (Ag_vol+1),A
        LD      (Bg_vol+1),A
        LD      (Cg_vol+1),A
        LD      HL,(tba_orn)
        LD      (Ao_adr+1),HL
        LD      (Bo_adr+1),HL
        LD      (Co_adr+1),HL
        LD      HL,(tba_smp)
        LD      (Asi_adr+1),HL
        LD      (Bsi_adr+1),HL
        LD      (Cs_adr+1),HL
        LD      A,3
        JP      ins_nxt

tba_smp DEFS    #40,0
tba_orn DEFS    #20,0

        include "lib/tb_v_f.asm"

A_eff   DEFW    Aef_slT ;1xxx, 2xxx - sld_tone
        DEFW    Aef_nsT ;3xxx - port_note
        DEFW    Aef_dSm ;4.xx - dsp_smp
        DEFW    Aef_dOr ;5.xx - dsp_orn
        DEFW    Aef_vib ;6.xx - vibrato
        DEFW    res
        DEFW    res
        DEFW    Eef_sld ;9xxx, Axxx - sld_env
        DEFW    eff_tmp ;B.xx - temp

B_eff   DEFW    Bef_slT
        DEFW    Bef_nsT
        DEFW    Bef_dSm
        DEFW    Bef_dOr
        DEFW    Bef_vib
        DEFW    res
        DEFW    res
        DEFW    Eef_sld
        DEFW    eff_tmp

C_eff   DEFW    Cef_slT
        DEFW    Cef_nsT
        DEFW    Cef_dSm
        DEFW    Cef_dOr
        DEFW    Cef_vib
        DEFW    res
        DEFW    res
        DEFW    Eef_sld
        DEFW    eff_tmp

        DEFS    10,0

frq_A   DEFB    0,0
frq_B   DEFB    0,0
frq_C   DEFB    0,0
        DEFB    0       ;frq_N  ;no_use
        DEFB    0       ;mix    ;no_use
vol_A   DEFB    0
vol_B   DEFB    0
vol_C   DEFB    0
frq_E   DEFB    0,0
        DEFB    0       ;form_E ;no_use

ins_nxt LD      (int_qty+1),A
        LD      A,#FF
        LD      (Avb_lok+1),A
        LD      (Cvb_lok+1),A
        LD      (Bvb_lok+1),A
        INC     A
        LD      (Am_vol+1),A
        LD      (Bm_vol+1),A
        LD      (Cm_vol+1),A
        INC     A
        LD      (A_qty+1),A
        LD      (B_qty+1),A
        LD      (C_qty+1),A
        LD      HL,tab_vol
        LD      (Ach_adr+1),HL
;}

stop ;{
	XOR     A
        LD      (vol_A),A
        LD      (vol_B),A
        LD      (vol_C),A
        LD      A,#C9
        LD      (int_qty),A
        CALL    out_
        LD      A,#3E
        LD      (int_qty),A
res     RET 
;}

play ;{
	JP      play_0          ;smp_sl_env
        LD      A,#C3
        LD      (play),A

;--- install_A ----

A_ins0  JR      A_ins1
        XOR     A               ;note
        LD      H,A
        LD      L,A
        LD      (As_dsp+1),A
        LD      (As_Vsl+1),A
        LD      (As_Nsl+1),A
        LD      (As_Esl+1),A
        LD      (Ao_dsp+1),A
        LD      (Asl_stp+1),A
        LD      (Avb_stp+1),A
        LD      (Asl_dsp+1),HL
        LD      (As_dtn+1),HL
Avb_cpl CPL 
        LD      (Avb_lok+1),A
Asi_not LD      A,0
        LD      (As_note+1),A
Asi_adr LD      HL,0
        LD      (As_adr+1),HL

A_ins1  JR      A_ins2
Agi_vol LD      A,0             ;global_volume
        LD      (Ag_vol+1),A

A_ins2  JR      A_ins3
        XOR     A               ;ornament
        LD      (Ao_dsp+1),A
Aoi_adr LD      HL,0
        LD      (Ao_adr+1),HL
Ami_vol LD      A,0
        LD      (Am_vol+1),A

A_ins3  JR      A_ins4
Api_not LD      A,0             ;port & sld
        LD      (Asl_not+1),A
Api_stp LD      A,0
        LD      (Asl_stp+1),A
        LD      (Asl_sts+1),A
Api_pfr LD      HL,0
        LD      (Asl_pfr+1),HL
Api_tfr LD      HL,0
        LD      (Asl_tfr+1),HL
Api_lok LD      A,0
        LD      (Asl_plk+1),A
        XOR     A
        LD      (Avb_stp+1),A

A_ins4  JR      A_ins5
        XOR     A               ;vibrato
        LD      L,A
        LD      H,A
        LD      (Asl_stp+1),A
        LD      (Asl_dsp+1),HL
        LD      A,#18
        LD      (A_ins4),A
Avb_ist LD      A,0
        LD      (Avb_sts+1),A
        LD      (Avb_stp+1),A
Avb_ifr LD      A,0
        LD      (Avb_frq+1),A

A_ins5  JR      A_ins6
Asi_dsp LD      A,0             ;disp_sample
        LD      (As_dsp+1),A
        LD      A,#18
        LD      (A_ins5),A

A_ins6  JR      B_ins0
Aoi_dsp LD      A,0
        LD      (Ao_dsp+1),A    ;disp_ornament
        LD      A,#18
        LD      (A_ins6),A

;--- install_B ---

B_ins0  JR      B_ins1
        XOR     A
        LD      H,A
        LD      L,A
        LD      (Bs_dsp+1),A
        LD      (Bs_Vsl+1),A
        LD      (Bs_Nsl+1),A
        LD      (Bs_Esl+1),A
        LD      (Bo_dsp+1),A
        LD      (Bsl_stp+1),A
        LD      (Bvb_stp+1),A
        LD      (Bsl_dsp+1),HL
        LD      (Bs_dtn+1),HL
Bvb_cpl CPL 
        LD      (Bvb_lok+1),A
Bsi_not LD      A,0
        LD      (Bs_note+1),A
Bsi_adr LD      HL,0
        LD      (Bs_adr+1),HL

B_ins1  JR      B_ins2
Bgi_vol LD      A,0
        LD      (Bg_vol+1),A

B_ins2  JR      B_ins3
        XOR     A
        LD      (Bo_dsp+1),A
Boi_adr LD      HL,0
        LD      (Bo_adr+1),HL
Bmi_vol LD      A,0
        LD      (Bm_vol+1),A

B_ins3  JR      B_ins4
Bpi_not LD      A,0
        LD      (Bsl_not+1),A
Bpi_stp LD      A,0
        LD      (Bsl_stp+1),A
        LD      (Bsl_sts+1),A
Bpi_pfr LD      HL,0
        LD      (Bsl_pfr+1),HL
Bpi_tfr LD      HL,0
        LD      (Bsl_tfr+1),HL
Bpi_lok LD      A,0
        LD      (Bsl_plk+1),A
        XOR     A
        LD      (Bvb_stp+1),A

B_ins4  JR      B_ins5
        XOR     A
        LD      L,A
        LD      H,A
        LD      (Bsl_stp+1),A
        LD      (Bsl_dsp+1),HL
        LD      A,#18
        LD      (B_ins4),A
Bvb_ist LD      A,0
        LD      (Bvb_sts+1),A
        LD      (Bvb_stp+1),A
Bvb_ifr LD      A,0
        LD      (Bvb_frq+1),A

B_ins5  JR      B_ins6
Bsi_dsp LD      A,0
        LD      (Bs_dsp+1),A
        LD      A,#18
        LD      (B_ins5),A

B_ins6  JR      E_ins0
Boi_dsp LD      A,0
        LD      (Bo_dsp+1),A
        LD      A,#18
        LD      (B_ins6),A

;--- install_E ---

E_ins0  JR      Ei_form
Esl_ids LD      HL,0            ;stp_sld_env
        LD      (Esl_sds+1),HL
Esl_ist LD      A,0             ;stp_sld_p
        LD      (Esl_stp+1),A
        LD      (Esl_sts+1),A
        LD      A,#18
        LD      (E_ins0),A

Ei_form LD      A,0             ;env_form
        LD      (E_form+1),A
        AND     A
        JR      Z,temp
Ei_frq  LD      HL,0            ;env_frq
        LD      (E_frq+1),HL
        XOR     A
        LD      L,A
        LD      H,A
        LD      (Ei_form+1),A
        LD      (Esl_stp+1),A
        LD      (Esl_frq+1),HL
temp    LD      A,3             ;temp
        LD      (int_qty+1),A
Ni_frq  LD      A,0             ;disp_nois
        LD      (N_frq+1),A

play_0  LD      LY,0            ;smp_sl_env
N_add   LD      IX,0            ;HX=noise LX=mix
        LD      (sav_SP1+1),SP

;---- sampler_A ----

Avb_lok LD      A,#FF
        LD      H,A
        INC     A
        JP      Z,Avb_n0

As_adr  LD      SP,0            ;sample
        POP     DE              ;loop E=beg D=end
As_dsp  LD      A,0
        LD      L,A
        INC     A
        CP      D
        JR      C,As_n0         ;bug NZ/C
        LD      A,E
As_n0   LD      (As_dsp+1),A
        LD      A,L
        ADD     A,A
        ADD     A,A
        LD      L,A
        ADD     HL,SP
        LD      SP,HL
        POP     DE              ;D= Nm ts ns Tm v3 v2 v1 v0
        LD      A,D             ;E= sv +- N4 N3 N2 N1 N0 Em
        AND     #0F
        LD      L,A
        LD      A,E
        AND     A
        JP      P,As_Vsl
        AND     #40
        LD      A,(As_Vsl+1)
        JP      NZ,As_n2
        DEC     A
        CP      #F0
        JR      NZ,As_n3
        INC     A
        JP      As_n3
As_n2   INC     A
        CP      #10
        JR      NZ,As_n3
        DEC     A
As_n3   LD      (As_Vsl+1),A

As_Vsl  LD      A,0
        ADD     A,L
        JP      P,As_n4
        XOR     A
        JP      Ag_vol
As_n4   CP      #10
        JR      C,Ag_vol
        LD      A,#0F
Ag_vol  ADD     A,0
        LD      L,A
        LD      H,high tab_vol
        LD      A,(HL)
        SRL     E
        JR      C,Am_vo0
Am_vol  OR      0
Am_vo0  EX      AF,AF'
        LD      A,D
        LD      L,A
        RLCA 
        LD      H,A
        JR      C,As_n5
As_Nsl  LD      A,0
        ADD     A,E
        BIT     5,L
        JR      Z,As_n6
        LD      (As_Nsl+1),A
As_n6   LD      HX,A
        JP      As_n7

As_n5   LD      A,E
        AND     #1F
        CP      #10
        JR      C,As_Esl
        OR      #F0
As_Esl  ADD     A,0
        BIT     5,L
        JR      Z,As_n9
        LD      (As_Esl+1),A
As_n9   ADD     A,LY
        LD      LY,A

As_n7   LD      A,H
        RLCA 
        RLCA 
        RLCA 
        AND     #09
        LD      LX,A
        POP     BC
        LD      A,L
As_dtn  LD      HL,0            ;dsp_frq_smp
        ADD     HL,BC
        AND     #40
        JR      Z,As_n10
        LD      (As_dtn+1),HL
As_n10  EX      DE,HL

Ao_adr  LD      SP,0            ;ornament
        POP     BC              ;loop C=beg B=end
Ao_dsp  LD      A,0
        LD      L,A
        INC     A
        CP      B
        JR      C,Ao_n0         ;bug NZ/C
        LD      A,C
Ao_n0   LD      (Ao_dsp+1),A
        LD      H,0
        ADD     HL,SP
        LD      A,(HL)          ;dsp_orn
As_note ADD     A,0
        ADD     A,A
        LD      L,A
        LD      H,high tab_frq
        LD      SP,HL
        POP     HL
        ADD     HL,DE
Asl_dsp LD      DE,0
        ADD     HL,DE
        LD      (frq_A),HL

Asl_stp LD      A,0
        DEC     A
        JP      M,Asl_s0
        JR      NZ,Asl_s1
Asl_tfr LD      HL,0
        ADD     HL,DE
        LD      (Asl_dsp+1),HL
Asl_plk JR      Asl_sts          ;port off/on

        EX      DE,HL
Asl_pfr LD      HL,0
        JR      C,Asl_s2
        SBC     HL,DE
        JP      Asl_s3
Asl_s2  ADD     HL,DE
Asl_s3  INC     H
        JR      NZ,Asl_sts
Asl_not LD      A,0
        LD      (As_note+1),A
        XOR     A
        LD      (Asl_stp+1),A
        LD      L,A
        LD      (Asl_dsp+1),HL
        JP      Asl_s0
Asl_sts LD      A,0
Asl_s1  LD      (Asl_stp+1),A
Asl_s0  EX      AF,AF'

Avb_n0  LD      (vol_A),A
Avb_stp LD      A,0
        DEC     A
        JP      M,Bvb_lok
        JR      NZ,Avb_n1
        LD      A,(Avb_lok+1)
        XOR     #FF
        LD      (Avb_lok+1),A
        JP      Z,Avb_sts
Avb_frq LD      A,0
        JP      Avb_n1
Avb_sts LD      A,0
Avb_n1  LD      (Avb_stp+1),A

;---- sampler_B ----

Bvb_lok LD      A,#FF
        LD      H,A
        INC     A
        JP      Z,Bvb_n0

Bs_adr  LD      SP,0
        POP     DE
Bs_dsp  LD      A,0
        LD      L,A
        INC     A
        CP      D
        JR      C,Bs_n0
        LD      A,E
Bs_n0   LD      (Bs_dsp+1),A
        LD      A,L
        ADD     A,A
        ADD     A,A
        LD      L,A
        ADD     HL,SP
        LD      SP,HL
        POP     DE
        LD      A,D
        AND     #0F
        LD      L,A
        LD      A,E
        AND     A
        JP      P,Bs_Vsl
        AND     #40
        LD      A,(Bs_Vsl+1)
        JP      NZ,Bs_n2
        DEC     A
        CP      #F0
        JR      NZ,Bs_n3
        INC     A
        JP      Bs_n3
Bs_n2   INC     A
        CP      #10
        JR      NZ,Bs_n3
        DEC     A
Bs_n3   LD      (Bs_Vsl+1),A

Bs_Vsl  LD      A,0
        ADD     A,L
        JP      P,Bs_n4
        XOR     A
        JP      Bg_vol
Bs_n4   CP      #10
        JR      C,Bg_vol
        LD      A,#0F
Bg_vol  ADD     A,0
        LD      L,A
        LD      H,high tab_vol
        LD      A,(HL)
        SRL     E
        JR      C,Bm_vo0
Bm_vol  OR      0
Bm_vo0  EX      AF,AF'
        LD      A,D
        LD      L,A
        RLCA 
        LD      H,A
        JR      C,Bs_n5
Bs_Nsl  LD      A,0
        ADD     A,E
        BIT     5,L
        JR      Z,Bs_n6
        LD      (Bs_Nsl+1),A
Bs_n6   LD      HX,A
        JP      Bs_n7

Bs_n5   LD      A,E
        AND     #1F
        CP      #10
        JR      C,Bs_Esl
        OR      #F0
Bs_Esl  ADD     A,0
        BIT     5,L
        JR      Z,Bs_n9
        LD      (Bs_Esl+1),A
Bs_n9   ADD     A,LY
        LD      LY,A

Bs_n7   LD      A,H
        RLCA 
        RLCA 
        RLCA 
        RLCA 
        AND     #12
        OR      LX
        LD      LX,A
        POP     BC
        LD      A,L
Bs_dtn  LD      HL,0
        ADD     HL,BC
        AND     #40
        JR      Z,Bs_n10
        LD      (Bs_dtn+1),HL
Bs_n10  EX      DE,HL

Bo_adr  LD      SP,0
        POP     BC
Bo_dsp  LD      A,0
        LD      L,A
        INC     A
        CP      B
        JR      C,Bo_n0
        LD      A,C
Bo_n0   LD      (Bo_dsp+1),A
        LD      H,0
        ADD     HL,SP
        LD      A,(HL)
Bs_note ADD     A,0
        ADD     A,A
        LD      L,A
        LD      H,high tab_frq
        LD      SP,HL
        POP     HL
        ADD     HL,DE
Bsl_dsp LD      DE,0
        ADD     HL,DE
        LD      (frq_B),HL

Bsl_stp LD      A,0
        DEC     A
        JP      M,Bsl_s0
        JR      NZ,Bsl_s1
Bsl_tfr LD      HL,0
        ADD     HL,DE
        LD      (Bsl_dsp+1),HL
Bsl_plk JR      Bsl_sts

        EX      DE,HL
Bsl_pfr LD      HL,0
        JR      C,Bsl_s2
        SBC     HL,DE
        JP      Bsl_s3
Bsl_s2  ADD     HL,DE
Bsl_s3  INC     H
        JR      NZ,Bsl_sts
Bsl_not LD      A,0
        LD      (Bs_note+1),A
        XOR     A
        LD      (Bsl_stp+1),A
        LD      L,A
        LD      (Bsl_dsp+1),HL
        JP      Bsl_s0
Bsl_sts LD      A,0
Bsl_s1  LD      (Bsl_stp+1),A
Bsl_s0  EX      AF,AF'

Bvb_n0  LD      (vol_B),A
Bvb_stp LD      A,0
        DEC     A
        JP      M,Cvb_lok
        JR      NZ,Bvb_n1
        LD      A,(Bvb_lok+1)
        XOR     #FF
        LD      (Bvb_lok+1),A
        JP      Z,Bvb_sts
Bvb_frq LD      A,0
        JP      Bvb_n1
Bvb_sts LD      A,0
Bvb_n1  LD      (Bvb_stp+1),A

;---- sampler_C ----

Cvb_lok LD      A,#FF
        LD      H,A
        INC     A
        JP      Z,Cvb_n0

Cs_adr  LD      SP,0
        POP     DE
Cs_dsp  LD      A,0
        LD      L,A
        INC     A
        CP      D
        JR      C,Cs_n0
        LD      A,E
Cs_n0   LD      (Cs_dsp+1),A
        LD      A,L
        ADD     A,A
        ADD     A,A
        LD      L,A
        ADD     HL,SP
        LD      SP,HL
        POP     DE
        LD      A,D
        AND     #0F
        LD      L,A
        LD      A,E
        AND     A
        JP      P,Cs_Vsl
        AND     #40
        LD      A,(Cs_Vsl+1)
        JP      NZ,Cs_n2
        DEC     A
        CP      #F0
        JR      NZ,Cs_n3
        INC     A
        JP      Cs_n3
Cs_n2   INC     A
        CP      #10
        JR      NZ,Cs_n3
        DEC     A
Cs_n3   LD      (Cs_Vsl+1),A

Cs_Vsl  LD      A,0
        ADD     A,L
        JP      P,Cs_n4
        XOR     A
        JP      Cg_vol
Cs_n4   CP      #10
        JR      C,Cg_vol
        LD      A,#0F
Cg_vol  ADD     A,0
        LD      L,A
        LD      H,high tab_vol
        LD      A,(HL)
        SRL     E
        JR      C,Cm_vo0
Cm_vol  OR      0
Cm_vo0  EX      AF,AF'
        LD      A,D
        LD      L,A
        RLCA 
        LD      H,A
        JR      C,Cs_n5
Cs_Nsl  LD      A,0
        ADD     A,E
        BIT     5,L
        JR      Z,Cs_n6
        LD      (Cs_Nsl+1),A
Cs_n6   LD      HX,A
        JP      Cs_n7

Cs_n5   LD      A,E
        AND     #1F
        CP      #10
        JR      C,Cs_Esl
        OR      #F0
Cs_Esl  ADD     A,0
        BIT     5,L
        JR      Z,Cs_n9
        LD      (Cs_Esl+1),A
Cs_n9   ADD     A,LY
        LD      LY,A

Cs_n7   LD      A,H
        RRCA 
        RRCA 
        RRCA 
        AND     #24
        OR      LX
        LD      LX,A
        POP     BC
        LD      A,L
Cs_dtn  LD      HL,0
        ADD     HL,BC
        AND     #40
        JR      Z,Cs_n10
        LD      (Cs_dtn+1),HL
Cs_n10  EX      DE,HL

Co_adr  LD      SP,0
        POP     BC
Co_dsp  LD      A,0
        LD      L,A
        INC     A
        CP      B
        JR      C,Co_n0
        LD      A,C
Co_n0   LD      (Co_dsp+1),A
        LD      H,0
        ADD     HL,SP
        LD      A,(HL)
Cs_note ADD     A,0
        ADD     A,A
        LD      L,A
        LD      H,high tab_frq
        LD      SP,HL
        POP     HL
        ADD     HL,DE
Csl_dsp LD      DE,0
        ADD     HL,DE
        LD      (frq_C),HL

Csl_stp LD      A,0
        DEC     A
        JP      M,Csl_s0
        JR      NZ,Csl_s1
Csl_tfr LD      HL,0
        ADD     HL,DE
        LD      (Csl_dsp+1),HL
Csl_plk JR      Csl_sts

        EX      DE,HL
Csl_pfr LD      HL,0
        JR      C,Csl_s2
        SBC     HL,DE
        JP      Csl_s3
Csl_s2  ADD     HL,DE
Csl_s3  INC     H
        JR      NZ,Csl_sts
Csl_not LD      A,0
        LD      (Cs_note+1),A
        XOR     A
        LD      (Csl_stp+1),A
        LD      L,A
        LD      (Csl_dsp+1),HL
        JP      Csl_s0
Csl_sts LD      A,0
Csl_s1  LD      (Csl_stp+1),A
Csl_s0  EX      AF,AF'

Cvb_n0  LD      (vol_C),A
Cvb_stp LD      A,0
        DEC     A
        JP      M,Esl_frq
        JR      NZ,Cvb_n1
        LD      A,(Cvb_lok+1)
        XOR     #FF
        LD      (Cvb_lok+1),A
        JP      Z,Cvb_sts
Cvb_frq LD      A,0
        JP      Cvb_n1
Cvb_sts LD      A,0
Cvb_n1  LD      (Cvb_stp+1),A

;---- sampler_E ----

Esl_frq LD      DE,0            ;stp_sl_env
E_frq   LD      HL,0            ;frq_env
        LD      A,L             ;stp_smp_sl_env
        ADD     A,LY
        LD      L,A
        ADD     HL,DE
        LD      (frq_E),HL
Esl_stp LD      A,0
        DEC     A
        JP      M,sav_SP1
        JR      NZ,E_n0
Esl_sds LD      HL,0
        ADD     HL,DE
        LD      (Esl_frq+1),HL
Esl_sts LD      A,0
E_n0    LD      (Esl_stp+1),A

;---- out_to_processor ----

sav_SP1 LD      SP,0
out_    LD      DE,#FFBF
        LD      BC,#FFFD
        LD      HL,frq_A

       DUP      6
        OUT     (C),L
        LD      B,E
        OUTI 
        LD      B,D
       EDUP 

        OUT     (C),L
        LD      A,HX            ;noise
        LD      (N_add+3),A
N_frq   ADD     A,0
        LD      B,E
        OUT     (C),A
        INC     L
        LD      B,D
        OUT     (C),L
        LD      A,LX            ;mix
        LD      B,E
        OUT     (C),A
        INC     L

       DUP      5
        LD      B,D
        OUT     (C),L
        LD      B,E
        OUTI 
       EDUP 

E_form  LD      A,0
        OR      A
        JR      Z,int_qty
        LD      B,D
        OUT     (C),L
        LD      B,E
        OUT     (C),A
        XOR     A
        LD      (E_form+1),A

;--- calc_next_positon_channels ---

int_qty LD      A,3
        DEC     A
        LD      (int_qty+1),A
        JP      Z,C_qty
        DEC     A
        JP      Z,B_qty
        DEC     A
        RET     NZ

;---- nota_A + calc_next_position ----

A_qty   LD      A,1
        DEC     A
        LD      (A_qty+1),A
        LD      A,#18
        LD      H,A
        LD      L,A
        LD      E,A
        LD      B,#3E
        LD      (A_ins0),A
        LD      (A_ins1),A
        LD      (A_ins3),A
        LD      (A_ins2),A
        RET     NZ

        EXX 
        EX      AF,AF'
Ach_adr LD      DE,0
        LD      A,(DE)
        AND     A
        JR      NZ,Ps_n0
        LD      (sav_SP2+1),SP
Psa_beg LD      HL,0
        LD      A,(HL)
        ADD     A,A
        JR      NC,Ps_n1
Psa_lop LD      HL,0
        LD      A,(HL)
        ADD     A,A
Ps_n1   INC     HL
        LD      (Psa_beg+1),HL
        LD      E,A
        XOR     A
        LD      (Ni_frq+1),A
        LD      D,A

Psa_chn LD      HL,0
        ADD     HL,DE
        LD      SP,HL
        POP     HL
ia_pos0 LD      BC,0
        ADD     HL,BC
        EX      DE,HL           ;DE=adr_chn_A
        POP     HL
        ADD     HL,BC           ;HL=adr_chn_B
        LD      (Bch_adr+1),HL
        POP     HL
        ADD     HL,BC           ;HL=adr_chn_C
        LD      (Cch_adr+1),HL
sav_SP2 LD      SP,0

Ps_n0   CALL    An_clc0
        LD      (Ach_adr+1),DE
Ai_qty  LD      A,0
        LD      (A_qty+1),A
        EXX 
        LD      A,H
        LD      (A_ins0),A
        LD      A,L
        LD      (A_ins1),A
        EX      AF,AF'
        LD      (A_ins2),A
        LD      A,E
        LD      (A_ins3),A
        RET 

An_clc0 LD      H,high AYPlayer
An_clc1 LD      BC,#1020
An_clc2 LD      A,(DE)
        INC     DE
        ADD     A,B
        JP      C,Ani_s_o
        ADD     A,C
        JP      C,Ani_smp
        ADD     A,B
        JP      C,Ani_vol
        ADD     A,B
        JP      C,Ani_vqe
        ADD     A,#60
        JP      C,Ani_not
        ADD     A,B
        JP      C,Ani_orn
        ADD     A,#30
        JP      C,Ani_vse
        ADD     A,B
        ADD     A,A
        ADD     A,low A_eff-2
        LD      L,A
        LD      H,high A_eff
        LD      A,(HL)
        INC     L
        LD      H,(HL)
        LD      L,A
        PUSH    HL
        LD      A,(As_note+1)
        EXX 
        LD      C,A
        EXX 
        JP      An_clc2

Ani_s_o ADD     A,A
        ;ADD     A,tba_orn
        add a,low tba_orn
        LD      L,A
        LD      C,(HL)
        INC     L
        LD      B,(HL)
        LD      (Aoi_adr+1),BC
        XOR     A
Ani_sm0 LD      (Ami_vol+1),A
        LD      A,(DE)
        INC     DE
        ;ADD     A,tba_smp
        add a,low tba_smp
        LD      L,A
        LD      C,(HL)
        INC     L
        LD      B,(HL)
        LD      (Asi_adr+1),BC
        LD      A,#3E
        EX      AF,AF'
        JP      An_clc1

Ani_vse JR      Z,Ani_sm0
        LD      (Ei_form+1),A
        LD      A,(DE)
        INC     DE
        LD      (Ei_frq+2),A
        LD      A,(DE)
        INC     DE
        LD      (Ei_frq+1),A
        LD      A,#10
        JP      Ani_sm0

Ani_smp RET     Z
        ADD     A,A
        ;ADD     A,tba_smp
        add a,low tba_smp
        LD      L,A
        LD      C,(HL)
        INC     L
        LD      B,(HL)
        LD      (Asi_adr+1),BC
        JP      An_clc1

Ani_vol JR      NZ,Ani_v0
        LD      A,#2F           ;cpl
        LD      (Avb_cpl),A
        EXX 
        LD      H,B
        EXX 
        RET 
Ani_v0  ADD     A,A
        ADD     A,A
        ADD     A,A
        ADD     A,A
        LD      (Agi_vol+1),A
        EXX 
        LD      L,B
        EXX 
        JP      An_clc2

Ani_vqe JR      Z,Ani_v1
        DEC     A
        JR      NZ,Ani_e0
        LD      A,(DE)
        LD      (Ai_qty+1),A
        INC     DE
        JP      An_clc2

Ani_e0  LD      (Ei_form+1),A
        LD      A,(DE)
        INC     DE
        LD      (Ei_frq+2),A
        LD      A,(DE)
        INC     DE
        LD      (Ei_frq+1),A
        LD      A,#10
Ani_v1  LD      (Ami_vol+1),A
        LD      A,#3E
        EX      AF,AF'
        JP      An_clc2

Ani_not LD      (Asi_not+1),A
        XOR     A
        LD      (Avb_cpl),A
        EXX 
        LD      H,B
        EXX 
        RET 

Ani_orn ADD     A,A
        ;ADD     A,tba_orn
        add a,low tba_orn
        LD      L,A
        LD      C,(HL)
        INC     L
        LD      B,(HL)
        LD      (Aoi_adr+1),BC
        LD      A,#3E
        EX      AF,AF'
        JP      An_clc1

;--- nota_B ---

B_qty   LD      A,1
        DEC     A
        LD      (B_qty+1),A
        LD      A,#18
        LD      H,A
        LD      L,A
        LD      E,A
        LD      B,#3E
        LD      (B_ins0),A
        LD      (B_ins1),A
        LD      (B_ins3),A
        LD      (B_ins2),A
        RET     NZ

        EXX 
        EX      AF,AF'
Bch_adr LD      DE,0
        CALL    Bn_clc0
        LD      (Bch_adr+1),DE
Bi_qty  LD      A,0
        LD      (B_qty+1),A
        EXX 
        LD      A,H
        LD      (B_ins0),A
        LD      A,L
        LD      (B_ins1),A
        EX      AF,AF'
        LD      (B_ins2),A
        LD      A,E
        LD      (B_ins3),A
        RET 

Bn_clc0 LD      H,high AYPlayer
Bn_clc1 LD      BC,#1020
Bn_clc2 LD      A,(DE)
        INC     DE
        ADD     A,B
        JP      C,Bni_s_o
        ADD     A,C
        JP      C,Bni_smp
        ADD     A,B
        JP      C,Bni_vol
        ADD     A,B
        JP      C,Bni_vqe
        ADD     A,#60
        JP      C,Bni_not
        ADD     A,B
        JP      C,Bni_orn
        ADD     A,C
        JP      C,Bni_noi
        ADD     A,B
        JP      C,Bni_vse
        ADD     A,B
        ADD     A,A
        ADD     A,low B_eff-2
        LD      L,A
        LD      H,high B_eff
        LD      A,(HL)
        INC     L
        LD      H,(HL)
        LD      L,A
        PUSH    HL
        LD      A,(Bs_note+1)
        EXX 
        LD      C,A
        EXX 
        JP      Bn_clc2

Bni_noi LD      (Ni_frq+1),A    ;global_noise
        JP      Bn_clc2

Bni_s_o ADD     A,A
        ;ADD     A,tba_orn
        add a,low tba_orn
        LD      L,A
        LD      C,(HL)
        INC     L
        LD      B,(HL)
        LD      (Boi_adr+1),BC
        XOR     A
Bni_sm0 LD      (Bmi_vol+1),A
        LD      A,(DE)
        INC     DE
        ;ADD     A,tba_smp
        add a,low tba_smp
        LD      L,A
        LD      C,(HL)
        INC     L
        LD      B,(HL)
        LD      (Bsi_adr+1),BC
        LD      A,#3E
        EX      AF,AF'
        JP      Bn_clc1

Bni_vse JR      Z,Bni_sm0
        LD      (Ei_form+1),A
        LD      A,(DE)
        INC     DE
        LD      (Ei_frq+2),A
        LD      A,(DE)
        INC     DE
        LD      (Ei_frq+1),A
        LD      A,#10
        JP      Bni_sm0

Bni_smp RET     Z
        ADD     A,A
        ;ADD     A,tba_smp
        add a,low tba_smp
        LD      L,A
        LD      C,(HL)
        INC     L
        LD      B,(HL)
        LD      (Bsi_adr+1),BC
        JP      Bn_clc1

Bni_vol JR      NZ,Bni_v0
        LD      A,#2F
        LD      (Bvb_cpl),A
        EXX 
        LD      H,B
        EXX 
        RET 
Bni_v0  ADD     A,A
        ADD     A,A
        ADD     A,A
        ADD     A,A
        LD      (Bgi_vol+1),A
        EXX 
        LD      L,B
        EXX 
        JP      Bn_clc2

Bni_vqe JR      Z,Bni_v1
        DEC     A
        JR      NZ,Bni_e0
        LD      A,(DE)
        LD      (Bi_qty+1),A
        INC     DE
        JP      Bn_clc2

Bni_e0  LD      (Ei_form+1),A
        LD      A,(DE)
        INC     DE
        LD      (Ei_frq+2),A
        LD      A,(DE)
        INC     DE
        LD      (Ei_frq+1),A
        LD      A,#10
Bni_v1  LD      (Bmi_vol+1),A
        LD      A,#3E
        EX      AF,AF'
        JP      Bn_clc2

Bni_not LD      (Bsi_not+1),A
        XOR     A
        LD      (Bvb_cpl),A
        EXX 
        LD      H,B
        EXX 
        RET 

Bni_orn ADD     A,A
        ;ADD     A,tba_orn
        add a,low tba_orn
        LD      L,A
        LD      C,(HL)
        INC     L
        LD      B,(HL)
        LD      (Boi_adr+1),BC
        LD      A,#3E
        EX      AF,AF'
        JP      Bn_clc1

;--- nota_C ---

C_qty   LD      A,1
        DEC     A
        LD      (C_qty+1),A
        LD      A,#21
        LD      (play),A
        RET     NZ
Cch_adr LD      DE,0
        CALL    Cn_clc0
        LD      (Cch_adr+1),DE
Ci_qty  LD      A,0
        LD      (C_qty+1),A
        RET 

Cn_clc0 LD      H,high AYPlayer
Cn_clc1 LD      BC,#1020
Cn_clc2 LD      A,(DE)
        INC     DE
        ADD     A,B
        JP      C,Cni_s_o
        ADD     A,C
        JP      C,Cni_smp
        ADD     A,B
        JP      C,Cni_vol
        ADD     A,B
        JP      C,Cni_vqe
        ADD     A,#60
        JP      C,Cni_not
        ADD     A,B
        JP      C,Cni_orn
        ADD     A,#30
        JP      C,Cni_vse
        ADD     A,B
        ADD     A,A
        ADD     A,low C_eff-2
        LD      L,A
        LD      H,high C_eff
        LD      A,(HL)
        INC     L
        LD      H,(HL)
        LD      L,A
        PUSH    HL
        LD      A,(Cs_note+1)
        EXX 
        LD      C,A
        EXX 
        JP      Cn_clc2

Cni_s_o ADD     A,A
        ;ADD     A,tba_orn
        add a,low tba_orn
        LD      L,A
        LD      C,(HL)
        INC     L
        LD      B,(HL)
        LD      (Co_adr+1),BC
        XOR     A
Cni_sm0 LD      (Cm_vol+1),A
        LD      A,(DE)
        INC     DE
        ;ADD     A,tba_smp
        add a,low tba_smp
        LD      L,A
        LD      C,(HL)
        INC     L
        LD      B,(HL)
        LD      (Cs_adr+1),BC
        XOR     A
        LD      (Co_dsp+1),A
        JP      Cn_clc1

Cni_vse JR      Z,Cni_sm0
        LD      (Ei_form+1),A
        LD      A,(DE)
        INC     DE
        LD      (Ei_frq+2),A
        LD      A,(DE)
        INC     DE
        LD      (Ei_frq+1),A
        LD      A,#10
        JP      Cni_sm0

Cni_smp RET     Z
        ADD     A,A
        ;ADD     A,tba_smp
        add a,low tba_smp
        LD      L,A
        LD      C,(HL)
        INC     L
        LD      B,(HL)
        LD      (Cs_adr+1),BC
        JP      Cn_clc1

Cni_vol JR      NZ,Cni_v0
        LD      (Cvb_stp+1),A
        DEC     A
        LD      (Cvb_lok+1),A
        RET 
Cni_v0  ADD     A,A
        ADD     A,A
        ADD     A,A
        ADD     A,A
        LD      (Cg_vol+1),A
        JP      Cn_clc2

Cni_vqe JR      Z,Cni_v1
        DEC     A
        JR      NZ,Cni_e0
        LD      A,(DE)
        LD      (Ci_qty+1),A
        INC     DE
        JP      Cn_clc2

Cni_e0  LD      (Ei_form+1),A
        LD      A,(DE)
        INC     DE
        LD      (Ei_frq+2),A
        LD      A,(DE)
        INC     DE
        LD      (Ei_frq+1),A
        LD      A,#10
Cni_v1  LD      (Cm_vol+1),A
        JP      Cn_clc2

Cni_not LD      (Cs_note+1),A
        XOR     A
        LD      H,A
        LD      L,A
        LD      (Cs_dsp+1),A
        LD      (Cs_Vsl+1),A
        LD      (Cs_Nsl+1),A
        LD      (Cs_Esl+1),A
        LD      (Co_dsp+1),A
        LD      (Csl_stp+1),A
        LD      (Cvb_lok+1),A
        LD      (Cvb_stp+1),A
        LD      (Csl_dsp+1),HL
        LD      (Cs_dtn+1),HL
        RET 

Cni_orn ADD     A,A
        ;ADD     A,tba_orn
        add a,low tba_orn
        LD      L,A
        LD      C,(HL)
        INC     L
        LD      B,(HL)
        LD      (Co_adr+1),BC
        XOR     A
        LD      (Co_dsp+1),A
        JP      Cn_clc1

;---- special_effects_COM.xxxx ----

Aef_slT EX      DE,HL           ;sld_ton
        LD      A,(HL)
        LD      (Api_stp+1),A
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        EX      DE,HL
        LD      (Api_tfr+1),HL
        LD      A,#1F
        LD      (Api_lok+1),A    ;port_off
        EXX 
        LD      E,B
        EXX 
        RET 

Aef_nsT EX      DE,HL           ;port_tone
        LD      A,(HL)
        LD      (Api_stp+1),A
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        LD      (Api_pfr+1),DE
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        EX      DE,HL
        LD      (Api_tfr+1),HL
        XOR     A
        LD      (Api_lok+1),A    ;port_on
        LD      A,(Asi_not+1)
        LD      (Api_not+1),A
        EXX 
        LD      A,C
        LD      E,B
        EXX 
        LD      (Asi_not+1),A
        RET 

Aef_dSm LD      A,(DE)            ;dsp_smp
        LD      (Asi_dsp+1),A
        INC     DE
        LD      A,#3E
        LD      (A_ins5),A
        RET 

Aef_dOr LD      A,(DE)            ;dsp_orn
        LD      (Aoi_dsp+1),A
        INC     DE
        LD      A,#3E
        LD      (A_ins6),A
        RET 

Aef_vib LD      A,(DE)
        LD      (Avb_ist+1),A     ;fix fr/st
        INC     DE
        LD      A,(DE)
        LD      (Avb_ifr+1),A     ;fix st/fr
        INC     DE
        LD      A,#3E
        LD      (A_ins4),A
        RET 

Bef_slT EX      DE,HL
        LD      A,(HL)
        LD      (Bpi_stp+1),A
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        EX      DE,HL
        LD      (Bpi_tfr+1),HL
        LD      A,#1F
        LD      (Bpi_lok+1),A
        EXX 
        LD      E,B
        EXX 
        RET 

Bef_nsT EX      DE,HL
        LD      A,(HL)
        LD      (Bpi_stp+1),A
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        LD      (Bpi_pfr+1),DE
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        EX      DE,HL
        LD      (Bpi_tfr+1),HL
        XOR     A
        LD      (Bpi_lok+1),A
        LD      A,(Bsi_not+1)
        LD      (Bpi_not+1),A
        EXX 
        LD      A,C
        LD      E,B
        EXX 
        LD      (Bsi_not+1),A
        RET 

Bef_dSm LD      A,(DE)
        LD      (Bsi_dsp+1),A
        INC     DE
        LD      A,#3E
        LD      (B_ins5),A
        RET 

Bef_dOr LD      A,(DE)
        LD      (Boi_dsp+1),A
        INC     DE
        LD      A,#3E
        LD      (B_ins6),A
        RET 

Bef_vib LD      A,(DE)
        LD      (Bvb_ist+1),A      ;fix fr/st
        INC     DE
        LD      A,(DE)
        LD      (Bvb_ifr+1),A      ;fix st/fr
        INC     DE
        LD      A,#3E
        LD      (B_ins4),A
        RET 

Cef_slT EX      DE,HL
        LD      A,(HL)
        LD      (Csl_stp+1),A
        LD      (Csl_sts+1),A
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        EX      DE,HL
        LD      (Csl_tfr+1),HL
        LD      A,#1F
        LD      (Csl_plk+1),A
        XOR     A
        LD      (Cvb_stp+1),A
        RET 

Cef_nsT EX      DE,HL
        LD      A,(HL)
        LD      (Csl_stp+1),A
        LD      (Csl_sts+1),A
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        LD      (Csl_pfr+1),DE
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        EX      DE,HL
        LD      (Csl_tfr+1),HL
        XOR     A
        LD      (Cvb_stp+1),A
        LD      (Csl_plk+1),A
        LD      A,(Cs_note+1)
        LD      (Csl_not+1),A
        EXX 
        LD      A,C
        EXX 
        LD      (Cs_note+1),A
        RET 

Cef_dSm LD      A,(DE)
        LD      (Cs_dsp+1),A
        INC     DE
        RET 

Cef_dOr LD      A,(DE)
        LD      (Co_dsp+1),A
        INC     DE
        RET 

Cef_vib LD      A,(DE)
        LD      (Cvb_sts+1),A    ;fix fr/st
        LD      (Cvb_stp+1),A
        INC     DE
        LD      A,(DE)
        LD      (Cvb_frq+1),A    ;fix st/fr
        INC     DE
        XOR     A
        LD      L,A
        LD      H,A
        LD      (Csl_stp+1),A
        LD      (Csl_dsp+1),HL
        RET 

Eef_sld EX      DE,HL             ;sld_env
        LD      A,(HL)
        LD      (Esl_ist+1),A
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        EX      DE,HL
        LD      (Esl_ids+1),HL
        LD      A,#3E
        LD      (E_ins0),A
        RET 

eff_tmp LD      A,(DE)          ;temp
        LD      (temp+1),A
        INC     DE
        RET 
;}

EndAYPlayer
