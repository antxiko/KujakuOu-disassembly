#!/usr/bin/env python3
"""Compone src/<programa>.notes = src/<programa>.mano + lo que se sabe solo, en las instrucciones que no tienen comentario a mano:

- cada llamada, con el nombre y lo que hace la rutina, tambien si es de otro programa;
- cada variable de la RAM y cada campo de una ficha, con su nombre (tools/variables.py);
- cada tabla o texto con nombre;
- lo que se deduce de la instruccion de al lado: que se compara, que se le pasa a una rutina.

    anota.py            los siete programas
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import programas as P  # noqa: E402
import variables as V  # noqa: E402

RESIDENTES = ("main", "filint")                                        # estan en memoria a la vez que cualquiera de los otros
# lo que se le pasa a cada rutina, por registro
PARAMS = {
    "musica": {"a": "la musica"}, "p_musica": {"a": "la musica"}, "ruido": {"a": "el ruido"}, "p_ruido": {"a": "el ruido"}, "pinta_casilla": {"hl": "donde", "a": "la casilla"}, "p_pinta_casilla": {"hl": "donde", "a": "la casilla"},
    "pinta_fila": {"hl": "donde", "de": "que casillas", "b": "cuantas"}, "p_pinta_fila": {"hl": "donde", "de": "que casillas", "b": "cuantas"}, "registro_vdp": {"b": "el valor", "c": "el registro del VDP"}, "p_registro": {"b": "el valor", "c": "el registro del VDP"},
    "registro_bios": {"b": "el valor", "c": "el registro del VDP"}, "a_vram": {"hl": "de donde", "de": "a donde", "bc": "cuantos bytes"}, "p_a_vram": {"hl": "de donde", "de": "a donde", "bc": "cuantos bytes"}, "pon_color": {"a": "rojo y azul", "e": "verde", "d": "que color"},
    "p_color": {"a": "rojo y azul", "e": "verde", "d": "que color"}, "espera_cuadros": {"hl": "cuadros"}, "espera_b": {"b": "cuadros"}, "escribe_letra": {"a": "la letra"}, "b_escribe_letra": {"a": "la letra"}, "suena": {"a": "que suena"},
    "pon_paleta": {"hl": "la paleta"}, "pon_paleta_3": {"hl": "la paleta"}, "p_paleta_3": {"hl": "la paleta"}, "pide_y_espera": {"hl": "la peticion"}, "pide": {"hl": "la peticion"}, "escribe_mensaje": {"a": "el mensaje"}, "abre_menu": {"a": "el menu"},
    "pinta_rectangulo": {"hl": "el rectangulo"}, "paleta": {"a": "cual"}, "bios": {"ix": "la rutina de la BIOS"}, "carga_ram": {"hl": "el fichero", "de": "a donde"}, "carga_vram": {"hl": "el fichero", "de": "a donde"}, "graba": {"hl": "el fichero", "de": "de donde", "bc": "cuantos bytes"},
    "inserta": {"hl": "el texto"}, "b_inserta": {"hl": "el texto"}, "divide": {"c": "entre cuanto"}, "b_divide": {"c": "entre cuanto"}, "sortea_danio": {"a": "0 al Taikun, 1 a Kujaku", "hl": "la tabla"}, "pon_cara": {"a": "la cara"}, "psg": {"a": "el registro del PSG", "e": "el valor"},
    "lee_psg": {"a": "el registro del PSG"}, "fila_teclado": {"a": "la fila del teclado"}, "pantalla": {"a": "la pantalla"}, "pide_pantalla": {"a": "la pantalla"}, "color_7": {"a": "cual de los tres"}, "mueve_4": {"hl": "los cuatro valores"}, "danio_a_kujaku": {"hl": "las tablas de ese ataque"},
    "borra_ventana": {}, "monta_figura": {"hl": "la ficha"}, "pon_colores": {"hl": "los colores", "d": "desde cual"}, "pon_psg": {"a": "el registro del PSG", "e": "el valor"}, "modo_bios": {"a": "el modo"}, "color_bios": {"a": "la pantalla de texto"}, "pinta_fondo": {"de": "las casillas"},
}
BDOS = {0x09: "escribe un texto", 0x0E: "elige unidad", 0x0F: "abre", 0x10: "cierra", 0x11: "busca el primero", 0x13: "borra", 0x15: "graba", 0x16: "crea", 0x1A: "a donde lee", 0x27: "lee bloques", 0x2F: "lee sectores"}
PUERTOS = {0x98: "a la VRAM", 0x99: "al VDP", 0x9A: "a la paleta", 0xA0: "PSG: que registro", 0xA1: "PSG: el valor", 0xA2: "PSG: lee", 0xA8: "las ranuras", 0xA9: "la fila del teclado", 0xAA: "que fila del teclado"}
BIOS_IX = {0x41: "DISSCR: apaga la pantalla", 0x44: "ENASCR: enciende la pantalla", 0x47: "WRTVDP: un registro del VDP", 0x56: "FILVRM", 0x5F: "CHGMOD: cambia de modo", 0x62: "CHGCLR: cambia el color", 0x0C: "RDSLT: lee de otra ranura", 0x132: "CHGCAP: la luz de las mayusculas", 0x174: "NRDVRM: lee un byte de la VRAM"}


class Mano:
    def __init__(self, n):
        self.L, self.C, self.D, self.lineas = {}, {}, {}, []
        with open(P.ruta("src", n + ".mano"), encoding="utf-8") as f:
            self.lineas = f.read().splitlines()
        for ln in self.lineas:
            p = ln.split(None, 3)
            if len(p) < 3 or p[0] not in "LCD":
                continue
            a = int(p[1], 16)
            if p[0] == "L":
                self.L[a] = (p[2], p[3] if len(p) > 3 else "")
            elif p[0] == "C":
                self.C[a] = ln.split(None, 2)[2]
            else:
                q = p[3].split(None, 1)
                self.D[a] = (q[0], q[1] if len(q) > 1 else "")


def corto(t):
    return re.split(r"[:;(.]| y ", t)[0].strip()[:64]


def anota(n, manos):
    p, m = P.Programa(n), manos[n]
    nom, dat = {}, {}
    for q in (n,) + RESIDENTES:
        for a, v in manos[q].L.items():
            nom.setdefault(a, v)
        for a, v in manos[q].D.items():
            dat.setdefault(a, v)
    adr = sorted(p.ins)
    out = {}
    tr = [t for t in V.TRAMOS if t[0] == n]

    def params(i, quien):
        for k in range(i - 1, max(-1, i - 7), -1):
            a = adr[k]
            s = p.ins[a][1]
            if re.match(r"(call|jp|jr|ret|djnz)", s):
                break
            g = re.match(r"ld (ix|hl|de|bc|a|b|c|d|e),(.+)$", s)
            if g and g[1] in PARAMS[quien] and a not in out and a not in m.C:
                t = PARAMS[quien][g[1]]
                v = re.match(r"^0?([0-9a-f]+)h$", g[2])
                if v and quien == "bios":
                    t = "BIOS " + BIOS_IX.get(int(v[1], 16), "?")
                elif v and g[1] in ("hl", "de", "bc") and int(v[1], 16) in dat:
                    t += ": " + corto(dat[int(v[1], 16)][1])
                elif v and int(v[1], 16) < 0x100 and g[1] in "abcde" and int(v[1], 16) > 9:
                    t += " %d" % int(v[1], 16)
                out[a] = t

    for i, a in enumerate(adr):
        s = p.ins[a][1]
        g = re.match(r"(call|jp|jr) (?:\w+,)?0?([0-9a-f]{4})h$", s)
        if g:
            t = int(g[2], 16)
            if t == 5:
                for k in range(i - 1, max(-1, i - 5), -1):
                    c = re.match(r"ld c,0([0-9a-f]{2})h", p.ins[adr[k]][1])
                    if c:
                        out[a] = "BDOS: " + BDOS.get(int(c[1], 16), "?")
                        out.setdefault(adr[k], "la funcion del BDOS")
                        break
            elif t in V.BIOS and t not in nom:
                out[a] = V.BIOS[t]
            elif t in nom:
                if g[1] == "call" or t < p.org or t >= p.fin:
                    out[a] = corto(nom[t][1]) if n in RESIDENTES or p.org <= t < p.fin else "%s: %s" % (nom[t][0], corto(nom[t][1]))
                if nom[t][0] in PARAMS:
                    params(i, nom[t][0])
    for i, a in enumerate(adr):
        if a in out or a in m.C:
            continue
        s = p.ins[a][1]
        ant = p.ins[adr[i - 1]][1] if i else ""
        aant = adr[i - 1] if i else 0
        sig = p.ins[adr[i + 1]][1] if i + 1 < len(adr) else ""
        t = None
        g = re.search(r"\((ix|iy)\+0?([0-9a-f]{2})h\)", s)
        if g:
            for _, de, a_, fx, fy in tr:
                f = fx if g[1] == "ix" else fy
                if de <= a < a_ and f and f.get(int(g[2], 16)):
                    t = f[int(g[2], 16)]
        if t is None:
            for g in re.finditer(r"0?([0-9a-f]{4})h", s):
                v = int(g[1], 16)
                if re.match(r"(jp|jr|call|djnz)", s):
                    continue
                if v in V.RAM and (v >= 0xC000 or v < 0x100 and "(" in s or v in (0x5C, 0x80) or 0x400 <= v < 0xA000 and n == "main"):
                    t = V.RAM[v]
                elif v in dat:
                    t = corto(dat[v][1]) or dat[v][0]
                elif v == 0x400 and re.match(r"ld de", s) and sig.startswith("add"):
                    t = "ocho lineas mas abajo: una fila de casillas"
        if t is None and s.startswith(("out (0", "in a,(0")):
            t = PUERTOS.get(int(re.search(r"\(0([0-9a-f]{2})h", s)[1], 16))
        if t is None and s == "or a" and ant.startswith(("ld a,(", "call")):
            t = "es cero?" if ant.startswith("ld a") else "que ha dicho?"
        if t is None and s.startswith("cp ") and ant.startswith("ld a,(") and aant in out:
            g = re.match(r"cp 0?([0-9a-f]+)h", s)
            t = "vale %d?" % int(g[1], 16) if g else "llega?"
        g = re.match(r"ld \(0([0-9a-f]{4})h\),(a|hl)$", sig)
        if t is None and g and int(g[1], 16) in V.RAM:                 # lo que se va a apuntar en una variable
            nombre = V.RAM[int(g[1], 16)].split(":")[0].split(",")[0]
            k = re.match(r"ld (?:a|hl),0?([0-9a-f]+)h$", s)
            if k:
                t = "%d, para %s" % (int(k[1], 16), nombre) if len(k[1]) < 4 else "para " + nombre
            elif s == "xor a":
                t = "%s, a cero" % nombre
            elif s in ("inc a", "dec a"):
                t = "uno mas" if s[0] == "i" else "uno menos"
        if t is None and (s.startswith("bit 4,a") or s == "and 010h") and "PULSADOS" in out.get(aant, "") + m.C.get(aant, ""):
            t = "el primer boton"
        if t is None and s.startswith("bit 5,a") and "PULSADOS" in out.get(aant, ""):
            t = "el segundo boton"
        if t is None and s in ("and 003h", "and 030h", "and 070h", "and 00fh") and re.search("PULSADOS|BOTONES", out.get(aant, "")):
            t = {"and 003h": "arriba o abajo", "and 030h": "cualquiera de los dos botones", "and 070h": "los botones o F1", "and 00fh": "las cuatro direcciones"}[s]
        if t is None and s in ("ret z", "ret nz") and ant in ("or a", "and a") and re.search("PIDE|DESTELLO|OLEAJE|REMOLINO|BARCA|DESLIZA|MAR_AB|FUNDIDO|HABLA|RETRATO|MUDA|VENTANA|CONTINUAR", out.get(adr[i - 2], "") + m.C.get(adr[i - 2], "")):
            t = "no toca" if s == "ret z" else "ahora no"
        if t is None and s in ("ld d,000h", "ld h,000h", "ld b,000h"):
            t = "el numero, en 16 bits"
        if t is None and s in ("add hl,de", "add hl,bc") and (out.get(aant) or m.C.get(aant)):
            t = "la entrada que toca"
        if t is None and s == "add a,a" and sig.startswith(("ld l,a", "ld c,a", "ld e,a")):
            t = "dos bytes por entrada"
        if t is None and s == "ex de,hl" and ant == "ld d,(hl)":
            t = "la direccion de la tabla"
        if t is None and s == "jp (hl)":
            t = "a la rutina de la tabla"
        if t is None and s == "ldir":
            t = "la copia"
        if t is None and s == "ei":
            t = "ya se puede interrumpir"
        if t is None and s == "di":
            t = "que nadie toque el VDP mientras tanto"
        if t is None and s == "halt":
            t = "un cuadro"
        if t is None and s.startswith("djnz"):
            t = "hasta acabar"
        if t is None and s == "neg":
            t = "cambia el signo"
        if t:
            out[a] = t
    return {a: t for a, t in out.items() if a not in m.C}


def main():
    manos = {n: Mano(n) for n in P.PROGRAMAS}
    for n in P.PROGRAMAS:
        m = manos[n]
        c = anota(n, manos)
        faltan = [a for a in P.Programa(n).rutinas() if a not in m.L]
        # las etiquetas de los saltos sin nombre: el de su rutina y un numero
        p = P.Programa(n)
        ets, cuenta = {}, {}
        base = None
        for a in sorted(set(p.t["entries"]) | set(m.L)):
            if a in m.L:
                base = m.L[a][0]
            elif a in p.ins and base:
                cuenta[base] = cuenta.get(base, 0) + 1
                ets[a] = "%s_%d" % (base, cuenta[base])
        with open(P.ruta("src", n + ".notes"), "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(m.lineas) + "\n# --- lo de aqui abajo lo escribe tools/anota.py: no tocar a mano ---\n")
            for a, t in sorted(ets.items()):
                f.write("L 0x%04X %s\n" % (a, t))
            for a, t in sorted(c.items()):
                f.write("C 0x%04X %s\n" % (a, t))
        print("%-8s %4d comentarios a mano, %4d automaticos%s" % (n, len(m.C), len(c), "; sin nombre: " + " ".join("%04X" % x for x in faltan) if faltan else ""))


if __name__ == "__main__":
    main()
