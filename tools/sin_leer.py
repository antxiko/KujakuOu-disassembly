#!/usr/bin/env python3
"""Los textos de los guiones a los que no lleva ningun camino: tools/guion.py recorre todas las ordenes desde la lista de escenas y no pasa por ellos.

    sueltos(n)      [(direccion, bytes)] de la fase n; con 0, los de STDATA.COM que no alcanza ninguna de las siete fases
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import guion as G  # noqa: E402

LETRA = rb"[\x20\x21\x24-\x26\x28\x29\x2A\x2C\x30-\x3A\x3C\x3E\x3F\x40\x41\x5B-\x5D\x7B\xA1-\xDF]"
TEXTO = re.compile(rb"(?:" + LETRA + rb"|\x0D|\x0A)*" + LETRA + rb"{4}(?:" + LETRA + rb"|\x0D|\x0A)*\x0D[\x00-\x03]")
_g = {}


def guion(n):
    if n not in _g:
        _g[n] = G.Guion(n)
    return _g[n]


def huecos(n):
    if n:
        g = guion(n)
        c = g.cubierto()
        a = [x for x in range(g.fin_lista, len(g.fase)) if x not in c]
    else:
        g = guion(1)
        c = set().union(*(guion(k).cubierto() for k in range(1, 8)))
        a = [x for x in range(0xAF40, G.COMUN + len(g.st)) if x not in c]
    r = []
    for x in a:
        if r and r[-1][1] == x:
            r[-1][1] = x + 1
        else:
            r.append([x, x + 1])
    return g, r


def sueltos(n):
    g, r = huecos(n)
    o = []
    for a, z in r:
        b = bytes(g.b(i) for i in range(a, z))
        for m in TEXTO.finditer(b):
            t, p = m[0], a + m.start()
            # delante suele quedar parte de una orden (el numero del texto): el texto empieza en una marca o en letra
            k = 0
            for w in range(a, p + 4):                                  # si justo antes hay un "texto NNNN" que cae dentro, manda el
                if w + 2 < z and g.b(w) == 0 and p <= g.w(w + 1) < p + len(t):
                    k = g.w(w + 1) - p
                    break
            o.append((p + k, t[k:]))
    return o


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    for n in range(8):
        for a, t in sueltos(n):
            print("%d:%04X %s" % (n, a, G.legible(t)))
