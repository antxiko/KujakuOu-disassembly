#!/usr/bin/env python3
"""El lenguaje en que esta escrito el juego: MAIN.COM lo interpreta (0x5173) y tiene 93 ordenes (tabla de rutinas en 0x518D).

El guion de cada fase es VSDATn.COM, que se carga en la VRAM (0x7680) y se nombra con direcciones desde 0x0000; el comun a todas es STDATA.COM, que se
carga en 0x1D00 y se nombra desde 0xAD00 (0x5AA1 hace la cuenta). Aqui se lee siguiendo el flujo desde la lista de escenas (0x0101).

    guion.py N         el guion de la fase N, desmontado
    Guion(n).ins       {direccion: (orden, operandos, largo)}
"""
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
COMUN = 0xAD00
# orden: (nombre, operandos): b un byte, v una variable, w un numero de 16 bits, d direccion a la que se sigue, c rutina a la que se llama,
#        t texto, m menu y detras una direccion por renglon, r pares (hasta, direccion), s direcciones segun el acumulador, n tabla de numeros
ORDENES = {
    0x00: ("texto", "t"), 0x01: ("menu", "m"), 0x02: ("fin", ""), 0x03: ("repite", ""), 0x04: ("segun_escena", "r"), 0x05: ("llama", "c"),
    0x06: ("sigue_en", "d"), 0x07: ("fin_doble", ""), 0x08: ("sigue_en_", "d"), 0x09: ("pantalla", "w"), 0x0A: ("pon_1", "v"), 0x0B: ("si_no_0_haz", "v"),
    0x0C: ("ve_y_vuelve", "c"), 0x0D: ("vuelve", ""), 0x0E: ("nada", ""), 0x0F: ("a=", "v"), 0x10: ("a=", "b"), 0x11: ("a+=", "v"), 0x12: ("a+=", "b"),
    0x13: ("guarda_a_en", "v"), 0x14: ("apila_a", ""), 0x15: ("desapila_a", ""), 0x16: ("a*=", "v"), 0x17: ("a*=", "b"), 0x18: ("a=tabla", "n"),
    0x19: ("si_a_es", "bd"), 0x1A: ("salta", "d"), 0x1B: ("segun_a", "s"), 0x1C: ("si_no_0", "vd"), 0x1D: ("si_0", "vd"), 0x1E: ("a=suerte_%", ""),
    0x1F: ("a-=", "v"), 0x20: ("a&=", "v"), 0x21: ("a&=", "b"), 0x22: ("a=varia_a", ""), 0x23: ("a+-=", "v"), 0x24: ("pantalla_a", ""),
    0x25: ("figura", "b"), 0x26: ("figura_a", ""), 0x27: ("nada_27", ""), 0x28: ("quita_figuras", ""), 0x29: ("sitio=a", ""), 0x2A: ("nombre=a", ""),
    0x2B: ("cara_0", ""), 0x2C: ("cara_1", ""), 0x2D: ("cara_2", ""), 0x2E: ("cara_3", ""), 0x2F: ("cara_4", ""), 0x30: ("a-=", "b"), 0x31: ("suena", "b"),
    0x32: ("suena_a", ""), 0x33: ("espera_direccion", ""), 0x34: ("figura_2", "b"), 0x35: ("figura_2_a", ""), 0x36: ("quita_figura_2", ""),
    0x37: ("orden_37", ""), 0x38: ("orden_38", ""), 0x39: ("orden_39", ""), 0x3A: ("orden_3A", ""), 0x3B: ("orden_3B", ""), 0x3C: ("orden_3C", ""),
    0x3D: ("espera", "b"), 0x3E: ("si_fase_es", "bd"), 0x3F: ("salta_dos", "bb"), 0x40: ("senyala", ""), 0x41: ("marca_mapa", ""),
    0x42: ("segun_a_hasta", "r"), 0x43: ("mapa_visto", ""), 0x44: ("orden_44", ""), 0x45: ("orden_45", ""), 0x46: ("nada_46", ""), 0x47: ("orden_47", ""),
    0x48: ("nada_48", ""), 0x49: ("relampago", ""), 0x4A: ("orden_4A", ""), 0x4B: ("graba", ""), 0x4C: ("acaba_escena", ""), 0x4D: ("a+=", "v"),
    0x4E: ("a+=", "b"), 0x4F: ("llama_4F", "c"), 0x50: ("nada_50", ""), 0x51: ("nada_51", ""), 0x52: ("orden_52", ""), 0x53: ("orden_53", ""),
    0x54: ("nada_54", ""), 0x55: ("pinta_marco", ""), 0x56: ("a=azar_hasta_a", ""), 0x57: ("nada_57", ""), 0x58: ("orden_58", ""), 0x59: ("cara_de_golpe", ""),
    0x5A: ("orden_5A", ""), 0x5B: ("orden_5B", ""), 0x5C: ("color", "bbb"),
}
LARGOS = {(5, 0x153): 17, (5, 0x16F2): 2}                              # tablas de segun_a cuyo final no se ve en ellas
FIN = {0x02, 0x03, 0x06, 0x07, 0x08, 0x0D, 0x1A, 0x1B, 0x01, 0x04, 0x42}


