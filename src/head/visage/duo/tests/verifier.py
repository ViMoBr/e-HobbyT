"""Contrôles hôte autonomes. Aucun périphérique physique n’est ouvert."""
import os
import pty
import struct
from pathlib import Path
import tempfile
import threading
import subprocess
import sys
import select
racine = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(racine))
from charger import lire, somme, verifier, ada, bilan_attendu

def bord(a, base, j, w):
    q, r = divmod(j*32+16,w)
    i = base+2*q
    v = (w-r)*a[i]+r*a[i+2]+w//2
    assert v <= 32767 and i+2 < len(a)
    return v//w

def dessin(a):
    verifier(a, a[1])
    for b, w, x0, y0 in [(36,a[3],a[2],a[4]), (102,a[14],a[13],0), (168,a[15],320-a[15],256)]:
        for j in range(w):
            h, l = bord(a,b,j,w), bord(a,b+1,j,w)
            assert 0<=x0+j<320 and 0<=y0+h<=y0+l<480
            if b!=36:
                continue
            avant=a[11]
            complet=True
            ecran=[0]*144
            for f in [a[11], *range(a[11],101,7),100,*range(100,a[11],-11),a[11]]:
                k=h+((l-h)*f+50)//100
                ancien=h+((l-h)*avant+50)//100
                if not complet and k==ancien:
                    avant=f
                    continue
                m,n=(k-1,l+1) if complet else (min(ancien,k)-1,max(ancien,k))
                assert 0<=m<=n<=143
                for y in range(m,n+1):
                    ecran[y]=0 if y<k-1 else 1 if y<=k or y>=l else 2
                assert ecran==[0 if y<k-1 or y>l+1 else 1 if y<=k or y>=l else 2 for y in range(144)]
                complet=False
                avant=f

def bloc(fd,n):
    b=b''
    while len(b)<n:
        assert select.select([fd],[],[],8)[0], 'délai série'
        b+=os.read(fd,n-len(b))
    return b

def carte(fd,a,erreurs):
    try:
        assert bloc(fd,1)==b'?'
        os.write(fd,b'V')
        assert bloc(fd,237)==b'\xa5'+a+somme(a)
        os.write(fd,(b'G',b'D')[a[1]])
        assert bloc(fd,1)==b'!'
        attendus=[(192,7548,3929,701),(192,7548,3499,714)]
        os.write(fd,struct.pack('>BBHHHH',69,a[1],*attendus[a[1]]))
    except Exception as exc:
        erreurs.append(exc)

def ports(chemin):
    profils=lire(chemin)
    fds=[pty.openpty(),pty.openpty()]
    erreurs=[]
    try:
        threads=[threading.Thread(target=carte,args=(fd[0],a,erreurs)) for fd,a in zip(fds,profils)]
        for t in threads:t.start()
        subprocess.run([sys.executable,str(racine/'charger.py'),str(chemin),'--bilan','--gauche',os.ttyname(fds[0][1]),
                        '--droite',os.ttyname(fds[1][1])],check=True,timeout=12)
        for t in threads:t.join()
        assert not erreurs, erreurs
    finally:
        for m,s in fds:
            os.close(m)
            os.close(s)

if __name__=='__main__':
    for nom in ('repos','sourire'):
        f=racine/'exemples'/(nom+'.ehv')
        for s,a in enumerate(lire(f)):
            dessin(a)
            if nom=='repos':
                assert bilan_attendu(a)==(192,8687,4388,714)
            else:
                assert bilan_attendu(a)==[(192,7548,3929,701),(192,7548,3499,714)][s]
            assert a[1]==s and 'package Profil is' in ada(a)
        raw=f.read_bytes()
        with tempfile.TemporaryDirectory() as d:
            q=Path(d)/'incorrect.ehv'
            for i in range(len(raw)):
                v=bytearray(raw)
                v[i]^=1
                q.write_bytes(v)
                try:lire(q)
                except ValueError:pass
                else:raise AssertionError(i)
            for i in range(len(raw)):
                q.write_bytes(raw[:i])
                try:lire(q)
                except ValueError:pass
                else:raise AssertionError(i)
            for i,x in [(3,209),(4,252),(6,2),(9,85),(11,101),(14,0),(36,255),(168,225)]:
                v=bytearray(raw)
                v[4+i]=x
                v[238:240]=somme(v[4:238])
                q.write_bytes(v)
                try:lire(q)
                except ValueError:pass
                else:raise AssertionError(i)
    ports(f)
    print('Profils, bornes, clignement simulé et deux pseudo-terminaux OK.')
