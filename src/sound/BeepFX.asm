	display $, " ", /D, $, "                Размер=", /D, EndBeepFX - $, " BeepFX.zx"
;По переполнению счетчика вызывает sfxPlayer
;IN:	a - приращение для счетчика
;OUT:	
TrySFXPlayer4 ;{
	add a,#00
	ld (TrySFXPlayer4 + 1),a
	ret nc
;}	

;вызывать 8 раз за кадр (каждые 8700)
sfxPlayer ;{
	ret	;nop
_1sfxPlayer
	ld hl,#0000	;h - байт данных, l - счетчик битов
	ld a,h
	and %00010000
	out (#fe),a	;выводим бит данных
	rrc h		;подготавливаем след. бит
	dec l		;уменьшаем счетчик выведенных битов
	ld (_1sfxPlayer + 1),hl	;сохраняем для след. вызова плеера
	ret nz
	
_2sfxPlayer
	ld hl,#0000	;указатель данных
_6sfxPlayer	
	ld a,(hl)	;байт данных
	or a
	jr z,_3sfxPlayer

_4sfxPlayer
	inc hl		;переходим на след.
	ld (_2sfxPlayer + 1),hl	;сохраняем указатель
	
	ld h,a		;h - байт данных
	ld l,8		;l - счетчик битов
	ld (_1sfxPlayer + 1),hl	;подсовываем байт данных и счетчик битов плееру на вывод
	ret
	
_3sfxPlayer	
	;выключаем плеер
	ld a,#c9	;ret
_5sfxPlayer	
	ld (sfxPlayer),a	
	ret
;}

sfxStart ;{
	;включаем плеер
	xor a
	ld (sfxPlayer),a	

	jr _6sfxPlayer	
;}

EndBeepFX
