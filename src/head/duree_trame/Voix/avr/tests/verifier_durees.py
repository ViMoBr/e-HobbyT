# SPDX-License-Identifier: GPL-2.0-only
"""Trames a duree variable sur le HEX charge dans simavr, depuis la racine du projet."""
import random
import subprocess
import parler as p

CHIRP = [0,42,-44,50,-78,18,37,20,2,-31,-59,2,95,90,5,15,38,-4,-91,-91,
         -42,-35,-36,-4,37,43,34,33,15,-1,-8,-18,-19,-17,-9,-10,-6,0,3,2,1]
s16 = lambda z: ((z+32768)&65535)-32768

def rendu(trames):
    """Modele independant du filtre : (E, P, K, duree)."""
    phase, bruit, x, out = 0,1,[0]*10,[]
    for e,per,k,n in trames:
        for _ in range(n):
            if per:
                phase = phase+1 if phase+1<per else 0
                u = CHIRP[phase]*e >> 8 if phase<41 else 0
            else:
                bruit = (bruit>>1) ^ (0xb800 if bruit&1 else 0)
                u = e if bruit&1 else -e
            for i in range(9,-1,-1):
                m = lambda v: (k[i]*v>>15) if i<2 else (s16(k[i]*v)>>7)
                u = s16(u-m(x[i]))
                if i==0: u = min(511,max(-512,u))
                if i<9: x[i+1] = s16(x[i]+m(u))
            x[0] = u
            out.append((u+512)>>2)
    return bytes(out)

def suite(b,rep): return bytes([len(b)])+rep+b
def sim(e):
    return subprocess.run(['./tests/simuler','voix.hex'],input=e,stdout=subprocess.PIPE,check=True).stdout

A = (-24256,29120,-43,43,-24,91,-5,7,-4,4)
def essai(nom,trames,avant=suite(p.PURGE_DUREES,b'E')):
    ref = rendu(trames)
    s = sim(avant+b''.join(suite(p.paquet(e,q,k,n),b'+') for e,q,k,n in trames)+suite(p.FIN,b'.'))
    i = s.find(ref)
    assert i>=0 and set(s[:i])<={128} and set(s[i+len(ref):])<={128}, nom
    print(nom,':',len(trames),'trames,',len(ref),'echantillons identiques')

essai('Durees 1 a 255',[(41,64,A,250)]*2+[(41 if n%3 else 30,64 if n%5 else 0,A,n) for n in range(255,0,-1) if n>=80]
      +[(41,64,A,255)]*3+[(41,64,A,n) for n in (1,40,254,255,39,2,200)])
random.seed(2)
essai('Melange aleatoire',[(random.choice([0,20,41,60]),random.choice([0,40,64,111]),A,random.choice([80,120,200,255])) for _ in range(150)])
# Rafales de 5 ms encadrees par des trames longues, comme pour p t k.
essai('Relachements de 5 ms',([(41,64,A,200)]*5+[(30,0,A,40)]*5)*12)
# Les deux formats dans la meme session, puis retour a l'ancien.
b = p.paquet(41,64,A)
s = sim(suite(p.PURGE_DUREES,b'E')+suite(p.paquet(41,64,A,80),b'+')+suite(p.FIN,b'.')
        +suite(p.PURGE,b'R')+suite(b,b'+')*3+suite(p.FIN,b'.'))
assert rendu([(41,64,A,200)]*3) in s
# Somme fausse apres PURGE_DUREES : rejet, puis
# retour normal a la purge suivante.
x = bytearray(p.paquet(41,64,A,80)); x[3] ^= 1
s = sim(suite(p.PURGE_DUREES,b'E')+suite(bytes(x),b'!')+suite(p.PURGE,b'R')+suite(b,b'+')*3+suite(p.FIN,b'.'))
assert rendu([(41,64,A,200)]*3) in s
print('Changement de format et rejet : OK')
