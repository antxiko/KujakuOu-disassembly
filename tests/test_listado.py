"""Lo que se comprueba leyendo el disco y los listados, sin ejecutar el juego: sin numpy ni PIL."""
import glob
import hashlib
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import datos_asm  # noqa: E402
import disco as D  # noqa: E402
import formatos as F  # noqa: E402
import guion as G  # noqa: E402
import interprete as I  # noqa: E402
import mapas as MA  # noqa: E402
import musicas as M  # noqa: E402
import nombres as N  # noqa: E402
import partida  # noqa: E402
import programas as P  # noqa: E402
import textos as T  # noqa: E402

LISTADO = {}
for _n in list(P.FICHAS) + [datos_asm.listado(_f) for _f in datos_asm.FICHEROS]:
    with open(P.ruta("src", _n + ".asm"), encoding="utf-8") as _f:
        LISTADO[_n] = _f.read()


def direccion(n, r):
    """La de la primera linea con direccion detras de la etiqueta."""
    return int(re.search(r"^%s:(?:.*\n)+?\t.*?;\s*([0-9a-f]{4})" % r, LISTADO[n], re.M)[1], 16)


class Disco(unittest.TestCase):
    def test_el_disco(self):
        b = bytes(D.Disco().b)
        self.assertEqual((len(b), hashlib.sha1(b).hexdigest()[:8]), (737280, "d05e85f8"))

    def test_ficheros(self):
        self.assertEqual((len(D.Disco().fichas), sum(f[1] for f in D.Disco().fichas)), (48, 575267))

    def test_partida_grabada(self):
        """SVDATA.COM: fase 2, escena 0, vida 30, ataque 7, defensa 5, ki 23."""
        self.assertEqual(D.lee("SVDATA.COM")[:8], bytes((2, 0, 7, 1, 30, 7, 5, 23)))

    def test_proteccion_desactivada(self):
        """0x6B38 es `jr` y no `jr nz`; y los sectores que se suman estan bien."""
        m, b = D.lee("MAIN.COM"), D.Disco().b
        self.assertEqual(m[0x2B38:0x2B3A], b"\x18\x09")
        sumas = []
        for s in [1413] + list(range(1416, 1422)):
            x = 0
            for c in b[s * 512:s * 512 + 512]:
                x ^= c
            sumas.append(x)
        self.assertEqual(bytes(sumas), m[0x2B58:0x2B59] + m[0x2B5B:0x2B61])

    def test_atdata_es_otra_version(self):
        a, b = D.lee("STDATA.COM"), D.lee("ATDATA.COM")
        self.assertEqual((len(a), sum(1 for x, y in zip(a, b) if x != y)), (len(b), 24))
        self.assertNotIn(b"ATDATA", D.lee("FILINT.COM"))


class Listados(unittest.TestCase):
    def test_nombre_exacto(self):
        for n, t in LISTADO.items():
            self.assertIn("Kujaku Ou", "\n".join(t.splitlines()[:4]), n)

    def test_todas_las_llamadas_de_dentro_tienen_nombre(self):
        for n in P.FICHAS:
            p = P.carga(n)
            malas = [m for m in re.findall(r"\tcall (?:\w+,)?0?([0-9a-f]{4})h\b", LISTADO[n]) if p.org <= int(m, 16) < p.fin]
            self.assertEqual(malas, [], n)

    def test_comentado(self):
        todas = con = 0
        for n in P.FICHAS:
            ins = [ln for ln in LISTADO[n].splitlines() if re.match(r"\t(?!def)[a-z].*;[0-9a-f]{4}", ln)]
            todas += len(ins)
            con += sum(1 for ln in ins if re.search(r";[0-9a-f]{4}\s+;", ln))
        self.assertGreater(todas, 7300)
        self.assertGreater(con / todas, 0.5)

    def test_direcciones_citadas(self):
        for n, r, a in (("main", "orden_siguiente", 0x5173), ("main", "lee_guion", 0x5AA1), ("main", "o_suerte", 0x58BB), ("main", "proteccion", 0x6AA6), ("tisoft", "truco", 0x1983), ("m8soft", "ficha_cabeza", 0x15BF), ("filint", "carga_etapa", 0x3909)):
            self.assertEqual(direccion(n, r), a, (n, r))

    def test_nada_de_otros_juegos_ni_rutas(self):
        for f in glob.glob(os.path.join(RAIZ, "tools", "*")) + glob.glob(os.path.join(RAIZ, "src", "*.mano")):
            if os.path.isfile(f):
                with open(f, encoding="utf-8") as g:
                    t = g.read()
                self.assertIsNone(re.search(r"[Uu]ltima I|Hiranya|Lord British|[Cc]:[/\\]Users|/c/Users", t), f)


