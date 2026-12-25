#!/usr/bin/env python3
"""Todos los textos del disco, con su direccion, y su traduccion (tools/traducciones.tsv: fichero, direccion, original, espanol, ingles).

La direccion es la que usa el programa: la del guion (0x0000 en adelante en VSDATn, 0xAD00 en adelante en STDATA) o la de memoria en los demas.
En el original, la flecha es el salto de renglon; el triangulo, el final que espera un boton; el reloj, el final que pasa solo; el parrafo, otra pantalla;
{a} es un numero, {&} las letras de "puntos", {$} las de "danio", {%} el nombre del enemigo y {n} el numero de la cabeza de Orochi.

    textos.py comprueba    que cada texto del disco esta en la tabla, igual, y traducido a los dos idiomas
    textos.py lista        los textos
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import guion as G  # noqa: E402
import sin_leer  # noqa: E402

TSV = os.path.join(G.RAIZ, "tools", "traducciones.tsv")
JK, MJ = 0xB000, 0x2900


def segmentos(g):
    """{direccion: bytes}: un texto acaba donde empieza otro al que tambien se llega."""
    pts = set(g.textos) | set(g.menus)
    out = {}
    for a in pts:
        t = g.texto(a)
        cor = [x for x in pts if a < x < a + len(t)]
        z = min(cor) if cor else a + len(t)
        out[a] = bytes(g.b(i) for i in range(a, z))
    return out


def nombres():
    """Los de los enemigos: la tabla del principio de VSDATn los nombra en STDATA."""
    g = sin_leer.guion(1)
    out = {}
    for i in range(0, 0x100, 4):
        a = g.w(i)
        if a != 0xFFFF:
            z = a
            while g.b(z):
                z += 1
            out[a] = bytes(g.b(k) for k in range(a, z))
    return out


def mj():
    """El texto del final: renglones de 25 letras (FE), con las marcas de dakuten en el renglon de arriba. [(direccion, texto)]"""
    b = G.lee("MJDATA.COM")
    lin, cur, i, ini, kata = [], [], 0, 0, False
    while b[i] != 0xFF:
        c = b[i]
        if c == 0xFE:
            lin.append((ini, cur))
            cur, ini = [], i + 1
        elif c in (0xFC, 0xFD):
            i += 1
        elif c == 0x7E:
            cur += [""] * 4
        elif c == 0x7C:
            kata = not kata
        else:
            cur.append("゛" if c == 0xDE else "゜" if c == 0xDF else G.legible(b"@" * kata + bytes([c])) if c >= 32 else "<%02X>" % c)
        i += 1
    out, arriba = [], []
    for a, cs in lin:
        if all(x in ("", " ", "゛", "゜") for x in cs):
            arriba = cs
            continue
        s = ""
        for k, x in enumerate(cs):
            m = arriba[k] if k < len(arriba) else ""
            s += G.legible_marca(x, m) if m in ("゛", "゜") else x
        out.append((a, s))
        arriba = []
    return out


def todos():
    """[(fichero, direccion, original)]"""
    out, com = [], {}
    for n in range(1, 8):
        g = sin_leer.guion(n)
        for a, t in sorted(segmentos(g).items()):
            if a >= G.COMUN:
                com[a] = t
            else:
                out.append(("VSDAT%d.COM" % n, a, G.legible(t)))
        out += [("VSDAT%d.COM" % n, a, G.legible(t)) for a, t in sin_leer.sueltos(n)]
    com.update(nombres())
    com.update(dict(sin_leer.sueltos(0)))
    out += [("STDATA.COM", a, G.legible(t)) for a, t in com.items()]
    j = G.lee("JKDATA.COM")
    for i in range(0x15):
        a = (j[2 * i] | j[2 * i + 1] << 8) - JK
        z = a
        while j[z] > 4:
            z += 1
        out.append(("JKDATA.COM", 0x3000 + a, G.legible(j[a:z + 1]).replace("*", "{n}")))
    b = G.lee("M8SOFT.COM")
    a = 0x1BCF - 0x1000
    out.append(("M8SOFT.COM", 0x1BCF, G.legible(b[a:b.index(2, a) + 1])))
    b = G.lee("MAIN.COM")
    for a in (0x52A4, 0x617F):
        z = b.index(0, a - 0x4000)
        out.append(("MAIN.COM", a, G.legible(b[a - 0x4000:z + 1])))
    out += [("MJDATA.COM", MJ + a, s.strip()) for a, s in mj()]
    return sorted(set(out))


def tabla():
    with open(TSV, encoding="utf-8") as f:
        next(f)
        return {(x[0], int(x[1], 16)): x[2:] for x in (ln.rstrip("\n").split("\t") for ln in f)}


def comprueba():
    t = tabla()
    mal, vistos = [], set()
    for f, a, o in todos():
        r = t.get((f, a))
        vistos.add((f, a))
        if not r or r[0] != o or len(r) != 3 or not r[1].strip() or not r[2].strip():
            mal.append((f, "%04X" % a, o))
    mal += [("sobra",) + (k[0], "%04X" % k[1]) for k in t if k not in vistos]
    return len(vistos), mal


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    if sys.argv[1:] == ["lista"]:
        for x in todos():
            print("%s %04X %s" % x)
    else:
        n, mal = comprueba()
        print("%d textos, %d sin traducir o distintos del disco" % (n, len(mal)))
        for m in mal[:20]:
            print("  ", m)
        sys.exit(1 if mal else 0)
