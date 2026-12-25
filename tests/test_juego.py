"""Lo que se comprueba ejecutando el juego en nuestra maquina. Hacen falta PIL, numpy y las ROM de un MSX2 japones (tools/maquina.py)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import coteja  # noqa: E402
import disco as D  # noqa: E402
import jugador as J  # noqa: E402
import maquina  # noqa: E402
import partida  # noqa: E402


def hasta_velocidad():
    j = J.Jugador()
    j.espera()
    while j.m.lee(0xCD1F) == 8:
        j.pulsa("espacio")
    j.espera()
    return j


class Juego(unittest.TestCase):
    def test_partida_y_cotejo(self):
        """Del encendido al final con las teclas; y por el camino, las pantallas, punto a punto, con lo que se dibuja desde el disco."""
        v = coteja.corre()
        self.assertEqual((len(v), [k for k, x in v.items() if x[0] or x[2]]), (152, []))

    def test_llega_al_final(self):
        q = partida.lee()
        m = J.repite(q["log"], fin=q["fin"])
        self.assertEqual((m.lee(J.ETAPA), m.lee(0xCD2A)), (10, 0))

    def test_truco_del_final(self):
        j = hasta_velocidad()
        for k in (("f1", "arriba"), ("graph", "arriba", "abajo", "izquierda", "derecha"), ("f1", "graph", "abajo")):
            j.m.corre(1)
            j.tecla(*k)
            j.m.corre(6)
            j.tecla()
            j.m.corre(6)
        self.assertEqual(j.m.lee(J.ETAPA), 10)

    def test_pasar_paginas_cuelga(self):
        """Pasar de pagina en la lista de conjuros va llenando la pila: a la decimoseptima se cuelga."""
        j = hasta_velocidad()
        j.pulsa("abajo")
        while j.m.lee(0xCD1F) == 10:
            j.pulsa("espacio")
        j.espera()
        while j.m.lee(0xCD1F) == 12:
            j.pulsa("espacio")

        def menu():
            while j.espera(3000) == "texto":
                j.pulsa("espacio")
        for r in (0, 0):
            menu()
            j.elige(r)
        menu()
        j.elige(5)
        menu()
        n = 0
        with self.assertRaises(RuntimeError):
            for n in range(40):
                j.elige(6 if n % 2 == 0 else 2)
                menu()
        self.assertEqual(n + 1, 17)

    def test_proteccion(self):
        """Con el salto original en 0x6B38, este volcado no arranca: sus sectores no cambian de una lectura a otra."""
        b = bytearray(D.Disco().b)
        b[0x73C00 + 0x2B38] = 0x20
        m = maquina.Maquina(bytes(b))
        m.hasta(0x4080, tope=3000)
        self.assertEqual(m.lee(0x40A8), 0xC3)


if __name__ == "__main__":
    unittest.main()
