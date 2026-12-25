; ==========================================================================
; Kujaku Ou (Pony Canyon, 1988) para MSX2: SISOFT.COM: los letreros entre la fase 1 y la 2
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x01000


; ======================================================================
; CODIGO 0x1000..0x1037  (55 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Entre la fase 1 y la 2: dos letreros en kanji, el nombre del juego que sube y el subtitulo, "Iwato Shinzoku-hen" =====
; ----------------------------------------------------------------------
escena:		; Un turno
	ld a,(0c807h)		;1000   ; EN_MARCHA: la etapa ya ha empezado
	cp 000h		;1003   ; vale 0?
	jr nz,escena_turno		;1005
	ld a,000h		;1007   ; 0, para ESPERA
	ld (0cd28h),a		;1009   ; ESPERA, en cuadros
	ld (0cd29h),a		;100c
	ld (0cd1fh),a		;100f   ; PASO
	ld a,001h		;1012   ; 1, para EN_MARCHA
	ld (0c807h),a		;1014   ; EN_MARCHA: la etapa ya ha empezado
escena_turno:		; Los siguientes
	call escena_paso		;1017   ; Descuenta la espera, o da el paso
	ret			;101a
escena_paso:		; Descuenta la espera, o da el paso
	ld hl,(0cd28h)		;101b   ; ESPERA, en cuadros
	ld a,l			;101e
	or h			;101f
	jr z,escena_salta		;1020
	dec hl			;1022
	ld (0cd28h),hl		;1023   ; ESPERA, en cuadros
	ret			;1026
escena_salta:		; Por la tabla
	ld a,(0cd1fh)		;1027   ; PASO
	add a,a			;102a   ; dos bytes por entrada
	ld l,a			;102b
	ld h,000h		;102c   ; el numero, en 16 bits
	ld de,01037h		;102e   ; Los cinco pasos
	add hl,de			;1031   ; la entrada que toca
	ld e,(hl)			;1032
	inc hl			;1033
	ld d,(hl)			;1034
	ex de,hl			;1035   ; la direccion de la tabla
	jp (hl)			;1036   ; a la rutina de la tabla

; ----------------------------------------------------------------------
; DATOS t_pasos: Los cinco pasos
;   0x1037..0x1041  (10 bytes)
DATA_t_pasos:
	defb 05fh,010h,0cbh,010h,06fh,010h,098h,014h,041h,010h	; 1037  _...o...A.

; ======================================================================
; CODIGO 0x1041..0x10e0  (159 bytes)
; ======================================================================


s_acaba:		; Paso 4: a la etapa 3, la fase 2
	call 04015h		;1041   ; p_calla: Calla
	call borra		;1044   ; 32 filas vacias
	ld c,008h		;1047   ; el registro del VDP
	ld b,028h		;1049   ; el valor 40
	call 0401bh		;104b   ; p_registro: Registro C del VDP = B
	ld a,003h		;104e   ; 3, para ETAPA
	ld (0c805h),a		;1050   ; ETAPA
	ld a,000h		;1053   ; 0, para CARGADA
	ld (0c806h),a		;1055   ; CARGADA: la etapa esta en memoria
	ld (0c807h),a		;1058   ; EN_MARCHA: la etapa ya ha empezado
	ld (0c808h),a		;105b   ; sin uso conocido
	ret			;105e
s_empieza:		; Paso 0: las variables, a cero
	ld hl,0cd20h		;105f   ; ESPERA, en cuadros
	ld b,008h		;1062
	ld a,000h		;1064
s_empieza_uno:		; Una mas
	ld (hl),a			;1066
	inc hl			;1067
	djnz s_empieza_uno		;1068   ; hasta acabar
	ld hl,0cd1fh		;106a   ; PASO
	inc (hl)			;106d
	ret			;106e
s_prepara:		; Paso 2: prepara la parte que sube
	ld ix,0cd2ah		;106f   ; SUBE: en marcha
	ld (ix+000h),001h		;1073   ; en marcha
	ld (ix+001h),000h		;1077   ; que parte
	ld hl,0cd1fh		;107b   ; PASO
	inc (hl)			;107e
	ret			;107f
pinta_fondo:		; Pinta 32 x 27 casillas de DE
	ld hl,00000h		;1080   ; para principio de la fila
	ld (0caa6h),hl		;1083   ; principio de la fila
	ld (0caa8h),hl		;1086   ; a donde va la casilla
	ld (0caaah),hl		;1089   ; que casilla de la lista
	ld (0caach),de		;108c   ; la lista de casillas
	ld c,01bh		;1090
pinta_fondo_fila:		; Una fila mas
	ld b,020h		;1092
pinta_fondo_casilla:		; Una casilla mas
	ld de,(0caach)		;1094   ; la lista de casillas
	ld hl,(0caaah)		;1098   ; donde
	add hl,de			;109b   ; la entrada que toca
	ld a,(hl)			;109c   ; la casilla
	ld hl,(0caa8h)		;109d   ; donde
	push bc			;10a0
	call 0400fh		;10a1   ; p_pinta_casilla: La casilla A en HL
	pop bc			;10a4
	ld hl,(0caa8h)		;10a5   ; a donde va la casilla
	ld d,000h		;10a8   ; el numero, en 16 bits
	ld e,004h		;10aa
	add hl,de			;10ac
	ld (0caa8h),hl		;10ad   ; a donde va la casilla
	ld hl,(0caaah)		;10b0   ; que casilla de la lista
	inc hl			;10b3
	ld (0caaah),hl		;10b4   ; que casilla de la lista
	djnz pinta_fondo_casilla		;10b7   ; hasta acabar
	ld hl,(0caa6h)		;10b9   ; principio de la fila
	ld de,00400h		;10bc   ; ocho lineas mas abajo: una fila de casillas
	add hl,de			;10bf   ; la entrada que toca
	ld (0caa6h),hl		;10c0   ; principio de la fila
	ld (0caa8h),hl		;10c3   ; a donde va la casilla
	dec c			;10c6
	jp nz,pinta_fondo_fila		;10c7
	ret			;10ca
s_dibujo:		; Paso 1: los dos letreros, que salen letra a letra
	ld a,004h		;10cb   ; 4, para TANDA
	ld (0c890h),a		;10cd   ; TANDA: de que 256 casillas
	ld a,(0cd21h)		;10d0   ; OPCION, o por que dibujo va
	add a,a			;10d3   ; dos bytes por entrada
	ld l,a			;10d4
	ld h,000h		;10d5   ; el numero, en 16 bits
	ld de,010e0h		;10d7   ; Sus cinco partes
	add hl,de			;10da   ; la entrada que toca
	ld e,(hl)			;10db
	inc hl			;10dc
	ld d,(hl)			;10dd
	ex de,hl			;10de   ; la direccion de la tabla
	jp (hl)			;10df   ; a la rutina de la tabla

; ----------------------------------------------------------------------
; DATOS t_dibujo: Sus cinco partes
;   0x10e0..0x10ea  (10 bytes)
DATA_t_dibujo:
	defb 0fah,010h,01ah,011h,032h,011h,049h,011h,0eah,010h	; 10e0  ....2.I...

; ======================================================================
; CODIGO 0x10ea..0x11a5  (187 bytes)
; ======================================================================


s_dibujo_fin:		; Borra y al paso siguiente
	ld hl,011d5h		;10ea   ; Restos
	call borra		;10ed   ; 32 filas vacias
	ld a,001h		;10f0   ; 1, para ESPERA
	ld (0cd28h),a		;10f2   ; ESPERA, en cuadros
	ld hl,0cd1fh		;10f5   ; PASO
	inc (hl)			;10f8
	ret			;10f9
s_dibujo_1:		; Empieza el primero: 47 letras
	call 04006h		;10fa   ; p_apaga: Apaga la pantalla
	ld hl,011d5h		;10fd   ; Restos
	call borra		;1100   ; 32 filas vacias
	call paleta_1		;1103   ; La paleta de los letreros
	call 04009h		;1106   ; p_enciende: Enciende la pantalla
	ld a,001h		;1109   ; 1, para OPCION
	ld (0cd21h),a		;110b   ; OPCION, o por que dibujo va
	ld hl,011e0h		;110e   ; Las 47 letras del primero
	ld (0cd22h),hl		;1111   ; la lista de trozos
	ld a,030h		;1114   ; 48, para cuantos trozos faltan
	ld (0cd24h),a		;1116   ; cuantos trozos faltan
	ret			;1119
s_dibujo_1_trozo:		; Una letra mas
	ld a,(0cd24h)		;111a   ; cuantos trozos faltan
	dec a			;111d   ; uno menos
	ld (0cd24h),a		;111e   ; cuantos trozos faltan
	jr z,s_dibujo_1_fin		;1121
	call trozo		;1123   ; Pinta la letra de la lista, con un ruidito,
	ret			;1126
s_dibujo_1_fin:		; Cien cuadros parado
	ld a,002h		;1127   ; 2, para OPCION
	ld (0cd21h),a		;1129   ; OPCION, o por que dibujo va
	ld a,064h		;112c   ; 100, para ESPERA
	ld (0cd28h),a		;112e   ; ESPERA, en cuadros
	ret			;1131
s_dibujo_2:		; El segundo: 40 letras
	ld hl,011d5h		;1132   ; Restos
	call borra		;1135   ; 32 filas vacias
	ld a,003h		;1138   ; 3, para OPCION
	ld (0cd21h),a		;113a   ; OPCION, o por que dibujo va
	ld hl,01358h		;113d   ; Las 40 del segundo
	ld (0cd22h),hl		;1140   ; la lista de trozos
	ld a,029h		;1143   ; 41, para cuantos trozos faltan
	ld (0cd24h),a		;1145   ; cuantos trozos faltan
	ret			;1148
s_dibujo_2_trozo:		; Una letra mas
	ld a,(0cd24h)		;1149   ; cuantos trozos faltan
	dec a			;114c   ; uno menos
	ld (0cd24h),a		;114d   ; cuantos trozos faltan
	jr z,s_dibujo_2_fin		;1150
	call trozo		;1152   ; Pinta la letra de la lista, con un ruidito,
	ret			;1155
s_dibujo_2_fin:		; Doscientos cuadros parado
	ld a,004h		;1156   ; 4, para OPCION
	ld (0cd21h),a		;1158   ; OPCION, o por que dibujo va
	ld a,0c8h		;115b   ; 200, para ESPERA
	ld (0cd28h),a		;115d   ; ESPERA, en cuadros
	ret			;1160
trozo:		; Pinta la letra de la lista, con un ruidito, y espera 15 cuadros
	ld hl,(0cd22h)		;1161   ; el rectangulo
	call pinta_rectangulo		;1164   ; Ancho, alto, sitio
	ld hl,(0cd22h)		;1167   ; la lista de trozos
	ld de,00008h		;116a
	add hl,de			;116d
	ld (0cd22h),hl		;116e   ; la lista de trozos
	ld a,00ch		;1171   ; el ruido 12
	call 04012h		;1173   ; p_ruido: Ruido A
	ld a,00fh		;1176   ; 15, para ESPERA
	ld (0cd28h),a		;1178   ; ESPERA, en cuadros
	ret			;117b
pinta_rectangulo:		; Ancho, alto, sitio y casillas
	ld b,(hl)			;117c
	inc hl			;117d
	ld c,(hl)			;117e
	inc hl			;117f
	ld e,(hl)			;1180
	inc hl			;1181
	ld d,(hl)			;1182
	inc hl			;1183
	ex de,hl			;1184
pinta_rectangulo_fila:		; Una fila mas
	push hl			;1185
	push de			;1186
	push bc			;1187
	call 0400ch		;1188   ; p_pinta_fila: B casillas de DE en HL
	pop bc			;118b
	pop de			;118c
	ld l,b			;118d
	ld h,000h		;118e   ; el numero, en 16 bits
	add hl,de			;1190   ; la entrada que toca
	ex de,hl			;1191
	pop hl			;1192
	push de			;1193
	ld de,00400h		;1194   ; ocho lineas mas abajo: una fila de casillas
	add hl,de			;1197   ; la entrada que toca
	pop de			;1198
	dec c			;1199
	jp nz,pinta_rectangulo_fila		;119a
	ret			;119d
paleta_1:		; La paleta de los letreros
	ld hl,011a5h		;119e   ; la paleta: Dieciseis colores a tres bytes
	call 04003h		;11a1   ; p_paleta_3: Paleta de 16 colores a tres bytes
	ret			;11a4

; ----------------------------------------------------------------------
; DATOS p_dibujo: Dieciseis colores a tres bytes
;   0x11a5..0x11d5  (48 bytes)
DATA_p_dibujo:
	defb 000h,000h,000h,000h,000h,000h,007h,007h,007h,000h,000h,000h,001h,002h,000h,004h	; 11a5  ................
	defb 003h,000h,003h,002h,000h,004h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 11b5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,005h,006h,007h,007h,007h,007h	; 11c5  ................

; ----------------------------------------------------------------------
; DATOS sobra: Restos: ceros
;   0x11d5..0x11e0  (11 bytes)
DATA_sobra:
	defb 000h,000h,000h,000h,000h,001h,0d4h,000h,000h,000h,0c0h	; 11d5  ...........

; ----------------------------------------------------------------------
; DATOS l_dibujo_1: Las 47 letras del primero: ancho, alto, sitio y cuatro
;   casillas
;   0x11e0..0x1358  (376 bytes)
DATA_l_dibujo_1:
	defb 002h,002h,010h,008h,001h,002h,011h,012h	; 11e0  ........
	defb 002h,002h,018h,008h,003h,004h,013h,014h	; 11e8  ........
	defb 002h,002h,020h,008h,005h,006h,015h,016h	; 11f0  .. .....
	defb 002h,002h,028h,008h,007h,008h,017h,018h	; 11f8  ..(.....
	defb 002h,002h,030h,008h,009h,00ah,019h,01ah	; 1200  ..0.....
	defb 002h,002h,038h,008h,00bh,00ch,01bh,01ch	; 1208  ..8.....
	defb 002h,002h,040h,008h,00dh,00eh,01dh,01eh	; 1210  ..@.....
	defb 002h,002h,048h,008h,00fh,010h,01fh,020h	; 1218  ..H.... 
	defb 002h,002h,010h,018h,021h,022h,031h,032h	; 1220  ....!"12
	defb 002h,002h,018h,018h,023h,024h,033h,034h	; 1228  ....#$34
	defb 002h,002h,020h,018h,025h,026h,035h,000h	; 1230  .. .%&5.
	defb 002h,002h,028h,018h,027h,028h,037h,038h	; 1238  ..(.'(78
	defb 002h,002h,030h,018h,029h,02ah,039h,03ah	; 1240  ..0.)*9:
	defb 002h,002h,038h,018h,02bh,02ch,03bh,03ch	; 1248  ..8.+,;<
	defb 002h,002h,040h,018h,02dh,02eh,03dh,03eh	; 1250  ..@.-.=>
	defb 002h,002h,048h,018h,02fh,030h,03fh,040h	; 1258  ..H./0?@
	defb 002h,002h,050h,018h,0e2h,0e3h,0e4h,0e5h	; 1260  ..P.....
	defb 002h,002h,058h,018h,000h,0bfh,000h,093h	; 1268  ..X.....
	defb 002h,002h,010h,028h,041h,042h,051h,052h	; 1270  ...(ABQR
	defb 002h,002h,018h,028h,043h,044h,053h,054h	; 1278  ...(CDST
	defb 002h,002h,020h,028h,0e6h,0e7h,0e8h,0e9h	; 1280  .. (....
	defb 002h,002h,028h,028h,045h,046h,055h,056h	; 1288  ..((EFUV
	defb 002h,002h,030h,028h,047h,048h,057h,058h	; 1290  ..0(GHWX
	defb 002h,002h,038h,028h,049h,04ah,059h,05ah	; 1298  ..8(IJYZ
	defb 002h,002h,040h,028h,0e2h,0e3h,0e4h,0e5h	; 12a0  ..@(....
	defb 002h,002h,048h,028h,04bh,04ch,05bh,05ch	; 12a8  ..H(KL[\
	defb 002h,002h,050h,028h,04dh,000h,05dh,05eh	; 12b0  ..P(M.]^
	defb 002h,002h,058h,028h,04fh,050h,05fh,060h	; 12b8  ..X(OP_`
	defb 001h,001h,010h,038h,0efh,000h,000h,000h	; 12c0  ...8....
	defb 002h,002h,014h,038h,0eah,0ebh,0ech,0edh	; 12c8  ...8....
	defb 002h,002h,01ch,038h,0eeh,062h,0f1h,0f2h	; 12d0  ...8.b..
	defb 002h,002h,024h,038h,0f3h,0f4h,0f5h,0f6h	; 12d8  ..$8....
	defb 001h,001h,02ch,038h,0efh,000h,000h,000h	; 12e0  ..,8....
	defb 002h,002h,030h,038h,0f7h,0f8h,0f9h,0fah	; 12e8  ..08....
	defb 002h,002h,038h,038h,0fbh,0fch,0fdh,0feh	; 12f0  ..88....
	defb 002h,002h,040h,038h,063h,064h,067h,068h	; 12f8  ..@8cdgh
	defb 002h,002h,048h,038h,065h,066h,069h,06ah	; 1300  ..H8efij
	defb 002h,002h,050h,038h,0e2h,0e3h,0e4h,0e5h	; 1308  ..P8....
	defb 002h,002h,010h,048h,06bh,06ch,074h,075h	; 1310  ...Hkltu
	defb 002h,002h,018h,048h,06dh,06eh,076h,077h	; 1318  ...Hmnvw
	defb 002h,002h,020h,048h,0eeh,0f0h,0f1h,0f2h	; 1320  .. H....
	defb 002h,002h,028h,048h,0fbh,0fch,0fdh,0feh	; 1328  ..(H....
	defb 002h,002h,030h,048h,0f3h,0f4h,0f5h,0f6h	; 1330  ..0H....
	defb 002h,002h,038h,048h,0e6h,0e7h,0e8h,0e9h	; 1338  ..8H....
	defb 002h,002h,040h,048h,06fh,070h,078h,036h	; 1340  ..@Hopx6
	defb 002h,002h,048h,048h,071h,072h,073h,04eh	; 1348  ..HHqrsN
	defb 002h,002h,054h,048h,0bfh,085h,093h,093h	; 1350  ..TH....

; ----------------------------------------------------------------------
; DATOS l_dibujo_2: Las 40 del segundo
;   0x1358..0x1498  (320 bytes)
DATA_l_dibujo_2:
	defb 002h,002h,010h,010h,081h,082h,0e4h,0e5h	; 1358  ........
	defb 002h,002h,018h,010h,083h,084h,091h,092h	; 1360  ........
	defb 002h,002h,020h,010h,02fh,086h,03fh,094h	; 1368  .. ./.?.
	defb 002h,002h,028h,010h,0f7h,0f8h,0f9h,0fah	; 1370  ..(.....
	defb 002h,002h,030h,010h,0eah,0ebh,0ech,0edh	; 1378  ..0.....
	defb 002h,002h,038h,010h,087h,088h,095h,096h	; 1380  ..8.....
	defb 002h,002h,040h,010h,089h,08ah,097h,098h	; 1388  ..@.....
	defb 002h,002h,048h,010h,0f7h,0f8h,0f9h,0fah	; 1390  ..H.....
	defb 002h,002h,050h,010h,08bh,08ch,099h,09ah	; 1398  ..P.....
	defb 002h,002h,058h,010h,0e6h,0e7h,0e8h,0e9h	; 13a0  ..X.....
	defb 002h,002h,060h,010h,08dh,08eh,09bh,09ch	; 13a8  ..`.....
	defb 002h,002h,068h,010h,08fh,090h,09dh,09eh	; 13b0  ..h.....
	defb 002h,002h,010h,020h,09fh,0a0h,0a9h,0aah	; 13b8  ... ....
	defb 002h,002h,018h,020h,0a1h,0a2h,0abh,0ach	; 13c0  ... ....
	defb 002h,002h,020h,020h,0a3h,0a4h,0adh,0aeh	; 13c8  ..  ....
	defb 002h,002h,028h,020h,0eeh,0f0h,0f1h,0f2h	; 13d0  ..( ....
	defb 002h,002h,030h,020h,0fbh,0fch,0fdh,0feh	; 13d8  ..0 ....
	defb 002h,002h,038h,020h,0a5h,0a6h,0afh,0b0h	; 13e0  ..8 ....
	defb 002h,002h,040h,020h,0a7h,0a8h,0b1h,0b2h	; 13e8  ..@ ....
	defb 002h,002h,010h,030h,0b3h,0b4h,0c5h,0c6h	; 13f0  ...0....
	defb 002h,002h,018h,030h,000h,000h,0e1h,000h	; 13f8  ...0....
	defb 002h,002h,020h,030h,0b5h,0b6h,0c7h,0c8h	; 1400  .. 0....
	defb 002h,002h,028h,030h,0b7h,0b8h,0c9h,0cah	; 1408  ..(0....
	defb 002h,002h,030h,030h,0b9h,0bah,0cbh,0cch	; 1410  ..00....
	defb 002h,002h,038h,030h,0e6h,0e7h,0e8h,0e9h	; 1418  ..80....
	defb 002h,002h,040h,030h,0bbh,0bch,0cdh,0ceh	; 1420  ..@0....
	defb 002h,002h,048h,030h,0bdh,0beh,0cfh,0d0h	; 1428  ..H0....
	defb 002h,002h,050h,030h,00dh,0c0h,0d1h,0d2h	; 1430  ..P0....
	defb 002h,002h,058h,030h,0f7h,0f8h,0f9h,0fah	; 1438  ..X0....
	defb 002h,002h,060h,030h,0c1h,0c2h,0d3h,0d4h	; 1440  ..`0....
	defb 002h,002h,068h,030h,00dh,0c4h,0d1h,0d6h	; 1448  ..h0....
	defb 002h,002h,010h,040h,0d7h,0d8h,07ah,07bh	; 1450  ...@..z{
	defb 002h,002h,018h,040h,0c3h,0d5h,0d9h,0dah	; 1458  ...@....
	defb 002h,002h,020h,040h,0e6h,0e7h,0e8h,0e9h	; 1460  .. @....
	defb 002h,002h,028h,040h,07ch,07dh,0dbh,0dch	; 1468  ..(@|}..
	defb 002h,002h,030h,040h,0e2h,0e3h,0e4h,0e5h	; 1470  ..0@....
	defb 002h,002h,038h,040h,07eh,07fh,0ddh,0deh	; 1478  ..8@~...
	defb 002h,002h,040h,040h,080h,070h,0dfh,0e0h	; 1480  ..@@.p..
	defb 002h,002h,048h,040h,0fbh,0fch,0fdh,0feh	; 1488  ..H@....
	defb 001h,002h,050h,040h,0bfh,093h,000h,000h	; 1490  ..P@....

; ======================================================================
; CODIGO 0x1498..0x14ae  (22 bytes)
; ======================================================================


s_sube:		; Paso 3: la parte que sube
	ld a,(0cd2ah)		;1498   ; SUBE: en marcha
	cp 000h		;149b   ; vale 0?
	ret z			;149d
	ld a,(0cd2bh)		;149e   ; PARTE
	add a,a			;14a1   ; dos bytes por entrada
	ld l,a			;14a2
	ld h,000h		;14a3   ; el numero, en 16 bits
	ld de,014aeh		;14a5   ; Sus cuatro partes
	add hl,de			;14a8   ; la entrada que toca
	ld e,(hl)			;14a9
	inc hl			;14aa
	ld d,(hl)			;14ab
	ex de,hl			;14ac   ; la direccion de la tabla
	jp (hl)			;14ad   ; a la rutina de la tabla

; ----------------------------------------------------------------------
; DATOS t_sube: Sus cuatro partes
;   0x14ae..0x14b6  (8 bytes)
DATA_t_sube:
	defb 0b6h,014h,0edh,014h,0f9h,014h,025h,015h	; 14ae  ......%.

; ======================================================================
; CODIGO 0x14b6..0x1530  (122 bytes)
; ======================================================================


u_empieza:		; Paleta, musica 0 y el nombre del juego, "Kujaku Ou" en vertical
	ld a,005h		;14b6   ; 5, para TANDA
	ld (0c890h),a		;14b8   ; TANDA: de que 256 casillas
	ld a,000h		;14bb
	ld b,020h		;14bd
	ld hl,0cd2ah		;14bf   ; SUBE: en marcha
u_empieza_uno:		; Una variable mas a cero
	ld (hl),a			;14c2
	djnz u_empieza_uno		;14c3   ; hasta acabar
	call paleta_2		;14c5   ; La paleta de lo que sube
	ld c,008h		;14c8   ; el registro del VDP
	ld b,02ah		;14ca   ; el valor 42
	call 0401bh		;14cc   ; p_registro: Registro C del VDP = B
	ld a,000h		;14cf   ; la musica
	call 04000h		;14d1   ; p_musica: Musica A
	ld hl,01636h		;14d4   ; "Kujaku Ou", en vertical, fila a fila, con FEh al final de cada
	ld (0cd30h),hl		;14d7   ; por donde va el texto
	ld a,001h		;14da   ; 1, para SUBE
	ld (0cd2ah),a		;14dc   ; SUBE: en marcha
	ld (0cd2bh),a		;14df   ; PARTE
	ld a,0ffh		;14e2   ; 255, para la linea de la ultima fila pintada
	ld (0cd32h),a		;14e4   ; la linea de la ultima fila pintada
	ld a,000h		;14e7   ; 0, para VELOCIDAD
	ld (0cd2eh),a		;14e9   ; VELOCIDAD: cuadros por linea
	ret			;14ec
u_sube:		; Una linea mas
	ld a,005h		;14ed   ; 5, para TANDA
	ld (0c890h),a		;14ef   ; TANDA: de que 256 casillas
	call desplaza_fila		;14f2   ; Cada ocho lineas, una fila nueva de casillas por abajo
	call desplaza		;14f5   ; R#23
	ret			;14f8
u_final:		; La ultima pantalla, entera
	ld a,006h		;14f9   ; 6, para TANDA
	ld (0c890h),a		;14fb   ; TANDA: de que 256 casillas
	call 04006h		;14fe   ; p_apaga: Apaga la pantalla
	ld b,000h		;1501   ; el valor
	ld c,017h		;1503   ; el registro del VDP 23
	call 0401bh		;1505   ; p_registro: Registro C del VDP = B
	ld a,000h		;1508
	ld hl,06a00h		;150a
	ld bc,01000h		;150d
	call 0401eh		;1510   ; p_borra_sprites: BIOS CLRSPR
	ld de,01a64h		;1513   ; las casillas: "Kujaku Ou" con "Iwato Shinzoku-hen"
	call pinta_fondo		;1516   ; Pinta 32 x 27 casillas de DE
	call paleta_3		;1519   ; La de la ultima pantalla
	call 04009h		;151c   ; p_enciende: Enciende la pantalla
	ld a,003h		;151f   ; 3, para PARTE
	ld (0cd2bh),a		;1521   ; PARTE
	ret			;1524
u_espera:		; 3097 cuadros mirandola
	ld hl,00c19h		;1525   ; para ESPERA
	ld (0cd28h),hl		;1528   ; ESPERA, en cuadros
	ld hl,0cd1fh		;152b   ; PASO
	inc (hl)			;152e
	ret			;152f

; ----------------------------------------------------------------------
; DATOS sobra_2: Ceros y unos sueltos
;   0x1530..0x153b  (11 bytes)
DATA_sobra_2:
	defb 000h,000h,000h,000h,000h,001h,000h,001h,000h,000h,0c0h	; 1530  ...........

; ======================================================================
; CODIGO 0x153b..0x15d6  (155 bytes)
; ======================================================================


desplaza:		; R#23: la pantalla sube una linea
	ld a,(0cd2ch)		;153b   ; LINEA por la que va
	ld b,a			;153e   ; el valor
	ld c,017h		;153f   ; R#23: por que linea se empieza a ver
	call 0401bh		;1541   ; p_registro: Registro C del VDP = B
	ld a,(0cd33h)		;1544   ; cuenta de cuadros
	sub 001h		;1547
	ld (0cd33h),a		;1549   ; cuenta de cuadros
	ret nc			;154c
	ld a,(0cd2eh)		;154d   ; VELOCIDAD: cuadros por linea
	ld (0cd33h),a		;1550   ; cuenta de cuadros
	ld hl,(0cd2ch)		;1553   ; LINEA por la que va
	inc hl			;1556
	ld (0cd2ch),hl		;1557   ; LINEA por la que va
	ret			;155a
desplaza_fila:		; Cada ocho lineas, una fila nueva de casillas por abajo
	ld a,(0cd2ch)		;155b   ; LINEA por la que va
	ld b,a			;155e
	ld hl,0cd32h		;155f   ; la linea de la ultima fila pintada
	xor (hl)			;1562
	ld (hl),b			;1563
	and 0f8h		;1564
	ret z			;1566
	call siguiente_fila		;1567   ; Copia las 22 casillas de la fila que toca
	ld a,(0cd2ch)		;156a   ; LINEA por la que va
	add a,0f0h		;156d
	and 0f8h		;156f
	ld l,a			;1571
	ld h,000h		;1572   ; el numero, en 16 bits
	sla l		;1574
	rl h		;1576
	sla l		;1578
	rl h		;157a
	sla l		;157c
	rl h		;157e
	sla l		;1580
	rl h		;1582
	sla l		;1584
	rl h		;1586
	sla l		;1588
	rl h		;158a
	sla l		;158c
	rl h		;158e
	ld de,0001ch		;1590   ; que casillas 28
	add hl,de			;1593   ; la entrada que toca
	ld de,0cd34h		;1594   ; que casillas
	ld b,016h		;1597   ; cuantas 22
	call 0400ch		;1599   ; p_pinta_fila: B casillas de DE en HL
	ret			;159c
siguiente_fila:		; Copia las 22 casillas de la fila que toca
	ld a,000h		;159d
	ld b,016h		;159f
	ld hl,0cd34h		;15a1   ; FILA: las 22 casillas
siguiente_fila_borra:		; La borra
	ld (hl),a			;15a4
	inc hl			;15a5
	djnz siguiente_fila_borra		;15a6   ; hasta acabar
	ld de,0cd34h		;15a8   ; FILA: las 22 casillas
	ld hl,(0cd30h)		;15ab   ; por donde va el texto
siguiente_fila_casilla:		; FEh acaba la fila; FFh, el dibujo
	ld a,(hl)			;15ae
	cp 0ffh		;15af
	jr nz,siguiente_fila_fin		;15b1
	ld a,002h		;15b3   ; 2, para PARTE
	ld (0cd2bh),a		;15b5   ; PARTE
	ret			;15b8
siguiente_fila_fin:		; La proxima vez, la siguiente
	cp 0feh		;15b9
	jr nz,siguiente_fila_pon		;15bb
	inc hl			;15bd
	ld (0cd30h),hl		;15be   ; por donde va el texto
	ret			;15c1
siguiente_fila_pon:		; Una mas
	ld (de),a			;15c2
	inc de			;15c3
	inc hl			;15c4
	jp siguiente_fila_casilla		;15c5
paleta_2:		; La paleta de lo que sube
	ld hl,015d6h		;15c8   ; la paleta: Dieciseis colores a tres bytes
	call 04003h		;15cb   ; p_paleta_3: Paleta de 16 colores a tres bytes
	ret			;15ce
paleta_3:		; La de la ultima pantalla
	ld hl,01606h		;15cf   ; la paleta: Otros dieciseis
	call 04003h		;15d2   ; p_paleta_3: Paleta de 16 colores a tres bytes
	ret			;15d5

; ----------------------------------------------------------------------
; DATOS p_sube: Dieciseis colores a tres bytes
;   0x15d6..0x1606  (48 bytes)
DATA_p_sube:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,003h,000h,006h,000h,000h,006h	; 15d6  ................
	defb 006h,006h,002h,000h,000h,002h,000h,000h,002h,000h,000h,002h,000h,000h,002h,000h	; 15e6  ................
	defb 000h,002h,000h,000h,002h,000h,000h,002h,000h,000h,002h,002h,003h,002h,002h,003h	; 15f6  ................

; ----------------------------------------------------------------------
; DATOS p_final: Otros dieciseis
;   0x1606..0x1636  (48 bytes)
DATA_p_final:
	defb 000h,000h,000h,000h,000h,000h,007h,007h,007h,007h,001h,000h,007h,003h,000h,002h	; 1606  ................
	defb 003h,007h,005h,001h,001h,002h,006h,007h,007h,001h,001h,007h,003h,003h,006h,006h	; 1616  ................
	defb 001h,006h,006h,004h,001h,004h,001h,006h,002h,005h,005h,005h,005h,007h,007h,007h	; 1626  ................

; ----------------------------------------------------------------------
; DATOS m_sube: "Kujaku Ou", en vertical, fila a fila, con FEh al final de
;   cada una
;   0x1636..0x1a64  (1070 bytes)
DATA_m_sube:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,002h,003h,000h,000h,000h	; 1636  ................
	defb 0feh,000h,000h,004h,005h,0b7h,0b7h,0b7h,0b7h,006h,007h,008h,009h,00ah,00bh,000h	; 1646  ................
	defb 000h,0feh,000h,000h,00ch,00dh,0b8h,0b8h,00eh,00fh,010h,011h,000h,0b9h,012h,013h	; 1656  ................
	defb 000h,000h,0feh,000h,000h,000h,000h,000h,014h,015h,016h,017h,000h,000h,0b9h,0bah	; 1666  ................
	defb 000h,000h,000h,0feh,000h,000h,000h,000h,000h,018h,019h,01ah,000h,000h,000h,0b9h	; 1676  ................
	defb 0bah,000h,000h,000h,0feh,000h,000h,000h,000h,000h,01bh,01ch,01dh,000h,000h,01eh	; 1686  ................
	defb 0b9h,0bah,000h,000h,000h,0feh,000h,000h,000h,000h,000h,000h,0b9h,01fh,020h,021h	; 1696  .............. !
	defb 022h,0b9h,0bah,000h,000h,000h,0feh,000h,023h,024h,025h,026h,027h,028h,029h,02ah	; 16a6  ".......#$%&'()*
	defb 000h,000h,0b9h,0bah,000h,000h,000h,0feh,000h,02bh,02ch,02dh,0c6h,0c7h,02eh,0bah	; 16b6  .........+,-....
	defb 000h,000h,000h,0b9h,0bah,000h,000h,000h,0feh,000h,02fh,030h,031h,032h,000h,0b9h	; 16c6  ........../012..
	defb 0bah,000h,000h,000h,0b9h,0bah,000h,000h,000h,0feh,000h,000h,000h,000h,000h,000h	; 16d6  ................
	defb 0b9h,0bah,000h,000h,000h,0b9h,0bah,000h,000h,000h,0feh,000h,000h,000h,000h,000h	; 16e6  ................
	defb 000h,0b9h,0bah,000h,000h,000h,0b9h,0bah,000h,000h,033h,0feh,000h,000h,034h,000h	; 16f6  ..........3...4.
	defb 000h,000h,0b9h,0bah,000h,000h,000h,035h,037h,036h,000h,038h,0feh,000h,000h,039h	; 1706  .......576.8...9
	defb 03ah,000h,03bh,03ch,03dh,000h,000h,000h,03eh,03fh,040h,041h,042h,0feh,000h,000h	; 1716  :.;<=...>?@AB...
	defb 000h,043h,044h,045h,046h,047h,000h,000h,000h,048h,049h,04ah,0cbh,0bah,0feh,000h	; 1726  .CDEFG...HIJ....
	defb 000h,000h,04bh,04ch,0bdh,04dh,04eh,000h,000h,000h,000h,04fh,050h,051h,052h,0feh	; 1736  ..KL.MN....OPQR.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1746  ................
	defb 0feh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1756  ................
	defb 000h,0feh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1766  ................
	defb 000h,000h,0feh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1776  ................
	defb 000h,000h,000h,0feh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1786  ................
	defb 000h,000h,000h,000h,0feh,000h,000h,000h,000h,000h,000h,000h,053h,054h,055h,000h	; 1796  ............STU.
	defb 000h,000h,000h,000h,000h,0feh,000h,000h,000h,000h,053h,054h,055h,056h,057h,058h	; 17a6  ..........STUVWX
	defb 000h,059h,05ah,05bh,000h,000h,0feh,000h,000h,000h,000h,05ch,05dh,05eh,000h,0b9h	; 17b6  .YZ[.......\]^..
	defb 0bah,000h,000h,05fh,060h,061h,000h,0feh,000h,000h,000h,000h,062h,063h,064h,000h	; 17c6  ..._`a......bcd.
	defb 0b9h,0bah,000h,065h,066h,067h,068h,000h,0feh,000h,000h,000h,069h,06ah,06bh,000h	; 17d6  ...efgh.....ijk.
	defb 000h,0b9h,0bah,06ch,06dh,06eh,06fh,070h,000h,0feh,000h,000h,000h,000h,000h,000h	; 17e6  ...lmnop........
	defb 071h,072h,073h,074h,075h,0bbh,000h,000h,000h,000h,0feh,000h,000h,000h,000h,000h	; 17f6  qrstu...........
	defb 000h,000h,076h,077h,0bch,0bbh,000h,000h,000h,000h,000h,0feh,000h,000h,000h,000h	; 1806  ..vw............
	defb 000h,0beh,0bfh,0c0h,0bch,078h,079h,000h,000h,000h,000h,000h,0feh,000h,000h,000h	; 1816  .....xy.........
	defb 0beh,0bfh,0c0h,0c6h,0c7h,0c8h,07ah,07bh,000h,000h,07ch,000h,000h,0feh,000h,0beh	; 1826  ......z{..|.....
	defb 0bfh,0c0h,0c6h,083h,07dh,07eh,07eh,07fh,080h,07eh,07eh,081h,082h,000h,0feh,084h	; 1836  ....}~~..~~.....
	defb 085h,086h,087h,088h,0b9h,0cah,0b8h,0b8h,0c9h,0cah,0b8h,0b8h,089h,08ah,000h,0feh	; 1846  ................
	defb 000h,000h,000h,000h,000h,0b9h,0c4h,0c1h,0c1h,0c5h,0c4h,0c1h,0c1h,081h,082h,000h	; 1856  ................
	defb 0feh,000h,000h,000h,000h,000h,0b9h,0cah,0b8h,0b8h,0c9h,0cah,0b8h,0b8h,089h,08ah	; 1866  ................
	defb 000h,0feh,000h,000h,000h,000h,000h,0b9h,0c4h,0c1h,0c1h,0c5h,0c4h,0c1h,0c1h,081h	; 1876  ................
	defb 082h,000h,0feh,000h,000h,000h,000h,000h,0b9h,0cah,0b8h,0b8h,0c9h,0cah,0b8h,0b8h	; 1886  ................
	defb 08bh,08ch,000h,0feh,000h,000h,000h,000h,000h,08dh,0c4h,0c1h,0c1h,0c5h,0c4h,0c1h	; 1896  ................
	defb 0c1h,08eh,08fh,090h,0feh,000h,000h,000h,000h,091h,092h,093h,0b8h,0b8h,0b8h,0b8h	; 18a6  ................
	defb 0b8h,0b8h,094h,095h,096h,0feh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 18b6  ................
	defb 000h,000h,000h,000h,000h,000h,0feh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 18c6  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0feh,000h,000h,000h,000h,000h,000h,000h,000h	; 18d6  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0feh,000h,000h,000h,000h,000h,000h,000h	; 18e6  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0feh,000h,000h,000h,000h,000h,000h	; 18f6  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0feh,000h,000h,097h,000h,000h	; 1906  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,098h,000h,000h,0feh,000h,000h,099h	; 1916  ................
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,09ah,09bh,000h,0feh,000h	; 1926  ................
	defb 000h,09ch,09dh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,09eh,000h	; 1936  ................
	defb 0feh,000h,000h,000h,09fh,000h,000h,000h,0a0h,0a1h,0a2h,000h,000h,000h,000h,000h	; 1946  ................
	defb 0a3h,000h,0feh,000h,000h,000h,000h,000h,000h,000h,000h,0a4h,0a5h,000h,000h,000h	; 1956  ................
	defb 000h,000h,000h,000h,0feh,000h,000h,000h,000h,000h,000h,000h,000h,0b9h,0bah,000h	; 1966  ................
	defb 000h,000h,000h,000h,000h,000h,0feh,000h,000h,000h,097h,000h,000h,000h,000h,0b9h	; 1976  ................
	defb 0bah,000h,000h,000h,098h,000h,000h,000h,0feh,000h,000h,000h,099h,0c1h,0c1h,0c1h	; 1986  ................
	defb 0c1h,0c5h,0c4h,0c1h,0c1h,0c1h,09ah,09bh,000h,000h,0feh,000h,000h,000h,09ch,09dh	; 1996  ................
	defb 0bdh,0bdh,0bdh,0c2h,0c3h,0bdh,0bdh,0bdh,0bdh,09eh,000h,000h,0feh,000h,000h,000h	; 19a6  ................
	defb 000h,09fh,000h,000h,000h,0b9h,0bah,000h,000h,000h,000h,0a3h,000h,000h,0feh,000h	; 19b6  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0b9h,0bah,000h,000h,000h,000h,000h,000h,000h	; 19c6  ................
	defb 0feh,000h,000h,000h,000h,000h,000h,000h,000h,0b9h,0bah,000h,000h,000h,000h,000h	; 19d6  ................
	defb 000h,000h,0feh,000h,000h,000h,000h,000h,000h,000h,000h,0b9h,0bah,000h,000h,000h	; 19e6  ................
	defb 000h,000h,000h,000h,0feh,000h,0a6h,0a7h,000h,000h,000h,000h,000h,0b9h,0bah,000h	; 19f6  ................
	defb 000h,000h,000h,0a8h,0a9h,000h,0feh,000h,0aah,0abh,0c1h,0c1h,0c1h,0c1h,0c1h,0c5h	; 1a06  ................
	defb 0c4h,0c1h,0c1h,0c1h,0c1h,0ach,0adh,0aeh,0feh,000h,0afh,0b0h,0cbh,0cbh,0cbh,0cbh	; 1a16  ................
	defb 0cbh,0cbh,0cbh,0cbh,0cbh,0cbh,0cbh,0cbh,0cbh,0b1h,0feh,000h,000h,0b2h,0b3h,0b4h	; 1a26  ................
	defb 0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b5h,0b6h,0feh,0feh,0feh,0feh	; 1a36  ................
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; 1a46  ................
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0ffh	; 1a56  ..............

; ----------------------------------------------------------------------
; DATOS m_final: "Kujaku Ou" con "Iwato Shinzoku-hen" (la parte del clan
;   divino Iwato) encima: 28 filas de 32 casillas
;   0x1a64..0x1de4  (896 bytes)
DATA_m_final:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1a64  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1a84  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1aa4  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1ac4  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1ae4  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1b04  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,002h,000h,000h,000h,000h,000h,000h,003h,004h,000h,000h,000h,000h,000h,005h,006h,000h,000h,000h,000h,007h,000h,000h,000h	; 1b24  ................................
	defb 000h,000h,000h,008h,009h,00ah,00bh,00ch,00dh,00eh,000h,000h,000h,00fh,010h,011h,012h,013h,014h,000h,000h,000h,015h,016h,099h,099h,099h,099h,017h,018h,000h,000h	; 1b44  ................................
	defb 000h,000h,000h,019h,01ah,01bh,01ch,01dh,098h,000h,000h,000h,000h,01eh,01fh,020h,021h,022h,023h,024h,000h,000h,000h,025h,000h,028h,029h,000h,026h,027h,000h,000h	; 1b64  ............... !"#$...%.().&'..
	defb 000h,000h,000h,000h,02ah,02bh,02ch,000h,098h,000h,000h,000h,02dh,02eh,02fh,030h,031h,032h,000h,000h,000h,000h,000h,000h,000h,09ah,09bh,000h,000h,000h,000h,000h	; 1b84  ....*+,.....-./012..............
	defb 000h,000h,033h,034h,035h,036h,037h,000h,06ah,06bh,06ch,06dh,06eh,06fh,070h,071h,072h,073h,074h,075h,076h,077h,078h,038h,039h,03ah,03bh,03ch,03dh,000h,000h,000h	; 1ba4  ..34567.jklmnopqrstuvwx89:;<=...
	defb 000h,000h,03eh,03fh,040h,041h,000h,000h,079h,07ah,07bh,07ch,07dh,07eh,07fh,080h,081h,082h,083h,084h,085h,086h,087h,042h,043h,044h,045h,046h,047h,000h,000h,000h	; 1bc4  ..>?@A..yz{|}~.........BCDEFG...
	defb 000h,000h,000h,000h,000h,098h,000h,000h,088h,089h,08ah,08bh,08ch,08ch,08eh,08fh,090h,091h,092h,093h,094h,095h,096h,08dh,000h,09ah,09bh,000h,000h,000h,000h,000h	; 1be4  ................................
	defb 000h,000h,000h,048h,049h,098h,000h,000h,04ah,04bh,000h,000h,000h,000h,04ch,04dh,04eh,04fh,050h,000h,000h,000h,051h,000h,000h,09ah,09bh,000h,052h,053h,000h,000h	; 1c04  ...HI...JK....LMNOP...Q.....RS..
	defb 000h,000h,000h,000h,054h,055h,000h,000h,056h,057h,000h,000h,000h,000h,058h,059h,05ah,05bh,05ch,000h,000h,000h,05dh,097h,097h,05fh,060h,097h,061h,05eh,000h,000h	; 1c24  ....TU..VW....XYZ[\...].._`.a^..
	defb 000h,000h,000h,000h,062h,063h,000h,000h,000h,000h,000h,000h,000h,000h,065h,064h,000h,000h,025h,000h,000h,000h,066h,067h,09ch,09ch,09ch,09ch,068h,069h,000h,000h	; 1c44  ....bc........ed..%...fg....hi..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1c64  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1c84  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1ca4  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1cc4  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1ce4  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1d04  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1d24  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1d44  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1d64  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1d84  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1da4  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1dc4  ................................

; ======================================================================
; CODIGO 0x1de4..0x1dfc  (24 bytes)
; ======================================================================


borra:		; 32 filas vacias
	ld b,020h		;1de4   ; cuantas 32
	ld hl,00000h		;1de6   ; donde
borra_fila:		; Una mas
	ld de,01dfch		;1de9   ; que casillas: Una fila vacia
	push hl			;1dec
	push bc			;1ded
	ld b,020h		;1dee   ; cuantas 32
	call 0400ch		;1df0   ; p_pinta_fila: B casillas de DE en HL
	pop bc			;1df3
	pop hl			;1df4
	ld de,00400h		;1df5   ; ocho lineas mas abajo: una fila de casillas
	add hl,de			;1df8   ; la entrada que toca
	djnz borra_fila		;1df9   ; hasta acabar
	ret			;1dfb

; ----------------------------------------------------------------------
; DATOS t_vacia: Una fila vacia y cuatro ceros
;   0x1dfc..0x1e20  (36 bytes)
DATA_t_vacia:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1dfc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1e0c  ................
	defb 000h,000h,000h,000h	; 1e1c
