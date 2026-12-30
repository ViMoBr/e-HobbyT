#!/usr/bin/env python3
"""Fabrique deux versions de 30 formes inédites et les numérote pour l'écoute."""
# SPDX-License-Identifier: GPL-2.0-only
from pathlib import Path
import csv, shutil
import atelier

def preparer():
    Path('sorties').mkdir(exist_ok=True)
    prises,index = atelier.inventaire()
    manque = [t for t in atelier.LISTE[:15] if t not in prises]
    if manque:
        raise ValueError('Formes à annoter : '+', '.join(manque))
    with open('correction.tsv',encoding='utf-8') as f:
        lignes = list(csv.reader(f,delimiter='\t'))[1:]
    for mot in sorted({f.split('_')[0] for _,f,*reste in lignes}):
        atelier.produire(mot,prises,index,125.)
    dest=Path('sorties/ecoute')
    dest.mkdir(exist_ok=True)
    for num,f,*reste in lignes:
        shutil.copyfile(Path('sorties')/f,dest/f'{int(num):02}.wav')
    print("60 essais dans sorties/ecoute. Remplir ecoute.tsv avant d'ouvrir correction.tsv.")

if __name__=='__main__':
    preparer()
