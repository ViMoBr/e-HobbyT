"""Contrôles mécaniques sans micro et sans ouverture de la liaison série."""
from pathlib import Path
import math, wave, os, itertools, tempfile
import numpy as np
import atelier as a
import parler as p

def test():
    # Comparaison de l'émulation PC au WAV de référence (atelier précédent).
    dossier = Path(__file__).resolve().parent
    def convertir(seq):
        k,per = [0]*10,0
        for tr in seq:
            if tr==[15]: return
            if tr==[0]:
                yield 0,per,k[:]
                continue
            e,r,idx,*kk = tr
            per = p.PERIODES[idx]
            for j,i in enumerate(kk): k[j]=p.K[j][i]
            yield p.ENERGIES[e],per,k[:]
    with wave.open(str(dossier/'reference/voyelles.wav')) as f:
        ref = f.readframes(f.getnframes())
    pcm = bytes(a.rendu(convertir(p.indices(dossier/'reference/voyelles.txt')),200))
    assert len(pcm)==15600 and pcm==ref
    print('Émulation, 15 600 échantillons identiques à la référence A I OU.')
    # Sons artificiels de test sans contenu linguistique.
    Path('prises').mkdir()
    Path('sorties').mkdir()
    for nom in a.LISTE:
        signal = (np.sin(2*math.pi*140*np.arange(16000)/16000)*4200).astype('<i2')
        signal[:3200] = 0
        signal[11200:] = 0
        with wave.open(f'prises/{nom}.wav','wb') as f:
            f.setparams((1,2,16000,0,'NONE','NONE'))
            f.writeframes(signal.tobytes())
        t = [200,300,400,450,500,600,700] if len(nom)==3 else [400,450,500,600,700]
        if nom[-2] in 'ptk': t.insert(-3,480)
        Path(f'prises/{nom}.txt').write_text(' '.join(map(str,t)))
    prises,index = a.inventaire()
    assert len(index)==41 and len(prises)==20
    assert len(index['a','p'])==1 and index['p','i'][0][0]=='ipi'
    for u,c,v in itertools.product(a.V,a.C,a.V):
        assert len(a.chemin(u+c+v,index))==4
    for ligne in (dossier/'mots.tsv').read_text().splitlines()[1:]:
        assert a.chemin(ligne.split('\t')[1],index)
    assert [s[0] for s in a.chemin('api',index)]==['apa','apa','ipi','ipi']
    for mot in ('api','tapi','ami','isi'):
        a.produire(mot,prises,index,125.)
        for pas in (5,25):
            with wave.open(f'sorties/{mot}_{pas}ms.wav') as f:
                out = f.readframes(f.getnframes())
                assert f.getframerate()==8000 and len(set(out))>3
    print('Index, 41 paires, 45 parcours VCV, mots et sorties audio contrôlés.')

if __name__=='__main__':
    cwd=Path.cwd()
    with tempfile.TemporaryDirectory() as d:
        try:
            os.chdir(d)
            test()
        finally: os.chdir(cwd)
