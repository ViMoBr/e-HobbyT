"""Simulation du dialogue hôte avec deux UNO, y compris les refus de pose."""
import os
from pathlib import Path
import pty
import select
import sys
import threading
import time
import unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import piloter as pi
from charger import somme


def recevoir(fd, taille):
    b = b''
    while len(b) < taille:
        if not select.select([fd], [], [], 4)[0]:
            raise TimeoutError('commande hôte attendue')
        b += os.read(fd,taille-len(b))
    return b


class Essai(unittest.TestCase):
    def test_bornes(self):
        for k,_,lo,hi in pi.REGLAGES:
            for n in (lo,hi):
                b=pi.trame({k:n})
                self.assertEqual(len(b),13 if k=='arrondi' and n else 12)
                if k=='arrondi' and n==0:
                    self.assertEqual(b,pi.trame({}))
                    continue
                self.assertEqual(b[pi.NOMS.index(k)],n+(0 if k in ('fermeture','arrondi') else 128))
                self.assertEqual(b[-2:],somme(b[:-2]))
            for n in (lo-1,hi+1,False,1.5):
                with self.assertRaises(ValueError):
                    pi.trame({k:n})
        with self.assertRaises(ValueError):
            pi.trame({'couleur':1})
        self.assertEqual(pi.trame({'y':-20})[2],pi.trame({'y':19})[2])
        for p in pi.PRESETS.values():
            self.assertEqual(len(pi.trame(p)),13 if p.get('arrondi') else 12)

    def test_asymetrie(self):
        g,d=pi.paire({'haut':-4,'droite':{'arrondi':89},'gauche':{'fermeture':100}})
        self.assertEqual(g,pi.pose(haut=-4,fermeture=100))
        self.assertEqual(d,pi.pose(haut=-4,arrondi=89))
        for invalide in [3, {'droite':None}, {'gauche':{'inconnu':3}}, {'arrondi':101}]:
            with self.assertRaises(ValueError):
                pi.paire(invalide)
        duo=pi.Duo({0:None,1:None})
        duo.versions={0:b'4',1:b'3'}
        with self.assertRaisesRegex(ValueError,'R3'):
            duo.jouer({'arrondi':100})


    def test_ports(self):
        self.dialogue(False)

    def test_refus_sans_top(self):
        self.dialogue(True)

    def dialogue(self,refus):
        fds=[pty.openpty(),pty.openpty()]
        erreurs=[]
        dernier=threading.Event()
        pret=[False,False]
        coin={'sourire':4,'gauche':{'fermeture':100},'droite':{'arrondi':100}}
        def carte(s):
            try:
                fd=fds[s][0]
                self.assertEqual(recevoir(fd,1),b'v')
                os.write(fd,bytes([51+s,s]))
                for cmd,p in [(b'G',{'x':12}),(b'B',pi.PRESETS['joie']),(b'G',coin),(b'Z',{})]:
                    q=pi.paire(p)[s]
                    self.assertEqual(recevoir(fd,1),b'&' if q['arrondi'] else b'@')
                    os.write(fd,bytes([82,s]))
                    msg=recevoir(fd,13 if q['arrondi'] else 12)
                    self.assertEqual(msg,pi.trame(q))
                    if s==1:
                        time.sleep(.025)
                    if refus:
                        os.write(fd,b'P' if s==0 else b'\x15')
                        self.assertTrue(dernier.wait(3))
                        self.assertFalse(select.select([fd],[],[],.03)[0])
                        return
                    pret[s]=True
                    os.write(fd,b'P')
                    self.assertEqual(recevoir(fd,1),cmd)
                    self.assertTrue(all(pret))
                    synchro.wait(2)
                    pret[s]=False
                    os.write(fd,b'\x06')
            except BaseException as e:
                erreurs.append(e)
        synchro=threading.Barrier(2)
        ts=[threading.Thread(target=carte,args=(s,)) for s in (0,1)]
        try:
            for t in ts:t.start()
            def suite():
                with pi.connexion(*[os.ttyname(s) for _,s in fds]) as duo:
                    duo.jouer({'x':12})
                    duo.jouer({'x':12})
                    duo.jouer(pi.PRESETS['joie'],b'B')
                    duo.jouer(coin)
            if refus:
                with self.assertRaisesRegex(ValueError,'refusée'):suite()
            else:suite()
        finally:
            dernier.set()
            for t in ts:t.join()
            for m,s in fds:
                os.close(m);os.close(s)
        if erreurs:raise erreurs[0]


if __name__=='__main__':
    unittest.main()
