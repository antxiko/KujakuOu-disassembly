; ==========================================================================
; Kujaku Ou (Pony Canyon, 1988) para MSX2: MAIN.COM: el programa principal
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l58b1h:	equ 0x058b1

; ======================================================================
; CODIGO 0x4000..0x402a  (42 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Puertas fijas: por aqui llaman los otros programas a las rutinas de este =====
; ----------------------------------------------------------------------
p_musica:		; Musica A
	jp musica		;4000
p_paleta_3:		; Paleta de 16 colores a tres bytes
	jp pon_paleta_3		;4003
p_apaga:		; Apaga la pantalla
	jp apaga		;4006
p_enciende:		; Enciende la pantalla
	jp enciende		;4009
p_pinta_fila:		; B casillas de DE en HL
	jp pinta_fila		;400c
p_pinta_casilla:		; La casilla A en HL
	jp pinta_casilla		;400f
p_ruido:		; Ruido A
	jp ruido		;4012
p_calla:		; Calla
	jp calla		;4015
p_borra_pantalla:		; Borra la pantalla
	jp borra_pantalla		;4018
p_registro:		; Registro C del VDP = B
	jp registro_vdp		;401b
p_borra_sprites:		; BIOS CLRSPR
	jp borra_sprites		;401e
p_a_vram:		; BC bytes de HL a la VRAM en DE
	jp a_vram		;4021
p_color:		; Color D = A (rojo y azul) y E (verde)
	jp pon_color		;4024
p_graba:		; Graba la partida
	jp graba		;4027

; ----------------------------------------------------------------------
; DATOS hueco_1: Sin usar: ceros. En el volcado arreglado, los cinco primeros
;   son `call 452A / ei / ret`
;   0x402a..0x4080  (86 bytes)
DATA_hueco_1:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 402a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 403a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 404a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 405a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 406a  ................
	defb 000h,000h,000h,000h,000h,000h	; 407a

; ======================================================================
; CODIGO 0x4080..0x4233  (435 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Arranque: COMMAND.COM entra por 0x6AA6 y, pasada la comprobacion del disco, llega aqui =====
; ----------------------------------------------------------------------
arranca:		; Prepara la pantalla, las variables y la interrupcion
	di			;4080   ; que nadie toque el VDP mientras tanto
	call apaga		;4081   ; BIOS DISSCR
	ld a,001h		;4084   ; la pantalla de texto
	call color_bios		;4086   ; color de letra, fondo y borde
	ld a,000h		;4089   ; sin sonido al apretar una tecla
	ld (0f3dbh),a		;408b   ; CLIKSW: el ruido de las teclas
	ld hl,0c800h		;408e   ; BOTONES: lo que hay apretado
	ld de,0c801h		;4091   ; PULSADOS: lo que se acaba de apretar
	ld bc,00629h		;4094
	dec bc			;4097   ; 0x629 bytes a cero: todas las variables
	ld (hl),000h		;4098
	ldir		;409a   ; la copia
	call puertos_vdp		;409c   ; Mira en la BIOS
	call pon_modo		;409f   ; SCREEN 5
	call apaga		;40a2   ; BIOS DISSCR
	call engancha		;40a5   ; Guarda lo que hay en H
calla_y_sigue:		; Este byte lo escribe la comprobacion del disco: CDh (call) si ha ido bien; C3h (jp) si no, y entonces el `ret` de 4B25 no tiene a donde volver
	call borra_musica		;40a8   ; Calla
	ei			;40ab   ; ya se puede interrumpir
	jp bucle		;40ac   ; al bucle principal
interrupcion:		; En cada cuadro (H.TIMI), si la etapa ya esta cargada: color de fondo, fundidos, relampagos, musica, azar y botones
	push af			;40af
	push bc			;40b0
	push hl			;40b1
	push de			;40b2
	push iy		;40b3
	push ix		;40b5
	ld a,(0c806h)		;40b7   ; con el disco leyendo no se toca nada
	or a			;40ba   ; es cero?
	jp z,interrupcion_sale		;40bb
	call pon_borde		;40be   ; Pone el color de fondo
	call latido_fondo		;40c1   ; Cambia despacio el color 7 cuando lo pide FONDO_MODO
	call parpadeo_paleta		;40c4   ; Doce cambios de paleta seguidos
	call destello		;40c7   ; En cada cuadro, si hay uno en marcha
	call toca		;40ca   ; En cada cuadro
	ld a,r		;40cd   ; el registro R, de 0 a 127...
	and 07fh		;40cf   ; sin el bit 7
	cp 064h		;40d1
	jr c,interrupcion_1		;40d3
	add a,097h		;40d5   ; ...doblado a 0-99: es el dado de todo el juego
	cp 064h		;40d7
	jr c,interrupcion_1		;40d9
	sub 064h		;40db
	cp 064h		;40dd
	jr c,interrupcion_1		;40df
	sub 064h		;40e1
interrupcion_1:
	ld (0cb97h),a		;40e3   ; DADO: de 0 a 99, cambia en cada cuadro
	ld a,008h		;40e6   ; la fila del teclado
	call fila_teclado		;40e8   ; fila 8: flechas y espacio
	cpl			;40eb   ; una tecla apretada da 0 en su bit: se da la vuelta
	ld b,a			;40ec
	srl a		;40ed
	and 0b8h		;40ef
	ld c,a			;40f1
	srl c		;40f2
	srl c		;40f4
	srl c		;40f6
	srl c		;40f8
	srl a		;40fa
	and 004h		;40fc   ; la flecha de la derecha
	or c			;40fe
	ld c,a			;40ff
	ld a,b			;4100   ; arriba, abajo, izquierda y espacio, a su sitio
	and 081h		;4101
	rrc a		;4103
	rrc a		;4105
	rrc a		;4107
	rrc a		;4109
	or c			;410b
	ld (0c802h),a		;410c   ; la lectura de este cuadro
	ld a,006h		;410f   ; fila 6: F1 y GRAPH
	call fila_teclado		;4111   ; Lee la fila A del teclado
	cpl			;4114
	and 024h		;4115   ; solo esas dos
	ld c,a			;4117
	and 020h		;4118   ; F1 va al bit 6: la ventana de los numeros
	sla a		;411a   ; GRAPH va al bit 5: el segundo boton
	ld b,a			;411c
	ld a,(0c802h)		;411d   ; la lectura de este cuadro
	or b			;4120
	ld b,a			;4121
	ld a,c			;4122
	and 004h		;4123
	sla a		;4125
	sla a		;4127
	sla a		;4129
	or b			;412b
	ld (0c802h),a		;412c   ; la lectura de este cuadro
	or a			;412f   ; si no hay ninguna tecla, se mira el mando 1
	jp nz,interrupcion_2		;4130
	ld e,08fh		;4133   ; el mando 1, en el registro 15 del PSG
	ld a,00fh		;4135   ; el registro del PSG 15
	call psg		;4137   ; Registro A del PSG = E
	ld a,00eh		;413a   ; y se lee en el 14
	call lee_psg		;413c   ; Lee el registro A del PSG
	cpl			;413f   ; arriba, abajo, izquierda, derecha y dos botones
	and 03fh		;4140
	ld (0c802h),a		;4142   ; la lectura de este cuadro
interrupcion_2:
	ld b,a			;4145
	ld a,(0c800h)		;4146   ; los que no estaban apretados en el cuadro anterior
	cpl			;4149
	and b			;414a
	ld (0c801h),a		;414b   ; PULSADOS: lo que se acaba de apretar
	ld a,b			;414e
	ld (0c800h),a		;414f   ; BOTONES: lo que hay apretado
interrupcion_sale:		; Repone los registros y el gancho que habia
	pop ix		;4152
	pop iy		;4154
	pop de			;4156
	pop hl			;4157
	pop bc			;4158
	pop af			;4159
	call gancho_viejo		;415a   ; Los cinco bytes que estaban en H
	ret			;415d
gancho_viejo:		; Los cinco bytes que estaban en H.TIMI: el arranque los guarda aqui y se ejecutan al salir
	nop			;415e
	nop			;415f
	nop			;4160
	nop			;4161
	nop			;4162
	ret			;4163

; ----------------------------------------------------------------------
; ===== El bucle principal: una vuelta por cuadro =====
; ----------------------------------------------------------------------
bucle:		; Si la etapa no esta cargada, la carga; si lo esta, le da un turno
	halt			;4164   ; espera a la interrupcion
	nop			;4165
	nop			;4166
	nop			;4167
	nop			;4168
	nop			;4169
	ld a,(0c806h)		;416a   ; CARGADA: la etapa esta en memoria
	or a			;416d   ; es cero?
	jp nz,turno		;416e
	call calla		;4171   ; Calla los tres canales del PSG
	call borra_musica		;4174   ; Calla
	call letrero_cargando		;4177   ; "FICHEROS CARGANDOSE" mientras se lee el disco
	call carga_partida		;417a   ; Si se ha elegido "Continuar", lee SVDATA
	call 03900h		;417d   ; FILINT.COM: los ficheros de la etapa
	jp otra_vuelta		;4180
turno:		; Reparte por la etapa: 0 titulo, 2 escena entre fases, 9 batalla final, 10 final; las demas son fases
	ld a,(0c805h)		;4183   ; ETAPA
	or a			;4186   ; es cero?
	jp z,turno_titulo		;4187
	cp 002h		;418a
	jp z,turno_escena		;418c
	cp 009h		;418f
	jp z,turno_batalla		;4191
	cp 00ah		;4194
	jp z,turno_final		;4196
	call sprites_a_vram		;4199   ; Los 32 sprites, de la copia en RAM a la VRAM
	call turno_fase		;419c   ; Un turno de una fase
	jp otra_vuelta		;419f
turno_titulo:		; TISOFT.COM
	call 01000h		;41a2
	jp otra_vuelta		;41a5
turno_escena:		; SISOFT.COM
	call 01000h		;41a8
	jp otra_vuelta		;41ab
turno_final:		; EDSOFT.COM
	call 00400h		;41ae
	jp otra_vuelta		;41b1
turno_batalla:		; M8SOFT.COM
	call sprites_a_vram		;41b4   ; Los 32 sprites, de la copia en RAM a la VRAM
	call 01000h		;41b7
otra_vuelta:		; A la siguiente
	jp bucle		;41ba
pon_borde:		; Pone el color de fondo y borde que se haya pedido (R#18)
	ld a,(0ccaeh)		;41bd   ; hay que ponerlo
	or a			;41c0   ; es cero?
	jr z,pon_borde_nada		;41c1
	xor a			;41c3   ; hay que ponerlo, a cero
	ld (0ccaeh),a		;41c4   ; hay que ponerlo
	ld a,(0ccadh)		;41c7   ; el ajuste de la pantalla
	ld b,a			;41ca   ; el valor
	ld c,012h		;41cb   ; R#18: ajuste de la pantalla
	call registro_vdp		;41cd   ; Registro C del VDP = B
pon_borde_nada:		; Nada que poner
	ret			;41d0
sprites_a_vram:		; Los 32 sprites, de la copia en RAM a la VRAM (0x6E00)
	ld hl,0c810h		;41d1   ; de donde
	ld de,06e00h		;41d4   ; a donde
	ld bc,00080h		;41d7   ; cuantos bytes 128
	call a_vram		;41da   ; BC bytes de HL a la VRAM en DE, en la mitad baja
	ret			;41dd
carga_partida:		; Si se ha elegido "Continuar", lee SVDATA.COM y entra en la fase guardada
	ld a,(0c80ah)		;41de   ; CONTINUAR: se ha elegido la partida guardada
	or a			;41e1   ; es cero?
	ret z			;41e2   ; no toca
	call 03906h		;41e3   ; SVDATA.COM, a partir de FASE
	ld a,(0cb98h)		;41e6   ; FASE
	cp 002h		;41e9   ; solo valen de la 2 a la 6...
	jp c,empieza_de_cero		;41eb
	cp 007h		;41ee
	jp nc,empieza_de_cero		;41f0
	inc a			;41f3   ; ...la etapa es una mas que la fase, porque la 2 es la escena de SISOFT
	ld (0c805h),a		;41f4   ; ETAPA
	ret			;41f7
empieza_de_cero:		; Una partida de la fase 1 o de la 7 no se continua: se empieza en la 1, desde el principio
	ld a,001h		;41f8   ; 1, para ETAPA
	ld (0c805h),a		;41fa   ; ETAPA
	ld a,000h		;41fd   ; 0, para CONTINUAR
	ld (0c80ah),a		;41ff   ; CONTINUAR: se ha elegido la partida guardada
	ret			;4202
letrero_cargando:		; "FICHEROS CARGANDOSE" mientras se lee el disco
	ld a,00bh		;4203   ; 11, para TANDA
	ld (0c890h),a		;4205   ; TANDA: de que 256 casillas
	call borra_pantalla		;4208   ; 27 filas de casillas vacias
	ld a,077h		;420b   ; el color 12, gris
	ld d,00ch		;420d   ; que color 12
	ld e,007h		;420f   ; verde
	call pon_color		;4211   ; El color D
	ld a,0deh		;4214   ; las dos rayitas de encima de las letras
	ld hl,02844h		;4216   ; donde
	call pinta_casilla		;4219   ; Copia la casilla A a la direccion HL de la pantalla
	ld a,0deh		;421c   ; la casilla 222
	ld hl,0284ch		;421e   ; donde
	call pinta_casilla		;4221   ; Copia la casilla A a la direccion HL de la pantalla
	ld hl,02c28h		;4224   ; donde
	ld de,04233h		;4227   ; que casillas: Las casillas del letrero
	ld b,00bh		;422a   ; cuantas 11
	call pinta_fila		;422c   ; B casillas seguidas
	call enciende		;422f   ; BIOS ENASCR
	ret			;4232

; ----------------------------------------------------------------------
; DATOS t_letrero_cargando: Las casillas del letrero: "Fairu o rodochu desu"
;   0x4233..0x423e  (11 bytes)
DATA_t_letrero_cargando:
	defb 059h,05ah,05bh,05ch,0a6h,05dh,05eh,05fh,0fah,0c3h,0bdh	; 4233  YZ[\.]^_...

; ======================================================================
; CODIGO 0x423e..0x42fa  (188 bytes)
; ======================================================================


puertos_vdp:		; Mira en la BIOS (0x0007) en que puertos esta el VDP y los apunta
	ld a,(0fcc1h)		;423e   ; EXPTBL: la ranura de la BIOS
	ld hl,00007h		;4241
	ld ix,0000ch		;4244
	ld iy,(0fcc0h)		;4248   ; la ranura de la BIOS, en la mitad alta de IY
	call 0001ch		;424c   ; BIOS CALSLT - Executes inter-slot call | BIOS CALSLT: llama a una rutina de otra ranura
	ld (0ccfbh),a		;424f   ; puerto de datos del VDP
	inc a			;4252   ; uno mas
	ld (0ccfch),a		;4253   ; puerto de direccion y registros
	inc a			;4256   ; uno mas
	ld (0ccfdh),a		;4257   ; puerto de la paleta
	inc a			;425a   ; uno mas
	ld (0ccfeh),a		;425b   ; puerto de los registros seguidos
	ret			;425e
latido_fondo:		; Cambia despacio el color 7 cuando lo pide FONDO_MODO: apagado, medio y vivo
	ld a,(0cd4ah)		;425f   ; LATIDO del color 7 (en la batalla, el golpe)
	cp 0ffh		;4262   ; solo si esta en marcha (FFh)
	ret nz			;4264
	ld a,(0cd4fh)		;4265   ; su ritmo
	dec a			;4268   ; uno menos
	ld (0cd4fh),a		;4269   ; su ritmo
	cp 0ffh		;426c
	ret nz			;426e
	ld a,001h		;426f   ; 1, para su ritmo
	ld (0cd4fh),a		;4271   ; su ritmo
	ld a,(0cd4ch)		;4274   ; en que momento va
	cp 000h		;4277   ; vale 0?
	jr z,latido_enciende		;4279
	cp 001h		;427b
	jr z,latido_espera		;427d
	ld a,000h		;427f   ; cual de los tres
	call color_7		;4281   ; El color 7, con la fila A de la tabla
	xor a			;4284   ; LATIDO del color 7 (en la batalla, a cero
	ld (0cd4ah),a		;4285   ; LATIDO del color 7 (en la batalla, el golpe)
	ret			;4288
latido_enciende:		; Empieza a contar 25 cuadros
	ld a,019h		;4289   ; 25, para su cuenta
	ld (0cd4dh),a		;428b   ; su cuenta
	ld a,000h		;428e   ; 0, para su ritmo
	ld (0cd4fh),a		;4290   ; su ritmo
	ld a,001h		;4293   ; 1, para en que momento va
	ld (0cd4ch),a		;4295   ; en que momento va
	ret			;4298
latido_espera:		; Descuenta
	ld a,(0cd4dh)		;4299   ; su cuenta
	dec a			;429c   ; uno menos
	ld (0cd4dh),a		;429d   ; su cuenta
	cp 000h		;42a0
	jr nz,latido_medio		;42a2
	ld a,002h		;42a4   ; 2, para en que momento va
	ld (0cd4ch),a		;42a6   ; en que momento va
	ret			;42a9
latido_medio:		; Ida y vuelta entre dos colores
	ld a,(0cd4eh)		;42aa   ; la ida o la vuelta
	cp 000h		;42ad   ; vale 0?
	jr nz,latido_vivo		;42af
	ld a,000h		;42b1   ; cual de los tres
	call color_7		;42b3   ; El color 7, con la fila A de la tabla
	ld a,001h		;42b6   ; 1, para la ida o la vuelta
	ld (0cd4eh),a		;42b8   ; la ida o la vuelta
	ret			;42bb
latido_vivo:		; El otro
	ld a,(0cd4bh)		;42bc   ; si es el rayo o las llamas (en la batalla, la postura)
	cp 000h		;42bf   ; vale 0?
	jr nz,latido_vivo_2		;42c1
	ld a,001h		;42c3   ; cual de los tres
	call color_7		;42c5   ; El color 7, con la fila A de la tabla
	xor a			;42c8   ; la ida o la vuelta, a cero
	ld (0cd4eh),a		;42c9   ; la ida o la vuelta
	ret			;42cc
latido_vivo_2:		; El tercero
	ld a,002h		;42cd   ; cual de los tres
	call color_7		;42cf   ; El color 7, con la fila A de la tabla
	xor a			;42d2   ; la ida o la vuelta, a cero
	ld (0cd4eh),a		;42d3   ; la ida o la vuelta
	ret			;42d6
color_7:		; El color 7, con la fila A de la tabla
	ld b,a			;42d7
	add a,a			;42d8
	add a,b			;42d9
	ld l,a			;42da
	ld h,000h		;42db   ; el numero, en 16 bits
	ld de,042fah		;42dd   ; Rojo, verde
	add hl,de			;42e0   ; la entrada que toca
	ld c,(hl)			;42e1
	sla c		;42e2
	sla c		;42e4
	sla c		;42e6
	sla c		;42e8
	inc hl			;42ea
	inc hl			;42eb
	ld a,(hl)			;42ec   ; rojo y azul
	and 00fh		;42ed
	or c			;42ef
	dec hl			;42f0
	ld e,(hl)			;42f1   ; verde
	ld d,007h		;42f2   ; que color
	call pon_color		;42f4   ; El color D
	inc hl			;42f7
	inc hl			;42f8
	ret			;42f9

; ----------------------------------------------------------------------
; DATOS t_color_7: Rojo, verde y azul: apagado, medio y vivo
;   0x42fa..0x4303  (9 bytes)
DATA_t_color_7:
	defb 000h,000h,003h,004h,006h,007h,006h,000h,000h	; 42fa  .........

; ======================================================================
; CODIGO 0x4303..0x4338  (53 bytes)
; ======================================================================


parpadeo_paleta:		; Doce cambios de paleta seguidos: los relampagos del titulo
	ld a,(0ce23h)		;4303   ; RAYO: en marcha
	cp 001h		;4306   ; vale 1?
	ret nz			;4308
	ld a,(0ce25h)		;4309   ; su cuenta
	inc a			;430c   ; uno mas
	ld (0ce25h),a		;430d   ; su cuenta
	cp 00ch		;4310   ; son doce
	jr nc,parpadeo_acaba		;4312
	and 001h		;4314
	ld b,a			;4316
	ld a,(0ce24h)		;4317   ; cual
	cp 001h		;431a   ; vale 1?
	jr z,parpadeo_pon		;431c
	sla b		;431e
parpadeo_pon:		; Pone la que toca
	ld a,b			;4320
	call paleta_n		;4321   ; Una de tres paletas, por la tabla
	ret			;4324
parpadeo_acaba:		; Se acabo
	ld a,000h		;4325   ; 0, para RAYO
	ld (0ce23h),a		;4327   ; RAYO: en marcha
	ret			;432a
paleta_n:		; Una de tres paletas, por la tabla
	add a,a			;432b   ; dos bytes por entrada
	ld l,a			;432c
	ld h,000h		;432d   ; el numero, en 16 bits
	ld de,04338h		;432f   ; Las rutinas de las tres
	add hl,de			;4332   ; la entrada que toca
	ld e,(hl)			;4333
	inc hl			;4334
	ld d,(hl)			;4335
	ex de,hl			;4336   ; la direccion de la tabla
	jp (hl)			;4337   ; a la rutina de la tabla

; ----------------------------------------------------------------------
; DATOS t_paletas: Las rutinas de las tres
;   0x4338..0x433e  (6 bytes)
DATA_t_paletas:
	defb 03eh,043h,04ch,043h,05ah,043h	; 4338

; ======================================================================
; CODIGO 0x433e..0x436f  (49 bytes)
; ======================================================================


paleta_noche:		; La del titulo entera
	ld hl,0436fh		;433e   ; Dieciseis colores, a tres bytes
	ld de,0caaeh		;4341   ; la paleta que se esta preparando
	ld bc,00030h		;4344
	ldir		;4347   ; la copia
	jp paleta_a_vdp		;4349
paleta_rayo_1:		; Solo del color 11 en adelante
	ld hl,0439fh		;434c   ; Tres colores claros
	ld de,0cacfh		;434f   ; su color 11
	ld bc,00009h		;4352
	ldir		;4355   ; la copia
	jp paleta_a_vdp		;4357
paleta_rayo_2:		; Solo del 8 en adelante
	ld hl,0439fh		;435a   ; Tres colores claros
	ld de,0cac6h		;435d   ; su color 8
	ld bc,00009h		;4360
	ldir		;4363   ; la copia
	jp paleta_a_vdp		;4365
paleta_a_vdp:		; La copia, al VDP
	ld hl,0caaeh		;4368   ; la paleta
	call pon_paleta_3		;436b   ; Los 16 colores de HL, a tres bytes
	ret			;436e

; ----------------------------------------------------------------------
; DATOS p_noche: Dieciseis colores, a tres bytes: rojo, verde y azul
;   0x436f..0x439f  (48 bytes)
DATA_p_noche:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,002h,000h,004h	; 436f  ................
	defb 003h,000h,003h,002h,000h,004h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 437f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,005h,006h,007h,007h,007h,007h	; 438f  ................

; ----------------------------------------------------------------------
; DATOS p_rayo: Tres colores claros
;   0x439f..0x43a8  (9 bytes)
DATA_p_rayo:
	defb 007h,007h,007h,007h,007h,002h,007h,005h,000h	; 439f  .........

; ======================================================================
; CODIGO 0x43a8..0x4528  (384 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== El VDP y la BIOS =====
; ----------------------------------------------------------------------
vram_para_escribir:		; Prepara la direccion HL de la VRAM; la mitad de los 128 KB la dice PAGINA
	push hl			;43a8
	ld a,h			;43a9
	srl a		;43aa
	srl a		;43ac
	srl a		;43ae
	srl a		;43b0
	srl a		;43b2
	srl a		;43b4
	ld b,a			;43b6   ; el valor
	ld a,(0ccf9h)		;43b7   ; PAGINA: la mitad de la VRAM
	or b			;43ba
	ld b,a			;43bb   ; el valor
	ld c,00eh		;43bc   ; el registro del VDP 14
	call registro_vdp		;43be   ; los bits 14-16, al registro 14
	pop hl			;43c1
	push hl			;43c2
	ld a,l			;43c3
	out (099h),a		;43c4   ; los ocho de abajo
	pop hl			;43c6
	ld a,h			;43c7
	and 03fh		;43c8   ; y los seis de arriba, con el bit 6: escribir
	ld b,a			;43ca
	ld a,(0ccfah)		;43cb   ; 40h: para escribir
	or b			;43ce
	out (099h),a		;43cf   ; al VDP
	ret			;43d1
graba:		; Graba la partida en SVDATA.COM (FILINT.COM 0x3903), sin musica mientras tanto
	push ix		;43d2
	push iy		;43d4
	push hl			;43d6
	push bc			;43d7
	push de			;43d8
	call calla		;43d9   ; Calla los tres canales del PSG
	call 03903h		;43dc   ; Graba la partida
	push af			;43df   ; A = 0 si ha ido bien
	call suelta_musica		;43e0   ; Que la interrupcion vuelva a tocar
	pop af			;43e3
	pop de			;43e4
	pop bc			;43e5
	pop hl			;43e6
	pop iy		;43e7
	pop ix		;43e9
	ret			;43eb
enciende:		; BIOS ENASCR: enciende la pantalla
	push af			;43ec
	push bc			;43ed
	push de			;43ee
	push hl			;43ef
	push ix		;43f0
	push iy		;43f2
	ld ix,00044h		;43f4   ; BIOS ENASCR: enciende la pantalla
	call bios		;43f8   ; Llama a la BIOS
	pop iy		;43fb
	pop ix		;43fd
	pop hl			;43ff
	pop de			;4400
	pop bc			;4401
	pop af			;4402
	ret			;4403
apaga:		; BIOS DISSCR: apaga la pantalla
	push af			;4404
	push bc			;4405
	push de			;4406
	push hl			;4407
	push ix		;4408
	push iy		;440a
	ld ix,00041h		;440c   ; BIOS DISSCR: apaga la pantalla
	call bios		;4410   ; Llama a la BIOS
	pop iy		;4413
	pop ix		;4415
	pop hl			;4417
	pop de			;4418
	pop bc			;4419
	pop af			;441a
	ret			;441b
registro_vdp:		; Registro C del VDP = B
	ld a,b			;441c
	out (099h),a		;441d   ; al VDP
	ld a,c			;441f
	and 03fh		;4420
	or 080h		;4422   ; el bit 7 dice que es un registro
	out (099h),a		;4424   ; al VDP
	ret			;4426
lee_vram:		; Un byte de la VRAM, de HL a A (NRDVRM)
	di			;4427   ; que nadie toque el VDP mientras tanto
	push ix		;4428
	push iy		;442a
	push hl			;442c
	push de			;442d
	push bc			;442e
	ld ix,00174h		;442f   ; BIOS NRDVRM: lee un byte de la VRAM
	call bios		;4433   ; Llama a la BIOS
	pop bc			;4436
	pop de			;4437
	pop hl			;4438
	pop iy		;4439
	pop ix		;443b
	ei			;443d   ; ya se puede interrumpir
	ret			;443e
color_borde:		; Registro 7 del VDP = A
	ld b,a			;443f
	out (099h),a		;4440   ; al VDP
	ld a,087h		;4442
	out (099h),a		;4444   ; al VDP
	ret			;4446
fila_teclado:		; Lee la fila A del teclado
	ld c,a			;4447
	in a,(0aah)		;4448   ; el puerto C del 8255: se respeta la mitad de arriba
	and 0f0h		;444a
	add a,c			;444c
	out (0aah),a		;444d   ; que fila del teclado
	in a,(0a9h)		;444f   ; la fila del teclado
	ret			;4451
psg:		; Registro A del PSG = E
	out (0a0h),a		;4452   ; PSG: que registro
	push af			;4454
	ld a,e			;4455
	out (0a1h),a		;4456   ; PSG: el valor
	pop af			;4458
	ret			;4459
lee_psg:		; Lee el registro A del PSG
	out (0a0h),a		;445a   ; PSG: que registro
	in a,(0a2h)		;445c   ; PSG: lee
	ret			;445e
engancha:		; Guarda lo que hay en H.TIMI y pone un salto a 0x40AF
	di			;445f   ; que nadie toque el VDP mientras tanto
	ld hl,0fd9fh		;4460   ; H.TIMI
	ld de,0415eh		;4463
	ld bc,00005h		;4466
	ldir		;4469   ; la copia
	ld a,0c3h		;446b   ; C3h: `jp`
	ld (0fd9fh),a		;446d   ; H.TIMI
	ld hl,040afh		;4470   ; para H.TIMI
	ld (0fda0h),hl		;4473   ; H.TIMI, la direccion
	ei			;4476   ; ya se puede interrumpir
	ret			;4477
desengancha:		; Lo contrario
	di			;4478   ; que nadie toque el VDP mientras tanto
	ld hl,0415eh		;4479
	ld de,0fd9fh		;447c   ; H.TIMI
	ld bc,00005h		;447f
	ldir		;4482   ; la copia
	ei			;4484   ; ya se puede interrumpir
	ret			;4485
borra_sprites:		; BIOS CLRSPR
	di			;4486   ; que nadie toque el VDP mientras tanto
	push af			;4487
	push bc			;4488
	push de			;4489
	push hl			;448a
	push ix		;448b
	push iy		;448d
	ld ix,00056h		;448f   ; BIOS FILVRM
	call bios		;4493   ; Llama a la BIOS
	pop iy		;4496
	pop ix		;4498
	pop hl			;449a
	pop de			;449b
	pop bc			;449c
	pop af			;449d
	ei			;449e   ; ya se puede interrumpir
	ret			;449f
a_vram:		; BC bytes de HL a la VRAM en DE, en la mitad baja
	di			;44a0   ; que nadie toque el VDP mientras tanto
	push af			;44a1
	push bc			;44a2
	push de			;44a3
	push hl			;44a4
	push ix		;44a5
	push iy		;44a7
	ld a,000h		;44a9   ; 0, para PAGINA
	ld (0ccf9h),a		;44ab   ; PAGINA: la mitad de la VRAM
	ld a,040h		;44ae   ; 64, para 40h
	ld (0ccfah),a		;44b0   ; 40h: para escribir
	push hl			;44b3
	push bc			;44b4
	ex de,hl			;44b5
	call vram_para_escribir		;44b6   ; Prepara la direccion HL de la VRAM
	pop bc			;44b9
	pop hl			;44ba
a_vram_byte:		; Uno mas
	ld a,(hl)			;44bb
	out (098h),a		;44bc   ; a la VRAM
	inc hl			;44be
	dec bc			;44bf
	ld a,b			;44c0
	or c			;44c1
	jr nz,a_vram_byte		;44c2
	pop iy		;44c4
	pop ix		;44c6
	pop hl			;44c8
	pop de			;44c9
	pop bc			;44ca
	pop af			;44cb
	ei			;44cc   ; ya se puede interrumpir
	ret			;44cd
color_bios:		; BIOS CHGCLR
	ld ix,00132h		;44ce   ; BIOS CHGCAP: la luz de las mayusculas
	jp bios		;44d2
modo_a_mano:		; R#0 = 4 y R#1 = 70h
	ld c,000h		;44d5   ; el registro del VDP
	ld b,004h		;44d7   ; el valor
	call registro_vdp		;44d9   ; Registro C del VDP = B
	ld c,001h		;44dc   ; el registro del VDP
	ld b,070h		;44de   ; el valor 112
	jp registro_vdp		;44e0
pon_modo:		; SCREEN 5 y los registros a mano: tabla de sprites en 0x6E00 y sus dibujos en 0x7000
	ld a,006h		;44e3   ; el modo
	call modo_bios		;44e5   ; modo 5: 256 x 212, 16 colores
	ld c,002h		;44e8   ; R#2 = 1Fh: se ve la pagina 0
	ld b,01fh		;44ea   ; el valor 31
	call registro_bios		;44ec   ; BIOS WRTVDP
	ld c,000h		;44ef   ; R#0 = 6: SCREEN 5
	ld b,006h		;44f1   ; el valor
	call registro_bios		;44f3   ; BIOS WRTVDP
	ld c,001h		;44f6   ; R#1 = 22h: apagada, con interrupcion y sprites de 16 x 16
	ld b,022h		;44f8   ; el valor 34
	call registro_bios		;44fa   ; BIOS WRTVDP
	ld c,009h		;44fd   ; R#9 = 80h: 212 lineas
	ld b,080h		;44ff   ; el valor 128
	call registro_bios		;4501   ; BIOS WRTVDP
	ld c,005h		;4504   ; R#5 = DFh: los atributos de los sprites, en 0x6E00
	ld b,0dfh		;4506   ; el valor 223
	call registro_bios		;4508   ; BIOS WRTVDP
	ld c,00bh		;450b   ; R#11 = 0
	ld b,000h		;450d   ; el valor
	call registro_bios		;450f   ; BIOS WRTVDP
	ld c,006h		;4512   ; R#6 = 0Eh: los dibujos de los sprites, en 0x7000
	ld b,00eh		;4514   ; el valor 14
	call registro_bios		;4516   ; BIOS WRTVDP
	ld c,007h		;4519   ; R#7 = 0: borde negro
	ld b,000h		;451b   ; el valor
	call registro_bios		;451d   ; BIOS WRTVDP
	ret			;4520
registro_bios:		; BIOS WRTVDP
	ld ix,00047h		;4521   ; BIOS WRTVDP: un registro del VDP
	jp bios		;4525

; ----------------------------------------------------------------------
; DATOS dos_ret: Dos `ret` que no usa nadie
;   0x4528..0x452a  (2 bytes)
DATA_dos_ret:
	defb 0c9h,0c9h	; 4528

; ======================================================================
; CODIGO 0x452a..0x4648  (286 bytes)
; ======================================================================


bios:		; Llama a la BIOS (CALSLT): la direccion va en IX
	ld iy,(0fcc0h)		;452a   ; la ranura de la BIOS (EXPTBL)
	jp 0001ch		;452e   ; BIOS CALSLT - Executes inter-slot call | BIOS CALSLT: llama a una rutina de otra ranura
copia_vdp:		; Orden HMMM/LMMM del VDP: copia un rectangulo de la VRAM, con SX, SY, DX y DY en 0xF562 y ANCHO x ALTO
	ld a,(0f562h)		;4531   ; SX
	ld b,a			;4534   ; el valor
	ld c,020h		;4535   ; el registro del VDP 32
	call registro_vdp		;4537   ; Registro C del VDP = B
	ld a,(0f563h)		;453a   ; registros de la orden del VDP: SX, lo alto
	ld b,a			;453d   ; el valor
	ld c,021h		;453e   ; el registro del VDP 33
	call registro_vdp		;4540   ; Registro C del VDP = B
	ld a,(0f564h)		;4543   ; SY
	ld b,a			;4546   ; el valor
	ld c,022h		;4547   ; el registro del VDP 34
	call registro_vdp		;4549   ; Registro C del VDP = B
	ld a,(0f565h)		;454c   ; registros de la orden del VDP: SY, lo alto
	ld b,a			;454f   ; el valor
	ld c,023h		;4550   ; el registro del VDP 35
	call registro_vdp		;4552   ; Registro C del VDP = B
	ld a,(0f566h)		;4555   ; DX
	ld b,a			;4558   ; el valor
	ld c,024h		;4559   ; el registro del VDP 36
	call registro_vdp		;455b   ; Registro C del VDP = B
	ld a,(0f567h)		;455e   ; registros de la orden del VDP: DX, lo alto
	ld b,a			;4561   ; el valor
	ld c,025h		;4562   ; el registro del VDP 37
	call registro_vdp		;4564   ; Registro C del VDP = B
	ld a,(0f568h)		;4567   ; DY
	ld b,a			;456a   ; el valor
	ld c,026h		;456b   ; el registro del VDP 38
	call registro_vdp		;456d   ; Registro C del VDP = B
	ld a,(0f569h)		;4570   ; registros de la orden del VDP: DY, lo alto
	ld b,a			;4573   ; el valor
	ld c,027h		;4574   ; el registro del VDP 39
	call registro_vdp		;4576   ; Registro C del VDP = B
	ld a,(0ccf1h)		;4579   ; ancho
	ld b,a			;457c   ; el valor
	ld c,028h		;457d   ; el registro del VDP 40
	call registro_vdp		;457f   ; Registro C del VDP = B
	ld b,000h		;4582   ; el valor
	ld c,029h		;4584   ; el registro del VDP 41
	call registro_vdp		;4586   ; Registro C del VDP = B
	ld a,(0ccf2h)		;4589   ; alto
	ld b,a			;458c   ; el valor
	ld c,02ah		;458d   ; el registro del VDP 42
	call registro_vdp		;458f   ; Registro C del VDP = B
	ld b,000h		;4592   ; el valor
	ld c,02bh		;4594   ; el registro del VDP 43
	call registro_vdp		;4596   ; Registro C del VDP = B
	ld b,000h		;4599   ; de izquierda a derecha y de arriba abajo
	ld c,02dh		;459b   ; el registro del VDP 45
	call registro_vdp		;459d   ; Registro C del VDP = B
	ld b,0d0h		;45a0   ; D0h: HMMM, copia por bytes
	ld c,02eh		;45a2   ; el registro del VDP 46
	call registro_vdp		;45a4   ; Registro C del VDP = B
	ret			;45a7
registro_puerto:		; Lo mismo que registro_vdp, por los puertos apuntados
	ld e,c			;45a8
	ld a,(0ccfch)		;45a9   ; puerto de direccion y registros
	ld c,a			;45ac
	out (c),b		;45ad
	out (c),e		;45af
registro_puerto_sale:		; Hecho
	ret			;45b1
copia_bloque_bios:		; BIOS 0x0062: cambia el color
	ld ix,00062h		;45b2   ; BIOS CHGCLR: cambia el color
	jp bios		;45b6
modo_bios:		; BIOS CHGMOD
	ld ix,0005fh		;45b9   ; BIOS CHGMOD: cambia de modo
	jp bios		;45bd
colores_sprite:		; Los 16 colores de linea del sprite A, segun el dibujo que lleva
	push ix		;45c0
	push iy		;45c2
	ld de,06c00h		;45c4   ; la tabla de colores de los sprites
	ld l,a			;45c7
	ld h,000h		;45c8   ; el numero, en 16 bits
	add hl,hl			;45ca
	add hl,hl			;45cb
	add hl,hl			;45cc
	add hl,hl			;45cd
	add hl,de			;45ce
	push hl			;45cf
	pop ix		;45d0
	ld a,(iy+002h)		;45d2   ; dibujo
	ld l,a			;45d5   ; el color va por el numero del dibujo
	ld h,000h		;45d6   ; el numero, en 16 bits
	add hl,hl			;45d8
	add hl,hl			;45d9
	ld de,06a86h		;45da   ; a donde: Sus colores de linea
	add hl,de			;45dd   ; la entrada que toca
	push ix		;45de
	pop de			;45e0
	ld bc,00010h		;45e1   ; cuantos bytes 16
	call a_vram		;45e4   ; BC bytes de HL a la VRAM en DE, en la mitad baja
	pop iy		;45e7
	pop ix		;45e9
	ret			;45eb

; ----------------------------------------------------------------------
; ===== Casillas de 8 x 8: todo lo que se ve se pinta copiando casillas de una pagina de la VRAM a otra =====
; ----------------------------------------------------------------------
pinta_casilla:		; Copia la casilla A a la direccion HL de la pantalla
	push hl			;45ec
	push de			;45ed
	push bc			;45ee
	push af			;45ef
	di			;45f0   ; que nadie toque el VDP mientras tanto
	push hl			;45f1
	call origen_casilla		;45f2   ; De que sitio de la VRAM sale la casilla A
	pop hl			;45f5
	call destino_casilla		;45f6   ; A donde va
	ld a,008h		;45f9   ; 8, para ANCHO de la copia
	ld (0ccf1h),a		;45fb   ; ANCHO de la copia
	ld a,008h		;45fe   ; 8, para ALTO de la copia
	ld (0ccf2h),a		;4600   ; ALTO de la copia
	call copia_vdp		;4603   ; Orden HMMM/LMMM del VDP
	ei			;4606   ; ya se puede interrumpir
	pop af			;4607
	pop bc			;4608
	pop de			;4609
	pop hl			;460a
	ret			;460b
origen_casilla:		; De que sitio de la VRAM sale la casilla A: 32 por fila, y la tanda la dice TANDA
	ld c,a			;460c
	ld b,a			;460d
	and 0e0h		;460e   ; las tres de arriba: la fila
	sub b			;4610
	neg		;4611   ; la columna
	ld e,a			;4613
	srl c		;4614
	srl c		;4616
	srl c		;4618
	srl c		;461a
	srl c		;461c
	ld d,000h		;461e   ; el numero, en 16 bits
	ld hl,04648h		;4620   ; La X de cada una de las 32 columnas
	add hl,de			;4623   ; la entrada que toca
	ld e,(hl)			;4624
	ld (0f562h),de		;4625   ; registros de la orden del VDP: SX
	ld l,c			;4629
	ld h,000h		;462a   ; el numero, en 16 bits
	add hl,hl			;462c
	ld de,04668h		;462d   ; La Y de cada una de las ocho filas
	add hl,de			;4630   ; la entrada que toca
	ld e,(hl)			;4631
	inc hl			;4632
	ld d,(hl)			;4633
	ld a,(0c890h)		;4634   ; a que altura empieza la tanda
	ld l,a			;4637
	ld h,000h		;4638   ; el numero, en 16 bits
	add hl,hl			;463a
	ld bc,04678h		;463b   ; Las doce tandas de 256 casillas
	add hl,bc			;463e   ; la entrada que toca
	ld c,(hl)			;463f
	inc hl			;4640
	ld b,(hl)			;4641
	ex de,hl			;4642
	add hl,bc			;4643
	ld (0f564h),hl		;4644   ; registros de la orden del VDP: SY
	ret			;4647

; ----------------------------------------------------------------------
; DATOS t_columnas: La X de cada una de las 32 columnas
;   0x4648..0x4668  (32 bytes)
DATA_t_columnas:
	defb 000h,008h,010h,018h,020h,028h,030h,038h,040h,048h,050h,058h,060h,068h,070h,078h	; 4648  .... (08@HPX`hpx
	defb 080h,088h,090h,098h,0a0h,0a8h,0b0h,0b8h,0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h	; 4658  ................

; ----------------------------------------------------------------------
; DATOS t_filas: La Y de cada una de las ocho filas
;   0x4668..0x4678  (16 bytes)
DATA_t_filas:
	defb 000h,001h,008h,001h,010h,001h,018h,001h,020h,001h,028h,001h,030h,001h,038h,001h	; 4668  ........ .(.0.8.

; ----------------------------------------------------------------------
; DATOS t_tandas: Las doce tandas de 256 casillas: de 64 en 64 lineas de la
;   VRAM
;   0x4678..0x4690  (24 bytes)
DATA_t_tandas:
	defb 000h,000h,040h,000h,080h,000h,0c0h,000h,000h,001h,040h,001h,080h,001h,0c0h,001h	; 4678  ..@.......@.....
	defb 000h,002h,040h,002h,080h,002h,0c0h,002h	; 4688  ..@.....

; ======================================================================
; CODIGO 0x4690..0x47f2  (354 bytes)
; ======================================================================


destino_casilla:		; A donde va: HL es la direccion en SCREEN 5
	xor a			;4690   ; registros de la orden del VDP, a cero
	ld (0f567h),a		;4691   ; registros de la orden del VDP: DX, lo alto
	ld c,000h		;4694
	ld a,h			;4696
	sla a		;4697
	rl c		;4699
	ld (0f568h),a		;469b   ; registros de la orden del VDP: DY
	ld a,c			;469e
	ld (0f569h),a		;469f   ; registros de la orden del VDP: DY, lo alto
	ld a,(0cb37h)		;46a2   ; para pintar en la otra pagina, 512 lineas mas
	or a			;46a5   ; es cero?
	jr z,destino_casilla_x		;46a6
	push hl			;46a8
	ld hl,(0f568h)		;46a9   ; registros de la orden del VDP: DY
	ld de,00200h		;46ac
	add hl,de			;46af
	ld (0f568h),hl		;46b0   ; registros de la orden del VDP: DY
	pop hl			;46b3
destino_casilla_x:		; La X
	ld a,l			;46b4
	sla a		;46b5
	ld (0f566h),a		;46b7   ; registros de la orden del VDP: DX
	ret			;46ba
pinta_fila:		; B casillas seguidas: los numeros en DE, el sitio en HL
	ld (0caa8h),hl		;46bb   ; a donde va la casilla
	ld hl,00000h		;46be   ; para que casilla de la lista
	ld (0caaah),hl		;46c1   ; que casilla de la lista
	ld (0caach),de		;46c4   ; la lista de casillas
pinta_fila_casilla:		; Una mas
	ld de,(0caach)		;46c8   ; la lista de casillas
	ld hl,(0caaah)		;46cc   ; donde
	add hl,de			;46cf   ; la entrada que toca
	ld a,(hl)			;46d0   ; la casilla
	ld hl,(0caa8h)		;46d1   ; donde
	push bc			;46d4
	call pinta_casilla		;46d5   ; Copia la casilla A a la direccion HL de la pantalla
	pop bc			;46d8
	ld hl,(0caa8h)		;46d9   ; a donde va la casilla
	ld de,00004h		;46dc   ; cuatro bytes: ocho puntos
	add hl,de			;46df   ; la entrada que toca
	ld (0caa8h),hl		;46e0   ; a donde va la casilla
	ld hl,(0caaah)		;46e3   ; que casilla de la lista
	inc hl			;46e6
	ld (0caaah),hl		;46e7   ; que casilla de la lista
	djnz pinta_fila_casilla		;46ea   ; hasta acabar
	xor a			;46ec   ; OTRA_PAGINA, a cero
	ld (0cb37h),a		;46ed   ; OTRA_PAGINA: se pinta donde no se ve
	ret			;46f0

; ----------------------------------------------------------------------
; ===== La paleta =====
; ----------------------------------------------------------------------
pon_paleta:		; Los 16 colores de HL (dos bytes por color), y una copia en PALETA
	di			;46f1   ; que nadie toque el VDP mientras tanto
	push ix		;46f2
	ld a,(0ccfch)		;46f4   ; puerto de direccion y registros
	ld c,a			;46f7
	ld a,000h		;46f8
	out (c),a		;46fa   ; desde el color 0
	ld a,090h		;46fc   ; R#16
	out (c),a		;46fe
	ld b,010h		;4700   ; son 16
	ld a,(0ccfdh)		;4702   ; puerto de la paleta
	ld c,a			;4705
	ld ix,0ccffh		;4706   ; PALETA: la copia
pon_paleta_color:		; Uno mas
	ld e,(hl)			;470a
	inc hl			;470b
	ld d,(hl)			;470c
	out (c),e		;470d
	out (c),d		;470f
	ld (ix+000h),e		;4711   ; la copia
	ld (ix+001h),d		;4714   ; la copia
	inc hl			;4717
	inc ix		;4718
	inc ix		;471a
	djnz pon_paleta_color		;471c   ; hasta acabar
	pop ix		;471e
	ei			;4720   ; ya se puede interrumpir
	ret			;4721
pon_colores:		; Desde el color D, los de HL hasta el FFh
	ld a,(hl)			;4722
	or a			;4723   ; es cero?
	ret m			;4724
	di			;4725   ; que nadie toque el VDP mientras tanto
	push ix		;4726
	ld a,(0ccfch)		;4728   ; puerto de direccion y registros
	ld c,a			;472b
	ld a,d			;472c
	out (c),a		;472d
	ld a,090h		;472f
	out (c),a		;4731
	ld b,010h		;4733
	ld a,(0ccfdh)		;4735   ; puerto de la paleta
	ld c,a			;4738
	ld ix,0ccffh		;4739   ; PALETA: la copia
	ld e,d			;473d
	sla e		;473e
	ld d,000h		;4740   ; el numero, en 16 bits
	add ix,de		;4742
pon_colores_uno:		; Uno mas
	ld e,(hl)			;4744
	inc hl			;4745
	ld d,(hl)			;4746
	out (c),e		;4747
	out (c),d		;4749
	ld (ix+000h),e		;474b   ; la copia
	ld (ix+001h),d		;474e   ; la copia
	inc hl			;4751
	inc ix		;4752
	inc ix		;4754
	ld a,(hl)			;4756
	cp 0ffh		;4757
	jr z,pon_colores_fin		;4759
	djnz pon_colores_uno		;475b   ; hasta acabar
pon_colores_fin:		; Acaba
	pop ix		;475d
	ei			;475f   ; ya se puede interrumpir
	ret			;4760
pon_paleta_3:		; Los 16 colores de HL, a tres bytes: rojo, verde y azul
	di			;4761   ; que nadie toque el VDP mientras tanto
	push ix		;4762
	ld a,(0ccfch)		;4764   ; puerto de direccion y registros
	ld c,a			;4767
	ld a,000h		;4768
	out (c),a		;476a
	ld a,090h		;476c
	out (c),a		;476e
	ld b,010h		;4770
	ld a,(0ccfdh)		;4772   ; puerto de la paleta
	ld c,a			;4775
	ld ix,0ccffh		;4776   ; PALETA: la copia
pon_paleta_3_color:		; Uno mas
	ld a,(hl)			;477a
	inc hl			;477b
	ld d,(hl)			;477c
	inc hl			;477d
	ld e,(hl)			;477e
	sla a		;477f   ; el rojo, a la mitad de arriba
	sla a		;4781
	sla a		;4783
	sla a		;4785
	or e			;4787
	ld e,a			;4788
	out (c),e		;4789
	out (c),d		;478b
	ld (ix+000h),e		;478d   ; la copia
	ld (ix+001h),d		;4790   ; la copia
	inc hl			;4793
	inc ix		;4794
	inc ix		;4796
	djnz pon_paleta_3_color		;4798   ; hasta acabar
	pop ix		;479a
	ei			;479c   ; ya se puede interrumpir
	ret			;479d
pon_color:		; El color D: A = rojo y azul, E = verde
	di			;479e   ; que nadie toque el VDP mientras tanto
	push ix		;479f
	push hl			;47a1
	ld l,a			;47a2
	ld a,(0ccfch)		;47a3   ; puerto de direccion y registros
	ld c,a			;47a6
	ld a,d			;47a7
	out (c),a		;47a8
	ld a,090h		;47aa
	out (c),a		;47ac
	ld a,(0ccfdh)		;47ae   ; puerto de la paleta
	ld c,a			;47b1
	out (c),l		;47b2
	out (c),e		;47b4
	ld ix,0ccffh		;47b6   ; PALETA: la copia
	ld c,d			;47ba
	sla c		;47bb
	ld b,000h		;47bd   ; el numero, en 16 bits
	add ix,bc		;47bf
	ld (ix+000h),l		;47c1   ; la copia
	ld (ix+001h),e		;47c4   ; la copia
	pop hl			;47c7
	pop ix		;47c8
	ei			;47ca   ; ya se puede interrumpir
	ret			;47cb
espera_cuadros:		; Espera HL cuadros
	push af			;47cc
espera_cuadros_uno:		; Uno mas
	halt			;47cd   ; un cuadro
	dec hl			;47ce
	ld a,l			;47cf
	or h			;47d0
	jr nz,espera_cuadros_uno		;47d1
	pop af			;47d3
	ret			;47d4
borra_pantalla:		; 27 filas de casillas vacias
	ld a,00bh		;47d5   ; 11, para TANDA
	ld (0c890h),a		;47d7   ; TANDA: de que 256 casillas
	ld b,01bh		;47da   ; cuantas 27
	ld hl,00000h		;47dc   ; donde
borra_pantalla_fila:		; Una mas
	ld de,047f2h		;47df   ; que casillas: Una fila vacia
	push hl			;47e2
	push bc			;47e3
	ld b,020h		;47e4   ; cuantas 32
	call pinta_fila		;47e6   ; B casillas seguidas
	pop bc			;47e9
	pop hl			;47ea
	ld de,00400h		;47eb   ; MPDATn.COM: la tabla de las figuras
	add hl,de			;47ee   ; la entrada que toca
	djnz borra_pantalla_fila		;47ef   ; hasta acabar
	ret			;47f1

; ----------------------------------------------------------------------
; DATOS t_fila_vacia: Una fila vacia
;   0x47f2..0x4814  (34 bytes)
DATA_t_fila_vacia:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 47f2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4802  ................
	defb 000h,000h	; 4812

; ======================================================================
; CODIGO 0x4814..0x4a39  (549 bytes)
; ======================================================================


pinta_pantalla_vieja:		; Pinta un rectangulo de casillas con otro metodo, copiando desde la RAM. No la llama nadie
	nop			;4814
	nop			;4815
	ld (0caa6h),hl		;4816   ; principio de la fila
	ld (0caa8h),hl		;4819   ; a donde va la casilla
	ld hl,00000h		;481c   ; para que casilla de la lista
	ld (0caaah),hl		;481f   ; que casilla de la lista
	ld (0caach),de		;4822   ; la lista de casillas
	ld c,008h		;4826
pinta_pantalla_vieja_1:
	ld b,020h		;4828
pinta_pantalla_vieja_2:
	ld a,(0caaah)		;482a   ; que casilla de la lista
	ld hl,(0caa8h)		;482d   ; a donde va la casilla
	push bc			;4830
	call pinta_casilla_vieja		;4831   ; La casilla A, ocho lineas de cuatro bytes, a la VRAM
	pop bc			;4834
	ld hl,(0caa8h)		;4835   ; a donde va la casilla
	ld d,000h		;4838   ; el numero, en 16 bits
	ld e,004h		;483a
	add hl,de			;483c
	ld (0caa8h),hl		;483d   ; a donde va la casilla
	ld hl,0caaah		;4840   ; que casilla de la lista
	inc (hl)			;4843
	djnz pinta_pantalla_vieja_2		;4844   ; hasta acabar
	ld hl,(0caa6h)		;4846   ; principio de la fila
	ld de,00400h		;4849   ; MPDATn.COM: la tabla de las figuras
	add hl,de			;484c   ; la entrada que toca
	ld (0caa6h),hl		;484d   ; principio de la fila
	ld (0caa8h),hl		;4850   ; a donde va la casilla
	dec c			;4853
	jp nz,pinta_pantalla_vieja_1		;4854
	ret			;4857
pinta_casilla_vieja:		; La casilla A, ocho lineas de cuatro bytes, a la VRAM. Solo la llama la anterior
	ld c,008h		;4858
	ld (0caa2h),hl		;485a
	ld l,a			;485d
	ld h,000h		;485e   ; el numero, en 16 bits
	push af			;4860
	and 0f0h		;4861
	ld e,a			;4863
	ld d,000h		;4864   ; el numero, en 16 bits
	ld b,005h		;4866
pinta_casilla_vieja_1:
	sla e		;4868
	rl d		;486a
	djnz pinta_casilla_vieja_1		;486c   ; hasta acabar
	pop af			;486e
	and 00fh		;486f
	ld l,a			;4871
	ld h,000h		;4872   ; el numero, en 16 bits
	ld b,005h		;4874
pinta_casilla_vieja_2:
	add hl,hl			;4876
	djnz pinta_casilla_vieja_2		;4877   ; hasta acabar
	add hl,de			;4879   ; la entrada que toca
	ld de,(0ca9ah)		;487a
	add hl,de			;487e
	ld (0caa4h),hl		;487f
pinta_casilla_vieja_3:
	push bc			;4882
	ld de,(0caa2h)		;4883   ; a donde
	ld hl,(0caa4h)		;4887   ; de donde
	ld bc,00004h		;488a   ; cuantos bytes
	call a_vram		;488d   ; BC bytes de HL a la VRAM en DE, en la mitad baja
	pop bc			;4890
	ld hl,(0caa2h)		;4891
	ld de,00080h		;4894   ; la zona del disco
	add hl,de			;4897   ; la entrada que toca
	ld (0caa2h),hl		;4898
	ld hl,(0caa4h)		;489b
	ld de,00004h		;489e
	add hl,de			;48a1
	ld (0caa4h),hl		;48a2
	dec c			;48a5
	jp nz,pinta_casilla_vieja_3		;48a6
	ret			;48a9
ensenya_dibujo:		; Copia el dibujo montado aparte (144 x 112 puntos) a la pantalla de un golpe
	push hl			;48aa
	push de			;48ab
	push bc			;48ac
	push af			;48ad
	ld hl,00000h		;48ae   ; para registros de la orden del VDP
	ld (0f562h),hl		;48b1   ; registros de la orden del VDP: SX
	ld hl,00170h		;48b4   ; empieza en la linea 368
	ld (0f564h),hl		;48b7   ; registros de la orden del VDP: SY
	xor a			;48ba   ; registros de la orden del VDP, a cero
	ld (0f567h),a		;48bb   ; registros de la orden del VDP: DX, lo alto
	ld (0f569h),a		;48be   ; registros de la orden del VDP: DY, lo alto
	ld a,010h		;48c1   ; X e Y = 16
	ld (0f566h),a		;48c3   ; registros de la orden del VDP: DX
	ld (0f568h),a		;48c6   ; registros de la orden del VDP: DY
	ld a,090h		;48c9   ; 144 puntos de ancho
	ld (0ccf1h),a		;48cb   ; ANCHO de la copia
	ld a,070h		;48ce   ; 112 de alto
	ld (0ccf2h),a		;48d0   ; ALTO de la copia
	call copia_vdp		;48d3   ; Orden HMMM/LMMM del VDP
	ei			;48d6   ; ya se puede interrumpir
	pop af			;48d7
	pop bc			;48d8
	pop de			;48d9
	pop hl			;48da
	ret			;48db

; ----------------------------------------------------------------------
; ===== Las figuras: se montan con sprites de 16 x 16 =====
; ----------------------------------------------------------------------
pon_figura:		; Monta la figura de FIGURA_DIR y sus colores
	ld a,001h		;48dc   ; 1, para que sprite toca
	ld (0cb7ah),a		;48de   ; que sprite toca
	ld hl,(0cb4fh)		;48e1   ; la ficha
	call monta_figura		;48e4   ; Lee la ficha
	call colores_figura		;48e7   ; Los colores de la figura, detras de sus numeros
	ret			;48ea
monta_figura:		; Lee la ficha: X, Y, filas y columnas y los numeros de los dibujos (FFh acaba, FEh otro trozo)
	push hl			;48eb
	ld de,0cb84h		;48ec   ; la ficha que se esta montando
	ld bc,00006h		;48ef
	ldir		;48f2   ; la copia
	pop hl			;48f4
	ld de,00006h		;48f5
	add hl,de			;48f8
	xor a			;48f9   ; que dibujo, a cero
	ld (0cb8eh),a		;48fa   ; que dibujo
	ld a,004h		;48fd   ; 4, para a que hueco va
	ld (0cb8fh),a		;48ff   ; a que hueco va
	ld iy,0c814h		;4902   ; SPRITES, desde el segundo
monta_figura_trozo:		; Un trozo mas
	ld ix,0cb84h		;4906   ; la ficha que se esta montando
	ld (ix+008h),000h		;490a   ; por que columna va
	call sitio_figura		;490e   ; La X
monta_figura_uno:		; Un sprite mas; el 0 es un hueco
	ld a,(hl)			;4911
	or a			;4912   ; es cero?
	jp z,monta_figura_siguiente		;4913
	ld (ix+00ah),a		;4916   ; que dibujo
	call numero_dibujo		;4919   ; Cada sprite estrena un dibujo de 16 x 16
	ld a,(ix+007h)		;491c   ; Y, en puntos
	ld (iy+000h),a		;491f   ; Y
	ld a,(ix+006h)		;4922   ; X, en puntos
	ld (iy+001h),a		;4925   ; X
	push ix		;4928
	push iy		;492a
	push hl			;492c
	call dibujo_a_vram		;492d   ; Copia el dibujo de 16 x 16 a la tabla de sprites
	call colores_dibujo		;4930   ; Copia sus colores de linea
	pop hl			;4933
	pop iy		;4934
	pop ix		;4936
	ld de,00004h		;4938
	add iy,de		;493b
monta_figura_siguiente:		; El siguiente numero
	inc hl			;493d
	ld a,(hl)			;493e
	cp 0ffh		;493f
	jp z,monta_figura_acaba		;4941
	cp 0feh		;4944
	jp z,monta_figura_otro		;4946
	inc (ix+008h)		;4949   ; por que columna va
	ld a,(ix+006h)		;494c   ; X, en puntos
	add a,010h		;494f   ; 16 puntos a la derecha
	ld (ix+006h),a		;4951   ; X, en puntos
	ld a,(ix+008h)		;4954   ; por que columna va
	cp (ix+002h)		;4957   ; sprites por fila
	jp nz,monta_figura_uno		;495a
	ld a,(ix+007h)		;495d   ; fila nueva: 16 puntos abajo
	add a,010h		;4960
	ld (ix+007h),a		;4962   ; Y, en puntos
	ld a,(ix+009h)		;4965   ; la X de la fila
	ld (ix+006h),a		;4968   ; X, en puntos
	ld (ix+008h),000h		;496b   ; por que columna va
	jp monta_figura_uno		;496f
monta_figura_otro:		; FEh: sigue otro trozo de la ficha
	inc hl			;4972
	jp monta_figura_trozo		;4973
monta_figura_acaba:		; FFh: se acabo
	ret			;4976
sitio_figura:		; La X y la Y, de casillas a puntos
	ld a,(ix+000h)		;4977   ; X
	sub 001h		;497a
	sla a		;497c
	sla a		;497e
	sla a		;4980
	add a,010h		;4982   ; 16 puntos de margen
	ld (ix+006h),a		;4984   ; X, en puntos
	ld (ix+009h),a		;4987   ; la X de la fila
	ld a,(ix+001h)		;498a   ; Y
	sub 001h		;498d
	sla a		;498f
	sla a		;4991
	sla a		;4993
	add a,00fh		;4995   ; la Y del sprite va una linea por encima
	ld (ix+007h),a		;4997   ; Y, en puntos
	ret			;499a
numero_dibujo:		; Cada sprite estrena un dibujo de 16 x 16
	ld a,(ix+00bh)		;499b   ; que hueco
	add a,004h		;499e
	ld (ix+00bh),a		;49a0   ; que hueco
	ld (iy+002h),a		;49a3   ; dibujo
	ret			;49a6
colores_figura:		; Los colores de la figura, detras de sus numeros
	inc hl			;49a7
	ld a,(hl)			;49a8
	inc hl			;49a9
	and 00fh		;49aa
	ld d,a			;49ac   ; desde cual
	call pon_colores		;49ad   ; Desde el color D, los de HL hasta el FFh
	ret			;49b0
dibujo_a_vram:		; Copia el dibujo de 16 x 16 a la tabla de sprites
	push hl			;49b1
	push de			;49b2
	push bc			;49b3
	push af			;49b4   ; de que tanda sale
	ld a,(0cb88h)		;49b5   ; de que tanda son los dibujos
	sla a		;49b8
	ld l,a			;49ba
	ld h,000h		;49bb   ; el numero, en 16 bits
	ld de,04a39h		;49bd   ; A que altura de la VRAM empieza cada tanda de dibujos
	add hl,de			;49c0   ; la entrada que toca
	ld e,(hl)			;49c1
	inc hl			;49c2
	ld d,(hl)			;49c3
	ld (0cb76h),de		;49c4   ; la tanda de dibujos
	ld a,(0cb8eh)		;49c8   ; que dibujo
	cp 0ffh		;49cb   ; vale 255?
	jp z,dibujo_sale		;49cd
	and 003h		;49d0
	ld b,a			;49d2
	jr z,dibujo_fila		;49d3
	xor a			;49d5
dibujo_columna:		; La X de donde sale
	add a,040h		;49d6
	djnz dibujo_columna		;49d8   ; hasta acabar
dibujo_fila:		; Y la Y
	ld c,a			;49da
	ld (0f562h),bc		;49db   ; registros de la orden del VDP: SX
	ld b,000h		;49df   ; el numero, en 16 bits
	ld a,(0cb8eh)		;49e1   ; que dibujo
dibujo_fila_resta:		; Cuatro por linea
	sub 004h		;49e4
	jr c,dibujo_destino		;49e6
	inc b			;49e8
	jr dibujo_fila_resta		;49e9
dibujo_destino:		; A donde va
	ld c,b			;49eb
	ld b,000h		;49ec   ; el numero, en 16 bits
	ld hl,(0cb76h)		;49ee   ; la tanda de dibujos
	add hl,bc			;49f1   ; la entrada que toca
	ld (0f564h),hl		;49f2   ; registros de la orden del VDP: SY
	ld a,(0cb8fh)		;49f5   ; a que hueco va
	and 00fh		;49f8
	sla a		;49fa
	sla a		;49fc
	sla a		;49fe
	sla a		;4a00
	ld l,a			;4a02
	ld h,000h		;4a03   ; el numero, en 16 bits
	ld (0f566h),hl		;4a05   ; registros de la orden del VDP: DX
	ld a,(0cb8fh)		;4a08   ; a que hueco va
	and 0f0h		;4a0b
	srl a		;4a0d
	srl a		;4a0f
	srl a		;4a11
	srl a		;4a13
	sla a		;4a15
	ld l,a			;4a17
	ld h,000h		;4a18   ; el numero, en 16 bits
	ld de,04a51h		;4a1a   ; A que altura van, de ocho en ocho
	add hl,de			;4a1d   ; la entrada que toca
	ld e,(hl)			;4a1e
	inc hl			;4a1f
	ld d,(hl)			;4a20
	ld (0f568h),de		;4a21   ; registros de la orden del VDP: DY
	di			;4a25   ; que nadie toque el VDP mientras tanto
	ld a,040h		;4a26   ; 64, para ANCHO de la copia
	ld (0ccf1h),a		;4a28   ; ANCHO de la copia
	ld a,001h		;4a2b   ; 1, para ALTO de la copia
	ld (0ccf2h),a		;4a2d   ; ALTO de la copia
	call copia_vdp		;4a30   ; Orden HMMM/LMMM del VDP
	ei			;4a33   ; ya se puede interrumpir
dibujo_sale:		; Hecho
	pop af			;4a34
	pop bc			;4a35
	pop de			;4a36
	pop hl			;4a37
	ret			;4a38

; ----------------------------------------------------------------------
; DATOS t_dibujos_origen: A que altura de la VRAM empieza cada tanda de
;   dibujos
;   0x4a39..0x4a51  (24 bytes)
DATA_t_dibujos_origen:
	defb 000h,001h,040h,001h,080h,001h,0c0h,001h,000h,002h,040h,002h,080h,002h,0c0h,002h	; 4a39  ..@.......@.....
	defb 000h,003h,040h,003h,080h,003h,0c0h,003h	; 4a49  ..@.....

; ----------------------------------------------------------------------
; DATOS t_dibujos_destino: A que altura van, de ocho en ocho
;   0x4a51..0x4a73  (34 bytes)
DATA_t_dibujos_destino:
	defb 0e0h,000h,0e1h,000h,0e2h,000h,0e3h,000h,0e4h,000h,0e5h,000h,0e6h,000h,0e7h,000h	; 4a51  ................
	defb 0e8h,000h,0e9h,000h,0eah,000h,0ebh,000h,0ech,000h,0edh,000h,0eeh,000h,0efh,000h	; 4a61  ................
	defb 0f0h,000h	; 4a71

; ======================================================================
; CODIGO 0x4a73..0x4af5  (130 bytes)
; ======================================================================


colores_dibujo:		; Copia sus colores de linea
	push hl			;4a73
	push de			;4a74
	push bc			;4a75
	push af			;4a76
	ld a,007h		;4a77
	sla a		;4a79
	ld l,a			;4a7b
	ld h,000h		;4a7c   ; el numero, en 16 bits
	ld de,04af5h		;4a7e   ; Donde estan los colores de cada tanda
	add hl,de			;4a81   ; la entrada que toca
	ld e,(hl)			;4a82
	inc hl			;4a83
	ld d,(hl)			;4a84
	ld (0cb7bh),de		;4a85   ; la tanda de colores
	ld a,(0cb8eh)		;4a89   ; que dibujo
	srl a		;4a8c
	srl a		;4a8e
	srl a		;4a90
	ld l,a			;4a92
	ld h,000h		;4a93   ; el numero, en 16 bits
	ld de,(0cb7bh)		;4a95   ; la tanda de colores
	add hl,de			;4a99   ; la entrada que toca
	ld (0f564h),hl		;4a9a   ; registros de la orden del VDP: SY
	ld a,(0cb8eh)		;4a9d   ; que dibujo
	and 007h		;4aa0
	sla a		;4aa2
	sla a		;4aa4
	sla a		;4aa6
	sla a		;4aa8
	sla a		;4aaa
	ld l,a			;4aac
	ld h,000h		;4aad   ; el numero, en 16 bits
	ld (0f562h),hl		;4aaf   ; registros de la orden del VDP: SX
	ld a,(0cb7ah)		;4ab2   ; que sprite toca
	srl a		;4ab5
	srl a		;4ab7
	srl a		;4ab9
	ld de,000d8h		;4abb
	ld l,a			;4abe
	ld h,000h		;4abf   ; el numero, en 16 bits
	add hl,de			;4ac1   ; la entrada que toca
	ld (0f568h),hl		;4ac2   ; registros de la orden del VDP: DY
	ld a,(0cb7ah)		;4ac5   ; que sprite toca
	and 007h		;4ac8
	sla a		;4aca
	sla a		;4acc
	sla a		;4ace
	sla a		;4ad0
	sla a		;4ad2
	ld l,a			;4ad4
	ld h,000h		;4ad5   ; el numero, en 16 bits
	ld (0f566h),hl		;4ad7   ; registros de la orden del VDP: DX
	di			;4ada   ; que nadie toque el VDP mientras tanto
	ld a,020h		;4adb   ; 32, para ANCHO de la copia
	ld (0ccf1h),a		;4add   ; ANCHO de la copia
	ld a,001h		;4ae0   ; 1, para ALTO de la copia
	ld (0ccf2h),a		;4ae2   ; ALTO de la copia
	call copia_vdp		;4ae5   ; Orden HMMM/LMMM del VDP
	ei			;4ae8   ; ya se puede interrumpir
	ld a,(0cb7ah)		;4ae9   ; que sprite toca
	inc a			;4aec   ; uno mas
	ld (0cb7ah),a		;4aed   ; que sprite toca
	pop af			;4af0
	pop bc			;4af1
	pop de			;4af2
	pop hl			;4af3
	ret			;4af4

; ----------------------------------------------------------------------
; DATOS t_colores_origen: Donde estan los colores de cada tanda
;   0x4af5..0x4b25  (48 bytes)
DATA_t_colores_origen:
	defb 000h,001h,020h,001h,040h,001h,060h,001h,080h,001h,0a0h,001h,0c0h,001h,0e0h,001h	; 4af5  .. .@.`.........
	defb 000h,002h,020h,002h,040h,002h,060h,002h,080h,002h,0a0h,002h,0c0h,002h,0e0h,002h	; 4b05  .. .@.`.........
	defb 000h,003h,020h,003h,040h,003h,060h,003h,080h,003h,0a0h,003h,0c0h,003h,0e0h,003h	; 4b15  .. .@.`.........

; ======================================================================
; CODIGO 0x4b25..0x4ce7  (450 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== La musica: tres canales del PSG, y otros tres de ruidos encima =====
; ----------------------------------------------------------------------
borra_musica:		; Calla y pone a cero los tres canales
	di			;4b25   ; que nadie toque el VDP mientras tanto
	xor a			;4b26
	ld hl,0cd88h		;4b27   ; CANAL A de la musica: 32 bytes
	ld de,0cd89h		;4b2a
	ld bc,0004fh		;4b2d
	ld (hl),a			;4b30
	ldir		;4b31   ; la copia
calla:		; Calla los tres canales del PSG
	di			;4b33   ; que nadie toque el VDP mientras tanto
	ld a,007h		;4b34   ; R#7: mezclador
	ld (0cde9h),a		;4b36   ; MUDA: la musica esta parada
	ld e,0bfh		;4b39   ; BFh: tonos y ruidos cerrados
	call pon_psg		;4b3b   ; Registro A del PSG = E
	ei			;4b3e   ; ya se puede interrumpir
	ret			;4b3f
musica:		; Empieza la musica A: tres canales, de la tabla de 0x7800
	di			;4b40   ; que nadie toque el VDP mientras tanto
	add a,a			;4b41   ; dos bytes por entrada
	ld l,a			;4b42
	ld h,000h		;4b43   ; el numero, en 16 bits
	push hl			;4b45
	pop de			;4b46
	add hl,de			;4b47
	add hl,de			;4b48   ; seis bytes por musica: tres direcciones
	ld de,07800h		;4b49   ; MCDATA.COM: la tabla de las musicas
	add hl,de			;4b4c   ; la entrada que toca
	ld ix,0cd88h		;4b4d   ; CANAL A de la musica: 32 bytes
	call prepara_canal		;4b51   ; Pone un canal en el principio de su partitura
	ld ix,0cda8h		;4b54   ; CANAL B
	call prepara_canal		;4b58   ; Pone un canal en el principio de su partitura
	ld ix,0cdc8h		;4b5b   ; CANAL C
	call prepara_canal		;4b5f   ; Pone un canal en el principio de su partitura
suelta_musica:		; Que la interrupcion vuelva a tocar
	di			;4b62   ; que nadie toque el VDP mientras tanto
	xor a			;4b63   ; MUDA, a cero
	ld (0cde9h),a		;4b64   ; MUDA: la musica esta parada
	ei			;4b67   ; ya se puede interrumpir
	ret			;4b68
prepara_canal:		; Pone un canal en el principio de su partitura
	xor a			;4b69
	ld e,(hl)			;4b6a
	inc hl			;4b6b
	ld d,(hl)			;4b6c
	inc hl			;4b6d
	dec de			;4b6e
	dec de			;4b6f
	ld (ix+000h),001h		;4b70   ; en marcha
	ld (ix+001h),e		;4b74   ; por donde va
	ld (ix+002h),d		;4b77   ; por donde va, lo alto
	ld (ix+003h),e		;4b7a   ; el principio
	ld (ix+004h),d		;4b7d   ; el principio, lo alto
	ld (ix+005h),a		;4b80   ; lo que baja el volumen
	ld (ix+006h),a		;4b83   ; instrumento
	ld (ix+00bh),a		;4b86   ; cuadros que faltan
	ld (ix+00dh),001h		;4b89   ; tono y ruido
	ld (ix+00eh),a		;4b8d   ; vueltas del bucle
	ld (ix+014h),a		;4b90   ; el efecto
	ld (ix+015h),a		;4b93   ; el efecto, lo alto
	ld (ix+016h),a		;4b96   ; volumen del efecto
	ld (ix+017h),a		;4b99   ; tono y ruido del efecto
	ld (ix+018h),a		;4b9c   ; del efecto
	ret			;4b9f
ruido:		; Suelta el ruido A: tres partituras, de la tabla de 0x9AB4
	di			;4ba0   ; que nadie toque el VDP mientras tanto
	add a,a			;4ba1   ; dos bytes por entrada
	ld l,a			;4ba2
	ld h,000h		;4ba3   ; el numero, en 16 bits
	push hl			;4ba5
	pop de			;4ba6
	add hl,de			;4ba7
	add hl,de			;4ba8
	ld de,09ab4h		;4ba9   ; MCDATA.COM: la tabla de los ruidos
	add hl,de			;4bac   ; la entrada que toca
	ld ix,0cd88h		;4bad   ; CANAL A de la musica: 32 bytes
	call prepara_ruido		;4bb1   ; Pone la partitura del ruido en un canal
	ld ix,0cda8h		;4bb4   ; CANAL B
	call prepara_ruido		;4bb8   ; Pone la partitura del ruido en un canal
	ld ix,0cdc8h		;4bbb   ; CANAL C
	call prepara_ruido		;4bbf   ; Pone la partitura del ruido en un canal
	jp suelta_musica		;4bc2
prepara_ruido:		; Pone la partitura del ruido en un canal
	ld a,(hl)			;4bc5
	ld (ix+014h),a		;4bc6   ; el efecto
	inc hl			;4bc9
	ld a,(hl)			;4bca
	ld (ix+015h),a		;4bcb   ; el efecto, lo alto
	inc hl			;4bce
	ret			;4bcf
toca:		; En cada cuadro: los tres canales de la musica, los ruidos encima, y todo al PSG
	ld a,(0cde9h)		;4bd0   ; MUDA: la musica esta parada
	or a			;4bd3   ; es cero?
	ret nz			;4bd4   ; ahora no
	ld a,(0cde8h)		;4bd5   ; RUIDO de la musica
	ld (0cdf1h),a		;4bd8   ; PSG 6: el ruido
	ld a,0bfh		;4bdb   ; el mezclador, cerrado; cada canal abre lo suyo
	ld (0cdf2h),a		;4bdd   ; PSG 7: el mezclador
	ld ix,0cd88h		;4be0   ; CANAL A de la musica: 32 bytes
	xor a			;4be4
	call toca_canal		;4be5   ; Un cuadro de un canal de musica
	call toca_ruido		;4be8   ; Un cuadro del ruido, que tapa lo que toque la musica en ese cana
	ld ix,0cda8h		;4beb   ; CANAL B
	ld a,001h		;4bef
	call toca_canal		;4bf1   ; Un cuadro de un canal de musica
	call toca_ruido		;4bf4   ; Un cuadro del ruido, que tapa lo que toque la musica en ese cana
	ld ix,0cdc8h		;4bf7   ; CANAL C
	ld a,002h		;4bfb
	call toca_canal		;4bfd   ; Un cuadro de un canal de musica
	call toca_ruido		;4c00   ; Un cuadro del ruido, que tapa lo que toque la musica en ese cana
	ld b,00bh		;4c03   ; once registros: tonos, ruido, mezclador y volumenes
	xor a			;4c05
	ld hl,0cdebh		;4c06   ; PSG: la copia de los once registros
toca_registro:		; Uno mas
	ld e,(hl)			;4c09   ; el valor
	call pon_psg		;4c0a   ; Registro A del PSG = E
	inc a			;4c0d
	inc hl			;4c0e
	djnz toca_registro		;4c0f   ; hasta acabar
	ret			;4c11
toca_canal:		; Un cuadro de un canal de musica
	ld (0cdeah),a		;4c12   ; que canal toca
toca_canal_nota:		; Si la nota se ha acabado, la siguiente
	ld a,(ix+000h)		;4c15   ; en marcha
	or a			;4c18   ; es cero?
	ret z			;4c19
	ld a,(ix+00bh)		;4c1a   ; cuadros que faltan
	or a			;4c1d   ; es cero?
	jr nz,nota_sigue		;4c1e
	ld l,(ix+001h)		;4c20   ; por donde va
	ld h,(ix+002h)		;4c23   ; por donde va, lo alto
	inc hl			;4c26
	inc hl			;4c27
	ld (ix+001h),l		;4c28   ; por donde va
	ld (ix+002h),h		;4c2b   ; por donde va, lo alto
	ld a,(hl)			;4c2e
	inc hl			;4c2f
	cp 0f0h		;4c30   ; de F0h en adelante son ordenes
	jr c,nota_nueva		;4c32
	call orden_musica		;4c34   ; Salta a la orden F0h-FFh
	jr toca_canal_nota		;4c37
nota_nueva:		; Nota y duracion
	ld b,(hl)			;4c39
	ld (ix+00bh),b		;4c3a   ; cuadros que faltan
	or a			;4c3d   ; la nota 0 es silencio
	jr nz,nota_tono		;4c3e
	ld (ix+009h),a		;4c40   ; periodo
	ld (ix+00ah),a		;4c43   ; periodo, lo alto
	jr canal_al_psg		;4c46
nota_tono:		; La mitad de abajo es la nota; la de arriba, la octava
	ld b,a			;4c48
	and 00fh		;4c49
	add a,a			;4c4b   ; dos bytes por entrada
	ld l,a			;4c4c
	ld h,000h		;4c4d   ; el numero, en 16 bits
	ld de,04e5bh		;4c4f   ; El periodo de las doce notas de la octava mas baja
	add hl,de			;4c52   ; la entrada que toca
	ld e,(hl)			;4c53
	inc hl			;4c54
	ld d,(hl)			;4c55
	srl b		;4c56
	srl b		;4c58
	srl b		;4c5a
	srl b		;4c5c
	dec b			;4c5e
	jr z,nota_volumen		;4c5f
nota_octava:		; Una octava mas: la mitad del periodo
	srl d		;4c61
	rr e		;4c63
	djnz nota_octava		;4c65   ; hasta acabar
nota_volumen:		; Empieza la forma del volumen (el instrumento)
	ld (ix+009h),e		;4c67   ; periodo
	ld (ix+00ah),d		;4c6a   ; periodo, lo alto
	ld a,(ix+006h)		;4c6d   ; instrumento
	add a,a			;4c70   ; dos bytes por entrada
	ld l,a			;4c71
	ld h,000h		;4c72   ; el numero, en 16 bits
	ld de,04e73h		;4c74   ; Las nueve formas de volumen
	add hl,de			;4c77   ; la entrada que toca
	ld e,(hl)			;4c78
	inc hl			;4c79
	ld d,(hl)			;4c7a
	ld (ix+007h),e		;4c7b   ; por donde va la forma
	ld (ix+008h),d		;4c7e   ; lo alto
	jr canal_al_psg		;4c81
nota_sigue:		; Un cuadro menos
	dec a			;4c83
	ld (ix+00bh),a		;4c84   ; cuadros que faltan
canal_al_psg:		; El tono y el volumen de este cuadro, a la copia del PSG
	ld a,(0cdeah)		;4c87   ; que canal toca
	ld l,a			;4c8a
	ld h,000h		;4c8b   ; el numero, en 16 bits
	add hl,hl			;4c8d
	ld de,0cdebh		;4c8e   ; PSG: la copia de los once registros
	add hl,de			;4c91   ; la entrada que toca
	ld e,(ix+009h)		;4c92   ; periodo
	ld (hl),e			;4c95
	inc hl			;4c96
	ld d,(ix+00ah)		;4c97   ; periodo, lo alto
	ld (hl),d			;4c9a
	push de			;4c9b
	ld l,(ix+007h)		;4c9c   ; por donde va la forma
	ld h,(ix+008h)		;4c9f   ; lo alto
	ld a,(hl)			;4ca2
	cp 0ffh		;4ca3   ; FFh: la forma se queda en el ultimo valor
	jr z,canal_pon		;4ca5
	ld b,(ix+005h)		;4ca7   ; lo que baja el volumen
	sub b			;4caa   ; menos lo que baja el canal
	jr nc,canal_volumen		;4cab
	xor a			;4cad
canal_volumen:		; Y no baja de cero
	ld (ix+00ch),a		;4cae   ; volumen
	inc hl			;4cb1
	ld (ix+007h),l		;4cb2   ; por donde va la forma
	ld (ix+008h),h		;4cb5   ; lo alto
canal_pon:		; Sin tono, volumen cero
	ld a,(0cdeah)		;4cb8   ; que canal toca
	ld l,a			;4cbb
	ld h,000h		;4cbc   ; el numero, en 16 bits
	ld de,0cdf3h		;4cbe   ; PSG 8: el primer volumen
	add hl,de			;4cc1   ; la entrada que toca
	pop de			;4cc2
	ld a,d			;4cc3
	or e			;4cc4
	jr z,canal_mezcla		;4cc5
	ld a,(ix+00ch)		;4cc7   ; volumen
canal_mezcla:		; Abre tono o ruido
	ld (hl),a			;4cca
	ld b,(ix+00dh)		;4ccb   ; tono y ruido
	ld a,(0cdeah)		;4cce   ; que canal toca
	call abre_canal		;4cd1   ; Abre o cierra tono
	ret			;4cd4
orden_musica:		; Salta a la orden F0h-FFh
	and 00fh		;4cd5
	ld b,(hl)			;4cd7
	push hl			;4cd8
	add a,a			;4cd9   ; dos bytes por entrada
	ld l,a			;4cda
	ld h,000h		;4cdb   ; el numero, en 16 bits
	ld de,04ce7h		;4cdd   ; Las 16 ordenes de la musica
	add hl,de			;4ce0   ; la entrada que toca
	ld e,(hl)			;4ce1
	inc hl			;4ce2
	ld d,(hl)			;4ce3
	pop hl			;4ce4
	push de			;4ce5   ; la direccion, a la pila, y `ret` salta a ella
	ret			;4ce6

; ----------------------------------------------------------------------
; DATOS t_ordenes_musica: Las 16 ordenes de la musica
;   0x4ce7..0x4d07  (32 bytes)
DATA_t_ordenes_musica:
	defb 007h,04dh,00bh,04dh,016h,04dh,01bh,04dh,01fh,04dh,01fh,04dh,01fh,04dh,01fh,04dh	; 4ce7  .M.M.M.M.M.M.M.M
	defb 01fh,04dh,020h,04dh,033h,04dh,040h,04dh,04bh,04dh,051h,04dh,071h,04dh,082h,04dh	; 4cf7  .M M3M@MKMQMqM.M

; ======================================================================
; CODIGO 0x4d07..0x4e5b  (340 bytes)
; ======================================================================


m_instrumento:		; F0 n: forma del volumen
	ld (ix+006h),b		;4d07   ; instrumento
	ret			;4d0a
m_volumen:		; F1 n: volumen del canal
	ld a,b			;4d0b
	and 00fh		;4d0c
	ld b,a			;4d0e
	ld a,00fh		;4d0f
	sub b			;4d11
	ld (ix+005h),a		;4d12   ; lo que baja el volumen
	ret			;4d15
m_ruido:		; F2 n: tono del ruido
	ld a,b			;4d16
	ld (0cde8h),a		;4d17   ; RUIDO de la musica
	ret			;4d1a
m_mezcla:		; F3 n: tono (bit 0) y ruido (bit 1)
	ld (ix+00dh),b		;4d1b   ; tono y ruido
	ret			;4d1e
m_nada:		; F4 a F8: no hacen nada
	ret			;4d1f
m_llama:		; F9 dir: toca un trozo y vuelve
	ld e,(hl)			;4d20
	inc hl			;4d21
	ld d,(hl)			;4d22
	dec hl			;4d23
	ld (ix+00fh),l		;4d24   ; a donde vuelve
	ld (ix+010h),h		;4d27   ; lo alto
	dec de			;4d2a
	dec de			;4d2b
	ld (ix+001h),e		;4d2c   ; por donde va
	ld (ix+002h),d		;4d2f   ; por donde va, lo alto
	ret			;4d32
m_vuelve:		; FA: vuelve
	ld a,(ix+00fh)		;4d33   ; a donde vuelve
	ld (ix+001h),a		;4d36   ; por donde va
	ld a,(ix+010h)		;4d39   ; lo alto
	ld (ix+002h),a		;4d3c   ; por donde va, lo alto
	ret			;4d3f
m_salida:		; FB n dir: a la vuelta n del bucle, salta. Ninguna partitura la usa
	ld a,(ix+00eh)		;4d40   ; vueltas del bucle
	cp b			;4d43   ; llega?
	jr nz,m_no_salta		;4d44
	call m_repite_otra		;4d46   ; Una vuelta mas
	jr m_vueltas_cero		;4d49
m_sigue_en:		; FC dir: sigue en otro sitio, y pone las vueltas a cero
	ld (ix+00eh),000h		;4d4b   ; vueltas del bucle
	jr m_salta		;4d4f
m_repite:		; FD n dir: repite n veces. Ninguna partitura la usa
	ld a,(ix+00eh)		;4d51   ; vueltas del bucle
	cp b			;4d54   ; llega?
	jr z,m_no_salta		;4d55
m_repite_otra:		; Una vuelta mas
	inc hl			;4d57
	inc (ix+00eh)		;4d58   ; vueltas del bucle
m_salta:		; La direccion que viene detras
	ld e,(hl)			;4d5b
	inc hl			;4d5c
	ld d,(hl)			;4d5d
	dec de			;4d5e
	dec de			;4d5f
	ld (ix+001h),e		;4d60   ; por donde va
	ld (ix+002h),d		;4d63   ; por donde va, lo alto
	ret			;4d66
m_no_salta:		; Se salta la direccion
	inc hl			;4d67
	inc hl			;4d68
	ld (ix+001h),l		;4d69   ; por donde va
	ld (ix+002h),h		;4d6c   ; por donde va, lo alto
	jr m_vueltas_cero		;4d6f
m_desde_el_principio:		; FE: vuelve a empezar
	ld a,(ix+003h)		;4d71   ; el principio
	ld (ix+001h),a		;4d74   ; por donde va
	ld a,(ix+004h)		;4d77   ; el principio, lo alto
	ld (ix+002h),a		;4d7a   ; por donde va, lo alto
m_vueltas_cero:		; Sin vueltas dadas
	ld (ix+00eh),000h		;4d7d   ; vueltas del bucle
	ret			;4d81
m_acaba:		; FF: el canal se calla
	xor a			;4d82
	ld (ix+000h),a		;4d83   ; en marcha
	ret			;4d86
toca_ruido:		; Un cuadro del ruido, que tapa lo que toque la musica en ese canal
	ld l,(ix+014h)		;4d87   ; el efecto
	ld h,(ix+015h)		;4d8a   ; el efecto, lo alto
	ld a,h			;4d8d
	or l			;4d8e   ; dos ceros: no hay ruido
	ret z			;4d8f
	inc hl			;4d90
	ld a,(hl)			;4d91
	dec hl			;4d92
	cp 0ffh		;4d93   ; FFh en el segundo byte: se acabo
	jr nz,ruido_nota		;4d95
	xor a			;4d97
	ld (ix+014h),a		;4d98   ; el efecto
	ld (ix+015h),a		;4d9b   ; el efecto, lo alto
	ret			;4d9e
ruido_nota:		; F0, F1 y F2 son ordenes; lo demas, el periodo del tono
	cp 0f0h		;4d9f
	jr z,ruido_grano		;4da1
	cp 0f1h		;4da3
	jr z,ruido_mezcla		;4da5
	cp 0f2h		;4da7
	jr z,ruido_volumen		;4da9
	push hl			;4dab
	push hl			;4dac
	ld a,(0cdeah)		;4dad   ; que canal toca
	add a,a			;4db0   ; dos bytes por entrada
	ld l,a			;4db1
	ld h,000h		;4db2   ; el numero, en 16 bits
	ld de,0cdebh		;4db4   ; PSG: la copia de los once registros
	add hl,de			;4db7   ; la entrada que toca
	ex de,hl			;4db8
	pop hl			;4db9
	ld a,(hl)			;4dba
	ld (de),a			;4dbb
	inc hl			;4dbc
	inc de			;4dbd
	ld a,(hl)			;4dbe
	ld (de),a			;4dbf
	ld a,(0ce21h)		;4dc0   ; el ruido blanco de los efectos
	ld (0cdf1h),a		;4dc3   ; PSG 6: el ruido
	ld a,(0cdeah)		;4dc6   ; que canal toca
	ld b,(ix+017h)		;4dc9   ; tono y ruido del efecto
	call abre_canal		;4dcc   ; Abre o cierra tono
	ld a,(0cdeah)		;4dcf   ; que canal toca
	ld l,a			;4dd2
	ld h,000h		;4dd3   ; el numero, en 16 bits
	ld de,0cdf3h		;4dd5   ; PSG 8: el primer volumen
	add hl,de			;4dd8   ; la entrada que toca
	ex de,hl			;4dd9
	ld a,(ix+016h)		;4dda   ; volumen del efecto
	ld (de),a			;4ddd
	pop hl			;4dde
	inc hl			;4ddf
	inc hl			;4de0
	ld (ix+014h),l		;4de1   ; el efecto
	ld (ix+015h),h		;4de4   ; el efecto, lo alto
	ret			;4de7
ruido_grano:		; F0 n: tono del ruido blanco
	ld a,(hl)			;4de8
	ld (0ce21h),a		;4de9   ; el ruido blanco de los efectos
	jr ruido_sigue		;4dec
ruido_mezcla:		; F1 n: tono o ruido
	ld a,(hl)			;4dee
	ld (ix+017h),a		;4def   ; tono y ruido del efecto
	jr ruido_sigue		;4df2
ruido_volumen:		; F2 n: volumen
	ld a,(hl)			;4df4
	ld (ix+016h),a		;4df5   ; volumen del efecto
ruido_sigue:		; Otra orden en el mismo cuadro
	inc hl			;4df8
	inc hl			;4df9
	ld (ix+014h),l		;4dfa   ; el efecto
	ld (ix+015h),h		;4dfd   ; el efecto, lo alto
	jr toca_ruido		;4e00
abre_canal:		; Abre o cierra tono y ruido de un canal en el mezclador
	ld hl,0cdf2h		;4e02   ; PSG 7: el mezclador
	ld c,(hl)			;4e05
	cp 001h		;4e06
	jr z,abre_b		;4e08
	cp 002h		;4e0a
	jr z,abre_c		;4e0c
	ld a,b			;4e0e
	bit 0,a		;4e0f
	jr z,abre_a_tono		;4e11
	res 0,c		;4e13
	jr abre_a_ruido		;4e15
abre_a_tono:		; Cierra el tono del canal A
	set 0,c		;4e17
abre_a_ruido:		; Y el ruido
	bit 1,a		;4e19
	jr z,cierra_a_ruido		;4e1b
	res 3,c		;4e1d
	jr abre_guarda		;4e1f
cierra_a_ruido:		; Cerrado
	set 3,c		;4e21
	jr abre_guarda		;4e23
abre_b:		; Canal B
	ld a,b			;4e25
	bit 0,a		;4e26
	jr z,cierra_b_tono		;4e28
	res 1,c		;4e2a
	jr abre_b_ruido		;4e2c
cierra_b_tono:		; Cerrado
	set 1,c		;4e2e
abre_b_ruido:		; Y el ruido
	bit 1,a		;4e30
	jr z,cierra_b_ruido		;4e32
	res 4,c		;4e34
	jr abre_guarda		;4e36
cierra_b_ruido:		; Cerrado
	set 4,c		;4e38
	jr abre_guarda		;4e3a
abre_c:		; Canal C
	ld a,b			;4e3c
	bit 0,a		;4e3d
	jr z,cierra_c_tono		;4e3f
	res 2,c		;4e41
	jr abre_c_ruido		;4e43
cierra_c_tono:		; Cerrado
	set 2,c		;4e45
abre_c_ruido:		; Y el ruido
	bit 1,a		;4e47
	jr z,cierra_c_ruido		;4e49
	res 5,c		;4e4b
	jr abre_guarda		;4e4d
cierra_c_ruido:		; Cerrado
	set 5,c		;4e4f
abre_guarda:		; Lo apunta
	ld (hl),c			;4e51
	ret			;4e52
pon_psg:		; Registro A del PSG = E
	push af			;4e53
	out (0a0h),a		;4e54   ; PSG: que registro
	ld a,e			;4e56
	out (0a1h),a		;4e57   ; PSG: el valor
	pop af			;4e59
	ret			;4e5a

; ----------------------------------------------------------------------
; DATOS t_notas: El periodo de las doce notas de la octava mas baja
;   0x4e5b..0x4e73  (24 bytes)
DATA_t_notas:
	defb 05dh,00dh,09ch,00ch,0e7h,00bh,03ch,00bh,09bh,00ah,002h,00ah,073h,009h,0ebh,008h	; 4e5b  ].....<.....s...
	defb 06bh,008h,0f2h,007h,080h,007h,014h,007h	; 4e6b  k.......

; ----------------------------------------------------------------------
; DATOS t_formas: Las nueve formas de volumen
;   0x4e73..0x4e85  (18 bytes)
DATA_t_formas:
	defb 085h,04eh,0ebh,04eh,029h,04fh,04eh,04fh,055h,04fh,067h,04fh,072h,04fh,07dh,04fh	; 4e73  .N.N)ONOUOgOrO}O
	defb 097h,04fh	; 4e83

; ----------------------------------------------------------------------
; DATOS formas: El volumen cuadro a cuadro, hasta un FFh
;   0x4e85..0x4fb2  (301 bytes)
DATA_formas:
	defb 00ah,00ch,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00eh,00eh,00eh,00eh,00dh	; 4e85  ................
	defb 00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00ch,00ch,00ch,00ch,00ch,00bh,00bh	; 4e95  ................
	defb 00bh,00ah,00ah,00ah,00ah,00ah,00ah,00ah,009h,009h,009h,009h,009h,008h,008h,008h	; 4ea5  ................
	defb 008h,008h,007h,007h,007h,007h,007h,006h,006h,006h,006h,006h,005h,005h,005h,005h	; 4eb5  ................
	defb 005h,005h,005h,005h,005h,005h,004h,004h,004h,004h,004h,003h,003h,003h,003h,003h	; 4ec5  ................
	defb 002h,002h,002h,002h,002h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; 4ed5  ................
	defb 001h,001h,001h,001h,000h,0ffh,00ah,00ch,00fh,00fh,00fh,00fh,00eh,00eh,00dh,00dh	; 4ee5  ................
	defb 00ch,00ch,00ch,00ch,00ch,00bh,00bh,00bh,00bh,00bh,00bh,00ah,00ah,00ah,00ah,008h	; 4ef5  ................
	defb 008h,008h,008h,008h,007h,007h,007h,007h,007h,005h,005h,005h,005h,005h,004h,004h	; 4f05  ................
	defb 004h,004h,004h,003h,003h,003h,003h,003h,001h,001h,001h,001h,001h,001h,001h,001h	; 4f15  ................
	defb 001h,001h,000h,0ffh,00ah,00fh,00fh,00fh,00fh,00dh,00dh,00dh,00ch,00ch,00bh,00ah	; 4f25  ................
	defb 00ah,00ah,00ah,008h,008h,008h,008h,008h,006h,006h,006h,006h,006h,004h,004h,004h	; 4f35  ................
	defb 004h,004h,003h,003h,003h,003h,003h,000h,0ffh,00fh,00fh,00eh,00dh,00ch,000h,0ffh	; 4f45  ................
	defb 00fh,00fh,00eh,00dh,00ch,00bh,00ah,009h,008h,007h,006h,005h,004h,003h,002h,001h	; 4f55  ................
	defb 000h,0ffh,00fh,001h,00fh,00fh,008h,005h,003h,003h,001h,000h,0ffh,00fh,001h,00fh	; 4f65  ................
	defb 00fh,00dh,00ch,007h,006h,001h,000h,0ffh,005h,00ah,00fh,00fh,00fh,00fh,00fh,00eh	; 4f75  ................
	defb 00eh,00eh,00eh,00eh,00eh,00dh,00dh,00dh,00dh,00dh,00dh,00ch,00ch,00ch,00ch,00ch	; 4f85  ................
	defb 00ch,0ffh,00ah,00fh,00fh,00eh,00eh,00dh,00dh,00ch,00ah,008h,006h,006h,006h,006h	; 4f95  ................
	defb 006h,004h,004h,004h,004h,004h,003h,003h,003h,003h,003h,000h,0ffh	; 4fa5  .............

; ======================================================================
; CODIGO 0x4fb2..0x518d  (475 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Las dos tareas: el bucle principal y el interprete de guiones se turnan =====
; ----------------------------------------------------------------------
cede:		; Deja el sitio a la otra tarea: guarda los registros en su pila y cambia a la de la otra
	push af			;4fb2
	push bc			;4fb3
	push de			;4fb4
	push hl			;4fb5
	push ix		;4fb6
	push iy		;4fb8
	ld hl,(0cb95h)		;4fba   ; PILA_OTRA: la pila de la tarea que espera
	ld (0cb95h),sp		;4fbd   ; las pilas se cambian
	ld sp,hl			;4fc1
	ret			;4fc2
turno_fase:		; Un turno de una fase: el guion y todo lo que corre a la vez (textos, menus, figuras, retrato)
	call turno_guion		;4fc3   ; Le cede el turno al guion
	call pinta_pantalla		;4fc6   ; Si hay una pedida, la monta aparte
	call texto		;4fc9   ; Turno de los textos
	call menu		;4fcc   ; Turno de los menus
	call funde		;4fcf   ; Apaga un color cada dos cuadros
	call remolino		;4fd2   ; Cambia de figura cada 15 cuadros
	call retrato_boca		;4fd5   ; El retrato mueve la boca mientras habla
	call ventana_numeros		;4fd8   ; F1
	ld ix,0cb47h		;4fdb   ; FIGURA_1: 1 pedida, FFh puesta
	call figura		;4fdf   ; la figura 1
	ld ix,0cb58h		;4fe2   ; FIGURA_2
	call figura		;4fe6   ; la figura 2
	call mar_abierto		;4fe9   ; Las olas
	call desliza		;4fec   ; Corre las figuras ocho puntos cada segundo, cuatro veces
	call barca_cruza		;4fef   ; La barca de Midori
	call remolino_solo		;4ff2   ; El remolino da vueltas
	ld a,(0ce22h)		;4ff5   ; ENCIENDE: cuadros que faltan
	or a			;4ff8   ; es cero?
	ret z			;4ff9
	dec a			;4ffa   ; uno menos
	ld (0ce22h),a		;4ffb   ; ENCIENDE: cuadros que faltan
	ret nz			;4ffe
	call enciende		;4fff   ; la pantalla se enciende cinco cuadros despues de pedirla
	ret			;5002
turno_guion:		; Le cede el turno al guion; la primera vez, lo pone en marcha
	ld a,(0c807h)		;5003   ; EN_MARCHA: la etapa ya ha empezado
	and a			;5006
	jr z,empieza_guion		;5007
	ld hl,(0cb95h)		;5009   ; PILA_OTRA: la pila de la tarea que espera
	ld (0cb95h),sp		;500c   ; PILA_OTRA: la pila de la tarea que espera
	ld sp,hl			;5010
	pop iy		;5011
	pop ix		;5013
	pop hl			;5015
	pop de			;5016
	pop bc			;5017
	pop af			;5018
	ret			;5019
empieza_guion:		; Prepara su pila y el principio de la fase
	ld a,001h		;501a   ; 1, para EN_MARCHA
	ld (0c807h),a		;501c   ; EN_MARCHA: la etapa ya ha empezado
	ld hl,0cc89h		;501f   ; la pila de la tarea del guion
	ld (0cb95h),sp		;5022   ; PILA_OTRA: la pila de la tarea que espera
	ld sp,hl			;5026
	ld de,00100h		;5027
	call lee_guion		;502a   ; El byte DE del guion
	ld (0cb98h),a		;502d   ; el primer byte del guion es el numero de la fase
	ld ix,0cca8h		;5030   ; la pila del guion
	ld iy,0cca8h		;5034   ; la pila del guion
	ld a,(0c80ah)		;5038   ; CONTINUAR: se ha elegido la partida guardada
	or a			;503b   ; es cero?
	jp nz,partida_continuada		;503c
	call borra_variables		;503f   ; Las 99 variables de la fase,
	ld a,(0c80bh)		;5042   ; PERDIDA: se viene de perder la batalla final
	or a			;5045   ; es cero?
	jp nz,vuelve_de_la_batalla		;5046
	push iy		;5049
	push ix		;504b
	push de			;504d
	call pantalla_nueva		;504e   ; Borra
	pop de			;5051
	pop ix		;5052
	pop iy		;5054
lista_de_escenas:		; Recorre la lista de la fase
	call escenas		;5056   ; La lista
fase_acabada:		; Al volver de la lista: la etapa siguiente
	call apaga		;5059   ; BIOS DISSCR
	call esconde_sprites		;505c   ; Los 32 sprites, fuera de la pantalla
	call cede		;505f   ; Deja el sitio a la otra tarea
	ld hl,0c805h		;5062   ; ETAPA
	inc (hl)			;5065
	xor a			;5066
	inc hl			;5067
	ld (hl),a			;5068
	inc hl			;5069
	ld (hl),a			;506a
	inc hl			;506b
	ld (hl),a			;506c
fase_acabada_espera:		; Y espera a que el bucle principal la cargue
	call cede		;506d   ; Deja el sitio a la otra tarea
	jp fase_acabada_espera		;5070
vuelve_de_la_batalla:		; Se ha perdido la batalla final: la voz del cielo, y otra vez la fase 7 desde el tercer guion
	push iy		;5073
	push ix		;5075
	push de			;5077
	call pantalla_vacia		;5078   ; Borra, con la paleta del retrato
	pop de			;507b
	pop ix		;507c
	pop iy		;507e
	xor a			;5080   ; PERDIDA, a cero
	ld (0c80bh),a		;5081   ; PERDIDA: se viene de perder la batalla final
	ld (0ce27h),a		;5084   ; RETRATO: esta a la vista
	ld de,0ad00h		;5087
	call o_llama		;508a   ; Orden 05 dir
	ld ix,0cca8h		;508d   ; la pila del guion
	ld iy,0cca8h		;5091   ; la pila del guion
	ld de,00105h		;5095
	jp lista_de_escenas		;5098
partida_continuada:		; Entra en el guion guardado
	xor a			;509b   ; ACABA, a cero
	ld (0ccb6h),a		;509c   ; ACABA: hay que dejar el guion
	push iy		;509f
	push ix		;50a1
	push de			;50a3
	call pantalla_nueva		;50a4   ; Borra
	pop de			;50a7
	pop ix		;50a8
	pop iy		;50aa
	xor a			;50ac   ; CONTINUAR, a cero
	ld (0c80ah),a		;50ad   ; CONTINUAR: se ha elegido la partida guardada
	ld de,(0cb9ah)		;50b0   ; LISTA: por donde va la lista de la fase
	call lee_palabra		;50b4   ; Dos bytes del guion, en HL
	ex de,hl			;50b7
	call lee_guion		;50b8   ; El byte DE del guion
	ex de,hl			;50bb
	cp 050h		;50bc   ; 50h o 4Fh en la primera orden: ese guion ya no se repite
	jr z,partida_continuada_sigue		;50be
	cp 04fh		;50c0
	jr z,partida_continuada_sigue		;50c2
	ld de,(0cb9ah)		;50c4   ; LISTA: por donde va la lista de la fase
partida_continuada_sigue:		; Antes, el camino desde Ura-Koya
	push de			;50c8
	ld de,00105h		;50c9
	call lee_palabra		;50cc   ; Dos bytes del guion, en HL
	push de			;50cf
	ex de,hl			;50d0
	call interpreta		;50d1   ; Corre el guion HL
	pop de			;50d4
	call lee_palabra		;50d5   ; Dos bytes del guion, en HL
	pop de			;50d8
	call corre_guion		;50d9   ; Corre un guion
	jp fase_acabada		;50dc
borra_variables:		; Las 99 variables de la fase, y las figuras
	ld hl,0cba6h		;50df   ; SITIO: la variable 0A, la casilla del mapa
	ld b,063h		;50e2
	xor a			;50e4
borra_variables_una:		; Una mas
	ld (hl),a			;50e5
	inc hl			;50e6
	djnz borra_variables_una		;50e7   ; hasta acabar
	ld (0cb99h),a		;50e9   ; ESCENA
	ld (0cb47h),a		;50ec   ; FIGURA_1: 1 pedida, FFh puesta
	ld (0cb58h),a		;50ef   ; FIGURA_2
	ld (0ccc2h),a		;50f2   ; MAR_ABIERTO
	ld (0ccb7h),a		;50f5   ; MUSICA de fondo
	ld (0ccc0h),a		;50f8   ; la ultima pantalla
	ld a,0ffh		;50fb   ; FFh: no hay figura
	ld (0cb59h),a		;50fd   ; que figura es la segunda
	ld (0cb48h),a		;5100   ; que figura es
	ret			;5103
escenas:		; La lista: numeros de escena y direcciones de guion, y el 00FFh acaba
	xor a			;5104   ; ACABA, a cero
	ld (0ccb6h),a		;5105   ; ACABA: hay que dejar el guion
escenas_siguiente:		; Lo siguiente de la lista
	ld (0cb9ah),de		;5108   ; LISTA: por donde va la lista de la fase
	call lee_palabra		;510c   ; Dos bytes del guion, en HL
	ld a,h			;510f   ; menos de 256: es un numero de escena
	and a			;5110
	jr nz,corre_guion		;5111
	ld a,l			;5113
	ld (0cb99h),a		;5114   ; ESCENA
	inc a			;5117   ; FFh: se acabo la fase
	ret z			;5118
	jr escenas_siguiente		;5119
corre_guion:		; Corre un guion; si vuelve porque ha muerto, se pasa por Ura-Koya y se sigue donde se estaba
	push de			;511b
	ex de,hl			;511c
	call interpreta		;511d   ; Corre el guion HL
	pop de			;5120
	ld a,(0ccb6h)		;5121   ; ACABA: hay que dejar el guion
	or a			;5124   ; es cero?
	jr z,escenas_siguiente		;5125
	xor a			;5127   ; ACABA, a cero
	ld (0ccb6h),a		;5128   ; ACABA: hay que dejar el guion
	ld ix,0cca8h		;512b   ; la pila del guion
	ld iy,0cca8h		;512f   ; la pila del guion
	ld a,(0cb98h)		;5133   ; FASE
	cp 007h		;5136   ; en la fase 7 es otra cosa
	jp z,muere_en_la_fase_7		;5138
	ld de,(0cb9ah)		;513b   ; LISTA: por donde va la lista de la fase
	call lee_palabra		;513f   ; Dos bytes del guion, en HL
	ex de,hl			;5142
	call lee_guion		;5143   ; El byte DE del guion
	ex de,hl			;5146
	cp 050h		;5147
	jr z,corre_guion_ura_koya		;5149
	cp 04fh		;514b
	jr z,corre_guion_ura_koya		;514d
	ld de,(0cb9ah)		;514f   ; LISTA: por donde va la lista de la fase
corre_guion_ura_koya:		; El tercer guion de la lista: Ura-Koya y el viaje
	push de			;5153
	ld de,00107h		;5154
	call lee_palabra		;5157   ; Dos bytes del guion, en HL
	pop de			;515a
	jr corre_guion		;515b
muere_en_la_fase_7:		; Vida 80, ki 50, y la lista desde el segundo guion
	ld a,050h		;515d   ; 80, para VIDA
	ld (0cb9ch),a		;515f   ; VIDA: la variable 00, la primera del guion
	ld a,032h		;5162   ; 50, para KI
	ld (0cb9fh),a		;5164   ; KI: la variable 03
	call borra_variables		;5167   ; Las 99 variables de la fase,
	ld de,00105h		;516a
	jp escenas		;516d

; ----------------------------------------------------------------------
; ===== El interprete de guiones: 93 ordenes de un byte. El guion va en DE, y su pila en IX e IY =====
; ----------------------------------------------------------------------
interpreta:		; Corre el guion HL... hasta su orden 02
	call abre_marco		;5170   ; Apunta en la pila del guion el marco anterior
orden_siguiente:		; Lee el numero de la orden y salta a su rutina
	call lee_guion		;5173   ; El byte DE del guion
	add a,a			;5176   ; dos bytes por entrada
	ld c,a			;5177
	ld b,000h		;5178   ; el numero, en 16 bits
	ld hl,0518dh		;517a   ; Las 93 rutinas de las ordenes
	add hl,bc			;517d   ; la entrada que toca
	ld a,(hl)			;517e
	inc hl			;517f   ; por la tabla
	ld h,(hl)			;5180
	ld l,a			;5181
	call salta_a_hl		;5182   ; Para que la orden vuelva aqui con un `ret`
	ld a,(0ccb6h)		;5185   ; ACABA: hay que dejar el guion
	or a			;5188   ; si la escena ha acabado de golpe, se sale
	jr z,orden_siguiente		;5189
	ret			;518b
salta_a_hl:		; Para que la orden vuelva aqui con un `ret`
	jp (hl)			;518c   ; a la rutina de la tabla

; ----------------------------------------------------------------------
; DATOS t_ordenes: Las 93 rutinas de las ordenes
;   0x518d..0x5247  (186 bytes)
DATA_t_ordenes:
	defb 0b9h,054h,0cah,054h,0e9h,059h,0efh,059h,005h,05ah,014h,05ah,029h,05ah,02dh,05ah	; 518d  .T.T.Y.Y.Z.Z)Z-Z
	defb 01eh,05ah,0a7h,053h,0c2h,059h,0cbh,059h,0a8h,059h,0b7h,059h,036h,05ah,048h,059h	; 519d  .Z.S.Y.Y.Y.Y6ZHY
	defb 04fh,059h,062h,058h,06fh,058h,056h,059h,028h,059h,031h,059h,0dfh,058h,0edh,058h	; 51ad  OYbXoXVY(Y1Y.X.X
	defb 015h,059h,08ch,059h,087h,059h,079h,059h,0d5h,059h,0dfh,059h,0bbh,058h,075h,058h	; 51bd  .Y.Y.YyY.Y.Y.XuX
	defb 03ah,059h,043h,059h,08bh,058h,055h,058h,0a2h,053h,028h,054h,038h,054h,02ch,05ah	; 51cd  :YCY.XUX.S(T8T,Z
	defb 05ch,054h,006h,055h,00dh,055h,0ach,057h,0b0h,057h,0b4h,057h,0b8h,057h,0bch,057h	; 51dd  \T.U.U.W.W.W.W.W
	defb 085h,058h,034h,053h,039h,053h,0f9h,052h,04fh,054h,057h,054h,070h,054h,0feh,053h	; 51ed  .X4S9S.ROTWTpT.S
	defb 00bh,054h,01ah,054h,023h,054h,0e4h,057h,0edh,057h,0e8h,052h,09ah,059h,0f2h,052h	; 51fd  .T.T#T.W.W.R.Y.R
	defb 0ebh,056h,0cfh,056h,0f6h,059h,068h,056h,014h,055h,0aah,056h,031h,058h,02bh,058h	; 520d  .V.V.YhV.U.V1X+X
	defb 000h,058h,009h,058h,002h,058h,08eh,052h,073h,059h,061h,059h,06ah,059h,070h,059h	; 521d  .X.X.X.RsYaYjYpY
	defb 06fh,059h,001h,058h,033h,058h,03ah,058h,032h,058h,047h,058h,0d3h,058h,0ffh,057h	; 522d  oY.X3X:X2XGX.X.W
	defb 0f8h,053h,0d2h,057h,083h,052h,047h,052h,069h,052h	; 523d  .S.W.RGRiR

; ======================================================================
; CODIGO 0x5247..0x52a4  (93 bytes)
; ======================================================================


o_fundido:		; Orden 5B: aclara los colores 2 a 10 uno a uno
	push iy		;5247
	push ix		;5249
	push de			;524b
	ld d,002h		;524c   ; que color
o_fundido_color:		; El siguiente
	ld a,077h		;524e   ; rojo y azul 119
	ld e,007h		;5250   ; verde
	push de			;5252
	call pon_color		;5253   ; El color D
	pop de			;5256
	ld b,005h		;5257   ; cuadros
	call espera_b		;5259   ; Cede el turno B veces
	inc d			;525c
	ld a,d			;525d
	cp 00bh		;525e
	jp nz,o_fundido_color		;5260
	pop de			;5263
	pop ix		;5264
	pop iy		;5266
	ret			;5268
o_color:		; Orden 5C color, rojo y azul, verde
	call lee_guion		;5269   ; El byte DE del guion
	ld h,a			;526c
	call lee_guion		;526d   ; El byte DE del guion
	ld l,a			;5270
	call lee_guion		;5271   ; El byte DE del guion
	push iy		;5274
	push ix		;5276
	push de			;5278
	ex de,hl			;5279
	call pon_color		;527a   ; El color D
	pop de			;527d
	pop ix		;527e
	pop iy		;5280
	ret			;5282
o_funde_a_negro:		; Orden 5A: los colores se apagan uno a uno, y espera a que acabe
	xor a			;5283   ; la ultima pantalla, a cero
	ld (0ccc0h),a		;5284   ; la ultima pantalla
	ld hl,0ccb1h		;5287   ; la peticion
	call pide_y_espera		;528a   ; Enciende la peticion HL
	ret			;528d
o_graba:		; Orden 4B: graba; si no se puede, dice que se quite la proteccion del disco
	call graba		;528e   ; Graba la partida en SVDATA
	or a			;5291   ; que ha dicho?
	ret z			;5292
	ld hl,052a4h		;5293   ; la peticion: El aviso
	ld (0cb0ah),hl		;5296   ; TEXTO: por donde va; en las pantallas, el numero
	xor a			;5299   ; TEXTO_ESTADO, a cero
	ld (0caf2h),a		;529a   ; TEXTO_ESTADO
	ld hl,0cb70h		;529d   ; la peticion
	call pide_y_espera		;52a0   ; Enciende la peticion HL
	ret			;52a3

; ----------------------------------------------------------------------
; DATOS t_no_graba: El aviso
;   0x52a4..0x52e8  (68 bytes)
DATA_t_no_graba:
	defb 0a2h,0bah,0c9h,0bch,0deh,0aeh,0b3h,0c0h,0b2h,0c3h,0deh,0cah,00dh,020h,0b7h,0b5h	; 52a4  ............. ..
	defb 0b8h,0c3h,0deh,0b7h,0ddh,065h,00dh,00ah,0a2h,040h,0cch,0dfh,0dbh,0c3h,0b8h,0c4h	; 52b4  .....e...@......
	defb 040h,0a6h,0cah,0bdh,0deh,0bch,0c3h,00dh,020h,0d3h,0b3h,0b2h,0c1h,0c4h,0deh,040h	; 52c4  @....... ......@
	defb 0b6h,0ddh,0b7h,0deh,0c3h,0ddh,040h,0a6h,00dh,020h,0c4h,0c5h,0b4h,0d9h,0b6h,0deh	; 52d4  ......@.. ......
	defb 0d6h,0b2h,00dh,000h	; 52e4

; ======================================================================
; CODIGO 0x52e8..0x55b0  (712 bytes)
; ======================================================================


o_espera:		; Orden 3D n: espera n cuadros
	call lee_guion		;52e8   ; El byte DE del guion
	ld b,a			;52eb
espera_b:		; Cede el turno B veces
	call cede		;52ec   ; Deja el sitio a la otra tarea
	djnz espera_b		;52ef   ; hasta acabar
	ret			;52f1
o_salta_dos:		; Orden 3F: se salta dos bytes. No la usa ningun guion
	call lee_guion		;52f2   ; El byte DE del guion
	call lee_guion		;52f5   ; El byte DE del guion
	ret			;52f8
o_direccion:		; Orden 33: espera una direccion del mando (0-3) o el segundo boton (4)
	ld a,(0c801h)		;52f9   ; PULSADOS: lo que se acaba de apretar
	cp 020h		;52fc   ; vale 32?
	jr nz,o_direccion_arriba		;52fe
	ld a,004h		;5300   ; 4, para ACUMULADOR del guion
	ld (0ccabh),a		;5302   ; ACUMULADOR del guion
	ret			;5305
o_direccion_arriba:		; Arriba: 0
	cp 001h		;5306
	jr nz,o_direccion_abajo		;5308
	ld a,000h		;530a   ; 0, para ACUMULADOR del guion
	ld (0ccabh),a		;530c   ; ACUMULADOR del guion
	ret			;530f
o_direccion_abajo:		; Abajo: 1
	cp 002h		;5310
	jr nz,o_direccion_izquierda		;5312
	ld a,001h		;5314   ; 1, para ACUMULADOR del guion
	ld (0ccabh),a		;5316   ; ACUMULADOR del guion
	ret			;5319
o_direccion_izquierda:		; Izquierda: 2
	cp 004h		;531a
	jr nz,o_direccion_derecha		;531c
	ld a,002h		;531e   ; 2, para ACUMULADOR del guion
	ld (0ccabh),a		;5320   ; ACUMULADOR del guion
	ret			;5323
o_direccion_derecha:		; Derecha: 3
	cp 008h		;5324
	jr nz,o_direccion_nada		;5326
	ld a,003h		;5328   ; 3, para ACUMULADOR del guion
	ld (0ccabh),a		;532a   ; ACUMULADOR del guion
	ret			;532d
o_direccion_nada:		; Todavia nada
	call cede		;532e   ; Deja el sitio a la otra tarea
	jp o_direccion		;5331
o_suena:		; Orden 31 n: musica o ruido n
	call lee_guion		;5334   ; El byte DE del guion
	jr suena		;5337
o_suena_a:		; Orden 32: el del acumulador. No la usa ningun guion
	ld a,(0ccabh)		;5339   ; ACUMULADOR del guion
	jr suena		;533c
suena:		; 0 es silencio; FFh, la ultima musica; hasta 10, musicas; hasta 22h, ruidos; FEh, cortar
	and a			;533e
	jr nz,suena_vuelve		;533f
	ld a,024h		;5341
	jr suena_ya		;5343
suena_vuelve:		; FFh: la que sonaba antes
	cp 0ffh		;5345
	jr nz,suena_apunta		;5347
	ld a,(0ccb7h)		;5349   ; MUSICA de fondo
	jr suena_ya		;534c
suena_apunta:		; Las musicas de fondo se apuntan para poder volver
	cp 00bh		;534e
	jr nc,suena_ya		;5350
	cp 003h		;5352
	jr z,suena_ya		;5354
	cp 00ah		;5356
	jr z,suena_ya		;5358
	ld hl,0ccb7h		;535a   ; MUSICA de fondo
	cp (hl)			;535d
	ret z			;535e
	ld (hl),a			;535f
suena_ya:		; Lo toca
	push iy		;5360
	push ix		;5362
	push de			;5364
	call suena_reparte		;5365   ; Segun el numero
	pop de			;5368
	pop ix		;5369
	pop iy		;536b
	ret			;536d
suena_reparte:		; Segun el numero
	cp 023h		;536e
	jr c,suena_ruido		;5370
	jp z,suena_23		;5372
	cp 025h		;5375
	jp z,suena_25		;5377
	cp 0feh		;537a
	jp z,suena_corta		;537c
	call calla		;537f   ; Calla los tres canales del PSG
	ret			;5382
suena_corta:		; FEh: borra la musica
	call borra_musica		;5383   ; Calla
	ret			;5386
suena_25:		; El ruido 26
	ld a,01ah		;5387   ; el ruido 26
	call ruido		;5389   ; Suelta el ruido A
	ret			;538c
suena_23:		; El ruido 25
	ld a,019h		;538d   ; el ruido 25
	call ruido		;538f   ; Suelta el ruido A
	ret			;5392
suena_ruido:		; Los ruidos empiezan en el 11
	cp 00bh		;5393
	jr c,suena_musica		;5395
	sub 00bh		;5397
	call ruido		;5399   ; Suelta el ruido A
	ret			;539c
suena_musica:		; Las musicas, en el 1
	dec a			;539d
	call musica		;539e   ; Empieza la musica A
	ret			;53a1
o_pantalla_a:		; Orden 24: la pantalla del acumulador
	ld a,(0ccabh)		;53a2   ; ACUMULADOR del guion
	jr pantalla		;53a5
o_pantalla:		; Orden 09 nn: cambia de pantalla
	call lee_palabra		;53a7   ; Dos bytes del guion, en HL
	ld a,l			;53aa
pantalla:		; Quita las figuras y pide la pantalla
	cp 0ffh		;53ab
	jp z,pantalla_apaga		;53ad
	push af			;53b0
	push iy		;53b1
	push ix		;53b3
	push de			;53b5
	call esconde_sprites		;53b6   ; Los 32 sprites, fuera de la pantalla
	pop de			;53b9
	pop ix		;53ba
	pop iy		;53bc
	xor a			;53be   ; BRILLO, a cero
	ld (0ccafh),a		;53bf   ; BRILLO: la figura que parpadea sola
	ld (0ccc2h),a		;53c2   ; MAR_ABIERTO
	ld (0ccb4h),a		;53c5   ; OLEAJE
	ld (0cccah),a		;53c8   ; REMOLINO: que dibujo
	ld a,0ffh		;53cb   ; 255, para que figura es
	ld (0cb48h),a		;53cd   ; que figura es
	ld (0cb59h),a		;53d0   ; que figura es la segunda
	pop af			;53d3
pide_pantalla:		; La pide y espera a que este pintada
	call apaga_ya		;53d4   ; Apaga sin encender despues
	ld (0cb0ah),a		;53d7   ; TEXTO: por donde va; en las pantallas, el numero
	ld hl,0cb71h		;53da   ; la peticion
	call pide_y_espera		;53dd   ; Enciende la peticion HL
	call enciende_luego		;53e0   ; Que se encienda dentro de cinco cuadros
	ret			;53e3
pantalla_apaga:		; FFh: solo la apaga
	call apaga_ya		;53e4   ; Apaga sin encender despues
	ret			;53e7
apaga_ya:		; Apaga sin encender despues
	push af			;53e8
	call apaga		;53e9   ; BIOS DISSCR
	xor a			;53ec   ; ENCIENDE, a cero
	ld (0ce22h),a		;53ed   ; ENCIENDE: cuadros que faltan
	pop af			;53f0
	ret			;53f1
enciende_luego:		; Que se encienda dentro de cinco cuadros
	ld a,005h		;53f2   ; 5, para ENCIENDE
	ld (0ce22h),a		;53f4   ; ENCIENDE: cuadros que faltan
	ret			;53f7
o_parpadeo_si:		; Orden 58: que la figura parpadee sola
	ld a,001h		;53f8   ; 1, para BRILLO
	ld (0ccafh),a		;53fa   ; BRILLO: la figura que parpadea sola
	ret			;53fd
o_figura_quieta:		; Orden 37: la figura mueve la boca con el texto
	xor a			;53fe   ; BRILLO, a cero
	ld (0ccafh),a		;53ff   ; BRILLO: la figura que parpadea sola
	ld a,0ffh		;5402   ; 255, para SE_MUEVE
	ld (0ccc1h),a		;5404   ; SE_MUEVE: lo que habla mueve la boca
	ld (0cb53h),a		;5407   ; que mueva la boca
	ret			;540a
o_figura_calla:		; Orden 38: deja de moverla
	xor a			;540b   ; que mueva la boca, a cero
	ld (0cb53h),a		;540c   ; que mueva la boca
	ld a,(0ccafh)		;540f   ; BRILLO: la figura que parpadea sola
	or a			;5412   ; es cero?
	ret z			;5413
	ld a,0ffh		;5414   ; 255, para BRILLO
	ld (0ccafh),a		;5416   ; BRILLO: la figura que parpadea sola
	ret			;5419
o_figura_2_habla:		; Orden 39: lo mismo con la segunda. No la usa ningun guion como orden suelta
	ld a,0ffh		;541a   ; 255, para SE_MUEVE
	ld (0ccc1h),a		;541c   ; SE_MUEVE: lo que habla mueve la boca
	ld (0cb64h),a		;541f   ; que mueva la boca la segunda
	ret			;5422
o_figura_2_calla:		; Orden 3A
	xor a			;5423   ; que mueva la boca la segunda, a cero
	ld (0cb64h),a		;5424   ; que mueva la boca la segunda
	ret			;5427
o_figura:		; Orden 25 n: pone una figura encima de la pantalla
	call lee_guion		;5428   ; El byte DE del guion
	cp 0fdh		;542b
	jr z,o_figura_barca		;542d
	cp 0fch		;542f
	jr z,o_figura_remolino		;5431
o_figura_pon:		; La apunta
	ld (0cb48h),a		;5433   ; que figura es
	jr repinta		;5436
o_figura_a:		; Orden 26: la del acumulador
	ld a,(0ccabh)		;5438   ; ACUMULADOR del guion
	jr o_figura_pon		;543b
o_figura_barca:		; Figura FDh: la barca que cruza
	ld hl,0ccc7h		;543d   ; la peticion
	call pide_y_espera		;5440   ; Enciende la peticion HL
	ret			;5443
o_figura_remolino:		; Figura FCh: el remolino del mar
	ld a,001h		;5444   ; 1, para REMOLINO
	ld (0cccah),a		;5446   ; REMOLINO: que dibujo
	ld a,01ah		;5449   ; 26, para la primera de sus figuras
	ld (0cccch),a		;544b   ; la primera de sus figuras
	ret			;544e
o_figura_2:		; Orden 34 n: una segunda figura
	call lee_guion		;544f   ; El byte DE del guion
	ld (0cb59h),a		;5452   ; que figura es la segunda
	jr repinta		;5455
o_figura_2_a:		; Orden 35: la del acumulador. No la usa ningun guion
	ld a,(0ccabh)		;5457   ; ACUMULADOR del guion
	jr o_figura_pon		;545a
o_quita_figuras:		; Orden 28: las quita y vuelve a pintar la pantalla
	push iy		;545c
	push ix		;545e
	push de			;5460
	call esconde_sprites		;5461   ; Los 32 sprites, fuera de la pantalla
	pop de			;5464
	pop ix		;5465
	pop iy		;5467
	ld a,0ffh		;5469   ; 255, para que figura es
	ld (0cb48h),a		;546b   ; que figura es
	jr repinta		;546e
o_quita_figura_2:		; Orden 36: quita la segunda
	ld a,0ffh		;5470   ; la pantalla 255
	ld (0cb59h),a		;5472   ; que figura es la segunda
repinta:		; La pantalla otra vez, con las figuras que queden
	ld a,0ffh		;5475   ; la pantalla 255
	call pide_pantalla		;5477   ; La pide
	ld a,(0cb48h)		;547a   ; que figura es
	cp 0ffh		;547d   ; vale 255?
	jr z,repinta_figura_2		;547f
	cp 0fbh		;5481
	jr nz,repinta_figura		;5483
	ld a,001h		;5485   ; 1, para REMOLINO
	ld (0cccah),a		;5487   ; REMOLINO: que dibujo
	ld a,020h		;548a   ; 32, para la primera de sus figuras
	ld (0cccch),a		;548c   ; la primera de sus figuras
	jr repinta_figura_2		;548f
repinta_figura:		; Pone la primera
	ld a,001h		;5491   ; 1, para FIGURA_1
	ld (0cb47h),a		;5493   ; FIGURA_1: 1 pedida, FFh puesta
	call cede		;5496   ; Deja el sitio a la otra tarea
repinta_figura_2:		; Y la segunda
	ld a,(0cb59h)		;5499   ; que figura es la segunda
	inc a			;549c
	ret z			;549d
	ld a,001h		;549e   ; 1, para FIGURA_2
	ld (0cb58h),a		;54a0   ; FIGURA_2
	call cede		;54a3   ; Deja el sitio a la otra tarea
	ret			;54a6
esconde_sprites:		; Los 32 sprites, fuera de la pantalla (Y = E0h)
	ld iy,0c810h		;54a7   ; SPRITES: la copia de los 32
	ld b,020h		;54ab
	ld de,00004h		;54ad
esconde_sprites_uno:		; Uno mas
	ld (iy+000h),0e0h		;54b0   ; Y
	add iy,de		;54b4
	djnz esconde_sprites_uno		;54b6   ; hasta acabar
	ret			;54b8
o_texto:		; Orden 00 dir: escribe un texto y espera a que acabe
	call lee_palabra		;54b9   ; Dos bytes del guion, en HL
	ld (0cb0ah),hl		;54bc   ; TEXTO: por donde va; en las pantallas, el numero
	xor a			;54bf   ; TEXTO_ESTADO, a cero
	ld (0caf2h),a		;54c0   ; TEXTO_ESTADO
	ld hl,0cb70h		;54c3   ; la peticion
	call pide_y_espera		;54c6   ; Enciende la peticion HL
	ret			;54c9
o_menu:		; Orden 01 dir y una direccion por renglon: abre un menu y sigue donde diga el que se elija
	call lee_palabra		;54ca   ; Dos bytes del guion, en HL
	ld (0cb0ah),hl		;54cd   ; TEXTO: por donde va; en las pantallas, el numero
	ld a,002h		;54d0   ; 2, para MENU_ESTADO
	ld (0c80ch),a		;54d2   ; MENU_ESTADO: 0 escribir, 1 elegir, 2 borrar
	ld hl,0cb6fh		;54d5   ; la peticion
	call pide_y_espera		;54d8   ; Enciende la peticion HL
	ld a,(0cae7h)		;54db   ; ELECCION: el renglon, con el bit 7 si es el segundo boton
	and a			;54de   ; bit 7: se ha apretado el segundo boton
	jp p,o_menu_elegido		;54df
	push ix		;54e2
	pop hl			;54e4
	push iy		;54e5
	pop bc			;54e7
	and a			;54e8
	sbc hl,bc		;54e9
	jp z,o_repite		;54eb   ; sin menu al que volver, empieza el guion
	jp o_vuelve		;54ee
o_menu_elegido:		; Deja en la pila este menu, para volver a el
	ld h,d			;54f1
	ld l,e			;54f2
	dec hl			;54f3
	dec hl			;54f4
	dec hl			;54f5
	ld (ix+000h),h		;54f6
	dec ix		;54f9
	ld (ix+000h),l		;54fb
	dec ix		;54fe
	ld a,(0cae7h)		;5500   ; ELECCION: el renglon, con el bit 7 si es el segundo boton
	jp salto_por_tabla		;5503
o_sitio:		; Orden 29: apunta el acumulador en SITIO, que no lee nadie
	ld a,(0ccabh)		;5506   ; ACUMULADOR del guion
	ld (0ccaah),a		;5509   ; SITIO del enemigo: nadie lo lee
	ret			;550c
o_nombre:		; Orden 2A: el nombre del enemigo que se escribira
	ld a,(0ccabh)		;550d   ; ACUMULADOR del guion
	ld (0cca9h),a		;5510   ; NOMBRE del enemigo
	ret			;5513
o_mapa_mar:		; Orden 44: el mapa del mar, con la posicion parpadeando
	push iy		;5514
	push ix		;5516
	push de			;5518
	call esconde_sprites		;5519   ; Los 32 sprites, fuera de la pantalla
	ld a,(0ccb4h)		;551c   ; la pantalla
	push af			;551f
	xor a			;5520   ; OLEAJE, a cero
	ld (0ccb4h),a		;5521   ; OLEAJE
	call pide_pantalla		;5524   ; La pide
	call mapa_mar_pinta		;5527   ; Las casillas
	call repinta		;552a   ; La pantalla otra vez, con las figuras que queden
	pop af			;552d
	ld (0ccb4h),a		;552e   ; OLEAJE
	pop de			;5531
	pop ix		;5532
	pop iy		;5534
	ret			;5536
mapa_mar_pinta:		; Las casillas y la posicion
	ld a,001h		;5537
	call pinta_mapa_n		;5539   ; Pinta las casillas de un piso
	ld a,(0cba6h)		;553c   ; SITIO: la variable 0A, la casilla del mapa
	ld b,a			;553f
	ld a,018h		;5540   ; 24 menos la casilla: el mapa del mar se guarda al reves
	sub b			;5542
	ld c,a			;5543
	ld b,000h		;5544   ; el numero, en 16 bits
	ld hl,055eah		;5546   ; El segundo
	add hl,bc			;5549   ; la entrada que toca
	ld a,(hl)			;554a
	call sitio_mapa		;554b   ; De casilla del mapa
	call parpadea_posicion		;554e   ; La pinta
	ret			;5551
parpadea_posicion:		; La pinta y la borra hasta que se apriete un boton
	push hl			;5552
	call pinta_marca		;5553   ; Un cuadro de 16 x 16
	call espera_boton_30		;5556   ; Medio segundo, o un boton
	pop hl			;5559
	ret nz			;555a
	push hl			;555b
	call borra_marca		;555c   ; Y lo borra
	call espera_boton_30		;555f   ; Medio segundo, o un boton
	pop hl			;5562
	jr z,parpadea_posicion		;5563
	ret			;5565
espera_boton_30:		; Medio segundo, o un boton
	ld b,01eh		;5566
espera_boton_30_uno:		; Un cuadro mas
	call cede		;5568   ; Deja el sitio a la otra tarea
	ld a,(0c801h)		;556b   ; PULSADOS: lo que se acaba de apretar
	and 030h		;556e   ; cualquiera de los dos botones
	ret nz			;5570
	djnz espera_boton_30_uno		;5571   ; hasta acabar
	xor a			;5573
	ret			;5574
sitio_mapa:		; De casilla del mapa (7 por fila) a direccion de la pantalla
	ld hl,00010h		;5575
	ld b,000h		;5578   ; el numero, en 16 bits
sitio_mapa_fila:		; Divide entre siete
	inc b			;557a
	sub 007h		;557b
	jr nc,sitio_mapa_fila		;557d
	add a,007h		;557f
	ld de,00800h		;5581
sitio_mapa_baja:		; 16 lineas por fila
	add hl,de			;5584
	djnz sitio_mapa_baja		;5585   ; hasta acabar
	or a			;5587
	jr z,sitio_mapa_ya		;5588
	ld b,a			;558a
	ld de,00008h		;558b
sitio_mapa_columna:		; 16 puntos por columna
	add hl,de			;558e
	djnz sitio_mapa_columna		;558f   ; hasta acabar
sitio_mapa_ya:		; Hecho
	ret			;5591
pinta_mapa_n:		; Pinta las casillas de un piso
	call cede		;5592   ; Deja el sitio a la otra tarea
	add a,a			;5595
	add a,0b0h		;5596
	ld l,a			;5598
	ld a,055h		;5599
	adc a,000h		;559b
	ld h,a			;559d
	ld a,(hl)			;559e
	inc hl			;559f
	ld h,(hl)			;55a0
	ld l,a			;55a1
pinta_mapa_casilla:		; Una mas, hasta un numero negativo
	ld a,(hl)			;55a2
	inc hl			;55a3
	or a			;55a4
	ret m			;55a5
	push hl			;55a6
	call sitio_mapa		;55a7   ; De casilla del mapa
	call pinta_marca		;55aa   ; Un cuadro de 16 x 16
	pop hl			;55ad
	jr pinta_mapa_casilla		;55ae

; ----------------------------------------------------------------------
; DATOS t_pisos: Las casillas que tiene cada piso de la piramide
;   0x55b0..0x55b8  (8 bytes)
DATA_t_pisos:
	defb 0b8h,055h,0eah,055h,004h,056h,00eh,056h	; 55b0  .U.U.V.V

; ----------------------------------------------------------------------
; DATOS piso_1: El primero: las 49
;   0x55b8..0x55ea  (50 bytes)
DATA_piso_1:
	defb 000h,001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,00fh	; 55b8  ................
	defb 010h,011h,012h,013h,014h,015h,016h,017h,018h,019h,01ah,01bh,01ch,01dh,01eh,01fh	; 55c8  ................
	defb 020h,021h,022h,023h,024h,025h,026h,027h,028h,029h,02ah,02bh,02ch,02dh,02eh,02fh	; 55d8   !"#$%&'()*+,-./
	defb 030h,0ffh	; 55e8

; ----------------------------------------------------------------------
; DATOS piso_2: El segundo: 25
;   0x55ea..0x5604  (26 bytes)
DATA_piso_2:
	defb 008h,009h,00ah,00bh,00ch,00fh,010h,011h,012h,013h,016h,017h,018h,019h,01ah,01dh	; 55ea  ................
	defb 01eh,01fh,020h,021h,024h,025h,026h,027h,028h,0ffh	; 55fa  .. !$%&'(.

; ----------------------------------------------------------------------
; DATOS piso_3: El tercero: 9
;   0x5604..0x560e  (10 bytes)
DATA_piso_3:
	defb 010h,011h,012h,017h,018h,019h,01eh,01fh,020h,0ffh	; 5604  ........ .

; ----------------------------------------------------------------------
; DATOS piso_4: El cuarto: una
;   0x560e..0x5610  (2 bytes)
DATA_piso_4:
	defb 018h,0ffh	; 560e

; ======================================================================
; CODIGO 0x5610..0x578c  (380 bytes)
; ======================================================================


pinta_marca:		; Un cuadro de 16 x 16
	ld a,00bh		;5610   ; la casilla 11
	ld (0c890h),a		;5612   ; TANDA: de que 256 casillas
	push hl			;5615
	ld a,0ech		;5616   ; la casilla 236
	push hl			;5618
	call pinta_casilla		;5619   ; Copia la casilla A a la direccion HL de la pantalla
	pop hl			;561c
	ld de,00004h		;561d
	add hl,de			;5620
	ld a,0edh		;5621   ; la casilla 237
	call pinta_casilla		;5623   ; Copia la casilla A a la direccion HL de la pantalla
	pop hl			;5626
	ld de,00400h		;5627   ; MPDATn.COM: la tabla de las figuras
	add hl,de			;562a   ; la entrada que toca
	ld a,0eeh		;562b   ; la casilla 238
	push hl			;562d
	call pinta_casilla		;562e   ; Copia la casilla A a la direccion HL de la pantalla
	pop hl			;5631
	ld de,00004h		;5632
	add hl,de			;5635
	ld a,0efh		;5636   ; la casilla 239
	call pinta_casilla		;5638   ; Copia la casilla A a la direccion HL de la pantalla
	ret			;563b
borra_marca:		; Y lo borra
	ld a,00bh		;563c   ; la casilla 11
	ld (0c890h),a		;563e   ; TANDA: de que 256 casillas
	push hl			;5641
	ld a,020h		;5642   ; la casilla 32
	push hl			;5644
	call pinta_casilla		;5645   ; Copia la casilla A a la direccion HL de la pantalla
	pop hl			;5648
	ld de,00004h		;5649
	add hl,de			;564c
	ld a,020h		;564d   ; la casilla 32
	call pinta_casilla		;564f   ; Copia la casilla A a la direccion HL de la pantalla
	pop hl			;5652
	ld de,00400h		;5653   ; MPDATn.COM: la tabla de las figuras
	add hl,de			;5656   ; la entrada que toca
	ld a,020h		;5657   ; la casilla 32
	push hl			;5659
	call pinta_casilla		;565a   ; Copia la casilla A a la direccion HL de la pantalla
	pop hl			;565d
	ld de,00004h		;565e
	add hl,de			;5661
	ld a,020h		;5662   ; la casilla 32
	call pinta_casilla		;5664   ; Copia la casilla A a la direccion HL de la pantalla
	ret			;5667
o_mapa_visto:		; Orden 43: el mapa del piso, solo lo que se ha pisado
	push iy		;5668
	push ix		;566a
	push de			;566c
	call esconde_sprites		;566d   ; Los 32 sprites, fuera de la pantalla
	ld a,000h		;5670   ; la pantalla
	call pide_pantalla		;5672   ; La pide
	call cede		;5675   ; Deja el sitio a la otra tarea
	call bit_del_piso		;5678   ; Un bit por piso
	ld b,a			;567b
	ld hl,0cbd8h		;567c   ; VISITADO: un byte por casilla, un bit por piso
	ld c,000h		;567f
mapa_visto_casilla:		; Una mas
	ld a,(hl)			;5681
	and b			;5682
	jr z,mapa_visto_siguiente		;5683
	ld a,c			;5685
	push bc			;5686
	push hl			;5687
	call sitio_mapa		;5688   ; De casilla del mapa
	call pinta_marca		;568b   ; Un cuadro de 16 x 16
	pop hl			;568e
	pop bc			;568f
mapa_visto_siguiente:		; Hasta 49
	inc hl			;5690
	inc c			;5691
	ld a,c			;5692
	cp 031h		;5693
	jp nz,mapa_visto_casilla		;5695
	ld a,(0cba6h)		;5698   ; SITIO: la variable 0A, la casilla del mapa
	call sitio_mapa		;569b   ; De casilla del mapa
	call parpadea_posicion		;569e   ; La pinta
	call repinta		;56a1   ; La pantalla otra vez, con las figuras que queden
	pop de			;56a4
	pop ix		;56a5
	pop iy		;56a7
	ret			;56a9
o_mapa_entero:		; Orden 45: el mapa del piso entero (el mandala)
	push iy		;56aa
	push ix		;56ac
	push de			;56ae
	call esconde_sprites		;56af   ; Los 32 sprites, fuera de la pantalla
	ld a,000h		;56b2   ; la pantalla
	call pide_pantalla		;56b4   ; La pide
	ld a,(0cba7h)		;56b7   ; PISO: la variable 0B
	call pinta_mapa_n		;56ba   ; Pinta las casillas de un piso
	ld a,(0cba6h)		;56bd   ; SITIO: la variable 0A, la casilla del mapa
	call sitio_mapa		;56c0   ; De casilla del mapa
	call parpadea_posicion		;56c3   ; La pinta
	call repinta		;56c6   ; La pantalla otra vez, con las figuras que queden
	pop de			;56c9
	pop ix		;56ca
	pop iy		;56cc
	ret			;56ce
o_marca_mapa:		; Orden 41: apunta que se ha pisado esta casilla en este piso
	ld a,(0cba6h)		;56cf   ; SITIO: la variable 0A, la casilla del mapa
	ld hl,0cbd8h		;56d2   ; VISITADO: un byte por casilla, un bit por piso
	ld b,000h		;56d5   ; el numero, en 16 bits
	ld c,a			;56d7
	add hl,bc			;56d8
	call bit_del_piso		;56d9   ; Un bit por piso
	or (hl)			;56dc
	ld (hl),a			;56dd
	ret			;56de
bit_del_piso:		; Un bit por piso
	ld a,(0cba7h)		;56df   ; PISO: la variable 0B
	inc a			;56e2
	ld b,a			;56e3
	xor a			;56e4
	scf			;56e5
bit_del_piso_rueda:		; Hasta el suyo
	rl a		;56e6
	djnz bit_del_piso_rueda		;56e8   ; hasta acabar
	ret			;56ea
o_senyala:		; Orden 40: un puntero por la pantalla; al apretar, deja en el acumulador que casilla se ha senyalado (9 por fila, de la 1 a la 63)
	push iy		;56eb
	push ix		;56ed
	push de			;56ef
	ld hl,06a46h		;56f0   ; de donde: Los dibujos del puntero
	ld bc,00040h		;56f3   ; cuantos bytes 64
	ld de,07000h		;56f6   ; a donde
	call a_vram		;56f9   ; BC bytes de HL a la VRAM en DE, en la mitad baja
	ld ix,0c810h		;56fc   ; el puntero, abajo del todo de los sprites
	ld (ix+000h),017h		;5700   ; Y del puntero
	ld (ix+001h),018h		;5704   ; X del puntero
	ld (ix+002h),004h		;5708   ; dibujo
	ld (ix+003h),001h		;570c   ; color
	push ix		;5710
	pop iy		;5712
	xor a			;5714
	call colores_sprite		;5715   ; Los 16 colores de linea del sprite A, segun el dibujo que lleva
	call mueve_puntero		;5718   ; Un punto por cuadro, hasta que se aprieta
	ld a,(ix+000h)		;571b   ; nueve por la fila, mas la columna
	and 0f0h		;571e
	sub 010h		;5720
	rrc a		;5722
	ld b,a			;5724
	rrc a		;5725
	rrc a		;5727
	rrc a		;5729
	add a,b			;572b
	ld b,a			;572c
	ld a,(ix+001h)		;572d   ; X del puntero
	and 0f0h		;5730
	rrc a		;5732
	rrc a		;5734
	rrc a		;5736
	rrc a		;5738
	add a,b			;573a
	ld (0ccabh),a		;573b   ; ACUMULADOR del guion
	ld (ix+000h),0f0h		;573e   ; fuera de la pantalla
	pop de			;5742
	pop ix		;5743
	pop iy		;5745
	ret			;5747
mueve_puntero:		; Un punto por cuadro, hasta que se aprieta
	call cede		;5748   ; Deja el sitio a la otra tarea
	ld a,(0c801h)		;574b   ; PULSADOS: lo que se acaba de apretar
	bit 4,a		;574e   ; el primer boton
	ret nz			;5750
	ld a,(0c800h)		;5751   ; BOTONES: lo que hay apretado
	and 00fh		;5754   ; las cuatro direcciones
	sla a		;5756
	ld l,a			;5758
	ld h,000h		;5759   ; el numero, en 16 bits
	ld de,0578ch		;575b   ; por la tabla de las direcciones
	add hl,de			;575e   ; la entrada que toca
	ld a,(ix+000h)		;575f   ; Y del puntero
	add a,(hl)			;5762
	cp 00fh		;5763
	jr nc,mueve_puntero_y		;5765
	ld a,07fh		;5767
	jr mueve_puntero_x		;5769
mueve_puntero_y:		; Da la vuelta entre 15 y 127
	cp 07fh		;576b
	jr c,mueve_puntero_x		;576d
	ld a,00fh		;576f
mueve_puntero_x:		; Y entre 15 y 159
	ld (ix+000h),a		;5771   ; Y del puntero
	inc hl			;5774
	ld a,(ix+001h)		;5775   ; X del puntero
	add a,(hl)			;5778
	cp 00fh		;5779
	jr nc,mueve_puntero_x_limite		;577b
	ld a,09fh		;577d
	jr mueve_puntero_sigue		;577f
mueve_puntero_x_limite:		; Da la vuelta
	cp 09fh		;5781
	jr c,mueve_puntero_sigue		;5783
	ld a,00fh		;5785
mueve_puntero_sigue:		; Otra vez
	ld (ix+001h),a		;5787   ; X del puntero
	jr mueve_puntero		;578a

; ----------------------------------------------------------------------
; DATOS t_puntero: Cuanto se mueve con cada combinacion de flechas
;   0x578c..0x57ac  (32 bytes)
DATA_t_puntero:
	defb 000h,000h,0ffh,000h,001h,000h,000h,000h,000h,0ffh,0ffh,0ffh,001h,0ffh,000h,0ffh	; 578c  ................
	defb 000h,001h,0ffh,001h,001h,001h,000h,001h,000h,000h,0ffh,000h,001h,000h,000h,000h	; 579c  ................

; ======================================================================
; CODIGO 0x57ac..0x58b2  (262 bytes)
; ======================================================================


o_cara_0:		; Orden 2B: el retrato de siempre
	ld a,000h		;57ac
	jr pon_cara		;57ae
o_cara_1:		; Orden 2C: concentrado
	ld a,001h		;57b0
	jr pon_cara		;57b2
o_cara_2:		; Orden 2D: gritando
	ld a,002h		;57b4
	jr pon_cara		;57b6
o_cara_3:		; Orden 2E: preocupado
	ld a,003h		;57b8
	jr pon_cara		;57ba
o_cara_4:		; Orden 2F: con la boca abierta
	ld a,004h		;57bc
pon_cara:		; La pinta si no es la que hay
	ld hl,0ccach		;57be   ; CARA del retrato
	cp (hl)			;57c1
	ret z			;57c2
	ld (hl),a			;57c3
	push iy		;57c4
	push ix		;57c6
	push de			;57c8
	call pinta_cara		;57c9   ; Los ojos, las cejas
	pop de			;57cc
	pop ix		;57cd
	pop iy		;57cf
	ret			;57d1
o_cara_golpe:		; Orden 59: la del golpe, un segundo, y vuelve
	ld a,(0ccach)		;57d2   ; la cara
	push af			;57d5
	ld a,005h		;57d6   ; la cara
	call pon_cara		;57d8   ; La pinta si no es la que hay
	ld b,03ch		;57db   ; cuadros 60
	call espera_b		;57dd   ; Cede el turno B veces
	pop af			;57e0
	jp pon_cara		;57e1
o_habla:		; Orden 3B: el retrato mueve la boca con el texto
	ld a,001h		;57e4   ; 1, para HABLA
	ld (0cb2fh),a		;57e6   ; HABLA: el retrato mueve la boca
	ld (0ccc1h),a		;57e9   ; SE_MUEVE: lo que habla mueve la boca
	ret			;57ec
o_calla:		; Orden 3C: deja de moverla
	xor a			;57ed   ; HABLA, a cero
	ld (0cb2fh),a		;57ee   ; HABLA: el retrato mueve la boca
	push iy		;57f1
	push ix		;57f3
	push de			;57f5
	call pinta_cara		;57f6   ; Los ojos, las cejas
	pop de			;57f9
	pop ix		;57fa
	pop iy		;57fc
	ret			;57fe
o_nada_57:		; No hace nada
	ret			;57ff
o_nada_48:		; No hace nada. No la usa ningun guion
	ret			;5800
o_nada_51:		; No hace nada
	ret			;5801
o_desliza:		; Orden 4A: las figuras se corren a los lados, y espera
	ld hl,0ccc4h		;5802   ; la peticion
	call pide_y_espera		;5805   ; Enciende la peticion HL
	ret			;5808
o_relampago:		; Orden 49: ocho parpadeos del borde
	ld b,008h		;5809
o_relampago_uno:		; Uno mas
	ld a,044h		;580b   ; 44h: ajuste de la pantalla, corrida
	ld (0ccadh),a		;580d   ; el ajuste de la pantalla
	ld a,001h		;5810   ; 1, para hay que ponerlo
	ld (0ccaeh),a		;5812   ; hay que ponerlo
	ld a,001h		;5815
	call cede		;5817   ; Deja el sitio a la otra tarea
	xor a			;581a   ; el ajuste de la pantalla, a cero
	ld (0ccadh),a		;581b   ; el ajuste de la pantalla
	ld a,001h		;581e   ; 1, para hay que ponerlo
	ld (0ccaeh),a		;5820   ; hay que ponerlo
	ld a,001h		;5823
	call cede		;5825   ; Deja el sitio a la otra tarea
	djnz o_relampago_uno		;5828   ; hasta acabar
	ret			;582a
o_remolino:		; Orden 47: el remolino se mueve solo
	ld a,001h		;582b   ; 1, para OLEAJE
	ld (0ccb4h),a		;582d   ; OLEAJE
	ret			;5830
o_nada_46:		; No hace nada. No la usa ningun guion
	ret			;5831
o_nada_54:		; No hace nada
	ret			;5832
o_destello:		; Orden 52: seis destellos, el conjuro de Indra
	ld hl,0ccceh		;5833   ; la peticion
	call pide_y_espera		;5836   ; Enciende la peticion HL
	ret			;5839
o_destello_largo:		; Orden 53: veintitres, el de Fudo
	ld hl,0ccceh		;583a   ; DESTELLO: 1 blanco, 2 rojo
	ld (hl),002h		;583d
o_destello_espera:		; Hasta que acabe
	call cede		;583f   ; Deja el sitio a la otra tarea
	ld a,(hl)			;5842
	or a			;5843   ; es cero?
	jr nz,o_destello_espera		;5844
	ret			;5846
o_marco:		; Orden 55: vuelve a pintar el retrato y su paleta
	push iy		;5847
	push ix		;5849
	push de			;584b
	call pinta_retrato		;584c   ; Ocho filas de ocho casillas, abajo a la derecha
	pop de			;584f
	pop ix		;5850
	pop iy		;5852
	ret			;5854
o_suma_o_resta:		; Orden 23 v: mas o menos la variable, a cara o cruz
	call lee_variable_b		;5855   ; Lo mismo, en B
	ld a,(0cb97h)		;5858   ; DADO: de 0 a 99, cambia en cada cuadro
	and 001h		;585b
	jr z,resta_b		;585d
	ld a,b			;585f
	jr suma_b		;5860
o_mas_variable:		; Orden 11 v
	call lee_variable		;5862   ; El siguiente byte es una variable
suma_b:		; Sin pasar de 255
	ld hl,0ccabh		;5865   ; ACUMULADOR del guion
	add a,(hl)			;5868
	jr nc,suma_b_guarda		;5869
	ld a,0ffh		;586b
suma_b_guarda:		; Lo guarda
	ld (hl),a			;586d
	ret			;586e
o_mas:		; Orden 12 n
	call lee_guion		;586f   ; El byte DE del guion
	jp suma_b		;5872
o_menos_variable:		; Orden 1F v
	call lee_variable_b		;5875   ; Lo mismo, en B
resta_b:		; Sin bajar de 0
	ld a,(0ccabh)		;5878   ; ACUMULADOR del guion
	sub b			;587b
	ld (0ccabh),a		;587c   ; ACUMULADOR del guion
	ret nc			;587f
	xor a			;5880   ; ACUMULADOR del guion, a cero
	ld (0ccabh),a		;5881   ; ACUMULADOR del guion
	ret			;5884
o_menos:		; Orden 30 n
	call lee_guion		;5885   ; El byte DE del guion
	ld b,a			;5888
	jr resta_b		;5889
o_varia:		; Orden 22: de 0 a 8 octavos del acumulador, al azar
	ld c,0ffh		;588b
	ld hl,l58b1h		;588d
	ld a,(0cb97h)		;5890   ; DADO: de 0 a 99, cambia en cada cuadro
o_varia_busca:		; Cuantos octavos salen
	inc c			;5893
	inc hl			;5894
	cp (hl)			;5895
	jr z,o_varia_ya		;5896
	jr nc,o_varia_busca		;5898
o_varia_ya:		; Lo multiplica y divide entre ocho
	ld a,(0ccabh)		;589a   ; ACUMULADOR del guion
	ld l,c			;589d
	call multiplica		;589e   ; A x L
	srl h		;58a1
	rr l		;58a3
	srl h		;58a5
	rr l		;58a7
	srl h		;58a9
	rr l		;58ab
	ld a,l			;58ad
	ld (0ccabh),a		;58ae   ; ACUMULADOR del guion
L_58B1:
	ret			;58b1

; ----------------------------------------------------------------------
; DATOS t_octavos: Hasta que numero del dado sale cada octavo: 0 octavos el 36
;   %, 8 el 1 %
;   0x58b2..0x58bb  (9 bytes)
DATA_t_octavos:
	defb 024h,033h,040h,04bh,054h,05bh,060h,063h,064h	; 58b2  $3@KT[`cd

; ======================================================================
; CODIGO 0x58bb..0x5be8  (813 bytes)
; ======================================================================


o_suerte:		; Orden 1E: el acumulador es un tanto por ciento; deja 1 si sale y 0 si no
	ld c,001h		;58bb
	ld a,(0ccabh)		;58bd   ; ACUMULADOR del guion
	cp 064h		;58c0   ; vale 100?
	jr z,o_suerte_ya		;58c2
	and a			;58c4
	jr z,guarda_acumulador		;58c5
	ld hl,0cb97h		;58c7   ; DADO: de 0 a 99, cambia en cada cuadro
	cp (hl)			;58ca
	jr nc,o_suerte_ya		;58cb
o_suerte_no:		; No ha salido
	dec c			;58cd
o_suerte_ya:		; Deja el resultado
	ld a,c			;58ce
guarda_acumulador:		; En ACUMULADOR
	ld (0ccabh),a		;58cf   ; ACUMULADOR del guion
	ret			;58d2
o_azar:		; Orden 56: un numero al azar menor que el acumulador
	ld a,(0cb97h)		;58d3   ; DADO: de 0 a 99, cambia en cada cuadro
	ld hl,0ccabh		;58d6   ; ACUMULADOR del guion
o_azar_resta:		; Resta hasta que no llega
	sbc a,(hl)			;58d9
	jr nc,o_azar_resta		;58da
	add a,(hl)			;58dc
	ld (hl),a			;58dd
	ret			;58de
o_por_variable:		; Orden 16 v. No la usa ningun guion
	call lee_variable		;58df   ; El siguiente byte es una variable
por_a:		; Multiplica, sin pasar de 255
	ld hl,0ccabh		;58e2   ; ACUMULADOR del guion
	ld l,(hl)			;58e5
	call multiplica		;58e6   ; A x L
	ld (0ccabh),a		;58e9   ; ACUMULADOR del guion
	ret			;58ec
o_por:		; Orden 17 n
	call lee_guion		;58ed   ; El byte DE del guion
	jr por_a		;58f0
multiplica:		; A x L
	push de			;58f2
	push bc			;58f3
	ld d,000h		;58f4   ; el numero, en 16 bits
	ld e,a			;58f6
	ld h,d			;58f7
	call multiplica_16		;58f8   ; HL x DE, sumando
	ld a,l			;58fb
	pop bc			;58fc
	pop de			;58fd
	ret			;58fe
multiplica_16:		; HL x DE, sumando y doblando
	ld c,l			;58ff
	ld b,h			;5900
	ld hl,00000h		;5901
	ld a,00fh		;5904
multiplica_16_bit:		; Un bit mas
	sla e		;5906
	rl d		;5908
	jr nc,multiplica_16_dobla		;590a
	add hl,bc			;590c
multiplica_16_dobla:		; Dobla
	add hl,hl			;590d
	dec a			;590e
	jr nz,multiplica_16_bit		;590f
	or d			;5911
	ret p			;5912
	add hl,bc			;5913
	ret			;5914
o_tabla:		; Orden 18 dir: el byte de la tabla que dice el acumulador
	call lee_palabra		;5915   ; Dos bytes del guion, en HL
	ld a,(0ccabh)		;5918   ; ACUMULADOR del guion
	ld c,a			;591b
	ld b,000h		;591c   ; el numero, en 16 bits
	add hl,bc			;591e   ; la entrada que toca
	ex de,hl			;591f
	call lee_guion		;5920   ; El byte DE del guion
	ex de,hl			;5923
	ld (0ccabh),a		;5924   ; ACUMULADOR del guion
	ret			;5927
o_apila:		; Orden 14: guarda el acumulador en la pila del guion
	ld a,(0ccabh)		;5928   ; ACUMULADOR del guion
	ld (ix+000h),a		;592b   ; la pila del guion
	dec ix		;592e
	ret			;5930
o_desapila:		; Orden 15: lo recoge
	inc ix		;5931
	ld a,(ix+000h)		;5933   ; la pila del guion
	ld (0ccabh),a		;5936   ; ACUMULADOR del guion
	ret			;5939
o_y_variable:		; Orden 20 v. No la usa ningun guion
	call lee_variable		;593a   ; El siguiente byte es una variable
y_a:		; Los bits que tienen los dos
	ld hl,0ccabh		;593d   ; ACUMULADOR del guion
	and (hl)			;5940
	ld (hl),a			;5941
	ret			;5942
o_y:		; Orden 21 n
	call lee_guion		;5943   ; El byte DE del guion
	jr y_a		;5946
o_lee:		; Orden 0F v: el acumulador es la variable
	call lee_variable		;5948   ; El siguiente byte es una variable
	ld (0ccabh),a		;594b   ; ACUMULADOR del guion
	ret			;594e
o_numero:		; Orden 10 n: el acumulador es n
	call lee_guion		;594f   ; El byte DE del guion
	ld (0ccabh),a		;5952   ; ACUMULADOR del guion
	ret			;5955
o_guarda:		; Orden 13 v: la variable es el acumulador
	call lee_guion		;5956   ; El byte DE del guion
	call dir_variable		;5959   ; De numero de variable a direccion
	ld a,(0ccabh)		;595c   ; ACUMULADOR del guion
	ld (hl),a			;595f
	ret			;5960
o_mas_sin_tope:		; Orden 4D v: suma dando la vuelta
	call lee_variable		;5961   ; El siguiente byte es una variable
mas_sin_tope:		; Suma
	ld hl,0ccabh		;5964   ; ACUMULADOR del guion
	adc a,(hl)			;5967
	ld (hl),a			;5968
	ret			;5969
o_mas_sin_tope_n:		; Orden 4E n. No la usa ningun guion
	call lee_guion		;596a   ; El byte DE del guion
	jr mas_sin_tope		;596d
o_nada_50:		; No hace nada: al volver a entrar en un guion que empieza asi, se pasa al siguiente
	ret			;596f
o_llama_2:		; Orden 4F: como la 05
	jp o_llama		;5970
o_acaba:		; Orden 4C: corta el guion entero, porque Kujaku ha muerto
	ld a,0ffh		;5973   ; 255, para ACABA
	ld (0ccb6h),a		;5975   ; ACABA: hay que dejar el guion
	ret			;5978
o_segun_a:		; Orden 1B: sigue en la direccion que diga el acumulador
	ld a,(0ccabh)		;5979   ; ACUMULADOR del guion
salto_por_tabla:		; La entrada A de la tabla
	add a,a			;597c   ; dos bytes por entrada
	ld l,a			;597d
	ld h,000h		;597e   ; el numero, en 16 bits
	add hl,de			;5980   ; la entrada que toca
	ex de,hl			;5981
	call lee_palabra		;5982   ; Dos bytes del guion, en HL
	ex de,hl			;5985
	ret			;5986
o_salta:		; Orden 1A dir
	call lee_palabra		;5987   ; Dos bytes del guion, en HL
	ex de,hl			;598a
	ret			;598b
o_si_a_es:		; Orden 19 n dir
	call lee_guion		;598c   ; El byte DE del guion
	ld b,a			;598f
	call lee_palabra		;5990   ; Dos bytes del guion, en HL
	ld a,(0ccabh)		;5993   ; ACUMULADOR del guion
	cp b			;5996   ; llega?
	ret nz			;5997
	ex de,hl			;5998
	ret			;5999
o_si_fase_es:		; Orden 3E n dir
	call lee_guion		;599a   ; El byte DE del guion
	ld b,a			;599d
	call lee_palabra		;599e   ; Dos bytes del guion, en HL
	ld a,(0cb98h)		;59a1   ; FASE
	cp b			;59a4   ; llega?
	ret nz			;59a5
	ex de,hl			;59a6
	ret			;59a7
o_ve_y_vuelve:		; Orden 0C dir: deja en la pila por donde iba
	call lee_palabra		;59a8   ; Dos bytes del guion, en HL
	ld (ix+000h),d		;59ab   ; la pila del guion
	dec ix		;59ae
	ld (ix+000h),e		;59b0   ; la pila del guion
	dec ix		;59b3
	ex de,hl			;59b5
	ret			;59b6
o_vuelve:		; Orden 0D
	inc ix		;59b7
	ld e,(ix+000h)		;59b9   ; la pila del guion
	inc ix		;59bc
	ld d,(ix+000h)		;59be   ; la pila del guion
	ret			;59c1
o_pon_1:		; Orden 0A v: la variable es 1
	call lee_guion		;59c2   ; El byte DE del guion
	call dir_variable		;59c5   ; De numero de variable a direccion
	ld (hl),001h		;59c8
	ret			;59ca
o_si_1_haz:		; Orden 0B v: si la variable es 0 se salta cuatro bytes. No la usa ningun guion
	call lee_variable		;59cb   ; El siguiente byte es una variable
	and a			;59ce
	ret nz			;59cf
	inc de			;59d0
	inc de			;59d1
	inc de			;59d2
	inc de			;59d3
	ret			;59d4
o_si_no_0:		; Orden 1C v dir
	call lee_variable		;59d5   ; El siguiente byte es una variable
	call lee_palabra		;59d8   ; Dos bytes del guion, en HL
	and a			;59db
	ret z			;59dc
	ex de,hl			;59dd
	ret			;59de
o_si_0:		; Orden 1D v dir
	call lee_variable		;59df   ; El siguiente byte es una variable
	call lee_palabra		;59e2   ; Dos bytes del guion, en HL
	and a			;59e5
	ret nz			;59e6
	ex de,hl			;59e7
	ret			;59e8
o_fin:		; Orden 02: acaba el guion y vuelve a quien lo llamo
	call cierra_marco		;59e9   ; Recoge los dos
	inc sp			;59ec   ; se salta la vuelta al interprete
	inc sp			;59ed
	ret			;59ee
o_repite:		; Orden 03: el guion, desde el principio
	call cierra_marco		;59ef   ; Recoge los dos
	call abre_marco		;59f2   ; Apunta en la pila del guion el marco anterior
	ret			;59f5
o_segun_hasta:		; Orden 42: pares (hasta, direccion) con el acumulador
	ld a,(0ccabh)		;59f6   ; ACUMULADOR del guion
	ld b,a			;59f9
	call lee_guion		;59fa   ; El byte DE del guion
	call lee_palabra		;59fd   ; Dos bytes del guion, en HL
	cp b			;5a00
	jr c,o_segun_hasta		;5a01
	ex de,hl			;5a03
	ret			;5a04
o_segun_escena:		; Orden 04: lo mismo, con el numero de la escena
	ld a,(0cb99h)		;5a05   ; ESCENA
	ld b,a			;5a08
	call lee_guion		;5a09   ; El byte DE del guion
	call lee_palabra		;5a0c   ; Dos bytes del guion, en HL
	cp b			;5a0f
	jr c,o_segun_escena		;5a10
	ex de,hl			;5a12
	ret			;5a13
o_llama:		; Orden 05 dir: corre otro guion y vuelve
	call lee_palabra		;5a14   ; Dos bytes del guion, en HL
	push de			;5a17
	ex de,hl			;5a18
	call interpreta		;5a19   ; Corre el guion HL
	pop de			;5a1c
	ret			;5a1d
o_sigue_en:		; Orden 08 dir: cambia este guion por otro
	call lee_palabra		;5a1e   ; Dos bytes del guion, en HL
	call cierra_marco		;5a21   ; Recoge los dos
	ex de,hl			;5a24
	call abre_marco		;5a25   ; Apunta en la pila del guion el marco anterior
	ret			;5a28
o_sigue_en_2:		; Orden 06: lo mismo. No la usa ningun guion
	jp o_sigue_en		;5a29
o_nada_27:		; No hace nada. No la usa ningun guion
	ret			;5a2c
o_fin_doble:		; Orden 07: acaba dos guiones. No la usa ninguno
	call cierra_marco		;5a2d   ; Recoge los dos
	call cierra_marco		;5a30   ; Recoge los dos
	inc sp			;5a33
	inc sp			;5a34
	ret			;5a35
o_nada_0E:		; No hace nada. No la usa ningun guion
	ret			;5a36
dir_variable:		; De numero de variable a direccion: 0xCB9C + A
	add a,09ch		;5a37
	ld l,a			;5a39
	ld a,0cbh		;5a3a
	adc a,000h		;5a3c
	ld h,a			;5a3e
	ret			;5a3f
abre_marco:		; Apunta en la pila del guion el marco anterior y donde empieza este
	push bc			;5a40
	push iy		;5a41
	pop bc			;5a43
	ld (ix+000h),b		;5a44   ; la pila del guion
	dec ix		;5a47
	ld (ix+000h),c		;5a49   ; la pila del guion
	dec ix		;5a4c
	pop bc			;5a4e
	ld (ix+000h),d		;5a4f   ; la pila del guion
	dec ix		;5a52
	ld (ix+000h),e		;5a54   ; la pila del guion
	dec ix		;5a57
	push ix		;5a59
	pop iy		;5a5b
	ret			;5a5d
cierra_marco:		; Recoge los dos
	push iy		;5a5e
	pop ix		;5a60
	inc ix		;5a62
	ld e,(ix+000h)		;5a64   ; la pila del guion
	inc ix		;5a67
	ld d,(ix+000h)		;5a69   ; la pila del guion
	push bc			;5a6c
	inc ix		;5a6d
	ld c,(ix+000h)		;5a6f   ; la pila del guion
	inc ix		;5a72
	ld b,(ix+000h)		;5a74   ; la pila del guion
	push bc			;5a77
	pop iy		;5a78
	pop bc			;5a7a
	ret			;5a7b
pide_y_espera:		; Enciende la peticion HL y espera a que el bucle principal la apague
	ld (hl),001h		;5a7c
pide_y_espera_uno:		; Un turno mas
	call cede		;5a7e   ; Deja el sitio a la otra tarea
	ld a,(hl)			;5a81
	and a			;5a82
	jr nz,pide_y_espera_uno		;5a83
	ret			;5a85
lee_variable:		; El siguiente byte es una variable: la deja en A
	call lee_guion		;5a86   ; El byte DE del guion
	call dir_variable		;5a89   ; De numero de variable a direccion
	ld a,(hl)			;5a8c
	ret			;5a8d
lee_variable_b:		; Lo mismo, en B
	call lee_guion		;5a8e   ; El byte DE del guion
	call dir_variable		;5a91   ; De numero de variable a direccion
	ld b,(hl)			;5a94
	ret			;5a95
lee_palabra:		; Dos bytes del guion, en HL
	push af			;5a96
	call lee_guion		;5a97   ; El byte DE del guion
	ld l,a			;5a9a
	call lee_guion		;5a9b   ; El byte DE del guion
	ld h,a			;5a9e
	pop af			;5a9f
	ret			;5aa0
lee_guion:		; El byte DE del guion: por debajo de 0x4800, en la VRAM (0x7680 + DE); de 0xAD00 en adelante, en la RAM (DE - 0x9000)
	ld a,d			;5aa1
	cp 0adh		;5aa2
	jp c,lee_guion_ram		;5aa4
	push hl			;5aa7   ; AD00h pasa a 1D00h: STDATA.COM
	ld hl,07000h		;5aa8   ; los dibujos de los sprites, en la VRAM
	add hl,de			;5aab   ; la entrada que toca
	ld a,(hl)			;5aac
	inc de			;5aad
	pop hl			;5aae
	ret			;5aaf
lee_guion_ram:		; Entre medias, tal cual
	cp 048h		;5ab0
	jp c,lee_guion_vram		;5ab2
	ld a,(de)			;5ab5
	inc de			;5ab6
	ret			;5ab7
lee_guion_vram:		; VSDATn.COM esta en la VRAM
	push hl			;5ab8
	ld hl,07680h		;5ab9   ; VSDATn.COM, en la VRAM
	add hl,de			;5abc   ; la entrada que toca
	call lee_vram		;5abd   ; Un byte de la VRAM, de HL a A
	inc de			;5ac0
	pop hl			;5ac1
	ret			;5ac2

; ----------------------------------------------------------------------
; ===== Destellos: la paleta blanca, la negra y la de verdad por turnos =====
; ----------------------------------------------------------------------
destello:		; En cada cuadro, si hay uno en marcha
	ld ix,0ccceh		;5ac3   ; DESTELLO: 1 blanco, 2 rojo
	ld a,(ix+000h)		;5ac7   ; en marcha
	or a			;5aca   ; es cero?
	ret z			;5acb
	cp 002h		;5acc
	jr z,destello_largo		;5ace
	inc (ix+001h)		;5ad0   ; cuenta
	ld a,(ix+001h)		;5ad3   ; cuenta
	cp 005h		;5ad6   ; vale 5?
	jr z,destello_blanco		;5ad8
	cp 007h		;5ada
	jr z,destello_vuelve		;5adc
	ret			;5ade
destello_blanco:		; Guarda la paleta y lo pone todo blanco
	call guarda_paleta		;5adf   ; Copia la paleta
	call todo_blanco		;5ae2   ; Los colores 1 a 15, blancos
	ret			;5ae5
destello_vuelve:		; La repone
	push ix		;5ae6
	call repone_paleta		;5ae8   ; Y la repone
	pop ix		;5aeb
	ld (ix+001h),000h		;5aed   ; cuenta
	inc (ix+002h)		;5af1   ; veces
	ld a,(ix+002h)		;5af4   ; veces
	cp 006h		;5af7   ; seis veces
	ret nz			;5af9
	ld (ix+000h),000h		;5afa   ; en marcha
	ld (ix+002h),000h		;5afe   ; veces
	ret			;5b02
destello_largo:		; El de las llamas: rojo, y mas rapido
	inc (ix+001h)		;5b03   ; cuenta
	ld a,(ix+001h)		;5b06   ; cuenta
	cp 001h		;5b09   ; vale 1?
	jr z,destello_rojo		;5b0b
	cp 003h		;5b0d
	jr z,destello_rojo_vuelve		;5b0f
	ret			;5b11
destello_rojo:		; Guarda la paleta y lo pone todo rojo
	call guarda_paleta		;5b12   ; Copia la paleta
	call todo_rojo		;5b15   ; Los colores 1 a 15, rojos
	ret			;5b18
destello_rojo_vuelve:		; La repone
	push ix		;5b19
	call repone_paleta		;5b1b   ; Y la repone
	pop ix		;5b1e
	ld (ix+001h),000h		;5b20   ; cuenta
	inc (ix+002h)		;5b24   ; veces
	ld a,(ix+002h)		;5b27   ; veces
	cp 017h		;5b2a   ; veintitres veces
	ret nz			;5b2c
	ld (ix+000h),000h		;5b2d   ; en marcha
	ld (ix+002h),000h		;5b31   ; veces
	ret			;5b35
todo_blanco:		; Los colores 1 a 15, blancos
	ld b,00fh		;5b36
	ld d,001h		;5b38   ; que color
todo_blanco_uno:		; Uno mas
	ld a,077h		;5b3a   ; rojo y azul 119
	ld e,007h		;5b3c   ; verde
	push bc			;5b3e
	push de			;5b3f
	call pon_color		;5b40   ; El color D
	pop de			;5b43
	pop bc			;5b44
	inc d			;5b45
	djnz todo_blanco_uno		;5b46   ; hasta acabar
	ret			;5b48
todo_rojo:		; Los colores 1 a 15, rojos
	ld b,00fh		;5b49
	ld d,001h		;5b4b   ; que color
todo_rojo_uno:		; Uno mas
	ld a,070h		;5b4d   ; rojo y azul 112
	ld e,000h		;5b4f   ; verde
	push bc			;5b51
	push de			;5b52
	call pon_color		;5b53   ; El color D
	pop de			;5b56
	pop bc			;5b57
	inc d			;5b58
	djnz todo_rojo_uno		;5b59   ; hasta acabar
	ret			;5b5b
guarda_paleta:		; Copia la paleta
	ld hl,0cd01h		;5b5c   ; PALETA, desde el color 1
	ld de,0ccd1h		;5b5f   ; la paleta guardada
	ld bc,0001eh		;5b62
	ldir		;5b65   ; la copia
	ret			;5b67
repone_paleta:		; Y la repone
	ld d,001h		;5b68
	ld iy,0ccd1h		;5b6a   ; la paleta guardada
	ld b,00fh		;5b6e
repone_paleta_uno:		; Uno mas
	ld a,(iy+000h)		;5b70   ; rojo y azul
	ld e,(iy+001h)		;5b73   ; verde
	push bc			;5b76
	push de			;5b77
	call pon_color		;5b78   ; El color D
	ld de,00002h		;5b7b
	add iy,de		;5b7e
	pop de			;5b80
	pop bc			;5b81
	inc d			;5b82
	djnz repone_paleta_uno		;5b83   ; hasta acabar
	ret			;5b85

; ----------------------------------------------------------------------
; ===== La pantalla de una fase: el retrato, la ventana y los menus =====
; ----------------------------------------------------------------------
pantalla_nueva:		; Borra y pinta el retrato
	call apaga		;5b86   ; BIOS DISSCR
	call borra_pantalla		;5b89   ; 27 filas de casillas vacias
	call pinta_retrato		;5b8c   ; Ocho filas de ocho casillas, abajo a la derecha
	ret			;5b8f
pantalla_vacia:		; Borra, con la paleta del retrato
	ld hl,05c29h		;5b90   ; la paleta: La paleta del retrato
	call pon_paleta		;5b93   ; Los 16 colores de HL
	call borra_pantalla		;5b96   ; 27 filas de casillas vacias
	ret			;5b99
pinta_retrato:		; Ocho filas de ocho casillas, abajo a la derecha
	xor a			;5b9a
	ld a,(0ccach)		;5b9b   ; CARA del retrato
	ld a,0ffh		;5b9e   ; 255, para RETRATO
	ld (0ce27h),a		;5ba0   ; RETRATO: esta a la vista
	call apaga		;5ba3   ; BIOS DISSCR
	ld hl,05c29h		;5ba6   ; la paleta: La paleta del retrato
	call pon_paleta		;5ba9   ; Los 16 colores de HL
	ld a,00bh		;5bac   ; 11, para TANDA
	ld (0c890h),a		;5bae   ; TANDA: de que 256 casillas
	xor a			;5bb1   ; fila del retrato, a cero
	ld (0cb2ch),a		;5bb2   ; fila del retrato
	ld hl,04858h		;5bb5   ; para sitio de la fila del retrato
	ld (0cb2dh),hl		;5bb8   ; sitio de la fila del retrato
pinta_retrato_fila:		; Una mas
	ld a,(0cb2ch)		;5bbb   ; fila del retrato
	sla a		;5bbe
	sla a		;5bc0
	sla a		;5bc2
	ld l,a			;5bc4
	ld h,000h		;5bc5   ; el numero, en 16 bits
	ld de,05be8h		;5bc7   ; que casillas: Las 64 casillas del retrato
	add hl,de			;5bca   ; la entrada que toca
	ex de,hl			;5bcb
	ld b,008h		;5bcc   ; cuantas
	ld hl,(0cb2dh)		;5bce   ; donde
	call pinta_fila		;5bd1   ; B casillas seguidas
	ld a,(0cb2eh)		;5bd4   ; su Y
	add a,004h		;5bd7
	ld (0cb2eh),a		;5bd9   ; su Y
	ld a,(0cb2ch)		;5bdc   ; fila del retrato
	inc a			;5bdf   ; uno mas
	ld (0cb2ch),a		;5be0   ; fila del retrato
	cp 008h		;5be3
	jr nz,pinta_retrato_fila		;5be5
	ret			;5be7

; ----------------------------------------------------------------------
; DATOS t_retrato: Las 64 casillas del retrato
;   0x5be8..0x5c28  (64 bytes)
DATA_t_retrato:
	defb 004h,005h,006h,007h,008h,009h,00ah,042h,00bh,030h,031h,032h,033h,034h,035h,042h	; 5be8  .......B.012345B
	defb 00ch,00dh,02eh,001h,002h,003h,00eh,00fh,010h,011h,043h,012h,013h,044h,014h,015h	; 5bf8  ..........C..D..
	defb 02ch,016h,017h,04ch,04dh,018h,019h,02ch,02ch,01ah,01bh,052h,053h,01ch,01dh,02ch	; 5c08  ,..LM..,,..RS..,
	defb 01eh,01fh,054h,055h,022h,023h,024h,025h,026h,027h,028h,045h,029h,02ah,02dh,02bh	; 5c18  ..TU"#$%&'(E)*-+

; ----------------------------------------------------------------------
; DATOS t_retrato_sobra: Un cero
;   0x5c28..0x5c29  (1 bytes)
DATA_t_retrato_sobra:
	defb 000h	; 5c28

; ----------------------------------------------------------------------
; DATOS p_retrato: La paleta del retrato y de las letras
;   0x5c29..0x5c49  (32 bytes)
DATA_p_retrato:
	defb 000h,000h,000h,000h,023h,005h,033h,003h,022h,002h,011h,001h,061h,001h,027h,006h	; 5c29  ....#.3."...a.'.
	defb 071h,001h,073h,003h,061h,006h,061h,001h,077h,007h,061h,003h,072h,004h,073h,005h	; 5c39  q.s.a.a.w.a.r.s.

; ======================================================================
; CODIGO 0x5c49..0x5d31  (232 bytes)
; ======================================================================


menu:		; Turno de los menus: escribir los renglones, mover el cursor o borrar
	ld a,(0cb6dh)		;5c49   ; VENTANA: la de los numeros
	or a			;5c4c   ; es cero?
	ret nz			;5c4d   ; ahora no
	ld a,(0cb6fh)		;5c4e   ; PIDE_MENU
	or a			;5c51   ; es cero?
	ret z			;5c52   ; no toca
	xor a			;5c53   ; del menu, a cero
	ld (0caedh),a		;5c54   ; del menu
	ld (0c80eh),a		;5c57   ; del menu
	ld hl,(0cb0ah)		;5c5a   ; TEXTO: por donde va; en las pantallas, el numero
	ld (0cb0eh),hl		;5c5d   ; donde empieza el menu
	ld a,00bh		;5c60   ; 11, para TANDA
	ld (0c890h),a		;5c62   ; TANDA: de que 256 casillas
	ld a,(0c80ch)		;5c65   ; MENU_ESTADO: 0 escribir, 1 elegir, 2 borrar
	cp 001h		;5c68   ; vale 1?
	jp z,menu_elige		;5c6a
	cp 002h		;5c6d
	jp z,menu_borra		;5c6f
	ld a,001h		;5c72   ; 1, para MENU_ESTADO
	ld (0c80ch),a		;5c74   ; MENU_ESTADO: 0 escribir, 1 elegir, 2 borrar
	ld (0c80dh),a		;5c77   ; del menu
	xor a			;5c7a   ; que letra del menu, a cero
	ld (0cae0h),a		;5c7b   ; que letra del menu
	ld (0cae1h),a		;5c7e   ; que renglon del menu
	ld (0cae2h),a		;5c81   ; del menu
	ld (0cae7h),a		;5c84   ; ELECCION: el renglon, con el bit 7 si es el segundo boton
	ld (0caeah),a		;5c87   ; cuantos renglones: con uno no hay cursor que mover
	ld (0caf4h),a		;5c8a   ; del menu
menu_renglon:		; Donde va este renglon
	ld a,(0cae1h)		;5c8d   ; que renglon del menu
	ld de,05d31h		;5c90   ; X e Y de cada renglon
	ld l,a			;5c93
	ld h,000h		;5c94   ; el numero, en 16 bits
	add hl,hl			;5c96
	add hl,de			;5c97
	ld a,(hl)			;5c98
	ld (0cadeh),a		;5c99   ; X de la letra del menu
	inc hl			;5c9c
	ld a,(hl)			;5c9d
	cp 0f0h		;5c9e
	jp z,menu_escrito		;5ca0
	ld (0cadfh),a		;5ca3   ; Y de la letra del menu
menu_letra:		; La letra que toca
	ld de,(0cb0ah)		;5ca6   ; TEXTO: por donde va; en las pantallas, el numero
	ld a,(0cae0h)		;5caa   ; que letra del menu
	ld l,a			;5cad
	ld h,000h		;5cae   ; el numero, en 16 bits
	add hl,de			;5cb0   ; la entrada que toca
	ex de,hl			;5cb1
	ld a,(0cadeh)		;5cb2   ; X de la letra del menu
	ld l,a			;5cb5
	ld a,(0cadfh)		;5cb6   ; Y de la letra del menu
	ld h,a			;5cb9
	call lee_guion		;5cba   ; El byte DE del guion
	cp 00dh		;5cbd
	jr z,menu_renglon_fin		;5cbf
	cp 000h		;5cc1
	jr z,menu_escrito		;5cc3
	cp 0deh		;5cc5
	jr nz,menu_letra_pinta		;5cc7
	ld a,l			;5cc9   ; la rayita del dakuten va encima de la letra anterior
	sub 004h		;5cca
	ld l,a			;5ccc
	ld a,h			;5ccd
	sub 004h		;5cce
	ld h,a			;5cd0
	ld a,(0cadeh)		;5cd1   ; la casilla
	ld b,004h		;5cd4
	sub b			;5cd6
	ld (0cadeh),a		;5cd7   ; X de la letra del menu
	ld a,0deh		;5cda   ; la casilla 222
menu_letra_pinta:		; La pinta
	call pinta_casilla		;5cdc   ; Copia la casilla A a la direccion HL de la pantalla
	ld a,(0cae0h)		;5cdf   ; que letra del menu
	inc a			;5ce2   ; uno mas
	ld (0cae0h),a		;5ce3   ; que letra del menu
	ld a,(0cadeh)		;5ce6   ; X de la letra del menu
	ld b,a			;5ce9
	ld a,004h		;5cea
	add a,b			;5cec
	ld (0cadeh),a		;5ced   ; X de la letra del menu
	jr menu_letra		;5cf0
menu_renglon_fin:		; 0Dh: renglon siguiente
	ld a,(0cae1h)		;5cf2   ; que renglon del menu
	inc a			;5cf5   ; uno mas
	ld (0cae1h),a		;5cf6   ; que renglon del menu
	ld (0cae9h),a		;5cf9   ; ULTIMO: el ultimo renglon
	ld (0caeah),a		;5cfc   ; cuantos renglones: con uno no hay cursor que mover
	inc a			;5cff
	sla a		;5d00
	ld (0cae8h),a		;5d02   ; filas que hay que borrar
	ld a,(0cae0h)		;5d05   ; que letra del menu
	inc a			;5d08   ; uno mas
	ld (0cae0h),a		;5d09   ; que letra del menu
	jp menu_renglon		;5d0c
menu_escrito:		; Se acabo: el cursor, en el primero
	xor a			;5d0f   ; que letra del menu, a cero
	ld (0cae0h),a		;5d10   ; que letra del menu
	ld (0cae1h),a		;5d13   ; que renglon del menu
	ld a,(0cae9h)		;5d16   ; ULTIMO: el ultimo renglon
	cp 001h		;5d19   ; vale 1?
	jr nz,menu_cursor		;5d1b
	xor a			;5d1d   ; ULTIMO, a cero
	ld (0cae9h),a		;5d1e   ; ULTIMO: el ultimo renglon
menu_cursor:		; Lo pinta
	ld a,060h		;5d21   ; la casilla 96
	ld hl,00c54h		;5d23   ; donde
	call pinta_casilla		;5d26   ; Copia la casilla A a la direccion HL de la pantalla
	ld a,(0cae9h)		;5d29   ; ULTIMO: el ultimo renglon
	dec a			;5d2c   ; uno menos
	ld (0cae9h),a		;5d2d   ; ULTIMO: el ultimo renglon
	ret			;5d30

; ----------------------------------------------------------------------
; DATOS t_menu_renglones: X e Y de cada renglon; F0h acaba
;   0x5d31..0x5d41  (16 bytes)
DATA_t_menu_renglones:
	defb 05ch,00ch,05ch,014h,05ch,01ch,05ch,024h,05ch,02ch,05ch,034h,05ch,03ch,0f0h,0f0h	; 5d31  \.\.\.\$\,\4\<..

; ======================================================================
; CODIGO 0x5d41..0x5def  (174 bytes)
; ======================================================================


menu_elige:		; Mueve el cursor y mira los botones
	ld a,(0cae3h)		;5d41   ; el ritmo del cursor
	add a,001h		;5d44
	ld (0cae3h),a		;5d46   ; el ritmo del cursor
	cp 001h		;5d49
	ret nz			;5d4b
	xor a			;5d4c   ; el ritmo del cursor, a cero
	ld (0cae3h),a		;5d4d   ; el ritmo del cursor
	ld a,(0c801h)		;5d50   ; PULSADOS: lo que se acaba de apretar
	bit 4,a		;5d53   ; el primer boton
	jr nz,menu_aceptado		;5d55
	ld a,(0c801h)		;5d57   ; PULSADOS: lo que se acaba de apretar
	bit 5,a		;5d5a   ; el segundo boton
	jp nz,menu_cancelado		;5d5c
	ld a,(0caeah)		;5d5f   ; cuantos renglones: con uno no hay cursor que mover
	cp 001h		;5d62   ; vale 1?
	ret z			;5d64
	ld a,(0c801h)		;5d65   ; PULSADOS: lo que se acaba de apretar
	and 003h		;5d68   ; arriba o abajo
	ret z			;5d6a
	push af			;5d6b
	ld a,(0cae5h)		;5d6c   ; CURSOR: en que renglon esta
	call sitio_cursor		;5d6f   ; A que altura va el cursor
	ld a,020h		;5d72   ; la casilla 32
	call pinta_casilla		;5d74   ; Copia la casilla A a la direccion HL de la pantalla
	pop af			;5d77
	ld l,a			;5d78
	ld h,000h		;5d79   ; el numero, en 16 bits
	ld de,05e22h		;5d7b   ; Lo que se mueve el cursor
	add hl,de			;5d7e   ; la entrada que toca
	ld a,(hl)			;5d7f
	ld e,a			;5d80
	ld a,(0cae5h)		;5d81   ; CURSOR: en que renglon esta
	add a,e			;5d84
	ld (0cae5h),a		;5d85   ; CURSOR: en que renglon esta
	ld e,a			;5d88
	cp 0ffh		;5d89
	jr z,menu_ultimo		;5d8b
	ld a,(0cae9h)		;5d8d   ; ULTIMO: el ultimo renglon
	cp e			;5d90   ; llega?
	jr nc,menu_pon_cursor		;5d91
	xor a			;5d93   ; CURSOR, a cero
	ld (0cae5h),a		;5d94   ; CURSOR: en que renglon esta
	jr menu_pon_cursor		;5d97
menu_ultimo:		; Por arriba del primero, al ultimo
	ld a,(0cae9h)		;5d99   ; ULTIMO: el ultimo renglon
	ld (0cae5h),a		;5d9c   ; CURSOR: en que renglon esta
menu_pon_cursor:		; Pinta el cursor en su sitio
	ld a,(0cae5h)		;5d9f   ; CURSOR: en que renglon esta
	ld (0cae7h),a		;5da2   ; ELECCION: el renglon, con el bit 7 si es el segundo boton
	call sitio_cursor		;5da5   ; A que altura va el cursor
	ld a,060h		;5da8   ; la casilla 96
	call pinta_casilla		;5daa   ; Copia la casilla A a la direccion HL de la pantalla
	ret			;5dad
menu_aceptado:		; Primer boton: elegido
	xor a			;5dae   ; CURSOR, a cero
	ld (0cae5h),a		;5daf   ; CURSOR: en que renglon esta
	ld (0cae9h),a		;5db2   ; ULTIMO: el ultimo renglon
	ld (0cb08h),a		;5db5   ; del menu
	ld (0c80fh),a		;5db8   ; del menu
	ld a,002h		;5dbb   ; 2, para MENU_ESTADO
	ld (0c80ch),a		;5dbd   ; MENU_ESTADO: 0 escribir, 1 elegir, 2 borrar
	xor a			;5dc0   ; PIDE_MENU, a cero
	ld (0cb6fh),a		;5dc1   ; PIDE_MENU
	xor a			;5dc4   ; VENTANA, a cero
	ld (0cb6dh),a		;5dc5   ; VENTANA: la de los numeros
	call borra_ventana		;5dc8   ; Ocho renglones de espacios
	ret			;5dcb
menu_cancelado:		; Segundo boton: bit 7 de la eleccion
	xor a			;5dcc   ; PIDE_MENU, a cero
	ld (0cb6fh),a		;5dcd   ; PIDE_MENU
	ld (0cae5h),a		;5dd0   ; CURSOR: en que renglon esta
	ld (0cae9h),a		;5dd3   ; ULTIMO: el ultimo renglon
	ld a,(0cae7h)		;5dd6   ; ELECCION: el renglon, con el bit 7 si es el segundo boton
	or 080h		;5dd9
	ld (0cae7h),a		;5ddb   ; ELECCION: el renglon, con el bit 7 si es el segundo boton
	ret			;5dde
sitio_cursor:		; A que altura va el cursor
	sla a		;5ddf
	ld l,a			;5de1
	ld h,000h		;5de2   ; el numero, en 16 bits
	ld de,05defh		;5de4   ; X e Y del cursor en cada renglon
	add hl,de			;5de7   ; la entrada que toca
	ld a,(hl)			;5de8
	ld e,a			;5de9
	inc hl			;5dea
	ld a,(hl)			;5deb
	ld d,a			;5dec
	ex de,hl			;5ded
	ret			;5dee

; ----------------------------------------------------------------------
; DATOS t_cursor: X e Y del cursor en cada renglon
;   0x5def..0x5dff  (16 bytes)
DATA_t_cursor:
	defb 054h,00ch,054h,014h,054h,01ch,054h,024h,054h,02ch,054h,034h,054h,03ch,0f0h,0f0h	; 5def  T.T.T.T$T,T4T<..

; ======================================================================
; CODIGO 0x5dff..0x5e22  (35 bytes)
; ======================================================================


menu_borra:		; Borra los renglones que se escribieron
	ld h,008h		;5dff
menu_borra_fila:		; Una fila mas
	ld l,054h		;5e01
	ld de,05e25h		;5e03   ; que casillas: Once espacios
	ld b,00bh		;5e06   ; cuantas 11
	push hl			;5e08
	call pinta_fila		;5e09   ; B casillas seguidas
	pop hl			;5e0c
	ld a,004h		;5e0d
	add a,h			;5e0f
	ld h,a			;5e10
	ld a,(0cae8h)		;5e11   ; filas que hay que borrar
	or a			;5e14   ; es cero?
	jr z,menu_borrado		;5e15
	dec a			;5e17   ; uno menos
	ld (0cae8h),a		;5e18   ; filas que hay que borrar
	jr nz,menu_borra_fila		;5e1b
menu_borrado:		; Hecho
	xor a			;5e1d   ; MENU_ESTADO, a cero
	ld (0c80ch),a		;5e1e   ; MENU_ESTADO: 0 escribir, 1 elegir, 2 borrar
	ret			;5e21

; ----------------------------------------------------------------------
; DATOS t_cursor_mueve: Lo que se mueve el cursor: nada, arriba y abajo
;   0x5e22..0x5e25  (3 bytes)
DATA_t_cursor_mueve:
	defb 000h,0ffh,001h	; 5e22

; ----------------------------------------------------------------------
; DATOS t_menu_vacio: Once espacios
;   0x5e25..0x5e30  (11 bytes)
DATA_t_menu_vacio:
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; 5e25             

; ======================================================================
; CODIGO 0x5e30..0x600f  (479 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Los textos: una letra cada cuatro cuadros, o cada dos si se eligio "Rapido" =====
; ----------------------------------------------------------------------
texto:		; Turno de los textos
	ld a,(0cb70h)		;5e30   ; PIDE_TEXTO
	or a			;5e33   ; es cero?
	ret z			;5e34   ; no toca
	ld a,(0ccbdh)		;5e35   ; PAUSA hasta la letra siguiente
	or a			;5e38   ; es cero?
	jr z,texto_boton		;5e39
	dec a			;5e3b   ; uno menos
	ld (0ccbdh),a		;5e3c   ; PAUSA hasta la letra siguiente
	ret			;5e3f
texto_boton:		; Si espera un boton, lo mira
	ld a,(0ccbbh)		;5e40   ; ESPERA un boton
	or a			;5e43   ; es cero?
	jr z,texto_estado		;5e44
	ld a,(0c801h)		;5e46   ; PULSADOS: lo que se acaba de apretar
	bit 4,a		;5e49   ; el primer boton
	ret z			;5e4b
	xor a			;5e4c   ; ESPERA un boton, a cero
	ld (0ccbbh),a		;5e4d   ; ESPERA un boton
	ld a,0ffh		;5e50   ; 255, para SE_MUEVE
	ld (0ccc1h),a		;5e52   ; SE_MUEVE: lo que habla mueve la boca
	xor a			;5e55   ; el ritmo de la boca, a cero
	ld (0cb31h),a		;5e56   ; el ritmo de la boca
texto_estado:		; 0 empezar, 1 escribir, 2 cerrar, 3 borrar y cerrar
	ld a,(0caf2h)		;5e59   ; TEXTO_ESTADO
	or a			;5e5c   ; es cero?
	jp z,texto_empieza		;5e5d
	cp 001h		;5e60
	jp z,texto_letra		;5e62
	cp 002h		;5e65
	jp z,texto_hecho		;5e67
	cp 003h		;5e6a
	jp z,texto_borra_y_acaba		;5e6c
	ret			;5e6f
texto_empieza:		; Borra la ventana
	call borra_ventana		;5e70   ; Ocho renglones de espacios
	ld a,001h		;5e73   ; 1, para TEXTO_ESTADO
	ld (0caf2h),a		;5e75   ; TEXTO_ESTADO
	xor a			;5e78   ; ALFABETO, a cero
	ld (0ccbeh),a		;5e79   ; ALFABETO: el segundo
	ld (0ccbfh),a		;5e7c   ; RUIDITO en cada letra
	ld (0cb31h),a		;5e7f   ; el ritmo de la boca
	ld a,0ffh		;5e82   ; 255, para SE_MUEVE
	ld (0ccc1h),a		;5e84   ; SE_MUEVE: lo que habla mueve la boca
	ret			;5e87
texto_letra:		; La letra siguiente; algunas son ordenes
	call lee_texto		;5e88   ; El siguiente byte del texto
	cp 05ch		;5e8b   ; `\`: el numero del acumulador
	jp z,escribe_numero		;5e8d
	cp 026h		;5e90   ; `&`: el numero y "puntos"
	jp z,inserta_puntos		;5e92
	cp 024h		;5e95   ; `$`: "danio"
	jp z,inserta_danio		;5e97
	cp 041h		;5e9a   ; `A`: Kujaku
	jp z,inserta_kujaku		;5e9c
	cp 025h		;5e9f   ; `%`: el nombre del enemigo
	jp z,inserta_enemigo		;5ea1
	cp 03eh		;5ea4   ; `>`: deja de mover la boca
	jr nz,texto_menor		;5ea6
	call o_calla		;5ea8   ; Orden 3C
	jp texto		;5eab
texto_menor:		; `<`: el retrato mueve la boca
	cp 03ch		;5eae
	jr nz,texto_parentesis_cierra		;5eb0
	call o_habla		;5eb2   ; Orden 3B
	jp texto		;5eb5
texto_parentesis_cierra:		; `)`: la figura deja de moverla
	cp 029h		;5eb8
	jr nz,texto_parentesis_abre		;5eba
	call o_figura_calla		;5ebc   ; Orden 38
	jp texto		;5ebf
texto_parentesis_abre:		; `(`: la figura la mueve
	cp 028h		;5ec2
	jr nz,texto_corchete_cierra		;5ec4
	call o_figura_quieta		;5ec6   ; Orden 37
	jp texto		;5ec9
texto_corchete_cierra:		; `]`: lo mismo, la segunda figura
	cp 05dh		;5ecc
	jr nz,texto_corchete_abre		;5ece
	call o_figura_2_calla		;5ed0   ; Orden 3A
	jp texto		;5ed3
texto_corchete_abre:		; `[`
	cp 05bh		;5ed6
	jr nz,texto_llave		;5ed8
	call o_figura_2_habla		;5eda   ; Orden 39
	jp texto		;5edd
texto_llave:		; `{`: con un ruidito por letra
	cp 07bh		;5ee0
	jp z,texto_con_ruido		;5ee2
	cp 040h		;5ee5   ; `@`: cambia de alfabeto
	jp z,texto_alfabeto		;5ee7
	cp 00dh		;5eea
	jr z,texto_renglon		;5eec
	cp 000h		;5eee
	jr z,texto_acaba		;5ef0
	cp 001h		;5ef2   ; 01h: espera un boton y acaba
	jr z,texto_acaba_flecha		;5ef4
	cp 002h		;5ef6   ; 02h: acaba solo, al cabo de un segundo
	jr z,texto_acaba_solo		;5ef8
	cp 003h		;5efa   ; 03h: acaba ya
	jp z,texto_hecho		;5efc
	cp 00ah		;5eff   ; 0Ah: espera un boton y sigue en una ventana limpia
	jp z,texto_pagina		;5f01
	call escribe_letra		;5f04   ; Pinta la letra A
	jp texto		;5f07
texto_renglon:		; 0Dh: dos renglones mas abajo, que uno es para las rayitas
	ld a,(0caeeh)		;5f0a   ; RENGLON del texto
	add a,002h		;5f0d
	ld (0caeeh),a		;5f0f   ; RENGLON del texto
	call sitio_renglon		;5f12   ; El renglon A de la ventana
	ld a,008h		;5f15   ; 8, para PAUSA hasta la letra siguiente
	ld (0ccbdh),a		;5f17   ; PAUSA hasta la letra siguiente
	ld a,(0c809h)		;5f1a   ; DEPRISA: los mensajes, el doble de rapidos
	or a			;5f1d   ; es cero?
	jp z,texto		;5f1e
	ld a,006h		;5f21   ; 6, para PAUSA hasta la letra siguiente
	ld (0ccbdh),a		;5f23   ; PAUSA hasta la letra siguiente
	jp texto		;5f26
texto_alfabeto:		; El otro alfabeto: el que usa para los nombres
	ld a,(0ccbeh)		;5f29   ; ALFABETO: el segundo
	cpl			;5f2c
	ld (0ccbeh),a		;5f2d   ; ALFABETO: el segundo
	jp texto		;5f30
texto_con_ruido:		; Un ruidito por letra
	ld a,0ffh		;5f33   ; 255, para RUIDITO en cada letra
	ld (0ccbfh),a		;5f35   ; RUIDITO en cada letra
	jp texto		;5f38
texto_acaba:		; Espera un boton y borra; dentro de un inserto, vuelve al texto de fuera
	ld a,(0ccbch)		;5f3b   ; INSERTO: esta escribiendo un texto dentro de otro
	or a			;5f3e   ; es cero?
	jr nz,texto_vuelve		;5f3f
	xor a			;5f41   ; SE_MUEVE, a cero
	ld (0ccc1h),a		;5f42   ; SE_MUEVE: lo que habla mueve la boca
	ld a,001h		;5f45   ; 1, para ESPERA un boton
	ld (0ccbbh),a		;5f47   ; ESPERA un boton
	ld a,003h		;5f4a   ; 3, para TEXTO_ESTADO
	ld (0caf2h),a		;5f4c   ; TEXTO_ESTADO
	call retrato_quieto		;5f4f   ; Cierra la boca al acabar el texto
	ret			;5f52
texto_vuelve:		; Vuelve
	xor a			;5f53   ; INSERTO, a cero
	ld (0ccbch),a		;5f54   ; INSERTO: esta escribiendo un texto dentro de otro
	ld (0ccbeh),a		;5f57   ; ALFABETO: el segundo
	ld (0ccbfh),a		;5f5a   ; RUIDITO en cada letra
	ld hl,(0ccb9h)		;5f5d   ; a donde vuelve el texto
	ld (0cb0ah),hl		;5f60   ; TEXTO: por donde va; en las pantallas, el numero
	jp texto		;5f63
texto_acaba_flecha:		; Con la flechita
	call texto_acaba		;5f66   ; Espera un boton
	call texto_flecha		;5f69   ; La flechita de abajo
	ret			;5f6c
texto_acaba_solo:		; Un segundo, o medio con los mensajes rapidos
	xor a			;5f6d   ; SE_MUEVE, a cero
	ld (0ccc1h),a		;5f6e   ; SE_MUEVE: lo que habla mueve la boca
	ld a,003h		;5f71   ; 3, para TEXTO_ESTADO
	ld (0caf2h),a		;5f73   ; TEXTO_ESTADO
	ld a,03ch		;5f76   ; 60, para PAUSA hasta la letra siguiente
	ld (0ccbdh),a		;5f78   ; PAUSA hasta la letra siguiente
	ld a,(0c809h)		;5f7b   ; DEPRISA: los mensajes, el doble de rapidos
	or a			;5f7e   ; es cero?
	ret z			;5f7f
	ld a,01eh		;5f80   ; 30, para PAUSA hasta la letra siguiente
	ld (0ccbdh),a		;5f82   ; PAUSA hasta la letra siguiente
	ret			;5f85
texto_pagina:		; Espera un boton y borra la ventana
	ld a,001h		;5f86   ; 1, para ESPERA un boton
	ld (0ccbbh),a		;5f88   ; ESPERA un boton
	call retrato_quieto		;5f8b   ; Cierra la boca al acabar el texto
	ld a,000h		;5f8e   ; la letra
	ld (0caf2h),a		;5f90   ; TEXTO_ESTADO
	ld (0ccc1h),a		;5f93   ; SE_MUEVE: lo que habla mueve la boca
texto_flecha:		; La flechita de abajo
	ld a,0ebh		;5f96   ; la letra 235
	ld hl,05c24h		;5f98   ; para X de la letra
	ld (0caf7h),hl		;5f9b   ; X de la letra
	call escribe_letra		;5f9e   ; Pinta la letra A
	ret			;5fa1
borra_ventana:		; Ocho renglones de espacios
	xor a			;5fa2
borra_ventana_renglon:		; Uno mas
	push af			;5fa3
	call sitio_renglon		;5fa4   ; El renglon A de la ventana
	ld b,013h		;5fa7
borra_ventana_letra:		; Una mas
	push bc			;5fa9
	ld a,020h		;5faa   ; la letra 32
	call escribe_letra		;5fac   ; Pinta la letra A
	pop bc			;5faf
	djnz borra_ventana_letra		;5fb0   ; hasta acabar
	pop af			;5fb2
	inc a			;5fb3
	cp 008h		;5fb4
	jr nz,borra_ventana_renglon		;5fb6
	ld a,001h		;5fb8   ; 1, para RENGLON del texto
	ld (0caeeh),a		;5fba   ; RENGLON del texto
	call sitio_renglon		;5fbd   ; El renglon A de la ventana
	ret			;5fc0
escribe_numero:		; El acumulador, en tres cifras
	ld a,(0ccabh)		;5fc1   ; ACUMULADOR del guion
escribe_a:		; A, en tres cifras
	ld e,000h		;5fc4
	ld c,064h		;5fc6   ; centenas
	call divide		;5fc8   ; Cuantas veces cabe C en A
	push af			;5fcb
	call escribe_cifra		;5fcc   ; Los ceros de delante, como espacios
	pop af			;5fcf
	ld c,00ah		;5fd0   ; decenas
	call divide		;5fd2   ; Cuantas veces cabe C en A
	push af			;5fd5
	call escribe_cifra		;5fd6   ; Los ceros de delante, como espacios
	pop af			;5fd9
	or 030h		;5fda
	call escribe_letra		;5fdc   ; Pinta la letra A
	ret			;5fdf
escribe_cifra:		; Los ceros de delante, como espacios
	ld a,b			;5fe0
	or 030h		;5fe1
	cp 030h		;5fe3
	jr nz,escribe_cifra_ya		;5fe5
	bit 1,e		;5fe7
	jr nz,escribe_cifra_ya		;5fe9
	ld a,020h		;5feb   ; la letra 32
	push de			;5fed
	call escribe_letra		;5fee   ; Pinta la letra A
	pop de			;5ff1
	ret			;5ff2
escribe_cifra_ya:		; Ya ha salido una que no es cero
	ld e,0ffh		;5ff3
	push de			;5ff5
	call escribe_letra		;5ff6   ; Pinta la letra A
	pop de			;5ff9
	ret			;5ffa
divide:		; Cuantas veces cabe C en A
	ld b,000h		;5ffb   ; el numero, en 16 bits
divide_resta:		; Una mas
	sub c			;5ffd
	jr c,divide_ya		;5ffe
	inc b			;6000
	jr divide_resta		;6001
divide_ya:		; Y lo que sobra
	add a,c			;6003
	ret			;6004
inserta_puntos:		; El numero y "pointo"
	call escribe_numero		;6005   ; El acumulador, en tres cifras
	ld hl,0600fh		;6008   ; el texto: "Pointo", en casillas propias
	call inserta		;600b   ; Apunta por donde iba el texto
	ret			;600e

; ----------------------------------------------------------------------
; DATOS t_puntos: "Pointo", en casillas propias
;   0x600f..0x6015  (6 bytes)
DATA_t_puntos:
	defb 050h,051h,052h,053h,054h,000h	; 600f

; ======================================================================
; CODIGO 0x6015..0x601c  (7 bytes)
; ======================================================================


inserta_danio:		; "Dameji"
	ld hl,0601ch		;6015   ; el texto: "Dameji", en casillas propias
	call inserta		;6018   ; Apunta por donde iba el texto
	ret			;601b

; ----------------------------------------------------------------------
; DATOS t_danio: "Dameji", en casillas propias
;   0x601c..0x6024  (8 bytes)
DATA_t_danio:
	defb 020h,055h,056h,057h,058h,059h,05ah,000h	; 601c   UVWXYZ.

; ======================================================================
; CODIGO 0x6024..0x602b  (7 bytes)
; ======================================================================


inserta_kujaku:		; "Kujaku"
	ld hl,0602bh		;6024   ; el texto: "Kujaku"
	call inserta		;6027   ; Apunta por donde iba el texto
	ret			;602a

; ----------------------------------------------------------------------
; DATOS t_kujaku: "Kujaku"
;   0x602b..0x6033  (8 bytes)
DATA_t_kujaku:
	defb 040h,0b8h,0bch,0deh,0ach,0b8h,040h,000h	; 602b  @.....@.

; ======================================================================
; CODIGO 0x6033..0x60dc  (169 bytes)
; ======================================================================


inserta_enemigo:		; El nombre del enemigo, en el otro alfabeto
	ld a,0ffh		;6033   ; 255, para ALFABETO
	ld (0ccbeh),a		;6035   ; ALFABETO: el segundo
	ld hl,(0cca9h)		;6038   ; el texto
	call inserta		;603b   ; Apunta por donde iba el texto
	ret			;603e
inserta:		; Apunta por donde iba el texto y sigue en HL
	ld a,001h		;603f   ; 1, para INSERTO
	ld (0ccbch),a		;6041   ; INSERTO: esta escribiendo un texto dentro de otro
	ld de,(0cb0ah)		;6044   ; TEXTO: por donde va; en las pantallas, el numero
	ld (0ccb9h),de		;6048   ; a donde vuelve el texto
	ld (0cb0ah),hl		;604c   ; TEXTO: por donde va; en las pantallas, el numero
	ret			;604f
texto_borra_y_acaba:		; Borra la ventana
	call borra_ventana		;6050   ; Ocho renglones de espacios
texto_hecho:		; Apaga la peticion
	xor a			;6053   ; PIDE_TEXTO, a cero
	ld (0cb70h),a		;6054   ; PIDE_TEXTO
	ret			;6057
escribe_letra:		; Pinta la letra A y avanza
	ld e,a			;6058
	ld a,(0ccbeh)		;6059   ; ALFABETO: el segundo
	or a			;605c   ; es cero?
	jr z,escribe_letra_pinta		;605d
	ld a,e			;605f
	cp 0a6h		;6060
	jr c,escribe_letra_pinta		;6062
	cp 0deh		;6064
	jr nc,escribe_letra_pinta		;6066
	sub 040h		;6068   ; en el otro alfabeto, 40h menos
	ld e,a			;606a
escribe_letra_pinta:		; Que casilla le toca
	ld hl,061a1h		;606b   ; Que casilla es cada letra
	ld d,000h		;606e   ; el numero, en 16 bits
	add hl,de			;6070   ; la entrada que toca
	ld a,(hl)			;6071
	push af			;6072
	ld a,00bh		;6073   ; 11, para TANDA
	ld (0c890h),a		;6075   ; TANDA: de que 256 casillas
	ld hl,(0caf7h)		;6078   ; X de la letra
	ld a,l			;607b
	add a,004h		;607c
	ld (0caf7h),a		;607e   ; X de la letra
	pop af			;6081
	cp 0deh		;6082
	jr z,escribe_marca		;6084
	cp 0dfh		;6086   ; dakuten y handakuten
	jr nz,escribe_letra_ya		;6088
escribe_marca:		; Van encima de la letra que se acaba de pintar
	push af			;608a
	ld hl,(0caf7h)		;608b   ; X de la letra
	ld de,00408h		;608e
	or a			;6091
	sbc hl,de		;6092
	ld a,l			;6094   ; la casilla
	add a,004h		;6095
	ld (0caf7h),a		;6097   ; X de la letra
	pop af			;609a
escribe_letra_ya:		; La pinta
	push af			;609b
	call pinta_casilla		;609c   ; Copia la casilla A a la direccion HL de la pantalla
	pop af			;609f
	cp 020h		;60a0
	jr z,escribe_ritmo		;60a2
	ld a,(0ccbfh)		;60a4   ; RUIDITO en cada letra
	or a			;60a7   ; es cero?
	jr z,escribe_ritmo		;60a8
	ld a,00bh		;60aa   ; el ruido 0Bh
	call suena		;60ac   ; 0 es silencio
escribe_ritmo:		; Cuatro cuadros por letra, o dos
	ld a,004h		;60af   ; 4, para PAUSA hasta la letra siguiente
	ld (0ccbdh),a		;60b1   ; PAUSA hasta la letra siguiente
	ld a,(0c809h)		;60b4   ; DEPRISA: los mensajes, el doble de rapidos
	or a			;60b7   ; es cero?
	ret z			;60b8
	ld a,002h		;60b9   ; 2, para PAUSA hasta la letra siguiente
	ld (0ccbdh),a		;60bb   ; PAUSA hasta la letra siguiente
	ret			;60be
lee_texto:		; El siguiente byte del texto
	ld de,(0cb0ah)		;60bf   ; TEXTO: por donde va; en las pantallas, el numero
	call lee_guion		;60c3   ; El byte DE del guion
	ld (0cb0ah),de		;60c6   ; TEXTO: por donde va; en las pantallas, el numero
	ret			;60ca
sitio_renglon:		; El renglon A de la ventana
	ld l,a			;60cb
	ld h,000h		;60cc   ; el numero, en 16 bits
	ld de,060dch		;60ce   ; La altura de los ocho renglones
	add hl,de			;60d1   ; la entrada que toca
	ld a,(hl)			;60d2
	ld (0caf8h),a		;60d3   ; Y de la letra
	ld a,008h		;60d6   ; 8, para X de la letra
	ld (0caf7h),a		;60d8   ; X de la letra
	ret			;60db

; ----------------------------------------------------------------------
; DATOS t_renglones: La altura de los ocho renglones
;   0x60dc..0x60e4  (8 bytes)
DATA_t_renglones:
	defb 040h,044h,048h,04ch,050h,054h,058h,05ch	; 60dc  @DHLPTX\

; ======================================================================
; CODIGO 0x60e4..0x6171  (141 bytes)
; ======================================================================


ventana_numeros:		; F1: ensenya vida, ki, ataque y defensa; otro boton la quita
	ld a,(0cb6dh)		;60e4   ; VENTANA: la de los numeros
	or a			;60e7   ; es cero?
	jp z,ventana_numeros_abre		;60e8
	cp 001h		;60eb
	jp z,ventana_numeros_cierra		;60ed
	ret			;60f0
ventana_numeros_abre:		; Solo cuando hay un menu abierto
	ld a,(0cb6fh)		;60f1   ; PIDE_MENU
	or a			;60f4   ; es cero?
	ret z			;60f5   ; no toca
	ld a,(0c801h)		;60f6   ; PULSADOS: lo que se acaba de apretar
	cp 040h		;60f9   ; vale 64?
	ret nz			;60fb
	call borra_ventana		;60fc   ; Ocho renglones de espacios
	call escribe_numeros		;60ff   ; Los cuatro numeros
	ld a,001h		;6102   ; 1, para VENTANA
	ld (0cb6dh),a		;6104   ; VENTANA: la de los numeros
	ret			;6107
ventana_numeros_cierra:		; Con cualquier boton
	ld a,(0c801h)		;6108   ; PULSADOS: lo que se acaba de apretar
	and 070h		;610b   ; los botones o F1
	ret z			;610d
	call borra_ventana		;610e   ; Ocho renglones de espacios
	xor a			;6111   ; VENTANA, a cero
	ld (0cb6dh),a		;6112   ; VENTANA: la de los numeros
	ret			;6115
escribe_numeros:		; Los cuatro numeros
	ld hl,0617fh		;6116   ; "Tairyoku", "kiryoku", "kogekiryoku"
	ld (0cb0ah),hl		;6119   ; TEXTO: por donde va; en las pantallas, el numero
	ld a,001h		;611c
escribe_numeros_renglon:		; Uno mas
	push af			;611e
	call sitio_renglon		;611f   ; El renglon A de la ventana
	ld a,00ch		;6122   ; 12, para X de la letra
	ld (0caf7h),a		;6124   ; X de la letra
escribe_numeros_nombre:		; Su nombre, letra a letra
	call lee_texto		;6127   ; El siguiente byte del texto
	or a			;612a   ; que ha dicho?
	jr z,escribe_numeros_valor		;612b
	call escribe_letra		;612d   ; Pinta la letra A
	jr escribe_numeros_nombre		;6130
escribe_numeros_valor:		; Que variable es: el byte que cierra el nombre
	ld a,030h		;6132   ; 48, para X de la letra
	ld (0caf7h),a		;6134   ; X de la letra
	call lee_texto		;6137   ; El siguiente byte del texto
	ld de,0cb9ch		;613a   ; VIDA: la variable 00, la primera del guion
	ld l,a			;613d
	ld h,000h		;613e   ; el numero, en 16 bits
	add hl,de			;6140   ; la entrada que toca
	ld a,(hl)			;6141
	call escribe_a		;6142   ; A, en tres cifras
	pop af			;6145
	cp 001h		;6146
	call z,escribe_maximo		;6148   ; La vida, con la barra
	inc a			;614b   ; dos renglones mas
	inc a			;614c
	cp 009h		;614d
	jr nz,escribe_numeros_renglon		;614f
	ret			;6151
escribe_maximo:		; La vida, con la barra y la que se tiene al llegar a la fase
	push af			;6152
	ld a,02fh		;6153   ; la letra 47
	call escribe_letra		;6155   ; Pinta la letra A
	ld a,(0cb98h)		;6158   ; FASE
	dec a			;615b
	ld hl,06171h		;615c   ; "20", "30"
	add a,a			;615f   ; dos bytes por entrada
	ld c,a			;6160
	ld b,000h		;6161   ; el numero, en 16 bits
	add hl,bc			;6163   ; la entrada que toca
	ld a,(hl)			;6164   ; la letra
	inc hl			;6165
	push hl			;6166
	call escribe_letra		;6167   ; Pinta la letra A
	pop hl			;616a
	ld a,(hl)			;616b   ; la letra
	call escribe_letra		;616c   ; Pinta la letra A
	pop af			;616f
	ret			;6170

; ----------------------------------------------------------------------
; DATOS t_maximos: "20", "30"... "80": la vida de cada fase
;   0x6171..0x617f  (14 bytes)
DATA_t_maximos:
	defb 032h,030h,033h,030h,034h,030h,035h,030h,036h,030h,037h,030h,038h,030h	; 6171  20304050607080

; ----------------------------------------------------------------------
; DATOS t_nombres_numeros: "Tairyoku", "kiryoku", "kogekiryoku" y
;   "bogyoryoku", cada uno con el numero de su variable detras
;   0x617f..0x61a1  (34 bytes)
DATA_t_nombres_numeros:
	defb 0c0h,0b2h,0d8h,0aeh,0b8h,000h,000h,0b7h,0d8h,0aeh,0b8h,000h,003h,0bah,0b3h,0b9h	; 617f  ................
	defb 0deh,0b7h,0d8h,0aeh,0b8h,000h,001h,0ceh,0deh,0b3h,0b7h,0deh,0aeh,0d8h,0aeh,0b8h	; 618f  ................
	defb 000h,002h	; 619f

; ----------------------------------------------------------------------
; DATOS t_letras: Que casilla es cada letra
;   0x61a1..0x62a1  (256 bytes)
DATA_t_letras:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 61a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 61b1  ................
	defb 020h,021h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0b0h,000h,0a8h	; 61c1   !..............
	defb 0e0h,0e1h,0e2h,0e3h,0e4h,0e5h,0e6h,0e7h,0e8h,0e9h,0eah,0ebh,0ech,0edh,0eeh,03fh	; 61d1  ...............?
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 61e1  ................
	defb 0a0h,0dfh,0a1h,0a2h,0a3h,0a4h,0deh,0a5h,0b0h,0a7h,0deh,000h,000h,000h,000h,000h	; 61f1  ................
	defb 070h,000h,000h,063h,000h,065h,066h,067h,068h,069h,06ah,06bh,06ch,06dh,06eh,06fh	; 6201  p..c.efghijklmno
	defb 070h,071h,072h,073h,074h,075h,076h,077h,078h,079h,07ah,07bh,07ch,07dh,07eh,07fh	; 6211  pqrstuvwxyz{|}~.
	defb 080h,081h,082h,083h,084h,085h,086h,087h,088h,089h,08ah,08bh,08ch,08dh,08eh,08fh	; 6221  ................
	defb 090h,091h,092h,093h,094h,095h,096h,097h,098h,099h,09ah,09bh,09ch,09dh,09eh,09fh	; 6231  ................
	defb 0a0h,0a1h,062h,063h,0a4h,065h,0a6h,0a7h,068h,069h,06ah,06bh,0ach,0adh,0aeh,0afh	; 6241  ..bc.e..hijk....
	defb 0b0h,0b1h,0b2h,0b3h,0b4h,0b5h,0b6h,0b7h,0b8h,0b9h,0bah,0bbh,0bch,0bdh,0beh,0bfh	; 6251  ................
	defb 0c0h,0c1h,0c2h,0c3h,0c4h,0c5h,0c6h,0c7h,0c8h,0c9h,0cah,0cbh,0cch,0cdh,0ceh,0cfh	; 6261  ................
	defb 0d0h,0d1h,0d2h,0d3h,0d4h,0d5h,0d6h,0d7h,0d8h,0d9h,0dah,0dbh,0dch,0ddh,0deh,0dfh	; 6271  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ebh,000h,000h,000h,000h	; 6281  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6291  ................

; ======================================================================
; CODIGO 0x62a1..0x6358  (183 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Las pantallas: listas de casillas de MPDATn.COM (0x0400) =====
; ----------------------------------------------------------------------
pinta_pantalla:		; Si hay una pedida, la monta aparte y la ensenya de golpe
	ld a,(0cb71h)		;62a1   ; PIDE_PANTALLA
	or a			;62a4   ; es cero?
	ret z			;62a5   ; no toca
	ld de,00404h		;62a6   ; MPDATn.COM: la tanda de casillas de cada pantalla
	ld a,(0cb0ah)		;62a9   ; TEXTO: por donde va; en las pantallas, el numero
	ld l,a			;62ac
	ld h,000h		;62ad   ; el numero, en 16 bits
	add hl,de			;62af   ; cada pantalla dice de que tanda de casillas es
	ld a,(hl)			;62b0
	ld (0ca92h),a		;62b1   ; el byte de la pantalla: tanda, y bit 7 si es entera
	and 00fh		;62b4
	ld (0c890h),a		;62b6   ; TANDA: de que 256 casillas
	xor a			;62b9   ; FIGURA_1, a cero
	ld (0cb47h),a		;62ba   ; FIGURA_1: 1 pedida, FFh puesta
	ld (0cb58h),a		;62bd   ; FIGURA_2
	ld a,(0cb0ah)		;62c0   ; TEXTO: por donde va; en las pantallas, el numero
	or a			;62c3   ; es cero?
	jr nz,pinta_pantalla_n		;62c4
	call borra_dibujo		;62c6   ; El rectangulo del dibujo, en negro
	ld hl,06358h		;62c9   ; la paleta: Los colores del dibujo a cero
	call pon_paleta		;62cc   ; Los 16 colores de HL
pinta_pantalla_ya:		; Hecho
	xor a			;62cf   ; PIDE_PANTALLA, a cero
	ld (0cb71h),a		;62d0   ; PIDE_PANTALLA
	ret			;62d3
pinta_pantalla_n:		; FFh repite la ultima
	cp 0ffh		;62d4
	jr nz,pinta_pantalla_otra		;62d6
	ld a,(0ccc0h)		;62d8   ; la ultima pantalla
	or a			;62db   ; es cero?
	jr z,pinta_pantalla_ya		;62dc
	ld (0cb0ah),a		;62de   ; TEXTO: por donde va; en las pantallas, el numero
	jp pinta_pantalla_ensenya		;62e1
pinta_pantalla_otra:		; La apunta
	ld (0ccc0h),a		;62e4   ; la ultima pantalla
	ld (0cb0ah),a		;62e7   ; TEXTO: por donde va; en las pantallas, el numero
	dec a			;62ea
	ld l,a			;62eb
	ld h,000h		;62ec   ; el numero, en 16 bits
	add hl,hl			;62ee
	ld de,00420h		;62ef   ; MPDATn.COM: la direccion de cada pantalla
	add hl,de			;62f2   ; la entrada que toca
	ld e,(hl)			;62f3
	inc hl			;62f4
	ld d,(hl)			;62f5
	ld a,(0ca92h)		;62f6   ; el byte de la pantalla: tanda, y bit 7 si es entera
	or a			;62f9   ; es cero?
	jp p,pinta_pantalla_18		;62fa   ; el bit 7 de la tanda: es a pantalla entera
	call pantalla_entera		;62fd   ; Una pantalla de 32 x 26 casillas
pinta_pantalla_otra_1:
	jr pinta_pantalla_otra_1		;6300
pinta_pantalla_18:		; 18 x 14 casillas, en la parte de la VRAM que no se ve
	ld a,00eh		;6302   ; 14, para filas que faltan
	ld (0cafbh),a		;6304   ; filas que faltan
	ld hl,0b800h		;6307   ; donde
pinta_pantalla_fila:		; Una fila mas
	ld b,012h		;630a   ; cuantas 18
	push hl			;630c
	push de			;630d
	call pinta_fila		;630e   ; B casillas seguidas
	pop de			;6311
	ld hl,00012h		;6312
	add hl,de			;6315
	ex de,hl			;6316
	pop hl			;6317
	push de			;6318
	ld de,00400h		;6319   ; MPDATn.COM: la tabla de las figuras
	add hl,de			;631c   ; la entrada que toca
	pop de			;631d
	ld a,(0cafbh)		;631e   ; filas que faltan
	dec a			;6321   ; uno menos
	ld (0cafbh),a		;6322   ; filas que faltan
	jr nz,pinta_pantalla_fila		;6325
	ld hl,06358h		;6327   ; la paleta: Los colores del dibujo a cero
	call pon_paleta		;632a   ; Los 16 colores de HL
pinta_pantalla_ensenya:		; La copia a la vista y pone su paleta
	ld hl,00002h		;632d   ; cuadros
	call espera_cuadros		;6330   ; Espera HL cuadros
	call ensenya_dibujo		;6333   ; Copia el dibujo montado aparte
	ld hl,00004h		;6336   ; cuadros
	call espera_cuadros		;6339   ; Espera HL cuadros
	ld de,00402h		;633c   ; MPDATn.COM: la tabla de las paletas
	ex de,hl			;633f
	ld e,(hl)			;6340
	inc hl			;6341
	ld d,(hl)			;6342
	ld a,(0cb0ah)		;6343   ; TEXTO: por donde va; en las pantallas, el numero
	dec a			;6346
	ld l,a			;6347
	ld h,000h		;6348   ; el numero, en 16 bits
	add hl,hl			;634a
	add hl,de			;634b
	ld e,(hl)			;634c
	inc hl			;634d
	ld d,(hl)			;634e
	ex de,hl			;634f   ; la direccion de la tabla
	call pon_paleta		;6350   ; Los 16 colores de HL
	xor a			;6353   ; PIDE_PANTALLA, a cero
	ld (0cb71h),a		;6354   ; PIDE_PANTALLA
	ret			;6357

; ----------------------------------------------------------------------
; DATOS p_negro_y_retrato: Los colores del dibujo a cero y los del retrato
;   puestos: nada se ve mientras se copia
;   0x6358..0x6378  (32 bytes)
DATA_p_negro_y_retrato:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6358  ................
	defb 000h,000h,000h,000h,000h,000h,061h,001h,077h,007h,061h,003h,072h,004h,073h,005h	; 6368  ......a.w.a.r.s.

; ======================================================================
; CODIGO 0x6378..0x6649  (721 bytes)
; ======================================================================


figura:		; Turno de una figura: pintarla casilla a casilla, o moverla
	ld a,(ix+000h)		;6378   ; estado: 1 pedida, FFh puesta
	or a			;637b   ; es cero?
	ret z			;637c
	jp m,figura_mueve		;637d
	ld (ix+00dh),000h		;6380   ; cuenta de la boca
	ld (ix+00eh),000h		;6384   ; cuenta de los ojos
	ld (ix+00fh),000h		;6388   ; cuenta de la tercera capa
	ld (ix+000h),0ffh		;638c   ; estado: 1 pedida, FFh puesta
	call ficha_figura		;6390   ; Busca la ficha de la figura en MPDATn
	cp 0ffh		;6393
	jp z,figura_montada		;6395
	cp 0fdh		;6398
	jp z,figura_corrida		;639a
	cp 0feh		;639d
	jr nz,figura_capa		;639f
	ld a,001h		;63a1   ; 1, para MAR_ABIERTO
	ld (0ccc2h),a		;63a3   ; MAR_ABIERTO
	ld a,000h		;63a6   ; 0, para su cuenta
	ld (0ccc3h),a		;63a8   ; su cuenta
	ret			;63ab
figura_capa:		; La capa quieta
	ld l,(ix+008h)		;63ac   ; por donde va la ficha
	ld h,(ix+009h)		;63af   ; lo alto
	ld a,(hl)			;63b2
	and a			;63b3
	jp m,figura_capa_otra		;63b4
	ld (ix+010h),000h		;63b7   ; que capa se pinta
	push hl			;63bb
	pop iy		;63bc
	call pinta_rectangulo_ficha		;63be   ; Pinta el rectangulo de casillas que viene
	jr figura_capa		;63c1
figura_capa_otra:		; FFh: hay mas
	inc a			;63c3
	jr nz,figura_colores		;63c4
	inc hl			;63c6
	ld (ix+008h),l		;63c7   ; por donde va la ficha
	ld (ix+009h),h		;63ca   ; lo alto
	push hl			;63cd
	pop iy		;63ce
	call salta_capas		;63d0   ; Se salta las que no tocan
	jr figura_capa		;63d3
figura_colores:		; Y sus colores
	call colores_de_la_figura		;63d5   ; Los colores que trae
	ret			;63d8
figura_montada:		; Es de sprites: la monta
	ld (ix+000h),000h		;63d9   ; estado: 1 pedida, FFh puesta
	call pon_figura		;63dd   ; Monta la figura de FIGURA_DIR
	ret			;63e0
figura_mueve:		; Las que se mueven: la boca cada 9 cuadros, los ojos cada 200
	ld a,(0ccafh)		;63e1   ; BRILLO: la figura que parpadea sola
	or a			;63e4   ; es cero?
	jp nz,parpadeo_solo		;63e5
	ld a,(0ccc1h)		;63e8   ; SE_MUEVE: lo que habla mueve la boca
	and (ix+00ch)		;63eb   ; mueve la boca
	jr z,figura_ojos		;63ee
	inc (ix+00dh)		;63f0   ; cuenta de la boca
	ld a,(ix+00dh)		;63f3   ; cuenta de la boca
	cp 009h		;63f6   ; vale 9?
	jp z,figura_boca		;63f8
	cp 012h		;63fb
	jr nz,figura_ojos		;63fd
	ld (ix+00dh),000h		;63ff   ; cuenta de la boca
	jp figura_boca		;6403
figura_ojos:		; Cada 200 cuadros, un parpadeo
	inc (ix+00eh)		;6406   ; cuenta de los ojos
	ld a,(ix+00eh)		;6409   ; cuenta de los ojos
	cp 0c8h		;640c   ; vale 200?
	jp z,figura_parpado		;640e
	or 000h		;6411
	jr nz,figura_otra		;6413
	ld (ix+00eh),000h		;6415   ; cuenta de los ojos
	jp figura_parpado		;6419
figura_otra:		; Y cada 20, la tercera
	inc (ix+00fh)		;641c   ; cuenta de la tercera capa
	ld a,(ix+00fh)		;641f   ; cuenta de la tercera capa
	cp 014h		;6422   ; vale 20?
	jp z,figura_mueve_3		;6424
	cp 028h		;6427
	ret nz			;6429
	ld (ix+00fh),000h		;642a   ; cuenta de la tercera capa
	jp figura_mueve_3		;642e
figura_mueve_3:		; La tercera capa
	call ficha_figura		;6431   ; Busca la ficha de la figura en MPDATn
figura_mueve_3_trozo:		; Un trozo mas
	ld l,(ix+008h)		;6434   ; por donde va la ficha
	ld h,(ix+009h)		;6437   ; lo alto
	ld a,(hl)			;643a
	and a			;643b
	jp m,figura_mueve_3_fin		;643c
	ld (ix+010h),003h		;643f   ; que capa se pinta
	push hl			;6443
	pop iy		;6444
	call pinta_rectangulo_ficha		;6446   ; Pinta el rectangulo de casillas que viene
	jr figura_mueve_3_trozo		;6449
figura_mueve_3_fin:		; Se acaba
	inc a			;644b
	ret nz			;644c
	inc hl			;644d
	ld (ix+008h),l		;644e   ; por donde va la ficha
	ld (ix+009h),h		;6451   ; lo alto
	ld (ix+010h),000h		;6454   ; que capa se pinta
	push hl			;6458
	pop iy		;6459
	call salta_capas		;645b   ; Se salta las que no tocan
	jr figura_mueve_3_trozo		;645e
figura_boca:		; La capa de la boca
	call ficha_figura		;6460   ; Busca la ficha de la figura en MPDATn
figura_boca_trozo:		; Un trozo mas
	ld l,(ix+008h)		;6463   ; por donde va la ficha
	ld h,(ix+009h)		;6466   ; lo alto
	ld a,(hl)			;6469
	and a			;646a
	jp m,figura_boca_fin		;646b
	ld (ix+010h),001h		;646e   ; que capa se pinta
	push hl			;6472
	pop iy		;6473
	call pinta_rectangulo_ficha		;6475   ; Pinta el rectangulo de casillas que viene
	jr figura_boca_trozo		;6478
figura_boca_fin:		; Se acaba
	inc a			;647a
	ret nz			;647b
	inc hl			;647c
	ld (ix+008h),l		;647d   ; por donde va la ficha
	ld (ix+009h),h		;6480   ; lo alto
	push hl			;6483
	pop iy		;6484
	call salta_rectangulo_4		;6486   ; Con los cuatro bytes de su cabecera
	call salta_rectangulo		;6489   ; Sin ellos
	jr figura_boca_trozo		;648c
figura_parpado:		; La capa de los ojos
	call ficha_figura		;648e   ; Busca la ficha de la figura en MPDATn
figura_parpado_trozo:		; Un trozo mas
	ld l,(ix+008h)		;6491   ; por donde va la ficha
	ld h,(ix+009h)		;6494   ; lo alto
	ld a,(hl)			;6497
	and a			;6498
	jp m,figura_parpado_fin		;6499
	ld (ix+010h),002h		;649c   ; que capa se pinta
	push hl			;64a0
	pop iy		;64a1
	call pinta_rectangulo_ficha		;64a3   ; Pinta el rectangulo de casillas que viene
	jr figura_parpado_trozo		;64a6
figura_parpado_fin:		; Se acaba
	inc a			;64a8
	ret nz			;64a9
	inc hl			;64aa
	ld (ix+008h),l		;64ab   ; por donde va la ficha
	ld (ix+009h),h		;64ae   ; lo alto
	push hl			;64b1
	pop iy		;64b2
	call salta_rectangulo_4		;64b4   ; Con los cuatro bytes de su cabecera
	call salta_rectangulo		;64b7   ; Sin ellos
	jr figura_parpado_trozo		;64ba
ficha_figura:		; Busca la ficha de la figura en MPDATn.COM: tanda y direccion
	ld hl,00400h		;64bc   ; MPDATn.COM: la tabla de las figuras
	ld a,(hl)			;64bf
	inc hl			;64c0
	ld h,(hl)			;64c1
	ld l,a			;64c2
	ld e,(ix+001h)		;64c3   ; que figura
	ld d,000h		;64c6   ; el numero, en 16 bits
	add hl,de			;64c8   ; la entrada que toca
	add hl,de			;64c9   ; la entrada que toca
	add hl,de			;64ca   ; la entrada que toca
	ld a,(hl)			;64cb
	inc hl			;64cc
	ld (0c890h),a		;64cd   ; TANDA: de que 256 casillas
	ld e,(hl)			;64d0
	inc hl			;64d1
	ld d,(hl)			;64d2
	ld (ix+008h),e		;64d3   ; por donde va la ficha
	ld (ix+009h),d		;64d6   ; lo alto
	ret			;64d9
salta_capas:		; Se salta las que no tocan
	ld bc,00004h		;64da
	add hl,bc			;64dd
	ld (ix+008h),l		;64de   ; por donde va la ficha
	ld (ix+009h),h		;64e1   ; lo alto
	ld a,(ix+00fh)		;64e4   ; cuenta de la tercera capa
	or a			;64e7   ; es cero?
	jr nz,salta_capas_2		;64e8
	call rectangulo_medidas		;64ea   ; Ancho
	call salta_rectangulo		;64ed   ; Sin ellos
	ret			;64f0
salta_capas_2:		; En el otro orden
	call salta_rectangulo		;64f1   ; Sin ellos
	call rectangulo_medidas		;64f4   ; Ancho
	ret			;64f7
salta_rectangulo_4:		; Con los cuatro bytes de su cabecera
	ld a,004h		;64f8
	jr salta_rectangulo_cuenta		;64fa
salta_rectangulo:		; Sin ellos
	xor a			;64fc
salta_rectangulo_cuenta:		; Alto por ancho
	ld b,(iy+002h)		;64fd   ; alto
	ld c,(iy+003h)		;6500   ; ancho
salta_rectangulo_suma:		; Una fila mas
	add a,c			;6503
	djnz salta_rectangulo_suma		;6504   ; hasta acabar
	ld l,(ix+008h)		;6506   ; por donde va la ficha
	ld h,(ix+009h)		;6509   ; lo alto
	ld c,a			;650c
	add hl,bc			;650d
	ld (ix+008h),l		;650e   ; por donde va la ficha
	ld (ix+009h),h		;6511   ; lo alto
	ret			;6514
pinta_rectangulo_ficha:		; Pinta el rectangulo de casillas que viene
	ld bc,00004h		;6515
	add hl,bc			;6518
	ld (ix+008h),l		;6519   ; por donde va la ficha
	ld (ix+009h),h		;651c   ; lo alto
	call rectangulo_medidas		;651f   ; Ancho
	ret			;6522
rectangulo_medidas:		; Ancho y alto, y los pinta
	ld a,(iy+003h)		;6523   ; ancho
	ld (ix+007h),a		;6526   ; ancho que falta
	ld a,(iy+002h)		;6529   ; alto
	ld (ix+004h),a		;652c   ; alto
	call rectangulo_sitio		;652f   ; Fila
	call pinta_rectangulo		;6532   ; Fila a fila
	ret			;6535
rectangulo_sitio:		; Fila y columna, a direccion de la pantalla
	ld b,(iy+000h)		;6536   ; fila
	ld hl,00408h		;6539
	ld a,b			;653c
	or a			;653d
	jr z,rectangulo_sitio_columna		;653e
	ld de,00400h		;6540   ; MPDATn.COM: la tabla de las figuras
rectangulo_sitio_fila:		; Una fila mas
	add hl,de			;6543   ; la entrada que toca
	djnz rectangulo_sitio_fila		;6544   ; hasta acabar
rectangulo_sitio_columna:		; Las columnas
	ld b,(iy+001h)		;6546   ; columna
	dec b			;6549
	ld de,00004h		;654a
rectangulo_sitio_columna_una:		; Una mas
	add hl,de			;654d
	djnz rectangulo_sitio_columna_una		;654e   ; hasta acabar
	ld (ix+005h),l		;6550   ; a donde va
	ld (ix+006h),h		;6553   ; a donde va, lo alto
	ld (ix+00ah),l		;6556   ; principio de la fila
	ld (ix+00bh),h		;6559   ; lo alto
	ret			;655c
pinta_rectangulo:		; Fila a fila
	call rectangulo_casilla		;655d   ; Una casilla
	ld de,00004h		;6560
	ld l,(ix+005h)		;6563   ; a donde va
	ld h,(ix+006h)		;6566   ; a donde va, lo alto
	add hl,de			;6569   ; la entrada que toca
	ld (ix+005h),l		;656a   ; a donde va
	ld (ix+006h),h		;656d   ; a donde va, lo alto
	dec (ix+007h)		;6570   ; ancho que falta
	jr nz,pinta_rectangulo		;6573
	ld de,00400h		;6575   ; MPDATn.COM: la tabla de las figuras
	ld l,(ix+00ah)		;6578   ; principio de la fila
	ld h,(ix+00bh)		;657b   ; lo alto
	add hl,de			;657e   ; la entrada que toca
	ld (ix+00ah),l		;657f   ; principio de la fila
	ld (ix+00bh),h		;6582   ; lo alto
	ld (ix+005h),l		;6585   ; a donde va
	ld (ix+006h),h		;6588   ; a donde va, lo alto
	ld a,(iy+003h)		;658b   ; ancho
	ld (ix+007h),a		;658e   ; ancho que falta
	dec (ix+004h)		;6591   ; alto
	jr nz,pinta_rectangulo		;6594
	ret			;6596
rectangulo_casilla:		; Una casilla: el 0 no se pinta; FEh y FFh son las que cambian
	ld l,(ix+008h)		;6597   ; por donde va la ficha
	ld h,(ix+009h)		;659a   ; lo alto
	ld a,(hl)			;659d
	inc hl			;659e
	ld (ix+008h),l		;659f   ; por donde va la ficha
	ld (ix+009h),h		;65a2   ; lo alto
	or a			;65a5
	ret z			;65a6
	ld b,(ix+010h)		;65a7   ; que capa se pinta
	dec b			;65aa
	jp z,casilla_boca		;65ab
	dec b			;65ae
	jp z,casilla_ojos		;65af
	dec b			;65b2
	jp z,casilla_ninguna		;65b3
	cp 0ffh		;65b6
	jp z,casilla_primera		;65b8
	cp 0feh		;65bb
	jp z,casilla_primera		;65bd
	jp casilla_pinta		;65c0
casilla_boca:		; FFh: la boca cerrada y la abierta
	cp 0feh		;65c3
	jp z,casilla_salta		;65c5
	cp 0ffh		;65c8
	ret nz			;65ca
	ld a,(ix+00dh)		;65cb   ; cuenta de la boca
	or a			;65ce   ; es cero?
	jr z,casilla_primera		;65cf
	jr casilla_segunda		;65d1
casilla_ojos:		; FEh: los ojos
	cp 0ffh		;65d3
	jp z,casilla_salta		;65d5
	cp 0feh		;65d8
	ret nz			;65da
	ld a,(ix+00eh)		;65db   ; cuenta de los ojos
	or a			;65de   ; es cero?
	jr z,casilla_primera		;65df
	jr casilla_segunda		;65e1
casilla_ninguna:		; Las que cambian, en esta capa no
	cp 0ffh		;65e3
	jp z,casilla_salta		;65e5
	cp 0feh		;65e8
	jp z,casilla_salta		;65ea
	ret			;65ed
casilla_segunda:		; La segunda de las dos
	inc hl			;65ee
	ld a,(hl)			;65ef
	inc hl			;65f0
	ld (ix+008h),l		;65f1   ; por donde va la ficha
	ld (ix+009h),h		;65f4   ; lo alto
	jr casilla_pinta		;65f7
casilla_primera:		; La primera
	ld a,(hl)			;65f9
	inc hl			;65fa
	inc hl			;65fb
	ld (ix+008h),l		;65fc   ; por donde va la ficha
	ld (ix+009h),h		;65ff   ; lo alto
casilla_pinta:		; La pinta
	ld l,(ix+005h)		;6602   ; a donde va
	ld h,(ix+006h)		;6605   ; a donde va, lo alto
	push iy		;6608
	push ix		;660a
	call pinta_casilla		;660c   ; Copia la casilla A a la direccion HL de la pantalla
	pop ix		;660f
	pop iy		;6611
	ret			;6613
casilla_salta:		; Se la salta
	inc hl			;6614
	inc hl			;6615
	ld (ix+008h),l		;6616   ; por donde va la ficha
	ld (ix+009h),h		;6619   ; lo alto
	ret			;661c
colores_de_la_figura:		; Los colores que trae
	ld l,(ix+008h)		;661d   ; por donde va la ficha
	ld h,(ix+009h)		;6620   ; lo alto
	ld a,(hl)			;6623
	and 00fh		;6624
	ld d,a			;6626   ; desde cual
	inc hl			;6627
	call pon_colores		;6628   ; Desde el color D, los de HL hasta el FFh
	ret			;662b
borra_dibujo:		; El rectangulo del dibujo, en negro
	ld a,00bh		;662c   ; 11, para TANDA
	ld (0c890h),a		;662e   ; TANDA: de que 256 casillas
	ld b,00eh		;6631   ; cuantas 14
	ld hl,00808h		;6633   ; donde
borra_dibujo_fila:		; Una fila mas
	ld de,06649h		;6636   ; que casillas: Una fila vacia
	push hl			;6639
	push bc			;663a
	ld b,012h		;663b   ; cuantas 18
	call pinta_fila		;663d   ; B casillas seguidas
	pop bc			;6640
	pop hl			;6641
	ld de,00400h		;6642   ; MPDATn.COM: la tabla de las figuras
	add hl,de			;6645   ; la entrada que toca
	djnz borra_dibujo_fila		;6646   ; hasta acabar
	ret			;6648

; ----------------------------------------------------------------------
; DATOS t_dibujo_vacio: Una fila vacia
;   0x6649..0x665d  (20 bytes)
DATA_t_dibujo_vacio:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6649  ................
	defb 000h,000h,000h,000h	; 6659

; ======================================================================
; CODIGO 0x665d..0x6683  (38 bytes)
; ======================================================================


funde:		; Apaga un color cada dos cuadros
	ld a,(0ccb1h)		;665d   ; FUNDIDO
	or a			;6660   ; es cero?
	ret z			;6661   ; no toca
	ld a,(0ccb2h)		;6662   ; su ritmo
	inc a			;6665   ; uno mas
	ld (0ccb2h),a		;6666   ; su ritmo
	and 002h		;6669
	cp 002h		;666b
	jr z,funde_color		;666d
	ret			;666f
funde_color:		; El siguiente
	ld a,(0ccb3h)		;6670   ; por que color va
	ld d,a			;6673
	inc a			;6674
	cp 011h		;6675
	jr z,$+15		;6677
	ld (0ccb3h),a		;6679   ; por que color va
	ld hl,06683h		;667c   ; los colores: Negro,
	call pon_colores		;667f   ; Desde el color D, los de HL hasta el FFh
	ret			;6682

; ----------------------------------------------------------------------
; DATOS t_negro: Negro, y FFh
;   0x6683..0x6686  (3 bytes)
DATA_t_negro:
	defb 000h,000h,0ffh	; 6683

; ======================================================================
; CODIGO 0x6686..0x67ee  (360 bytes)
; ======================================================================


funde_acaba:		; Lo borra todo y repone la paleta
	call borra_pantalla		;6686   ; 27 filas de casillas vacias
	call esconde_sprites		;6689   ; Los 32 sprites, fuera de la pantalla
	ld hl,00004h		;668c   ; cuadros
	call espera_cuadros		;668f   ; Espera HL cuadros
	call sprites_a_vram		;6692   ; Los 32 sprites, de la copia en RAM a la VRAM
	ld hl,05c29h		;6695   ; la paleta: La paleta del retrato
	call pon_paleta		;6698   ; Los 16 colores de HL
	xor a			;669b   ; FUNDIDO, a cero
	ld (0ccb1h),a		;669c   ; FUNDIDO
	ld (0ccb2h),a		;669f   ; su ritmo
	ld (0ccb3h),a		;66a2   ; por que color va
	ld (0cb47h),a		;66a5   ; FIGURA_1: 1 pedida, FFh puesta
	ld (0cb58h),a		;66a8   ; FIGURA_2
	ld (0ce27h),a		;66ab   ; RETRATO: esta a la vista
	ret			;66ae
parpadeo_solo:		; La figura del deposito de cadaveres: algo brilla de vez en cuando
	ld iy,0ccafh		;66af   ; BRILLO: la figura que parpadea sola
	dec a			;66b3
	jr nz,parpadeo_solo_espera		;66b4
	inc (iy+000h)		;66b6   ; como va
	ld (iy+001h),0f0h		;66b9   ; su cuenta
	jr parpadeo_solo_pinta		;66bd
parpadeo_solo_espera:		; A veces
	dec a			;66bf
	jr nz,parpadeo_solo_apaga		;66c0
	ld a,(0cb97h)		;66c2   ; DADO: de 0 a 99, cambia en cada cuadro
	and 003h		;66c5   ; uno de cada cuatro cuadros
	ret z			;66c7
	dec (iy+001h)		;66c8   ; su cuenta
	ret nz			;66cb
	ld (iy+001h),002h		;66cc   ; su cuenta
	inc (iy+000h)		;66d0   ; como va
	ld a,008h		;66d3   ; la casilla
	ld (0c890h),a		;66d5   ; TANDA: de que 256 casillas
	ld a,03eh		;66d8   ; la casilla que brilla
	ld hl,0182ch		;66da   ; donde
	call pinta_casilla		;66dd   ; Copia la casilla A a la direccion HL de la pantalla
	ret			;66e0
parpadeo_solo_apaga:		; Dos cuadros despues
	dec a			;66e1
	jr nz,parpadeo_solo_quita		;66e2
	dec (iy+001h)		;66e4   ; su cuenta
	ret nz			;66e7
	ld (iy+000h),001h		;66e8   ; como va
parpadeo_solo_pinta:		; La casilla de siempre
	ld a,008h		;66ec   ; la casilla
	ld (0c890h),a		;66ee   ; TANDA: de que 256 casillas
	ld a,026h		;66f1   ; la casilla 38
	ld hl,0182ch		;66f3   ; donde
	call pinta_casilla		;66f6   ; Copia la casilla A a la direccion HL de la pantalla
	ret			;66f9
parpadeo_solo_quita:		; Al dejar la pantalla
	ld (iy+000h),000h		;66fa   ; como va
	jr parpadeo_solo_pinta		;66fe
retrato_boca:		; El retrato mueve la boca mientras habla
	ld a,(0ce27h)		;6700   ; RETRATO: esta a la vista
	or a			;6703   ; es cero?
	ret z			;6704   ; no toca
	ld a,(0cb2fh)		;6705   ; HABLA: el retrato mueve la boca
	ld b,a			;6708
	ld a,(0ccc1h)		;6709   ; SE_MUEVE: lo que habla mueve la boca
	and b			;670c
	ret z			;670d
	ld a,0ffh		;670e   ; 255, para la boca se ha movido
	ld (0ce28h),a		;6710   ; la boca se ha movido
	ld a,(0cb31h)		;6713   ; el ritmo de la boca
	inc a			;6716   ; uno mas
	ld (0cb31h),a		;6717   ; el ritmo de la boca
	cp 005h		;671a   ; cada cinco cuadros
	ret nz			;671c
	xor a			;671d   ; el ritmo de la boca, a cero
	ld (0cb31h),a		;671e   ; el ritmo de la boca
	ld a,00bh		;6721   ; 11, para TANDA
	ld (0c890h),a		;6723   ; TANDA: de que 256 casillas
	ld a,(0ccach)		;6726   ; CARA del retrato
	cp 001h		;6729   ; vale 1?
	jr z,retrato_boca_pinta		;672b
	cp 002h		;672d
	jr z,retrato_boca_pinta		;672f
	cp 005h		;6731
	jr z,retrato_boca_pinta		;6733
	ld a,003h		;6735
	ld de,067eeh		;6737   ; Donde estan los ojos de cada cara
	call entrada_de_tabla		;673a   ; La palabra A de la tabla DE
	ld b,007h		;673d   ; cuantas
	ld hl,04c5ch		;673f   ; donde
	call pinta_fila		;6742   ; B casillas seguidas
retrato_boca_pinta:		; Abierta o cerrada
	ld a,002h		;6745   ; 2, para el byte de la pantalla
	ld (0ca92h),a		;6747   ; el byte de la pantalla: tanda, y bit 7 si es entera
	ld b,000h		;674a   ; el numero, en 16 bits
	ld a,(0cb30h)		;674c   ; la boca, abierta o cerrada
	or a			;674f   ; es cero?
	jr nz,retrato_boca_guarda		;6750
	ld b,004h		;6752
retrato_boca_guarda:		; La cambia
	ld a,b			;6754
	ld (0cb30h),a		;6755   ; la boca, abierta o cerrada
	jr retrato_boca_casillas		;6758
resto_retrato:		; Resto de codigo que no llama nadie: `ld a,2 / ld (CA92),a / ld a,(CCAC)`
	ld a,002h		;675a   ; 2, para el byte de la pantalla
	ld (0ca92h),a		;675c   ; el byte de la pantalla: tanda, y bit 7 si es entera
	ld a,(0ccach)		;675f   ; CARA del retrato
retrato_boca_casillas:		; Las casillas de la boca de esa cara
	ld de,06817h		;6762
	call entrada_de_tabla		;6765   ; La palabra A de la tabla DE
	ld hl,05864h		;6768   ; donde
retrato_boca_fila:		; Dos por fila
	ld b,002h		;676b   ; cuantas
	push hl			;676d
	push de			;676e
	call pinta_fila		;676f   ; B casillas seguidas
	pop de			;6772
	pop hl			;6773
	inc de			;6774
	inc de			;6775
	ld a,004h		;6776
	add a,h			;6778
	ld h,a			;6779
	ld a,(0ca92h)		;677a   ; el byte de la pantalla: tanda, y bit 7 si es entera
	dec a			;677d   ; uno menos
	ld (0ca92h),a		;677e   ; el byte de la pantalla: tanda, y bit 7 si es entera
	jr nz,retrato_boca_fila		;6781
	ret			;6783
entrada_de_tabla:		; La palabra A de la tabla DE
	sla a		;6784
	ld l,a			;6786
	ld h,000h		;6787   ; el numero, en 16 bits
	add hl,de			;6789   ; la entrada que toca
	ld e,(hl)			;678a
	inc hl			;678b
	ld d,(hl)			;678c
	ret			;678d
retrato_quieto:		; Cierra la boca al acabar el texto
	ld a,(0cb2fh)		;678e   ; HABLA: el retrato mueve la boca
	or a			;6791   ; es cero?
	ret z			;6792   ; no toca
	ld a,(0ce28h)		;6793   ; la boca se ha movido
	or a			;6796   ; es cero?
	ret z			;6797
pinta_cara:		; Los ojos, las cejas y la boca de la cara CARA
	ld a,(0ce27h)		;6798   ; RETRATO: esta a la vista
	or a			;679b   ; es cero?
	ret z			;679c   ; no toca
	xor a			;679d   ; la boca se ha movido, a cero
	ld (0ce28h),a		;679e   ; la boca se ha movido
	ld a,00bh		;67a1   ; 11, para TANDA
	ld (0c890h),a		;67a3   ; TANDA: de que 256 casillas
	ld a,(0ccach)		;67a6   ; CARA del retrato
	ld de,067eeh		;67a9   ; Donde estan los ojos de cada cara
	call entrada_de_tabla		;67ac   ; La palabra A de la tabla DE
	ld b,007h		;67af   ; cuantas
	ld hl,04c5ch		;67b1   ; donde
	call pinta_fila		;67b4   ; B casillas seguidas
	ld a,(0ccach)		;67b7   ; CARA del retrato
	ld de,06817h		;67ba
	call entrada_de_tabla		;67bd   ; La palabra A de la tabla DE
	ld hl,05864h		;67c0   ; donde
	ld b,002h		;67c3   ; cuantas
pinta_cara_boca:		; La boca, dos filas
	push bc			;67c5
	ld b,002h		;67c6   ; cuantas
	push hl			;67c8
	push de			;67c9
	call pinta_fila		;67ca   ; B casillas seguidas
	pop de			;67cd
	pop hl			;67ce
	inc de			;67cf
	inc de			;67d0
	ld a,004h		;67d1
	add a,h			;67d3
	ld h,a			;67d4
	pop bc			;67d5
	djnz pinta_cara_boca		;67d6   ; hasta acabar
	ld de,06813h		;67d8
	ld a,(0ccach)		;67db   ; CARA del retrato
	cp 005h		;67de   ; vale 5?
	jr nz,pinta_cara_cejas		;67e0
	ld de,0680fh		;67e2   ; que casillas
pinta_cara_cejas:		; Y las cejas
	ld b,004h		;67e5   ; cuantas
	ld hl,05060h		;67e7   ; donde
	call pinta_fila		;67ea   ; B casillas seguidas
	ret			;67ed

; ----------------------------------------------------------------------
; DATOS t_caras_ojos: Donde estan los ojos de cada cara
;   0x67ee..0x67fa  (12 bytes)
DATA_t_caras_ojos:
	defb 0fah,067h,001h,068h,001h,068h,008h,068h,008h,068h,001h,068h	; 67ee  .g.h.h.h.h.h

; ----------------------------------------------------------------------
; DATOS caras: Las casillas de las seis caras
;   0x67fa..0x6833  (57 bytes)
DATA_caras:
	defb 030h,031h,032h,033h,034h,035h,000h,036h,037h,038h,039h,03ah,03bh,000h,03ch,03dh	; 67fa  012345.6789:;.<=
	defb 03eh,040h,041h,042h,000h,056h,057h,058h,02fh,02eh,001h,002h,003h,023h,068h,023h	; 680a  >@AB.VWX/....#h#
	defb 068h,02bh,068h,023h,068h,02fh,068h,027h,068h,04ch,04dh,052h,053h,050h,051h,052h	; 681a  h+h#h/h'hLMRSPQR
	defb 053h,046h,047h,048h,049h,04ah,04bh,04eh,04fh	; 682a  SFGHIJKNO

; ======================================================================
; CODIGO 0x6833..0x6881  (78 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Escenas con movimiento propio =====
; ----------------------------------------------------------------------
mar_abierto:		; Las olas y la barca que se mecen
	ld a,(0ccc2h)		;6833   ; MAR_ABIERTO
	or a			;6836   ; es cero?
	ret z			;6837   ; no toca
	ld a,001h		;6838   ; 1, para que sprite toca
	ld (0cb7ah),a		;683a   ; que sprite toca
	ld a,(0ccc3h)		;683d   ; su cuenta
	or a			;6840   ; es cero?
	jr z,mar_barca_1		;6841
	inc a			;6843   ; uno mas
	ld (0ccc3h),a		;6844   ; su cuenta
	cp 03dh		;6847
	jr z,mar_barca_2		;6849
	cp 07ah		;684b
	jr z,$+60		;684d
	ret			;684f
mar_barca_1:		; La barca, en una postura
	inc a			;6850   ; uno mas
	ld (0ccc3h),a		;6851   ; su cuenta
	ld hl,068c1h		;6854   ; la ficha: La ficha de la barca
	call monta_figura		;6857   ; Lee la ficha
	call colores_figura		;685a   ; Los colores de la figura, detras de sus numeros
	ld iy,0c840h		;685d   ; SPRITES, desde el decimotercero
	call esconde_4		;6861   ; Cuatro sprites, fuera
	ret			;6864
mar_barca_2:		; En la otra
	ld iy,0c814h		;6865   ; SPRITES, desde el segundo
	call esconde_4		;6869   ; Cuatro sprites, fuera
	ld iy,0c840h		;686c   ; SPRITES, desde el decimotercero
	ld hl,06881h		;6870   ; los cuatro valores: Y
	call mueve_4		;6873   ; Cuatro bytes, uno por sprite
	ld iy,0c841h		;6876   ; su X
	ld hl,06885h		;687a   ; los cuatro valores
	call mueve_4		;687d   ; Cuatro bytes, uno por sprite
	ret			;6880

; ----------------------------------------------------------------------
; DATOS t_barca_2: Y y X de sus cuatro sprites
;   0x6881..0x6889  (8 bytes)
DATA_t_barca_2:
	defb 038h,038h,048h,048h,070h,080h,070h,080h	; 6881  88HHp.p.

; ======================================================================
; CODIGO 0x6889..0x68a0  (23 bytes)
; ======================================================================


mar_barca_0:		; Vuelve a la primera
	ld a,001h		;6889   ; 1, para su cuenta
	ld (0ccc3h),a		;688b   ; su cuenta
	ld iy,0c840h		;688e   ; SPRITES, desde el decimotercero
	call esconde_4		;6892   ; Cuatro sprites, fuera
	ld iy,0c814h		;6895   ; SPRITES, desde el segundo
	ld hl,068a0h		;6899   ; los cuatro valores: La Y de los cuatro
	call mueve_4		;689c   ; Cuatro bytes, uno por sprite
	ret			;689f

; ----------------------------------------------------------------------
; DATOS t_barca_1: La Y de los cuatro
;   0x68a0..0x68a4  (4 bytes)
DATA_t_barca_1:
	defb 048h,048h,048h,048h	; 68a0

; ======================================================================
; CODIGO 0x68a4..0x68c1  (29 bytes)
; ======================================================================


esconde_4:		; Cuatro sprites, fuera
	ld de,00004h		;68a4
	ld b,004h		;68a7
esconde_4_uno:		; Uno mas
	ld (iy+000h),0e0h		;68a9   ; Y, o X
	add iy,de		;68ad
	djnz esconde_4_uno		;68af   ; hasta acabar
	ret			;68b1
mueve_4:		; Cuatro bytes, uno por sprite
	ld b,004h		;68b2
	ld de,00004h		;68b4
mueve_4_uno:		; Uno mas
	ld a,(hl)			;68b7
	inc hl			;68b8
	ld (iy+000h),a		;68b9   ; Y, o X
	add iy,de		;68bc
	djnz mueve_4_uno		;68be   ; hasta acabar
	ret			;68c0

; ----------------------------------------------------------------------
; DATOS f_barca: La ficha de la barca y sus colores
;   0x68c1..0x68f4  (51 bytes)
DATA_f_barca:
	defb 00bh,008h,004h,003h,00ah,006h,0d3h,0d4h,0d6h,0d5h,000h,0c9h,0cch,000h,000h,0cfh	; 68c1  ................
	defb 0d0h,000h,0feh,000h,000h,000h,000h,000h,0cah,0cdh,000h,000h,000h,0d1h,000h,0feh	; 68d1  ................
	defb 0d8h,0dah,0d7h,0d9h,000h,0cbh,0ceh,000h,000h,000h,0d2h,000h,0ffh,089h,077h,007h	; 68e1  ..............w.
	defb 073h,005h,0ffh	; 68f1

; ======================================================================
; CODIGO 0x68f4..0x6a30  (316 bytes)
; ======================================================================


desliza:		; Corre las figuras ocho puntos cada segundo, cuatro veces: el barquero se aleja
	ld ix,0ccc4h		;68f4   ; DESLIZA
	ld a,(ix+000h)		;68f8   ; en marcha
	or a			;68fb   ; es cero?
	ret z			;68fc
	inc (ix+001h)		;68fd   ; cuenta
	ld a,(ix+001h)		;6900   ; cuenta
	cp 03ch		;6903   ; vale 60?
	ret nz			;6905
	xor a			;6906
	ld (ix+001h),a		;6907   ; cuenta
	inc (ix+002h)		;690a   ; veces
	ld a,(ix+002h)		;690d   ; veces
	cp 004h		;6910   ; vale 4?
	jr z,desliza_acaba		;6912
	ld iy,0c818h		;6914   ; SPRITES, desde el tercero
	cp 002h		;6918
	jr nz,desliza_todos		;691a
	ld (iy+00ch),0e0h		;691c
desliza_todos:		; Los que queden
	ld b,011h		;6920
desliza_uno:		; Uno mas
	ld a,(iy+001h)		;6922   ; X
	add a,008h		;6925
	ld (iy+001h),a		;6927   ; X
	ld de,00004h		;692a
	add iy,de		;692d
	djnz desliza_uno		;692f   ; hasta acabar
	ret			;6931
desliza_acaba:		; Se acabo
	ld (ix+002h),000h		;6932   ; veces
	ld (ix+000h),000h		;6936   ; en marcha
	ret			;693a
figura_corrida:		; Una figura que empieza 96 puntos a la derecha
	ex de,hl			;693b
	ld (ix+000h),000h		;693c   ; estado: 1 pedida, FFh puesta
	ld a,001h		;6940   ; 1, para que sprite toca
	ld (0cb7ah),a		;6942   ; que sprite toca
	call monta_figura		;6945   ; Lee la ficha
	call colores_figura		;6948   ; Los colores de la figura, detras de sus numeros
	ld a,060h		;694b
	ld hl,0c815h		;694d   ; la X del segundo sprite
	add a,(hl)			;6950
	ld (hl),a			;6951
	ret			;6952
pantalla_entera:		; Una pantalla de 32 x 26 casillas
	call apaga		;6953   ; BIOS DISSCR
	ld hl,00000h		;6956
	ld c,01ah		;6959
pantalla_entera_fila:		; Una fila mas
	ld b,020h		;695b
pantalla_entera_casilla:		; Una casilla mas
	ld a,(de)			;695d   ; la casilla
	inc de			;695e
	push de			;695f
	push hl			;6960
	push bc			;6961
	call pinta_casilla		;6962   ; Copia la casilla A a la direccion HL de la pantalla
	pop bc			;6965
	pop hl			;6966
	ld de,00004h		;6967
	add hl,de			;696a
	pop de			;696b
	djnz pantalla_entera_casilla		;696c   ; hasta acabar
	push de			;696e
	ld de,00380h		;696f
	add hl,de			;6972
	pop de			;6973
	dec c			;6974
	jp nz,pantalla_entera_fila		;6975
	ex de,hl			;6978
	call pon_paleta		;6979   ; Los 16 colores de HL
	call enciende		;697c   ; BIOS ENASCR
	ret			;697f
remolino_solo:		; El remolino da vueltas: una figura distinta cada segundo
	ld a,(0ccb5h)		;6980   ; su cuenta
	or a			;6983   ; es cero?
	jr z,remolino_solo_cambia		;6984
	dec a			;6986   ; uno menos
	ld (0ccb5h),a		;6987   ; su cuenta
	ret			;698a
remolino_solo_cambia:		; La siguiente de tres
	ld a,(0ccb4h)		;698b   ; OLEAJE
	or a			;698e   ; es cero?
	ret z			;698f   ; no toca
	add a,018h		;6990
	ld (0cb48h),a		;6992   ; que figura es
	ld a,001h		;6995   ; 1, para FIGURA_1
	ld (0cb47h),a		;6997   ; FIGURA_1: 1 pedida, FFh puesta
	ld a,03ch		;699a   ; 60, para su cuenta
	ld (0ccb5h),a		;699c   ; su cuenta
	ld a,(0ccb4h)		;699f   ; OLEAJE
	inc a			;69a2   ; uno mas
	ld (0ccb4h),a		;69a3   ; OLEAJE
	cp 004h		;69a6
	ret nz			;69a8
	ld a,001h		;69a9   ; 1, para OLEAJE
	ld (0ccb4h),a		;69ab   ; OLEAJE
	ret			;69ae
remolino:		; Cambia de figura cada 15 cuadros
	ld a,(0cccah)		;69af   ; REMOLINO: que dibujo
	or a			;69b2   ; es cero?
	ret z			;69b3   ; no toca
	ld a,(0cccbh)		;69b4   ; su cuenta
	inc a			;69b7   ; uno mas
	ld (0cccbh),a		;69b8   ; su cuenta
	cp 00fh		;69bb
	ret c			;69bd
	xor a			;69be   ; su cuenta, a cero
	ld (0cccbh),a		;69bf   ; su cuenta
	ld a,(0cccah)		;69c2   ; REMOLINO: que dibujo
	inc a			;69c5
	cp 008h		;69c6
	jr c,remolino_pon		;69c8
	ld a,002h		;69ca   ; 2, para REMOLINO
remolino_pon:		; La pone
	ld (0cccah),a		;69cc   ; REMOLINO: que dibujo
	ld hl,0cccch		;69cf   ; la primera de sus figuras
	add a,(hl)			;69d2
	ld (0cb48h),a		;69d3   ; que figura es
	ld a,001h		;69d6   ; 1, para FIGURA_1
	ld (0cb47h),a		;69d8   ; FIGURA_1: 1 pedida, FFh puesta
	ret			;69db
barca_cruza:		; La barca de Midori: cruza hacia la izquierda un punto cada once cuadros
	ld ix,0ccc7h		;69dc   ; BARCA que cruza
	ld a,(ix+000h)		;69e0   ; en marcha
	or a			;69e3   ; es cero?
	ret z			;69e4
	cp 002h		;69e5
	jr z,barca_cruza_mueve		;69e7
	ld (ix+000h),002h		;69e9   ; en marcha
	ld hl,06a30h		;69ed   ; la ficha: Su ficha
	ld a,001h		;69f0   ; 1, para que sprite toca
	ld (0cb7ah),a		;69f2   ; que sprite toca
	call monta_figura		;69f5   ; Lee la ficha
	call colores_figura		;69f8   ; Los colores de la figura, detras de sus numeros
	ld iy,0c814h		;69fb   ; SPRITES, desde el segundo
	ld (iy+001h),090h		;69ff   ; X
	ld (iy+005h),090h		;6a03   ; X del siguiente
	ret			;6a07
barca_cruza_mueve:		; La mueve
	inc (ix+001h)		;6a08   ; cuenta
	ld a,(ix+001h)		;6a0b   ; cuenta
	cp 00bh		;6a0e   ; vale 11?
	ret nz			;6a10
	ld (ix+001h),000h		;6a11   ; cuenta
	ld iy,0c81ch		;6a15   ; SPRITES, desde el cuarto
	ld de,00004h		;6a19
	ld b,006h		;6a1c
barca_cruza_uno:		; Un sprite mas
	dec (iy+001h)		;6a1e   ; X
	add iy,de		;6a21
	djnz barca_cruza_uno		;6a23   ; hasta acabar
	ld a,(0c81dh)		;6a25   ; la X del cuarto sprite
	cp 020h		;6a28   ; vale 32?
	ret nz			;6a2a
	ld (ix+000h),000h		;6a2b   ; en marcha
	ret			;6a2f

; ----------------------------------------------------------------------
; DATOS f_barca_midori: Su ficha y sus colores
;   0x6a30..0x6a46  (22 bytes)
DATA_f_barca_midori:
	defb 009h,006h,005h,001h,00ah,006h,0e7h,0e8h,0e9h,0eah,0ebh,0feh,000h,000h,0ech,0edh	; 6a30  ................
	defb 0eeh,0ffh,08ah,070h,004h,0ffh	; 6a40

; ----------------------------------------------------------------------
; DATOS s_puntero: Los dibujos del puntero (dos sprites de 16 x 16, el primero
;   vacio)
;   0x6a46..0x6a86  (64 bytes)
DATA_s_puntero:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6a46  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6a56  ................
	defb 020h,020h,020h,0bch,0feh,07eh,07eh,03ch,000h,000h,000h,000h,000h,000h,000h,000h	; 6a66     ..~~<........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6a76  ................

; ----------------------------------------------------------------------
; DATOS c_puntero: Sus colores de linea
;   0x6a86..0x6aa6  (32 bytes)
DATA_c_puntero:
	defb 00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh	; 6a86  ................
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 6a96  ................

; ======================================================================
; CODIGO 0x6aa6..0x6ab1  (11 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== La proteccion: el disco original tiene dos sectores que no se leen dos veces igual =====
; ----------------------------------------------------------------------
proteccion:		; La primera instruccion de MAIN.COM: comprueba el disco y escribe el resultado en 0x40A8
	call comprueba_disco		;6aa6   ; Dos intentos
	add a,0cdh		;6aa9   ; 0 + CDh = `call`; F6h + CDh = C3h, `jp`
	ld (040a8h),a		;6aab
	jp arranca		;6aae   ; sigue en el arranque

; ----------------------------------------------------------------------
; DATOS hueco_2: Dos ceros
;   0x6ab1..0x6ab3  (2 bytes)
DATA_hueco_2:
	defb 000h,000h	; 6ab1

; ======================================================================
; CODIGO 0x6ab3..0x6b3a  (135 bytes)
; ======================================================================


comprueba_disco:		; Dos intentos
	ld b,002h		;6ab3
comprueba_sumas:		; Siete sectores: el 1.413 y del 1.416 al 1.421
	push bc			;6ab5
	ld b,007h		;6ab6
	ld l,085h		;6ab8   ; sector 0x0500 + 85h = 1.413
comprueba_suma:		; Lee uno
	push bc			;6aba
	push hl			;6abb
	ld de,06b61h		;6abc
	push de			;6abf
	call lee_sector		;6ac0   ; Un sector, por MSX-DOS
	pop de			;6ac3
	ld bc,00200h		;6ac4
	xor a			;6ac7
	ld h,a			;6ac8
comprueba_suma_byte:		; La suma: XOR de los 512 bytes
	ld a,(de)			;6ac9
	xor h			;6aca
	ld h,a			;6acb
	inc de			;6acc
	dec bc			;6acd
	ld a,b			;6ace
	or c			;6acf
	jr nz,comprueba_suma_byte		;6ad0
	ld d,h			;6ad2
	pop hl			;6ad3
	ld e,l			;6ad4
	ld a,l			;6ad5
	sub 085h		;6ad6
	ld c,a			;6ad8
	ld b,000h		;6ad9   ; el numero, en 16 bits
	ld hl,06b58h		;6adb   ; Las sumas de los sectores 1
	add hl,bc			;6ade   ; la entrada que toca
	ld a,(hl)			;6adf   ; la que tiene que dar
	xor d			;6ae0
	ld l,e			;6ae1
	pop bc			;6ae2
	jr nz,comprueba_mal		;6ae3
	inc l			;6ae5
	ld a,l			;6ae6
	cp 086h		;6ae7   ; el 1.414 y el 1.415 se saltan: son los que cambian
	jr nz,comprueba_siguiente		;6ae9
	inc l			;6aeb
	inc l			;6aec
comprueba_siguiente:		; El siguiente sector
	djnz comprueba_suma		;6aed   ; hasta acabar
	ld l,086h		;6aef   ; ahora, el 1.414 dos veces...
	call comprueba_cambia		;6af1   ; Lee ocho veces mas el sector
	jr c,comprueba_otra_vez		;6af4
	inc l			;6af6
	call comprueba_cambia		;6af7   ; Lee ocho veces mas el sector
comprueba_otra_vez:		; Si no, otro intento
	pop bc			;6afa
	or a			;6afb
	jr z,comprueba_sale		;6afc
	djnz comprueba_sumas		;6afe   ; hasta acabar
comprueba_sale:		; A = 0: disco bueno
	ret			;6b00
comprueba_mal:		; F6h: disco copiado
	ld a,0f6h		;6b01
	jr comprueba_otra_vez		;6b03
comprueba_cambia:		; Lee ocho veces mas el sector y mira si alguna sale distinta
	ld de,06b61h		;6b05
	push hl			;6b08
	push de			;6b09
	call lee_sector		;6b0a   ; Un sector, por MSX-DOS
	pop de			;6b0d
	ld bc,00200h		;6b0e
	ex de,hl			;6b11
	add hl,bc			;6b12
	ex de,hl			;6b13
	ld b,008h		;6b14
	pop hl			;6b16
comprueba_cambia_otra:		; Una lectura mas
	push bc			;6b17
	push hl			;6b18
	push de			;6b19
	call lee_sector		;6b1a   ; Un sector, por MSX-DOS
	call compara_sector		;6b1d   ; Compara las dos lecturas
	pop de			;6b20
	pop hl			;6b21
	pop bc			;6b22
	jr nc,comprueba_cambia_si		;6b23
	djnz comprueba_cambia_otra		;6b25   ; las ocho iguales: es una copia
	scf			;6b27
	ld a,0f6h		;6b28
	ret			;6b2a
comprueba_cambia_si:		; Ha cambiado: es el original
	xor a			;6b2b
	ret			;6b2c
compara_sector:		; Compara las dos lecturas
	ld hl,06b61h		;6b2d
	ld de,06d61h		;6b30
	ld bc,00200h		;6b33
	ld a,(de)			;6b36
	cp (hl)			;6b37
	jr $+11		;6b38   ; en este volcado el salto es fijo (`jr`): da siempre por bueno el disco

; ----------------------------------------------------------------------
; DATOS resto_compara (tramo): El bucle que comparaba los 512 bytes: ya no se
;   llega a el
;   0x6b3a..0x6b43  (9 bytes)  de 0x6b39..0x6b43 (10 bytes)
DATA_resto_compara_6B3A:
	defb 023h,013h,00bh,078h,0b1h,020h,0f5h,037h,0c9h	; 6b3a  #..x. .7.

; ======================================================================
; CODIGO 0x6b43..0x6b58  (21 bytes)
; ======================================================================


compara_sector_bien:		; Como si fueran distintas
	xor a			;6b43
	ret			;6b44
lee_sector:		; Un sector, por MSX-DOS (funcion 2Fh)
	ld c,01ah		;6b45   ; funcion 1Ah: a donde se lee
	push hl			;6b47
	call 00005h		;6b48   ; BDOS: a donde lee
	pop hl			;6b4b
	ld c,02fh		;6b4c   ; la funcion del BDOS
	ld e,l			;6b4e
	ld d,005h		;6b4f
	ld hl,00100h		;6b51   ; la unidad de ahora, un sector
	call 00005h		;6b54   ; BDOS: lee sectores
	ret			;6b57

; ----------------------------------------------------------------------
; DATOS t_sumas: Las sumas de los sectores 1.413 a 1.420, y la del 1.421 es el
;   primer byte del bufer
;   0x6b58..0x6b60  (8 bytes)
DATA_t_sumas:
	defb 001h,000h,000h,0deh,047h,000h,01eh,0d8h	; 6b58  ....G...

; ----------------------------------------------------------------------
; DATOS bufer: Aqui empieza la zona de lectura; lo que hay es basura del
;   ensamblado
;   0x6b60..0x6b70  (16 bytes)
DATA_bufer:
	defb 012h,03fh,03ah,0cch,03eh,0b7h,0c4h,0bbh,01eh,018h,0ech,02ah,0b2h,03fh,019h,03ah	; 6b60  .?:.>......*.?.:
