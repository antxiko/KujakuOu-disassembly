#!/usr/bin/env python3
"""Las imagenes quietas, dibujadas desde los ficheros del disco (tools/formatos.py), con rotulos en espanol y en ingles.

    imagenes.py CARPETA [cual]
"""
import os
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import mapas as MA  # noqa: E402
import nombres as N  # noqa: E402
import pintor as P  # noqa: E402

VENTANA = (16, 16, 144, 112)


def escena(e, n, f=None, **mas):
    l, p = e.pantalla(n)
    if f is not None:
        p = e.figura(l, f, p=p, **mas)
    return l, p


def pantallas(c):
    for n, d in N.PANTALLAS.items():
        e = F.Etapa(F.FASE_A_ETAPA[n])
        pz = []
        for k, t in d.items():
            l, p = e.pantalla(k)
            pz.append((P.imagen(l.recorta(*VENTANA), p, 2) if not e.ram[0x404 + k] & 0x80 else P.imagen(l, p), t))
        P.guarda_dos(P.Hoja(pz, 4, ("Fase %d: las pantallas" % n, "Chapter %d: the screens" % n)), c, "pantallas_fase%d" % n)


def figuras(c):
    for n, d in N.FIGURAS.items():
        e = F.Etapa(F.FASE_A_ETAPA[n])
        pz = []
        for f, (k, es, en) in sorted(d.items()):
            l, p = escena(e, k, f)
            pz.append((P.imagen(l.recorta(*VENTANA), p, 2), (es, en)))
        P.guarda_dos(P.Hoja(pz, 4, ("Fase %d: quién es quién" % n, "Chapter %d: who is who" % n)), c, "figuras_fase%d" % n)


def retrato(c):
    pz = []
    for k, t in enumerate(N.CARAS):
        l = F.Lienzo()
        F.Etapa(1).retrato(l, k)
        pz.append((P.imagen(l.recorta(176, 144, 64, 64), F.paleta_2(F.fichero("MAIN.COM"), 0x1C29), 3), t))
    P.guarda_dos(P.Hoja(pz, 6, ("Las seis caras de Kujaku", "Kujaku's six faces")), c, "caras")


def letras(c):
    e = F.Etapa(1)
    l = F.Lienzo(256, 64)
    for k in range(256):
        e.casilla(l, k, 11, 8 * (k & 31), 8 * (k >> 5))
    im = P.imagen(l, F.paleta_2(F.fichero("MAIN.COM"), 0x1C29), 4)
    P.guarda(im, c, "letras")


def titulo(c):
    t, e = F.fichero("TISOFT.COM"), F.Etapa(0)
    p = F.paleta_3(t, 0x2CF)
    for a, i, n in ((0x308, 8, 6), (0x31A, 2, 2)):                    # la paleta de las llamas y la de las letras
        p[i:i + n] = F.paleta_3(t, a, n)
    l = F.Lienzo()
    for f in range(27):
        e.fila(l, t[0x39D + 32 * f:0x39D + 32 * f + 32], 4, 0, 8 * f)
    for a in (0x7BD, 0x6FD, 0x90B, 0x919, 0x932):
        rectangulo(e, l, t, a, 4)
    P.guarda(P.imagen(l, p, 3), c, "titulo")


def rectangulo(e, l, b, a, tanda):
    an, al, d = b[a], b[a + 1], b[a + 2] | b[a + 3] << 8
    x, y = 2 * (d & 127), d >> 7
    for f in range(al):
        e.fila(l, b[a + 4 + an * f:a + 4 + an * f + an], tanda, x, y + 8 * f)


def entre_fases(c):
    s, e = F.fichero("SISOFT.COM"), F.Etapa(2)
    for nom, a, n in (("entre_fases_1", 0x1E0, 47), ("entre_fases_2", 0x358, 40)):
        l = F.Lienzo()
        for i in range(n):
            rectangulo(e, l, s, a + 8 * i, 4)
        P.guarda(P.imagen(l, F.paleta_3(s, 0x1A5), 3), c, nom)
    # lo que sube, entero
    filas = s[0x636:0xA64].split(b"\xFE")
    l = F.Lienzo(256, 8 * len(filas))
    for i, f in enumerate(filas):
        f = f.split(b"\xFF")[0]
        e.fila(l, f, 5, 56, 8 * i)
    P.guarda(P.imagen(l, F.paleta_3(s, 0x5D6), 2), c, "entre_fases_titulo")
    l = F.Lienzo()
    for f in range(27):
        e.fila(l, s[0xA64 + 32 * f:0xA64 + 32 * f + 32], 6, 0, 8 * f)
    P.guarda(P.imagen(l, F.paleta_3(s, 0x606), 3), c, "entre_fases_subtitulo")


