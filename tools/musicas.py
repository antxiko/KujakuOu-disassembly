#!/usr/bin/env python3
"""La musica y los ruidos de MCDATA.COM (0x7800), leidos como los lee MAIN.COM (0x4C12 y 0x4D87).

Diez musicas de tres canales (tabla en 0x7800) y 27 ruidos de tres canales (tabla en 0x9AB4). Una nota son dos bytes: octava y nota, y duracion en cuadros.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import guion as G  # noqa: E402

ORG, T_RUIDOS = 0x7800, 0x9AB4
NOTAS = "do do# re re# mi fa fa# sol sol# la la# si".split()
ORDENES = {0xF0: "instrumento %d", 0xF1: "volumen %d", 0xF2: "ruido %d", 0xF3: "tono y ruido %d", 0xF9: "llama a %04X", 0xFA: "vuelve", 0xFB: "a la vuelta %d, a %04X", 0xFC: "sigue en %04X", 0xFD: "repite %d veces desde %04X", 0xFE: "desde el principio", 0xFF: "acaba"}
_b = None


def datos():
    global _b
    if _b is None:
        _b = G.lee("MCDATA.COM")
    return _b


def by(a):
    return datos()[a - ORG]


def w(a):
    return by(a) | by(a + 1) << 8


def musicas():
    n = (w(ORG) - ORG) // 6
    return [[w(ORG + 6 * i + 2 * k) for k in range(3)] for i in range(n)]


def ruidos():
    l = [[w(T_RUIDOS + 6 * i + 2 * k) for k in range(3)] for i in range(27)]
    return l


def lee_partitura(a, visto=None):
    """{direccion: (largo, texto)} de todo lo que se toca desde a."""
    visto = {} if visto is None else visto
    pend = [a]
    while pend:
        a = pend.pop()
        while a not in visto and ORG <= a < ORG + len(datos()):
            c = by(a)
            if c < 0xF0:
                visto[a] = (2, ("silencio" if c == 0 else "%s%d" % (NOTAS[c & 15] if c & 15 < 12 else "?", c >> 4)) + " %d" % by(a + 1))
                a += 2
                continue
            f = ORDENES.get(c, "nada")
            if c in (0xF0, 0xF1, 0xF2, 0xF3):
                visto[a], n, fin = (2, f % by(a + 1)), 2, False
            elif c in (0xF9, 0xFC):
                visto[a], n, fin = (3, f % w(a + 1)), 3, c == 0xFC
                pend.append(w(a + 1))
            elif c in (0xFB, 0xFD):                                    # ninguna partitura las usa
                visto[a], n, fin = (4, f % (by(a + 1), w(a + 2))), 4, False
                pend.append(w(a + 2))
            else:
                visto[a], n, fin = (2 if c not in (0xFA, 0xFE, 0xFF) else 1, f), 2, c in (0xFA, 0xFE, 0xFF)
            if fin:
                break
            a += n
    return visto


def lee_ruido(a):
    out = {}
    if not a:
        return out
    while True:
        lo, hi = by(a), by(a + 1)
        if hi == 0xFF:
            out[a] = (2, "acaba")
            return out
        t = {0xF0: "ruido %d", 0xF1: "tono y ruido %d", 0xF2: "volumen %d"}.get(lo)
        out[a] = (2, t % hi if t else "periodo %d" % (lo | hi << 8))
        a += 2


if __name__ == "__main__":
    for i, m in enumerate(musicas()):
        print("musica", i, ["%04X" % x for x in m])
    for i, m in enumerate(ruidos()):
        print("ruido", i, ["%04X" % x for x in m])
    c = set(range(ORG, w(ORG))) | set(range(T_RUIDOS, T_RUIDOS + 27 * 6))
    v = {}
    for m in musicas():
        for a in m:
            lee_partitura(a, v)
    for m in ruidos():
        for a in m:
            v.update(lee_ruido(a))
    for a, (n, _) in v.items():
        c.update(range(a, a + n))
    f, r = [x for x in range(ORG, ORG + len(datos())) if x not in c], []
    for x in f:
        if r and r[-1][1] == x:
            r[-1][1] = x + 1
        else:
            r.append([x, x + 1])
    print(len(f), ["%04X-%04X" % tuple(x) for x in r])
