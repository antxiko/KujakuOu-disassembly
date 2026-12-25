#!/usr/bin/env python3
"""Busca una partida entera, del encendido al final, con las teclas y sin tocar la memoria.

El camino lo da el interprete (tools/interprete.py) a partir del estado leido en la memoria. Lo que depende de la suerte -encuentros y combates- se
prueba en una copia de la maquina, esperando unos cuadros mas o menos antes de apretar, y a la partida solo pasa el intento que se queda.

    buscador.py [fichero]      (el fichero, si sigue una partida ya empezada) deja la partida en tools/partida.json y un diario en work/partida.txt
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import guion as G  # noqa: E402
import interprete as I  # noqa: E402
import jugador as J  # noqa: E402

COMBATES = (0xAF76, 0x1026, 0x078A)                                    # los menus Atacar / Huir / Conjuro / Objeto
KI = {"kannon": 5, "indra": 10, "hatten": 10, "fudo": 20, "shitenno": 50}
VIDA, VIDA_ENEMIGO = 0x00, 0x29


class Buscador(J.Jugador):
    def __init__(self, diario):
        super().__init__()
        self.d = open(diario, "w", encoding="utf-8")
        self.plan = []
        self.antes, self.otra = None, 0
        self.pasos = []                                                # lo que se ha elegido: (fase, escena, guion, texto)

    def dice(self, *x):
        print("%6d" % self.m.cuadro, *x, file=self.d, flush=True)

    def v(self, i):
        return self.m.lee(J.VARS + i)

    # ------------------------------------------------------------ hasta la siguiente decision
    def sigue(self, *mas):
        """Pasa los textos y para en un menu, una casilla, una direccion o la batalla."""
        m = self.m
        while True:
            q = self.espera(20000, *mas)
            if q in ("texto", "orochi_texto"):
                for _ in range(30):
                    self.pulsa("espacio")
                    if not m.lee(0xCCBB):
                        break
            elif q == "mapa":
                self.pulsa("espacio", 3, 8)
            else:
                return q

    def contesta(self, q, r):
        if q == "menu":
            self.elige(r)
        elif q == "casilla":
            self.senyala(r)
        else:
            self.m.corre(1)
            self.tecla({0: "arriba", 1: "abajo", 2: "izquierda", 3: "derecha", 4: "graph"}[r])
            self.m.corre(3)
            self.tecla()
            self.m.corre(3)

    # ------------------------------------------------------------ combates
    def opciones(self):
        """[(nombre, renglones de los menus)] que tienen sentido contra este enemigo."""
        ki, f = self.v(3), self.v(0x2D)
        o = [("atacar", (0,))]
        if not f & 0x10 and self.v(VIDA) > 30 and self.m.lee(J.FASE) == 5:
            return o                                                   # contra los que no son jefes, a ganar ki: Kannon no deja nada
        if ki > 5 and not f & 4:
            o.append(("kannon", (2, 3)))
        if self.v(1) < 20 and ki > 60 and not f & 1:
            o.append(("indra", (2, 1)))
        if ki >= 50 and not f & 1:
            o.append(("shitenno", (2, 6, 1)))
        if ki >= 20 and not f & 2 and self.v(0x27) != 2:
            o.append(("fudo", (2, 2)))
        if ki > 20:
            o.append(("hatten", (2, 6, 0)))
        return o

    def combate(self):
        """Un turno: el mejor de unos cuantos intentos."""
        g, fase = self.guarda(), self.m.lee(J.FASE)
        if self.antes is None:
            self.antes = g
        mejor = None
        for nom, ren in self.opciones():
            for k in range(20 if nom == "atacar" else 12):
                self.repon(g)
                self.m.corre(1 + 5 * k + self.otra)
                a, b = self.v(VIDA), self.v(VIDA_ENEMIGO)
                try:
                    for i, r in enumerate(ren):
                        self.elige(r)
                        if i + 1 < len(ren):
                            self.sigue()
                    q = self.sigue()
                    sigue = q == "menu" and self.estado(q).de in COMBATES and self.v(VIDA_ENEMIGO) <= b
                except RuntimeError as x:
                    self.dice("   fallo", nom, x)
                    continue
                if self.m.lee(J.FASE) != fase:                         # era el ultimo de la fase
                    n = 40
                elif self.v(VIDA) == 0 or self.v(VIDA) > a:            # ha muerto y ha vuelto a empezar
                    n = -1000
                elif not sigue:
                    n = 40 - 1.5 * (a - self.v(VIDA))
                else:
                    n = (b - self.v(VIDA_ENEMIGO)) - 1.5 * (a - self.v(VIDA))
                n -= {"kannon": 1, "indra": 8, "hatten": 8, "fudo": 12, "shitenno": 14}.get(nom, 0)
                if mejor is None or n > mejor[0]:
                    mejor = (n, nom, self.guarda(), a - self.v(VIDA), b - self.v(VIDA_ENEMIGO), sigue)
                if n >= 38:
                    break
            if mejor and mejor[0] >= 38:
                break
        if mejor[0] <= -1000:                                          # no hay salida: se vuelve al principio del combate y se prueba en otro momento
            self.otra += 1
            self.dice("   muere: otra vez desde el principio del combate", self.otra)
            self.repon(self.antes)
            return
        self.repon(mejor[2])
        if not mejor[5]:
            self.antes, self.otra = None, 0
        self.dice("   combate: %s, pierdo %d, quito %d; vida %d, ki %d" % (mejor[1], mejor[3], mejor[4], self.v(VIDA), self.v(3)))
        self.pasos.append(("combate", mejor[1]))

    # ------------------------------------------------------------ la partida
    def paso(self, q):
        """Contesta a lo que el juego espera."""
        e = self.estado(q)
        if q == "menu" and e.de in COMBATES and not (e.de == 0x078A):
            self.combate()
            self.plan = []
            return
        if not self.plan or self.plan[0][0] != e.de or self.plan[0][1] != q:
            vm = self.vm()
            cam, _ = I.camino(vm, e)
            if cam is None:
                raise RuntimeError("sin camino desde %d %04X" % (vm.n, e.de))
            self.plan = self.direcciones(vm, e, cam)
        de, _, r, nom = self.plan.pop(0)
        fase, etapa = self.m.lee(J.FASE), self.m.lee(J.ETAPA)
        g = self.guarda()
        sig = self.plan[0] if self.plan else None
        busca = self.m.lee(J.FASE) == 5 and self.v(3) < 110 and self.v(VIDA) > 32     # en la piramide hace falta ki para Belcebu: los encuentros se aceptan
        mejor, vida = None, self.v(VIDA)
        for k in range(16):                                            # si sale un encuentro que no estaba en el plan, o un golpe, se prueba otro momento
            if k:
                self.repon(g)
                self.m.corre(1 + 3 * k)
            self.contesta(q, r)
            q2 = self.sigue(*FINES)
            mal = 0
            if self.m.lee(J.FASE) == fase and self.m.lee(J.ETAPA) == etapa:
                v = self.v(VIDA)
                mal = 500 if v > vida and self.v(3) == (0, 20, 20, 20, 20, 30, 30, 50)[fase] and e.de >= 0 and q == "menu" and v == VIDAS[fase - 1] and vida < v - 25 else max(0, vida - v)
                if q2 == "menu" and sig is not None:
                    e2 = self.estado(q2)
                    mal += e2.de == 0xAF47 and sig[0] != 0xAF47 and not busca
            if mejor is None or mal < mejor[0]:
                mejor = (mal, self.guarda(), q2)
            if not mal:
                break
        self.repon(mejor[1])
        q2 = mejor[2]
        self.dice("%d.%d %s%s" % (self.m.lee(J.FASE), self.m.lee(0xCB99), nom, "   casilla %d, piso %d, quedan %d" % (self.v(0x0A), self.v(0x0B), len(self.plan)) if q == "menu" and len(self.plan) > 9 else ""))
        self.pasos.append((self.m.lee(J.FASE), nom))
        return q2

    def direcciones(self, vm, e, cam):
        """El plan sin los sorteos: [(direccion, que, respuesta, nombre)]."""
        e = e.copia()
        que, _ = vm.anda(e, None)
        o = []
        for q, r in cam:
            if q in ("menu", "casilla", "tecla"):
                nom = "%s %d" % (q, r)
                if q == "menu":
                    t = vm.g.texto(vm.g.ins[e.de][1][0]).split(b"\r")
                    nom = "atras" if r < 0 else G.legible(t[r])
                o.append((e.de, q, r, nom))
            que, _ = vm.anda(e, r)
        return o

    def ronda(self):
        """Una ronda de la batalla final: rayo con las ocho cabezas (la mitad de las veces acierta, y no deja quieta a ninguna)."""
        m, g, mejor = self.m, self.guarda(), None
        w = lambda a: m.w(a)                                           # noqa: E731
        k0, t0 = w(0xCD5C), w(0xCD5E)
        for k in range(8):
            self.repon(g)
            m.corre(1 + 7 * k)
            q = "orochi_menu"
            ini = True
            while q == "orochi_menu" and (ini or m.lee(0xCD87) != 0):
                ini = False
                self.elige(1)
                q = self.sigue(*FINES)
                if m.lee(J.ETAPA) != 9:
                    break
            n = 9999 if m.lee(J.ETAPA) == 10 else -9999 if m.lee(J.ETAPA) == 8 else (t0 - w(0xCD5E)) - 2 * (k0 - w(0xCD5C))
            if mejor is None or n > mejor[0]:
                mejor = (n, self.guarda(), q, w(0xCD5C), w(0xCD5E))
            if n == 9999:
                break
        self.repon(mejor[1])
        self.dice("   ronda: Kujaku %d, el Taikun %d" % mejor[3:])
        self.pasos.append(("ronda", "らいげき"))
        return mejor[2]

    def empieza(self):
        self.espera()
        m = self.m
        while m.lee(0xCD1F) == 8:
            self.pulsa("espacio")
        self.espera()
        self.pulsa("abajo")                                            # los mensajes, deprisa
        while m.lee(0xCD1F) == 10:
            self.pulsa("espacio")
        self.espera()
        while m.lee(0xCD1F) == 12:
            self.pulsa("espacio")

    def juega(self):
        q = self.sigue(*FINES)
        fase = esc = 0
        while q not in FINES:
            if self.m.lee(0xCB99) != esc:
                esc = self.m.lee(0xCB99)
                self.salva(os.path.join(G.RAIZ, "work", "partida_%d_%d.json" % (self.m.lee(J.FASE), esc)))
            if self.m.lee(J.FASE) != fase:
                fase = self.m.lee(J.FASE)
                self.dice("==== fase %d" % fase)
                self.salva(os.path.join(G.RAIZ, "work", "partida_%d.json" % fase))
            if q == "orochi_menu":
                q = self.ronda()
                continue
            q = self.paso(q) or self.sigue(*FINES)
        return q


FINES = (0x0400,)
VIDAS = (20, 30, 40, 50, 60, 70, 80)


def main():
    sys.stdout.reconfigure(encoding="utf-8", line_buffering=True)
    b = Buscador(os.path.join(G.RAIZ, "work", "partida.txt"))
    if len(sys.argv) > 1:                                              # sigue una partida empezada
        with open(sys.argv[1], encoding="utf-8") as f:
            b.log = json.load(f)
        J.repite(b.log, m=b.m)
    else:
        b.empieza()
    q = b.juega()
    b.dice("para en", q)
    b.salva(os.path.join(G.RAIZ, "work", "partida_hasta.json"))


if __name__ == "__main__":
    main()
