#!/usr/bin/env python3
"""e-HobbyT. Lecture, génération Ada 83 et liaison avec un ou deux UNO sous Linux."""
import argparse
import contextlib
import os
from pathlib import Path
import select
import sys
import termios
import time
import tty

COTES = ('gauche', 'droite')


def somme(a):
    s = t = 0
    for v in a:
        s = (s + v) % 251
        t = (t + s) % 251
    return bytes((s, t))


def verifier(a, cote):
    if len(a) != 234 or a[:2] != bytes([1, cote]):
        raise ValueError("version ou côté invalide")
    if not (144 <= a[3] <= 208 and 144 <= a[2]+a[3]//2 <= 194 and
            a[2]+a[3] <= 320 and 50 <= a[4] <= 102 and
            24 <= a[5] <= 49 and 19 <= a[6] <= a[5] and 3 <= a[7] <= a[6]-2 and
            a[8] <= 8 and a[9] <= 84 and a[10] <= 60 and a[11] <= 100 and
            a[12] in (0, 2, 3, 4, 5, 6, 7, 8) and 144 <= a[14] <= 224 and
            4 <= a[13] <= 316-a[14] and 64 <= a[15] <= 152):
        raise ValueError('géométrie ou expression hors limites')
    for base, lo, hi, maxi in [(36, 8, 135, 80), (102, 3, a[4]+4, 28), (168, 12, 209, 84)]:
        for i in range(base, base+66, 2):
            if not lo <= a[i] <= a[i+1] <= hi or a[i+1]-a[i] > maxi:
                raise ValueError('contour invalide à l’octet %d' % i)


def lire(f):
    b = Path(f).read_bytes()
    if len(b) != 476 or b[:4] != b'EHV1':
        raise ValueError('fichier .ehv attendu, utiliser « Exporter les deux côtés »')
    profils = []
    for side, offset in enumerate((4, 240)):
        a = b[offset:offset+234]
        if somme(a) != b[offset+234:offset+236]:
            raise ValueError('somme de contrôle incorrecte pour le côté '+COTES[side])
        verifier(a, side)
        profils.append(a)
    return profils


def ada(a):
    lines = [', '.join(map(str, a[i:i+12])) for i in range(0, len(a), 12)]
    return """--  Genere depuis le fichier EHV1. Vue de face, cote %s.
package Profil is
   type Octet is range 0 .. 255;
   for Octet'Size use 8;
   type Tableau is array (0 .. 233) of Octet;
   pragma Pack (Tableau);
   Donnees : Tableau :=
     (%s);
end Profil;
""" % (COTES[a[1]], ',\n      '.join(lines))


@contextlib.contextmanager
def ouvrir(nom):
    fd = os.open(nom, os.O_RDWR | os.O_NOCTTY | os.O_NONBLOCK)
    try:
        if not os.isatty(fd):
            raise ValueError(nom+' ne désigne pas un port série')
        os.set_blocking(fd, True)
        tty.setraw(fd)
        t = termios.tcgetattr(fd)
        t[2] &= ~(termios.PARENB | termios.CSTOPB | termios.CSIZE |
                  termios.HUPCL | getattr(termios, 'CRTSCTS', 0))
        t[2] |= termios.CS8 | termios.CLOCAL | termios.CREAD
        t[4] = t[5] = termios.B38400
        termios.tcsetattr(fd, termios.TCSANOW, t)
        yield fd
    finally:
        os.close(fd)


def reponse(fd, timeout):
    if not select.select([fd], [], [], timeout)[0]:
        raise TimeoutError("aucune réponse de l’UNO")
    r = os.read(fd, 1)
    if not r:
        raise OSError("port déconnecté")
    return r


def envoyer(fd, a):
    verifier(a, a[1])
    termios.tcflush(fd, termios.TCIFLUSH)
    os.write(fd, b'?')
    if reponse(fd, 1.5) != b'V':
        raise ValueError("réponse inattendue à la demande de chargement")
    msg = b'\xa5' + a + somme(a)
    while msg:
        n = os.write(fd, msg)
        if not n:
            raise OSError('écriture interrompue')
        msg = msg[n:]
    ack = reponse(fd, 4)
    if ack == b'\x15':
        raise ValueError("profil refusé par l’UNO")
    if ack != (b'G', b'D')[a[1]]:
        raise ValueError('acquittement de côté incorrect')