def lee(n):
    with open(os.path.join(RAIZ, "work", "disco", n), "rb") as f:
        return f.read()


class Guion:
    def __init__(self, n, comun="STDATA.COM"):
        self.n = n
        self.fase, self.st = lee("VSDAT%d.COM" % n) if n else b"", lee(comun)
        self.ins, self.textos, self.menus, self.tablas, self.saltos, self.raros = {}, {}, {}, {}, {}, []
        self.escenas = []                                              # [(escena, [guiones])]
        self.llamados = set()
        if n:
            a = 0x101
            while True:
                w = self.w(a)
                a += 2
                if w == 0xFF:
                    break
                if w >= 0x100 and not self.escenas:                    # la fase 7 no pone numero a la primera
                    self.escenas.append((0, []))
                if w < 0x100:
                    self.escenas.append((w, []))
                    continue
                self.escenas[-1][1].append(w)
                self.saltos.setdefault(w, set()).add(a - 2)
            self.fin_lista = a
            self.sigue([x for _, l in self.escenas for x in l])

    def es(self, a):
        return 0 <= a < len(self.fase) or 0 <= a - COMUN < len(self.st)

    def b(self, a):
        return self.st[a - COMUN] if a >= COMUN else self.fase[a]

    def w(self, a):
        return self.b(a) | self.b(a + 1) << 8

    def texto(self, a):
        """Los bytes hasta el que lo acaba, incluido."""
        z = a
        while self.b(z) not in (0, 1, 2, 3):
            z += 1
        return bytes(self.b(i) for i in range(a, z + 1))

    def sigue(self, pend):
        pend = list(pend)
        while pend:
            a = pend.pop()
            senyala = False                                            # detras de senyala, el acumulador es una casilla: de 00 a 3F
            while a not in self.ins:
                if not self.es(a) or self.b(a) not in ORDENES:
                    self.raros.append(a)
                    break
                op = self.b(a)
                p, args = a + 1, []
                for k in ORDENES[op][1]:
                    if k in "bv":
                        args.append(self.b(p))
                        p += 1
                    elif k in "wdctn":
                        v = self.w(p)
                        args.append(v)
                        p += 2
                        if k in "dc":
                            pend.append(v)
                            self.saltos.setdefault(v, set()).add(a)
                            if k == "c":
                                self.llamados.add(v)
                        elif k == "t":
                            self.textos.setdefault(v, set()).add(a)
                        elif k == "n":
                            self.tablas.setdefault(v, set()).add(a)
                    elif k == "m":
                        v = self.w(p)
                        p += 2
                        t = self.texto(v)
                        self.menus.setdefault(v, set()).add(a)
                        l = [self.w(p + 2 * i) for i in range(t.count(13))]
                        p += 2 * len(l)
                        args += [v, l]
                        for v in l:
                            pend.append(v)
                            self.saltos.setdefault(v, set()).add(a)
                    elif k == "r":
                        l = []
                        while True:
                            l.append((self.b(p), self.w(p + 1)))
                            p += 3
                            pend.append(l[-1][1])
                            self.saltos.setdefault(l[-1][1], set()).add(a)
                            t = self.escenas[-1][0] if op == 4 else 0x3F if senyala else 0x63
                            if l[-1][0] >= t or not senyala and (not self.es(p + 2) or self.b(p) < l[-1][0] or not self.es(self.w(p + 1))):
                                break
                        args.append(l)
                    elif k == "s":
                        l = []                                         # la tabla acaba donde empieza el primer destino, o algo ya leido
                        while len(l) < LARGOS.get((self.n, a), 99) and p + 1 < (0x10000) and self.es(p + 1) and (not l or p < min([x for x in l if x > a] or [0xFFFF])) and p not in self.saltos and self.es(self.w(p)):
                            l.append(self.w(p))
                            p += 2
                        args.append(l)
                        for v in l:
                            pend.append(v)
                            self.saltos.setdefault(v, set()).add(a)
                self.ins[a] = (op, args, p - a)
                if op in FIN:
                    break
                senyala = op == 0x40
                a = p

    def cubierto(self):
        c = set()
        for a, (_, _, n) in self.ins.items():
            c.update(range(a, a + n))
        for t in list(self.textos) + list(self.menus):
            c.update(range(t, t + len(self.texto(t))))
        return c

    def linea(self, a):
        op, args, _ = self.ins[a]
        nom, f = ORDENES[op]
        o = []
        for k, v in zip(f, args if f != "m" else [args]):
            if k == "t":
                o.append("%04X «%s»" % (v, legible(self.texto(v))))
            elif k == "m":
                o.append("%04X [%s]" % (v[0], " / ".join("%s ->%04X" % (legible(x), y) for x, y in zip(self.texto(v[0]).split(b"\r"), v[1]))))
            elif k == "r":
                o.append(" ".join("<=%02X:%04X" % x for x in v))
            elif k == "s":
                o.append(" ".join("%04X" % x for x in v))
            elif k == "v":
                o.append("v%02X" % v)
            else:
                o.append(("%02X" if k == "b" else "%04X") % v)
        return "%s %s" % (nom, " ".join(o))


