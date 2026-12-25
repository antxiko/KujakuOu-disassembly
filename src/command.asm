; ==========================================================================
; Kujaku Ou (Pony Canyon, 1988) para MSX2: COMMAND.COM: el arranque
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x00100


; ======================================================================
; CODIGO 0x0100..0x0140  (64 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== El arranque: MSX-DOS carga este fichero en vez de su interprete de ordenes =====
; ----------------------------------------------------------------------
empieza:		; Carga el programa principal y salta a el
	nop			;0100
	nop			;0101
	nop			;0102
	di			;0103   ; que nadie toque el VDP mientras tanto
	im 1		;0104
	ld sp,(00006h)		;0106   ; la pila, debajo del BDOS
	ld ix,00041h		;010a   ; BIOS DISSCR: con la pantalla apagada
	ld iy,(0fcc0h)		;010e   ; la ranura de la BIOS, en la mitad alta de IY
	call 0001ch		;0112   ; BIOS CALSLT - Executes inter-slot call | BIOS CALSLT: llama a una rutina de otra ranura
	call puertos		;0115   ; En que puertos esta el VDP, para leer
	ld hl,00140h		;0118   ; MAIN.COM, a 0x4000
	ld de,04000h		;011b   ; a donde
	call carga_ram		;011e   ; Lee el fichero HL en DE
	ld hl,0014ch		;0121   ; FILINT.COM, a 0x3900
	ld de,03900h		;0124   ; a donde
	call carga_ram		;0127   ; Lee el fichero HL en DE
	ld a,004h		;012a   ; la mitad alta de la VRAM
	ld (00346h),a		;012c   ; Mitad de la VRAM, leer o escribir
	ld a,040h		;012f   ; escribir
	ld (00347h),a		;0131
	ld hl,00158h		;0134   ; BSDATA.COM, a 0x1C000 de la VRAM: las letras y el retrato
	ld de,0c000h		;0137   ; a donde
	call carga_vram		;013a   ; Lee el fichero HL en la VRAM, en DE, de 1 KB en 1 KB
	jp 06aa6h		;013d   ; MAIN.COM, por la comprobacion del disco

; ----------------------------------------------------------------------
; DATOS f_main: "MAIN.COM", como lo quiere el BDOS: unidad, nombre y extension
;   0x0140..0x014c  (12 bytes)
DATA_f_main:
	defb 000h,04dh,041h,049h,04eh,020h,020h,020h,020h,043h,04fh,04dh	; 0140  .MAIN    COM

; ----------------------------------------------------------------------
; DATOS f_filint: "FILINT.COM"
;   0x014c..0x0158  (12 bytes)
DATA_f_filint:
	defb 000h,046h,049h,04ch,049h,04eh,054h,020h,020h,043h,04fh,04dh	; 014c  .FILINT  COM

; ----------------------------------------------------------------------
; DATOS f_bsdata: "BSDATA.COM"
;   0x0158..0x0164  (12 bytes)
DATA_f_bsdata:
	defb 000h,042h,053h,044h,041h,054h,041h,020h,020h,043h,04fh,04dh	; 0158  .BSDATA  COM

; ======================================================================
; CODIGO 0x0164..0x021b  (183 bytes)
; ======================================================================


puertos:		; En que puertos esta el VDP, para leer y para escribir (0x0006 y 0x0007 de la BIOS)
	ld a,(0fcc1h)		;0164   ; la ranura de la BIOS
	ld hl,00006h		;0167
	ld ix,0000ch		;016a
	ld iy,(0fcc0h)		;016e   ; la ranura de la BIOS, en la mitad alta de IY
	call 0001ch		;0172   ; BIOS CALSLT - Executes inter-slot call | RDSLT
	ld (00348h),a		;0175   ; de lectura: datos...
	inc a			;0178
	ld (00349h),a		;0179   ; ...y estado
	ld a,(0fcc1h)		;017c   ; EXPTBL: la ranura de la BIOS
	ld hl,00007h		;017f
	ld ix,0000ch		;0182
	ld iy,(0fcc0h)		;0186   ; la ranura de la BIOS, en la mitad alta de IY
	call 0001ch		;018a   ; BIOS CALSLT - Executes inter-slot call | BIOS CALSLT: llama a una rutina de otra ranura
	ld (0034ah),a		;018d   ; de escritura: datos...
	inc a			;0190
	ld (0034bh),a		;0191   ; ...direccion y registros...
	inc a			;0194
	ld (0034ch),a		;0195   ; ...paleta...
	inc a			;0198
	ld (0034dh),a		;0199   ; ...y registros seguidos
	ret			;019c
abre:		; Abre el fichero HL (BDOS 0Fh)
	push hl			;019d
	push de			;019e
	push bc			;019f
	call prepara_fcb		;01a0   ; Copia el nombre al FCB de 0x005C
	ld de,0005ch		;01a3   ; el FCB
	ld c,00fh		;01a6   ; la funcion del BDOS
	call 00005h		;01a8   ; BDOS: abre
	pop bc			;01ab
	pop de			;01ac
	pop hl			;01ad
	or a			;01ae
	ret			;01af
a_cero:		; Bloques de 256 bytes, desde el principio del fichero
	ld hl,00100h		;01b0   ; para FCB
	ld (0006ah),hl		;01b3   ; tamanio del registro del FCB
	ld hl,00000h		;01b6   ; para FCB
	ld (0007dh),a		;01b9   ; A vale 0 aqui: el fichero, desde el principio
	ld (0007fh),a		;01bc   ; FCB: registro directo, lo alto
	ret			;01bf
crea:		; Borra los que haya con ese nombre y crea el fichero (BDOS 11h, 13h y 16h). Solo la usa graba, que no llama nadie
	push hl			;01c0
	push de			;01c1
	push bc			;01c2
	call prepara_fcb		;01c3   ; Copia el nombre al FCB de 0x005C
	ld de,0005ch		;01c6   ; el FCB
	ld c,011h		;01c9   ; la funcion del BDOS
	call 00005h		;01cb   ; BDOS: busca el primero
	jr nz,crea_ya		;01ce
crea_borra:		; Borra otro
	ld de,0005ch		;01d0   ; el FCB
	ld c,013h		;01d3   ; la funcion del BDOS
	call 00005h		;01d5   ; BDOS: borra
	jr nz,crea_borra		;01d8
crea_ya:		; Crea
	ld de,0005ch		;01da   ; el FCB
	ld c,016h		;01dd   ; la funcion del BDOS
	call 00005h		;01df   ; BDOS: crea
	pop bc			;01e2
	pop de			;01e3
	pop hl			;01e4
	or a			;01e5
	ret			;01e6
prepara_fcb:		; Copia el nombre al FCB de 0x005C
	ld de,0005ch		;01e7   ; el FCB
	ld bc,0000ch		;01ea
	ldir		;01ed   ; la copia
	xor a			;01ef   ; FCB, a cero
	ld (0007ch),a		;01f0   ; FCB: registro
	ld (00068h),a		;01f3   ; FCB: bloque
	ret			;01f6
zona_disco:		; A donde lee el disco (BDOS 1Ah)
	push hl			;01f7
	push de			;01f8
	push bc			;01f9
	ld c,01ah		;01fa   ; la funcion del BDOS
	call 00005h		;01fc   ; BDOS: a donde lee
	pop bc			;01ff
	pop de			;0200
	pop hl			;0201
	ret			;0202
carga_ram:		; Lee el fichero HL en DE
	call abre		;0203   ; Abre el fichero HL
	jr nz,$+87		;0206
	call a_cero		;0208   ; Bloques de 256 bytes, desde el principio del fichero
	call zona_disco		;020b   ; A donde lee el disco
	ld de,0005ch		;020e   ; el FCB
	ld hl,000ffh		;0211   ; hasta 255 bloques: el fichero entero
	ld c,027h		;0214   ; lectura por bloques
	call 00005h		;0216   ; BDOS: lee bloques
	jr $+79		;0219

; ----------------------------------------------------------------------
; DATOS hueco: Tres ceros
;   0x021b..0x021e  (3 bytes)
DATA_hueco:
	defb 000h,000h,000h	; 021b

; ======================================================================
; CODIGO 0x021e..0x0277  (89 bytes)
; ======================================================================


cierra:		; Cierra el fichero (BDOS 10h)
	ld de,0005ch		;021e   ; el FCB
	ld c,010h		;0221   ; la funcion del BDOS
	jp 00005h		;0223   ; BDOS: cierra
carga_vram:		; Lee el fichero HL en la VRAM, en DE, de 1 KB en 1 KB
	call abre		;0226   ; Abre el fichero HL
	jr nz,no_esta		;0229
	call a_cero		;022b   ; Bloques de 256 bytes, desde el principio del fichero
	push de			;022e
	ld de,0cf00h		;022f   ; por 0xCF00
	call zona_disco		;0232   ; A donde lee el disco
	pop de			;0235
carga_vram_trozo:		; Un trozo mas
	push de			;0236
	ld de,0005ch		;0237   ; el FCB
	ld hl,00004h		;023a   ; cuatro bloques de 256
	ld c,027h		;023d   ; la funcion del BDOS
	call 00005h		;023f   ; BDOS: lee bloques
	pop de			;0242
	push af			;0243   ; en L, los que ha leido
	ld b,l			;0244
	ld c,000h		;0245
	ld a,c			;0247
	or b			;0248
	jr z,carga_vram_fin		;0249
	ld hl,0cf00h		;024b   ; de donde
	push bc			;024e
	push de			;024f
	call a_vram		;0250   ; BC bytes de HL a la VRAM en DE
	pop hl			;0253
	pop de			;0254
	add hl,de			;0255
	ex de,hl			;0256
carga_vram_fin:		; Se acabo el fichero?
	pop af			;0257
	or a			;0258
	jr nz,leido		;0259
	jr carga_vram_trozo		;025b
no_esta:		; "File Not Find"
	ld de,00277h		;025d   ; Mensaje
dice_y_cierra:		; Escribe el mensaje DE y cierra. Asi acaban tambien las cargas buenas
	ld c,009h		;0260   ; la funcion del BDOS
	call 00005h		;0262   ; BDOS: escribe un texto
	jp cierra		;0265
leido:		; "File Read End"
	ld de,00285h		;0268   ; Mensaje
	jr dice_y_cierra		;026b
mal_grabado:		; "File Write Error"
	ld de,00293h		;026d   ; Mensaje
	jr dice_y_cierra		;0270
grabado:		; "File Written"
	ld de,002a4h		;0272   ; Mensaje
	jr dice_y_cierra		;0275

; ----------------------------------------------------------------------
; DATOS t_no_esta: Mensaje
;   0x0277..0x0285  (14 bytes)
DATA_t_no_esta:
	defb 046h,069h,06ch,065h,020h,04eh,06fh,074h,020h,046h,069h,06eh,064h,024h	; 0277  File Not Find$

; ----------------------------------------------------------------------
; DATOS t_leido: Mensaje
;   0x0285..0x0293  (14 bytes)
DATA_t_leido:
	defb 046h,069h,06ch,065h,020h,052h,065h,061h,064h,020h,045h,06eh,064h,024h	; 0285  File Read End$

; ----------------------------------------------------------------------
; DATOS t_mal: Mensaje
;   0x0293..0x02a4  (17 bytes)
DATA_t_mal:
	defb 046h,069h,06ch,065h,020h,057h,072h,069h,074h,065h,020h,045h,072h,072h,06fh,072h	; 0293  File Write Error
	defb 024h	; 02a3

; ----------------------------------------------------------------------
; DATOS t_grabado: Mensaje
;   0x02a4..0x02b1  (13 bytes)
DATA_t_grabado:
	defb 046h,069h,06ch,065h,020h,057h,072h,069h,074h,074h,065h,06eh,024h	; 02a4  File Written$

; ======================================================================
; CODIGO 0x02b1..0x0346  (149 bytes)
; ======================================================================


graba:		; Graba BC bytes de HL en el fichero, de 128 en 128. No la llama nadie: la que se usa es la de FILINT.COM
	push de			;02b1
	ld de,00080h		;02b2   ; la zona del disco
	call zona_disco		;02b5   ; A donde lee el disco
	pop de			;02b8
	call crea		;02b9   ; Borra los que haya con ese nombre
	jr nz,$-79		;02bc
	ex de,hl			;02be
graba_trozo:		; Un trozo mas
	push hl			;02bf
	push bc			;02c0
	ld de,00080h		;02c1   ; la zona del disco
	ld bc,00080h		;02c4   ; la zona del disco
	ldir		;02c7   ; la copia
	ld de,0005ch		;02c9   ; el FCB
	ld c,015h		;02cc   ; la funcion del BDOS
	call 00005h		;02ce   ; BDOS: graba
	pop bc			;02d1
	pop hl			;02d2
	or a			;02d3
	jr nz,$-103		;02d4
	ld de,00080h		;02d6   ; la zona del disco
	add hl,de			;02d9   ; la entrada que toca
	ld a,c			;02da
	sub 080h		;02db
	ld c,a			;02dd
	ld a,b			;02de
	sbc a,000h		;02df
	ld b,a			;02e1
	jr c,$-112		;02e2
	or c			;02e4
	jr z,$-115		;02e5
	jr graba_trozo		;02e7
a_vram:		; BC bytes de HL a la VRAM en DE
	ld a,040h		;02e9
	ld (00347h),a		;02eb
	push hl			;02ee
	push bc			;02ef
	ex de,hl			;02f0
	call direccion_vram		;02f1   ; Prepara la direccion HL de la VRAM
	pop bc			;02f4
	pop hl			;02f5
a_vram_byte:		; Uno mas
	push bc			;02f6
	ld a,(0034ah)		;02f7
	ld c,a			;02fa
	ld a,(hl)			;02fb
	out (c),a		;02fc
	pop bc			;02fe
	inc hl			;02ff
	dec bc			;0300
	ld a,b			;0301
	or c			;0302
	jr nz,a_vram_byte		;0303
	ret			;0305
direccion_vram:		; Prepara la direccion HL de la VRAM
	push hl			;0306
	ld a,h			;0307
	srl a		;0308
	srl a		;030a
	srl a		;030c
	srl a		;030e
	srl a		;0310
	srl a		;0312
	ld b,a			;0314
	ld a,(00346h)		;0315   ; Mitad de la VRAM, leer o escribir
	or b			;0318
	ld b,a			;0319
	ld c,00eh		;031a
	call registro		;031c   ; los bits de arriba, al registro 14
	pop hl			;031f
	push hl			;0320
	ld a,(0034bh)		;0321
	ld c,a			;0324
	ld a,l			;0325
	out (c),a		;0326
	pop hl			;0328
	ld a,h			;0329
	and 03fh		;032a
	ld b,a			;032c
	ld a,(00347h)		;032d
	or b			;0330
	out (c),a		;0331
	ret			;0333
registro:		; Registro C del VDP = B, por el puerto apuntado
	push de			;0334
	ld e,c			;0335
	ld a,(0034bh)		;0336
	ld c,a			;0339
	ld a,b			;033a
	out (c),a		;033b
	ld a,e			;033d
	and 03fh		;033e
	or 080h		;0340
	out (c),a		;0342
	pop de			;0344
	ret			;0345

; ----------------------------------------------------------------------
; DATOS variables: Mitad de la VRAM, leer o escribir y los seis puertos;
;   detras, ceros y un trozo repetido del final de una version anterior de
;   este fichero
;   0x0346..0x0380  (58 bytes)
DATA_variables:
	defb 000h,040h,000h,000h,000h,000h,000h,000h,0cdh,005h,000h,0c1h,0e1h,0b7h,020h,097h	; 0346  .@............ .
	defb 011h,080h,000h,019h,079h,0d6h,080h,04fh,078h,0deh,000h,047h,038h,08eh,0b1h,028h	; 0356  ....y..Ox..G8..(
	defb 08bh,018h,0d6h,03eh,040h,032h,047h,003h,0e5h,0c5h,0ebh,0cdh,006h,003h,0c1h,0e1h	; 0366  ...>@2G.........
	defb 0c5h,03ah,04ah,003h,04fh,07eh,0edh,079h,0c1h,023h	; 0376  .:J.O~.y.#
