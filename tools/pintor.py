#!/usr/bin/env python3
"""Lo que comparten las imagenes: de lienzo a imagen, rotulos en espanol y en ingles, y las reducidas."""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

FONDO, TINTA, SUAVE = (24, 24, 32), (240, 240, 240), (170, 170, 190)


def letra(t):
    for n in ("segoeui.ttf", "DejaVuSans.ttf"):
        try:
            return ImageFont.truetype(n, t)
        except OSError:
            pass
    return ImageFont.load_default(t)


def imagen(l, p, x=1):
    i = Image.frombytes("P", (l.an, l.al), bytes(l.p))
    i.putpalette(sum([list(c) for c in F.rgb(p)], []) + [0] * 720)
    i = i.convert("RGB")
    return i.resize((l.an * x, l.al * x), Image.NEAREST) if x > 1 else i


class Hoja:
    """Una hoja de dibujos con su nombre debajo, en dos idiomas. piezas: [(imagen, (es, en)), ...]"""

    def __init__(self, piezas, columnas, titulo=None, cuerpo=15):
        self.p, self.c, self.titulo, self.cuerpo = piezas, columnas, titulo, cuerpo

    def pinta(self, k):
        f, ft = letra(self.cuerpo), letra(self.cuerpo + 7)
        an = max(i.width for i, _ in self.p) + 10
        lin = [parte(t[k], f, an - 8) for _, t in self.p]
        filas = [self.p[i:i + self.c] for i in range(0, len(self.p), self.c)]
        altos = []
        for j, fl in enumerate(filas):
            n = max(len(x) for x in lin[j * self.c:j * self.c + self.c])
            altos.append(max(i.height for i, _ in fl) + 8 + n * (self.cuerpo + 5))
        cab = self.cuerpo + 24 if self.titulo else 6
        o = Image.new("RGB", (an * min(self.c, len(self.p)) + 6, sum(altos) + cab), FONDO)
        d = ImageDraw.Draw(o)
        if self.titulo:
            d.text((8, 6), self.titulo[k], font=ft, fill=TINTA)
        y = cab
        for j, fl in enumerate(filas):
            h = max(i.height for i, _ in fl)
            for i, (im, _) in enumerate(fl):
                x = 6 + i * an
                o.paste(im, (x + (an - 6 - im.width) // 2, y + h - im.height))
                for q, t in enumerate(lin[j * self.c + i]):
                    d.text((x + (an - 6) // 2, y + h + 4 + q * (self.cuerpo + 5)), t, font=f, fill=SUAVE, anchor="ma")
            y += altos[j]
        return o


def parte(t, f, an):
    """El texto, en renglones que caben."""
    o, cur = [], ""
    for w in t.split(" "):
        if cur and f.getlength(cur + " " + w) > an:
            o.append(cur)
            cur = w
        else:
            cur = (cur + " " + w).strip()
    return o + [cur]


def guarda(im, carpeta, nombre, peq=True):
    im.save(os.path.join(carpeta, nombre + ".png"), optimize=True)
    if peq and im.width > 900:
        k = -(-im.width // 900)
        im.resize((im.width // k, im.height // k), Image.BOX).save(os.path.join(carpeta, nombre + "_peq.png"), optimize=True)


def guarda_dos(h, carpeta, nombre):
    guarda(h.pinta(0), carpeta, nombre)
    guarda(h.pinta(1), carpeta, nombre + "_en")
