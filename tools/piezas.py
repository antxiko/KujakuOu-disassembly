#!/usr/bin/env python3
"""Pasa las herramientas de la serie, que trabajan de fichero en fichero, por todos los programas del disco.

    piezas.py traza       que es codigo y que son datos (tools/z80trace.py)
    piezas.py lista       las notas (tools/anota.py) y los listados (tools/mkasm.py)
    piezas.py ensambla    los listados, comparados con los ficheros del disco
    piezas.py mira        las comprobaciones de `make sanity`
"""
import os
import re
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import datos_asm  # noqa: E402
import programas as P  # noqa: E402

RAIZ = P.RAIZ
JUEGO = "Kujaku Ou"


def corre(*o, calla=False, **mas):
    r = subprocess.run(list(o), cwd=RAIZ, env=dict(os.environ, W="work", PYTHONUTF8="1", **mas), stdout=subprocess.PIPE if calla else None, encoding="utf-8")
    if r.returncode:
        print(r.stdout or "")
        sys.exit(r.returncode)
    return r.stdout or ""


def herramienta(n, *o, **mas):
    return corre(sys.executable, "tools/%s.py" % n, *o, **mas)


def relativo(n):
    return "work/disco/" + P.FICHAS[n][0]


def main():
    que = sys.argv[1]
    sys.stdout.reconfigure(line_buffering=True, encoding="utf-8")
    if que == "lista":
        herramienta("anota")
        herramienta("datos_asm")
    if que == "ensambla":
        os.makedirs(os.path.join(RAIZ, "work", "monta"), exist_ok=True)
        for n in P.PROGRAMAS:
            corre("sh", "tools/verify_build.sh", "src/%s.asm" % n, relativo(n), "0x%04X" % P.FICHAS[n][1], "sin", "work/monta")
        for f in datos_asm.FICHEROS:
            corre("sh", "tools/verify_build.sh", "src/%s.asm" % datos_asm.listado(f), "work/disco/" + f, "0x%04X" % datos_asm.FICHEROS[f][0], "sin", "work/monta")
        return
    ins = com = 0
    mal = False
    for n in P.PROGRAMAS:
        org = "0x%04X" % P.FICHAS[n][1]
        notas, listado = "src/%s.notes" % n, "src/%s.asm" % n
        if que == "traza":
            print("%-8s %s" % (n, "; ".join(x.strip() for x in P.traza(n).splitlines() if "codigo  " in x or "datos  " in x or "instrucc" in x)))
        elif que == "lista":
            herramienta("mkasm", relativo(n), org, "work/%s.trace.json" % n, notas, "work/msx.sym", listado, "%s (Pony Canyon, 1988) para MSX2: %s" % (JUEGO, P.QUE[n]), calla=True)
        elif que == "mira":
            mas = {"JUEGO": n, "TAM": hex(P.carga(n).fin - P.carga(n).org), "ORG": org, "calla": True}
            t = herramienta("check_datos_como_codigo", "work", "src", **mas) + herramienta("check_notas", notas, listado, **mas) + herramienta("presupuesto", "work", "src", **mas)
            d = herramienta("densidad", listado, **mas)
            g = re.search(r"en total: (\d+) instrucciones, (\d+) comentarios", d)
            ins, com = ins + int(g[1]), com + int(g[2])
            sin = re.search(r"sin explicar +(\d+)", t)
            cod = re.search(r"codigo trazado +(\d+)", t)
            dat = re.search(r"datos identificados +(\d+)", t)
            with open(os.path.join(RAIZ, notas), encoding="utf-8") as f:
                malos = [ln.split()[1] for ln in f if re.match(r"L 0x[0-9A-F]{4} f[0-9A-F]{4}\b", ln)]
            print("%-8s codigo %5s, datos %5s, sin explicar %s; %5s instrucciones, %5s comentadas; rutinas sin nombre: %d %s" % (n, cod[1], dat[1], sin[1], g[1], g[2], len(malos), " ".join(malos)))
            mal = mal or bool(malos) or bool(int(sin[1]))
    if que == "mira":
        print("en total: %d instrucciones, %d con comentario (%.1f %%)" % (ins, com, 100.0 * com / ins))
        sys.exit(1 if mal else 0)


if __name__ == "__main__":
    main()
