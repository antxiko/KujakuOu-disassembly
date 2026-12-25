#!/usr/bin/env python3
"""Las diez musicas y los 27 ruidos, tocados por el propio juego en nuestra maquina: se llama a sus rutinas y se apunta lo que escribe en el PSG.

    sonidos.py CARPETA

El juego solo usa el PSG: no hay codigo que mire si hay FM ni que escriba en ella.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import maquina as M  # noqa: E402
import musicas as MU  # noqa: E402

MUSICA, RUIDO, CALLA, BUCLE, TOCA = 0x4000, 0x4012, 0x4015, 0x4164, 0x4BD0
CANALES = 0xCD88
CICLOS = 3579545 / 59.922743                                           # los de un cuadro
# para que es cada una: quien la pide (las direcciones, en INFORME-WEB.md)
NOMBRES = {0: "musica_0_titulo", 1: "musica_1_ura_koya", 2: "musica_2_combate", 3: "musica_3_batalla_final", 4: "musica_4_final", 5: "musica_5_fases_1_y_3", 6: "musica_6_fases_2_y_4", 7: "musica_7_piramide_y_mas_alla",
           8: "musica_8_escenas_tensas", 9: "musica_9_derrota"}


def titulo():
    """La maquina en la pantalla del titulo, esperando el boton."""
    m = M.Maquina()
    m.corre(1500)
    while m.lee(0xCD1F) != 8:
        m.corre(20)
    m.hasta(BUCLE)
    return m


def llama(m, rutina, a):
    """Llama a una rutina del juego como si la llamara el bucle principal, y corre hasta que vuelve."""
    z = m.z
    v, sp = z.pc, z.sp
    z.sp -= 2
    m.ponw(z.sp, v)
    z.a, z.pc = a, rutina
    while True:
        m.hasta(v, tope=600)
        if z.sp == sp:
            return


def por_cuadros(s, ini, n):
    out = [[] for _ in range(n)]
    for t, r, v in s:
        i = int(((t - ini) & 0xFFFFFFFF) / CICLOS)
        if i < n:
            out[i].append((r, v))
    return out


def graba(m, rutina, n, tope=60 * 200):
    """([escrituras de cada cuadro], cuadro donde empieza el bucle o None, cuadros)."""
    g = m.guarda()
    llama(m, CALLA, 0)
    m.pon(CANALES, *([0] * 0x60))
    m.sonidos()
    llama(m, rutina, n)
    ini, c0 = m.reloj, m.cuadro
    s, vistos, vuelta = [], {}, None
    while m.cuadro - c0 < tope:
        m.hasta(TOCA, tope=60)
        c = m.lee(CANALES, 0x60)
        k = m.cuadro - c0
        if rutina == MUSICA:
            e = tuple(c[i + j] for i in (0, 32, 64) for j in (0, 1, 2, 5, 6, 7, 8, 11, 13))
            if not any(c[i] for i in (0, 32, 64)):
                break
            if e in vistos and k > 60:
                vuelta = vistos[e]
                break
            vistos.setdefault(e, k)
        elif k > 2 and not any(c[i + j] for i in (0, 32, 64) for j in (20, 21)):
            break
        s += m.sonidos()
    k = m.cuadro - c0
    s += m.sonidos()
    m.repon(g)
    return por_cuadros(s, ini, k), vuelta, k


def main():
    import numpy as np
    import psg_sintesis as S
    c = sys.argv[1]
    os.makedirs(c, exist_ok=True)
    m = titulo()
    for n in range(len(MU.musicas())):
        q, vuelve, k = graba(m, MUSICA, n)
        if vuelve is not None:                                         # las cortas, unas cuantas vueltas; y al final, se apagan
            bucle = q[vuelve:]
            while len(q) < 60 * 30:
                q = q + bucle
            w = np.asarray(S.sintetiza(q + (bucle * 9)[:240], hz=59.922743))
            S.a_mp3(w, os.path.join(c, NOMBRES[n] + ".mp3"), 240, 59.922743)
        else:
            w = np.asarray(S.sintetiza(q, hz=59.922743))
            S.a_mp3(np.concatenate([w, np.zeros(11025, w.dtype)]), os.path.join(c, NOMBRES[n] + ".mp3"))
        print("musica %d: %5d cuadros, %5.1f s, %s" % (n, k, k / 59.92, "y vuelve al cuadro %d" % vuelve if vuelve is not None else "y calla"), flush=True)
    for n in range(27):
        q, _, k = graba(m, RUIDO, n)
        w = np.asarray(S.sintetiza(q, hz=59.922743))
        S.a_mp3(np.concatenate([w, np.zeros(5512, w.dtype)]), os.path.join(c, "ruido_%02d.mp3" % n))
        print("ruido %2d: %4d cuadros, %.2f s, %d escrituras" % (n, k, k / 59.92, sum(map(len, q))), flush=True)


if __name__ == "__main__":
    main()
