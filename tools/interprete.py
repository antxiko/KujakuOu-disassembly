#!/usr/bin/env python3
"""El interprete de guiones de MAIN.COM (0x5173), hecho otra vez para poder probar todas las respuestas sin ejecutar el juego.

    v = Interprete(3); v.fase()                          por la lista de escenas (0x5104)
    camino(estado)                                       la serie de respuestas mas corta que acaba el guion en marcha

El estado son las 98 variables (0xCB9C), el acumulador (0xCCAB), la pila del guion (0xCCA8 hacia abajo) y la direccion por la que va.
"""
import collections
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import guion as G  # noqa: E402

AZAR = (36, 51, 64, 75, 84, 91, 96, 99, 100)                           # 0x58B2: cuantas veces sale cada octavo
COMBATE = (0xAF71, 0x1021)                                             # el corriente, y el de la fase 3 en que solo se huye si toca
MUERE_EL_ENEMIGO = 0xB1F4
# lo que en la fase 5 (la piramide) se puede coger o no: el cofre del mandala, la estatua de Shiva y el musgo. No distingue estados al buscar el camino.
OPCIONAL = {5: (0x19, 0x1A, 0x1B)}
_g = {}


def guion(n):
    if n not in _g:
        _g[n] = G.Guion(n)
    return _g[n]


class Estado:
    __slots__ = ("v", "a", "marcos", "de", "fin", "texto")

    def __init__(self, v, a, marcos, de):
        self.v, self.a, self.marcos, self.de = v, a, marcos, de        # marcos: [[inicio, [vueltas]], ...]
        self.fin, self.texto = None, None

    def copia(self):
        e = Estado(list(self.v), self.a, [[i, list(p)] for i, p in self.marcos], self.de)
        e.fin = self.fin
        return e

    def clave(self, n):
        v = list(self.v)
        for i in (0, 3, 0x24, 0x25, 0x26, 0x28, 0x29, 0x2A, 0x2B, 0x2C, 0x2D, 0x2E):    # la vida, el ki y los numeros del combate
            v[i] = v[i] > 0 if i < 4 else 0
        for i in OPCIONAL.get(n, ()):
            v[i] = 0
        return tuple(v), self.de, tuple((i, tuple(dict.fromkeys(p))) for i, p in self.marcos)


