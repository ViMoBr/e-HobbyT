#!/usr/bin/env python3
"""Emetteur Linux pour le synthetiseur LPC d'e-HobbyT. Python 3, sans modules tiers."""
# SPDX-License-Identifier: GPL-2.0-only
# Tables de Talkie, Copyright 2011 Peter Knight.
import argparse
import os
from pathlib import Path
import re
import select
import struct
import termios
import time

ENERGIES = [0, 2, 3, 4, 5, 7, 10, 15, 20, 32, 41, 57, 81, 114, 161, 255]
PERIODES = [0, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 46, 48, 50, 52, 54, 55, 58, 60, 62, 64, 67, 70, 72, 74, 78, 80, 82, 86, 88, 93, 96, 100, 103, 107, 111, 116, 120, 124, 129, 134, 139, 144, 150, 155, 161]
K = [
   [-32064, -31872, -31808, -31680, -31552, -31424, -31232, -30848, -30592, -30336, -30016, -29696, -29376, -28928, -28480, -27968, -26368, -24256, -21632, -18368, -14528, -10048, -5184, 0, 5184, 10048, 14528, 18368, 21632, 24256, 26368, 27968],
   [-20992, -19328, -17536, -15552, -13440, -11200, -8768, -6272, -3712, -1088, 1536, 4160, 6720, 9216, 11584, 13824, 15936, 17856, 19648, 21248, 22656, 24000, 25152, 26176, 27072, 27840, 28544, 29120, 29632, 30080, 30464, 32384],
   [-110, -97, -83, -70, -56, -43, -29, -16, -2, 11, 25, 38, 52, 65, 79, 92],
   [-82, -68, -54, -40, -26, -12, 1, 15, 29, 43, 57, 71, 85, 99, 113, 126],
   [-82, -70, -59, -47, -35, -24, -12, -1, 11, 23, 34, 46, 57, 69, 81, 92],
   [-64, -53, -42, -31, -20, -9, 3, 14, 25, 36, 47, 58, 69, 80, 91, 102],
   [-77, -65, -53, -41, -29, -17, -5, 7, 19, 31, 43, 55, 67, 79, 90, 102],
   [-64, -40, -16, 7, 31, 55, 79, 102],
   [-64, -44, -24, -4, 16, 37, 57, 77],
   [-51, -33, -15, 4, 22, 32, 59, 77],
]
LARGEURS = (5, 5, 4, 4, 4, 4, 4, 3, 3, 3)


def paquet(energie, periode=0, k=(0,)*10, duree=None):
    """Energie, periode REELLE en echantillons, 2 coefficients Q15 et 8 Q7.
    E=254 purge, E=255 fin. Appelable directement par un phonetiseur.
    duree : 1 a 255 echantillons de 125 us, seulement apres PURGE_DUREES."""
    charge = struct.pack('<BBhh8b', energie, periode, *k)
    if duree is not None:
        if not 1 <= duree <= 255 or energie >= 254:
            raise ValueError("duree de trame : 1 a 255 echantillons, hors commandes")
        charge += bytes([duree])
    brut = charge + bytes([-sum(charge) % 256])
    return b'\xff' + brut.replace(b'\xfe',b'\xfe\x00').replace(b'\xff',b'\xfe\x01')


PURGE, FIN = paquet(254), paquet(255)
PURGE_DUREES = paquet(254, 1)  # purge, puis trames portant leur duree


