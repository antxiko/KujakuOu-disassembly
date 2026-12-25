#!/usr/bin/env python3
"""Las variables del juego en la RAM y los campos de sus fichas: lo que pone tools/anota.py al lado de cada instruccion que las toca."""

BIOS = {0x0005: "BDOS de MSX-DOS", 0x001C: "BIOS CALSLT: llama a una rutina de otra ranura", 0x000C: "BIOS RDSLT: lee un byte de otra ranura"}
VDP = "registros de la orden del VDP: "
RAM = {
    0x0006: "donde empieza el BDOS", 0x005C: "el FCB", 0x0068: "FCB: bloque", 0x006A: "FCB: tamanio del registro", 0x007C: "FCB: registro", 0x007D: "FCB: registro directo",
    0x007F: "FCB: registro directo, lo alto", 0x0080: "la zona del disco", 0xCF00: "1 KB por donde pasa lo que va a la VRAM", 0xF323: "gancho de errores de disco del BDOS",
    0xF3DB: "CLIKSW: el ruido de las teclas", 0xFCC0: "la ranura de la BIOS, en la mitad alta de IY", 0xFCC1: "EXPTBL: la ranura de la BIOS", 0xFD9F: "H.TIMI", 0xFDA0: "H.TIMI, la direccion",
    0xF562: VDP + "SX", 0xF563: VDP + "SX, lo alto", 0xF564: VDP + "SY", 0xF565: VDP + "SY, lo alto", 0xF566: VDP + "DX", 0xF567: VDP + "DX, lo alto", 0xF568: VDP + "DY", 0xF569: VDP + "DY, lo alto",
    0x0400: "MPDATn.COM: la tabla de las figuras", 0x0402: "MPDATn.COM: la tabla de las paletas", 0x0404: "MPDATn.COM: la tanda de casillas de cada pantalla", 0x0420: "MPDATn.COM: la direccion de cada pantalla",
    0x2900: "MJDATA.COM: el texto del final", 0x3000: "JKDATA.COM: los mensajes de la batalla", 0x7000: "los dibujos de los sprites, en la VRAM", 0x6E00: "los atributos de los sprites, en la VRAM", 0x6C00: "los colores de los sprites, en la VRAM",
    0x7800: "MCDATA.COM: la tabla de las musicas", 0x9AB4: "MCDATA.COM: la tabla de los ruidos", 0x7680: "VSDATn.COM, en la VRAM",
    0xC800: "BOTONES: lo que hay apretado", 0xC801: "PULSADOS: lo que se acaba de apretar", 0xC802: "la lectura de este cuadro", 0xC805: "ETAPA", 0xC806: "CARGADA: la etapa esta en memoria",
    0xC807: "EN_MARCHA: la etapa ya ha empezado", 0xC808: "sin uso conocido", 0xC809: "DEPRISA: los mensajes, el doble de rapidos", 0xC80A: "CONTINUAR: se ha elegido la partida guardada", 0xC80B: "PERDIDA: se viene de perder la batalla final",
    0xC80C: "MENU_ESTADO: 0 escribir, 1 elegir, 2 borrar", 0xC80D: "del menu", 0xC80E: "del menu", 0xC80F: "del menu", 0xC810: "SPRITES: la copia de los 32", 0xC811: "la X del primer sprite", 0xC814: "SPRITES, desde el segundo", 0xC815: "la X del segundo sprite",
    0xC818: "SPRITES, desde el tercero", 0xC81C: "SPRITES, desde el cuarto", 0xC81D: "la X del cuarto sprite", 0xC840: "SPRITES, desde el decimotercero", 0xC841: "su X", 0xC890: "TANDA: de que 256 casillas",
    0xCA92: "el byte de la pantalla: tanda, y bit 7 si es entera", 0xCAA6: "principio de la fila", 0xCAA8: "a donde va la casilla", 0xCAAA: "que casilla de la lista", 0xCAAC: "la lista de casillas", 0xCAAE: "la paleta que se esta preparando",
    0xCAB4: "su color 2", 0xCAC6: "su color 8", 0xCACF: "su color 11", 0xCADE: "X de la letra del menu", 0xCADF: "Y de la letra del menu", 0xCAE0: "que letra del menu", 0xCAE1: "que renglon del menu", 0xCAE2: "del menu", 0xCAE3: "el ritmo del cursor",
    0xCAE5: "CURSOR: en que renglon esta", 0xCAE7: "ELECCION: el renglon, con el bit 7 si es el segundo boton", 0xCAE8: "filas que hay que borrar", 0xCAE9: "ULTIMO: el ultimo renglon", 0xCAEA: "cuantos renglones: con uno no hay cursor que mover",
    0xCAED: "del menu", 0xCAEE: "RENGLON del texto", 0xCAF2: "TEXTO_ESTADO", 0xCAF4: "del menu", 0xCAF7: "X de la letra", 0xCAF8: "Y de la letra", 0xCAFB: "filas que faltan", 0xCB08: "del menu", 0xCB0A: "TEXTO: por donde va; en las pantallas, el numero",
    0xCB0E: "donde empieza el menu", 0xCB2C: "fila del retrato", 0xCB2D: "sitio de la fila del retrato", 0xCB2E: "su Y", 0xCB2F: "HABLA: el retrato mueve la boca", 0xCB30: "la boca, abierta o cerrada", 0xCB31: "el ritmo de la boca", 0xCB37: "OTRA_PAGINA: se pinta donde no se ve",
    0xCB47: "FIGURA_1: 1 pedida, FFh puesta", 0xCB48: "que figura es", 0xCB4F: "la ficha de sus sprites", 0xCB53: "que mueva la boca", 0xCB58: "FIGURA_2", 0xCB59: "que figura es la segunda", 0xCB64: "que mueva la boca la segunda",
    0xCB6D: "VENTANA: la de los numeros", 0xCB6E: "que boton ha cerrado el mensaje", 0xCB6F: "PIDE_MENU", 0xCB70: "PIDE_TEXTO", 0xCB71: "PIDE_PANTALLA", 0xCB76: "la tanda de dibujos", 0xCB7A: "que sprite toca", 0xCB7B: "la tanda de colores",
    0xCB84: "la ficha que se esta montando", 0xCB88: "de que tanda son los dibujos", 0xCB8E: "que dibujo", 0xCB8F: "a que hueco va", 0xCB95: "PILA_OTRA: la pila de la tarea que espera", 0xCB97: "DADO: de 0 a 99, cambia en cada cuadro",
    0xCB98: "FASE", 0xCB99: "ESCENA", 0xCB9A: "LISTA: por donde va la lista de la fase", 0xCB9C: "VIDA: la variable 00, la primera del guion", 0xCB9F: "KI: la variable 03", 0xCBA6: "SITIO: la variable 0A, la casilla del mapa", 0xCBA7: "PISO: la variable 0B",
    0xCBD8: "VISITADO: un byte por casilla, un bit por piso", 0xCC89: "la pila de la tarea del guion", 0xCCA8: "la pila del guion", 0xCCA9: "NOMBRE del enemigo", 0xCCAA: "SITIO del enemigo: nadie lo lee", 0xCCAB: "ACUMULADOR del guion",
    0xCCAC: "CARA del retrato", 0xCCAD: "el ajuste de la pantalla", 0xCCAE: "hay que ponerlo", 0xCCAF: "BRILLO: la figura que parpadea sola", 0xCCB1: "FUNDIDO", 0xCCB2: "su ritmo", 0xCCB3: "por que color va", 0xCCB4: "OLEAJE", 0xCCB5: "su cuenta",
    0xCCB6: "ACABA: hay que dejar el guion", 0xCCB7: "MUSICA de fondo", 0xCCB9: "a donde vuelve el texto", 0xCCBB: "ESPERA un boton", 0xCCBC: "INSERTO: esta escribiendo un texto dentro de otro", 0xCCBD: "PAUSA hasta la letra siguiente", 0xCCBE: "ALFABETO: el segundo",
    0xCCBF: "RUIDITO en cada letra", 0xCCC0: "la ultima pantalla", 0xCCC1: "SE_MUEVE: lo que habla mueve la boca", 0xCCC2: "MAR_ABIERTO", 0xCCC3: "su cuenta", 0xCCC4: "DESLIZA", 0xCCC7: "BARCA que cruza", 0xCCCA: "REMOLINO: que dibujo", 0xCCCB: "su cuenta", 0xCCCC: "la primera de sus figuras",
    0xCCCE: "DESTELLO: 1 blanco, 2 rojo", 0xCCD1: "la paleta guardada", 0xCCF1: "ANCHO de la copia", 0xCCF2: "ALTO de la copia", 0xCCF9: "PAGINA: la mitad de la VRAM", 0xCCFA: "40h: para escribir", 0xCCFB: "puerto de datos del VDP", 0xCCFC: "puerto de direccion y registros",
    0xCCFD: "puerto de la paleta", 0xCCFE: "puerto de los registros seguidos", 0xCCFF: "PALETA: la copia", 0xCD01: "PALETA, desde el color 1",
    0xCD1F: "PASO", 0xCD20: "ESPERA, en cuadros", 0xCD21: "OPCION, o por que dibujo va", 0xCD22: "la lista de trozos", 0xCD24: "cuantos trozos faltan", 0xCD28: "ESPERA, en cuadros", 0xCD2A: "SUBE: en marcha", 0xCD2B: "PARTE", 0xCD2C: "LINEA por la que va", 0xCD2E: "VELOCIDAD: cuadros por linea",
    0xCD2F: "ALFABETO", 0xCD30: "por donde va el texto", 0xCD32: "la linea de la ultima fila pintada", 0xCD33: "cuenta de cuadros", 0xCD34: "FILA: las 22 casillas",
    0xCD4A: "LATIDO del color 7 (en la batalla, el golpe)", 0xCD4B: "si es el rayo o las llamas (en la batalla, la postura)", 0xCD4C: "en que momento va", 0xCD4D: "su cuenta", 0xCD4E: "la ida o la vuelta", 0xCD4F: "su ritmo",
    0xCD52: "BATALLA: la ficha", 0xCD53: "ORDENES: 1 elegir, 2 la otra tarea, FEh perdida, FFh ganada", 0xCD54: "el paso", 0xCD57: "que cabeza", 0xCD58: "el danio", 0xCD59: "cuantas cabezas defienden", 0xCD5C: "la vida de Kujaku", 0xCD5E: "la vida del Taikun", 0xCD60: "MENSAJE que toca", 0xCD61: "se esta escribiendo",
    0xCD66: "CABEZAS: cuatro bytes cada una", 0xCD67: "la orden de la primera cabeza", 0xCD86: "DADO de la batalla", 0xCD87: "la cabeza que se escribe",
    0xCD88: "CANAL A de la musica: 32 bytes", 0xCDA8: "CANAL B", 0xCDC8: "CANAL C", 0xCDE8: "RUIDO de la musica", 0xCDE9: "MUDA: la musica esta parada", 0xCDEA: "que canal toca", 0xCDEB: "PSG: la copia de los once registros", 0xCDF1: "PSG 6: el ruido", 0xCDF2: "PSG 7: el mezclador", 0xCDF3: "PSG 8: el primer volumen",
    0xCE21: "el ruido blanco de los efectos", 0xCE22: "ENCIENDE: cuadros que faltan", 0xCE23: "RAYO: en marcha", 0xCE24: "cual", 0xCE25: "su cuenta", 0xCE26: "TRUCO: cuantas van", 0xCE27: "RETRATO: esta a la vista", 0xCE28: "la boca se ha movido",
}
CANAL = {0: "en marcha", 1: "por donde va", 2: "por donde va, lo alto", 3: "el principio", 4: "el principio, lo alto", 5: "lo que baja el volumen", 6: "instrumento", 7: "por donde va la forma", 8: "lo alto", 9: "periodo", 10: "periodo, lo alto",
         11: "cuadros que faltan", 12: "volumen", 13: "tono y ruido", 14: "vueltas del bucle", 15: "a donde vuelve", 16: "lo alto", 20: "el efecto", 21: "el efecto, lo alto", 22: "volumen del efecto", 23: "tono y ruido del efecto", 24: "del efecto"}
