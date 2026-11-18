; This table describes the sizes and structure of music module to be uploaded into GS.
; Module is divided into blocks (see GS_PART_SIZE in build.py), delta-encoded and packed (ZX0, or MegaLZ in the release build)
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
