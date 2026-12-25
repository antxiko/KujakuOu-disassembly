; ==========================================================================
; Kujaku Ou (Pony Canyon, 1988) para MSX2: TISOFT.COM: el titulo
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x01000


; ======================================================================
; CODIGO 0x1000..0x1042  (66 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== El titulo =====
; ----------------------------------------------------------------------
titulo:		; Un turno del titulo
	ld a,(0c807h)		;1000   ; EN_MARCHA: la etapa ya ha empezado
	cp 000h		;1003   ; vale 0?
	jr nz,titulo_turno		;1005
	ld a,000h		;1007   ; 0, para ESPERA
	ld (0cd20h),a		;1009   ; ESPERA, en cuadros
	ld (0cd21h),a		;100c   ; OPCION, o por que dibujo va
	ld (0cd1fh),a		;100f   ; PASO
	ld a,001h		;1012   ; 1, para EN_MARCHA
	ld (0c807h),a		;1014   ; EN_MARCHA: la etapa ya ha empezado
titulo_turno:		; Si se aprieta el boton antes de tiempo, salta la presentacion
	ld a,004h		;1017   ; las letras, de la tanda 4
	ld (0c890h),a		;1019   ; TANDA: de que 256 casillas
	ld a,(0cd1fh)		;101c   ; PASO
	cp 007h		;101f   ; vale 7?
	jr nc,titulo_paso		;1021
	call salta_presentacion		;1023   ; Con el boton, al letrero
titulo_paso:		; Descuenta la espera, o da el paso que toca
	ld a,(0cd20h)		;1026   ; ESPERA, en cuadros
	cp 000h		;1029   ; vale 0?
	jr z,titulo_salta		;102b
	dec a			;102d   ; uno menos
	ld (0cd20h),a		;102e   ; ESPERA, en cuadros
	ret			;1031
titulo_salta:		; Por la tabla
	ld a,(0cd1fh)		;1032   ; PASO
	add a,a			;1035   ; dos bytes por entrada
	ld l,a			;1036
	ld h,000h		;1037   ; el numero, en 16 bits
	ld de,01042h		;1039   ; Los catorce pasos
	add hl,de			;103c   ; la entrada que toca
	ld e,(hl)			;103d
	inc hl			;103e
	ld d,(hl)			;103f
	ex de,hl			;1040   ; la direccion de la tabla
	jp (hl)			;1041   ; a la rutina de la tabla

; ----------------------------------------------------------------------
; DATOS t_pasos: Los catorce pasos
;   0x1042..0x105e  (28 bytes)
DATA_t_pasos:
	defb 078h,010h,09dh,010h,0b3h,010h,0c7h,010h,0ddh,010h,0e6h,010h,000h,011h,059h,011h	; 1042  x.............Y.
	defb 079h,011h,085h,011h,0a3h,011h,0c4h,011h,0d7h,011h,05eh,010h	; 1052  y.........^.

; ======================================================================
; CODIGO 0x105e..0x1120  (194 bytes)
; ======================================================================


t_acaba:		; Paso 13: a la etapa 1
	call 04006h		;105e   ; p_apaga: Apaga la pantalla
	call 04015h		;1061   ; p_calla: Calla
	call 04018h		;1064   ; p_borra_pantalla: Borra la pantalla
	ld a,001h		;1067   ; 1, para ETAPA
	ld (0c805h),a		;1069   ; ETAPA
	ld a,000h		;106c   ; 0, para CARGADA
	ld (0c806h),a		;106e   ; CARGADA: la etapa esta en memoria
	ld (0c807h),a		;1071   ; EN_MARCHA: la etapa ya ha empezado
	ld (0c808h),a		;1074   ; sin uso conocido
	ret			;1077
t_empieza:		; Paso 0: el templo de noche
	call 04006h		;1078   ; p_apaga: Apaga la pantalla
	ld de,0139dh		;107b   ; las casillas: El templo, el camino
	call pinta_fondo		;107e   ; La pantalla
	ld a,000h		;1081   ; cual
	call paleta		;1083   ; Una de las cinco paletas
	call 04009h		;1086   ; p_enciende: Enciende la pantalla
	ld a,000h		;1089   ; 0, para RAYO
	ld (0ce23h),a		;108b   ; RAYO: en marcha
	ld (0ce24h),a		;108e   ; cual
	ld (0ce25h),a		;1091   ; su cuenta
	call siguiente_paso		;1094   ; El paso que viene, sin espera
	ld a,064h		;1097   ; 100, para ESPERA
	ld (0cd20h),a		;1099   ; ESPERA, en cuadros
	ret			;109c
t_rayo_1:		; Paso 1: el primer rayo, con su ruido
	ld a,001h		;109d   ; el ruido
	call 04012h		;109f   ; p_ruido: Ruido A
	ld a,001h		;10a2   ; 1, para RAYO
	ld (0ce23h),a		;10a4   ; RAYO: en marcha
	ld (0ce24h),a		;10a7   ; cual
	ld a,000h		;10aa   ; 0, para su cuenta
	ld (0ce25h),a		;10ac   ; su cuenta
	call siguiente_paso		;10af   ; El paso que viene, sin espera
	ret			;10b2
t_rayo_1_espera:		; Paso 2: hasta que acabe
	ld a,(0ce23h)		;10b3   ; RAYO: en marcha
	cp 001h		;10b6   ; vale 1?
	ret z			;10b8
t_oscuro:		; Otra vez de noche; 200 cuadros
	ld a,000h		;10b9   ; cual
	call paleta		;10bb   ; Una de las cinco paletas
	call siguiente_paso		;10be   ; El paso que viene, sin espera
	ld a,0c8h		;10c1   ; 200, para ESPERA
	ld (0cd20h),a		;10c3   ; ESPERA, en cuadros
	ret			;10c6
t_rayo_2:		; Paso 3: el segundo
	ld a,001h		;10c7   ; el ruido
	call 04012h		;10c9   ; p_ruido: Ruido A
	ld a,001h		;10cc   ; 1, para RAYO
	ld (0ce23h),a		;10ce   ; RAYO: en marcha
	ld a,000h		;10d1   ; 0, para cual
	ld (0ce24h),a		;10d3   ; cual
	ld (0ce25h),a		;10d6   ; su cuenta
	call siguiente_paso		;10d9   ; El paso que viene, sin espera
	ret			;10dc
t_rayo_2_espera:		; Paso 4
	ld a,(0ce23h)		;10dd   ; RAYO: en marcha
	cp 001h		;10e0   ; vale 1?
	ret z			;10e2
	jp t_oscuro		;10e3
t_arde:		; Paso 5: el templo en llamas
	ld hl,017bdh		;10e6   ; el rectangulo: "Kujaku Ou", con sus tres circulos
	call pinta_rectangulo		;10e9   ; Un rectangulo de casillas
	ld hl,016fdh		;10ec   ; el rectangulo: Las llamas, primer dibujo
	call pinta_rectangulo		;10ef   ; Un rectangulo de casillas
	ld a,003h		;10f2   ; cual
	call paleta		;10f4   ; Una de las cinco paletas
	call siguiente_paso		;10f7   ; El paso que viene, sin espera
	ld a,00ah		;10fa   ; 10, para ESPERA
	ld (0cd20h),a		;10fc   ; ESPERA, en cuadros
	ret			;10ff
t_llamas:		; Paso 6: veinte dibujos de las llamas, uno cada cinco cuadros
	ld a,005h		;1100   ; 5, para ESPERA
	ld (0cd20h),a		;1102   ; ESPERA, en cuadros
	ld a,(0cd21h)		;1105   ; OPCION, o por que dibujo va
	inc a			;1108   ; uno mas
	ld (0cd21h),a		;1109   ; OPCION, o por que dibujo va
	cp 014h		;110c
	jp z,llamas_fin		;110e
	and 00fh		;1111
	add a,a			;1113   ; dos bytes por entrada
	ld l,a			;1114
	ld h,000h		;1115   ; el numero, en 16 bits
	ld de,01120h		;1117   ; En que orden salen los tres dibujos
	add hl,de			;111a   ; la entrada que toca
	ld e,(hl)			;111b
	inc hl			;111c
	ld d,(hl)			;111d
	ex de,hl			;111e   ; la direccion de la tabla
	jp (hl)			;111f   ; a la rutina de la tabla

; ----------------------------------------------------------------------
; DATOS t_llamas_orden: En que orden salen los tres dibujos
;   0x1120..0x1140  (32 bytes)
DATA_t_llamas_orden:
	defb 040h,011h,047h,011h,04eh,011h,040h,011h,047h,011h,04eh,011h,040h,011h,040h,011h	; 1120  @.G.N.@.G.N.@.@.
	defb 047h,011h,04eh,011h,040h,011h,047h,011h,04eh,011h,047h,011h,040h,011h,04eh,011h	; 1130  G.N.@.G.N.G.@.N.

; ======================================================================
; CODIGO 0x1140..0x1278  (312 bytes)
; ======================================================================


llama_1:		; El primero
	ld hl,016fdh		;1140   ; el rectangulo: Las llamas, primer dibujo
	call pinta_rectangulo		;1143   ; Un rectangulo de casillas
	ret			;1146
llama_2:		; El segundo
	ld hl,0176dh		;1147   ; el rectangulo: El segundo
	call pinta_rectangulo		;114a   ; Un rectangulo de casillas
	ret			;114d
llama_3:		; El tercero
	ld hl,01795h		;114e   ; el rectangulo: El tercero
	call pinta_rectangulo		;1151   ; Un rectangulo de casillas
	ret			;1154
llamas_fin:		; Ya estan los veinte
	call siguiente_paso		;1155   ; El paso que viene, sin espera
	ret			;1158
t_letrero:		; Paso 7: el nombre, "PUSH START" y los derechos; la musica 0
	ld a,004h		;1159   ; cual
	call paleta		;115b   ; Una de las cinco paletas
	ld a,000h		;115e   ; la musica
	call 04000h		;1160   ; p_musica: Musica A
	ld hl,0190bh		;1163   ; el rectangulo: "PUSH START"
	call pinta_rectangulo		;1166   ; Un rectangulo de casillas
	ld hl,01919h		;1169   ; el rectangulo: "
	call pinta_rectangulo		;116c   ; Un rectangulo de casillas
	ld hl,01932h		;116f   ; el rectangulo: "PRESENTED BY PONY CANYON INC
	call pinta_rectangulo		;1172   ; Un rectangulo de casillas
	call siguiente_paso		;1175   ; El paso que viene, sin espera
	ret			;1178
t_boton:		; Paso 8: espera el boton
	ld a,(0c801h)		;1179   ; PULSADOS: lo que se acaba de apretar
	and 010h		;117c   ; el primer boton
	jr nz,t_boton_ya		;117e
	ret			;1180
t_boton_ya:		; Siguiente
	call siguiente_paso		;1181   ; El paso que viene, sin espera
	ret			;1184
t_velocidad:		; Paso 9: "Velocidad de los mensajes: Normal / Rapido"
	call borra_letreros		;1185   ; Las tres lineas de abajo, con la hierba
	ld hl,01954h		;1188   ; el rectangulo: "Messeji supido"
	call pinta_rectangulo		;118b   ; Un rectangulo de casillas
	ld hl,01962h		;118e   ; el rectangulo: "Futsu"
	call pinta_rectangulo		;1191   ; Un rectangulo de casillas
	ld hl,0196ah		;1194   ; el rectangulo: "Hayai"
	call pinta_rectangulo		;1197   ; Un rectangulo de casillas
	ld a,000h		;119a   ; 0, para TRUCO
	ld (0ce26h),a		;119c   ; TRUCO: cuantas van
	call siguiente_paso		;119f   ; El paso que viene, sin espera
	ret			;11a2
t_velocidad_elige:		; Paso 10: elige, y mira si se hace el truco de las teclas
	call mueve_flecha		;11a3   ; Arriba o abajo
	call truco		;11a6   ; Espera la primera, la segunda o la tercera
	ld a,(0c801h)		;11a9   ; PULSADOS: lo que se acaba de apretar
	and 010h		;11ac   ; el primer boton
	jr nz,t_velocidad_ya		;11ae
	ret			;11b0
t_velocidad_ya:		; DEPRISA vale 0 con "Normal" y FFh con "Rapido"
	ld a,(0cd21h)		;11b1   ; OPCION, o por que dibujo va
	sub 001h		;11b4
	xor 0ffh		;11b6
	ld (0c809h),a		;11b8   ; DEPRISA: los mensajes, el doble de rapidos
	call siguiente_paso		;11bb   ; El paso que viene, sin espera
	ld a,01eh		;11be   ; 30, para ESPERA
	ld (0cd20h),a		;11c0   ; ESPERA, en cuadros
	ret			;11c3
t_partida:		; Paso 11: "Empezar / Continuar"
	call borra_letreros		;11c4   ; Las tres lineas de abajo, con la hierba
	ld hl,01972h		;11c7   ; el rectangulo: "Hajimete"
	call pinta_rectangulo		;11ca   ; Un rectangulo de casillas
	ld hl,0197bh		;11cd   ; el rectangulo: "Tsuzuki"
	call pinta_rectangulo		;11d0   ; Un rectangulo de casillas
	call siguiente_paso		;11d3   ; El paso que viene, sin espera
	ret			;11d6
t_partida_elige:		; Paso 12: elige
	call mueve_flecha		;11d7   ; Arriba o abajo
	ld a,(0c801h)		;11da   ; PULSADOS: lo que se acaba de apretar
	and 010h		;11dd   ; el primer boton
	jr nz,t_partida_ya		;11df
	ret			;11e1
t_partida_ya:		; 1: continuar
	ld a,(0cd21h)		;11e2   ; OPCION, o por que dibujo va
	ld (0c80ah),a		;11e5   ; CONTINUAR: se ha elegido la partida guardada
	call siguiente_paso		;11e8   ; El paso que viene, sin espera
	ld a,01eh		;11eb   ; 30, para ESPERA
	ld (0cd20h),a		;11ed   ; ESPERA, en cuadros
	ret			;11f0
salta_presentacion:		; Con el boton, al letrero
	ld a,(0c800h)		;11f1   ; BOTONES: lo que hay apretado
	and 010h		;11f4
	ret z			;11f6
	ld a,000h		;11f7   ; 0, para RAYO
	ld (0ce23h),a		;11f9   ; RAYO: en marcha
	ld (0ce24h),a		;11fc   ; cual
	ld (0ce25h),a		;11ff   ; su cuenta
	ld hl,017bdh		;1202   ; el rectangulo: "Kujaku Ou", con sus tres circulos
	call pinta_rectangulo		;1205   ; Un rectangulo de casillas
	ld hl,016fdh		;1208   ; el rectangulo: Las llamas, primer dibujo
	call pinta_rectangulo		;120b   ; Un rectangulo de casillas
	ld a,003h		;120e   ; cual
	call paleta		;1210   ; Una de las cinco paletas
	ld a,000h		;1213   ; 0, para ESPERA
	ld (0cd20h),a		;1215   ; ESPERA, en cuadros
	ld a,007h		;1218   ; 7, para PASO
	ld (0cd1fh),a		;121a   ; PASO
	ret			;121d
borra_letreros:		; Las tres lineas de abajo, con la hierba
	ld hl,018c1h		;121e   ; el rectangulo: La hierba de debajo de "PUSH START"
	call pinta_rectangulo		;1221   ; Un rectangulo de casillas
	ld hl,018cfh		;1224   ; el rectangulo: La de la linea de los derechos
	call pinta_rectangulo		;1227   ; Un rectangulo de casillas
	ld hl,018e9h		;122a   ; el rectangulo: La de la ultima
	call pinta_rectangulo		;122d   ; Un rectangulo de casillas
borra_letreros_sale:		; Hecho
	ret			;1230
mueve_flecha:		; Arriba o abajo: cambia entre las dos
	ld a,(0c801h)		;1231   ; PULSADOS: lo que se acaba de apretar
	and 003h		;1234   ; arriba o abajo
	jr nz,mueve_flecha_ya		;1236
	jr pinta_flecha		;1238
mueve_flecha_ya:		; La cambia
	ld a,(0cd21h)		;123a   ; OPCION, o por que dibujo va
	xor 001h		;123d
	ld (0cd21h),a		;123f   ; OPCION, o por que dibujo va
pinta_flecha:		; La flecha, en la que toca
	ld a,(0cd21h)		;1242   ; OPCION, o por que dibujo va
	cp 001h		;1245   ; vale 1?
	jr z,pinta_flecha_abajo		;1247
	ld hl,05838h		;1249   ; donde
	ld a,0f5h		;124c   ; la casilla 245
	call 0400fh		;124e   ; p_pinta_casilla: La casilla A en HL
	ld hl,06038h		;1251   ; donde
	ld a,0f4h		;1254   ; la casilla 244
	call 0400fh		;1256   ; p_pinta_casilla: La casilla A en HL
	ret			;1259
pinta_flecha_abajo:		; En la de abajo
	ld hl,05838h		;125a   ; donde
	ld a,0f4h		;125d   ; la casilla 244
	call 0400fh		;125f   ; p_pinta_casilla: La casilla A en HL
	ld hl,06038h		;1262   ; donde
	ld a,0f5h		;1265   ; la casilla 245
	call 0400fh		;1267   ; p_pinta_casilla: La casilla A en HL
	ret			;126a
paleta:		; Una de las cinco paletas
	add a,a			;126b   ; dos bytes por entrada
	ld l,a			;126c
	ld h,000h		;126d   ; el numero, en 16 bits
	ld de,01278h		;126f   ; Sus rutinas
	add hl,de			;1272   ; la entrada que toca
	ld e,(hl)			;1273
	inc hl			;1274
	ld d,(hl)			;1275
	ex de,hl			;1276   ; la direccion de la tabla
	jp (hl)			;1277   ; a la rutina de la tabla

; ----------------------------------------------------------------------
; DATOS t_paletas: Sus rutinas
;   0x1278..0x1282  (10 bytes)
DATA_t_paletas:
	defb 082h,012h,090h,012h,09eh,012h,0ach,012h,0bah,012h	; 1278  ..........

; ======================================================================
; CODIGO 0x1282..0x12cf  (77 bytes)
; ======================================================================


paleta_noche:		; La noche, entera
	ld hl,012cfh		;1282   ; Dieciseis colores a tres bytes
	ld de,0caaeh		;1285   ; la paleta que se esta preparando
	ld bc,00030h		;1288
	ldir		;128b   ; la copia
	jp paleta_pon		;128d
paleta_rayo_1:		; Colores 11 a 13
	ld hl,012ffh		;1290   ; Tres colores
	ld de,0cacfh		;1293   ; su color 11
	ld bc,00009h		;1296
	ldir		;1299   ; la copia
	jp paleta_pon		;129b
paleta_rayo_2:		; Colores 8 a 10
	ld hl,012ffh		;129e   ; Tres colores
	ld de,0cac6h		;12a1   ; su color 8
	ld bc,00009h		;12a4
	ldir		;12a7   ; la copia
	jp paleta_pon		;12a9
paleta_llamas:		; Colores 8 a 13
	ld hl,01308h		;12ac   ; Seis
	ld de,0cac6h		;12af   ; su color 8
	ld bc,00012h		;12b2
	ldir		;12b5   ; la copia
	jp paleta_pon		;12b7
paleta_letras:		; Colores 2 y 3
	ld hl,0131ah		;12ba   ; Dos
	ld de,0cab4h		;12bd   ; su color 2
	ld bc,00006h		;12c0
	ldir		;12c3   ; la copia
	jp paleta_pon		;12c5
paleta_pon:		; Al VDP
	ld hl,0caaeh		;12c8   ; la paleta
	call 04003h		;12cb   ; p_paleta_3: Paleta de 16 colores a tres bytes
	ret			;12ce

; ----------------------------------------------------------------------
; DATOS p_noche: Dieciseis colores a tres bytes
;   0x12cf..0x12ff  (48 bytes)
DATA_p_noche:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,002h,000h,004h	; 12cf  ................
	defb 003h,000h,003h,002h,000h,004h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 12df  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,005h,006h,007h,007h,007h,007h	; 12ef  ................

; ----------------------------------------------------------------------
; DATOS p_rayo: Tres colores
;   0x12ff..0x1308  (9 bytes)
DATA_p_rayo:
	defb 007h,007h,007h,007h,007h,002h,007h,005h,000h	; 12ff  .........

; ----------------------------------------------------------------------
; DATOS p_llamas: Seis
;   0x1308..0x131a  (18 bytes)
DATA_p_llamas:
	defb 007h,005h,000h,007h,007h,002h,007h,001h,000h,007h,005h,000h,007h,007h,002h,000h	; 1308  ................
	defb 000h,000h	; 1318

; ----------------------------------------------------------------------
; DATOS p_letras: Dos
;   0x131a..0x1320  (6 bytes)
DATA_p_letras:
	defb 007h,007h,007h,007h,001h,000h	; 131a

; ======================================================================
; CODIGO 0x1320..0x139d  (125 bytes)
; ======================================================================


pinta_rectangulo:		; Un rectangulo de casillas: ancho, alto, sitio y los numeros
	ld b,(hl)			;1320
	inc hl			;1321
	ld c,(hl)			;1322
	inc hl			;1323
	ld e,(hl)			;1324
	inc hl			;1325
	ld d,(hl)			;1326
	inc hl			;1327
	ex de,hl			;1328
pinta_rectangulo_fila:		; Una fila mas
	push hl			;1329
	push de			;132a
	push bc			;132b
	call 0400ch		;132c   ; p_pinta_fila: B casillas de DE en HL
	pop bc			;132f
	pop de			;1330
	ld l,b			;1331
	ld h,000h		;1332   ; el numero, en 16 bits
	add hl,de			;1334   ; la entrada que toca
	ex de,hl			;1335
	pop hl			;1336
	push de			;1337
	ld de,00400h		;1338   ; ocho lineas mas abajo: una fila de casillas
	add hl,de			;133b   ; la entrada que toca
	pop de			;133c
	dec c			;133d
	jp nz,pinta_rectangulo_fila		;133e
	ret			;1341
siguiente_paso:		; El paso que viene, sin espera
	ld a,000h		;1342   ; 0, para ESPERA
	ld (0cd20h),a		;1344   ; ESPERA, en cuadros
	ld (0cd21h),a		;1347   ; OPCION, o por que dibujo va
	ld a,(0cd1fh)		;134a   ; PASO
siguiente_paso_ya:		; Lo apunta
	inc a			;134d   ; uno mas
	ld (0cd1fh),a		;134e   ; PASO
	ret			;1351
pinta_fondo:		; La pantalla: 32 x 27 casillas
	ld hl,00000h		;1352   ; para principio de la fila
	ld (0caa6h),hl		;1355   ; principio de la fila
	ld (0caa8h),hl		;1358   ; a donde va la casilla
	ld (0caaah),hl		;135b   ; que casilla de la lista
	ld (0caach),de		;135e   ; la lista de casillas
	ld c,01bh		;1362
pinta_fondo_fila:		; Una fila mas
	ld b,020h		;1364
pinta_fondo_casilla:		; Una casilla mas
	ld de,(0caach)		;1366   ; la lista de casillas
	ld hl,(0caaah)		;136a   ; donde
	add hl,de			;136d   ; la entrada que toca
	ld a,(hl)			;136e   ; la casilla
	ld hl,(0caa8h)		;136f   ; donde
	push bc			;1372
	call 0400fh		;1373   ; p_pinta_casilla: La casilla A en HL
	pop bc			;1376
	ld hl,(0caa8h)		;1377   ; a donde va la casilla
	ld d,000h		;137a   ; el numero, en 16 bits
	ld e,004h		;137c
	add hl,de			;137e
	ld (0caa8h),hl		;137f   ; a donde va la casilla
	ld hl,(0caaah)		;1382   ; que casilla de la lista
	inc hl			;1385
	ld (0caaah),hl		;1386   ; que casilla de la lista
	djnz pinta_fondo_casilla		;1389   ; hasta acabar
	ld hl,(0caa6h)		;138b   ; principio de la fila
	ld de,00400h		;138e   ; ocho lineas mas abajo: una fila de casillas
	add hl,de			;1391   ; la entrada que toca
	ld (0caa6h),hl		;1392   ; principio de la fila
	ld (0caa8h),hl		;1395   ; a donde va la casilla
	dec c			;1398
	jp nz,pinta_fondo_fila		;1399
	ret			;139c

; ----------------------------------------------------------------------
; DATOS m_templo: El templo, el camino y el bosque: 27 filas de 32 casillas
;   0x139d..0x16fd  (864 bytes)
DATA_m_templo:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0c4h,0c5h,000h,000h,000h,000h,000h,000h,000h,000h,063h,000h,0d5h,0d4h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 139d  ...................c............
	defb 000h,000h,062h,000h,000h,000h,000h,063h,000h,0c4h,0c5h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0d5h,0d4h,000h,063h,000h,000h,000h,000h,000h,000h,000h	; 13bd  ..b....c................c.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0c1h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0d1h,0d0h,000h,000h,000h,000h,000h,062h,000h,000h,000h	; 13dd  ............................b...
	defb 000h,063h,000h,000h,063h,000h,000h,000h,000h,0c2h,0c3h,0cch,000h,000h,000h,000h,000h,000h,000h,000h,0dch,0d3h,0d2h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 13fd  .c..c...........................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0c1h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0d1h,0d0h,000h,000h,000h,000h,000h,000h,000h,000h,063h	; 141d  ...............................c
	defb 000h,062h,000h,000h,000h,000h,000h,000h,000h,0c6h,0c7h,0c8h,000h,000h,000h,000h,000h,000h,000h,000h,0d8h,0d7h,0d6h,000h,000h,000h,000h,000h,000h,062h,000h,000h	; 143d  .b...........................b..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0c1h,000h,000h,000h,000h,000h,000h,000h,000h,0d1h,0d0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 145d  ................................
	defb 000h,000h,063h,000h,000h,000h,000h,000h,000h,000h,0c2h,0c3h,0cch,000h,000h,000h,000h,000h,000h,0dch,0d3h,0d2h,000h,000h,000h,000h,062h,000h,000h,000h,063h,000h	; 147d  ..c.......................b...c.
	defb 009h,06dh,000h,000h,000h,000h,000h,000h,063h,000h,0c0h,0c1h,000h,000h,000h,000h,000h,000h,000h,000h,0d1h,0d0h,063h,000h,000h,000h,000h,000h,000h,000h,009h,06dh	; 149d  .m......c.............c........m
	defb 00ah,06ch,009h,06dh,000h,000h,000h,000h,000h,000h,0c6h,0c7h,0c8h,000h,000h,000h,000h,000h,000h,0d8h,0d7h,0d6h,000h,000h,000h,000h,000h,000h,009h,06dh,00ah,06ch	; 14bd  .l.m.........................m.l
	defb 00bh,06fh,00ah,06ch,009h,06dh,000h,000h,000h,000h,000h,0c0h,0c1h,000h,000h,000h,000h,000h,000h,0d1h,0d0h,000h,000h,000h,000h,000h,009h,06dh,00ah,06ch,00bh,06fh	; 14dd  .o.l.m.....................m.l.o
	defb 00bh,06fh,00bh,06fh,00ah,06ch,009h,06dh,000h,000h,000h,0c9h,0cah,0cbh,000h,000h,000h,000h,0dbh,0dah,0d9h,000h,000h,000h,009h,06dh,00ah,06ch,00bh,06fh,00bh,06fh	; 14fd  .o.o.l.m.................m.l.o.o
	defb 00bh,06fh,00bh,06fh,00bh,06fh,00ah,06ch,0b7h,000h,0b7h,000h,000h,013h,0beh,0bfh,0b9h,0bah,077h,000h,000h,0b5h,000h,0b5h,00ah,06ch,00bh,06fh,00bh,06fh,00bh,06fh	; 151d  .o.o.o.l..........w......l.o.o.o
	defb 00bh,06fh,00bh,06fh,00bh,06fh,00bh,06fh,0b8h,0b7h,0b8h,0b7h,000h,0ceh,05ch,0bdh,05dh,0bbh,0ddh,000h,0b5h,0b6h,0b5h,0b6h,00bh,06fh,00bh,06fh,00bh,06fh,00bh,06fh	; 153d  .o.o.o.o......\.]........o.o.o.o
	defb 00bh,06fh,00bh,06fh,00bh,06fh,00bh,06fh,053h,0b8h,053h,0b8h,015h,0cfh,05fh,0cdh,060h,0bch,0deh,088h,0b6h,053h,0b6h,053h,00bh,06fh,00bh,06fh,00bh,06fh,00bh,06fh	; 155d  .o.o.o.oS.S..._.`....S.S.o.o.o.o
	defb 00bh,06fh,00bh,06fh,00bh,06fh,00bh,06fh,053h,053h,053h,053h,07eh,017h,018h,07bh,018h,07bh,078h,087h,053h,053h,053h,053h,00bh,06ch,00bh,06fh,00bh,06fh,00bh,06fh	; 157d  .o.o.o.oSSSS~..{.{x.SSSS.l.o.o.o
	defb 00bh,06fh,00bh,06fh,00ah,06ch,00ah,06ch,053h,053h,053h,053h,000h,019h,01ah,07dh,01ah,07dh,07ah,000h,053h,053h,053h,053h,00ah,06ch,00ah,06ch,00bh,06fh,00bh,06fh	; 159d  .o.o.l.lSSSS...}.}z.SSSS.l.l.o.o
	defb 00bh,06fh,00ah,06ch,00ah,06ch,04eh,04fh,053h,054h,054h,054h,01bh,01ch,04ch,04ch,04ch,04ch,07fh,07ch,054h,054h,054h,053h,04eh,04fh,00ah,06ch,00ah,06ch,00bh,06fh	; 15bd  .o.l.lNOSTTT..LLLL.|TTTSNO.l.l.o
	defb 00bh,06fh,00ah,06ch,04eh,04fh,050h,051h,054h,010h,011h,012h,059h,05ah,059h,05ah,059h,05ah,059h,059h,074h,075h,072h,054h,050h,051h,04eh,04fh,00ah,06ch,00bh,06fh	; 15dd  .o.lNOPQT...YZYZYZYYturTPQNO.l.o
	defb 00ah,06ch,04eh,04fh,050h,051h,050h,00eh,00fh,059h,05ah,059h,05ah,059h,05ah,059h,05ah,059h,05ah,059h,05ah,059h,05ah,073h,071h,051h,050h,051h,04eh,04fh,00ah,06ch	; 15fd  .lNOPQP..YZYZYZYZYZYZYZsqQPQNO.l
	defb 00ah,06ch,050h,051h,050h,00eh,00fh,057h,058h,057h,058h,057h,058h,057h,058h,057h,058h,057h,058h,057h,058h,057h,058h,057h,058h,073h,071h,051h,050h,051h,00ah,06ch	; 161d  .lPQP..WXWXWXWXWXWXWXWXWXsqQPQ.l
	defb 04eh,04fh,050h,00eh,00fh,057h,058h,057h,058h,057h,058h,057h,058h,057h,058h,057h,058h,057h,058h,057h,058h,057h,058h,057h,058h,057h,058h,073h,071h,051h,04eh,04fh	; 163d  NOP..WXWXWXWXWXWXWXWXWXWXWXsqQNO
	defb 050h,051h,00ch,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,06eh,050h,051h	; 165d  PQ.VUVUVUVUVUVUVUVUVUVUVUVUVUnPQ
	defb 050h,00dh,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,070h,051h	; 167d  P.VUVUVUVUVUVUVUVUVUVUVUVUVUVUpQ
	defb 00ch,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,06eh	; 169d  .VUVUVUVUVUVUVUVUVUVUVUVUVUVUVUn
	defb 056h,055h,056h,055h,056h,055h,056h,055h,056h,056h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,056h,056h,056h,055h,056h,055h,056h,055h,056h,055h,055h	; 16bd  VUVUVUVUVVVUVUVUVUVUVVVVUVUVUVUU
	defb 056h,055h,056h,055h,056h,055h,056h,055h,056h,056h,056h,055h,056h,055h,056h,055h,056h,055h,056h,055h,056h,056h,056h,056h,055h,056h,055h,056h,055h,056h,055h,055h	; 16dd  VUVUVUVUVVVUVUVUVUVUVVVVUVUVUVUU

; ----------------------------------------------------------------------
; DATOS r_llamas_1: Las llamas, primer dibujo: 12 x 9
;   0x16fd..0x176d  (112 bytes)
DATA_r_llamas_1:
	defb 00ch,009h,028h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 16fd  ..( ............
	defb 000h,000h,000h,0f3h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 170d  ................
	defb 000h,000h,000h,0f3h,000h,000h,000h,000h,000h,000h,000h,0f4h,0f4h,0f3h,0f4h,0f4h	; 171d  ................
	defb 0f4h,000h,000h,000h,0b7h,000h,000h,0f3h,0e0h,0e1h,0e4h,0f3h,0e5h,000h,000h,0b5h	; 172d  ................
	defb 0b8h,0b7h,000h,0f4h,0e2h,0e3h,0e0h,0e1h,0e1h,000h,0b5h,0b6h,053h,0b8h,015h,0f3h	; 173d  ............S...
	defb 0e4h,0e5h,0e2h,0e3h,0e3h,088h,0b6h,053h,053h,0b8h,07eh,0e0h,0e1h,0e0h,0e1h,0e5h	; 174d  .......SS.~.....
	defb 0f3h,087h,0b6h,053h,053h,053h,000h,0e2h,0e3h,0e2h,0e3h,0e4h,0e5h,000h,053h,053h	; 175d  ...SSS........SS

; ----------------------------------------------------------------------
; DATOS r_llamas_2: El segundo: 6 x 6
;   0x176d..0x1795  (40 bytes)
DATA_r_llamas_2:
	defb 006h,006h,034h,02ch,000h,0edh,0eeh,0e4h,000h,000h,0f3h,0efh,0f0h,0e7h,0f3h,0e5h	; 176d  ..4,............
	defb 000h,0f1h,0f2h,0e9h,0eah,000h,0edh,0eeh,0e5h,0ebh,0ech,0f3h,0efh,0f0h,0e0h,0e1h	; 177d  ................
	defb 0e5h,0f3h,0f1h,0f2h,0e3h,0e3h,0e4h,0e5h	; 178d  ........

; ----------------------------------------------------------------------
; DATOS r_llamas_3: El tercero: 6 x 6
;   0x1795..0x17bd  (40 bytes)
DATA_r_llamas_3:
	defb 006h,006h,034h,02ch,0f3h,000h,0e4h,0e5h,000h,000h,000h,0e0h,0e1h,0e4h,0f3h,0e5h	; 1795  ..4,............
	defb 0f3h,0e2h,0e3h,0e0h,0e1h,0eah,000h,0e4h,0edh,0e2h,0e3h,0ech,0e0h,0e1h,0efh,0f0h	; 17a5  ................
	defb 0e5h,0f3h,0e2h,0e3h,0f1h,0f2h,0e4h,0e5h	; 17b5  ........

; ----------------------------------------------------------------------
; DATOS r_kujakuou: "Kujaku Ou", con sus tres circulos: 32 x 8
;   0x17bd..0x18c1  (260 bytes)
DATA_r_kujakuou:
	defb 020h,008h,000h,000h	; 17bd
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,063h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 17c1  ...................c............
	defb 000h,000h,062h,000h,000h,000h,000h,063h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,063h,000h,000h,000h,000h,000h,000h,000h	; 17e1  ..b....c................c.......
	defb 000h,000h,000h,000h,000h,000h,001h,002h,064h,065h,000h,000h,000h,000h,001h,002h,064h,065h,000h,000h,000h,000h,001h,002h,064h,065h,000h,000h,062h,000h,000h,000h	; 1801  ........de......de......de..b...
	defb 000h,063h,000h,000h,063h,003h,01dh,01eh,01fh,020h,067h,000h,000h,003h,021h,022h,023h,024h,067h,000h,000h,003h,025h,026h,027h,028h,067h,000h,000h,000h,000h,000h	; 1821  .c..c.... g...!"#$g...%&'(g.....
	defb 000h,000h,000h,000h,000h,004h,029h,02ah,02bh,02ch,066h,000h,000h,004h,02dh,02eh,02fh,000h,066h,000h,000h,004h,031h,032h,033h,034h,066h,000h,000h,000h,000h,063h	; 1841  ......)*+,f...-./.f...1234f....c
	defb 000h,062h,000h,000h,000h,005h,035h,036h,037h,038h,069h,000h,000h,039h,03ah,03bh,03ch,03dh,069h,000h,000h,005h,03eh,03fh,040h,041h,069h,000h,000h,062h,000h,000h	; 1861  .b....5678i..9:;<=i...>?@Ai..b..
	defb 000h,000h,000h,000h,000h,006h,042h,043h,044h,045h,068h,000h,000h,006h,046h,047h,048h,049h,068h,000h,000h,006h,04ah,04bh,04bh,04dh,068h,000h,000h,000h,000h,000h	; 1881  ......BCDEh...FGHIh...JKKMh.....
	defb 000h,000h,063h,000h,000h,000h,007h,008h,06ah,06bh,000h,000h,000h,000h,007h,008h,06ah,06bh,000h,000h,000h,000h,007h,008h,06ah,06bh,062h,000h,000h,000h,063h,000h	; 18a1  ..c.....jk......jk......jkb...c.

; ----------------------------------------------------------------------
; DATOS r_hierba_1: La hierba de debajo de "PUSH START"
;   0x18c1..0x18cf  (14 bytes)
DATA_r_hierba_1:
	defb 00ah,001h,02ch,050h,059h,059h,059h,059h,059h,059h,059h,059h,059h,059h	; 18c1  ..,PYYYYYYYYYY

; ----------------------------------------------------------------------
; DATOS r_hierba_2: La de la linea de los derechos
;   0x18cf..0x18e9  (26 bytes)
DATA_r_hierba_2:
	defb 016h,001h,018h,058h,056h,056h,056h,056h,056h,056h,056h,056h,056h,056h,056h,056h	; 18cf  ...XVVVVVVVVVVVV
	defb 056h,056h,056h,056h,056h,056h,056h,056h,056h,056h	; 18df  VVVVVVVVVV

; ----------------------------------------------------------------------
; DATOS r_hierba_3: La de la ultima
;   0x18e9..0x190b  (34 bytes)
DATA_r_hierba_3:
	defb 01eh,001h,004h,060h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h	; 18e9  ...`UUUUUUUUUUUU
	defb 055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h	; 18f9  UUUUUUUUUUUUUUUU
	defb 055h,055h	; 1909

