# Under the hood

## Rebuilding the disk

The image is not distributed. With yours in the root as `kujakuou.dsk` (737,280 bytes, sha1 `d05e85f8c93f8e4c6dcd434c973c416c99e4baa3`):

    make comprueba    # the sha256 of the disk
    make              # the listings, the disk rebuilt byte for byte and the checks
    make test         # the tests (the ones on the game need gcc and the ROMs of an MSX2 with a disk drive)
    make web          # the pages, with Jekyll

## The figures

| | |
|---|---|
| bytes in the listings | 187,683 |
| of them, code | 15,296 |
| and data, with a name | 172,387 |
| unidentified bytes | 0 |
| instructions | 7,399 |
| commented instructions | 3,805 (51.4%) |
| routines and labels | 905 |

The rest of the disk is pictures and the operating system. The pictures are read by our tools; the system is copied as it is.

**152 pictures compared** with the game running: all the same. In three, some colour changes that the game is animating. Everything is measured on our emulator, not on a real MSX.

## A language for telling stories

The game is not written in machine code, but in **a language of its own with 93 orders**: "say this", "show this picture", "if he has the sword, jump here". The program just reads them. This is `orden_siguiente`, 0x5173.

## Who made it

According to the credits (the reading of the names is ours):

| | |
|---|---|
| Original work | Makoto Ogino, Shueisha |
| Production | Masaichiro Hirano, Seiichi Nakajima |
| Producer | Kazuhiko Arimoto |
| Script and game design | Hiroaki Nagata |
| Setting | Naohiko Ando |
| Script assistant | Akira Takeda |
| Characters | Takehiro Katsuta, Tetsuya Kidokoro, Takeo Suzuki, Kazuo Terai, Hideyuki Kinoe, Isamu Onuma |
| Music | Takeshi Yasuda |
| Arrangements | Michihiro Nishikawa, Tetsuya Kidokoro |
| Main theme | "Replicant Scandal", by Toshihiko Takamizawa; sung by Splash |
| Program | Kazuhito Miyahara, Masakazu Fukazawa, Yasushi Mizutani, Yasuyuki Hamada, Yuichi Watanabe, Kumie Kitajima |

The whole credits:

[![the credits](imagenes/creditos_peq.png)](imagenes/creditos.png)

## The disk

**The one going round has been unprotected.** The game checks some sectors that on the original would read differently each time. In this copy, that check has been disabled. We have not had an original disk: we work it out from the program.

It also carries **a game saved** in 1990 by whoever used it. Ours starts from scratch.

There is another copy, with **9 bytes changed**, that fixes a hang. It happens on some MSX machines, depending on how they leave the interrupts; we do not know which.
