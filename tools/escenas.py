#!/usr/bin/env python3
"""Los GIF: la partida de tools/partida.json jugada por el propio juego en nuestra maquina, con sus teclas y sin tocar la memoria. Se mira la pantalla
cada seis cuadros y cada imagen dura lo que duro de verdad. Los que no salen de esa partida (DESVIOS) la dejan en un punto y siguen con otras teclas.

    escenas.py CARPETA [nombres]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import buscador as B  # noqa: E402
import interprete as I  # noqa: E402
import jugador as J  # noqa: E402
import partida as P  # noqa: E402

PASO = 6
# nombre: (desde que cuadro de la partida, hasta cual)
ESCENAS = {
    "historia": (2200, 3270), "primer_combate": (3650, 4800), "el_alcalde": (5950, 7000), "yaobikuni": (11150, 12800), "la_hermana_escapa": (12640, 13250),
    "entre_fases": (20900, 27500), "sello_de_onimaru": (37050, 39200), "wakahiko": (43300, 45200), "piedra_angular_a_salvo": (48000, 49400), "rescate_de_midori": (54800, 57800), "en_barca": (60250, 61800), "biwa": (62600, 64700),
    "el_remolino": (66000, 69900), "templo_submarino": (73700, 77900), "kusanagi": (80400, 81700), "asaka": (83900, 86100), "nace_la_nave": (108500, 110880), "a_la_piramide": (112700, 115100), "por_la_piramide": (122900, 124400),
    "ashura": (147200, 152300), "belcebu": (152350, 155560), "barquero": (159500, 161000), "magatsuinu": (169400, 171650), "raijin": (172300, 174600), "espejo_de_yata": (177700, 181150), "orochi_despierta": (184400, 187300),
    "batalla_final": (207450, 212500), "victoria": (218000, 223500)}


def exacta(i):
    """A paleta sin cambiar ni un color: el MSX2 no da mas de dieciseis a la vez."""
    import numpy as np
    from PIL import Image
    a = np.asarray(i.convert("RGB")).astype(np.int32)
    k = a[..., 0] << 16 | a[..., 1] << 8 | a[..., 2]
    cs, ind = np.unique(k, return_inverse=True)
    assert len(cs) <= 64, len(cs)
    r = Image.fromarray(ind.reshape(k.shape).astype(np.uint8), "P")
    r.putpalette([c for x in cs for c in (int(x) >> 16, int(x) >> 8 & 255, int(x) & 255)])
    return r


def guarda_gif(fs, ruta):
    """[(imagen, milisegundos)]; junta las iguales."""
    ims, ds = [], []
    for i, d in fs:
        if ims and ims[-1].tobytes() == i.tobytes():
            ds[-1] += d
        else:
            ims.append(i)
            ds.append(d)
    q = [exacta(i.resize((512, 424), 0)) for i in ims]
    q[0].save(ruta, save_all=True, append_images=q[1:], duration=[max(20, min(4000, d)) for d in ds], loop=0, optimize=True)
    print("%-28s %3d imagenes, %5.1f s, %4d KB" % (os.path.basename(ruta), len(q), sum(ds) / 1000, os.path.getsize(ruta) // 1024), flush=True)


class Camara:
    """Mira la pantalla cada PASO cuadros mientras la partida anda."""

    def __init__(self, m):
        self.m, self.fs = m, []

    def anda(self, hasta):
        while self.m.cuadro < hasta:
            self.m.corre(min(PASO, hasta - self.m.cuadro))
            self.fs.append((self.m.foto(), PASO * 1000 // 60))


def de_la_partida(c, cuales):
    q = P.lee()
    v = sorted((a, z, n) for n, (a, z) in ESCENAS.items() if n in cuales)
    import maquina
    m, cam, i = maquina.Maquina(), {}, 0
    log = q["log"]
    fin = max([z for _, z, _ in v] or [0])
    while m.cuadro < fin:
        act = [n for a, z, n in v if a <= m.cuadro < z]
        sig = log[i][0] if i < len(log) else fin
        lim = min([sig, fin] + [x for a, z, _ in v for x in (a, z) if x > m.cuadro])
        if m.cuadro >= sig:
            k = log[i][1]
            m.tecla(*(k.split("+") if k else ()))
            i += 1
            continue
        if act:
            m.corre(min(PASO - m.cuadro % PASO, lim - m.cuadro))
            if m.cuadro % PASO == 0:
                f = m.foto()
                for n in act:
                    cam.setdefault(n, []).append((f, PASO * 1000 // 60))
        else:
            m.corre(lim - m.cuadro)
        for a, z, n in v:
            if n in cam and m.cuadro >= z:
                guarda_gif(cam.pop(n), os.path.join(c, n + ".gif"))


def en(cuadro):
    """La partida, parada en un cuadro, y las manos libres para seguir de otra manera."""
    q = P.lee()
    log = [x for x in q["log"] if x[0] <= cuadro]
    b = B.Buscador(os.devnull)
    J.repite(log, m=b.m)
    b.m.tecla()
    return b


def camino(b, fs, *pasos):
    """Cada paso, un renglon de un menu (numero), una casilla ("c12") o nada mas que esperar. Graba mientras."""
    b.m.cada = lambda m: m.cuadro % PASO == 0 and fs.append((m.foto(), PASO * 1000 // 60))
    for p in pasos:
        b.sigue()
        if isinstance(p, str):
            b.senyala(int(p[1:]))
        else:
            b.elige(p)
    b.sigue()
    b.m.corre(60)
    b.m.cada = None


def ogino(c):
    """En la ciudad de Izumo, mirando el cartel de Young Jump: sale el autor."""
    b, fs = en(29950), []
    vm, e = b.vm(), None
    q = b.sigue()
    e = b.estado(q)
    cas = next(k for k in range(1, 64) if da(vm, e, k))
    print("la casilla del cartel:", cas)
    camino(b, fs, 2, 1, "c%d" % cas)
    guarda_gif(fs, os.path.join(c, "ogino.gif"))


def da(vm, e, k):
    """Si senyalando ahi se llega al texto del cartel (VSDAT2 0x2C02)."""
    e = e.copia()
    vm.anda(e, 2)
    q, _ = vm.anda(e, 1)
    if q != "casilla":
        return False
    e.a, e.de = k, e.de + 1
    g, n = vm.g, 0
    while n < 9:
        op, x, l = g.ins[e.de]
        if op == 0 and x[0] == 0x2C02:
            return True
        if op in (1, 2, 3, 0x0D):
            return False
        e.de = next(d for t, d in x[0] if t >= e.a) if op == 0x42 else x[0] if op in (0x0C, 0x1A) else e.de + l
        n += 1
    return False


def mal_final(c):
    """Atacando a Ashura cuatro veces: el final malo, del que no se vuelve."""
    b, fs = en(148950), []
    b.m.cada = lambda m: m.cuadro % PASO == 0 and fs.append((m.foto(), PASO * 1000 // 60))
    while b.m.lee(0xCCC0) != 14:
        assert b.estado(b.sigue()).de == 0x101E, hex(b.estado("menu").de)
        g, largo, v = b.guarda(), len(fs), b.v(0)
        for k in range(10):                                            # que no lo mate ella antes
            b.repon(g)
            del fs[largo:]
            b.m.corre(1 + 4 * k)
            b.elige(6)
            try:
                b.espera(2500, 0x360C)
                while b.m.z.pc != 0x5D50 and b.m.lee(0xCCC0) != 14:
                    b.pulsa("espacio")
                    b.espera(2500)
            except RuntimeError:
                break
            if 12 < b.v(0) <= v:
                break
    b.m.corre(300)
    b.m.cada = None
    print("pantalla", b.m.lee(0xCCC0), "ataques", b.v(0x18))
    guarda_gif(fs, os.path.join(c, "mal_final.gif"))


def voz_del_cielo(c):
    """Muriendo ante Yaobikuni: la voz que hace retroceder el tiempo. Se dejan pasar los turnos hasta caer."""
    b, fs = en(11990), []
    while b.estado(b.sigue()).de != 0xAF76:
        b.elige(0)
    while True:
        b.sigue()
        g = b.guarda()
        v = b.v(0)
        b.m.cada = lambda m: m.cuadro % PASO == 0 and fs.append((m.foto(), PASO * 1000 // 60))
        del fs[:]
        peor = None
        for k in range(8):
            b.repon(g)
            b.m.corre(1 + 5 * k)
            del fs[:]
            b.elige(3)                                                 # sacar la escama no sirve de nada, y ella pega igual
            b.sigue()
            b.elige(0)
            q = b.sigue()
            w = b.v(0)
            muere = w > v or w == 0
            if peor is None or muere or w < peor[0]:
                if b.estado(q).de == 0xAF76 or muere:
                    peor = (w, b.guarda(), muere, list(fs))
            if muere:
                break
        b.repon(peor[1])
        if peor[2]:
            break
    b.m.cada = None
    guarda_gif(peor[3], os.path.join(c, "voz_del_cielo.gif"))


def conjuros(c, cuales=None):
    """Los conjuros, uno por uno, contra el Udaisho y otros: el dibujo es el mismo contra cualquiera."""
    for nom, cuadro, ren in (("conjuro_hayakuji", 128940, (2, 0)), ("conjuro_indra", 128940, (2, 1)), ("conjuro_fudo", 128940, (2, 2)), ("conjuro_kannon", 128940, (2, 3)), ("conjuro_marishiten", 128940, (2, 5)), ("conjuro_mayukiri", 128940, (2, 4)),
                             ("conjuro_hatten", 128940, (2, 6, 0)), ("conjuro_shitenno", 128940, (2, 6, 1))):
        if cuales and nom not in cuales:
            continue
        b, fs = en(cuadro), []
        while b.estado(b.sigue()).de not in B.COMBATES:
            b.elige(0)
        camino(b, fs, *ren)
        guarda_gif(fs, os.path.join(c, nom + ".gif"))


def titulo(c):
    """De encender al titulo, sin tocar nada."""
    import maquina
    m, fs = maquina.Maquina(), []
    m.corre(640)
    while m.cuadro < 1900:
        m.corre(PASO)
        fs.append((m.foto(), PASO * 1000 // 60))
    guarda_gif(fs, os.path.join(c, "titulo.gif"))


DESVIOS = {"titulo": titulo, "ogino": ogino, "mal_final": mal_final, "voz_del_cielo": voz_del_cielo, "conjuros": conjuros}


def main():
    sys.stdout.reconfigure(encoding="utf-8", line_buffering=True)
    c, cuales = sys.argv[1], sys.argv[2:] or list(ESCENAS) + list(DESVIOS)
    de_la_partida(c, cuales)
    for n in cuales:
        if n in DESVIOS:
            DESVIOS[n](c)
        elif n.startswith("conjuro_"):
            conjuros(c, (n,))


if __name__ == "__main__":
    main()
