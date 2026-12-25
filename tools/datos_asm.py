#!/usr/bin/env python3
"""Los listados de los ficheros de datos: los guiones, las pantallas, la musica y los mensajes. Cada uno, en ensamblador, da su fichero byte a byte.

    datos_asm.py        escribe src/<fichero>.asm de todos los de FICHEROS
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import guion as G  # noqa: E402
import musicas as M  # noqa: E402
import sin_leer  # noqa: E402
import textos as T  # noqa: E402

# fichero: (direccion, que es)
FICHEROS = {"VSDAT%d.COM" % n: (0, "el guion de la fase %d. Va en la VRAM, en 0x7680, y se nombra desde 0x0000" % n) for n in range(1, 8)}
FICHEROS.update({"STDATA.COM": (0xAD00, "el guion comun: combates, conjuros, objetos y mensajes. Va en 0x1D00 y se nombra desde 0xAD00"),
                 "ATDATA.COM": (0xAD00, "una version anterior de STDATA.COM. No la carga nadie"), "JKDATA.COM": (0xB000, "los mensajes de la batalla final. Va en 0x3000 y se nombra desde 0xB000"),
                 "MJDATA.COM": (0x2900, "el texto del final"), "MCDATA.COM": (0x7800, "las musicas y los ruidos")})
FICHEROS.update({"MPDAT%d.COM" % n: (0x400, "las pantallas y las figuras de la fase %d" % n) for n in range(1, 8)})
CAMPOS = ("resistencia", "ataque", "defensa", "% de pegar primero", "marcas")


def listado(f):
    return f.split(".")[0].lower()


class Salida:
    def __init__(self, f):
        self.f, (self.org, self.que) = f, FICHEROS[f]
        self.b = G.lee(f)
        self.t = ["; Kujaku Ou (Pony Canyon, 1988) para MSX2: %s: %s." % (f, self.que), "; Lo escribe tools/datos_asm.py desde el disco; ensamblado, da el fichero byte a byte.", "", "    org 0x%04x" % self.org, ""]
        self.a = self.org

    def pon(self, n, que="", etiqueta=None, por=16):
        """Los n bytes siguientes, con su explicacion en el primer renglon."""
        if etiqueta:
            self.t.append(etiqueta + ":")
        for i in range(0, n, por):
            d = self.b[self.a - self.org + i:self.a - self.org + min(n, i + por)]
            self.t.append(("    defb " + ",".join("0x%02x" % x for x in d)).ljust(60) + " ; %04x%s" % (self.a + i, "  " + que if que and not i else ""))
        self.a += n

    def titulo(self, x):
        self.t += ["", "; " + "=" * 8 + " " + x]

    def escribe(self):
        assert self.a == self.org + len(self.b), (self.f, hex(self.a), hex(self.org + len(self.b)))
        with open(os.path.join(G.RAIZ, "src", listado(self.f) + ".asm"), "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(self.t) + "\n\n    end\n")


def limpia(t):
    return t.replace("\n", " ")


def guion(f):
    """Un guion: ordenes, textos con su traduccion, tablas y lo que no lee nadie."""
    s = Salida(f)
    tr = T.tabla()
    if f.startswith("VS"):
        gs = [sin_leer.guion(int(f[5]))]
    elif f == "STDATA.COM":
        gs = [sin_leer.guion(n) for n in range(1, 8)]
    else:
        gs = [G.Guion(n, "ATDATA.COM") for n in range(1, 8)]
    ins, sal, tex, tab = {}, set(), {}, {}
    fin = s.org + len(s.b)
    for g in gs:
        for a, v in g.ins.items():
            if s.org <= a < fin:
                ins[a] = (v, g)
        sal |= {a for a in g.saltos if s.org <= a < fin}
        for a, t in T.segmentos(g).items():
            if s.org <= a < fin:
                tex[a] = t
        tab.update({a: "tabla de numeros" for a in g.tablas if s.org <= a < fin})
    g = gs[0]
    if f.startswith("VS"):
        s.titulo("Los enemigos: nombre (en STDATA.COM), figura y ki que deja")
        nom = {a: G.legible(t) for a, t in T.nombres().items()}
        while s.a < 0x100:
            w = g.w(s.a)
            s.pon(4, "%d: %s, figura %d, ki %d" % (s.a // 4, nom[w], g.b(s.a + 2), g.b(s.a + 3)) if w != 0xFFFF else "")
        s.titulo("La lista de la fase: cada numero de escena y sus guiones, por orden")
        s.pon(1, "la fase")
        for e, l in g.escenas:
            if s.a == 0x101 and g.w(s.a) >= 0x100:
                s.pon(2 * len(l), "guiones: " + " ".join("%04X" % x for x in l), por=32)
                continue
            s.pon(2, "escena %d" % e)
            s.pon(2 * len(l), "guiones: " + " ".join("%04X" % x for x in l), por=32)
        s.pon(2, "fin")
        s.titulo("Los guiones")
    else:
        s.titulo("Las siete fases: vida, ataque, defensa y ki con que se empieza")
        s.pon(2, "el guion que corre al volver de perder la batalla final")
        for i in range(7):
            s.pon(4, "fase %d" % (i + 1))
        s.titulo("Los 51 enemigos: " + ", ".join(CAMPOS))
        nb = [G.legible(T.nombres()[sin_leer.guion(1).w(4 * i)]) for i in range(51)]
        for i in range(51):
            s.pon(5, "%d: %s" % (i, nb[i]))
        s.titulo("Sus nombres")
        for a, t in sorted(T.nombres().items()):
            assert a == s.a, (hex(a), hex(s.a))
            s.pon(len(t) + 1, "%s = %s" % (G.legible(t), tr[("STDATA.COM", a)][1]))
        s.titulo("Los guiones de los combates")
    suel = dict(sin_leer.sueltos(int(f[5]) if f.startswith("VS") else 0)) if f != "ATDATA.COM" else {}
    marcas = sorted(set(ins) | set(tex) | set(tab) | set(suel) | {fin})
    while s.a < fin:
        a = s.a
        if a in ins:
            v, q = ins[a]
            s.pon(v[2], limpia(q.linea(a)) if v[0] != 0 else "texto %04X" % v[1][0], ("g_%04X" % a) if a in sal else None)
        elif a in tex or a in suel:
            t = tex.get(a) or suel[a]
            r = tr.get((f, a))
            s.pon(len(t), "«%s»%s" % (G.legible(t), " = " + r[1] if r else ""), "t_%04X" % a)
            if a not in tex:
                s.t[-1] += " [no lo lee ningun guion]"
        else:
            z = min(x for x in marcas if x > a)
            s.pon(z - a, tab.get(a, "no llega ningun guion"), ("n_%04X" % a) if a in tab else None)
    s.escribe()


def pantallas(f):
    s = Salida(f)
    e = F.Etapa(F.FASE_A_ETAPA[int(f[5])])
    fig, pal = e.w(0x400), e.w(0x402)
    s.pon(2, "la tabla de las figuras: %04X" % fig)
    s.pon(2, "la tabla de las paletas: %04X" % pal)
    ps = e.pantallas()
    s.pon(0x1C, "de que tanda de casillas es cada pantalla; con el bit 7, a pantalla entera")
    dirs = {e.w(0x41E + 2 * n): n for n in ps}
    for n in ps:
        s.pon(2, "pantalla %d: %04X" % (n, e.w(0x41E + 2 * n)))
    fin = 0x400 + len(s.b)
    pals = {}
    for n in ps:
        if not e.ram[0x404 + n] & 0x80:
            pals.setdefault(e.w(pal + 2 * (n - 1)), []).append(n)
    figs = {}
    for n in e.figuras():
        t, a = e.ficha(n)
        figs.setdefault(a, []).append((n, t))
    marcas = sorted(set(dirs) | set(pals) | set(figs) | {fig, pal, fin})
    while s.a < fin:
        a = s.a
        z = min(x for x in marcas if x > a)
        if a in dirs:
            n = dirs[a]
            if e.ram[0x404 + n] & 0x80:
                s.titulo("Pantalla %d, entera: 26 filas de 32 casillas y su paleta" % n)
                s.pon(832, por=32)
                s.pon(32, "la paleta: rojo y azul, verde")
            else:
                s.titulo("Pantalla %d: 14 filas de 18 casillas" % n)
                s.pon(252, por=18)
        elif a == pal:
            s.titulo("Las paletas de las pantallas")
            s.pon(min(z - a, 2 * len(ps)), "donde esta la de cada una")
        elif a in pals:
            s.pon(min(32, z - a), "paleta de la pantalla " + ", ".join(map(str, pals[a])))
        elif a == fig:
            s.titulo("Las figuras: tanda de casillas (o FFh, FEh y FDh si son sprites) y direccion")
            for n in e.figuras():
                t, q = e.ficha(n)
                s.pon(3, "figura %d: tanda %02X, %04X" % (n, t, q))
        elif a in figs:
            s.titulo("Figura " + ", ".join("%d" % n for n, _ in figs[a]) + (" (sprites)" if figs[a][0][1] >= 0xFD else " (casillas: fila, columna, alto, ancho...)"))
            s.pon(z - a)
        else:
            s.pon(z - a, ("direcciones de paletas que no usa ninguna pantalla" if pal < a < fig else "sin explicar") if any(e.ram[a:z]) else "ceros")
    s.escribe()


def musica(f):
    s = Salida(f)
    for i, m in enumerate(M.musicas()):
        s.pon(6, "musica %d: %s" % (i, " ".join("%04X" % x for x in m)))
    ini = {x: "musica %d, canal %s" % (i, "ABC"[k]) for i, m in enumerate(M.musicas()) for k, x in enumerate(m)}
    v, rini, rv = {}, {}, {}
    for a in ini:
        M.lee_partitura(a, v)
    for i, m in enumerate(M.ruidos()):
        for k, x in enumerate(m):
            rini.setdefault(x, []).append("%d%s" % (i, "ABC"[k]))
            rv.update(M.lee_ruido(x))
    fin = 0x7800 + len(s.b)
    while s.a < fin:
        a = s.a
        if a == M.T_RUIDOS:
            s.titulo("Los ruidos")
            for i, m in enumerate(M.ruidos()):
                s.pon(6, "ruido %d: %s" % (i, " ".join("%04X" % x for x in m)))
            continue
        if a in ini:
            s.titulo(ini[a][0].upper() + ini[a][1:])
        if a in rini:
            s.titulo("Ruido " + ", ".join(rini[a]))
        if a in v:
            s.pon(v[a][0], v[a][1])
        elif a in rv:
            s.pon(*rv[a])
        else:
            z = a
            while z < fin and z not in v and z not in rv and z != M.T_RUIDOS:
                z += 1
            s.pon(z - a, "un fin al que no se llega" if s.b[a - 0x7800] == 0xFF else "sin explicar")
    s.escribe()


def mensajes(f):
    s = Salida(f)
    tr = T.tabla()
    n = 0x15
    d = [s.b[2 * i] | s.b[2 * i + 1] << 8 for i in range(n)]
    for i in range(n):
        s.pon(2, "mensaje %d: %04X" % (i, d[i]))
    for i, a in enumerate(d):
        assert a == s.a
        z = d[i + 1] if i + 1 < n else s.org + len(s.b)
        r = tr[(f, a - 0x8000)]
        s.pon(z - a, "«%s» = %s" % (r[0], r[1]), "t_%04X" % a)
    s.escribe()


def final(f):
    s = Salida(f)
    tr = T.tabla()
    txt = {a: x for a, x in T.mj()}
    a = 0
    while a < len(s.b):
        z = a
        while s.b[z] not in (0xFE, 0xFF):
            z += 1 + (s.b[z] in (0xFC, 0xFD))
        o = txt.get(a, "").strip()
        r = tr.get((f, 0x2900 + a))
        s.pon(z + 1 - a, ("«%s»" % o + (" = " + r[1] if r and r[1] != "(sigue)" else "")) if o else "", por=32)
        a = z + 1
    s.escribe()


def main():
    for f in FICHEROS:
        (guion if f[:2] in ("VS", "ST", "AT") else pantallas if f.startswith("MP") else musica if f.startswith("MC") else mensajes if f.startswith("JK") else final)(f)
    print("%d listados de datos" % len(FICHEROS))


if __name__ == "__main__":
    main()
