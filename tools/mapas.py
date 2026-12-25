#!/usr/bin/env python3
"""Los dos sitios que se recorren casilla a casilla: el mar de Dan-no-ura (fase 3) y la piramide (fase 5), leidos de las tablas de los guiones.

    piramide(piso, variante)    {casilla: (tipo, bits de escalera, suceso)}
    paso(tipo, direccion)       cuanto se mueve: 0 si hay pared (VSDAT5 0x05C3); direcciones 0 este, 1 sur, 2 oeste, 3 norte
"""
import collections
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import interprete as I  # noqa: E402

# piso: (tabla de sucesos, [(cuando, tabla de paredes)])
PISOS = {1: (0x0306, {"al entrar": 0x03CA, "con la roca del este rota": 0x03FB, "con el paso al sur cerrado": 0x042C, "con las dos cosas": 0x045D}),
         2: (0x0337, {"al entrar": 0x048E, "tras golpear la cruz": 0x04BF, "tras tirar de la cadena": 0x04F0}), 3: (0x0368, {"siempre": 0x0521}), 4: (0x0399, {"siempre": 0x0552})}
ESTE, SUR, OESTE, NORTE = range(4)
SUCESOS = {1: ("Marchosias", "Marchosias"), 2: ("La pirámide en miniatura", "The miniature pyramid"), 3: ("El cofre del mandala", "The mandala's chest"), 4: ("La estatua de Shiva", "The statue of Shiva"), 5: ("El musgo luminoso", "The glowing moss"),
           6: ("Asmoday y su martillo", "Asmoday and his hammer"), 7: ("La pared de roca", "The rock wall"), 8: ("La sala que brilla", "The glowing room"), 9: ("La cruz", "The X"), 10: ("Las letras de la pared", "The letters on the wall"),
           11: ("La cadena", "The chain"), 12: ("Sargatanas", "Sargatanas"), 13: ("Ashura", "Ashura"), 14: ("Belcebú", "Beelzebub"), 15: ("Salida este", "East exit"), 16: ("Entrada sur", "South entrance")}


def paso(tipo, d):
    return I.guion(5).b(0x05C3 + 4 * tipo + d)


def vista(tipo, d):
    """La pantalla que se ve mirando hacia ahi (0x0603): 1 pared (pantalla 2) o 2 paso (pantalla 3)."""
    return I.guion(5).b(0x0603 + 4 * tipo + d)


def piramide(piso, variante=None):
    g = I.guion(5)
    ev, v = PISOS[piso]
    w = v[variante] if variante else next(iter(v.values()))
    return {c: (g.b(w + c) & 15, g.b(w + c) & 0x30, g.b(ev + c)) for c in range(49)}


def recorrible(variante=None, piso=1, desde=(45, 27)):
    """Las casillas de un piso a las que se llega andando y por las escaleras, desde las entradas."""
    vistos, cola = set(), collections.deque((1, c) for c in desde)
    while cola:
        p, c = cola.popleft()
        if (p, c) in vistos or not 0 <= c < 49:
            continue
        vistos.add((p, c))
        t, e, _ = piramide(p)[c]
        for d in range(4):
            if paso(t, d):
                cola.append((p, c + paso(t, d) * (1 if d < 2 else -1)))
        if e == 0x20 and p < 4:
            cola.append((p + 1, c))
        elif e == 0x30 and p > 1:
            cola.append((p - 1, c))
    return vistos


def mar():
    """{casilla: {tecla: a donde}}: 0 arriba, 1 abajo, 2 izquierda, 3 derecha. 'puerto' si vuelve al embarcadero."""
    g = I.guion(3)
    out = {}
    for c in range(25):
        o = {}
        for k in range(4):
            v = g.b(0x0FC2 + 4 * g.b(0x0FA9 + c) + g.b(0x0D1D + k))
            if v == 10:
                o[k] = "puerto"
            elif v:
                o[k] = (c + v) & 255
        out[c] = o
    return out


MAR = {2: ("Se sale del puerto", "Out of the harbour"), 15: ("El cofre del biwa", "The biwa's chest"), 6: ("El cofre del arco Azusa", "The Azusa bow's chest"), 24: ("El cofre de la armadura", "The armour's chest"),
       22: ("El remolino, y el templo debajo", "The whirlpool, with the temple below"), 17: ("Olas", "Waves"), 21: ("Olas", "Waves"), 23: ("Olas", "Waves")}

if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    for p in PISOS:
        for v in PISOS[p][1]:
            m = piramide(p, v)
            print("piso", p, v)
            for y in range(7):
                print("  ", " ".join("".join("ESON"[d] if paso(m[7 * y + x][0], d) else "." for d in range(4)) + ("^" if m[7 * y + x][1] == 0x20 else "v" if m[7 * y + x][1] == 0x30 else " ") for x in range(7)))
    r = recorrible()
    print({p: len([1 for q, c in r if q == p]) for p in PISOS})
    # reciprocidad
    for p in PISOS:
        for v in PISOS[p][1]:
            m = piramide(p, v)
            for c in range(49):
                for d in range(4):
                    s = paso(m[c][0], d) * (1 if d < 2 else -1)
                    if s and 0 <= c + s < 49 and not paso(m[c + s][0], (d + 2) % 4):
                        print("solo de ida", p, v, c, "ESON"[d], c + s)
    print(mar())
