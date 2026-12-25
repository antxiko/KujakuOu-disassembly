; ==========================================================================
; Kujaku Ou (Pony Canyon, 1988) para MSX2: FILINT.COM: la carga de los ficheros de cada etapa
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x03900


; ======================================================================
; CODIGO 0x3900..0x39d8  (216 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== El disco: que ficheros lleva cada etapa, y donde va cada uno =====
; ----------------------------------------------------------------------
p_carga_etapa:		; Carga los ficheros de la etapa
	jp carga_etapa		;3900
p_graba:		; Graba la partida
	jp graba_partida		;3903
p_lee_partida:		; Lee la partida
	jp lee_partida		;3906
carga_etapa:		; Los de la lista de la etapa; al continuar una partida, tambien STDATA.COM
	di			;3909   ; que nadie toque el VDP mientras tanto
	ld a,(0c805h)		;390a   ; ETAPA
	ld l,a			;390d
	ld h,000h		;390e   ; el numero, en 16 bits
	add hl,hl			;3910   ; dos bytes por etapa
	ld de,039f8h		;3911   ; La lista de cada etapa
	add hl,de			;3914   ; la entrada que toca
	ld e,(hl)			;3915
	inc hl			;3916
	ld d,(hl)			;3917
	ex de,hl			;3918   ; la direccion de la tabla
	call carga_lista		;3919   ; Los ficheros de la lista HL, de once en once bytes, hasta un FFh
	ld a,(0c80ah)		;391c   ; CONTINUAR: se ha elegido la partida guardada
	or a			;391f   ; es cero?
	jp z,carga_etapa_sale		;3920
	ld a,(0c805h)		;3923   ; en la 3 ya va en su lista
	cp 003h		;3926
	jp z,carga_etapa_sale		;3928
	cp 008h		;392b   ; y en las dos ultimas no hace falta
	jp nc,carga_etapa_sale		;392d
	ld hl,03bf2h		;3930
	call carga_lista		;3933   ; Los ficheros de la lista HL, de once en once bytes, hasta un FFh
carga_etapa_sale:		; Hecho
	ei			;3936   ; ya se puede interrumpir
	ret			;3937
carga_lista:		; Los ficheros de la lista HL, de once en once bytes, hasta un FFh
	ld a,(hl)			;3938
	cp 0ffh		;3939
	jp z,carga_lista_fin		;393b
	call borra_nombre		;393e   ; Ocho espacios en el nombre
	push hl			;3941
	ld a,(hl)			;3942
	bit 4,a		;3943   ; bit 4: a la RAM
	jr z,carga_lista_vram		;3945
	inc hl			;3947
	push hl			;3948
	ld de,039e5h		;3949
	ld bc,00008h		;394c   ; el nombre, ocho letras
	ldir		;394f   ; la copia
	pop hl			;3951
	ld de,00008h		;3952
	add hl,de			;3955
	ld e,(hl)			;3956   ; la direccion
	inc hl			;3957
	ld d,(hl)			;3958
	ld a,000h		;3959   ; 0, para PAGINA
	ld (0ccf9h),a		;395b   ; PAGINA: la mitad de la VRAM
	ld a,040h		;395e   ; 64, para 40h
	ld (0ccfah),a		;3960   ; 40h: para escribir
	ld hl,039e4h		;3963   ; el fichero: El nombre del fichero que toca
	call carga_ram		;3966   ; Lee el fichero HL en DE
	jp carga_lista_otro		;3969
carga_lista_vram:		; A la VRAM: el mismo byte dice la mitad de los 128 KB (0 o 4)
	ld (0ccf9h),a		;396c   ; PAGINA: la mitad de la VRAM
	ld a,040h		;396f   ; 64, para 40h
	ld (0ccfah),a		;3971   ; 40h: para escribir
	inc hl			;3974
	push hl			;3975
	ld de,039e5h		;3976
	ld bc,00008h		;3979
	ldir		;397c   ; la copia
	pop hl			;397e
	ld de,00008h		;397f   ; a donde
	add hl,de			;3982   ; la entrada que toca
	ld e,(hl)			;3983
	inc hl			;3984
	ld d,(hl)			;3985
	ld hl,039e4h		;3986   ; el fichero: El nombre del fichero que toca
	call carga_vram		;3989   ; Lee el fichero HL en la VRAM, de 1 KB en 1 KB
carga_lista_otro:		; El siguiente
	pop hl			;398c
	ld de,0000bh		;398d
	add hl,de			;3990
	jp carga_lista		;3991
carga_lista_fin:		; La etapa ya esta cargada
	ld a,001h		;3994   ; 1, para CARGADA
	ld (0c806h),a		;3996   ; CARGADA: la etapa esta en memoria
	xor a			;3999   ; EN_MARCHA, a cero
	ld (0c807h),a		;399a   ; EN_MARCHA: la etapa ya ha empezado
	ld (0c808h),a		;399d   ; sin uso conocido
	ret			;39a0
borra_nombre:		; Ocho espacios en el nombre
	push hl			;39a1
	push de			;39a2
	push bc			;39a3
	ld hl,039f0h		;39a4   ; Ocho espacios
	ld de,039e5h		;39a7
	ld bc,00008h		;39aa
	ldir		;39ad   ; la copia
	pop bc			;39af
	pop de			;39b0
	pop hl			;39b1
	ret			;39b2
graba_partida:		; SVDATA.COM: 128 bytes desde FASE
	di			;39b3   ; que nadie toque el VDP mientras tanto
	ld hl,039d8h		;39b4   ; el fichero: "SVDATA
	ld de,0cb98h		;39b7   ; de donde
	ld bc,00080h		;39ba   ; cuantos bytes 128
	call graba		;39bd   ; Graba 128 bytes de DE en el fichero HL
	ei			;39c0   ; ya se puede interrumpir
	ret			;39c1
lee_partida:		; Lo contrario
	di			;39c2   ; que nadie toque el VDP mientras tanto
	ld a,000h		;39c3   ; 0, para PAGINA
	ld (0ccf9h),a		;39c5   ; PAGINA: la mitad de la VRAM
	ld a,040h		;39c8   ; 64, para 40h
	ld (0ccfah),a		;39ca   ; 40h: para escribir
	ld hl,039d8h		;39cd   ; el fichero: "SVDATA
	ld de,0cb98h		;39d0   ; a donde
	call carga_ram		;39d3   ; Lee el fichero HL en DE
	ei			;39d6   ; ya se puede interrumpir
	ret			;39d7

; ----------------------------------------------------------------------
; DATOS f_svdata: "SVDATA.COM", como lo quiere el BDOS
;   0x39d8..0x39e4  (12 bytes)
DATA_f_svdata:
	defb 000h,053h,056h,044h,041h,054h,041h,020h,020h,043h,04fh,04dh	; 39d8  .SVDATA  COM

; ----------------------------------------------------------------------
; DATOS f_nombre: El nombre del fichero que toca
;   0x39e4..0x39f0  (12 bytes)
DATA_f_nombre:
	defb 000h,020h,020h,020h,020h,020h,020h,020h,020h,043h,04fh,04dh	; 39e4  .        COM

; ----------------------------------------------------------------------
; DATOS f_espacios: Ocho espacios
;   0x39f0..0x39f8  (8 bytes)
DATA_f_espacios:
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; 39f0          

; ----------------------------------------------------------------------
; DATOS t_etapas: La lista de cada etapa
;   0x39f8..0x3a0e  (22 bytes)
DATA_t_etapas:
	defw 03a0eh	; 39f8  -> DATA_listas
	defw 03a3bh	; 39fa
	defw 03a73h	; 39fc
	defw 03a8ah	; 39fe
	defw 03ac2h	; 3a00
	defw 03aefh	; 3a02
	defw 03b1ch	; 3a04
	defw 03b49h	; 3a06
	defw 03b76h	; 3a08
	defw 03baeh	; 3a0a
	defw 03bd0h	; 3a0c

; ----------------------------------------------------------------------
; DATOS listas: Las once listas y la de STDATA.COM: destino, nombre y
;   direccion
;   0x3a0e..0x3bfe  (496 bytes)
DATA_listas:
	defb 010h,04dh,043h,044h,041h,054h,041h,020h,020h,000h,078h,010h,054h,049h,053h,04fh	; 3a0e  .MCDATA  .x.TISO
	defb 046h,054h,020h,020h,000h,010h,000h,041h,053h,044h,041h,054h,041h,020h,020h,000h	; 3a1e  FT  ...ASDATA  .
	defb 0c0h,004h,054h,049h,044h,041h,054h,041h,020h,020h,000h,000h,0ffh,010h,04dh,050h	; 3a2e  ..TIDATA  ....MP
	defb 044h,041h,054h,031h,020h,020h,000h,004h,010h,053h,054h,044h,041h,054h,041h,020h	; 3a3e  DAT1  ...STDATA 
	defb 020h,000h,01dh,000h,056h,053h,044h,041h,054h,031h,020h,020h,080h,076h,004h,053h	; 3a4e   ...VSDAT1  .v.S
	defb 052h,044h,041h,054h,031h,020h,020h,000h,000h,004h,04bh,04dh,044h,041h,054h,031h	; 3a5e  RDAT1  ...KMDAT1
	defb 020h,020h,000h,060h,0ffh,010h,053h,049h,053h,04fh,046h,054h,020h,020h,000h,010h	; 3a6e    .`..SISOFT  ..
	defb 004h,053h,049h,044h,041h,054h,041h,020h,020h,000h,000h,0ffh,010h,04dh,050h,044h	; 3a7e  .SIDATA  ....MPD
	defb 041h,054h,032h,020h,020h,000h,004h,010h,053h,054h,044h,041h,054h,041h,020h,020h	; 3a8e  AT2  ...STDATA  
	defb 000h,01dh,000h,056h,053h,044h,041h,054h,032h,020h,020h,080h,076h,004h,053h,052h	; 3a9e  ...VSDAT2  .v.SR
	defb 044h,041h,054h,032h,020h,020h,000h,000h,004h,04bh,04dh,044h,041h,054h,032h,020h	; 3aae  DAT2  ...KMDAT2 
	defb 020h,000h,060h,0ffh,010h,04dh,050h,044h,041h,054h,033h,020h,020h,000h,004h,000h	; 3abe   .`..MPDAT3  ...
	defb 056h,053h,044h,041h,054h,033h,020h,020h,080h,076h,004h,053h,052h,044h,041h,054h	; 3ace  VSDAT3  .v.SRDAT
	defb 033h,020h,020h,000h,000h,004h,04bh,04dh,044h,041h,054h,033h,020h,020h,000h,060h	; 3ade  3  ...KMDAT3  .`
	defb 0ffh,010h,04dh,050h,044h,041h,054h,034h,020h,020h,000h,004h,000h,056h,053h,044h	; 3aee  ..MPDAT4  ...VSD
	defb 041h,054h,034h,020h,020h,080h,076h,004h,053h,052h,044h,041h,054h,034h,020h,020h	; 3afe  AT4  .v.SRDAT4  
	defb 000h,000h,004h,04bh,04dh,044h,041h,054h,034h,020h,020h,000h,060h,0ffh,010h,04dh	; 3b0e  ...KMDAT4  .`..M
	defb 050h,044h,041h,054h,035h,020h,020h,000h,004h,000h,056h,053h,044h,041h,054h,035h	; 3b1e  PDAT5  ...VSDAT5
	defb 020h,020h,080h,076h,004h,053h,052h,044h,041h,054h,035h,020h,020h,000h,000h,004h	; 3b2e    .v.SRDAT5  ...
	defb 04bh,04dh,044h,041h,054h,035h,020h,020h,000h,060h,0ffh,010h,04dh,050h,044h,041h	; 3b3e  KMDAT5  .`..MPDA
	defb 054h,036h,020h,020h,000h,004h,000h,056h,053h,044h,041h,054h,036h,020h,020h,080h	; 3b4e  T6  ...VSDAT6  .
	defb 076h,004h,053h,052h,044h,041h,054h,036h,020h,020h,000h,000h,004h,04bh,04dh,044h	; 3b5e  v.SRDAT6  ...KMD
	defb 041h,054h,036h,020h,020h,000h,060h,0ffh,010h,04dh,050h,044h,041h,054h,037h,020h	; 3b6e  AT6  .`..MPDAT7 
	defb 020h,000h,004h,010h,053h,054h,044h,041h,054h,041h,020h,020h,000h,01dh,000h,056h	; 3b7e   ...STDATA  ...V
	defb 053h,044h,041h,054h,037h,020h,020h,080h,076h,004h,053h,052h,044h,041h,054h,037h	; 3b8e  SDAT7  .v.SRDAT7
	defb 020h,020h,000h,000h,004h,04bh,04dh,044h,041h,054h,037h,020h,020h,000h,060h,0ffh	; 3b9e    ...KMDAT7  .`.
	defb 010h,04dh,038h,053h,04fh,046h,054h,020h,020h,000h,010h,010h,04ah,04bh,044h,041h	; 3bae  .M8SOFT  ...JKDA
	defb 054h,041h,020h,020h,000h,030h,004h,04dh,038h,044h,041h,054h,041h,020h,020h,000h	; 3bbe  TA  .0.M8DATA  .
	defb 000h,0ffh,010h,045h,044h,053h,04fh,046h,054h,020h,020h,000h,004h,010h,04dh,04ah	; 3bce  ...EDSOFT  ...MJ
	defb 044h,041h,054h,041h,020h,020h,000h,029h,004h,045h,044h,044h,041h,054h,041h,020h	; 3bde  DATA  .).EDDATA 
	defb 020h,000h,000h,0ffh,010h,053h,054h,044h,041h,054h,041h,020h,020h,000h,01dh,0ffh	; 3bee   ....STDATA  ...

; ======================================================================
; CODIGO 0x3bfe..0x3c84  (134 bytes)
; ======================================================================


abre:		; Abre el fichero (BDOS 0Fh)
	push hl			;3bfe
	push de			;3bff
	push bc			;3c00
	call prepara_fcb		;3c01   ; Copia el nombre al FCB de 0x005C
	ld de,0005ch		;3c04   ; el FCB
	ld c,00fh		;3c07   ; la funcion del BDOS
	call 00005h		;3c09   ; BDOS: abre
	di			;3c0c   ; que nadie toque el VDP mientras tanto
	pop bc			;3c0d
	pop de			;3c0e
	pop hl			;3c0f
	or a			;3c10
	ret			;3c11
a_cero:		; Desde el principio, en bloques de 256
	ld hl,00100h		;3c12   ; para FCB
	ld (0006ah),hl		;3c15   ; FCB: tamanio del registro
	ld hl,00000h		;3c18   ; para FCB
	ld (0007dh),a		;3c1b   ; A vale 0 aqui
	ld (0007fh),a		;3c1e   ; FCB: registro directo, lo alto
	ret			;3c21
crea:		; Copia de la de COMMAND.COM. No la llama nadie: la que se usa es crea_si_puede
	push hl			;3c22
	push de			;3c23
	push bc			;3c24
	call prepara_fcb		;3c25   ; Copia el nombre al FCB de 0x005C
	ld de,0005ch		;3c28   ; el FCB
	ld c,011h		;3c2b   ; la funcion del BDOS
	call 00005h		;3c2d   ; BDOS: busca el primero
	di			;3c30   ; que nadie toque el VDP mientras tanto
	or a			;3c31
	jr nz,crea_ya		;3c32
crea_borra:		; Borra otro
	ld de,0005ch		;3c34   ; el FCB
	ld c,013h		;3c37   ; la funcion del BDOS
	call 00005h		;3c39   ; BDOS: borra
	di			;3c3c   ; que nadie toque el VDP mientras tanto
	or a			;3c3d
	jr nz,crea_borra		;3c3e
crea_ya:		; Crea
	ld de,0005ch		;3c40   ; el FCB
	ld c,016h		;3c43   ; la funcion del BDOS
	call 00005h		;3c45   ; BDOS: crea
	di			;3c48   ; que nadie toque el VDP mientras tanto
	pop bc			;3c49
	pop de			;3c4a
	pop hl			;3c4b
	or a			;3c4c
	ret			;3c4d
prepara_fcb:		; Copia el nombre al FCB de 0x005C
	ld de,0005ch		;3c4e   ; el FCB
	ld bc,0000ch		;3c51
	ldir		;3c54   ; la copia
	xor a			;3c56   ; FCB, a cero
	ld (0007ch),a		;3c57   ; FCB: registro
	ld (00068h),a		;3c5a   ; FCB: bloque
	ret			;3c5d
zona_disco:		; A donde lee el disco (BDOS 1Ah)
	push hl			;3c5e
	push de			;3c5f
	push bc			;3c60
	ld c,01ah		;3c61   ; la funcion del BDOS
	call 00005h		;3c63   ; BDOS: a donde lee
	di			;3c66   ; que nadie toque el VDP mientras tanto
	pop bc			;3c67
	pop de			;3c68
	pop hl			;3c69
	ret			;3c6a
carga_ram:		; Lee el fichero HL en DE
	call abre		;3c6b   ; Abre el fichero
	jr nz,$+93		;3c6e
	call a_cero		;3c70   ; Desde el principio, en bloques de 256
	call zona_disco		;3c73   ; A donde lee el disco
	ld de,0005ch		;3c76   ; el FCB
	ld hl,000ffh		;3c79
	ld c,027h		;3c7c   ; la funcion del BDOS
	call 00005h		;3c7e   ; BDOS: lee bloques
	di			;3c81   ; que nadie toque el VDP mientras tanto
	jr $+76		;3c82

; ----------------------------------------------------------------------
; DATOS hueco: Tres ceros
;   0x3c84..0x3c87  (3 bytes)
DATA_hueco:
	defb 000h,000h,000h	; 3c84

; ======================================================================
; CODIGO 0x3c87..0x3cd0  (73 bytes)
; ======================================================================


cierra:		; Cierra el fichero, sin perder el resultado
	push af			;3c87
	ld de,0005ch		;3c88   ; el FCB
	ld c,010h		;3c8b   ; la funcion del BDOS
	call 00005h		;3c8d   ; BDOS: cierra
	di			;3c90   ; que nadie toque el VDP mientras tanto
	pop af			;3c91
	ret			;3c92
carga_vram:		; Lee el fichero HL en la VRAM, de 1 KB en 1 KB
	call abre		;3c93   ; Abre el fichero
	jr nz,sale		;3c96
	call a_cero		;3c98   ; Desde el principio, en bloques de 256
	push de			;3c9b
	ld de,0cf00h		;3c9c   ; 1 KB por donde pasa lo que va a la VRAM
	call zona_disco		;3c9f   ; A donde lee el disco
	pop de			;3ca2
carga_vram_trozo:		; Un trozo mas
	push de			;3ca3
	ld de,0005ch		;3ca4   ; el FCB
	ld hl,00004h		;3ca7
	ld c,027h		;3caa   ; la funcion del BDOS
	call 00005h		;3cac   ; BDOS: lee bloques
	di			;3caf   ; que nadie toque el VDP mientras tanto
	pop de			;3cb0
	push af			;3cb1
	ld b,l			;3cb2
	ld c,000h		;3cb3
	ld a,c			;3cb5
	or b			;3cb6
	jr z,carga_vram_fin		;3cb7
	ld hl,0cf00h		;3cb9   ; de donde
	push bc			;3cbc
	push de			;3cbd
	call a_vram		;3cbe   ; BC bytes de HL a la VRAM en DE
	pop hl			;3cc1
	pop de			;3cc2
	add hl,de			;3cc3
	ex de,hl			;3cc4
carga_vram_fin:		; Se acabo?
	pop af			;3cc5
	or a			;3cc6
	jr nz,leido		;3cc7
	jr carga_vram_trozo		;3cc9
sale:		; Cierra. Aqui ya no se escribe ningun mensaje: tampoco si el fichero no esta
	jp cierra		;3ccb
leido:		; A cerrar
	jr sale		;3cce

; ----------------------------------------------------------------------
; DATOS saltos_viejos: Dos `jr` a cerrar, donde estaban los otros mensajes
;   0x3cd0..0x3cd4  (4 bytes)
DATA_saltos_viejos:
	defb 018h,0f9h,018h,0f7h	; 3cd0

; ----------------------------------------------------------------------
; DATOS mensajes_viejos: "File Not Find", "File Read End", "File Write Error"
;   y "File Written": ya no los escribe nadie
;   0x3cd4..0x3d0e  (58 bytes)
DATA_mensajes_viejos:
	defb 046h,069h,06ch,065h,020h,04eh,06fh,074h,020h,046h,069h,06eh,064h,024h,046h,069h	; 3cd4  File Not Find$Fi
	defb 06ch,065h,020h,052h,065h,061h,064h,020h,045h,06eh,064h,024h,046h,069h,06ch,065h	; 3ce4  le Read End$File
	defb 020h,057h,072h,069h,074h,065h,020h,045h,072h,072h,06fh,072h,024h,046h,069h,06ch	; 3cf4   Write Error$Fil
	defb 065h,020h,057h,072h,069h,074h,074h,065h,06eh,024h	; 3d04  e Written$

; ======================================================================
; CODIGO 0x3d0e..0x3de0  (210 bytes)
; ======================================================================


graba:		; Graba 128 bytes de DE en el fichero HL
	push de			;3d0e
	ld de,00080h		;3d0f   ; la zona del disco
	call zona_disco		;3d12   ; A donde lee el disco
	pop de			;3d15
	call crea_si_puede		;3d16   ; A = 0 si el disco deja
	jr nz,graba_mal		;3d19
	ex de,hl			;3d1b
	ld de,00080h		;3d1c   ; la zona del disco
	ld bc,00080h		;3d1f   ; la zona del disco
	ldir		;3d22   ; la copia
	ld de,0005ch		;3d24   ; el FCB
	ld c,015h		;3d27   ; la funcion del BDOS
	call 00005h		;3d29   ; BDOS: graba
	di			;3d2c   ; que nadie toque el VDP mientras tanto
	xor a			;3d2d
	jp cierra		;3d2e
graba_mal:		; 1: protegido
	ld a,001h		;3d31
	ret			;3d33
a_vram:		; BC bytes de HL a la VRAM en DE
	push hl			;3d34
	push bc			;3d35
	ex de,hl			;3d36
	call direccion_vram		;3d37   ; Prepara la direccion HL de la VRAM
	pop bc			;3d3a
	pop hl			;3d3b
a_vram_byte:		; Uno mas
	push bc			;3d3c
	ld a,(0ccfbh)		;3d3d   ; puerto de datos del VDP
	ld c,a			;3d40
	ld a,(hl)			;3d41
	out (c),a		;3d42
	pop bc			;3d44
	inc hl			;3d45
	dec bc			;3d46
	ld a,b			;3d47
	or c			;3d48
	jr nz,a_vram_byte		;3d49
	ret			;3d4b
direccion_vram:		; Prepara la direccion HL de la VRAM
	push hl			;3d4c
	ld a,h			;3d4d
	srl a		;3d4e
	srl a		;3d50
	srl a		;3d52
	srl a		;3d54
	srl a		;3d56
	srl a		;3d58
	ld b,a			;3d5a   ; el valor
	ld a,(0ccf9h)		;3d5b   ; PAGINA: la mitad de la VRAM
	or b			;3d5e
	ld b,a			;3d5f   ; el valor
	ld c,00eh		;3d60   ; el registro del VDP 14
	call registro_bios		;3d62   ; BIOS WRTVDP
	pop hl			;3d65
	push hl			;3d66
	push bc			;3d67
	ld a,(0ccfch)		;3d68   ; puerto de direccion y registros
	ld c,a			;3d6b
	ld a,l			;3d6c
	out (c),a		;3d6d
	pop bc			;3d6f
	pop hl			;3d70
	ld a,h			;3d71
	and 03fh		;3d72
	ld b,a			;3d74
	ld a,(0ccfch)		;3d75   ; puerto de direccion y registros
	ld c,a			;3d78
	ld a,(0ccfah)		;3d79   ; 40h: para escribir
	or b			;3d7c
	out (c),a		;3d7d
	ret			;3d7f
registro_bios:		; BIOS WRTVDP
	ld ix,00047h		;3d80
	ld iy,(0fcc0h)		;3d84   ; la ranura de la BIOS, en la mitad alta de IY
	jp 0001ch		;3d88   ; BIOS CALSLT - Executes inter-slot call | BIOS CALSLT: llama a una rutina de otra ranura
bdos_con_red:		; Llama al BDOS con un gancho para los errores de disco (0xF323), para no quedarse en "Write protect"
	push hl			;3d8b
	ld hl,(0f323h)		;3d8c   ; gancho de errores de disco del BDOS
	ld (03de4h),hl		;3d8f   ; El gancho que habia
	ld hl,03de0h		;3d92   ; La direccion 0x3DA8, para 0xF323
	ld (0f323h),hl		;3d95   ; gancho de errores de disco del BDOS
	ld hl,03de6h		;3d98   ; El error
	ld (hl),000h		;3d9b
	pop hl			;3d9d
	ld (03de2h),sp		;3d9e   ; la pila, para volver desde el error
	call 00005h		;3da2
	di			;3da5   ; que nadie toque el VDP mientras tanto
	jr bdos_con_red_sale		;3da6   ; sin error
bdos_error:		; Aqui llega el BDOS con un error de disco: repone la pila y apunta cual
	ld sp,(03de2h)		;3da8   ; La pila
	ld a,c			;3dac
	ld (03de6h),a		;3dad   ; El error
bdos_con_red_sale:		; Repone el gancho
	push hl			;3db0
	ld hl,(03de4h)		;3db1   ; El gancho que habia
	ld (0f323h),hl		;3db4   ; gancho de errores de disco del BDOS
	pop hl			;3db7
	ret			;3db8
crea_si_puede:		; Borra la partida anterior con el gancho puesto; si falla, no crea
	push hl			;3db9
	push de			;3dba
	push bc			;3dbb
	call prepara_fcb		;3dbc   ; Copia el nombre al FCB de 0x005C
	ld de,0005ch		;3dbf   ; el FCB
	ld c,013h		;3dc2
	call bdos_con_red		;3dc4   ; Llama al BDOS con un gancho para los errores de disco
	ld a,(03de6h)		;3dc7   ; El error
	or a			;3dca   ; es cero?
	jp nz,crea_no		;3dcb
	ld de,0005ch		;3dce   ; el FCB
	ld c,016h		;3dd1   ; la funcion del BDOS
	call 00005h		;3dd3   ; BDOS: crea
	di			;3dd6   ; que nadie toque el VDP mientras tanto
	pop bc			;3dd7
	pop de			;3dd8
	pop hl			;3dd9
	or a			;3dda
	ret			;3ddb
crea_no:		; Hay error
	pop bc			;3ddc
	pop de			;3ddd
	pop hl			;3dde
	ret			;3ddf

; ----------------------------------------------------------------------
; DATOS gancho_disco: La direccion 0x3DA8, para 0xF323
;   0x3de0..0x3de2  (2 bytes)
DATA_gancho_disco:
	defb 0a8h,03dh	; 3de0

; ----------------------------------------------------------------------
; DATOS pila_guardada: La pila
;   0x3de2..0x3de4  (2 bytes)
DATA_pila_guardada:
	defb 000h,000h	; 3de2

; ----------------------------------------------------------------------
; DATOS gancho_viejo: El gancho que habia
;   0x3de4..0x3de6  (2 bytes)
DATA_gancho_viejo:
	defb 000h,000h	; 3de4

; ----------------------------------------------------------------------
; DATOS error_disco: El error
;   0x3de6..0x3de7  (1 bytes)
DATA_error_disco:
	defb 000h	; 3de6
