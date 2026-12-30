"""Recalcul facultatif depuis le dossier diphones_fr, avec les prises annotées de décembre."""
from pathlib import Path
import numpy as np
from scipy.signal import butter,sosfiltfilt
from scipy.io.wavfile import write
import sys
sys.path.insert(0,str(Path.cwd()))
import atelier as a
base=Path(__file__).resolve().parent
def fabriquer():
    pr,idx=a.inventaire()
    code='kukupapi'
    chemin=a.chemin(code,idx)
    A=a.trames(pr,chemin,code,200,125)
    departs=[]
    t=0
    for (g,d),(nom,l,f,r) in zip(a.paires(code),chemin):
        x,_,burst=pr[nom]
        if g=='k' and d=='u':
            if not burst or not (l<burst<f):raise ValueError("Relâchement absent")
            departs.append((t+burst-l,x,burst,t+f-l))
        t+=r-l
    if len(A)!=52 or [i for i,_,_,_ in departs]!=[1128,3440]:
        raise ValueError("Les repères ne correspondent plus à cet essai.")
    B=list(A)
    for pos,x,burst,voyelle in departs:
        # Deux trames de bruit. La première saisit les 10 ms du relâchement.
        # On atténue le grave présent même pendant la fermeture dans uku.wav.
        # La suivante conserve une aspiration plus douce.
        for j,(fc,offset,rms) in enumerate([(600,0,10),(340,18,5)]):
            y=sosfiltfilt(butter(2,fc,'highpass',fs=8000,output='sos'),x)
            start=burst+offset*8
            k=a.lpc(y[start:start+80])
            son=np.array(a.rendu([(12,0,k)],200),float)
            gain=min(50,max(1,round(12*rms/max(1.,np.std(son)))))
            B[round(voyelle/200)-2+j]=(gain,0,k)
    # C ne change que la période des trames voisées de B. Pas de nouveau gain.
    C=[(e,40 if p else 0,k) for e,p,k in B]
    for nom,seq in zip('ABC',[A,B,C]):
        tr=np.array([[i*25,e,p,*k] for i,(e,p,k) in enumerate(seq)],int)
        np.savetxt(base/(nom+'.tsv'),tr,fmt='%i',delimiter='\t',comments='',
                   header='ms\tenergie\tperiode\t'+'\t'.join('K'+str(j) for j in range(1,11)))
        y=np.array(a.rendu(seq,200),dtype='uint8')
        write(base/(nom+'.wav'),8000,y)
if __name__=='__main__': fabriquer()
