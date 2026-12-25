#!/usr/bin/env python3
"""Vuelve a montar el disco con los programas y los datos reensamblados, y comprueba que sale byte a byte.

    monta.py CARPETA       la de los .bin que deja `make verify`
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import datos_asm  # noqa: E402
import disco as D  # noqa: E402
import programas as P  # noqa: E402


def piezas(c):
    """[(fichero, bytes)]: lo reensamblado."""
    out = []
    for n, f in [(n, v[0]) for n, v in P.FICHAS.items()] + [(datos_asm.listado(f), f) for f in datos_asm.FICHEROS]:
        with open(os.path.join(c, n + ".bin"), "rb") as g:
            out.append((f, g.read()))
    return out


def main(c):
    d = D.Disco()
    o, puestos = bytearray(d.b), 0
    for f, b in piezas(c):
        _, largo, cad, _ = next(x for x in d.fichas if x[0] == f)
        assert len(b) == largo, (f, len(b), largo)
        for i, t in enumerate(cad):                                    # trozo a trozo, por si no van seguidos
            p = D.DATOS + (t - 2) * D.TROZO
            b2 = b[i * D.TROZO:(i + 1) * D.TROZO]
            o[p:p + len(b2)] = b2
        puestos += largo
    igual = bytes(o) == bytes(d.b)
    total = sum(x[1] for x in d.fichas)
    print("  kujakuou.dsk: %d bytes; de los %d de sus %d ficheros, %d (de %d ficheros) salen de los listados: %s"
          % (len(o), total, len(d.fichas), puestos, len(piezas(c)), "igual que el original" if igual else "DISTINTO"))
    return 0 if igual else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
