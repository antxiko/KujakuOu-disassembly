; ==========================================================================
; Kujaku Ou (Pony Canyon, 1988) para MSX2: M8SOFT.COM: la ultima fase
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x01000


; ======================================================================
; CODIGO 0x1000..0x105e  (94 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== La batalla final: las ocho cabezas de Orochi contra el Taikun =====
; ----------------------------------------------------------------------
batalla:		; Un turno: la batalla, los textos y los menus
	call turno_batalla		;1000   ; Mueve el dado y, la primera vez, lo prepara todo
	call b_texto		;1003   ; Turno de los textos
	call b_menu		;1006   ; Turno de los menus
	ret			;1009
turno_batalla:		; Mueve el dado y, la primera vez, lo prepara todo
	ld a,r		;100a   ; el dado: se le suma el registro R en cada cuadro
	ld b,a			;100c
	ld a,(0cd86h)		;100d   ; DADO de la batalla
	add a,b			;1010
	ld (0cd86h),a		;1011   ; DADO de la batalla
	ld a,(0c807h)		;1014   ; EN_MARCHA: la etapa ya ha empezado
	cp 001h		;1017   ; ya esta en marcha?
	jr z,turno_batalla_sigue		;1019
	ld a,001h		;101b   ; 1, para EN_MARCHA
	ld (0c807h),a		;101d   ; EN_MARCHA: la etapa ya ha empezado
	ld (0cd52h),a		;1020   ; BATALLA: la ficha
	ld a,000h		;1023   ; 0, para ORDENES
	ld (0cd53h),a		;1025   ; ORDENES: 1 elegir, 2 la otra tarea, FEh perdida, FFh ganada
	ld (0cd54h),a		;1028   ; el paso
turno_batalla_sigue:		; Los turnos siguientes
	call paso_batalla		;102b   ; Un paso de la batalla
	ret			;102e
paso_batalla:		; Un paso de la batalla; IY apunta a la ficha (0xCD52)
	ld iy,0cd52h		;102f   ; BATALLA: la ficha
	ld a,(0cd28h)		;1033   ; ESPERA, en cuadros
	dec a			;1036   ; uno menos
	ld (0cd28h),a		;1037   ; ESPERA, en cuadros
	cp 0ffh		;103a
	ret nz			;103c
	ld a,000h		;103d   ; 0, para ESPERA
	ld (0cd28h),a		;103f   ; ESPERA, en cuadros
	ld a,005h		;1042   ; las letras de aqui son de la tanda 5
	ld (0c890h),a		;1044   ; TANDA: de que 256 casillas
	ld a,(iy+001h)		;1047   ; ordenes
	or a			;104a   ; si toca elegir ordenes, manda la otra tarea
	jp nz,turno_ordenes		;104b
	ld a,(iy+002h)		;104e   ; paso
	add a,a			;1051   ; dos bytes por entrada
	ld l,a			;1052
	ld h,000h		;1053   ; el numero, en 16 bits
	ld de,0105eh		;1055   ; Los trece pasos
	add hl,de			;1058   ; la entrada que toca
	ld e,(hl)			;1059
	inc hl			;105a
	ld d,(hl)			;105b
	ex de,hl			;105c   ; la direccion de la tabla
	jp (hl)			;105d   ; a la rutina de la tabla

; ----------------------------------------------------------------------
; DATOS t_pasos: Los trece pasos
;   0x105e..0x1078  (26 bytes)
DATA_t_pasos:
	defb 078h,010h,0efh,010h,000h,011h,056h,011h,094h,011h,0a5h,011h,021h,012h,061h,012h	; 105e  x.....V.....!.a.
	defb 0e3h,014h,020h,015h,052h,015h,09fh,015h,0adh,015h	; 106e  .. .R.....

; ======================================================================
; CODIGO 0x1078..0x112e  (182 bytes)
; ======================================================================


b_empieza:		; Paso 0: los sprites, la pantalla, la musica y las fuerzas de cada uno
	call 04006h		;1078   ; p_apaga: Apaga la pantalla
	call 04018h		;107b   ; p_borra_pantalla: Borra la pantalla
	ld a,005h		;107e   ; 5, para TANDA
	ld (0c890h),a		;1080   ; TANDA: de que 256 casillas
	ld hl,02515h		;1083   ; de donde: Los dibujos de los sprites
	ld de,07000h		;1086   ; los dibujos de los sprites
	ld bc,00800h		;1089   ; cuantos bytes
	call 04021h		;108c   ; p_a_vram: BC bytes de HL a la VRAM en DE
	ld hl,0cd66h		;108f   ; CABEZAS: cuatro bytes cada una
	ld b,008h		;1092   ; ocho cabezas, cuatro bytes cada una
b_empieza_cabeza:		; Una mas: despierta, con la orden 0
	ld a,001h		;1094
	ld (hl),a			;1096
	inc hl			;1097
	ld a,000h		;1098
	ld (hl),a			;109a
	inc hl			;109b
	ld (hl),a			;109c
	inc hl			;109d
	ld (hl),a			;109e
	inc hl			;109f
	djnz b_empieza_cabeza		;10a0   ; hasta acabar
	call esconde		;10a2   ; Los 32 sprites, fuera
	ld b,013h		;10a5
	ld hl,0cd53h		;10a7   ; ORDENES: 1 elegir, 2 la otra tarea, FEh perdida, FFh ganada
	ld a,000h		;10aa
b_empieza_ficha:		; La ficha de la batalla, a cero
	ld (hl),a			;10ac
	inc hl			;10ad
	djnz b_empieza_ficha		;10ae   ; hasta acabar
	ld a,003h		;10b0   ; la musica 3
	call 04000h		;10b2   ; p_musica: Musica A
	push iy		;10b5
	ld de,01c3dh		;10b7   ; las casillas: La pantalla
	call pinta_fondo		;10ba   ; La pantalla de la batalla
	call paleta_batalla		;10bd   ; La paleta
	call sprites_quietos		;10c0   ; Los 26 sprites en su sitio
	pop iy		;10c3
	ld hl,00032h		;10c5   ; la vida de Kujaku, mas 50
	ld a,(0cb9ch)		;10c8   ; VIDA: la variable 00, la primera del guion
	ld e,a			;10cb
	ld d,000h		;10cc   ; el numero, en 16 bits
	add hl,de			;10ce   ; la entrada que toca
	ld (0cd5ch),hl		;10cf   ; la vida de Kujaku
	ld hl,00190h		;10d2   ; la del Taikun: 400
	ld (0cd5eh),hl		;10d5   ; la vida del Taikun
	ld (iy+001h),001h		;10d8   ; a elegir ordenes
	ld (iy+002h),001h		;10dc   ; paso
	ret			;10e0
esconde:		; Los 32 sprites, fuera
	ld b,020h		;10e1
	ld hl,0c810h		;10e3   ; SPRITES: la copia de los 32
	ld de,00004h		;10e6
esconde_uno:		; Uno mas
	ld (hl),0e0h		;10e9
	add hl,de			;10eb
	djnz esconde_uno		;10ec   ; hasta acabar
	ret			;10ee
b_turnos:		; Paso 1: sortea en que orden actuan
	ld a,(0cd86h)		;10ef   ; DADO de la batalla
	and 003h		;10f2   ; uno de cuatro
	ld (iy+003h),a		;10f4   ; que orden de turnos
	ld (iy+004h),000h		;10f7   ; que turno, de diez
	ld (iy+002h),002h		;10fb   ; paso
	ret			;10ff
b_siguiente:		; Paso 2: quien va ahora
	push iy		;1100
	ld de,01c3dh		;1102   ; las casillas: La pantalla
	call pinta_fondo		;1105   ; La pantalla de la batalla
	call paleta_batalla		;1108   ; La paleta
	call sprites_quietos		;110b   ; Los 26 sprites en su sitio
	call 04009h		;110e   ; p_enciende: Enciende la pantalla
	pop iy		;1111
	ld a,(iy+003h)		;1113   ; que orden de turnos
	add a,a			;1116   ; dos bytes por entrada
	ld l,a			;1117
	add a,a			;1118
	add a,a			;1119   ; diez turnos por ronda
	add a,l			;111a
	add a,(iy+004h)		;111b   ; que turno, de diez
	ld l,a			;111e
	ld h,000h		;111f   ; el numero, en 16 bits
	ld de,0112eh		;1121   ; Cuatro ordenes de diez turnos
	add hl,de			;1124   ; la entrada que toca
	ld a,(hl)			;1125
	ld (iy+005h),a		;1126   ; quien actua: 0-7 una cabeza, 8 el Taikun
	ld (iy+002h),003h		;1129   ; paso
	ret			;112d

; ----------------------------------------------------------------------
; DATOS t_turnos: Cuatro ordenes de diez turnos: de 0 a 7, las cabezas; el 8
;   es el Taikun, que actua dos veces por ronda
;   0x112e..0x1156  (40 bytes)
DATA_t_turnos:
	defb 000h,001h,008h,003h,004h,008h,006h,007h,002h,005h,008h,008h,000h,001h,002h,003h	; 112e  ................
	defb 004h,005h,006h,007h,000h,001h,002h,003h,004h,005h,006h,007h,008h,008h,008h,000h	; 113e  ................
	defb 001h,002h,003h,004h,005h,006h,007h,008h	; 114e  ........

; ======================================================================
; CODIGO 0x1156..0x1211  (187 bytes)
; ======================================================================


b_que_dice:		; Paso 3: el mensaje de lo que hace
	ld a,(iy+005h)		;1156   ; quien actua: 0-7 una cabeza, 8 el Taikun
	cp 008h		;1159   ; vale 8?
	jr nz,b_que_dice_cabeza		;115b
	ld a,(0cd86h)		;115d   ; el Taikun: uno de sus cuatro ataques
	and 003h		;1160
	ld (iy+008h),a		;1162   ; ataque del Taikun
	add a,007h		;1165
	ld (iy+00eh),a		;1167   ; mensaje
	jr b_que_dice_ya		;116a
b_que_dice_cabeza:		; Una cabeza: su orden
	call ficha_cabeza		;116c   ; IX = la ficha de la cabeza que actua
	ld a,(ix+000h)		;116f   ; 1 despierta, 0 quieta, FFh acaba de embestir
	cp 000h		;1172   ; inmovilizada?
	jr z,b_que_dice_quieta		;1174
	ld a,(ix+001h)		;1176   ; su orden
	ld (iy+00eh),a		;1179   ; mensaje
	jr b_que_dice_ya		;117c
b_que_dice_quieta:		; Un turno menos quieta; al llegar a cero, recobra las fuerzas
	ld (iy+00eh),00fh		;117e   ; mensaje
	dec (ix+002h)		;1182   ; turnos que le quedan quieta
	jr nz,b_que_dice_ya		;1185
	ld (iy+00eh),010h		;1187   ; mensaje
b_que_dice_ya:		; A escribirlo
	ld (iy+00fh),000h		;118b   ; se esta escribiendo
	ld (iy+002h),004h		;118f   ; paso
	ret			;1193
b_escribe:		; Paso 4: espera a que se escriba
	call ficha_cabeza		;1194   ; IX = la ficha de la cabeza que actua
	call escribe_resultado		;1197   ; Escribe el mensaje de la ficha con su numero
	ld a,(iy+00eh)		;119a   ; mensaje
	cp 0ffh		;119d   ; vale 255?
	ret nz			;119f
	ld (iy+002h),005h		;11a0   ; paso
	ret			;11a4
b_empieza_golpe:		; Paso 5: el dibujo y el ruido del ataque
	ld a,(iy+005h)		;11a5   ; quien actua: 0-7 una cabeza, 8 el Taikun
	cp 008h		;11a8   ; vale 8?
	jr z,b_empieza_golpe_ya		;11aa
	call ficha_cabeza		;11ac   ; IX = la ficha de la cabeza que actua
	ld a,(ix+000h)		;11af   ; 1 despierta, 0 quieta, FFh acaba de embestir
	cp 000h		;11b2   ; vale 0?
	jr z,b_empieza_golpe_ya		;11b4
	ld a,(ix+001h)		;11b6   ; su orden
	cp 000h		;11b9   ; vale 0?
	jr z,b_fuego		;11bb
	cp 001h		;11bd
	jr z,b_rayo		;11bf
	cp 002h		;11c1
	jr z,b_embiste		;11c3
b_empieza_golpe_ya:		; Al siguiente paso
	ld (iy+002h),006h		;11c5   ; paso
	ret			;11c9
b_fuego:		; Llamas: parpadea el color de fondo, ruido 3
	call borra_golpe		;11ca   ; La ficha del golpe, a cero
	ld a,001h		;11cd   ; el ruido
	ld (0cd4bh),a		;11cf   ; si es el rayo o las llamas (en la batalla, la postura)
	ld a,0ffh		;11d2   ; el ruido 255
	ld (0cd4ah),a		;11d4   ; LATIDO del color 7 (en la batalla, el golpe)
	ld a,003h		;11d7   ; el ruido
	call 04012h		;11d9   ; p_ruido: Ruido A
	jr b_empieza_golpe_ya		;11dc
b_rayo:		; Rayo: ruido 1
	call borra_golpe		;11de   ; La ficha del golpe, a cero
	ld a,000h		;11e1   ; el ruido
	ld (0cd4bh),a		;11e3   ; si es el rayo o las llamas (en la batalla, la postura)
	ld a,0ffh		;11e6   ; el ruido 255
	ld (0cd4ah),a		;11e8   ; LATIDO del color 7 (en la batalla, el golpe)
	ld a,001h		;11eb   ; el ruido
	call 04012h		;11ed   ; p_ruido: Ruido A
	jr b_empieza_golpe_ya		;11f0
b_embiste:		; Embestida: la cabeza salta, ruido 17h
	call borra_golpe		;11f2   ; La ficha del golpe, a cero
	ld a,(0cd86h)		;11f5   ; DADO de la batalla
	and 00fh		;11f8   ; una de tres posturas
	ld l,a			;11fa
	ld h,000h		;11fb   ; el numero, en 16 bits
	ld de,01211h		;11fd   ; Que postura sale
	add hl,de			;1200   ; la entrada que toca
	ld a,(hl)			;1201   ; el ruido
	ld (0cd4bh),a		;1202   ; si es el rayo o las llamas (en la batalla, la postura)
	ld a,001h		;1205   ; el ruido
	ld (0cd4ah),a		;1207   ; LATIDO del color 7 (en la batalla, el golpe)
	ld a,017h		;120a   ; el ruido 23
	call 04012h		;120c   ; p_ruido: Ruido A
	jr b_empieza_golpe_ya		;120f

; ----------------------------------------------------------------------
; DATOS t_postura: Que postura sale
;   0x1211..0x1221  (16 bytes)
DATA_t_postura:
	defb 000h,001h,002h,000h,001h,002h,000h,001h,002h,000h,001h,002h,000h,001h,002h,000h	; 1211  ................

; ======================================================================
; CODIGO 0x1221..0x1337  (278 bytes)
; ======================================================================


b_golpe:		; Paso 6: espera a que acabe el dibujo
	ld a,(iy+005h)		;1221   ; quien actua: 0-7 una cabeza, 8 el Taikun
	cp 008h		;1224   ; vale 8?
	jr z,b_golpe_ya		;1226
	call ficha_cabeza		;1228   ; IX = la ficha de la cabeza que actua
	ld a,(ix+000h)		;122b   ; 1 despierta, 0 quieta, FFh acaba de embestir
	cp 000h		;122e   ; vale 0?
	jr z,b_golpe_ya		;1230
	ld a,(ix+001h)		;1232   ; su orden
	cp 000h		;1235   ; vale 0?
	jr z,b_golpe_fuego		;1237
	cp 001h		;1239
	jr z,b_golpe_rayo		;123b
	cp 002h		;123d
	jr z,b_golpe_embiste		;123f
b_golpe_ya:		; Al siguiente
	ld (iy+002h),007h		;1241   ; paso
	ret			;1245
b_golpe_fuego:		; Hasta que pare el parpadeo
	ld a,(0cd4ah)		;1246   ; LATIDO del color 7 (en la batalla, el golpe)
	cp 0ffh		;1249   ; vale 255?
	ret z			;124b
	jr b_golpe_ya		;124c
b_golpe_rayo:		; Igual
	ld a,(0cd4ah)		;124e   ; LATIDO del color 7 (en la batalla, el golpe)
	cp 0ffh		;1251   ; vale 255?
	ret z			;1253
	jr b_golpe_ya		;1254
b_golpe_embiste:		; Mueve la cabeza
	call mueve_cabeza		;1256   ; La embestida
	ld a,(0cd4ah)		;1259   ; LATIDO del color 7 (en la batalla, el golpe)
	cp 001h		;125c   ; vale 1?
	ret z			;125e
	jr b_golpe_ya		;125f
b_danio:		; Paso 7: reparte el danio
	ld a,(iy+005h)		;1261   ; quien actua: 0-7 una cabeza, 8 el Taikun
	cp 008h		;1264   ; vale 8?
	jr nz,b_danio_cabeza		;1266
	ld a,(iy+008h)		;1268   ; ataque del Taikun
	cp 000h		;126b   ; segun el ataque del Taikun
	jp z,b_ataque_0		;126d
	cp 001h		;1270
	jp z,b_ataque_1		;1272
	cp 002h		;1275
	jp z,b_ataque_2		;1277
	jp b_ataque_3		;127a
b_danio_cabeza:		; El de una cabeza, segun su orden
	call ficha_cabeza		;127d   ; IX = la ficha de la cabeza que actua
	ld a,(ix+000h)		;1280   ; 1 despierta, 0 quieta, FFh acaba de embestir
	cp 000h		;1283   ; vale 0?
	jr z,b_danio_ya		;1285
	ld a,(ix+001h)		;1287   ; su orden
	cp 000h		;128a   ; vale 0?
	jr z,b_danio_fuego		;128c
	cp 001h		;128e
	jr z,b_danio_rayo		;1290
	cp 002h		;1292
	jr z,b_danio_embiste		;1294
b_danio_ya:		; A escribir el resultado
	ld (iy+00fh),000h		;1296   ; se esta escribiendo
	ld (iy+002h),008h		;129a   ; paso
	ret			;129e
b_danio_fuego:		; Llamas: 18 a 21, y falla 4 de cada 16
	ld (iy+00eh),005h		;129f   ; mensaje
	ld hl,013c3h		;12a3   ; la tabla: Los danios de las tres ordenes
	ld a,000h		;12a6   ; 0 al Taikun, 1 a Kujaku
	call sortea_danio		;12a8   ; Uno de los dieciseis numeros de la tabla
	jr z,b_danio_ya		;12ab
	ld (iy+00eh),004h		;12ad   ; mensaje
	jr b_danio_ya		;12b1
b_danio_rayo:		; Rayo: 48 a 60, y falla 8 de cada 16
	ld (iy+00eh),005h		;12b3   ; mensaje
	ld hl,013d3h		;12b7   ; la tabla
	ld a,000h		;12ba   ; 0 al Taikun, 1 a Kujaku
	call sortea_danio		;12bc   ; Uno de los dieciseis numeros de la tabla
	jr z,b_danio_ya		;12bf
	ld (iy+00eh),004h		;12c1   ; mensaje
	jr b_danio_ya		;12c5
b_danio_embiste:		; Embestida: 90 a 120, y falla 12 de cada 16; si falla, la cabeza se queda quieta de uno a tres turnos
	ld (iy+00eh),004h		;12c7   ; mensaje
	ld hl,013e3h		;12cb   ; la tabla
	ld a,000h		;12ce   ; 0 al Taikun, 1 a Kujaku
	call sortea_danio		;12d0   ; Uno de los dieciseis numeros de la tabla
	jr nz,b_danio_ya		;12d3
	ld (iy+00eh),006h		;12d5   ; mensaje
	ld a,(0cd86h)		;12d9   ; DADO de la batalla
	and 00fh		;12dc
	ld e,a			;12de
	ld d,000h		;12df   ; el numero, en 16 bits
	ld hl,0135bh		;12e1   ; Cuantos turnos se queda quieta
	add hl,de			;12e4   ; la entrada que toca
	ld a,(hl)			;12e5
	ld (ix+002h),a		;12e6   ; turnos que le quedan quieta
	ld (ix+000h),0ffh		;12e9   ; 1 despierta, 0 quieta, FFh acaba de embestir
	jr b_danio_ya		;12ed
b_ataque_0:		; Suelta energia: con tres cabezas defendiendo, no llega
	ld (iy+00eh),00dh		;12ef   ; mensaje
	ld a,(iy+007h)		;12f3   ; cuantas defienden
	cp 003h		;12f6   ; vale 3?
	jp nc,b_danio_ya		;12f8
	ld hl,01337h		;12fb   ; las tablas de ese ataque: Que tabla toca segun cuantas defienden
	call danio_a_kujaku		;12fe   ; Busca la tabla
	jp b_danio_ya		;1301
b_ataque_1:		; La bola: hacen falta seis
	ld (iy+00eh),00dh		;1304   ; mensaje
	ld a,(iy+007h)		;1308   ; cuantas defienden
	cp 006h		;130b   ; vale 6?
	jp nc,b_danio_ya		;130d
	ld hl,0133dh		;1310   ; las tablas de ese ataque: De 0 a 5
	call danio_a_kujaku		;1313   ; Busca la tabla
	jp b_danio_ya		;1316
b_ataque_2:		; La masa: harian falta nueve, y son ocho: siempre puede llegar
	ld (iy+00eh),00dh		;1319   ; mensaje
	ld a,(iy+007h)		;131d   ; cuantas defienden
	cp 009h		;1320   ; vale 9?
	jp nc,b_danio_ya		;1322
	ld hl,01349h		;1325   ; las tablas de ese ataque: De 0 a 8
	call danio_a_kujaku		;1328   ; Busca la tabla
	jp b_danio_ya		;132b
b_ataque_3:		; La energia negativa: pasa a probar con cada cabeza
	ld (iy+009h),000h		;132e   ; cabeza contra la que va
	ld (iy+002h),00ah		;1332   ; paso
	ret			;1336

; ----------------------------------------------------------------------
; DATOS t_danio_0: Que tabla toca segun cuantas defienden (de 0 a 2)
;   0x1337..0x133d  (6 bytes)
DATA_t_danio_0:
	defb 0f3h,013h,003h,014h,013h,014h	; 1337

; ----------------------------------------------------------------------
; DATOS t_danio_1: De 0 a 5
;   0x133d..0x1349  (12 bytes)
DATA_t_danio_1:
	defb 023h,014h,033h,014h,043h,014h,043h,014h,053h,014h,063h,014h	; 133d  #.3.C.C.S.c.

; ----------------------------------------------------------------------
; DATOS t_danio_2: De 0 a 8
;   0x1349..0x135b  (18 bytes)
DATA_t_danio_2:
	defb 073h,014h,083h,014h,093h,014h,093h,014h,0a3h,014h,0b3h,014h,0b3h,014h,0c3h,014h	; 1349  s...............
	defb 0d3h,014h	; 1359

; ----------------------------------------------------------------------
; DATOS t_quieta_embiste: Cuantos turnos se queda quieta
;   0x135b..0x136b  (16 bytes)
DATA_t_quieta_embiste:
	defb 001h,002h,003h,001h,002h,003h,001h,002h,003h,001h,002h,003h,001h,002h,003h,001h	; 135b  ................

; ======================================================================
; CODIGO 0x136b..0x13c3  (88 bytes)
; ======================================================================


danio_a_kujaku:		; Busca la tabla y le quita vida a Kujaku
	ld a,(iy+007h)		;136b   ; cuantas defienden
	add a,a			;136e   ; dos bytes por entrada
	ld e,a			;136f
	ld d,000h		;1370   ; el numero, en 16 bits
	add hl,de			;1372   ; la entrada que toca
	ld e,(hl)			;1373
	inc hl			;1374
	ld d,(hl)			;1375
	ex de,hl			;1376   ; la direccion de la tabla
	ld a,001h		;1377   ; 0 al Taikun, 1 a Kujaku
	call sortea_danio		;1379   ; Uno de los dieciseis numeros de la tabla
	ret z			;137c
	ld (iy+00eh),00bh		;137d   ; mensaje
	ret			;1381
sortea_danio:		; Uno de los dieciseis numeros de la tabla: 0 es que falla
	ld b,a			;1382
	ld a,(0cd86h)		;1383   ; DADO de la batalla
	and 00fh		;1386
	ld e,a			;1388
	ld d,000h		;1389   ; el numero, en 16 bits
	add hl,de			;138b   ; la entrada que toca
	ld a,(hl)			;138c
	ld (iy+006h),a		;138d   ; danio
	cp 000h		;1390
	ret z			;1392
	push af			;1393
	ld a,b			;1394
	cp 001h		;1395
	jr z,quita_a_kujaku		;1397
	ld e,(iy+006h)		;1399   ; danio
	ld d,000h		;139c   ; el numero, en 16 bits
	ld hl,(0cd5eh)		;139e   ; la vida del Taikun
	xor a			;13a1
	sbc hl,de		;13a2
	jr nc,quita_al_taikun		;13a4
	ld hl,00000h		;13a6   ; para la vida del Taikun
quita_al_taikun:		; Se lo quita al Taikun, sin bajar de cero
	ld (0cd5eh),hl		;13a9   ; la vida del Taikun
	pop af			;13ac
	ret			;13ad
quita_a_kujaku:		; O a Kujaku
	ld e,(iy+006h)		;13ae   ; danio
	ld d,000h		;13b1   ; el numero, en 16 bits
	ld hl,(0cd5ch)		;13b3   ; la vida de Kujaku
	xor a			;13b6
	sbc hl,de		;13b7
	jr nc,quita_a_kujaku_ya		;13b9
	ld hl,00000h		;13bb   ; para la vida de Kujaku
quita_a_kujaku_ya:		; Lo apunta
	ld (0cd5ch),hl		;13be   ; la vida de Kujaku
	pop af			;13c1
	ret			;13c2

; ----------------------------------------------------------------------
; DATOS t_ataques: Los danios de las tres ordenes: llamas, rayo y embestida
;   0x13c3..0x13f3  (48 bytes)
DATA_t_ataques:
	defb 000h,012h,013h,014h,015h,000h,012h,013h,014h,015h,000h,012h,013h,014h,015h,000h	; 13c3  ................
	defb 030h,000h,032h,000h,000h,037h,000h,03ch,030h,000h,032h,000h,000h,037h,000h,03ch	; 13d3  0.2..7.<0.2..7.<
	defb 064h,000h,000h,000h,000h,06eh,000h,000h,000h,000h,05ah,000h,000h,000h,000h,078h	; 13e3  d....n....Z....x

; ----------------------------------------------------------------------
; DATOS t_danios: Los del Taikun, segun el ataque y cuantas cabezas defienden
;   0x13f3..0x14e3  (240 bytes)
DATA_t_danios:
	defb 00fh,00eh,010h,012h,000h,00fh,00eh,010h,012h,000h,00fh,00eh,010h,012h,00fh,00fh	; 13f3  ................
	defb 000h,00fh,00eh,010h,012h,000h,00fh,00eh,010h,012h,000h,00fh,00eh,010h,012h,000h	; 1403  ................
	defb 000h,00fh,00eh,010h,00fh,000h,00fh,000h,00fh,010h,00eh,000h,000h,012h,00eh,010h	; 1413  ................
	defb 018h,019h,017h,01ah,000h,018h,019h,017h,01ah,018h,019h,01ah,000h,017h,019h,019h	; 1423  ................
	defb 000h,018h,019h,017h,01ah,000h,018h,019h,017h,01ah,000h,018h,019h,017h,01ah,000h	; 1433  ................
	defb 000h,018h,019h,017h,01ah,000h,018h,019h,000h,017h,01ah,000h,019h,01ah,018h,000h	; 1443  ................
	defb 000h,018h,019h,000h,000h,017h,01ah,000h,000h,018h,019h,000h,000h,017h,01ah,019h	; 1453  ................
	defb 000h,018h,019h,000h,000h,017h,01ah,000h,000h,018h,019h,000h,000h,017h,01ah,000h	; 1463  ................
	defb 000h,023h,022h,021h,024h,023h,022h,021h,024h,023h,022h,021h,024h,000h,023h,023h	; 1473  .#"!$#"!$#"!$.##
	defb 000h,023h,022h,021h,024h,000h,023h,022h,021h,024h,000h,023h,022h,021h,024h,000h	; 1483  .#"!$.#"!$.#"!$.
	defb 000h,023h,022h,021h,024h,000h,023h,022h,021h,000h,024h,021h,000h,024h,023h,000h	; 1493  .#"!$.#"!.$!.$#.
	defb 000h,023h,022h,000h,000h,021h,024h,000h,000h,023h,022h,000h,000h,021h,024h,023h	; 14a3  .#"..!$..#"..!$#
	defb 000h,023h,022h,000h,000h,021h,024h,000h,000h,023h,022h,000h,000h,021h,024h,000h	; 14b3  .#"..!$..#"..!$.
	defb 000h,023h,000h,000h,000h,022h,021h,000h,000h,024h,023h,000h,000h,000h,023h,000h	; 14c3  .#..."!..$#...#.
	defb 000h,023h,000h,000h,000h,000h,022h,000h,000h,021h,000h,000h,000h,000h,024h,000h	; 14d3  .#...."..!....$.

; ======================================================================
; CODIGO 0x14e3..0x158f  (172 bytes)
; ======================================================================


b_resultado:		; Paso 8: el mensaje del resultado
	ld a,(iy+005h)		;14e3   ; quien actua: 0-7 una cabeza, 8 el Taikun
	cp 008h		;14e6   ; vale 8?
	jr z,b_resultado_escribe		;14e8
	call ficha_cabeza		;14ea   ; IX = la ficha de la cabeza que actua
	ld a,(ix+000h)		;14ed   ; 1 despierta, 0 quieta, FFh acaba de embestir
	cp 001h		;14f0   ; vale 1?
	jr z,b_resultado_escribe		;14f2
	cp 0ffh		;14f4
	jr z,b_resultado_escribe		;14f6
	ld a,(ix+002h)		;14f8   ; turnos que le quedan quieta
	cp 000h		;14fb   ; vale 0?
	jr nz,b_resultado_ya		;14fd
	ld (ix+000h),001h		;14ff   ; 1 despierta, 0 quieta, FFh acaba de embestir
	jr b_resultado_ya		;1503
b_resultado_escribe:		; Espera a que se escriba
	call escribe_resultado		;1505   ; Escribe el mensaje de la ficha con su numero
	ld a,(iy+00eh)		;1508   ; mensaje
	cp 0ffh		;150b   ; vale 255?
	ret nz			;150d
b_resultado_ya:		; Una embestida acertada tambien deja quieta a la cabeza hasta el turno siguiente
	ld (iy+002h),009h		;150e   ; paso
	call ficha_cabeza		;1512   ; IX = la ficha de la cabeza que actua
	ld a,(ix+000h)		;1515   ; 1 despierta, 0 quieta, FFh acaba de embestir
	cp 0ffh		;1518   ; vale 255?
	ret nz			;151a
	ld (ix+000h),000h		;151b   ; 1 despierta, 0 quieta, FFh acaba de embestir
	ret			;151f
b_comprueba:		; Paso 9: alguno a cero?
	ld a,(iy+00ah)		;1520   ; Kujaku
	or (iy+00bh)		;1523   ; lo alto
	jr z,b_pierde		;1526
	ld a,(iy+00ch)		;1528   ; el Taikun
	or (iy+00dh)		;152b   ; lo alto
	jr z,b_gana		;152e
	ld a,(iy+004h)		;1530   ; diez turnos: a elegir otra vez
	cp 009h		;1533
	jr c,b_otro_turno		;1535
	ld (iy+001h),001h		;1537   ; ordenes
	ld (iy+002h),001h		;153b   ; paso
	ret			;153f
b_otro_turno:		; El siguiente
	inc (iy+004h)		;1540   ; que turno, de diez
	ld (iy+002h),002h		;1543   ; paso
	ret			;1547
b_pierde:		; FEh: Kujaku ha caido
	ld (iy+001h),0feh		;1548   ; ordenes
	ret			;154c
b_gana:		; FFh: el Taikun ha caido
	ld (iy+001h),0ffh		;154d   ; ordenes
	ret			;1551
b_negativa:		; Paso 10: la energia negativa contra una cabeza
	ld a,(iy+009h)		;1552   ; cabeza contra la que va
	ld (iy+005h),a		;1555   ; quien actua: 0-7 una cabeza, 8 el Taikun
	call ficha_cabeza		;1558   ; IX = la ficha de la cabeza que actua
	ld (iy+00eh),00fh		;155b   ; mensaje
	ld a,(ix+000h)		;155f   ; 1 despierta, 0 quieta, FFh acaba de embestir
	cp 000h		;1562   ; vale 0?
	jr z,b_negativa_ya		;1564
	ld (iy+00eh),00eh		;1566   ; mensaje
	ld a,(0cd86h)		;156a   ; DADO de la batalla
	and 00fh		;156d
	ld e,a			;156f
	ld d,000h		;1570   ; el numero, en 16 bits
	ld hl,0158fh		;1572   ; de 0 a 3 turnos quieta; 0 es que la rechaza
	add hl,de			;1575   ; la entrada que toca
	ld a,(hl)			;1576
	ld (ix+002h),a		;1577   ; turnos que le quedan quieta
	cp 000h		;157a
	jr z,b_negativa_ya		;157c
	ld (ix+000h),000h		;157e   ; 1 despierta, 0 quieta, FFh acaba de embestir
	ld (iy+00eh),00ch		;1582   ; mensaje
b_negativa_ya:		; A escribirlo
	ld (iy+00fh),000h		;1586   ; se esta escribiendo
	ld (iy+002h),00bh		;158a   ; paso
	ret			;158e

; ----------------------------------------------------------------------
; DATOS t_quieta: Cuantos turnos
;   0x158f..0x159f  (16 bytes)
DATA_t_quieta:
	defb 000h,001h,002h,003h,000h,001h,002h,003h,000h,001h,002h,003h,000h,001h,002h,000h	; 158f  ................

; ======================================================================
; CODIGO 0x159f..0x1699  (250 bytes)
; ======================================================================


b_negativa_escribe:		; Paso 11: espera
	call escribe_resultado		;159f   ; Escribe el mensaje de la ficha con su numero
	ld a,(iy+00eh)		;15a2   ; mensaje
	cp 0ffh		;15a5   ; vale 255?
	ret nz			;15a7
	ld (iy+002h),00ch		;15a8   ; paso
	ret			;15ac
b_negativa_siguiente:		; Paso 12: la cabeza siguiente, hasta ocho
	ld (iy+002h),00ah		;15ad   ; paso
	inc (iy+009h)		;15b1   ; cabeza contra la que va
	ld a,(iy+009h)		;15b4   ; cabeza contra la que va
	cp 008h		;15b7   ; vale 8?
	ret c			;15b9
	ld (iy+002h),009h		;15ba   ; paso
	ret			;15be
ficha_cabeza:		; IX = la ficha de la cabeza que actua (0xCD66 + 4 x n): despierta, orden, turnos quieta
	ld a,(iy+005h)		;15bf   ; quien actua: 0-7 una cabeza, 8 el Taikun
	cp 008h		;15c2   ; vale 8?
	jr nz,ficha_cabeza_n		;15c4
	ld a,(iy+009h)		;15c6   ; cabeza contra la que va
ficha_cabeza_n:		; Por cuatro
	add a,a			;15c9
	add a,a			;15ca   ; dos bytes por entrada
	ld e,a			;15cb
	ld d,000h		;15cc   ; el numero, en 16 bits
	ld ix,0cd66h		;15ce   ; CABEZAS: cuatro bytes cada una
	add ix,de		;15d2
	ret			;15d4
borra_golpe:		; La ficha del golpe, a cero
	ld a,000h		;15d5
	ld b,008h		;15d7
	ld hl,0cd4ah		;15d9   ; LATIDO del color 7 (en la batalla, el golpe)
borra_golpe_uno:		; Un byte mas
	ld (hl),a			;15dc
	inc hl			;15dd
	djnz borra_golpe_uno		;15de   ; hasta acabar
	ret			;15e0
pinta_fondo:		; La pantalla de la batalla: 32 x 26 casillas
	ld hl,00000h		;15e1   ; para principio de la fila
	ld (0caa6h),hl		;15e4   ; principio de la fila
	ld (0caa8h),hl		;15e7   ; a donde va la casilla
	ld (0caaah),hl		;15ea   ; que casilla de la lista
	ld (0caach),de		;15ed   ; la lista de casillas
	ld c,01ah		;15f1
pinta_fondo_fila:		; Una fila mas
	ld b,020h		;15f3
pinta_fondo_casilla:		; Una casilla mas
	ld de,(0caach)		;15f5   ; la lista de casillas
	ld hl,(0caaah)		;15f9   ; donde
	add hl,de			;15fc   ; la entrada que toca
	ld a,(hl)			;15fd   ; la casilla
	ld hl,(0caa8h)		;15fe   ; donde
	push bc			;1601
	call 0400fh		;1602   ; p_pinta_casilla: La casilla A en HL
	pop bc			;1605
	ld hl,(0caa8h)		;1606   ; a donde va la casilla
	ld d,000h		;1609   ; el numero, en 16 bits
	ld e,004h		;160b
	add hl,de			;160d
	ld (0caa8h),hl		;160e   ; a donde va la casilla
	ld hl,(0caaah)		;1611   ; que casilla de la lista
	inc hl			;1614
	ld (0caaah),hl		;1615   ; que casilla de la lista
	djnz pinta_fondo_casilla		;1618   ; hasta acabar
	ld hl,(0caa6h)		;161a   ; principio de la fila
	ld de,00400h		;161d   ; ocho lineas mas abajo: una fila de casillas
	add hl,de			;1620   ; la entrada que toca
	ld (0caa6h),hl		;1621   ; principio de la fila
	ld (0caa8h),hl		;1624   ; a donde va la casilla
	dec c			;1627
	jp nz,pinta_fondo_fila		;1628
	ret			;162b
colores_16:		; Los colores de linea de un sprite
	push ix		;162c
	push iy		;162e
	ld de,06c00h		;1630
	ld l,a			;1633
	ld h,000h		;1634   ; el numero, en 16 bits
	add hl,hl			;1636
	add hl,hl			;1637
	add hl,hl			;1638
	add hl,hl			;1639
	add hl,de			;163a
	push hl			;163b
	pop ix		;163c
	ld a,(iy+002h)		;163e   ; dibujo
	ld l,a			;1641
	ld h,000h		;1642   ; el numero, en 16 bits
	add hl,hl			;1644
	add hl,hl			;1645
	ld de,02715h		;1646   ; a donde: Sus colores de linea
	add hl,de			;1649   ; la entrada que toca
	push ix		;164a
	pop de			;164c
	ld bc,00010h		;164d   ; cuantos bytes 16
	call 04021h		;1650   ; p_a_vram: BC bytes de HL a la VRAM en DE
	pop iy		;1653
	pop ix		;1655
	ret			;1657
mueve_cabeza:		; La embestida: cambia de postura cada ocho cuadros
	ld a,(0cd4dh)		;1658   ; su cuenta
	dec a			;165b   ; uno menos
	ld (0cd4dh),a		;165c   ; su cuenta
	cp 0ffh		;165f
	ret nz			;1661
	ld a,008h		;1662   ; 8, para su cuenta
	ld (0cd4dh),a		;1664   ; su cuenta
	ld a,(0cd4ah)		;1667   ; LATIDO del color 7 (en la batalla, el golpe)
	cp 000h		;166a   ; vale 0?
	ret z			;166c
	ld a,(0cd4ch)		;166d   ; en que momento va
	cp 000h		;1670   ; vale 0?
	jr z,mueve_cabeza_empieza		;1672
	cp 002h		;1674
	jr z,mueve_cabeza_acaba		;1676
	jr $+36		;1678
mueve_cabeza_acaba:		; Vuelve a su sitio
	call sprites_quietos		;167a   ; Los 26 sprites en su sitio
	xor a			;167d   ; LATIDO del color 7 (en la batalla, a cero
	ld (0cd4ah),a		;167e   ; LATIDO del color 7 (en la batalla, el golpe)
	ret			;1681
mueve_cabeza_empieza:		; Por que postura empieza
	call sprites_quietos		;1682   ; Los 26 sprites en su sitio
	ld a,(0cd4bh)		;1685   ; si es el rayo o las llamas (en la batalla, la postura)
	ld e,a			;1688
	ld d,000h		;1689   ; el numero, en 16 bits
	ld hl,01699h		;168b   ; Las tres series de cinco posturas
	add hl,de			;168e   ; la entrada que toca
	ld a,(hl)			;168f
	ld (0cd4eh),a		;1690   ; la ida o la vuelta
	ld a,001h		;1693   ; 1, para en que momento va
	ld (0cd4ch),a		;1695   ; en que momento va
	ret			;1698

; ----------------------------------------------------------------------
; DATOS t_mueve: Las tres series de cinco posturas
;   0x1699..0x169c  (3 bytes)
DATA_t_mueve:
	defb 000h,005h,00ah	; 1699

; ======================================================================
; CODIGO 0x169c..0x16c8  (44 bytes)
; ======================================================================


mueve_cabeza_sigue:		; La siguiente postura
	ld a,(0cd4eh)		;169c   ; la ida o la vuelta
	add a,a			;169f   ; dos bytes por entrada
	ld l,a			;16a0
	ld h,000h		;16a1   ; el numero, en 16 bits
	ld de,016c8h		;16a3   ; Donde esta cada postura
	add hl,de			;16a6   ; la entrada que toca
	ld e,(hl)			;16a7
	inc hl			;16a8
	ld d,(hl)			;16a9
	ex de,hl			;16aa   ; la direccion de la tabla
	call cambia_sprites		;16ab   ; Mueve los sprites de la lista HL
	ld a,(0cd4eh)		;16ae   ; la ida o la vuelta
	inc a			;16b1   ; uno mas
	ld (0cd4eh),a		;16b2   ; la ida o la vuelta
	cp 005h		;16b5
	jr z,mueve_cabeza_fin		;16b7
	cp 00ah		;16b9
	jr z,mueve_cabeza_fin		;16bb
	cp 00fh		;16bd
	jr nc,mueve_cabeza_fin		;16bf
	ret			;16c1
mueve_cabeza_fin:		; Ya estan las cinco
	ld a,002h		;16c2   ; 2, para en que momento va
	ld (0cd4ch),a		;16c4   ; en que momento va
	ret			;16c7

; ----------------------------------------------------------------------
; DATOS t_posturas: Donde esta cada postura
;   0x16c8..0x16e6  (30 bytes)
DATA_t_posturas:
	defb 090h,017h,0b8h,017h,0e0h,017h,0b8h,017h,090h,017h,008h,018h,030h,018h,058h,018h	; 16c8  ............0.X.
	defb 030h,018h,008h,018h,080h,018h,093h,018h,0a6h,018h,093h,018h,080h,018h	; 16d8  0.............

; ======================================================================
; CODIGO 0x16e6..0x170d  (39 bytes)
; ======================================================================


sprites_quietos:		; Los 26 sprites en su sitio
	ld hl,0170dh		;16e6   ; Y, X, dibujo
	ld de,0c810h		;16e9   ; SPRITES: la copia de los 32
	ld bc,00074h		;16ec
	ldir		;16ef   ; la copia
	ld b,01ah		;16f1
	ld iy,0c810h		;16f3   ; SPRITES: la copia de los 32
	ld a,000h		;16f7
sprites_quietos_color:		; Los colores de uno mas
	push bc			;16f9
	push iy		;16fa
	push af			;16fc
	call colores_16		;16fd   ; Los colores de linea de un sprite
	pop af			;1700
	pop iy		;1701
	pop bc			;1703
	inc a			;1704
	ld de,00004h		;1705
	add iy,de		;1708
	djnz sprites_quietos_color		;170a   ; hasta acabar
	ret			;170c

; ----------------------------------------------------------------------
; DATOS t_sprites: Y, X, dibujo y color de los 26
;   0x170d..0x1775  (104 bytes)
DATA_t_sprites:
	defb 027h,068h,004h,000h,027h,068h,008h,000h,027h,068h,00ch,000h,01fh,078h,010h,000h	; 170d  'h..'h..'h...x..
	defb 01fh,078h,014h,000h,02fh,078h,018h,000h,02fh,078h,01ch,000h,04fh,050h,004h,000h	; 171d  .x../x../x..OP..
	defb 04fh,050h,008h,000h,04fh,050h,00ch,000h,047h,060h,010h,000h,047h,060h,014h,000h	; 172d  OP..OP..G`..G`..
	defb 057h,060h,018h,000h,057h,060h,01ch,000h,067h,068h,030h,000h,067h,068h,034h,000h	; 173d  W`..W`..gh0.gh4.
	defb 067h,068h,038h,000h,0e0h,000h,02ch,000h,0e0h,000h,028h,000h,0e0h,000h,02ch,000h	; 174d  gh8...,...(...,.
	defb 0e0h,000h,028h,000h,0e0h,000h,02ch,000h,0e0h,000h,028h,000h,0e0h,000h,03ch,000h	; 175d  ..(...,...(...<.
	defb 0e0h,000h,03ch,000h,0e0h,000h,03ch,000h	; 176d  ..<...<.

; ======================================================================
; CODIGO 0x1775..0x1790  (27 bytes)
; ======================================================================


cambia_sprites:		; Mueve los sprites de la lista HL: numero, Y y X, hasta un FEh
	ld a,(hl)			;1775
	cp 0feh		;1776
	ret z			;1778
	ld iy,0c810h		;1779   ; SPRITES: la copia de los 32
	ld e,(hl)			;177d
	ld d,000h		;177e   ; el numero, en 16 bits
	add iy,de		;1780
	inc hl			;1782
	ld a,(hl)			;1783
	ld (iy+000h),a		;1784   ; Y
	inc hl			;1787
	ld a,(hl)			;1788
	ld (iy+001h),a		;1789   ; X
	inc hl			;178c
	jp cambia_sprites		;178d

; ----------------------------------------------------------------------
; DATOS posturas: Las quince posturas: numero de sprite, Y y X
;   0x1790..0x18b9  (297 bytes)
DATA_posturas:
	defb 000h,027h,060h,004h,027h,060h,008h,027h,060h,00ch,01fh,070h,010h,01fh,070h,014h	; 1790  .'`.'`.'`..p..p.
	defb 02fh,070h,018h,02fh,070h,044h,01fh,080h,048h,02fh,080h,04ch,0e0h,000h,050h,0e0h	; 17a0  /p./pD..H/.L..P.
	defb 000h,054h,0e0h,000h,058h,0e0h,000h,0feh,000h,027h,058h,004h,027h,058h,008h,027h	; 17b0  .T..X....'X.'X.'
	defb 058h,00ch,01fh,068h,010h,01fh,068h,014h,02fh,068h,018h,02fh,068h,044h,01fh,078h	; 17c0  X..h..h./h./hD.x
	defb 048h,02fh,078h,04ch,01fh,080h,050h,02fh,080h,054h,0e0h,000h,058h,0e0h,000h,0feh	; 17d0  H/xL..P/.T..X...
	defb 000h,027h,050h,004h,027h,050h,008h,027h,050h,00ch,01fh,060h,010h,01fh,060h,014h	; 17e0  .'P.'P.'P..`..`.
	defb 02fh,060h,018h,02fh,060h,044h,01fh,070h,048h,02fh,070h,04ch,01fh,078h,050h,02fh	; 17f0  /`./`D.pH/pL.xP/
	defb 078h,054h,01fh,080h,058h,02fh,080h,0feh,01ch,04fh,048h,020h,04fh,048h,024h,04fh	; 1800  xT..X/...OH OH$O
	defb 048h,028h,047h,058h,02ch,047h,058h,030h,057h,058h,034h,057h,058h,044h,047h,068h	; 1810  H(GX,GX0WX4WXDGh
	defb 048h,057h,068h,04ch,0e0h,000h,050h,0e0h,000h,054h,0e0h,000h,058h,0e0h,000h,0feh	; 1820  HWhL..P..T..X...
	defb 01ch,04fh,040h,020h,04fh,040h,024h,04fh,040h,028h,047h,050h,02ch,047h,050h,030h	; 1830  .O@ O@$O@(GP,GP0
	defb 057h,050h,034h,057h,050h,044h,047h,060h,048h,057h,060h,04ch,047h,068h,050h,057h	; 1840  WP4WPDG`HW`LGhPW
	defb 068h,054h,0e0h,000h,058h,0e0h,000h,0feh,01ch,04fh,038h,020h,04fh,038h,024h,04fh	; 1850  hT..X....O8 O8$O
	defb 038h,028h,047h,048h,02ch,047h,048h,030h,057h,048h,034h,057h,048h,044h,047h,058h	; 1860  8(GH,GH0WH4WHDGX
	defb 048h,057h,058h,04ch,047h,060h,050h,057h,060h,054h,047h,068h,058h,057h,068h,0feh	; 1870  HWXLG`PW`TGhXWh.
	defb 038h,067h,060h,03ch,067h,060h,040h,067h,060h,05ch,067h,070h,060h,0e0h,000h,064h	; 1880  8g`<g`@g`\gp`..d
	defb 0e0h,000h,0feh,038h,067h,058h,03ch,067h,058h,040h,067h,058h,05ch,067h,068h,060h	; 1890  ...8gX<gX@gX\gh`
	defb 067h,070h,064h,0e0h,000h,0feh,038h,067h,050h,03ch,067h,050h,040h,067h,050h,05ch	; 18a0  gpd...8gP<gP@gP\
	defb 067h,060h,060h,067h,068h,064h,067h,070h,0feh	; 18b0  g``ghdgp.

; ======================================================================
; CODIGO 0x18b9..0x1a41  (392 bytes)
; ======================================================================


cede_b:		; Le deja el turno al bucle principal
	push af			;18b9
	push bc			;18ba
	push de			;18bb
	push hl			;18bc
	push ix		;18bd
	push iy		;18bf
	ld hl,(0cb95h)		;18c1   ; PILA_OTRA: la pila de la tarea que espera
	ld (0cb95h),sp		;18c4   ; PILA_OTRA: la pila de la tarea que espera
	ld sp,hl			;18c8
	ret			;18c9

; ----------------------------------------------------------------------
; ===== Elegir las ordenes: ocho menus, uno por cabeza =====
; ----------------------------------------------------------------------
turno_ordenes:		; Le da el turno a la otra tarea, y la primera vez la pone en marcha
	ld a,(0cd53h)		;18ca   ; ORDENES: 1 elegir, 2 la otra tarea, FEh perdida, FFh ganada
	cp 002h		;18cd   ; vale 2?
	jr nz,ordenes		;18cf
	ld hl,(0cb95h)		;18d1   ; PILA_OTRA: la pila de la tarea que espera
	ld (0cb95h),sp		;18d4   ; PILA_OTRA: la pila de la tarea que espera
	ld sp,hl			;18d8
	pop iy		;18d9
	pop ix		;18db
	pop hl			;18dd
	pop de			;18de
	pop bc			;18df
	pop af			;18e0
	ret			;18e1
ordenes:		; Pinta el retrato y pregunta cabeza por cabeza
	ld hl,0cc89h		;18e2   ; la pila de la tarea del guion
	ld (0cb95h),sp		;18e5   ; PILA_OTRA: la pila de la tarea que espera
	ld sp,hl			;18e9
	call 04006h		;18ea   ; p_apaga: Apaga la pantalla
	call borra_ventanas		;18ed   ; La ventana del menu
	call retrato		;18f0   ; El retrato, abajo a la derecha
	call 04009h		;18f3   ; p_enciende: Enciende la pantalla
	ld a,(0cd53h)		;18f6   ; ORDENES: 1 elegir, 2 la otra tarea, FEh perdida, FFh ganada
	cp 001h		;18f9   ; vale 1?
	jp nz,acaba_batalla		;18fb
	ld a,002h		;18fe   ; 2, para ORDENES
	ld (0cd53h),a		;1900   ; ORDENES: 1 elegir, 2 la otra tarea, FEh perdida, FFh ganada
	ld b,000h		;1903   ; el numero, en 16 bits
orden_cabeza:		; La que toca
	ld a,b			;1905
	ld (0ccabh),a		;1906   ; ACUMULADOR del guion
	ld (0cd87h),a		;1909   ; la cabeza que se escribe
	add a,a			;190c
	add a,a			;190d   ; dos bytes por entrada
	ld e,a			;190e
	ld d,000h		;190f   ; el numero, en 16 bits
	ld ix,0cd66h		;1911   ; CABEZAS: cuatro bytes cada una
	add ix,de		;1915
	ld a,(ix+000h)		;1917   ; esta despierta?
	or a			;191a   ; es cero?
	jr nz,orden_menu		;191b
	ld a,013h		;191d   ; "esta inmovilizada", y a otra
	call escribe_mensaje		;191f   ; El mensaje A de JKDATA
	ld a,(0cb6eh)		;1922   ; que boton ha cerrado el mensaje
	and 020h		;1925
	jr z,orden_siguiente		;1927
	ld a,b			;1929
	or a			;192a
	jr z,orden_cabeza		;192b
	dec b			;192d
	jr orden_cabeza		;192e
orden_menu:		; El menu de cinco renglones
	ld a,012h		;1930   ; el mensaje 18
	call escribe_mensaje		;1932   ; El mensaje A de JKDATA
	ld a,011h		;1935   ; el menu 17
	call abre_menu		;1937   ; El menu A de JKDATA
	ld a,(0cae7h)		;193a   ; ELECCION: el renglon, con el bit 7 si es el segundo boton
	and a			;193d
	jp p,orden_elegida		;193e   ; con el segundo boton, a la cabeza anterior
	ld a,b			;1941
	or a			;1942
	jr z,orden_cabeza		;1943
	dec b			;1945
	jr orden_cabeza		;1946
orden_elegida:		; El quinto renglon solo ensenya la vida
	cp 004h		;1948
	jr nz,orden_apunta		;194a
	ld a,(0cd5ch)		;194c   ; el mensaje
	ld (0ccabh),a		;194f   ; ACUMULADOR del guion
	ld a,014h		;1952   ; el mensaje 20
	call escribe_mensaje		;1954   ; El mensaje A de JKDATA
	jp orden_cabeza		;1957
orden_apunta:		; La orden de esta cabeza
	ld (ix+001h),a		;195a   ; su orden
orden_siguiente:		; La siguiente
	inc b			;195d
	ld a,b			;195e
	cp 008h		;195f
	jr nz,orden_cabeza		;1961
	xor a			;1963   ; ORDENES, a cero
	ld (0cd53h),a		;1964   ; ORDENES: 1 elegir, 2 la otra tarea, FEh perdida, FFh ganada
	ld b,008h		;1967   ; cuantas defienden
	ld c,000h		;1969
	ld a,003h		;196b
	ld hl,0cd67h		;196d   ; la orden de la primera cabeza
	ld de,00004h		;1970
cuenta_defensas:		; Una mas
	cp (hl)			;1973
	jr nz,cuenta_defensas_uno		;1974
	inc c			;1976
cuenta_defensas_uno:		; Las ocho
	add hl,de			;1977
	djnz cuenta_defensas		;1978   ; hasta acabar
	ld a,c			;197a
	ld (0cd59h),a		;197b   ; cuantas cabezas defienden
	call 04006h		;197e   ; p_apaga: Apaga la pantalla
	call cede_b		;1981   ; Le deja el turno al bucle principal
ordenes_fin:		; Hasta la proxima ronda
	jp ordenes_fin		;1984
escribe_mensaje:		; El mensaje A de JKDATA.COM (0x3000), y espera a que se escriba
	add a,a			;1987
	ld hl,03000h		;1988
	ld d,000h		;198b   ; el numero, en 16 bits
	ld e,a			;198d
	add hl,de			;198e
	ld e,(hl)			;198f
	inc hl			;1990
	ld d,(hl)			;1991
	ld hl,08000h		;1992   ; las direcciones estan pensadas para 0xB000
	add hl,de			;1995   ; la entrada que toca
escribe_texto:		; El texto HL
	ld (0cb0ah),hl		;1996   ; TEXTO: por donde va; en las pantallas, el numero
	xor a			;1999   ; TEXTO_ESTADO, a cero
	ld (0caf2h),a		;199a   ; TEXTO_ESTADO
	ld hl,0cb70h		;199d   ; la peticion
	call pide		;19a0   ; Enciende la peticion
	ret			;19a3
pide:		; Enciende la peticion y espera
	ld (hl),001h		;19a4
pide_uno:		; Un turno mas
	call cede_b		;19a6   ; Le deja el turno al bucle principal
	ld a,(hl)			;19a9
	and a			;19aa
	jr nz,pide_uno		;19ab
	ret			;19ad
abre_menu:		; El menu A de JKDATA.COM
	add a,a			;19ae
	ld hl,03000h		;19af
	ld d,000h		;19b2   ; el numero, en 16 bits
	ld e,a			;19b4
	add hl,de			;19b5
	ld e,(hl)			;19b6
	inc hl			;19b7
	ld d,(hl)			;19b8
	ld hl,08000h		;19b9   ; la peticion
	add hl,de			;19bc   ; la entrada que toca
	ld (0cb0ah),hl		;19bd   ; TEXTO: por donde va; en las pantallas, el numero
	ld a,002h		;19c0   ; 2, para MENU_ESTADO
	ld (0c80ch),a		;19c2   ; MENU_ESTADO: 0 escribir, 1 elegir, 2 borrar
	ld hl,0cb6fh		;19c5   ; la peticion
	call pide		;19c8   ; Enciende la peticion
	ret			;19cb
acaba_batalla:		; Ha ganado (FFh) o ha perdido
	ld a,(0cd53h)		;19cc   ; ORDENES: 1 elegir, 2 la otra tarea, FEh perdida, FFh ganada
	ld b,a			;19cf
	ld a,002h		;19d0   ; 2, para ORDENES
	ld (0cd53h),a		;19d2   ; ORDENES: 1 elegir, 2 la otra tarea, FEh perdida, FFh ganada
	ld a,b			;19d5
	cp 0ffh		;19d6
	jr z,gana		;19d8
	ld a,009h		;19da   ; la musica 9
	call 04000h		;19dc   ; p_musica: Musica A
	ld hl,01bcfh		;19df   ; "es una herida mortal"
	call escribe_texto		;19e2   ; El texto HL
	ld d,000h		;19e5   ; que color
acaba_apaga:		; Apaga los colores uno a uno
	ld a,000h		;19e7   ; rojo y azul
	ld e,000h		;19e9   ; verde
	push de			;19eb
	call 04024h		;19ec   ; p_color: Color D = A
	pop de			;19ef
	ld b,005h		;19f0
acaba_apaga_espera:		; Cinco cuadros
	call cede_b		;19f2   ; Le deja el turno al bucle principal
	djnz acaba_apaga_espera		;19f5   ; hasta acabar
	inc d			;19f7
	ld a,d			;19f8
	cp 010h		;19f9
	jp nz,acaba_apaga		;19fb
	call esconde		;19fe   ; Los 32 sprites, fuera
	call 04006h		;1a01   ; p_apaga: Apaga la pantalla
	call paleta_batalla		;1a04   ; La paleta
	call cede_b		;1a07   ; Le deja el turno al bucle principal
	ld hl,0c805h		;1a0a   ; ETAPA
	dec (hl)			;1a0d   ; otra vez a la fase 7
	xor a			;1a0e
	inc hl			;1a0f
	ld (hl),a			;1a10
	inc hl			;1a11
	ld (hl),a			;1a12
	inc hl			;1a13
	ld (hl),a			;1a14
	ld a,001h		;1a15   ; que el guion sepa que viene de perder
	ld (0c80bh),a		;1a17   ; PERDIDA: se viene de perder la batalla final
acaba_espera:		; Hasta que se cargue
	call cede_b		;1a1a   ; Le deja el turno al bucle principal
	jr acaba_espera		;1a1d
gana:		; Los destellos, y a la etapa siguiente: el final
	call destellos_final		;1a1f   ; Diez tandas de destellos
	call esconde		;1a22   ; Los 32 sprites, fuera
	call 04006h		;1a25   ; p_apaga: Apaga la pantalla
	call cede_b		;1a28   ; Le deja el turno al bucle principal
	ld hl,0c805h		;1a2b   ; ETAPA
	inc (hl)			;1a2e
	xor a			;1a2f
	inc hl			;1a30
	ld (hl),a			;1a31
	inc hl			;1a32
	ld (hl),a			;1a33
	inc hl			;1a34
	ld (hl),a			;1a35
	jr acaba_espera		;1a36
copia_habla:		; Copia de la orden 3B de MAIN.COM. No la llama nadie
	ld a,001h		;1a38   ; 1, para HABLA
	ld (0cb2fh),a		;1a3a   ; HABLA: el retrato mueve la boca
	ld (0ccc1h),a		;1a3d   ; SE_MUEVE: lo que habla mueve la boca
copia_ret:		; Un `ret`. No lo llama nadie
	ret			;1a40

; ----------------------------------------------------------------------
; DATOS copias_viejas: Mas copias de ordenes de MAIN.COM, con las direcciones
;   de aqui: 37, 38, 39 y 3A. No las llama nadie
;   0x1a41..0x1a71  (48 bytes)
DATA_copias_viejas:
	defb 03eh,002h,032h,02fh,0cbh,0c9h,0afh,032h,0afh,0cch,03eh,0ffh,032h,0c1h,0cch,032h	; 1a41  >.2/...2..>.2..2
	defb 053h,0cbh,0c9h,0afh,032h,053h,0cbh,03ah,0afh,0cch,0b7h,0c8h,03eh,0ffh,032h,0afh	; 1a51  S...2S.:....>.2.
	defb 0cch,0c9h,03eh,0ffh,032h,0c1h,0cch,032h,064h,0cbh,0c9h,0afh,032h,064h,0cbh,0c9h	; 1a61  ..>.2..2d...2d..

; ======================================================================
; CODIGO 0x1a71..0x1ac2  (81 bytes)
; ======================================================================


copia_relampago:		; Copia de la orden 49. No la llama nadie
	ld b,008h		;1a71
copia_relampago_uno:		; Uno mas
	ld a,044h		;1a73   ; 68, para el ajuste de la pantalla
	ld (0ccadh),a		;1a75   ; el ajuste de la pantalla
	ld a,001h		;1a78   ; 1, para hay que ponerlo
	ld (0ccaeh),a		;1a7a   ; hay que ponerlo
	ld a,001h		;1a7d
	call cede_b		;1a7f   ; Le deja el turno al bucle principal
	xor a			;1a82   ; el ajuste de la pantalla, a cero
	ld (0ccadh),a		;1a83   ; el ajuste de la pantalla
	ld a,001h		;1a86   ; 1, para hay que ponerlo
	ld (0ccaeh),a		;1a88   ; hay que ponerlo
	ld a,001h		;1a8b
	call cede_b		;1a8d   ; Le deja el turno al bucle principal
	djnz copia_relampago_uno		;1a90   ; hasta acabar
	ret			;1a92
borra_ventanas:		; La ventana del menu y la de abajo
	ld hl,00050h		;1a93   ; donde
	ld b,010h		;1a96   ; cuantas 16
borra_ventanas_menu:		; Una fila mas
	push bc			;1a98
	push hl			;1a99
	ld de,01ac2h		;1a9a   ; que casillas: Una fila vacia
	ld b,00ch		;1a9d   ; cuantas 12
	call 0400ch		;1a9f   ; p_pinta_fila: B casillas de DE en HL
	pop hl			;1aa2
	pop bc			;1aa3
	ld de,00400h		;1aa4   ; ocho lineas mas abajo: una fila de casillas
	add hl,de			;1aa7   ; la entrada que toca
	djnz borra_ventanas_menu		;1aa8   ; hasta acabar
	ld hl,04000h		;1aaa   ; donde
	ld b,00bh		;1aad   ; cuantas 11
borra_ventanas_texto:		; Una fila mas
	push bc			;1aaf
	push hl			;1ab0
	ld de,01ac2h		;1ab1   ; que casillas: Una fila vacia
	ld b,020h		;1ab4   ; cuantas 32
	call 0400ch		;1ab6   ; p_pinta_fila: B casillas de DE en HL
	pop hl			;1ab9
	pop bc			;1aba
	ld de,00400h		;1abb   ; ocho lineas mas abajo: una fila de casillas
	add hl,de			;1abe   ; la entrada que toca
	djnz borra_ventanas_texto		;1abf   ; hasta acabar
	ret			;1ac1

; ----------------------------------------------------------------------
; DATOS t_vacia: Una fila vacia
;   0x1ac2..0x1ae2  (32 bytes)
DATA_t_vacia:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1ac2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1ad2  ................

; ======================================================================
; CODIGO 0x1ae2..0x1b65  (131 bytes)
; ======================================================================


escribe_resultado:		; Escribe el mensaje de la ficha con su numero y su cabeza
	ld a,(0cd60h)		;1ae2   ; MENSAJE que toca
	cp 0ffh		;1ae5   ; vale 255?
	ret z			;1ae7
	ld a,(0cd61h)		;1ae8   ; se esta escribiendo
	or a			;1aeb   ; es cero?
	jr nz,escribe_resultado_espera		;1aec
	ld a,0ffh		;1aee   ; 255, para se esta escribiendo
	ld (0cd61h),a		;1af0   ; se esta escribiendo
	xor a			;1af3   ; TEXTO_ESTADO, a cero
	ld (0caf2h),a		;1af4   ; TEXTO_ESTADO
	ld a,001h		;1af7   ; 1, para PIDE_TEXTO
	ld (0cb70h),a		;1af9   ; PIDE_TEXTO
	ld a,(0cd58h)		;1afc   ; el danio
	ld (0ccabh),a		;1aff   ; ACUMULADOR del guion
	ld a,(0cd57h)		;1b02   ; que cabeza
	ld (0cd87h),a		;1b05   ; la cabeza que se escribe
	ld a,(0cd60h)		;1b08   ; MENSAJE que toca
	add a,a			;1b0b
	ld hl,03000h		;1b0c
	ld b,000h		;1b0f   ; el numero, en 16 bits
	ld c,a			;1b11
	add hl,bc			;1b12
	ld c,(hl)			;1b13
	inc hl			;1b14
	ld b,(hl)			;1b15
	ld hl,08000h		;1b16
	add hl,bc			;1b19
	ld (0cb0ah),hl		;1b1a   ; TEXTO: por donde va; en las pantallas, el numero
	ret			;1b1d
escribe_resultado_espera:		; Ya esta?
	ld a,(0cb70h)		;1b1e   ; PIDE_TEXTO
	or a			;1b21   ; es cero?
	ret nz			;1b22   ; ahora no
	ld a,0ffh		;1b23   ; 255, para MENSAJE que toca
	ld (0cd60h),a		;1b25   ; MENSAJE que toca
	ret			;1b28
retrato:		; El retrato, abajo a la derecha
	ld a,004h		;1b29   ; 4, para TANDA
	ld (0c890h),a		;1b2b   ; TANDA: de que 256 casillas
	xor a			;1b2e   ; fila del retrato, a cero
	ld (0cb2ch),a		;1b2f   ; fila del retrato
	ld hl,04858h		;1b32   ; para sitio de la fila del retrato
	ld (0cb2dh),hl		;1b35   ; sitio de la fila del retrato
retrato_fila:		; Una fila mas
	ld a,(0cb2ch)		;1b38   ; fila del retrato
	sla a		;1b3b
	sla a		;1b3d
	sla a		;1b3f
	ld l,a			;1b41
	ld h,000h		;1b42   ; el numero, en 16 bits
	ld de,01b65h		;1b44   ; que casillas: Sus 64 casillas
	add hl,de			;1b47   ; la entrada que toca
	ex de,hl			;1b48
	ld b,008h		;1b49   ; cuantas
	ld hl,(0cb2dh)		;1b4b   ; donde
	call 0400ch		;1b4e   ; p_pinta_fila: B casillas de DE en HL
	ld a,(0cb2eh)		;1b51   ; su Y
	add a,004h		;1b54
	ld (0cb2eh),a		;1b56   ; su Y
	ld a,(0cb2ch)		;1b59   ; fila del retrato
	inc a			;1b5c   ; uno mas
	ld (0cb2ch),a		;1b5d   ; fila del retrato
	cp 008h		;1b60
	jr nz,retrato_fila		;1b62
	ret			;1b64

; ----------------------------------------------------------------------
; DATOS t_retrato_b: Sus 64 casillas
;   0x1b65..0x1ba5  (64 bytes)
DATA_t_retrato_b:
	defb 004h,005h,006h,007h,008h,009h,00ah,042h,00bh,030h,031h,032h,033h,034h,035h,042h	; 1b65  .......B.012345B
	defb 00ch,00dh,02eh,001h,002h,003h,00eh,00fh,010h,011h,043h,012h,013h,044h,014h,015h	; 1b75  ..........C..D..
	defb 02ch,016h,017h,04ch,04dh,018h,019h,02ch,02ch,01ah,01bh,052h,053h,01ch,01dh,02ch	; 1b85  ,..LM..,,..RS..,
	defb 01eh,01fh,054h,055h,022h,023h,024h,025h,026h,027h,028h,045h,029h,02ah,02dh,02bh	; 1b95  ..TU"#$%&'(E)*-+

; ----------------------------------------------------------------------
; DATOS t_retrato_b_sobra: Un cero
;   0x1ba5..0x1ba6  (1 bytes)
DATA_t_retrato_b_sobra:
	defb 000h	; 1ba5

; ======================================================================
; CODIGO 0x1ba6..0x1bcf  (41 bytes)
; ======================================================================


destellos_final:		; Diez tandas de destellos
	call 04015h		;1ba6   ; p_calla: Calla
	ld a,001h		;1ba9   ; el ruido
	call 04012h		;1bab   ; p_ruido: Ruido A
	ld a,00ah		;1bae
destellos_final_uno:		; Una mas
	push af			;1bb0
	cp 004h		;1bb1
	jr z,destellos_final_ruido		;1bb3
	cp 007h		;1bb5
	jr nz,destellos_final_pide		;1bb7
destellos_final_ruido:		; Con ruido, en tres de ellas
	ld a,001h		;1bb9   ; el ruido
	call 04012h		;1bbb   ; p_ruido: Ruido A
destellos_final_pide:		; El destello lo hace MAIN.COM en su interrupcion
	ld hl,0ccceh		;1bbe   ; DESTELLO: 1 blanco, 2 rojo
	ld (hl),001h		;1bc1
destellos_final_espera:		; Hasta que acabe
	call cede_b		;1bc3   ; Le deja el turno al bucle principal
	ld a,(hl)			;1bc6
	and a			;1bc7
	jr nz,destellos_final_espera		;1bc8
	pop af			;1bca
	dec a			;1bcb
	jr nz,destellos_final_uno		;1bcc
	ret			;1bce

; ----------------------------------------------------------------------
; DATOS t_muere: "Es una herida mortal: Kujaku se queda sin fuerzas..."
;   0x1bcf..0x1bfb  (44 bytes)
DATA_t_muere:
	defb 0b0h,0bah,0dah,0b6h,0deh,020h,0c1h,0d2h,0b2h,0bch,0aeh,0b3h,0c4h,020h,0c5h,0afh	; 1bcf  ..... ....... ..
	defb 0c0h,00dh,020h,041h,0cah,020h,0bfh,0c9h,0cah,0deh,0c6h,020h,0c1h,0b6h,0d7h,0c2h	; 1bdf  .. A. ..... ....
	defb 0b7h,0c3h,00dh,020h,0c0h,0b5h,0dah,0c0h,0a5h,0b0h,00dh,002h	; 1bef  ... ........

; ======================================================================
; CODIGO 0x1bfb..0x1c0d  (18 bytes)
; ======================================================================


paleta_batalla:		; La paleta
	ld hl,01c0dh		;1bfb   ; la paleta: Los 16 colores, a tres bytes
	ld de,0caaeh		;1bfe   ; la paleta que se esta preparando
	ld bc,00030h		;1c01
	ldir		;1c04   ; la copia
	ld hl,0caaeh		;1c06   ; la paleta
	call 04003h		;1c09   ; p_paleta_3: Paleta de 16 colores a tres bytes
	ret			;1c0c

; ----------------------------------------------------------------------
; DATOS p_batalla: Los 16 colores, a tres bytes
;   0x1c0d..0x1c3d  (48 bytes)
DATA_p_batalla:
	defb 000h,000h,000h,000h,000h,000h,007h,007h,007h,005h,002h,007h,006h,001h,003h,007h	; 1c0d  ................
	defb 007h,002h,007h,004h,000h,000h,000h,003h,007h,005h,003h,001h,004h,007h,000h,002h	; 1c1d  ................
	defb 005h,006h,001h,001h,007h,007h,007h,006h,003h,001h,007h,004h,002h,007h,005h,003h	; 1c2d  ................

; ----------------------------------------------------------------------
; DATOS m_batalla: La pantalla: 26 filas de 32 casillas
;   0x1c3d..0x1f7d  (832 bytes)
DATA_m_batalla:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,015h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 1c3d  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,015h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 1c5d  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,015h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 1c7d  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,015h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 1c9d  ................................
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,01ah,000h,000h,0ffh,014h,015h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 1cbd  ................................
	defb 0ffh,0ffh,0ffh,0ffh,001h,000h,0ffh,0ffh,0ffh,0ffh,018h,01bh,01dh,01eh,0ffh,016h,017h,025h,026h,027h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 1cdd  .................%&'............
	defb 0ffh,0ffh,0ffh,0ffh,002h,003h,0ffh,0ffh,0ffh,0ffh,019h,01ch,01fh,020h,000h,014h,015h,028h,029h,02ah,056h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 1cfd  ............. ...()*V...........
	defb 0ffh,0ffh,0ffh,0ffh,004h,005h,0ffh,0ffh,0ffh,021h,0ffh,0ffh,0ffh,000h,000h,0ffh,014h,015h,07fh,02bh,057h,058h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 1d1d  .........!.........+WX..........
	defb 000h,000h,000h,000h,006h,007h,000h,000h,000h,022h,000h,000h,000h,000h,000h,000h,016h,017h,07fh,02ch,059h,05ah,05bh,05ch,05dh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 1d3d  .........".........,YZ[\].......
	defb 000h,000h,000h,008h,009h,00ah,00bh,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,015h,02dh,02eh,05eh,05fh,060h,07fh,061h,062h,07fh,07fh,07fh,07fh,07fh,07fh	; 1d5d  ..................-.^_`.ab......
	defb 000h,000h,000h,00ch,000h,000h,011h,000h,000h,000h,000h,000h,000h,000h,02fh,030h,031h,014h,015h,07fh,063h,064h,07fh,065h,066h,067h,07fh,07fh,07fh,07fh,07fh,07fh	; 1d7d  ............../01...cd.efg......
	defb 000h,000h,000h,00dh,00eh,00fh,010h,000h,000h,000h,000h,000h,000h,000h,032h,033h,034h,035h,036h,015h,068h,069h,06ah,06bh,06ch,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 1d9d  ..............23456.hijkl.......
	defb 0ffh,0ffh,0ffh,000h,012h,013h,000h,0ffh,0ffh,0ffh,000h,000h,0ffh,000h,000h,000h,037h,038h,039h,03ah,06dh,06eh,06fh,070h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 1dbd  ................789:mnop........
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,0ffh,0ffh,0ffh,0ffh,000h,000h,0ffh,000h,000h,000h,0ffh,03bh,03ch,03dh,071h,072h,073h,074h,099h,07fh,07fh,07fh,09ah,09bh,07fh,07fh	; 1ddd  .................;<=qrst........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,03eh,03fh,040h,041h,042h,075h,076h,07fh,07fh,09ch,09dh,07fh,09eh,09fh,0a0h,07fh,07fh	; 1dfd  ...............>?@ABuv..........
	defb 0ffh,047h,023h,024h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,016h,043h,044h,07eh,07eh,064h,07fh,07fh,07fh,0a1h,0a2h,0a3h,0a4h,0a5h,0a6h,07fh,07fh	; 1e1d  .G#$............CD~~d...........
	defb 000h,048h,04ch,04dh,04eh,04fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,015h,045h,046h,07eh,081h,07fh,07fh,07fh,0a7h,0a8h,0a9h,0aah,0abh,07fh,07fh,07fh	; 1e3d  .HLMNO...........EF~............
	defb 000h,049h,04bh,000h,050h,051h,000h,000h,000h,000h,000h,000h,000h,000h,016h,017h,017h,079h,07eh,07ah,07bh,07fh,07fh,07fh,0ach,000h,0adh,0aeh,0afh,07fh,07fh,07fh	; 1e5d  .IK.PQ...........y~z{...........
	defb 000h,04ah,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,016h,017h,07fh,07ch,080h,07eh,081h,07fh,07fh,07fh,07fh,0b0h,0b1h,0b2h,0b3h,0b4h,0b5h,07fh,07fh	; 1e7d  .J..............|.~.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,016h,017h,07fh,07fh,082h,07eh,07eh,083h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,0b6h,0b7h,0b8h,07fh,07fh	; 1e9d  .................~~.............
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,016h,017h,07fh,07fh,07fh,084h,07eh,07eh,085h,086h,087h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 1ebd  .................~~.............
	defb 054h,055h,052h,053h,054h,055h,054h,055h,054h,055h,016h,017h,07fh,07fh,07fh,07fh,088h,089h,07eh,07eh,07eh,08ah,08bh,08ch,090h,091h,091h,091h,091h,091h,091h,091h	; 1edd  TURSTUTUTU........~~~...........
	defb 0bah,0bbh,0b9h,0bah,0bbh,0b9h,0bah,0bbh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,08eh,08fh,07eh,07eh,07eh,07eh,07eh,07eh,07eh,07eh,07eh,07eh,07eh,07eh,07eh	; 1efd  ...................~~~~~~~~~~~~~
	defb 0bch,0bdh,0beh,0bch,0bdh,0beh,0bch,0bdh,0bbh,0b9h,0bah,0bbh,07fh,07fh,0b9h,0bah,0bbh,07fh,08eh,089h,07eh,07eh,07eh,07eh,07eh,07eh,07eh,07eh,07eh,07eh,07eh,07eh	; 1f1d  ....................~~~~~~~~~~~~
	defb 0bch,0bdh,0beh,0bch,0bdh,0beh,0beh,0bah,0bbh,0b9h,0bbh,07fh,0b9h,0bah,0bbh,07fh,07fh,07fh,07fh,092h,093h,089h,07eh,07eh,07eh,07eh,07eh,07eh,07eh,07eh,07eh,07eh	; 1f3d  ......................~~~~~~~~~~
	defb 0bch,0bdh,0beh,0bch,0bdh,0beh,0bch,0bdh,0beh,0bdh,0beh,0b9h,0bah,0bah,0bbh,0b9h,0bah,0bbh,07fh,07fh,07fh,094h,095h,096h,089h,07eh,07eh,07eh,07eh,07eh,07eh,07eh	; 1f5d  .........................~~~~~~~

; ======================================================================
; CODIGO 0x1f7d..0x20ed  (368 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Los textos y los menus: copia de los de MAIN.COM (0x5E30 y 0x5C49), con otro juego de letras y los mensajes en la RAM =====
; ----------------------------------------------------------------------
b_texto:		; Turno de los textos
	ld a,(0cb70h)		;1f7d   ; PIDE_TEXTO
	or a			;1f80   ; es cero?
	ret z			;1f81   ; no toca
	ld a,(0ccbdh)		;1f82   ; PAUSA hasta la letra siguiente
	or a			;1f85   ; es cero?
	jr z,b_texto_boton		;1f86
	dec a			;1f88   ; uno menos
	ld (0ccbdh),a		;1f89   ; PAUSA hasta la letra siguiente
	ret			;1f8c
b_texto_boton:		; Si espera un boton
	ld a,(0ccbbh)		;1f8d   ; ESPERA un boton
	or a			;1f90   ; es cero?
	jr z,b_texto_estado		;1f91
	ld a,(0c801h)		;1f93   ; PULSADOS: lo que se acaba de apretar
	and 030h		;1f96   ; cualquiera de los dos botones
	ret z			;1f98
	ld (0cb6eh),a		;1f99   ; que boton ha cerrado el mensaje
	xor a			;1f9c   ; ESPERA un boton, a cero
	ld (0ccbbh),a		;1f9d   ; ESPERA un boton
	ld a,0ffh		;1fa0   ; 255, para SE_MUEVE
	ld (0ccc1h),a		;1fa2   ; SE_MUEVE: lo que habla mueve la boca
b_texto_estado:		; Segun el estado
	ld a,(0caf2h)		;1fa5   ; TEXTO_ESTADO
	or a			;1fa8   ; es cero?
	jp z,b_texto_empieza		;1fa9
	cp 001h		;1fac
	jp z,b_texto_letra		;1fae
	cp 002h		;1fb1
	jp z,b_texto_hecho		;1fb3
	cp 003h		;1fb6
	jp z,b_texto_borra_y_acaba		;1fb8
	ret			;1fbb
b_texto_empieza:		; Borra la ventana
	call b_borra		;1fbc   ; Borra la ventana
	ld a,001h		;1fbf   ; 1, para TEXTO_ESTADO
	ld (0caf2h),a		;1fc1   ; TEXTO_ESTADO
	xor a			;1fc4   ; ALFABETO, a cero
	ld (0ccbeh),a		;1fc5   ; ALFABETO: el segundo
	ld a,0ffh		;1fc8   ; 255, para SE_MUEVE
	ld (0ccc1h),a		;1fca   ; SE_MUEVE: lo que habla mueve la boca
	ret			;1fcd
b_texto_letra:		; La letra siguiente
	call b_lee_texto		;1fce   ; El siguiente byte
	cp 02ah		;1fd1   ; `*`: el numero de la cabeza. En MAIN.COM no esta
	jp z,b_inserta_cabeza		;1fd3
	cp 05ch		;1fd6
	jp z,b_escribe_numero		;1fd8
	cp 026h		;1fdb
	jp z,b_inserta_puntos		;1fdd
	cp 024h		;1fe0
	jp z,b_inserta_danio		;1fe2
	cp 041h		;1fe5
	jp z,b_inserta_kujaku		;1fe7
	cp 025h		;1fea
	jp z,b_inserta_enemigo		;1fec
	cp 03eh		;1fef
	jr nz,b_texto_menor		;1ff1
	jp b_texto		;1ff3
b_texto_menor:		; Las marcas de la boca, aqui, no hacen nada
	cp 03ch		;1ff6
	jr nz,b_texto_2		;1ff8
	jp b_texto		;1ffa
b_texto_2:		; Nada
	cp 029h		;1ffd
	jr nz,b_texto_3		;1fff
	jp b_texto		;2001
b_texto_3:		; Nada
	cp 028h		;2004
	jr nz,b_texto_4		;2006
	jp b_texto		;2008
b_texto_4:		; Nada
	cp 05dh		;200b
	jr nz,b_texto_5		;200d
	jp b_texto		;200f
b_texto_5:		; Nada
	cp 05bh		;2012
	jr nz,b_texto_6		;2014
	jp b_texto		;2016
b_texto_6:		; Las demas
	cp 07bh		;2019
	ret z			;201b
	cp 040h		;201c
	jp z,b_texto_alfabeto		;201e
	cp 00dh		;2021
	jr z,b_texto_renglon		;2023
	cp 000h		;2025
	jr z,b_texto_acaba		;2027
	cp 001h		;2029
	jr z,b_texto_flecha_acaba		;202b
	cp 002h		;202d
	jr z,b_texto_solo		;202f
	cp 003h		;2031
	jp z,b_texto_hecho		;2033
	cp 004h		;2036   ; 04h: como el 0Ah, pero sigue solo
	jp z,b_texto_sigue_solo		;2038
	cp 00ah		;203b
	jr z,b_texto_pagina		;203d
	call b_escribe_letra		;203f   ; Pinta una letra
	jp b_texto		;2042
b_texto_renglon:		; Renglon nuevo
	ld a,(0caeeh)		;2045   ; RENGLON del texto
	add a,002h		;2048
	ld (0caeeh),a		;204a   ; RENGLON del texto
	call b_sitio_renglon		;204d   ; La altura del renglon
	ld a,008h		;2050   ; 8, para PAUSA hasta la letra siguiente
	ld (0ccbdh),a		;2052   ; PAUSA hasta la letra siguiente
	ld a,(0c809h)		;2055   ; DEPRISA: los mensajes, el doble de rapidos
	or a			;2058   ; es cero?
	jp z,b_texto		;2059
	ld a,006h		;205c   ; 6, para PAUSA hasta la letra siguiente
	ld (0ccbdh),a		;205e   ; PAUSA hasta la letra siguiente
	jp b_texto		;2061
b_texto_alfabeto:		; El otro alfabeto
	ld a,(0ccbeh)		;2064   ; ALFABETO: el segundo
	cpl			;2067
	ld (0ccbeh),a		;2068   ; ALFABETO: el segundo
	jp b_texto		;206b
b_texto_acaba:		; Espera un boton
	ld a,(0ccbch)		;206e   ; INSERTO: esta escribiendo un texto dentro de otro
	or a			;2071   ; es cero?
	jr nz,b_texto_vuelve		;2072
	xor a			;2074   ; SE_MUEVE, a cero
	ld (0ccc1h),a		;2075   ; SE_MUEVE: lo que habla mueve la boca
	ld a,001h		;2078   ; 1, para ESPERA un boton
	ld (0ccbbh),a		;207a   ; ESPERA un boton
	ld a,003h		;207d   ; 3, para TEXTO_ESTADO
	ld (0caf2h),a		;207f   ; TEXTO_ESTADO
	ret			;2082
b_texto_vuelve:		; Vuelve del inserto
	xor a			;2083   ; INSERTO, a cero
	ld (0ccbch),a		;2084   ; INSERTO: esta escribiendo un texto dentro de otro
	ld hl,(0ccb9h)		;2087   ; a donde vuelve el texto
	ld (0cb0ah),hl		;208a   ; TEXTO: por donde va; en las pantallas, el numero
	jp b_texto		;208d
b_texto_flecha_acaba:		; Con flechita
	call b_texto_acaba		;2090   ; Espera un boton
	call b_texto_flecha		;2093   ; La flechita
	ret			;2096
b_texto_solo:		; Al cabo de un segundo
	xor a			;2097   ; SE_MUEVE, a cero
	ld (0ccc1h),a		;2098   ; SE_MUEVE: lo que habla mueve la boca
	ld a,003h		;209b   ; 3, para TEXTO_ESTADO
	ld (0caf2h),a		;209d   ; TEXTO_ESTADO
	ld a,03ch		;20a0   ; 60, para PAUSA hasta la letra siguiente
	ld (0ccbdh),a		;20a2   ; PAUSA hasta la letra siguiente
	ld a,(0c809h)		;20a5   ; DEPRISA: los mensajes, el doble de rapidos
	or a			;20a8   ; es cero?
	ret z			;20a9
	ld a,01eh		;20aa   ; 30, para PAUSA hasta la letra siguiente
	ld (0ccbdh),a		;20ac   ; PAUSA hasta la letra siguiente
	ret			;20af
b_texto_pagina:		; Otra ventana
	ld a,001h		;20b0   ; 1, para ESPERA un boton
	ld (0ccbbh),a		;20b2   ; ESPERA un boton
	ld a,000h		;20b5   ; la letra
	ld (0caf2h),a		;20b7   ; TEXTO_ESTADO
	ld (0ccc1h),a		;20ba   ; SE_MUEVE: lo que habla mueve la boca
b_texto_flecha:		; La flechita
	ld a,0ebh		;20bd   ; la letra 235
	ld hl,05c24h		;20bf   ; para X de la letra
	ld (0caf7h),hl		;20c2   ; X de la letra
	call b_escribe_letra		;20c5   ; Pinta una letra
	ret			;20c8
b_borra:		; Borra la ventana
	call b_borra_filas		;20c9   ; Seis filas
	ld a,001h		;20cc   ; 1, para RENGLON del texto
	ld (0caeeh),a		;20ce   ; RENGLON del texto
	call b_sitio_renglon		;20d1   ; La altura del renglon
	ret			;20d4
b_borra_filas:		; Seis filas
	ld hl,04000h		;20d5   ; donde
	ld b,006h		;20d8   ; cuantas
b_borra_fila:		; Una mas
	push bc			;20da
	push hl			;20db
	ld de,020edh		;20dc   ; que casillas: Una fila vacia
	ld b,015h		;20df   ; cuantas 21
	call 0400ch		;20e1   ; p_pinta_fila: B casillas de DE en HL
	pop hl			;20e4
	pop bc			;20e5
	ld de,00400h		;20e6   ; ocho lineas mas abajo: una fila de casillas
	add hl,de			;20e9   ; la entrada que toca
	djnz b_borra_fila		;20ea   ; hasta acabar
	ret			;20ec

; ----------------------------------------------------------------------
; DATOS t_vacia_2: Una fila vacia
;   0x20ed..0x2105  (24 bytes)
DATA_t_vacia_2:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 20ed  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 20fd  ........

; ======================================================================
; CODIGO 0x2105..0x215d  (88 bytes)
; ======================================================================


b_inserta_cabeza:		; El numero de la cabeza, de 1 a 8
	ld a,(0cd87h)		;2105   ; la letra
	inc a			;2108
	or 030h		;2109
	call b_escribe_letra		;210b   ; Pinta una letra
	ret			;210e
b_escribe_numero:		; Tres cifras
	ld a,(0ccabh)		;210f   ; ACUMULADOR del guion
	ld e,000h		;2112
	ld c,064h		;2114   ; entre cuanto 100
	call b_divide		;2116   ; Cuantas veces cabe
	push af			;2119
	call b_escribe_cifra		;211a   ; Sin ceros delante
	pop af			;211d
	ld c,00ah		;211e   ; entre cuanto 10
	call b_divide		;2120   ; Cuantas veces cabe
	push af			;2123
	call b_escribe_cifra		;2124   ; Sin ceros delante
	pop af			;2127
	or 030h		;2128
	call b_escribe_letra		;212a   ; Pinta una letra
	ret			;212d
b_escribe_cifra:		; Sin ceros delante
	ld a,b			;212e
	or 030h		;212f
	cp 030h		;2131
	jr nz,b_escribe_cifra_ya		;2133
	bit 1,e		;2135
	jr nz,b_escribe_cifra_ya		;2137
	ld a,020h		;2139   ; la letra 32
	push de			;213b
	call b_escribe_letra		;213c   ; Pinta una letra
	pop de			;213f
	ret			;2140
b_escribe_cifra_ya:		; Ya no son de delante
	ld e,0ffh		;2141
	push de			;2143
	call b_escribe_letra		;2144   ; Pinta una letra
	pop de			;2147
	ret			;2148
b_divide:		; Cuantas veces cabe
	ld b,000h		;2149   ; el numero, en 16 bits
b_divide_resta:		; Una mas
	sub c			;214b
	jr c,b_divide_ya		;214c
	inc b			;214e
	jr b_divide_resta		;214f
b_divide_ya:		; Lo que sobra
	add a,c			;2151
	ret			;2152
b_inserta_puntos:		; El numero y "pointo"
	call b_escribe_numero		;2153   ; Tres cifras
	ld hl,0215dh		;2156   ; el texto: "Pointo"
	call b_inserta		;2159   ; Apunta por donde iba
	ret			;215c

; ----------------------------------------------------------------------
; DATOS t_puntos_b: "Pointo"
;   0x215d..0x2163  (6 bytes)
DATA_t_puntos_b:
	defb 050h,051h,052h,053h,054h,000h	; 215d

; ======================================================================
; CODIGO 0x2163..0x216a  (7 bytes)
; ======================================================================


b_inserta_danio:		; "Dameji"
	ld hl,0216ah		;2163   ; el texto: "Dameji"
	call b_inserta		;2166   ; Apunta por donde iba
	ret			;2169

; ----------------------------------------------------------------------
; DATOS t_danio_b: "Dameji"
;   0x216a..0x2171  (7 bytes)
DATA_t_danio_b:
	defb 055h,056h,057h,058h,059h,05ah,000h	; 216a

; ======================================================================
; CODIGO 0x2171..0x2178  (7 bytes)
; ======================================================================


b_inserta_kujaku:		; "Kujaku"
	ld hl,02178h		;2171   ; el texto: "Kujaku"
	call b_inserta		;2174   ; Apunta por donde iba
	ret			;2177

; ----------------------------------------------------------------------
; DATOS t_kujaku_b: "Kujaku"
;   0x2178..0x2180  (8 bytes)
DATA_t_kujaku_b:
	defb 040h,0b8h,0bch,0deh,0ach,0b8h,040h,000h	; 2178  @.....@.

; ======================================================================
; CODIGO 0x2180..0x2228  (168 bytes)
; ======================================================================


b_inserta_enemigo:		; El nombre del enemigo
	ld hl,(0cca9h)		;2180   ; el texto
	call b_inserta		;2183   ; Apunta por donde iba
	ret			;2186
b_inserta:		; Apunta por donde iba
	ld a,001h		;2187   ; 1, para INSERTO
	ld (0ccbch),a		;2189   ; INSERTO: esta escribiendo un texto dentro de otro
	ld de,(0cb0ah)		;218c   ; TEXTO: por donde va; en las pantallas, el numero
	ld (0ccb9h),de		;2190   ; a donde vuelve el texto
	ld (0cb0ah),hl		;2194   ; TEXTO: por donde va; en las pantallas, el numero
	ret			;2197
b_texto_borra_y_acaba:		; Borra y acaba
	call b_borra		;2198   ; Borra la ventana
b_texto_hecho:		; Acaba
	xor a			;219b   ; PIDE_TEXTO, a cero
	ld (0cb70h),a		;219c   ; PIDE_TEXTO
	ret			;219f
b_texto_sigue_solo:		; 04h: un segundo, y ventana nueva
	ld a,000h		;21a0   ; 0, para TEXTO_ESTADO
	ld (0caf2h),a		;21a2   ; TEXTO_ESTADO
	ld (0ccc1h),a		;21a5   ; SE_MUEVE: lo que habla mueve la boca
	ld a,03ch		;21a8   ; 60, para PAUSA hasta la letra siguiente
	ld (0ccbdh),a		;21aa   ; PAUSA hasta la letra siguiente
	ld a,(0c809h)		;21ad   ; DEPRISA: los mensajes, el doble de rapidos
	or a			;21b0   ; es cero?
	ret z			;21b1
	ld a,01eh		;21b2   ; 30, para PAUSA hasta la letra siguiente
	ld (0ccbdh),a		;21b4   ; PAUSA hasta la letra siguiente
	ret			;21b7
b_escribe_letra:		; Pinta una letra y avanza
	ld e,a			;21b8
	ld a,(0ccbeh)		;21b9   ; ALFABETO: el segundo
	or a			;21bc   ; es cero?
	jr z,b_escribe_letra_pinta		;21bd
	ld a,e			;21bf
	cp 0a6h		;21c0
	jr c,b_escribe_letra_pinta		;21c2
	cp 0deh		;21c4
	jr nc,b_escribe_letra_pinta		;21c6
	sub 040h		;21c8
	ld e,a			;21ca
b_escribe_letra_pinta:		; Que casilla le toca
	ld hl,02230h		;21cb   ; Que casilla es cada letra
	ld d,000h		;21ce   ; el numero, en 16 bits
	add hl,de			;21d0   ; la entrada que toca
	ld a,(hl)			;21d1
	push af			;21d2
	ld a,004h		;21d3   ; 4, para TANDA
	ld (0c890h),a		;21d5   ; TANDA: de que 256 casillas
	ld hl,(0caf7h)		;21d8   ; X de la letra
	ld a,l			;21db
	add a,004h		;21dc
	ld (0caf7h),a		;21de   ; X de la letra
	pop af			;21e1
	cp 0deh		;21e2
	jr z,b_escribe_marca		;21e4
	cp 0dfh		;21e6
	jr nz,b_escribe_letra_ya		;21e8
b_escribe_marca:		; Las rayitas, encima de la anterior
	push af			;21ea
	ld hl,(0caf7h)		;21eb   ; X de la letra
	ld de,00408h		;21ee
	or a			;21f1
	sbc hl,de		;21f2
	ld a,l			;21f4   ; la casilla
	add a,004h		;21f5
	ld (0caf7h),a		;21f7   ; X de la letra
	pop af			;21fa
b_escribe_letra_ya:		; La pinta
	call 0400fh		;21fb   ; p_pinta_casilla: La casilla A en HL
	ld a,004h		;21fe   ; 4, para PAUSA hasta la letra siguiente
	ld (0ccbdh),a		;2200   ; PAUSA hasta la letra siguiente
	ld a,(0c809h)		;2203   ; DEPRISA: los mensajes, el doble de rapidos
	or a			;2206   ; es cero?
	ret z			;2207
	ld a,002h		;2208   ; 2, para PAUSA hasta la letra siguiente
	ld (0ccbdh),a		;220a   ; PAUSA hasta la letra siguiente
	ret			;220d
b_lee_texto:		; El siguiente byte
	ld hl,(0cb0ah)		;220e   ; TEXTO: por donde va; en las pantallas, el numero
	ld a,(hl)			;2211
	inc hl			;2212
	ld (0cb0ah),hl		;2213   ; TEXTO: por donde va; en las pantallas, el numero
	ret			;2216
b_sitio_renglon:		; La altura del renglon
	ld l,a			;2217
	ld h,000h		;2218   ; el numero, en 16 bits
	ld de,02228h		;221a   ; Las ocho alturas
	add hl,de			;221d   ; la entrada que toca
	ld a,(hl)			;221e
	ld (0caf8h),a		;221f   ; Y de la letra
	ld a,008h		;2222   ; 8, para X de la letra
	ld (0caf7h),a		;2224   ; X de la letra
	ret			;2227

; ----------------------------------------------------------------------
; DATOS t_renglones_b: Las ocho alturas
;   0x2228..0x2230  (8 bytes)
DATA_t_renglones_b:
	defb 040h,044h,048h,04ch,050h,054h,058h,05ch	; 2228  @DHLPTX\

; ----------------------------------------------------------------------
; DATOS t_letras_b: Que casilla es cada letra
;   0x2230..0x2330  (256 bytes)
DATA_t_letras_b:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2230  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2240  ................
	defb 020h,021h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0b0h,000h,0a8h	; 2250   !..............
	defb 0e0h,0e1h,0e2h,0e3h,0e4h,0e5h,0e6h,0e7h,0e8h,0e9h,0eah,0ebh,0ech,0edh,0eeh,03fh	; 2260  ...............?
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2270  ................
	defb 0a0h,0dfh,0a1h,0a2h,0a3h,0a4h,0deh,0a5h,0b0h,0a7h,0deh,000h,000h,000h,000h,000h	; 2280  ................
	defb 070h,000h,000h,063h,000h,065h,066h,067h,068h,069h,06ah,06bh,06ch,06dh,06eh,06fh	; 2290  p..c.efghijklmno
	defb 070h,071h,072h,073h,074h,075h,076h,077h,078h,079h,07ah,07bh,07ch,07dh,07eh,07fh	; 22a0  pqrstuvwxyz{|}~.
	defb 080h,081h,082h,083h,084h,085h,086h,087h,088h,089h,08ah,08bh,08ch,08dh,08eh,08fh	; 22b0  ................
	defb 090h,091h,092h,093h,094h,095h,096h,097h,098h,099h,09ah,09bh,09ch,09dh,09eh,09fh	; 22c0  ................
	defb 0a0h,0a1h,062h,063h,0a4h,065h,0a6h,0a7h,068h,069h,06ah,06bh,0ach,0adh,0aeh,0afh	; 22d0  ..bc.e..hijk....
	defb 0b0h,0b1h,0b2h,0b3h,0b4h,0b5h,0b6h,0b7h,0b8h,0b9h,0bah,0bbh,0bch,0bdh,0beh,0bfh	; 22e0  ................
	defb 0c0h,0c1h,0c2h,0c3h,0c4h,0c5h,0c6h,0c7h,0c8h,0c9h,0cah,0cbh,0cch,0cdh,0ceh,0cfh	; 22f0  ................
	defb 0d0h,0d1h,0d2h,0d3h,0d4h,0d5h,0d6h,0d7h,0d8h,0d9h,0dah,0dbh,0dch,0ddh,0deh,0dfh	; 2300  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ebh,000h,000h,000h,000h	; 2310  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2320  ................

; ======================================================================
; CODIGO 0x2330..0x2416  (230 bytes)
; ======================================================================


b_menu:		; Turno de los menus
	ld a,(0cb6dh)		;2330   ; VENTANA: la de los numeros
	or a			;2333   ; es cero?
	ret nz			;2334   ; ahora no
	ld a,(0cb6fh)		;2335   ; PIDE_MENU
	or a			;2338   ; es cero?
	ret z			;2339   ; no toca
	xor a			;233a   ; del menu, a cero
	ld (0caedh),a		;233b   ; del menu
	ld (0c80eh),a		;233e   ; del menu
	ld hl,(0cb0ah)		;2341   ; TEXTO: por donde va; en las pantallas, el numero
	ld (0cb0eh),hl		;2344   ; donde empieza el menu
	ld a,004h		;2347   ; 4, para TANDA
	ld (0c890h),a		;2349   ; TANDA: de que 256 casillas
	ld a,(0c80ch)		;234c   ; MENU_ESTADO: 0 escribir, 1 elegir, 2 borrar
	cp 001h		;234f   ; vale 1?
	jp z,b_menu_elige		;2351
	cp 002h		;2354
	jp z,b_menu_borra		;2356
	ld a,001h		;2359   ; 1, para MENU_ESTADO
	ld (0c80ch),a		;235b   ; MENU_ESTADO: 0 escribir, 1 elegir, 2 borrar
	ld (0c80dh),a		;235e   ; del menu
	xor a			;2361   ; que letra del menu, a cero
	ld (0cae0h),a		;2362   ; que letra del menu
	ld (0cae1h),a		;2365   ; que renglon del menu
	ld (0cae2h),a		;2368   ; del menu
	ld (0cae7h),a		;236b   ; ELECCION: el renglon, con el bit 7 si es el segundo boton
	ld (0caeah),a		;236e   ; cuantos renglones: con uno no hay cursor que mover
	ld (0caf4h),a		;2371   ; del menu
b_menu_renglon:		; Donde va este renglon
	ld a,(0cae1h)		;2374   ; que renglon del menu
	ld de,02416h		;2377   ; X e Y de cada renglon
	ld l,a			;237a
	ld h,000h		;237b   ; el numero, en 16 bits
	add hl,hl			;237d
	add hl,de			;237e
	ld a,(hl)			;237f
	ld (0cadeh),a		;2380   ; X de la letra del menu
	inc hl			;2383
	ld a,(hl)			;2384
	cp 0f0h		;2385
	jp z,b_menu_escrito		;2387
	ld (0cadfh),a		;238a   ; Y de la letra del menu
b_menu_letra:		; La letra que toca
	ld de,(0cb0ah)		;238d   ; TEXTO: por donde va; en las pantallas, el numero
	ld a,(0cae0h)		;2391   ; que letra del menu
	ld l,a			;2394
	ld h,000h		;2395   ; el numero, en 16 bits
	add hl,de			;2397   ; la entrada que toca
	ex de,hl			;2398
	ld a,(0cadeh)		;2399   ; X de la letra del menu
	ld l,a			;239c
	ld a,(0cadfh)		;239d   ; Y de la letra del menu
	ld h,a			;23a0
	ld a,(de)			;23a1
	cp 00dh		;23a2
	jr z,b_menu_renglon_fin		;23a4
	cp 000h		;23a6
	jr z,b_menu_escrito		;23a8
	cp 0deh		;23aa
	jr nz,b_menu_letra_pinta		;23ac
	ld a,l			;23ae
	sub 004h		;23af
	ld l,a			;23b1
	ld a,h			;23b2
	sub 004h		;23b3
	ld h,a			;23b5
	ld a,(0cadeh)		;23b6   ; la casilla
	ld b,004h		;23b9
	sub b			;23bb
	ld (0cadeh),a		;23bc   ; X de la letra del menu
	ld a,0deh		;23bf   ; la casilla 222
b_menu_letra_pinta:		; La pinta
	call 0400fh		;23c1   ; p_pinta_casilla: La casilla A en HL
	ld a,(0cae0h)		;23c4   ; que letra del menu
	inc a			;23c7   ; uno mas
	ld (0cae0h),a		;23c8   ; que letra del menu
	ld a,(0cadeh)		;23cb   ; X de la letra del menu
	ld b,a			;23ce
	ld a,004h		;23cf
	add a,b			;23d1
	ld (0cadeh),a		;23d2   ; X de la letra del menu
	jr b_menu_letra		;23d5
b_menu_renglon_fin:		; Renglon siguiente
	ld a,(0cae1h)		;23d7   ; que renglon del menu
	inc a			;23da   ; uno mas
	ld (0cae1h),a		;23db   ; que renglon del menu
	ld (0cae9h),a		;23de   ; ULTIMO: el ultimo renglon
	ld (0caeah),a		;23e1   ; cuantos renglones: con uno no hay cursor que mover
	inc a			;23e4
	sla a		;23e5
	ld (0cae8h),a		;23e7   ; filas que hay que borrar
	ld a,(0cae0h)		;23ea   ; que letra del menu
	inc a			;23ed   ; uno mas
	ld (0cae0h),a		;23ee   ; que letra del menu
	jp b_menu_renglon		;23f1
b_menu_escrito:		; Se acabo
	xor a			;23f4   ; que letra del menu, a cero
	ld (0cae0h),a		;23f5   ; que letra del menu
	ld (0cae1h),a		;23f8   ; que renglon del menu
	ld a,(0cae9h)		;23fb   ; ULTIMO: el ultimo renglon
	cp 001h		;23fe   ; vale 1?
	jr nz,b_menu_cursor		;2400
	xor a			;2402   ; ULTIMO, a cero
	ld (0cae9h),a		;2403   ; ULTIMO: el ultimo renglon
b_menu_cursor:		; El cursor
	ld a,060h		;2406   ; la casilla 96
	ld hl,00c54h		;2408   ; donde
	call 0400fh		;240b   ; p_pinta_casilla: La casilla A en HL
	ld a,(0cae9h)		;240e   ; ULTIMO: el ultimo renglon
	dec a			;2411   ; uno menos
	ld (0cae9h),a		;2412   ; ULTIMO: el ultimo renglon
	ret			;2415

; ----------------------------------------------------------------------
; DATOS t_menu_renglones_b: X e Y de cada renglon
;   0x2416..0x2426  (16 bytes)
DATA_t_menu_renglones_b:
	defb 05ch,00ch,05ch,014h,05ch,01ch,05ch,024h,05ch,02ch,05ch,034h,05ch,03ch,0f0h,0f0h	; 2416  \.\.\.\$\,\4\<..

; ======================================================================
; CODIGO 0x2426..0x24d4  (174 bytes)
; ======================================================================


b_menu_elige:		; El cursor y los botones
	ld a,(0cae3h)		;2426   ; el ritmo del cursor
	add a,001h		;2429
	ld (0cae3h),a		;242b   ; el ritmo del cursor
	cp 001h		;242e
	ret nz			;2430
	xor a			;2431   ; el ritmo del cursor, a cero
	ld (0cae3h),a		;2432   ; el ritmo del cursor
	ld a,(0c801h)		;2435   ; PULSADOS: lo que se acaba de apretar
	bit 4,a		;2438   ; el primer boton
	jr nz,b_menu_aceptado		;243a
	ld a,(0c801h)		;243c   ; PULSADOS: lo que se acaba de apretar
	bit 5,a		;243f   ; el segundo boton
	jp nz,b_menu_cancelado		;2441
	ld a,(0caeah)		;2444   ; cuantos renglones: con uno no hay cursor que mover
	cp 001h		;2447   ; vale 1?
	ret z			;2449
	ld a,(0c801h)		;244a   ; PULSADOS: lo que se acaba de apretar
	and 003h		;244d   ; arriba o abajo
	ret z			;244f
	push af			;2450
	ld a,(0cae5h)		;2451   ; CURSOR: en que renglon esta
	call b_sitio_cursor		;2454   ; A que altura va
	ld a,020h		;2457   ; la casilla 32
	call 0400fh		;2459   ; p_pinta_casilla: La casilla A en HL
	pop af			;245c
	ld l,a			;245d
	ld h,000h		;245e   ; el numero, en 16 bits
	ld de,02507h		;2460   ; Nada, arriba
	add hl,de			;2463   ; la entrada que toca
	ld a,(hl)			;2464
	ld e,a			;2465
	ld a,(0cae5h)		;2466   ; CURSOR: en que renglon esta
	add a,e			;2469
	ld (0cae5h),a		;246a   ; CURSOR: en que renglon esta
	ld e,a			;246d
	cp 0ffh		;246e
	jr z,b_menu_ultimo		;2470
	ld a,(0cae9h)		;2472   ; ULTIMO: el ultimo renglon
	cp e			;2475   ; llega?
	jr nc,b_menu_pon_cursor		;2476
	xor a			;2478   ; CURSOR, a cero
	ld (0cae5h),a		;2479   ; CURSOR: en que renglon esta
	jr b_menu_pon_cursor		;247c
b_menu_ultimo:		; Al ultimo
	ld a,(0cae9h)		;247e   ; ULTIMO: el ultimo renglon
	ld (0cae5h),a		;2481   ; CURSOR: en que renglon esta
b_menu_pon_cursor:		; Lo pinta
	ld a,(0cae5h)		;2484   ; CURSOR: en que renglon esta
	ld (0cae7h),a		;2487   ; ELECCION: el renglon, con el bit 7 si es el segundo boton
	call b_sitio_cursor		;248a   ; A que altura va
	ld a,060h		;248d   ; la casilla 96
	call 0400fh		;248f   ; p_pinta_casilla: La casilla A en HL
	ret			;2492
b_menu_aceptado:		; Elegido
	xor a			;2493   ; CURSOR, a cero
	ld (0cae5h),a		;2494   ; CURSOR: en que renglon esta
	ld (0cae9h),a		;2497   ; ULTIMO: el ultimo renglon
	ld (0cb08h),a		;249a   ; del menu
	ld (0c80fh),a		;249d   ; del menu
	ld a,002h		;24a0   ; 2, para MENU_ESTADO
	ld (0c80ch),a		;24a2   ; MENU_ESTADO: 0 escribir, 1 elegir, 2 borrar
	xor a			;24a5   ; PIDE_MENU, a cero
	ld (0cb6fh),a		;24a6   ; PIDE_MENU
	xor a			;24a9   ; VENTANA, a cero
	ld (0cb6dh),a		;24aa   ; VENTANA: la de los numeros
	call b_borra		;24ad   ; Borra la ventana
	ret			;24b0
b_menu_cancelado:		; Segundo boton
	xor a			;24b1   ; PIDE_MENU, a cero
	ld (0cb6fh),a		;24b2   ; PIDE_MENU
	ld (0cae5h),a		;24b5   ; CURSOR: en que renglon esta
	ld (0cae9h),a		;24b8   ; ULTIMO: el ultimo renglon
	ld a,(0cae7h)		;24bb   ; ELECCION: el renglon, con el bit 7 si es el segundo boton
	or 080h		;24be
	ld (0cae7h),a		;24c0   ; ELECCION: el renglon, con el bit 7 si es el segundo boton
	ret			;24c3
b_sitio_cursor:		; A que altura va
	sla a		;24c4
	ld l,a			;24c6
	ld h,000h		;24c7   ; el numero, en 16 bits
	ld de,024d4h		;24c9   ; X e Y del cursor
	add hl,de			;24cc   ; la entrada que toca
	ld a,(hl)			;24cd
	ld e,a			;24ce
	inc hl			;24cf
	ld a,(hl)			;24d0
	ld d,a			;24d1
	ex de,hl			;24d2
	ret			;24d3

; ----------------------------------------------------------------------
; DATOS t_cursor_b: X e Y del cursor
;   0x24d4..0x24e4  (16 bytes)
DATA_t_cursor_b:
	defb 054h,00ch,054h,014h,054h,01ch,054h,024h,054h,02ch,054h,034h,054h,03ch,0f0h,0f0h	; 24d4  T.T.T.T$T,T4T<..

; ======================================================================
; CODIGO 0x24e4..0x2507  (35 bytes)
; ======================================================================


b_menu_borra:		; Borra los renglones
	ld h,008h		;24e4
b_menu_borra_fila:		; Una fila mas
	ld l,054h		;24e6
	ld de,0250ah		;24e8   ; que casillas: Once espacios
	ld b,00bh		;24eb   ; cuantas 11
	push hl			;24ed
	call 0400ch		;24ee   ; p_pinta_fila: B casillas de DE en HL
	pop hl			;24f1
	ld a,004h		;24f2
	add a,h			;24f4
	ld h,a			;24f5
	ld a,(0cae8h)		;24f6   ; filas que hay que borrar
	or a			;24f9   ; es cero?
	jr z,b_menu_borrado		;24fa
	dec a			;24fc   ; uno menos
	ld (0cae8h),a		;24fd   ; filas que hay que borrar
	jr nz,b_menu_borra_fila		;2500
b_menu_borrado:		; Hecho
	xor a			;2502   ; MENU_ESTADO, a cero
	ld (0c80ch),a		;2503   ; MENU_ESTADO: 0 escribir, 1 elegir, 2 borrar
	ret			;2506

; ----------------------------------------------------------------------
; DATOS t_cursor_mueve_b: Nada, arriba y abajo
;   0x2507..0x250a  (3 bytes)
DATA_t_cursor_mueve_b:
	defb 000h,0ffh,001h	; 2507

; ----------------------------------------------------------------------
; DATOS t_menu_vacio_b: Once espacios
;   0x250a..0x2515  (11 bytes)
DATA_t_menu_vacio_b:
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; 250a             

; ----------------------------------------------------------------------
; DATOS s_batalla: Los dibujos de los sprites: 16 x 16, 32 bytes cada uno
;   0x2515..0x2715  (512 bytes)
DATA_s_batalla:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2515  ................................
	defb 000h,000h,000h,000h,023h,05ch,080h,080h,096h,0f4h,048h,015h,01eh,008h,004h,003h,000h,00eh,011h,06eh,0b1h,020h,000h,090h,046h,058h,068h,099h,00fh,030h,0c0h,000h	; 2535  ....#\....H........n. ..FXh..0..
	defb 000h,000h,000h,000h,000h,023h,07fh,07fh,068h,008h,004h,000h,001h,007h,003h,000h,000h,000h,00eh,011h,040h,0c3h,0ffh,06fh,021h,027h,017h,066h,0f0h,0c0h,000h,000h	; 2555  .....#..h...........@..o!'.f....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,02ah,060h,0c0h,080h,080h,000h,000h,000h,000h,00eh,01ch,000h,000h,018h,080h,080h,000h,000h,000h,000h,000h	; 2575  ...........*`...................
	defb 002h,002h,005h,005h,00ah,00ah,015h,066h,08dh,01ah,034h,03fh,055h,02ah,000h,000h,000h,000h,020h,020h,060h,0a0h,040h,080h,000h,000h,000h,0ffh,055h,0aah,000h,000h	; 2595  .......f..4?U*....  `.@.....U...
	defb 000h,000h,002h,002h,004h,004h,008h,019h,072h,0e4h,0c8h,0c0h,0aah,0d5h,0ffh,0ffh,000h,000h,000h,000h,000h,040h,080h,000h,000h,000h,000h,000h,0aah,055h,0ffh,0ffh	; 25b5  ........r............@.......U..
	defb 000h,000h,055h,0aah,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0aah,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 25d5  ..U.............................
	defb 0ffh,0ffh,0aah,055h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,055h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 25f5  ...U...............U............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,055h,0aah,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,055h,000h,000h,000h	; 2615  ............U...............U...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0aah,055h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0aah,0ffh,0ffh,0ffh	; 2635  .............U..................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2655  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2675  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,09ch,0e0h,08fh,050h,029h,007h,000h,000h,002h,002h,006h,00ah,015h,02bh,0ceh,007h,000h,000h,084h,078h,087h,0f8h	; 2695  .............P)........+.....x..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,01fh,070h,020h,000h,000h,000h,000h,000h,000h,000h,004h,008h,010h,030h,0e8h,09fh,0ffh,07bh,007h,078h,000h	; 26b5  ............p ..........0...{.x.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,016h,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,060h,000h,000h,080h,000h,000h	; 26d5  ..........................`.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 26f5  ................................

; ----------------------------------------------------------------------
; DATOS c_batalla: Sus colores de linea
;   0x2715..0x2815  (256 bytes)
DATA_c_batalla:
	defb 00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh	; 2715  ................
	defb 006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h	; 2725  ................
	defb 008h,008h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h	; 2735  ................
	defb 00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh	; 2745  ................
	defb 006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,007h,007h	; 2755  ................
	defb 008h,008h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h	; 2765  ................
	defb 006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h	; 2775  ................
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h	; 2785  ................
	defb 006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h	; 2795  ................
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h	; 27a5  ................
	defb 005h,005h,005h,005h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h	; 27b5  ................
	defb 006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,005h,005h,005h,005h	; 27c5  ................
	defb 006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h	; 27d5  ................
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h	; 27e5  ................
	defb 00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh	; 27f5  ................
	defb 006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,005h,005h,005h,005h,006h,006h	; 2805  ................
