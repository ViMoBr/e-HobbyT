"""Essai de Coucou papi sur le Nano à trames de 25 ms. Volume bas."""
import sys,argparse,csv
from pathlib import Path
sys.path.insert(0,str(Path.cwd()))
import parler as p
base=Path(__file__).resolve().parent
def sequence(ordre):
    for i,nom in enumerate(ordre):
        if i:
            for _ in range(28): yield p.paquet(0)
        with open(base/(nom+'.tsv'), encoding='ascii') as f:
            r=csv.reader(f,delimiter='\t')
            next(r)
            rows=list(r)
        if len(rows)!=52: raise ValueError("Nombre de trames incorrect")
        for j,row in enumerate(rows):
            ms,e,per,*k=map(int,row)
            if ms!=25*j or not 0<=e<254 or len(k)!=10: raise ValueError("Trame incorrecte")
            yield p.paquet(e,per,k)
    yield p.FIN
if __name__=='__main__':
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("ordre",nargs="?",default="ABC")
    ap.add_argument("--port",default="/dev/ttyUSB0")
    ap.add_argument("--delai",type=float,default=5)
    opts=ap.parse_args()
    ordre=opts.ordre.upper()
    if not ordre or set(ordre)-set("ABC"):ap.error("Choisir A, B, C ou une suite telle que ABC.")
    blocs=list(sequence(ordre))
    print("Ordre",ordre,"— attente du chargeur puis lecture à volume bas.")
    p.jouer(opts.port,blocs,opts.delai)
