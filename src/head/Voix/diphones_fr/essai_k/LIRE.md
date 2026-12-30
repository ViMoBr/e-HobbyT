# Comparer « Coucou papi » à 25 ms sur PC et Nano

Décompresser l’archive dans le dossier diphones_fr qui contient parler.py.
Le répertoire essai_k doit se trouver à côté de parler.py. Le script de lecture
demande uniquement Python 3 sous Linux et le module parler.py de l’atelier.

Revenir au volume minimal avant de lancer, puis monter doucement. Avec le Nano
déjà chargé avec voix.hex ou banc.hex et le port série disponible, lancer
depuis diphones_fr

```sh
python3 essai_k/jouer_k.py ABC --port /dev/ttyUSB0
```

On peut remplacer ABC par A, B, C ou ABA. L’attente initiale de 5 s laisse
passer le chargeur du Nano. Les trames sont déjà calculées, les prises
originales ne sont requises que pour les recalculer.

- A reprend les 52 trames de kukupapi_25ms.wav à 125 Hz.
- B remplace les quatre trames non voisées des deux /k/. Pour chaque /k/,
  l’analyse cible les dix premières millisecondes après le relâchement dans
  uku.wav, puis un second segment de bruit, avec filtrage des graves et réglage
  du gain. Le calendrier des trames et les voyelles restent inchangés.
- C reprend B et passe la période de 64 à 40 échantillons pour toutes les
  trames voisées, soit 200 Hz au lieu de 125 Hz. Les autres paramètres restent
  inchangés. Le volume perçu peut changer. C’est une expérience de hauteur.

A.wav, B.wav et C.wav correspondent aux trois envois séparés, chacun après
purge. Coucou_papi_ABC.wav reproduit les registres de sortie du Nano simulé
lors d’un envoi continu ABC, avec 700 ms entre les phrases. Le générateur
pseudo-aléatoire et la phase ne sont pas réinitialisés entre les phrases
du même envoi. Pour comparer une phrase exactement, écouter son WAV puis
l’envoyer seule. Les WAV sont en PCM 8 bits mono à 8 kHz, sans correction
de volume ni simulation de l’électronique.

Les essais B et C sont propres à cette phrase. La qualité reste à apprécier
à l’oreille. Le recalcul facultatif par python3 essai_k/fabriquer.py depuis
diphones_fr demande les prises et annotations de décembre, NumPy et SciPy.
Il régénère les trois WAV et TSV séparés.
