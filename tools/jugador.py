#!/usr/bin/env python3
"""Las manos del jugador: espera a que el juego pida algo, mira que pide, aprieta la tecla y lo apunta todo para poder repetirlo.

Una partida es la lista de lo apuntado: [cuadro, tecla], con "" al soltar. Se repite desde el encendido y da siempre lo mismo.

    j = Jugador(); q = j.espera()       "menu", "texto", "casilla", "tecla", "mapa", "titulo_*", "orochi_*", "final"
    j.elige(2)                          el tercer renglon del menu; j.elige(-1), el segundo boton
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import interprete as I  # noqa: E402
import maquina  # noqa: E402

# donde mira el programa el boton en cada caso: (direccion, nombre, bytes que tiene que haber, para no confundirse de programa)
SITIOS = {0x5D50: "menu", 0x5E46: "texto", 0x574B: "casilla", 0x52F9: "tecla", 0x556B: "mapa"}
CAPAS = {0x1179: "titulo_empieza", 0x11A9: "titulo_letra", 0x11DA: "titulo_partida", 0x2435: "orochi_menu", 0x1F93: "orochi_texto"}
ETAPA, CARGADA, FASE, LISTA = 0xC805, 0xC806, 0xCB98, 0xCB9A
VARS = 0xCB9C


class Jugador:
    def __init__(self, disco=None):
        self.m = maquina.Maquina(disco)
        self.log = []

    # ------------------------------------------------------------ apuntar
    def tecla(self, *k):
        self.log.append([self.m.cuadro, "+".join(k)])
        self.m.tecla(*k)

    def pulsa(self, k, dura=3, suelta=3):
        self.m.corre(1)                                                # siempre en el borde de un cuadro, para que al repetirla caiga igual
        self.tecla(k)
        self.m.corre(dura)
        self.tecla()
        self.m.corre(suelta)

    def guarda(self):
        return self.m.guarda(True), list(self.log)

    def repon(self, g):
        self.m.repon(g[0])
        self.log = list(g[1])

    # ------------------------------------------------------------ esperar
    def _aqui(self, m):
        p = m._parado.value
        e = m.lee(ETAPA)
        if p in SITIOS:
            return e not in (0, 2, 9, 10)
        return e == (0 if p in (0x1179, 0x11A9, 0x11DA) else 9)

    def espera(self, tope=6000, *mas):
        """Sigue hasta que el juego espere un boton; dice que espera."""
        q = self.m.hasta(*SITIOS, *CAPAS, *mas, tope=tope, donde=lambda m: m._parado.value in mas or self._aqui(m))
        return SITIOS.get(q) or CAPAS.get(q) or q

    # ------------------------------------------------------------ lo que hay en marcha
    def estado(self, q):
        """El Estado del interprete, leido de la memoria cuando espera un menu, una casilla o una direccion.
        En los dos ultimos la espera esta dentro de la propia tarea del guion; en el menu, la tarea esta parada con sus registros en la pila."""
        m = self.m
        if q == "menu":
            sp = m.w(0xCB95)
            iy, ix, _, de = (m.w(sp + 2 * i) for i in range(4))
            de -= 3
        elif q == "casilla":
            sp = m.z.sp + 2
            de, ix, iy = (m.w(sp + 2 * i) for i in range(3))
            de -= 1
        else:
            sp, ix, iy, de = m.z.sp, m.z.ix, m.z.iy, (m.z.d << 8 | m.z.e) - 1
        v = list(m.lee(VARS, 98))
        z, afuera = sp, []
        while z < 0xCC89:                                              # las direcciones que guarda 0x5A14 al llamar a otro guion
            if m.w(z) == 0x5A1C:
                afuera.append(m.w(z + 2))
                z += 4
            else:
                z += 1
        marcos, fondo = [], ix
        while iy < 0xCCA8:
            loc = [m.w(a) for a in range(fondo + 1, iy, 2)][::-1]
            marcos.append([m.w(iy + 1), loc])
            fondo, iy = iy + 4, m.w(iy + 3)
        marcos.reverse()
        for i, r in enumerate(afuera[::-1]):
            marcos[i][1].append(r)
        return I.Estado(v, m.lee(0xCCAB), marcos, de)

    def vm(self):
        return I.Interprete(self.m.lee(FASE), self.m.lee(0xCB99))

    # ------------------------------------------------------------ contestar
    def elige(self, n, opciones=None):
        """Lleva el cursor al renglon n y aprieta; -1 es el segundo boton."""
        m = self.m
        if n < 0:
            for _ in range(20):
                self.pulsa("graph")
                if m.lee(0xCAE7) & 0x80 or m.lee(0xCB6F) == 0:
                    return
            raise RuntimeError("no se sale del menu")
        for _ in range(60):
            c = m.lee(0xCAE5)
            if c == n:
                break
            self.pulsa("abajo" if c < n else "arriba")
        else:
            raise RuntimeError("el cursor no llega a %d" % n)
        for _ in range(20):
            self.pulsa("espacio")
            if m.lee(0xCB6F) == 0 or m.lee(0xC80C) != 1:
                return
        raise RuntimeError("no entra")

    def senyala(self, c):
        """Lleva el cursor a la casilla c y aprieta: 7 filas de 9, de la 1 a la 63 (0x5718 hace la cuenta con la Y y la X)."""
        m = self.m
        x, y = 16 * ((c - 1) % 9 + 1) + 8, 16 * ((c - 1) // 9 + 1) + 8
        m.corre(1)
        for _ in range(900):
            cy, cx = m.lee(0xC810), m.lee(0xC811)
            k = []
            if abs(cx - x) > 4:
                k.append("derecha" if cx < x else "izquierda")
            if abs(cy - y) > 4:
                k.append("abajo" if cy < y else "arriba")
            if not k:
                break
            self.tecla(*k)
            m.corre(1)
        self.tecla()
        m.corre(2)
        self.pulsa("espacio")

    def salva(self, f):
        with open(f, "w", encoding="utf-8", newline="\n") as g:
            g.write("[" + ",\n".join(json.dumps(x) for x in self.log) + "]\n")


def repite(log, cada=None, m=None, fin=0):
    """Enciende la maquina y repite una partida apuntada. cada(m, i) se llama antes de cada apunte."""
    m = m or maquina.Maquina()
    for i, (c, q) in enumerate(log):
        while m.cuadro < c:
            m.corre(c - m.cuadro)
        if cada:
            cada(m, i)
        m.tecla(*(q.split("+") if q else ()))
    m.corre(fin)
    return m
