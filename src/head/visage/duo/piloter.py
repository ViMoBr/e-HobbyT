#!/usr/bin/env python3
"""Pilotage des expressions R3 sous Linux. Vue de face, X à droite, Y vers le bas."""
import argparse
import contextlib
import json
from pathlib import Path
import random
import sys
import termios
import time
import os

from charger import COTES, lire, ouvrir, reponse, envoyer, somme

REGLAGES = (
    ('x', 'Regard horizontal', -42, 42),
    ('y', 'Regard vertical', -30, 30),
    ('rayon', 'Rayon de pupille Δ', -12, 12),
    ('fermeture', 'Fermeture (%)', 0, 100),
    ('inclinaison', 'Inclinaison des yeux', -16, 16),
    ('sourcil', 'Hauteur des sourcils', -24, 24),
    ('pente', 'Pente des sourcils', -18, 18),
    ('haut', 'Lèvre supérieure', -24, 24),
    ('bas', 'Lèvre inférieure', -24, 24),
    ('sourire', 'Sourire / moue', -28, 28),
)
NOMS = tuple(t[0] for t in REGLAGES)
PRESETS = {
    'neutre': {},
    'attentif': dict(y=-4, sourcil=-9, rayon=3, haut=-3, bas=3),
    'joie': dict(fermeture=20, sourcil=-5, pente=4, sourire=20, haut=-5, bas=9),
    'surprise': dict(y=-3, rayon=6, sourcil=-19, haut=-18, bas=23, sourire=-8),
    'doute': dict(x=19, fermeture=26, inclinaison=6, pente=-12, sourire=-12),
    'fatigue': dict(y=8, fermeture=56, sourcil=10, pente=9, sourire=-14),
}


def pose(**valeurs):
    inconnus = set(valeurs) - set(NOMS)
    if inconnus:
        raise ValueError('champs inconnus '+str(sorted(inconnus)))
    resultat = {}
    for nom, _, lo, hi in REGLAGES:
        v = valeurs.get(nom, 0)
        if type(v) is not int or not lo <= v <= hi:
            raise ValueError(f'{nom} hors de [{lo}, {hi}]')
        resultat[nom] = v
    return resultat


def trame(p):
    etat = pose(**p)
    a = bytes(v if k == 'fermeture' else v + 128 for k, v in etat.items())
    return a + somme(a)


def ecrire(fd, data):
    while data:
        n = os.write(fd, data)
        if n <= 0:
            raise OSError('écriture interrompue')
        data = data[n:]


def attendre(fd, attendu, delai=1.5):
    for octet in attendu:
        r = reponse(fd, delai)
        if r == b'\x15':
            raise ValueError('commande refusée par la carte')
        if r[0] != octet:
            raise ValueError(f'réponse {r.hex()}, attendu {octet:02x}')


class Duo:
    def __init__(self, ports):
        self.ports = ports
        self.derniere = None
        self.actif = False

    def diffuser(self, data):
        for fd in self.ports.values():
            ecrire(fd, data)

    def toutes(self, attendu, delai=1.5):
        for fd in self.ports.values():
            attendre(fd, attendu, delai)

    def jouer(self, p, action=b'G'):
        if action not in (b'G', b'B', b'Z'):
            raise ValueError('commande inconnue')
        msg = trame(p)
        if action == b'G' and self.derniere == msg:
            return
        self.diffuser(b'@')
        for s, fd in self.ports.items():
            attendre(fd, bytes([82, s]))
        self.diffuser(msg)
        # Chaque UNO attend un top distinct, après contrôle de la trame.
        self.toutes(b'P')
        self.diffuser(action)
        self.toutes(b'\x06', 3)
        self.actif = action != b'Z'
        self.derniere = msg if self.actif else None

    def liberer(self):
        if self.actif:
            self.jouer({}, b'Z')