; ----------------------------------------------------------------------
; DATOS r_push_start: "PUSH START"
;   0x190b..0x1919  (14 bytes)
DATA_r_push_start:
	defb 00ah,001h,02ch,050h,080h,081h,082h,083h,059h,082h,084h,085h,086h,084h	; 190b  ..,P....Y.....

; ----------------------------------------------------------------------
; DATOS r_derechos: "(c) Ogino Makoto - Shueisha 1988"
;   0x1919..0x1932  (25 bytes)
DATA_r_derechos:
	defb 015h,001h,018h,058h,0aeh,056h,08fh,090h,091h,092h,093h,094h,095h,096h,097h,08eh	; 1919  ...X.V..........
	defb 098h,08bh,096h,099h,056h,09ah,09bh,09ch,09ch	; 1929  ....V....

; ----------------------------------------------------------------------
; DATOS r_presenta: "PRESENTED BY PONY CANYON INC."
;   0x1932..0x1954  (34 bytes)
DATA_r_presenta:
	defb 01eh,001h,004h,060h,080h,086h,0a5h,082h,0a5h,0a6h,084h,0a5h,0a7h,055h,0afh,0aah	; 1932  ...`.........U..
	defb 055h,0a9h,080h,0a8h,0a6h,0aah,0f4h,0abh,085h,0a6h,0aah,0a8h,0a6h,0f4h,0ach,0a6h	; 1942  U...............
	defb 0abh,0adh	; 1952

; ----------------------------------------------------------------------
; DATOS r_velocidad: "Messeji supido"
;   0x1954..0x1962  (14 bytes)
DATA_r_velocidad:
	defb 00ah,001h,02ch,050h,09dh,09eh,09fh,0a0h,0a1h,095h,0a2h,0a3h,0a0h,0a4h	; 1954  ..,P..........

; ----------------------------------------------------------------------
; DATOS r_normal: "Futsu" (normal), con la flecha
;   0x1962..0x196a  (8 bytes)
DATA_r_normal:
	defb 004h,001h,038h,058h,0f4h,08ch,08dh,08eh	; 1962  ..8X....

; ----------------------------------------------------------------------
; DATOS r_rapido: "Hayai" (rapido)
;   0x196a..0x1972  (8 bytes)
DATA_r_rapido:
	defb 004h,001h,038h,060h,0f4h,089h,08ah,08bh	; 196a  ..8`....

