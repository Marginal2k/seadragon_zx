; This table describes the sizes and structure of music module to be uploaded into GS.
; Module is divided into blocks (max 16384 each), delta-encoded and packed with MegaLZ
;
; Table data format:
;
; DB	size of packed block 1		(disc sectors) 
; DW	size of unpacked block 1	(bytes) 
;
; ...
;
; DB	size of packed block N		(disc sectors) 
; DW	size of unpacked block N	(bytes) 
;
; DB	#ff - end of module data blocks marker
;
; DB	module play volume	[00..40]
; DB	#ff - end of module table marker
;

MODULE_TABLE
;/-------------------------------------------------------------------------------------------/
				DB	6
				DW	10000
				DB	4
				DW	10000
				DB	2
				DW	6568
				
				DB	DATA_BLOCKS_END
				
				DB	#28
;/-------------------------------------------------------------------------------------------/					
				DB	DATA_TABLE_END