class Guiones(unittest.TestCase):
    def test_se_leen_enteros(self):
        for n in range(1, 8):
            self.assertEqual(I.guion(n).raros, [], n)
        self.assertEqual([len(I.guion(n).escenas) for n in range(1, 8)], [10, 11, 10, 11, 10, 21, 1])

    def test_textos_traducidos(self):
        n, mal = T.comprueba()
        self.assertEqual((n, mal), (1562, []))

    def test_tabla_sin_final(self):
        """VSDAT5 0x09C1: el ultimo es 08 y no 09; en la escena 9 se lee de mas y sale 0xE009."""
        g, p = I.guion(5), 0x09C2
        while g.b(p) < 9:
            p += 3
        self.assertEqual((p, g.w(p + 1)), (0x09E3, 0xE009))

    def test_brazo_y_pierna_cambiados(self):
        """En los combates, el menu del brazo escribe la pierna, y al reves."""
        g = I.guion(4)
        m = g.ins[0xB470][1]
        self.assertIn("うで", G.legible(g.texto(m[0])).split("↵")[1])
        self.assertIn("あし", G.legible(g.texto(g.ins[m[1][1] + 3][1][0])))

    def test_hay_camino(self):
        """El interprete encuentra como acabar la primera y la ultima escena de la fase 1."""
        v = [0] * 98
        vm = I.Interprete(1, 0)
        for w in vm.g.escenas[0][1]:
            c, f = I.camino(vm, vm.arranca(v, w))
            self.assertIsNotNone(c)
            v = f.v
        self.assertEqual(v[:4], [20, 5, 3, 21])                       # el ki, uno mas: el del primer moryoki

    def test_piramide(self):
        ev = {c: s for p in (1, 2, 3, 4) for c, (_, _, s) in MA.piramide(p).items() if s}
        self.assertEqual({s for p in (1, 2, 3, 4) for _, _, s in MA.piramide(p).values()} - {0}, set(range(1, 17)))
        self.assertEqual((ev[45], MA.piramide(1)[27][2]), (16, 15))


class Datos(unittest.TestCase):
    def test_pantallas_y_figuras(self):
        e = [F.Etapa(F.FASE_A_ETAPA[n]) for n in range(1, 8)]
        self.assertEqual([len(x.pantallas()) for x in e], [9, 17, 16, 14, 14, 16, 8])
        self.assertEqual([len(x.figuras()) for x in e], [19, 21, 40, 20, 19, 24, 5])

    def test_lo_que_no_se_publica(self):
        for f, q, n in N.NO_SE_PUBLICAN:
            self.assertNotIn(n, (N.FIGURAS if q == "figura" else N.PANTALLAS)[f])

    def test_musica(self):
        self.assertEqual((len(M.musicas()), len(M.ruidos())), (10, 27))

    def test_partida_en_texto(self):
        q = partida.lee()
        self.assertGreater(len(q["log"]), 5000)
        self.assertEqual(q["log"], partida.desempaqueta(partida.empaqueta(q["log"])))


if __name__ == "__main__":
    unittest.main()