def bilan_attendu(a):
    """Comptages théoriques du tracé initial, indépendants du port série."""
    w, dx, dy = a[3], a[9]-42, a[10]-30
    def bord(base, j):
        q, r = divmod(32*j+16, w)
        i = base+2*q
        return (a[i]*(w-r)+a[i+2]*r+w//2)//w
    pixels = blancs = pupille = 0
    for j in range(w):
        t, b = bord(36,j), bord(37,j)
        h = t + ((b-t)*a[11]+50)//100
        pixels += b-h+3
        x = (1-2*a[1])*(j-w//2)-dx
        for ligne in range(h+1,b):
            y = ligne-78-dy
            d2 = x*x+y*y
            if d2 > a[5]**2:
                blancs += 1
            elif a[8] and (x+10)**2+(y+11)**2 <= a[8]**2:
                continue
            elif d2 <= a[7]**2:
                pupille += 1
    return w, pixels, blancs, pupille


def resume(bilan):
    return '%d colonnes, %d pixels dont %d blancs et %d de pupille' % bilan


def controler(fd, a):
    os.write(fd, b'!')
    msg = b''.join(reponse(fd, 1.5) for _ in range(10))
    if msg[:2] != bytes([69, a[1]]):
        raise ValueError('entête du bilan incorrect')
    recu = tuple(int.from_bytes(msg[i:i+2], 'big') for i in range(2, 10, 2))
    attendu = bilan_attendu(a)
    print('Tracé déclaré à '+COTES[a[1]]+' — '+resume(recu), flush=True)
    if recu != attendu:
        raise ValueError('bilan différent du calcul PC — attendu '+resume(attendu))
    print('Compteurs conformes au profil.', flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('fichier', type=Path, help='fichier .ehv de l’éditeur')
    parser.add_argument('--gauche', metavar='PORT')
    parser.add_argument('--droite', metavar='PORT')
    parser.add_argument('--bilan', action='store_true', help='comparer les compteurs du tracé au calcul PC (R2)')
    parser.add_argument('--suivre', action='store_true', help='garder le port ouvert et suivre les sauvegardes')
    parser.add_argument('--ada', choices=COTES, help='écrire profil.ads sur la sortie standard')
    args = parser.parse_args()
    profils = lire(args.fichier)
    noms = [args.gauche, args.droite]
    if args.ada:
        if any(noms) or args.suivre or args.bilan:
            parser.error('--ada est indépendant de l’envoi série')
        sys.stdout.write(ada(profils[COTES.index(args.ada)]))
        return
    if not any(noms):
        if args.suivre:
            parser.error('indiquer au moins un port')
        for side, a in enumerate(profils):
            print('%s · œil %.1f mm · fermeture %d %% · rayon pupille %d px' %
                  (COTES[side], a[3]/6.4, a[11], a[7]))
            if args.bilan:
                print("Attendu — "+resume(bilan_attendu(a)))
        return
    if all(noms) and os.path.samefile(*noms):
        parser.error('les deux côtés demandent deux ports distincts')
    with contextlib.ExitStack() as stack:
        ports = {s: stack.enter_context(ouvrir(nom)) for s, nom in enumerate(noms) if nom}
        time.sleep(2.5)  # DTR peut redémarrer un UNO à l’ouverture.
        while True:
            for s, fd in ports.items():
                print('Envoi à %s (%s)…' % (COTES[s], noms[s]), flush=True)
                envoyer(fd, profils[s])
                print('Profil accepté à '+COTES[s], flush=True)
                if args.bilan:
                    controler(fd, profils[s])
            if not args.suivre:
                return
            erreur = None
            while True:
                time.sleep(.35)
                try:
                    suivant = lire(args.fichier)
                    erreur = None
                except (OSError, ValueError) as e:
                    if erreur != str(e):
                        print('Fichier ignoré :', e, file=sys.stderr)
                    erreur = str(e)
                    continue
                if suivant != profils:
                    profils = suivant
                    break


if __name__ == '__main__':
    try:
        main()
    except KeyboardInterrupt:
        pass
    except (OSError, ValueError, termios.error) as exc:
        sys.exit('Chargement impossible — '+str(exc))
