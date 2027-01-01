# SPDX-License-Identifier: GPL-2.0-only
"""Tests sur le fichier HEX charge dans simavr, depuis la racine du projet."""
import subprocess
from pathlib import Path
import wave
import parler as p

def suite(b,rep):
    return bytes([len(b)])+rep+b

def sim(echanges):
    t = subprocess.run(['./tests/simuler','voix.hex'],input=echanges,
                       stdout=subprocess.PIPE,check=True)
    return t.stdout

ex = Path('exemples/voyelles.txt')
trames = list(p.convertir(p.indices(ex)))
assert trames == list(p.convertir(p.indices(ex.with_suffix('.h'))))
with wave.open(str(ex.with_suffix('.wav'))) as f:
    ref = f.readframes(f.getnframes())
assert len(ref)==15600
purge = suite(p.PURGE,b'R')
fin = suite(p.FIN,b'.')
jeu = b''.join(suite(b,b'+') for b in trames[:-1])
s = sim(purge+jeu+fin)
i = next(i for i,v in enumerate(s) if v!=128)
assert s[i:i+len(ref)]==ref, next((j,v,w) for j,(v,w) in enumerate(zip(s[i:],ref)) if v!=w)
assert set(s[i+len(ref):])=={128}
print("A I OU : 15600 echantillons identiques")

# Bruit de reference independant, sans filtrage. Verifier les 1600 signes.
b = p.paquet(64,0)
s = sim(purge+suite(b,b'+')*8+fin)
x = 1
attendu = []
for _ in range(1600):
    x = (x>>1) ^ (0xb800 if x&1 else 0)
    attendu.append(144 if x&1 else 112)
assert bytes(attendu) in s
print('Bruit : 1600 echantillons identiques')

# Trame invalide, echappement interdit, resynchronisation depuis un paquet tronque.
invalide = bytearray(trames[0])
invalide[1] ^= 1
s = sim(purge+suite(invalide,b'!')+suite(bytes([255,254,5]),b'!')+
        suite(trames[0][:6]+b,b'+')+fin)
assert bytes(attendu[:200]) in s and set(s)<= {128,112,144}
# Manque de donnees : apres 25 ms le generateur doit etre au repos.
s = sim(purge+suite(b,b'+')+bytes([0,55])+suite(p.FIN,b'?'))
assert sum(v!=128 for v in s)==200 and s[-180:]==bytes([128])*180
# Purge en pleine trame, puis fin sans aucune donnee.
s = sim(purge+suite(b,b'+')+purge+fin)
assert 0<sum(v!=128 for v in s)<200
print('Rejet, resynchronisation, manque de donnees et purge : OK')

# Valeurs directes en dehors des tables, octets FE et FF, changements de signe.
ks = (-24256,29120,-43,43,-24,91,-5,7,-4,4)
direct = [p.paquet(41,64,ks),p.paquet(16,0,(-257,512,-1,-2,3,5,7,9,11,13)),
          p.paquet(253,255,(-32767,32767,127,-127,127,-127,127,-127,127,-127))]
s = sim(purge+b''.join(suite(b,b'+') for b in direct*15)+fin)
assert ref[:200] in s
print('Parametres directs et alternance voix/bruit : OK')
