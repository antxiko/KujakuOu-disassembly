; ==========================================================================
; Kujaku Ou (Pony Canyon, 1988) para MSX2: EDSOFT.COM: el final
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x00400


; ======================================================================
; CODIGO 0x0400..0x0433  (51 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== El final: el epilogo y los nombres, que suben despacio =====
; ----------------------------------------------------------------------
final:		; Un turno
	ld a,(0c807h)		;0400   ; EN_MARCHA: la etapa ya ha empezado
	cp 001h		;0403   ; vale 1?
	jr z,final_turno		;0405
	ld a,001h		;0407   ; 1, para SUBE
	ld (0cd2ah),a		;0409   ; SUBE: en marcha
	ld (0c807h),a		;040c   ; EN_MARCHA: la etapa ya ha empezado
	ld a,000h		;040f   ; 0, para PARTE
	ld (0cd2bh),a		;0411   ; PARTE
final_turno:		; Los siguientes
	call final_paso		;0414   ; Prepara, o sube
	ret			;0417
final_paso:		; Prepara, o sube
	ld a,004h		;0418   ; las letras, de la tanda 4
	ld (0c890h),a		;041a   ; TANDA: de que 256 casillas
	ld a,(0cd2ah)		;041d   ; SUBE: en marcha
	cp 000h		;0420   ; vale 0?
	ret z			;0422
	ld a,(0cd2bh)		;0423   ; PARTE
	add a,a			;0426   ; dos bytes por entrada
	ld l,a			;0427
	ld h,000h		;0428   ; el numero, en 16 bits
	ld de,00433h		;042a   ; Los dos pasos
	add hl,de			;042d   ; la entrada que toca
	ld e,(hl)			;042e
	inc hl			;042f
	ld d,(hl)			;0430
	ex de,hl			;0431   ; la direccion de la tabla
	jp (hl)			;0432   ; a la rutina de la tabla

; ----------------------------------------------------------------------
; DATOS t_pasos: Los dos pasos
;   0x0433..0x0437  (4 bytes)
DATA_t_pasos:
	defb 037h,004h,063h,004h	; 0433

; ======================================================================
; CODIGO 0x0437..0x0540  (265 bytes)
; ======================================================================


f_empieza:		; Borra, paleta y el principio de MJDATA.COM (0x2900)
	call 04006h		;0437   ; p_apaga: Apaga la pantalla
	ld a,000h		;043a
	ld b,020h		;043c
	ld hl,0cd2ah		;043e   ; SUBE: en marcha
f_empieza_uno:		; Una variable mas a cero
	ld (hl),a			;0441
	djnz f_empieza_uno		;0442   ; hasta acabar
	call borra		;0444   ; 32 filas vacias
	ld a,000h		;0447   ; cual
	call paleta		;0449   ; La paleta de las letras
	ld hl,02900h		;044c   ; para por donde va el texto
	ld (0cd30h),hl		;044f   ; por donde va el texto
	ld a,001h		;0452   ; 1, para SUBE
	ld (0cd2ah),a		;0454   ; SUBE: en marcha
	ld (0cd2bh),a		;0457   ; PARTE
	ld a,0ffh		;045a   ; 255, para la linea de la ultima fila pintada
	ld (0cd32h),a		;045c   ; la linea de la ultima fila pintada
	call 04009h		;045f   ; p_enciende: Enciende la pantalla
	ret			;0462
f_sube:		; Una fila nueva si toca, y la linea que toca
	call desplaza_fila		;0463   ; Cada ocho lineas, una fila nueva por abajo
	call desplaza		;0466   ; R#23
	ret			;0469
desplaza:		; R#23: una linea mas, cada tantos cuadros como diga VELOCIDAD
	ld a,(0cd2ch)		;046a   ; LINEA por la que va
	ld b,a			;046d   ; el valor
	ld c,017h		;046e   ; el registro del VDP 23
	call 0401bh		;0470   ; p_registro: Registro C del VDP = B
	ld a,(0cd33h)		;0473   ; cuenta de cuadros
	sub 001h		;0476
	ld (0cd33h),a		;0478   ; cuenta de cuadros
	ret nc			;047b
	ld a,(0cd2eh)		;047c   ; VELOCIDAD: cuadros por linea
	ld (0cd33h),a		;047f   ; cuenta de cuadros
	ld hl,(0cd2ch)		;0482   ; LINEA por la que va
	inc hl			;0485
	ld (0cd2ch),hl		;0486   ; LINEA por la que va
	ret			;0489
desplaza_fila:		; Cada ocho lineas, una fila nueva por abajo
	ld a,(0cd2ch)		;048a   ; LINEA por la que va
	ld b,a			;048d
	ld hl,0cd32h		;048e   ; la linea de la ultima fila pintada
	xor (hl)			;0491
	ld (hl),b			;0492
	and 0f8h		;0493
	ret z			;0495
	call siguiente_fila		;0496   ; Prepara las 22 casillas de la fila
	ld a,(0cd2ch)		;0499   ; LINEA por la que va
	add a,0f0h		;049c
	and 0f8h		;049e
	ld l,a			;04a0
	ld h,000h		;04a1   ; el numero, en 16 bits
	sla l		;04a3
	rl h		;04a5
	sla l		;04a7
	rl h		;04a9
	sla l		;04ab
	rl h		;04ad
	sla l		;04af
	rl h		;04b1
	sla l		;04b3
	rl h		;04b5
	sla l		;04b7
	rl h		;04b9
	sla l		;04bb
	rl h		;04bd
	ld de,0001ch		;04bf   ; que casillas 28
	add hl,de			;04c2   ; la entrada que toca
	ld de,0cd34h		;04c3   ; que casillas
	ld b,016h		;04c6   ; cuantas 22
	call 0400ch		;04c8   ; p_pinta_fila: B casillas de DE en HL
	ret			;04cb
siguiente_fila:		; Prepara las 22 casillas de la fila
	ld a,000h		;04cc
	ld b,016h		;04ce
	ld hl,0cd34h		;04d0   ; FILA: las 22 casillas
siguiente_fila_borra:		; La borra
	ld (hl),a			;04d3
	inc hl			;04d4
	djnz siguiente_fila_borra		;04d5   ; hasta acabar
	ld de,0cd34h		;04d7   ; FILA: las 22 casillas
	ld hl,(0cd30h)		;04da   ; por donde va el texto
siguiente_fila_letra:		; Un codigo mas
	ld a,(hl)			;04dd
	cp 0ffh		;04de
	jr nz,e_fin_de_fila		;04e0
	ld a,000h		;04e2   ; FFh: se acabo; la pantalla se queda asi
	ld (0cd2ah),a		;04e4   ; SUBE: en marcha
	ret			;04e7
e_fin_de_fila:		; FEh: fin de la fila
	cp 0feh		;04e8
	jr nz,e_velocidad		;04ea
	inc hl			;04ec
	ld (0cd30h),hl		;04ed   ; por donde va el texto
	ret			;04f0
e_velocidad:		; FDh n: cuadros por linea
	cp 0fdh		;04f1
	jr nz,e_hueco		;04f3
	inc hl			;04f5
	ld a,(hl)			;04f6
	ld (0cd2eh),a		;04f7   ; VELOCIDAD: cuadros por linea
	inc hl			;04fa
	jr siguiente_fila_letra		;04fb
e_hueco:		; 7Eh: cuatro espacios
	cp 07eh		;04fd
	jr nz,e_alfabeto		;04ff
	inc de			;0501
	inc de			;0502
	inc de			;0503
	inc de			;0504
	inc hl			;0505
	jr siguiente_fila_letra		;0506
e_alfabeto:		; 7Ch: cambia de alfabeto
	cp 07ch		;0508
	jr nz,e_musica		;050a
	ld a,(0cd2fh)		;050c   ; ALFABETO
	xor 001h		;050f
	ld (0cd2fh),a		;0511   ; ALFABETO
	inc hl			;0514
	jr siguiente_fila_letra		;0515
e_musica:		; FCh n: musica n
	cp 0fch		;0517
	jr nz,e_letra		;0519
	inc hl			;051b
	push hl			;051c
	push de			;051d
	push bc			;051e
	ld a,(hl)			;051f   ; la musica
	call 04000h		;0520   ; p_musica: Musica A
	pop bc			;0523
	pop de			;0524
	pop hl			;0525
	inc hl			;0526
	jr siguiente_fila_letra		;0527
e_letra:		; Una letra
	push hl			;0529
	push de			;052a
	push bc			;052b
	ld a,(hl)			;052c
	call letra_a_casilla		;052d   ; Que casilla es la letra A, en el alfabeto que toque
	pop bc			;0530
	pop de			;0531
	pop hl			;0532
	ld (de),a			;0533
	inc de			;0534
	inc hl			;0535
	jp siguiente_fila_letra		;0536
paleta:		; La paleta de las letras
	ld hl,00540h		;0539   ; la paleta: Dieciseis colores a tres bytes
	call 04003h		;053c   ; p_paleta_3: Paleta de 16 colores a tres bytes
	ret			;053f

; ----------------------------------------------------------------------
; DATOS p_final: Dieciseis colores a tres bytes
;   0x0540..0x0570  (48 bytes)
DATA_p_final:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0540  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,006h,000h,007h,004h	; 0550  ................
	defb 000h,000h,000h,000h,007h,007h,007h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0560  ................

; ======================================================================
; CODIGO 0x0570..0x058b  (27 bytes)
; ======================================================================


letra_a_casilla:		; Que casilla es la letra A, en el alfabeto que toque
	ld e,a			;0570
	ld a,(0cd2fh)		;0571   ; ALFABETO
	or a			;0574   ; es cero?
	jr z,letra_a_casilla_ya		;0575
	ld a,e			;0577
	cp 0a6h		;0578
	jr c,letra_a_casilla_ya		;057a
	cp 0deh		;057c
	jr nc,letra_a_casilla_ya		;057e
	sub 040h		;0580
	ld e,a			;0582
letra_a_casilla_ya:		; Por la tabla
	ld hl,0058bh		;0583   ; Que casilla es cada letra
	ld d,000h		;0586   ; el numero, en 16 bits
	add hl,de			;0588   ; la entrada que toca
	ld a,(hl)			;0589
	ret			;058a

; ----------------------------------------------------------------------
; DATOS t_letras: Que casilla es cada letra
;   0x058b..0x068b  (256 bytes)
DATA_t_letras:
	defb 000h,001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,00fh	; 058b  ................
	defb 010h,011h,012h,013h,014h,015h,016h,017h,018h,019h,01ah,01bh,01ch,01dh,01eh,01fh	; 059b  ................
	defb 000h,021h,022h,023h,024h,025h,026h,027h,028h,029h,02ah,02bh,02ch,02dh,02eh,02fh	; 05ab  .!"#$%&'()*+,-./
	defb 030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 05bb  0...............
	defb 040h,041h,042h,043h,044h,045h,046h,047h,048h,049h,04ah,04bh,04ch,04dh,04eh,04fh	; 05cb  @ABCDEFGHIJKLMNO
	defb 050h,051h,052h,053h,054h,055h,056h,057h,058h,059h,05ah,05bh,05ch,05dh,05eh,05fh	; 05db  PQRSTUVWXYZ[\]^_
	defb 070h,000h,000h,000h,000h,065h,066h,067h,068h,069h,06ah,06bh,06ch,06dh,06eh,06fh	; 05eb  p....efghijklmno
	defb 070h,071h,072h,073h,074h,075h,076h,077h,078h,079h,07ah,07bh,07ch,07dh,07eh,07fh	; 05fb  pqrstuvwxyz{|}~.
	defb 080h,081h,082h,083h,084h,085h,086h,087h,088h,089h,08ah,08bh,08ch,08dh,08eh,08fh	; 060b  ................
	defb 090h,091h,092h,093h,094h,095h,096h,097h,098h,099h,09ah,09bh,09ch,09dh,09eh,09fh	; 061b  ................
	defb 0a0h,0dfh,062h,063h,0a4h,065h,0a6h,0a7h,068h,069h,06ah,06bh,0ach,0adh,0aeh,0afh	; 062b  ..bc.e..hijk....
	defb 0b0h,0b1h,0b2h,0b3h,0b4h,0b5h,0b6h,0b7h,0b8h,0b9h,0bah,0bbh,0bch,0bdh,0beh,0bfh	; 063b  ................
	defb 0c0h,0c1h,0c2h,0c3h,0c4h,0c5h,0c6h,0c7h,0c8h,0c9h,0cah,0cbh,0cch,0cdh,0ceh,0cfh	; 064b  ................
	defb 0d0h,0d1h,0d2h,0d3h,0d4h,0d5h,0d6h,0d7h,0d8h,0d9h,0dah,0dbh,0dch,0ddh,0deh,0dfh	; 065b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ebh,000h,000h,000h,000h	; 066b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 067b  ................

; ======================================================================
; CODIGO 0x068b..0x06a3  (24 bytes)
; ======================================================================


borra:		; 32 filas vacias
	ld b,020h		;068b   ; cuantas 32
	ld hl,00000h		;068d   ; donde
borra_fila:		; Una mas
	ld de,006a3h		;0690   ; que casillas: Una fila vacia
	push hl			;0693
	push bc			;0694
	ld b,020h		;0695   ; cuantas 32
	call 0400ch		;0697   ; p_pinta_fila: B casillas de DE en HL
	pop bc			;069a
	pop hl			;069b
	ld de,00400h		;069c   ; ocho lineas mas abajo: una fila de casillas
	add hl,de			;069f   ; la entrada que toca
	djnz borra_fila		;06a0   ; hasta acabar
	ret			;06a2

; ----------------------------------------------------------------------
; DATOS t_vacia: Una fila vacia y cuatro ceros
;   0x06a3..0x06c7  (36 bytes)
DATA_t_vacia:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 06a3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 06b3  ................
	defb 000h,000h,000h,000h	; 06c3