class Interprete:
    def __init__(self, n, escena=0):
        self.g, self.n, self.escena = guion(n), n, escena

    def arranca(self, v, guion_):
        return Estado(list(v), 0, [[guion_, []]], guion_)

    def casillas(self, a):
        """Una casilla de la pantalla por cada cosa distinta que se puede senyalar: la del medio del tramo mas largo."""
        op, x, _ = self.g.ins[a]
        if op != 0x42:
            return [1]
        mejor, ini = {}, 0
        for t, d in x[0]:
            if t - ini > mejor.get(d, (-1,))[0]:
                mejor[d] = (t - ini, max(1, (t + ini) // 2))
            ini = max(ini, t + 1)
        return [c for _, c in mejor.values()]

    def anda(self, e, elige=None, combate=True):
        """Sigue hasta que haga falta una respuesta. Devuelve (que, opciones): menu, casilla, tecla, suerte, combate, o fin / muerto.
        elige es la respuesta a lo que se devolvio la vez anterior."""
        g = self.g
        while True:
            a = e.de
            if combate and (a == COMBATE[0] or a == COMBATE[1] and self.n == 3):
                if elige is None:
                    return "combate", [1]
                e.de, elige = MUERE_EL_ENEMIGO, None
                continue
            op, x, n = g.ins[a]
            m = e.marcos[-1]
            e.de = a + n
            if op == 0x01:
                if elige is None:
                    e.de = a
                    return "menu", list(range(len(x[1]))) + [-1]
                if elige < 0:                                          # con el segundo boton se vuelve al menu de antes
                    if m[1]:
                        e.de = m[1].pop()
                    else:
                        e.de = m[0]
                else:
                    m[1].append(a)
                    e.de = x[1][elige]
                elige = None
            elif op == 0x40:
                if elige is None:
                    e.de = a
                    return "casilla", self.casillas(e.de + 1)
                e.a, elige = elige, None
            elif op == 0x33:
                if elige is None:
                    e.de = a
                    return "tecla", list(range(5))
                e.a, elige = elige, None
            elif op == 0x1E:
                if e.a in (0, 100):
                    e.a = e.a // 100
                elif elige is None:
                    e.de = a
                    return "suerte", [0, 1]
                else:
                    e.a, elige = elige, None
            elif op == 0x22:
                if elige is None:
                    e.de = a
                    return "octavo", list(range(8, -1, -1))
                e.a, elige = e.a * elige // 8, None
            elif op == 0x23:
                if elige is None:
                    e.de = a
                    return "signo", [0, 1]
                e.a, elige = (min(255, e.a + e.v[x[0]]) if elige else max(0, e.a - e.v[x[0]])), None
            elif op == 0x56:
                if elige is None:
                    e.de = a
                    return "azar", list(range(max(1, e.a)))
                e.a, elige = elige, None
            elif op == 0x02:
                e.marcos.pop()
                if not e.marcos:
                    e.fin = True
                    return "fin", []
                e.de = e.marcos[-1][1].pop()
            elif op == 0x03:
                m[1].clear()
                e.de = m[0]
            elif op == 0x08:
                e.marcos[-1] = [x[0], []]
                e.de = x[0]
            elif op == 0x04 or op == 0x42:
                q = self.escena if op == 4 else e.a
                p = a + 1                                              # como el programa: sin mirar donde acaba la tabla
                while g.b(p) < q:
                    p += 3
                e.de = g.w(p + 1)
            elif op in (0x05, 0x4F):
                m[1].append(e.de)                                      # 0x5A14 lo guarda en la pila de verdad
                e.marcos.append([x[0], []])
                e.de = x[0]
            elif op == 0x0C:
                m[1].append(e.de)
                e.de = x[0]
            elif op == 0x0D:
                e.de = m[1].pop()
            elif op == 0x0A:
                e.v[x[0]] = 1
            elif op == 0x0F:
                e.a = e.v[x[0]]
            elif op == 0x10:
                e.a = x[0]
            elif op in (0x11, 0x4D):
                e.a = min(255, e.a + e.v[x[0]]) if op == 0x11 else (e.a + e.v[x[0]]) & 255
            elif op == 0x12:
                e.a = min(255, e.a + x[0])
            elif op == 0x13:
                e.v[x[0]] = e.a
            elif op == 0x14:
                m[1].append(("a", e.a))
            elif op == 0x15:
                e.a = m[1].pop()[1]
            elif op == 0x17:
                e.a = min(255, e.a * x[0])
            elif op == 0x18:
                e.a = g.b(x[0] + e.a)
            elif op == 0x19:
                if e.a == x[0]:
                    e.de = x[1]
            elif op == 0x1A:
                e.de = x[0]
            elif op == 0x1B:
                e.de = g.w(a + 1 + 2 * e.a)
            elif op == 0x1C:
                if e.v[x[0]]:
                    e.de = x[1]
            elif op == 0x1D:
                if not e.v[x[0]]:
                    e.de = x[1]
            elif op == 0x1F:
                e.a = max(0, e.a - e.v[x[0]])
            elif op == 0x30:
                e.a = max(0, e.a - x[0])
            elif op == 0x21:
                e.a &= x[0]
            elif op == 0x3E:
                if self.n == x[0]:
                    e.de = x[1]
            elif op == 0x4C:
                e.fin = False
                return "muerto", []
            # las demas solo pintan, suenan o esperan


def camino(vm, e, tope=3000000, combate=True, meta=None):
    """Las respuestas que llevan del estado e al final del guion en marcha: [(que, respuesta)], y el estado en que queda.
    Con meta(estado), hasta que se cumpla en vez de hasta el final. Lo que depende de la suerte se da por bueno: quien juega con las teclas tendra que repetir hasta que salga."""
    e = e.copia()
    que, op = vm.anda(e, None, combate)
    if que == "fin":
        return [], e
    cola = collections.deque([(e, que, op, None)])
    vistos = {e.clave(vm.n)}
    while cola:
        s, que, op, hilo = cola.popleft()
        for r in op:
            t = s.copia()
            q2, o2 = vm.anda(t, r, combate)
            h = (hilo, que, r)
            if meta(t) if meta else q2 == "fin":
                o = []
                while h:
                    o.append((h[1], h[2]))
                    h = h[0]
                return o[::-1], t
            if q2 in ("muerto", "fin"):
                continue
            k = t.clave(vm.n)
            if k in vistos:
                continue
            vistos.add(k)
            if len(vistos) > tope:
                raise RuntimeError("demasiados estados")
            cola.append((t, q2, o2, h))
    return None, None


def legible(vm, e, cam):
    """El camino con los nombres de los menus."""
    e = e.copia()
    que, _ = vm.anda(e, None)
    o = []
    for q, r in cam:
        assert q == que, (q, que)
        if q == "menu":
            t = vm.g.texto(vm.g.ins[e.de][1][0]).split(b"\r")
            o.append("atras" if r < 0 else G.legible(t[r]).strip("<F>"))
        else:
            o.append("%s %s" % (q, r))
        que, _ = vm.anda(e, r)
    return o


def main():
    sys.stdout.reconfigure(line_buffering=True)
    sys.stdout.reconfigure(encoding="utf-8")
    v = [0] * 98
    for n in range(1, 8):
        g = guion(n)
        v[0x0A:] = [0] * 88                                            # 0x50DF las borra al empezar cada fase
        for esc, l in g.escenas:
            for w in l:
                vm = Interprete(n, esc)
                e = vm.arranca(v, w)
                c, f = camino(vm, e)
                if c is None:
                    print("SIN SALIDA", n, esc, "%04X" % w)
                    return
                print("%d.%d %04X: %s" % (n, esc, w, " / ".join(legible(vm, e, c))))
                v = f.v
        print("   al acabar la fase %d: vida %d, ataque %d, defensa %d, ki %d" % (n, v[0], v[1], v[2], v[3]), {("%02X" % i): x for i, x in enumerate(v) if x and i > 3})


if __name__ == "__main__":
    main()
