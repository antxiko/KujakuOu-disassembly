#!/usr/bin/env python3
"""Compara lo que dibuja tools/formatos.py con la VRAM y la paleta de la maquina, a lo largo de la partida entera (tools/partida.json).

Cada vez que el juego espera un boton y hay una pantalla puesta, se dibuja esa pantalla con su figura desde el disco y se compara punto a punto el
rectangulo del dibujo (144 x 112, en 16, 16).

    coteja.py          la partida entera; dice cuantas pantallas y cuantos puntos
"""
import collections
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import jugador as J  # noqa: E402
import partida  # noqa: E402

VENTANA = (16, 16, 144, 112)
_e = {}


def etapa(n):
    if n not in _e:
        _e[n] = F.Etapa(n)
    return _e[n]


_d = {}


def dibuja(*q):
    if q not in _d:
        _d[q] = _dibuja(*q)
    return _d[q]


def _dibuja(et, pant, fig, fig2, boca, ojos, otra):
    e = etapa(et)
    l, p = e.pantalla(pant)
    s = []
    for f in (fig, fig2):
        if f < 0x80:
            t, a = e.ficha(f)
            if t >= 0xFD:
                if t != 0xFE:
                    o, z = e.monta(a)
                    s += o
                    p = e.colores(z, p)
            else:
                p = e.figura(l, f, boca, ojos, otra, p)
    return bytes(l.recorta(*VENTANA).p), p, s


def mira(m, est):
    """Un cotejo: (fase, pantalla, figura), puntos distintos y colores distintos; o None si ahora no hay nada que comparar."""
    et = m.lee(J.ETAPA)
    if et not in (1, 3, 4, 5, 6, 7, 8) or not m.lee(J.CARGADA) or m.lee(0xCCC0) == 0 or m.lee(0xCB71):
        return None
    pant = m.lee(0xCCC0)
    e = etapa(et)
    if pant not in e.pantallas() or e.ram[0x404 + pant] & 0x80:
        return None
    f = [m.lee(0xCB48) if m.lee(0xCB47) == 0xFF else 0xFF, m.lee(0xCB59) if m.lee(0xCB58) == 0xFF else 0xFF]
    hay = m.puntos(*VENTANA)
    mejor = None
    for b in (0, 1):
        for o in (0, 1):
            for k in (0, 1):
                l, p, s = dibuja(et, pant, f[0], f[1], b, o, k)
                d = 0 if l == hay else sum(1 for x, y in zip(l, hay) if x != y)
                if mejor is None or d < mejor[0]:
                    mejor = (d, p, s)
                if not d:
                    break
            if not mejor[0]:
                break
        if not mejor[0]:
            break
    pal = [((c >> 3) & 7, (c >> 6) & 7, c & 7) for c in m.pal]
    return (m.lee(J.FASE), pant, f[0], f[1]), mejor[0], sum(1 for x, y in zip(mejor[1], pal) if x != y), sprites(m, mejor[2])


def sprites(m, o):
    """Cuantos sprites de la figura no estan en la VRAM con su sitio, su dibujo y sus colores."""
    hay = set()
    for i in range(32):
        y, x, d = m.vram[0x6E00 + 4 * i], m.vram[0x6E01 + 4 * i], m.vram[0x6E02 + 4 * i]
        hay.add((x, y, bytes(m.vram[0x7000 + 8 * d:0x7020 + 8 * d]), bytes(m.vram[0x6C00 + 16 * i:0x6C10 + 16 * i])))
    return sum(1 for x, y, d, c in o if (x, y - 1, d, c) not in hay)


def corre(informa=None):
    q = partida.lee()
    vistas, ult = collections.OrderedDict(), [None]

    def cada(m, i):
        if not q["log"][i][1]:                                         # justo antes de apretar: la pantalla esta quieta
            return
        k = (m.lee(0xCCC0), m.lee(0xCB48), m.lee(0xCB59), m.lee(0xCB47), m.lee(J.FASE), m.lee(J.ETAPA))
        if k == ult[0]:
            return
        r = mira(m, None)
        if r and (r[0] not in vistas or r[1] < vistas[r[0]][0]):
            vistas[r[0]] = (r[1], r[2], r[3], m.cuadro)
            if informa:
                informa(r, m)
        if r and r[1] == 0:
            ult[0] = k
    J.repite(q["log"], cada)
    return vistas


def main():
    v = corre()
    mal = {k: x for k, x in v.items() if x[0]}
    for k, x in mal.items():
        print("distinta", k, x)
    print("%d combinaciones de pantalla y figura cotejadas; %d iguales punto a punto; paletas distintas: %d; figuras con sprites distintos: %d" % (len(v), len(v) - len(mal), sum(1 for x in v.values() if x[1]), sum(1 for x in v.values() if x[2])))
    if len(sys.argv) > 1:
        with open(sys.argv[1], "w", encoding="utf-8") as f:
            f.write("\n".join("%s %s" % x for x in v.items()))


if __name__ == "__main__":
    main()