def batalla(c):
    b, e = F.fichero("M8SOFT.COM"), F.Etapa(9)
    l = F.Lienzo()
    for f in range(26):
        e.fila(l, b[0xC3D + 32 * f:0xC3D + 32 * f + 32], 5, 0, 8 * f)
    o = []
    for i in range(26):
        y, x, d, _ = b[0x70D + 4 * i:0x711 + 4 * i]
        if y < 0xD8:
            o.append((x, y + 1, b[0x1515 + 32 * (d // 4):0x1535 + 32 * (d // 4)], b[0x1715 + 16 * (d // 4):0x1725 + 16 * (d // 4)]))
    F.pinta_sprites(l, o)
    P.guarda(P.imagen(l, F.paleta_3(b, 0xC0D), 3), c, "batalla_final")


def mal_final(c):
    l, p = F.Etapa(6).pantalla(14)
    P.guarda(P.imagen(l, p, 3), c, "mal_final")


def plano(m, idioma, lado=92, sobra=()):
    """Un piso de la piramide visto desde arriba: el norte, arriba."""
    o = Image.new("RGB", (7 * lado + 8, 7 * lado + 8), P.FONDO)
    d = ImageDraw.Draw(o)
    f, fg = P.letra(13), P.letra(30)
    for c, (t, e, s) in m.items():
        if c not in sobra:
            continue
        x, y = 4 + lado * (c % 7), 4 + lado * (c // 7)
        d.rectangle((x, y, x + lado, y + lado), fill=(104, 104, 112) if s else (72, 72, 80))
        pared = [((x + lado, y), (x + lado, y + lado)), ((x, y + lado), (x + lado, y + lado)), ((x, y), (x, y + lado)), ((x, y), (x + lado, y))]
        for k in range(4):
            if not MA.paso(t, k):
                d.line(pared[k], fill=(230, 200, 120), width=5)
        if e:
            d.text((x + 6, y + lado - 38), "▲" if e == 0x20 else "▼", font=fg, fill=(120, 220, 140) if e == 0x20 else (250, 140, 110))
        if s:
            for q, r in enumerate(P.parte(MA.SUCESOS[s][idioma], f, lado - 10)):
                d.text((x + lado // 2, y + 8 + 16 * q), r, font=f, fill=P.TINTA, anchor="ma")
    return o


def piramide(c):
    """Los cuatro pisos, y como quedan el 1 y el 2 cuando se han hecho las cosas."""
    dentro = {1: set(range(49)), 2: {7 * y + x for y in range(1, 6) for x in range(1, 6)}, 3: {7 * y + x for y in range(2, 5) for x in range(2, 5)}, 4: {24, 31}}
    pz = []
    for p, (n, w) in enumerate(((1, "al entrar"), (2, "al entrar"), (3, "siempre"), (4, "siempre"), (1, "con la roca del este rota"), (1, "con el paso al sur cerrado"), (2, "tras golpear la cruz"), (2, "tras tirar de la cadena"))):
        es = "Piso %d" % n + ("" if p < 4 else ", " + {"con la roca del este rota": "tras romper la pared de roca", "con el paso al sur cerrado": "tras golpear la cruz"}.get(w, w))
        en = "Floor %d" % n + ("" if p < 4 else {4: ", after breaking the rock wall", 5: ", after hitting the X", 6: ", after hitting the X", 7: ", after pulling the chain"}[p])
        pz.append((n, w, es, en))
    for k, suf in ((0, ""), (1, "_en")):
        h = P.Hoja([(plano(MA.piramide(n, w), k, sobra=dentro[n]), (es, en)) for n, w, es, en in pz], 2,
                   ("La pirámide del monte Minakami: ▲ sube, ▼ baja, línea clara = pared", "The pyramid on Mount Minakami: ▲ up, ▼ down, light line = wall"), 18)
        P.guarda(h.pinta(k), c, "mapa_piramide" + suf)


def mar(c):
    """El mar de Dan-no-ura: cinco por cinco; arriba a la izquierda, la casilla 24."""
    e = F.Etapa(4)
    l, p = e.pantalla(8)
    agua = P.imagen(l.recorta(16, 48, 50, 50), p, 3).resize((150, 150), Image.NEAREST)
    f = P.letra(15)
    for k, suf in ((0, ""), (1, "_en")):
        o = Image.new("RGB", (5 * 154 + 6, 5 * 154 + 40), P.FONDO)
        d = ImageDraw.Draw(o)
        d.text((8, 6), ("El mar de Dan-no-ura (fase 3)", "The sea at Dan-no-ura (chapter 3)")[k], font=P.letra(20), fill=P.TINTA)
        for s in range(25):
            q = 24 - s
            x, y = 4 + 154 * (q % 5), 38 + 154 * (q // 5)
            o.paste(agua, (x, y))
            if s in MA.MAR:
                r = P.parte(MA.MAR[s][k], f, 136)
                d.rectangle((x + 4, y + 50, x + 146, y + 58 + 20 * len(r)), fill=(16, 32, 96))
                for i, t in enumerate(r):
                    d.text((x + 75, y + 53 + 20 * i), t, font=f, fill=P.TINTA, anchor="ma")
        P.guarda(o, c, "mapa_mar" + suf)


def creditos(c):
    """El texto del final, entero, en columnas: lo que sube por la pantalla (EDSOFT.COM 0x04CC)."""
    b, ed, e = F.fichero("MJDATA.COM"), F.fichero("EDSOFT.COM"), F.Etapa(10)
    filas, cur, i, alfa = [], [], 0, False
    while b[i] != 0xFF:
        x = b[i]
        if x == 0xFE:
            filas.append(cur)
            cur = []
        elif x in (0xFC, 0xFD):
            i += 1
        elif x == 0x7E:
            cur += [0] * 4
        elif x == 0x7C:
            alfa = not alfa
        else:
            if alfa and 0xA6 <= x < 0xDE:
                x -= 0x40
            cur.append(ed[0x18B + x])
        i += 1
    filas.append(cur)
    n, alto = 6, -(-len(filas) // 6)
    l = F.Lienzo(208 * n, 8 * alto)
    for j, f in enumerate(filas):
        e.fila(l, f[:25], 4, 208 * (j // alto) + 4, 8 * (j % alto))
    P.guarda(P.imagen(l, F.paleta_3(ed, 0x140), 2), c, "creditos")


TODAS = (creditos, piramide, mar, pantallas, figuras, retrato, letras, titulo, entre_fases, batalla, mal_final)


def main():
    c = sys.argv[1]
    os.makedirs(c, exist_ok=True)
    for f in TODAS:
        if len(sys.argv) < 3 or f.__name__ in sys.argv[2:]:
            f(c)
            print(f.__name__, flush=True)


if __name__ == "__main__":
    main()