@contextlib.contextmanager
def connexion(gauche=None, droite=None, profil=None):
    if not (gauche or droite):
        raise ValueError('indiquer --gauche ou --droite, ou les deux')
    if gauche and droite and os.path.samefile(gauche, droite):
        raise ValueError('deux ports distincts sont nécessaires')
    profils = lire(profil) if profil else None
    with contextlib.ExitStack() as stack:
        ports = {s: stack.enter_context(ouvrir(nom))
                 for s, nom in enumerate((gauche, droite)) if nom}
        time.sleep(2.5)
        for fd in ports.values():
            termios.tcflush(fd, termios.TCIFLUSH)
        duo = Duo(ports)
        duo.diffuser(b'v')
        for s, fd in ports.items():
            try:
                attendre(fd, b'3')
                cote = reponse(fd, 1)[0]
            except (TimeoutError, ValueError) as e:
                raise ValueError('R3 non détectée à '+COTES[s]+', vérifier le programme de la carte') from e
            if cote != s and not profils:
                raise ValueError('côté incorrect à '+COTES[s]+', vérifier les ports ou préciser --profil')
        if profils:
            for s, fd in ports.items():
                envoyer(fd, profils[s])
        try:
            yield duo
        except (KeyboardInterrupt, SystemExit):
            with contextlib.suppress(OSError, ValueError):
                duo.liberer()
            raise
        else:
            duo.liberer()


def transition(duo, origine, cible, duree):
    """Interpolation au temps écoulé. Au plus une pose en vol."""
    debut = time.monotonic()
    while True:
        t = min(1., (time.monotonic()-debut)/duree)
        k = t*t*(3-2*t)
        p = {n: round(origine[n]*(1-k)+cible[n]*k) for n in NOMS}
        duo.jouer(p)
        if t >= 1:
            return
        time.sleep(.012)


def demo(duo):
    p = pose()
    duo.jouer(p)
    for nom, etat in [('Gauche',dict(x=-32)),('Droite',dict(x=32)),
                      ('Haut',dict(y=-16)),('Bas',dict(y=14)),
                      ('Centre',{}),('Dilatation',dict(rayon=7)),('Centre',{}),
                      *list(PRESETS.items())[1:],('neutre',{})]:
        print(nom, flush=True)
        q = pose(**etat)
        transition(duo,p,q,.38)
        p = q
        if nom in ('Droite','joie','neutre'):
            duo.jouer(q,b'B')
        time.sleep(.5)


