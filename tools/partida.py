#!/usr/bin/env python3
"""La partida: del encendido al final, solo con teclas. Esta en tools/partida.json, en texto: cada suceso es "cuantos cuadros despues del anterior:que",
donde que es una tecla (o varias a la vez, con +) que se aprieta, o nada si se suelta.

    partida.py             la juega entera y dice por donde pasa
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import guion as G  # noqa: E402
import jugador as J  # noqa: E402

RUTA = os.path.join(G.RAIZ, "tools", "partida.json")


def empaqueta(log):
    a, out = 0, []
    for c, q in log:
        out.append("%d:%s" % (c - a, q))
        a = c
    return out


def desempaqueta(l):
    a, out = 0, []
    for x in l:
        d, q = x.split(":", 1)
        a += int(d)
        out.append([a, q])
    return out


def escribe(log, **mas):
    e = empaqueta(log)
    with open(RUTA, "w", encoding="utf-8", newline="\n") as f:
        f.write("{" + "".join('"%s": %s,\n' % (k, json.dumps(v, ensure_ascii=False)) for k, v in mas.items()) + '"sucesos": [\n')
        f.write(",\n".join('"%s"' % " ".join(e[i:i + 40]) for i in range(0, len(e), 40)) + "\n]}\n")


def lee():
    with open(RUTA, encoding="utf-8") as f:
        q = json.load(f)
    q["log"] = desempaqueta(" ".join(q["sucesos"]).split())
    return q


def main():
    sys.stdout.reconfigure(encoding="utf-8", line_buffering=True)
    q, ant = lee(), [None]

    def cada(m, i):
        k = (m.lee(J.ETAPA), m.lee(J.FASE), m.lee(0xCB99))
        if k != ant[0] and m.lee(J.CARGADA):
            ant[0] = k
            print("cuadro %6d (%5.1f min): etapa %2d, fase %d, escena %2d; vida %3d, ki %3d, ataque %2d, defensa %2d" % ((m.cuadro, m.cuadro / 3595.4) + k + tuple(m.lee(0xCB9C + x) for x in (0, 3, 1, 2))))
    m = J.repite(q["log"], cada, fin=q["fin"])
    print("al acabar: etapa %d, la pantalla del final %s" % (m.lee(J.ETAPA), "parada en la ultima linea" if m.lee(J.ETAPA) == 10 and m.lee(0xCD2A) == 0 else "sin acabar"))
    return m


if __name__ == "__main__":
    main()