HI = "を" + "ぁぃぅぇぉゃゅょっーあいうえおかきくけこさしすせそたちつてとなにぬねのはひふへほまみむめもやゆよらりるれろわん"
KA = "ヲ" + "ァィゥェォャュョッーアイウエオカキクケコサシスセソタチツテトナニヌネノハヒフヘホマミムメモヤユヨラリルレロワン"
DA = dict(zip("かきくけこさしすせそたちつてとはひふへほカキクケコサシスセソタチツテトハヒフヘホウ", "がぎぐげござじずぜぞだぢづでどばびぶべぼガギグゲゴザジズゼゾダヂヅデドバビブベボヴ"))
HA = dict(zip("はひふへほハヒフヘホ", "ぱぴぷぺぽパピプペポ"))
MACROS = {0x5C: "{a}", 0x24: "{$}", 0x41: "クジャク", 0x25: "{%}", 0x26: "{&}"}
SIGNOS = {0xA1: "。", 0xA2: "「", 0xA3: "」", 0xA4: "、", 0xA5: "・", 0xB0: "ー"}


def legible_marca(x, m):
    """Una letra con dakuten o handakuten."""
    return (DA if m == "゛" else HA).get(x, x + m)


def legible(t):
    """El texto en japones. Empieza en hiragana; cada @ cambia entre hiragana y katakana (0x5F29 y 0x6058)."""
    o, kata = "", False
    for c in t:
        if c == 0x40:
            kata = not kata
        elif c in MACROS:
            o += MACROS[c]
        elif c == 13:
            o += "↵"
        elif c < 32:
            o += {0: "", 1: "▼", 2: "◷", 3: "", 4: "◷", 10: "¶"}.get(c, "<%d>" % c)
        elif 0xA6 <= c <= 0xDD:
            o += (KA if kata else HI)[c - 0xA6]
        elif c in (0xDE, 0xDF):
            o = o[:-1] + legible_marca(o[-1:], "゛" if c == 0xDE else "゜")
        elif c in SIGNOS:
            o += SIGNOS[c]
        elif 32 <= c < 127:
            o += chr(c)
        else:
            o += "<%02X>" % c
    return o


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    g = Guion(int(sys.argv[1]))
    print("escenas:", " ".join("%d:[%s]" % (e, " ".join("%04X" % x for x in l)) for e, l in g.escenas))
    c = g.cubierto()
    print("raros", ["%04X" % x for x in g.raros])
    for a in sorted(g.ins):
        print(("%04X: " if a in g.saltos else "%04X. ") % a + g.linea(a))
    for nom, base, l in (("fase", 0, len(g.fase)), ("comun", COMUN, len(g.st))):
        falta = [x for x in range(base, base + l) if x not in c]
        r = []
        for x in falta:
            if r and r[-1][1] == x:
                r[-1][1] = x + 1
            else:
                r.append([x, x + 1])
        print("sin leer de", nom, len(falta), " ".join("%04X-%04X" % tuple(x) for x in r))


if __name__ == "__main__":
    main()
