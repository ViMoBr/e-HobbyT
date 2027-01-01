#!/usr/bin/env python3
"""Atelier français de diphones LPC, pour l'étage de sortie d'e-HobbyT."""
# SPDX-License-Identifier: GPL-2.0-only
# Chirp et synthèse d'après Talkie de Peter Knight, copyright 2011.
from pathlib import Path
import argparse, csv, math, re, sys, wave
import numpy as np
from scipy.signal import resample_poly
import parler

V, C = "aiu", "ptkms"
LISTE = [v+c+v for c in C for v in V] + [c+'a' for c in C]
FS = 8000
CHIRP = [0,42,-44,50,-78,18,37,20,2,-31,-59,2,95,90,5,15,38,-4,-91,-91,
         -42,-35,-36,-4,37,43,34,33,15,-1,-8,-18,-19,-17,-9,-10,-6,0,3,2,1]
def paires(mot):
    return list(zip('_'+mot, mot+'_'))


def lire(nom):
    """Le texte donne alternativement frontière, coupe, frontière, etc."""
    base = Path('prises') / nom
    texte = base.with_suffix('.txt')
    tg = base.with_suffix('.TextGrid')
    if texte.is_file():
        ms = [float(t.replace(',','.')) for t in texte.read_text().split()]
    elif tg.is_file():
        b = tg.read_bytes()
        s = b.decode('utf-16' if b.startswith((b'\xff\xfe',b'\xfe\xff')) else 'utf-8-sig')
        ms = [1000*float(t) for t in re.findall(r'(?m)^\s*number\s*=\s*([0-9.eE+-]+)',s)]
    else:
        return None
    with wave.open(str(base.with_suffix('.wav')), 'rb') as f:
        if (f.getnchannels(),f.getsampwidth()) != (1,2) or f.getframerate()<8000:
            raise ValueError(f'{nom} : WAV mono PCM 16 bits, au moins 8000 Hz')
        fs = f.getframerate()
        x = np.frombuffer(f.readframes(f.getnframes()),'<i2').astype(float)/32768
    if not len(x) or np.max(np.abs(x)) < 1e-5:
        raise ValueError(f'{nom} : fichier vide ou muet')
    if max(abs(x)) > .999:
        print(f'Attention, crêtes proches de la saturation dans {nom}.',file=sys.stderr)
    d = math.gcd(fs,FS)
    x = resample_poly(x-np.mean(x),FS//d,fs//d)
    t = [round(v*8) for v in ms]  # repères en échantillons après filtrage et décimation
    n = 2*len(nom)+1
    # Pour p/t/k, un marqueur facultatif entre centre et fin de consonne.
    explosion = None
    if nom[-2] in 'ptk' and len(t)==n+1:
        if not t[-5] < t[-4] < t[-3]:
            raise ValueError(f'{nom} : explosion hors de la seconde moitié de la consonne')
        explosion = t.pop(-4)
    if len(t)!=n or t[0]<0 or t[-1]>len(x) or any(b<=a for a,b in zip(t,t[1:])):
        raise ValueError(f'{nom} : {n} repères croissants dans la prise attendus, voir le guide')
    t = [max(0,t[0]-400)] + t + [min(len(x),t[-1]+400)]
    if t[0]==t[1] or t[-1]==t[-2]:
        raise ValueError(f'{nom} : laisser du silence aux deux extrémités')
    return x,t,explosion


def inventaire():
    prises, index = {}, {}
    for nom in LISTE:
        lu = lire(nom)
        if lu is None:
            continue
        prises[nom] = lu
        _, t, _ = lu
        for j,paire in enumerate(paires(nom)):
            a,b,c = t[2*j:2*j+3]
            index.setdefault(paire,[]).append((nom,a,b,c))
    with open('sorties/index.tsv','w',encoding='utf-8') as f:
        w = csv.writer(f,delimiter='\t')
        w.writerow(['gauche','droite','prise','debut_8k','frontiere_8k','fin_exclue_8k','explosion_8k'])
        for (u,v),choix in sorted(index.items()):
            for nom,a,b,c in choix:
                e = prises[nom][2]
                w.writerow([u,v,nom,a,b,c,e if e and a<=e<c else ''])
    return prises,index


def chemin(mot,index):
    # Choisir la suite avec le moins de changements de prise. Garder les
    # transitions V-C-V internes lorsqu'on hésite entre deux coupes.
    pairs = paires(mot)
    manque = ['-'.join(q) for q in pairs if q not in index]
    if manque:
        raise ValueError("diphones manquants : "+', '.join(manque))
    etats = [(0,[])]
    for q in pairs:
        nouv = []
        for obj in index[q]:
            def cout(prev):
                s,l = prev
                raccord = l and (obj[0]!=l[-1][0] or obj[1]!=l[-1][3])
                return s + (1 if raccord else 0)
            et = min(etats,key=cout)
            nouv.append((cout(et),et[1]+[obj]))
        etats = nouv
    return min(etats,key=lambda e:e[0])[1]


def lpc(fen):
    """Levinson-Durbin avec régularisation puis élargissement des résonances."""
    y = (fen-np.mean(fen))*np.hamming(len(fen))
    r = np.correlate(y,y,'full')[len(y)-1:len(y)+10]
    r[0] = r[0]*1.002+1e-10
    a = np.array([1.])
    err = r[0]
    for m in range(1,11):
        k = np.clip(-a.dot(r[1:m+1][::-1])/err,-.985,.985)
        a = np.r_[a,0.] + k*np.r_[0.,a[::-1]]
        err *= 1-k*k
    a *= .988**np.arange(11)
    k = [0]*10
    for m in range(10,0,-1):
        v = a[m]
        k[m-1] = round(float(np.clip(v,-.99,.99))*(32768 if m<=2 else 128))
        a = (a[:-1]-v*a[:0:-1])/(1-v*v)
    return k


def grille(prises,chemin_mot,mot):
    """Durees de trames calees sur les sons, en echantillons.
    5 ms du relachement de p t k au son suivant, 10 ms pres des frontieres,
    25 ms au plus ailleurs. La somme redonne la duree exacte du mot."""
    zones = []                  # [son, debut, fin], demi-sons reunis
    bruits = []                 # relachements, sur la meme echelle
    t = 0
    for (g,d),(nom,a,b,c) in zip(paires(mot),chemin_mot):
        burst = prises[nom][2]
        if burst and a<=burst<b: bruits.append(t+burst-a)
        for son,n in ((g,b-a),(d,c-b)):
            if zones and zones[-1][0]==son and son!='_': zones[-1][2] += n
            else: zones.append([son,t,t+n])
            t += n
    morceaux = []               # (longueur, duree maximale)
    for son,a,b in zones:
        e = next((x for x in bruits if a<x<b),None)
        if son in 'ptk' and e:
            morceaux += [(e-a,200),(b-e,40)]
        elif son in V and b-a>=640:
            morceaux += [(240,80),(b-a-480,200),(240,80)]
        elif son in V:
            morceaux.append((b-a,80))
        else:
            morceaux.append((b-a,200))
    durees = []
    for n,maxi in morceaux:
        m = max(1,math.ceil(n/maxi))
        durees += [n*(i+1)//m-n*i//m for i in range(m)]
    return durees


def trames(prises,chemin_mot,mot,pas,f0):
    """Centres sur une grille unique. N'arrondir ni chaque demi-son ni chaque diphone.
    pas : duree commune, ou liste des durees de chaque trame."""
    p = round(FS/f0)
    segments = []
    duree = 0
    for (g,d),(nom,a,b,c) in zip(paires(mot),chemin_mot):
        segments.append((duree,duree+c-a,nom,a,b,g,d))
        duree += c-a
    blocs = []
    if isinstance(pas,int):
        centres = range(pas//2,duree,pas)
    else:
        centres = [sum(pas[:i])+n//2 for i,n in enumerate(pas)]
    for t in centres:
        debut,_,nom,a,b,g,d = next(s for s in segments if s[0]<=t<s[1])
        x,_,burst = prises[nom]
        j = a+t-debut
        son = g if j<b else d
        # Une fermeture marquée doit rester silencieuse. Les indices de
        # phase des voyelles sont pilotés ici par une hauteur imposée.
        if son=='_' or (son in 'ptk' and burst and j<burst):
            blocs.append((0,0,[0]*10))
            continue
        voise = son in 'aium'
        largeur = 80 if voise else 40
        f = x[max(j-largeur,0):j+largeur]
        if len(f)<12:
            blocs.append((0,0,[0]*10))
            continue
        k = lpc(f)
        # Estimation du gain par le niveau local de la source et celui
        # d'un essai du filtre quantifié. Une brève explosion est un cas
        # particulier à surveiller lorsque le pas atteint 25 ms.
        niveau = np.std(x[max(j-36,0):j+36])
        cible = min(19.,110*niveau)
        ref = 40 if voise else 8
        probe = rendu([(ref,p if voise else 0,k)],max(200,2*p))
        gain = min(170 if voise else 58,round(ref*cible/max(1.,np.std(probe))))
        if niveau<.002: gain = 0
        blocs.append((gain,p if voise else 0,k))
    return blocs


def s16(z):
    return ((z+32768)&65535)-32768


def rendu(blocs,pas):
    """Même arithmétique que le filtre AVR. L'état survit à tous les raccords."""
    phase, bruit, x = 0,1,[0]*10
    out = []
    for i_trame,(gain,p,k) in enumerate(blocs):
        for _ in range(pas if isinstance(pas,int) else pas[i_trame]):
            if p:
                phase = (phase+1) if phase+1<p else 0
                u = CHIRP[phase]*gain >> 8 if phase<len(CHIRP) else 0
            else:
                bruit = (bruit>>1) ^ (0xb800 if bruit&1 else 0)
                u = gain if bruit&1 else -gain
            for i in range(9,-1,-1):
                u = s16(u-((k[i]*x[i] >> 15) if i<2 else (s16(k[i]*x[i]) >> 7)))
                if i==0: u = min(511,max(-512,u))
                if i<9:
                    x[i+1] = s16(x[i]+((k[i]*u >> 15) if i<2 else (s16(k[i]*u) >> 7)))
            x[0] = u
            out.append((u>>2)+128)
    return out


def produire(mot,prises,index,f0,port=None,durees=False):
    if not mot or any(x not in V+C for x in mot):
        raise ValueError("alphabet de l'essai : a i u p t k m s")
    chemin_mot = chemin(mot,index)
    print(mot, ' '.join(f'{u}-{v}({s[0]})' for (u,v),s in zip(paires(mot),chemin_mot)))
    for ms in (5,25):
        pas = ms*8
        blocs = trames(prises,chemin_mot,mot,pas,f0)
        prefix = Path('sorties')/f'{mot}_{ms}ms'
        with prefix.with_suffix('.tsv').open('w') as f:
            w = csv.writer(f,delimiter='\t')
            w.writerow(['ms','energie','periode']+['K'+str(j) for j in range(1,11)])
            for j,(e,p,k) in enumerate(blocs): w.writerow([j*ms,e,p]+k)
        pcm = bytes(rendu(blocs,pas))
        with wave.open(str(prefix.with_suffix('.wav')),'wb') as f:
            f.setparams((1,1,FS,0,'NONE','NONE'))
            f.writeframes(pcm)
        if not any(t[0] for t in blocs):
            print("Attention, niveau nul. Vérifier la prise et les repères.")
        if port and ms==25 and not durees:
            parler.jouer(port,[parler.paquet(*t) for t in blocs]+[parler.FIN],2.5)
    if durees:
        pas = grille(prises,chemin_mot,mot)
        blocs = trames(prises,chemin_mot,mot,pas,f0)
        prefix = Path('sorties')/f'{mot}_var'
        with prefix.with_suffix('.tsv').open('w') as f:
            w = csv.writer(f,delimiter='\t')
            w.writerow(['ms','duree_ech','energie','periode']+['K'+str(j) for j in range(1,11)])
            for j,(e,p,k) in enumerate(blocs): w.writerow([sum(pas[:j])/8,pas[j],e,p]+k)
        with wave.open(str(prefix.with_suffix('.wav')),'wb') as f:
            f.setparams((1,1,FS,0,'NONE','NONE'))
            f.writeframes(bytes(rendu(blocs,pas)))
        if port:
            parler.jouer(port,[parler.paquet(*t,duree=n) for t,n in zip(blocs,pas)]
                         +[parler.FIN],2.5,durees=True)


def main():
    arg = argparse.ArgumentParser(description=__doc__)
    arg.add_argument('mots',nargs='*',help='formes phonétiques, par exemple api tapi')
    arg.add_argument('--f0',type=float,default=125.)
    arg.add_argument('--port',help='envoi facultatif du mode 25 ms vers le Nano')
    arg.add_argument('--durees',action='store_true',
                     help='trames de duree variable, voix.hex a jour necessaire avec --port')
    opt = arg.parse_args()
    if not 75<=opt.f0<=280: arg.error("75 à 280 Hz pour cet essai")
    if opt.port and len(opt.mots)!=1: arg.error("une seule forme pour --port")
    Path('sorties').mkdir(exist_ok=True)
    prises,index = inventaire()
    print(len(prises),'prises annotées sur 20,',len(index),'diphones sur 41.')
    for mot in opt.mots: produire(mot,prises,index,opt.f0,opt.port,opt.durees)


if __name__=='__main__':
    try: main()
    except (ValueError,OSError,wave.Error,EOFError) as err:
        sys.exit(f'Erreur : {err}')
