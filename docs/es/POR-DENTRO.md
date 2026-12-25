# Por dentro

## Rehacer el disquete

La imagen no se distribuye. Con la tuya en la raíz como `kujakuou.dsk` (737.280 bytes, sha1 `d05e85f8c93f8e4c6dcd434c973c416c99e4baa3`):

    make comprueba    # el sha256 del disco
    make              # los listados, el disco rehecho byte a byte y las comprobaciones
    make test         # las pruebas (las del juego necesitan gcc y las ROM de un MSX2 con disquetera)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes en los listados | 187.683 |
| de ellos, código | 15.296 |
| y datos, con nombre | 172.387 |
| bytes sin identificar | 0 |
| instrucciones | 7.399 |
| instrucciones comentadas | 3.805 (51,4 %) |
| rutinas y etiquetas | 905 |

El resto del disco son dibujos y el sistema operativo. Los dibujos los leen nuestras herramientas; el sistema se copia tal cual.

**152 imágenes comparadas** con el juego en marcha: todas iguales. En tres cambia algún color que el juego está animando. Todo está medido en nuestro emulador, no en un MSX de verdad.

## Un lenguaje para contar historias

El juego no está escrito en código máquina, sino en **un lenguaje propio de 93 órdenes**: «di esto», «pon este dibujo», «si tiene la espada, salta aquí». El programa solo las va leyendo. Lo hace `orden_siguiente`, 0x5173.

## Quién lo hizo

Según los créditos (la lectura de los nombres es nuestra):

| | |
|---|---|
| Obra original | Makoto Ogino, Shueisha |
| Producción | Masaichiro Hirano, Seiichi Nakajima |
| Productor | Kazuhiko Arimoto |
| Guion y diseño del juego | Hiroaki Nagata |
| Ambientación | Naohiko Ando |
| Ayudante de guion | Akira Takeda |
| Personajes | Takehiro Katsuta, Tetsuya Kidokoro, Takeo Suzuki, Kazuo Terai, Hideyuki Kinoe, Isamu Onuma |
| Música | Takeshi Yasuda |
| Arreglos | Michihiro Nishikawa, Tetsuya Kidokoro |
| Tema principal | «Replicant Scandal», de Toshihiko Takamizawa; canta Splash |
| Programa | Kazuhito Miyahara, Masakazu Fukazawa, Yasushi Mizutani, Yasuyuki Hamada, Yuichi Watanabe, Kumie Kitajima |

Los créditos enteros:

[![los créditos](../imagenes/creditos_peq.png)](../imagenes/creditos.png)

## El disquete

**El que circula está desprotegido.** El juego comprueba unos sectores que en el original darían algo distinto en cada lectura. En esta copia, esa comprobación está anulada. No hemos tenido un disco original: lo deducimos del programa.

Lleva además **una partida guardada** en 1990, de quien lo usó. La nuestra empieza de cero.

Hay otra copia, con **9 bytes cambiados**, que arregla un cuelgue. Pasa en algunos MSX, según cómo dejen las interrupciones; no sabemos en cuáles.
