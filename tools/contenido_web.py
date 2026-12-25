#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Kujaku Ou'
EDITOR = 'Pony Canyon'
ANIO = 1988
REPOSITORIO = 'https://github.com/antxiko/KujakuOu-disassembly'
SHA1 = 'd05e85f8c93f8e4c6dcd434c973c416c99e4baa3'
TAM = 187683
CODIGO = 15296
DATOS = 172387
RUTINAS = 905
INSTRUCCIONES = 7399
COMENTARIOS = 3805


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Kujaku Ou</em> es un juego de Pony Canyon, de 1988, basado en el manga de Makoto Ogino, para MSX. Todos los derechos '
       'sobre el juego siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y '
       'la imagen del original no se distribuye.',
 'en': '<em>Kujaku Ou</em> is a 1988 Pony Canyon game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Kujaku Ou (MSX2) - desensamblado comentado',
        'claim': 'Un monje que expulsa demonios, y una aventura que solo sali&oacute; en japon&eacute;s. Aqu&iacute; est&aacute; '
                 '<b>la soluci&oacute;n entera, paso a paso</b>, los 1.562 textos traducidos, los 51 enemigos y los conjuros. Y '
                 'sus secretos: <b>el autor del manga, escondido en un cartel</b>, unas teclas que saltan al final y <b>el '
                 '&uacute;nico final malo</b>.',
        'ficha': ['&copy; <b>Makoto Ogino, Shueisha 1988</b>',
                  'presenta <b>Pony Canyon</b>',
                  '<b>MSX2</b>, <b>un disquete</b>',
                  'Volcado <b>d05e85f8...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos del disco</b> o de '
                 '<b>ejecutarlo</b> en un emulador nuestro.'},
 'en': {'titulo': 'Kujaku Ou (MSX2) - commented disassembly',
        'claim': 'A monk who casts out demons, in an adventure that only came out in Japanese. Here is <b>the whole solution, '
                 "step by step</b>, the 1,562 texts translated, the 51 enemies and the spells. And its secrets: <b>the manga's "
                 'author, hidden in a billboard</b>, some keys that jump to the ending and <b>the only bad ending</b>.',
        'ficha': ['&copy; <b>Makoto Ogino, Shueisha 1988</b>',
                  'presented by <b>Pony Canyon</b>',
                  '<b>MSX2</b>, <b>one disk</b>',
                  'Dump <b>d05e85f8...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the data on the '
                 'disk</b> or from <b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'what it is, the controls and the fights',
   'qu&eacute; es, los controles y los combates'),
  ('THE-STORY.html',
   'LA-HISTORIA.html',
   'The story',
   'La historia',
   'the seven chapters and the ending',
   'las siete fases y el final'),
  ('THE-SOLUTION.html',
   'LA-SOLUCION.html',
   'The solution',
   'La soluci&oacute;n',
   'step by step, with the maps',
   'paso a paso, con los mapas'),
  ('THE-SPELLS.html', 'LOS-CONJUROS.html', 'The spells', 'Los conjuros', 'the nine, and the objects', 'los nueve, y los objetos'),
  ('THE-ENEMIES.html',
   'LOS-ENEMIGOS.html',
   'The enemies',
   'Los enemigos',
   'all 51, with their numbers',
   'los 51, con sus n&uacute;meros'),
  ('THE-LAST-BATTLE.html',
   'LA-BATALLA-FINAL.html',
   'The last battle',
   'La batalla final',
   'another game inside the game',
   'otro juego dentro del juego'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'every place and every character',
   'los sitios y los personajes'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'ten tunes and 27 noises', 'diez m&uacute;sicas y 27 ruidos'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'all of them, translated from Japanese',
   'todos, traducidos del japon&eacute;s')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   "the author's visit, the keys and two hangs",
   'la visita del autor, las teclas y dos cuelgues')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'the figures, who made it and the disk',
   'las cifras, qui&eacute;n lo hizo y el disquete')]]

VIEJAS = {}

LOGOTIPO = 'titulo.png'
