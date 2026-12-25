#!/usr/bin/env python3
"""Los dibujos del juego, hechos desde los ficheros del disco como los hace el programa.

La VRAM (128 KB, SCREEN 5: 1024 lineas de 256 puntos) se llena con los ficheros de cada etapa (listas de FILINT.COM, 0x3A0E); las pantallas y las figuras
son listas de casillas de 8 x 8 que se copian de ahi. La casilla c de la tanda t sale de x = 8 * (c & 31), y = 256 + 64 * t + 8 * (c >> 5) (MAIN.COM, 0x460C).

    e = Etapa(3)                la fase 2 (las etapas son 0 titulo, 1 fase 1, 2 escena, 3 a 8 fases 2 a 7, 9 batalla, 10 final)
    e.pantalla(5)               la pantalla 5: lienzo de colores y paleta
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import guion as G  # noqa: E402

FASE_A_ETAPA = {1: 1, 2: 3, 3: 4, 4: 5, 5: 6, 6: 7, 7: 8}
_f = {}


def fichero(n):
    if n not in _f:
        _f[n] = G.lee(n)
    return _f[n]


def listas():
    """{etapa: [(a la RAM?, fichero, direccion)]}, de FILINT.COM. Las direcciones de la VRAM, de 17 bits."""
    b = fichero("FILINT.COM")
    w = lambda a: b[a - 0x3900] | b[a - 0x38FF] << 8                   # noqa: E731
    out = {}
    for i in range(11):
        p, l = w(0x39F8 + 2 * i), []
        while b[p - 0x3900] != 0xFF:
            q = b[p - 0x3900]
            n = b[p - 0x38FF:p - 0x38F7].decode().strip() + ".COM"
            l.append((bool(q & 0x10), n, w(p + 9) + (0x4000 * q if not q & 0x10 else 0)))
            p += 11
        out[i] = l
    return out


def paleta_2(b, a):
    """Dieciseis colores a dos bytes: rojo y azul, verde."""
    return [(b[a + 2 * i] >> 4 & 7, b[a + 2 * i + 1] & 7, b[a + 2 * i] & 7) for i in range(16)]


def paleta_3(b, a, n=16):
    """A tres bytes: rojo, verde y azul. 0x477A: ld a,(hl) al nibble alto; ld d,(hl); ld e,(hl)."""
    return [(b[a + 3 * i] & 7, b[a + 3 * i + 1] & 7, b[a + 3 * i + 2] & 7) for i in range(n)]


def rgb(p):
    return [tuple(c * 255 // 7 for c in x) for x in p]


class Lienzo:
    """Una pantalla: un color de 0 a 15 por punto."""

    def __init__(self, an=256, al=212):
        self.an, self.al, self.p = an, al, bytearray(an * al)

    def recorta(self, x, y, an, al):
        o = Lienzo(an, al)
        for j in range(al):
            o.p[j * an:(j + 1) * an] = self.p[(y + j) * self.an + x:(y + j) * self.an + x + an]
        return o


def pinta_sprites(l, o):
    """Sprites de 16 x 16 en modo 2: el de menor numero tapa; con el bit 6 del color de la linea (CC), se mezcla (OR) con el de antes."""
    for j in range(l.al):
        lin, hecho = {}, {}
        for k, (x, y, d, c) in enumerate(o):
            if not y <= j < y + 16:
                continue
            f, col = j - y, c[j - y]
            bits = d[f] << 8 | d[f + 16]
            for i in range(16):
                if bits >> (15 - i) & 1 and 0 <= x + i < l.an:
                    if col & 0x40:
                        if x + i in lin:
                            lin[x + i] |= col & 15
                        else:
                            hecho[x + i] = col & 15
                    elif x + i not in lin:
                        lin[x + i] = (col & 15) | hecho.get(x + i, 0)
        for x, c in lin.items():
            l.p[j * l.an + x] = c


class Etapa:
    def __init__(self, n):
        self.n = n
        self.vram = bytearray(0x20000)
        self.ram = bytearray(0x10000)
        self.mete(0x1C000, fichero("BSDATA.COM"))
        self.mete(0x0C000, fichero("ASDATA.COM"))
        for ram, f, a in listas()[n]:
            b = fichero(f)
            if ram:
                self.ram[a:a + len(b)] = b
            else:
                self.mete(a, b)

    def mete(self, a, b):
        self.vram[a:a + len(b)] = b

    def w(self, a):
        return self.ram[a] | self.ram[a + 1] << 8

    # ------------------------------------------------------------ casillas
    def casilla(self, l, c, t, x, y):
        ox, oy = 8 * (c & 31), 256 + 64 * (t & 15) + 8 * (c >> 5)
        for j in range(8):
            if not 0 <= y + j < l.al:
                continue
            f = self.vram[(oy + j) * 128 + ox // 2:(oy + j) * 128 + ox // 2 + 4]
            for i, b in enumerate(f):
                p = (y + j) * l.an + x + 2 * i
                l.p[p], l.p[p + 1] = b >> 4, b & 15

    def fila(self, l, cs, t, x, y):
        for i, c in enumerate(cs):
            self.casilla(l, c, t, x + 8 * i, y)

    # ------------------------------------------------------------ las pantallas de una fase
    def pantallas(self):
        """Los numeros de las pantallas: la tabla de direcciones acaba donde empieza la primera."""
        return list(range(1, (self.w(0x420) - 0x420) // 2 + 1))

    def figuras(self):
        """Los numeros de las figuras, desde la 0: la tabla acaba donde empieza la primera ficha."""
        a, lim, n = self.w(0x400), 0x10000, 0
        while a + 3 * n < lim:
            lim = min(lim, self.w(a + 3 * n + 1))
            n += 1
        return list(range(n))

    def paleta(self, n):
        """La paleta de la pantalla n (0x633B): tabla en (0x0402)."""
        return paleta_2(self.ram, self.w(self.w(0x402) + 2 * (n - 1)))

    def pantalla(self, n):
        """(Lienzo, paleta). Las normales son 18 x 14 casillas en (16, 16); con el bit 7 de la tanda, 32 x 26 y la paleta detras (0x6953)."""
        t = self.ram[0x404 + n]
        a = self.w(0x420 + 2 * (n - 1))
        l = Lienzo()
        if t & 0x80:
            for f in range(26):
                self.fila(l, self.ram[a + 32 * f:a + 32 * f + 32], t, 0, 8 * f)
            return l, paleta_2(self.ram, a + 832)
        for f in range(14):
            self.fila(l, self.ram[a + 18 * f:a + 18 * f + 18], t, 16, 16 + 8 * f)
        return l, self.paleta(n)

    # ------------------------------------------------------------ las figuras (0x6378)
    def ficha(self, n):
        a = self.w(0x400) + 3 * n
        return self.ram[a], self.w(a + 1)

    def figura(self, l, n, boca=0, ojos=0, otra=0, p=None):
        """Pinta la figura n encima del lienzo y devuelve la paleta p con los colores que trae.
        boca, ojos y otra: 0 lo que se ve quieto, 1 la otra casilla de cada pareja (0x6597) o el otro trozo (0x64DA)."""
        t, a = self.ficha(n)
        p = list(p or [])
        if t == 0xFE:
            return p
        if t >= 0xFD:
            return self.sprites(l, a, p)
        while True:
            b = self.ram[a]
            if b & 0x80 and b != 0xFF:
                break
            doble = b == 0xFF
            a += doble
            f, c, al, an = self.ram[a:a + 4]
            a += 4
            d = 0x408 + 0x400 * f + 4 * (((c - 1) & 255) or 256)       # la cuenta de 0x6536, con sus djnz: la columna 1 da la vuelta y baja una fila
            x0, y0 = 2 * (d & 127), d >> 7
            for k in range(2 if doble else 1):
                for i in range(al * an):
                    v = self.ram[a]
                    a += 1
                    if v in (0xFE, 0xFF) and not doble:
                        v = self.ram[a + (boca if v == 0xFF else ojos)]
                        a += 2
                    if v and (not doble or k == otra):
                        self.casilla(l, v, t, x0 + 8 * (i % an), y0 + 8 * (i // an))
        return self.colores(a, p)

    def colores(self, a, p):
        """De a en adelante: el primer color, y parejas (rojo y azul, verde) hasta un FFh (0x661D)."""
        d = self.ram[a] & 15
        a += 1
        while p and self.ram[a] != 0xFF and d < 16:
            p[d] = (self.ram[a] >> 4 & 7, self.ram[a + 1] & 7, self.ram[a] & 7)
            d += 1
            a += 2
        return p

    def monta(self, a):
        """[(x, y, dibujo de 16 x 16, colores de linea)] de una ficha de sprites (0x48EB), y donde acaba."""
        m = fichero("MAIN.COM")
        w = lambda x: m[x - 0x4000] | m[x - 0x3FFF] << 8               # noqa: E731
        X, Y, an, _, t, _ = self.ram[a:a + 6]
        x0, y0 = 8 * (X - 1) + 16, 8 * (Y - 1) + 16
        a += 6
        o, x, y, k = [], x0, y0, 0
        while self.ram[a] != 0xFF:
            n = self.ram[a]
            a += 1
            if n == 0xFE:
                x, y, k = x0, y0, 0
                continue
            if n:
                q = (w(0x4A39 + 2 * t) + n // 4) * 128 + 32 * (n % 4)
                c = (w(0x4AF5 + 14) + n // 8) * 128 + 16 * (n % 8)
                o.append((x, y, bytes(self.vram[q:q + 32]), bytes(self.vram[c:c + 16])))
            k += 1
            x += 16
            if k == an:
                x, y, k = x0, y + 16, 0
        return o, a + 1

    def sprites(self, l, a, p):
        o, z = self.monta(a)
        pinta_sprites(l, o)
        return self.colores(z, p)

    # ------------------------------------------------------------ el retrato
    def retrato(self, l, cara=0, abierta=0):
        m = fichero("MAIN.COM")
        r = lambda x, n: m[x - 0x4000:x - 0x4000 + n]                  # noqa: E731
        for f in range(8):
            self.fila(l, r(0x5BE8 + 8 * f, 8), 11, 0x58 * 2, 0x48 * 2 + 8 * f)
        w = lambda x: m[x - 0x4000] | m[x - 0x3FFF] << 8               # noqa: E731
        self.fila(l, r(w(0x67EE + 2 * cara), 7), 11, 0x5C * 2, 0x4C * 2)
        b = w(0x6817 + 2 * (4 if abierta else cara))                   # al hablar alterna las bocas 0 y 4 (0x6754)
        for f in range(2):
            self.fila(l, r(b + 2 * f, 2), 11, 0x64 * 2, (0x58 + 4 * f) * 2)
        self.fila(l, r(0x680F if cara == 5 else 0x6813, 4), 11, 0x60 * 2, 0x50 * 2)