; ----------------------------------------------------------------------
; DATOS r_empezar: "Hajimete" (la primera vez), con la flecha
;   0x1972..0x197b  (9 bytes)
DATA_r_empezar:
	defb 005h,001h,038h,058h,0f4h,089h,0b0h,0b1h,0b2h	; 1972  ..8X.....

; ----------------------------------------------------------------------
; DATOS r_continuar: "Tsuzuki" (continuar)
;   0x197b..0x1983  (8 bytes)
DATA_r_continuar:
	defb 004h,001h,038h,060h,0f4h,08dh,0b3h,0b4h	; 197b  ..8`....

; ======================================================================
; CODIGO 0x1983..0x19bd  (58 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== El truco: tres combinaciones de teclas seguidas en la eleccion de la velocidad llevan al final del juego =====
; ----------------------------------------------------------------------
truco:		; Espera la primera, la segunda o la tercera
	ld a,(0ce26h)		;1983   ; TRUCO: cuantas van
	cp 001h		;1986   ; vale 1?
	jr z,truco_2		;1988
	cp 002h		;198a
	jr z,truco_3		;198c
	ld a,(0c800h)		;198e   ; BOTONES: lo que hay apretado
	xor 041h		;1991   ; 41h: F1 y arriba, a la vez
	ret nz			;1993
	ld a,001h		;1994   ; 1, para TRUCO
	ld (0ce26h),a		;1996   ; TRUCO: cuantas van
	ret			;1999
truco_2:		; 2Fh: GRAPH y las cuatro flechas, a la vez
	ld a,(0c800h)		;199a   ; BOTONES: lo que hay apretado
	xor 02fh		;199d
	ret nz			;199f
	ld a,002h		;19a0   ; 2, para TRUCO
	ld (0ce26h),a		;19a2   ; TRUCO: cuantas van
	ret			;19a5
truco_3:		; 62h: F1, GRAPH y abajo, a la vez
	ld a,(0c800h)		;19a6   ; BOTONES: lo que hay apretado
	xor 062h		;19a9
	ret nz			;19ab
	ld a,00ah		;19ac   ; la etapa 10: el final
	ld (0c805h),a		;19ae   ; ETAPA
	ld a,000h		;19b1   ; 0, para CARGADA
	ld (0c806h),a		;19b3   ; CARGADA: la etapa esta en memoria
	ld (0c807h),a		;19b6   ; EN_MARCHA: la etapa ya ha empezado
	ld (0c808h),a		;19b9   ; sin uso conocido
	ret			;19bc