FIGURA = {0: "estado: 1 pedida, FFh puesta", 1: "que figura", 4: "alto", 5: "a donde va", 6: "a donde va, lo alto", 7: "ancho que falta", 8: "por donde va la ficha", 9: "lo alto", 10: "principio de la fila", 11: "lo alto", 12: "mueve la boca",
          13: "cuenta de la boca", 14: "cuenta de los ojos", 15: "cuenta de la tercera capa", 16: "que capa se pinta"}
SPRITES = {0: "X", 1: "Y", 2: "sprites por fila", 3: "filas", 4: "tanda", 6: "X, en puntos", 7: "Y, en puntos", 8: "por que columna va", 9: "la X de la fila", 10: "que dibujo", 11: "que hueco"}
BATALLA = {0: "", 1: "ordenes", 2: "paso", 3: "que orden de turnos", 4: "que turno, de diez", 5: "quien actua: 0-7 una cabeza, 8 el Taikun", 6: "danio", 7: "cuantas defienden", 8: "ataque del Taikun", 9: "cabeza contra la que va",
           10: "vida de Kujaku", 11: "lo alto", 12: "vida del Taikun", 13: "lo alto", 14: "mensaje", 15: "se esta escribiendo"}
CABEZA = {0: "1 despierta, 0 quieta, FFh acaba de embestir", 1: "su orden", 2: "turnos que le quedan quieta"}
SPRITE = {0: "Y", 1: "X", 2: "dibujo", 3: "color"}
CUENTA = {0: "en marcha", 1: "cuenta", 2: "veces"}
RECT = {0: "fila", 1: "columna", 2: "alto", 3: "ancho"}
# (programa, desde, hasta, a que apunta IX, a que apunta IY)
TRAMOS = [
    ("main", 0x45C0, 0x45EC, None, SPRITE), ("main", 0x46F1, 0x47CC, {0: "la copia", 1: "la copia"}, None), ("main", 0x48EB, 0x49B1, SPRITES, SPRITE), ("main", 0x4B69, 0x4E02, CANAL, None), ("main", 0x54A7, 0x54B9, None, SPRITE),
    ("main", 0x56EB, 0x57AC, {0: "Y del puntero", 1: "X del puntero", 2: "dibujo", 3: "color"}, None), ("main", 0x5928, 0x5A7C, {0: "la pila del guion"}, None), ("main", 0x5AC3, 0x5B36, CUENTA, None), ("main", 0x5B68, 0x5B86, None, {0: "rojo y azul", 1: "verde"}),
    ("main", 0x6378, 0x662C, FIGURA, RECT), ("main", 0x66AF, 0x6700, None, {0: "como va", 1: "su cuenta"}), ("main", 0x68A4, 0x68C1, None, {0: "Y, o X"}), ("main", 0x68F4, 0x693B, CUENTA, SPRITE), ("main", 0x693B, 0x6953, FIGURA, None), ("main", 0x69DC, 0x6A30, CUENTA, {1: "X", 5: "X del siguiente"}),
    ("sisoft", 0x106F, 0x1080, {0: "en marcha", 1: "que parte"}, None),
    ("m8soft", 0x1000, 0x15D5, CABEZA, BATALLA), ("m8soft", 0x162C, 0x1658, None, SPRITE), ("m8soft", 0x16E6, 0x18B9, None, SPRITE), ("m8soft", 0x1905, 0x1984, CABEZA, None),
]