def lire_bits(octets):
    """Format compact Talkie, premier bit dans le bit 0 du premier octet."""
    pos = 0

    def lire(n):
        nonlocal pos
        v = 0
        for _ in range(n):
            if pos >= len(octets)*8:
                raise ValueError("flux Talkie incomplet")
            v = 2*v + ((octets[pos//8] >> (pos%8)) & 1)
            pos += 1
        return v

    while True:
        e = lire(4)
        if e == 15:
            yield [15]
            return
        if e == 0:
            yield [0]
        else:
            r, p = lire(1), lire(6)
            tailles = () if r else LARGEURS[:10 if p else 4]
            yield [e, r, p] + [lire(n) for n in tailles]


def indices(path):
    if path.suffix == '.txt':
        for ligne in path.read_text().splitlines():
            if ligne.strip() and not ligne.lstrip().startswith('ms'):
                yield list(map(int,ligne.split('|')[0].split()))[2:]
    elif path.suffix == '.h':
        corps = re.findall(r'\{([^{}]*)\}',path.read_text())
        if len(corps)!=1:
            raise ValueError("un seul tableau attendu dans le .h")
        data = bytes(int(x,0) for x in corps[0].split(',') if x.strip())
        yield from lire_bits(data)
    elif path.suffix == '.lpc':
        yield from lire_bits(path.read_bytes())
    else:
        raise ValueError("extensions admises : .txt, .h de l'atelier ou .lpc binaire")


def convertir(lignes):
    k, periode = [0]*10, 0
    for ligne in lignes:
        if ligne == [15]:
            yield FIN
            return
        if ligne == [0]:
            yield paquet(0, periode, k)
            continue
        e, r, p, *ix = ligne
        if not (1 <= e <= 14 and r in (0,1) and 0 <= p < 64):
            raise ValueError("indices de trame invalides")
        if len(ix) != (0 if r else (10 if p else 4)):
            raise ValueError("nombre de coefficients incorrect")
        periode = PERIODES[p]
        # Comme le code de 2011, conserver K5..K10 sur une trame non voisee.
        for j, i in enumerate(ix):
            if not 0 <= i < len(K[j]):
                raise ValueError("indice K hors table")
            k[j] = K[j][i]
        yield paquet(ENERGIES[e], periode, k)
    raise ValueError("fin E=15 absente")


def envoyer(fd, bloc, attendu):
    limite = time.monotonic() + 1.5
    while bloc:
        if not select.select([], [fd], [], max(0, limite-time.monotonic()))[1]:
            raise TimeoutError("emission bloquee")
        n = os.write(fd, bloc)
        if n == 0:
            raise OSError("port deconnecte")
        bloc = bloc[n:]
    if not select.select([fd], [], [], max(0, limite-time.monotonic()))[0]:
        raise TimeoutError("pas d'accuse de reception")
    rep = os.read(fd,1)
    if rep == b'R' and attendu == b'E':
        raise ValueError("micrologiciel sans duree de trame : recharger voix.hex")
    if rep == b'?':
        raise ValueError("sous-alimentation de la file pendant la parole")
    if rep != attendu:
        raise ValueError(f"reponse {rep!r}, attendu {attendu!r}")


def jouer(port, blocs, delai, durees=False):
    """durees=True : chaque trame audio de blocs doit porter sa duree."""
    fd = os.open(port, os.O_RDWR | os.O_NOCTTY | os.O_NONBLOCK)
    try:
        cfg = termios.tcgetattr(fd)
        cfg[:6] = [0,0,termios.CS8 | termios.CLOCAL | termios.CREAD,
                   0,termios.B38400,termios.B38400]
        cfg[6][termios.VMIN] = 1
        cfg[6][termios.VTIME] = 0
        termios.tcsetattr(fd,termios.TCSANOW,cfg)
        time.sleep(delai)  # DTR peut redemarrer l'Uno
        termios.tcflush(fd,termios.TCIOFLUSH)
        if durees:
            envoyer(fd, PURGE_DUREES, b'E')
        else:
            envoyer(fd, PURGE, b'R')
        for bloc in blocs:
            envoyer(fd, bloc, b'.' if bloc == FIN else b'+')
    finally:
        os.close(fd)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('fichier',type=Path)
    p.add_argument('--port',default='/dev/ttyACM0')
    p.add_argument('--delai',type=float,default=2.2,help='attente du bootloader en secondes')
    p.add_argument('--verifier',action='store_true',help='ne pas ouvrir le port')
    args = p.parse_args()
    try:
        blocs = list(convertir(indices(args.fichier)))
        print(f'{len(blocs)-1} trames, {(len(blocs)-1)*25} ms, {sum(map(len,blocs))} octets avec fin')
        if not args.verifier:
            jouer(args.port, blocs, args.delai)
            print("Fin de lecture confirmee.")
    except (ValueError, OSError, termios.error, struct.error) as err:
        p.exit(1,f"Erreur : {err}\n")


if __name__ == '__main__':
    main()