def panneau(duo):
    import tkinter as tk
    from tkinter import ttk, filedialog, messagebox
    try:
        root = tk.Tk()
    except tk.TclError as e:
        raise ValueError('affichage Tk indisponible, utiliser --demo') from e
    root.title('e-HobbyT   /   Expressions R3')
    cadre = ttk.Frame(root,padding=16)
    cadre.pack(fill='both',expand=True)
    cadre.columnconfigure(1,weight=1)
    ttk.Label(cadre,text='Visage   /   '+ ' et '.join(COTES[s] for s in duo.ports),
              font=('Sans',15,'bold')).grid(row=0,column=0,columnspan=3,sticky='w',pady=(0,8))
    actions=ttk.Frame(cadre)
    actions.grid(row=1,column=0,columnspan=3,pady=6)
    champs={}
    for i,(k,nom,lo,hi) in enumerate(REGLAGES,2):
        v=champs[k]=tk.IntVar(value=0)
        ttk.Label(cadre,text=nom).grid(row=i,column=0,sticky='w')
        tk.Scale(cadre,variable=v,from_=lo,to=hi,resolution=1,length=320,showvalue=False,
                 orient='horizontal',highlightthickness=0).grid(row=i,column=1,sticky='ew',padx=10,pady=3)
        ttk.Label(cadre,textvariable=v,width=5,anchor='e').grid(row=i,column=2)
    def regler(p):
        for k,v in pose(**p).items():
            champs[k].set(v)
    def actuel():
        return {k:v.get() for k,v in champs.items()}
    for nom,p in PRESETS.items():
        ttk.Button(actions,text=nom.capitalize(),command=lambda p=p:regler(p)).pack(side='left',padx=2)
    def fichier(lire_pose):
        options=dict(filetypes=[('Expression R3','*.json')],defaultextension='.json')
        nom=(filedialog.askopenfilename if lire_pose else filedialog.asksaveasfilename)(**options)
        if not nom:
            return
        try:
            if lire_pose:
                regler(json.loads(Path(nom).read_text(encoding='utf-8')))
            else:
                Path(nom).write_text(json.dumps(actuel(),indent=2)+'\n',encoding='utf-8')
        except (TypeError, OSError, ValueError) as e:
            messagebox.showerror('Expression',str(e))
    barre=ttk.Frame(cadre)
    barre.grid(row=12,column=0,columnspan=3,pady=(15,5))
    auto=tk.BooleanVar(value=True)
    cligner=tk.BooleanVar(value=False)
    ttk.Button(barre,text='Cligner',command=lambda:cligner.set(True)).pack(side='left')
    ttk.Checkbutton(barre,text='Automatique',variable=auto).pack(side='left',padx=12)
    for label,mode in [('Ouvrir',True),('Enregistrer',False)]:
        ttk.Button(barre,text=label,command=lambda m=mode:fichier(m)).pack(side='left',padx=3)
    etat=tk.StringVar(value='En attente des deux dalles' if len(duo.ports)==2 else 'En attente de la dalle')
    ttk.Label(cadre,textvariable=etat).grid(row=13,column=0,columnspan=3,pady=6)
    prochain=time.monotonic()+4
    erreurs=[]
    def mise_a_jour():
        nonlocal prochain
        debut=time.monotonic()
        blink=cligner.get() or (auto.get() and debut>=prochain)
        p=actuel()
        if blink or trame(p)!=duo.derniere:
            try:
                duo.jouer(p,b'B' if blink else b'G')
            except (OSError,ValueError) as exc:
                erreurs.append(exc)
                root.destroy()
                return
            etat.set(('Clignement acquitté' if blink else 'Pose acquittée')+
                     ' en %.0f ms    ·    vue de face'%((time.monotonic()-debut)*1000))
            if blink:
                prochain=time.monotonic()+random.uniform(2.5,6)
                cligner.set(False)
        root.after(20,mise_a_jour)
    root.after(10,mise_a_jour)
    root.mainloop()
    if erreurs:
        raise erreurs[0]


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--gauche',metavar='PORT')
    parser.add_argument('--droite',metavar='PORT')
    parser.add_argument('--profil',type=Path,help='charger un EHV1 une seule fois à l’ouverture')
    mode=parser.add_mutually_exclusive_group()
    mode.add_argument('--demo',action='store_true',help='séquence de contrôle sans fenêtre')
    mode.add_argument('--pose',type=Path,help='expression JSON R3')
    mode.add_argument('--preset',choices=PRESETS)
    parser.add_argument('--secondes',type=float,default=3,help='durée de maintien de --pose ou --preset')
    args=parser.parse_args()
    p=None
    if args.pose or args.preset:
        if not 0 < args.secondes <= 3600:
            parser.error('durée de 0 à 3600 secondes, strictement positive')
        data=json.loads(args.pose.read_text(encoding='utf-8')) if args.pose else PRESETS[args.preset]
        if not isinstance(data,dict):
            parser.error('objet JSON attendu')
        p=pose(**data)
    with connexion(args.gauche,args.droite,args.profil) as duo:
        if args.demo:
            demo(duo)
        elif p is not None:
            duo.jouer(p)
            time.sleep(args.secondes)
        else:
            panneau(duo)


if __name__=='__main__':
    try:
        main()
    except KeyboardInterrupt:
        pass
    except ImportError:
        sys.exit('Pour le panneau, installer python3-tk. Le mode --demo fonctionne sans Tk.')
    except (OSError,ValueError,termios.error) as e:
        sys.exit('Pilotage interrompu — '+str(e))
