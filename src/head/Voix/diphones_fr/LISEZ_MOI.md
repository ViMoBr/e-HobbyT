# e-HobbyT · Première base de diphones français

**Expérience proposée** — Enregistrer « apa » et « ipi » et écouter « api » sans
avoir prononcé cette combinaison. Le même essai peut se faire hors ligne à
deux cadences. Le Nano peut rester débranché.

Ce dossier fournit un plan d'enregistrement et un prototype de synthèse.
La voix est à enregistrer. Le dossier reference contient uniquement les
trois voyelles de contrôle du projet. Aucune base de voix MBROLA n'est requise.

## 1. Préparer l'essai sur Ubuntu

Depuis le dossier décompressé, avec Python 3, NumPy et SciPy, exécuter les contrôles.
La commande d'installation est utile si des paquets manquent.

```bash
sudo apt install python3-numpy python3-scipy alsa-utils praat
python3 verifier.py
```

Le contrôle reproduit les 15 600 échantillons des trois voyelles du décodeur de référence.
Il utilise ensuite des signaux artificiels temporaires pour vérifier l'indexation et
les raccords. Il ne valide ni une voix humaine ni la qualité de l'analyse.

## 2. Enregistrer

Conserver le même locuteur, le même micro, le même gain et la même distance.
Parler avec une hauteur confortable assez régulière. Articuler les deux syllabes
d'un seul mouvement, sans scander et sans prolonger exagérément la consonne.
Garder au moins 150 ms de calme avant et après. Éviter la saturation, les effets
et les traitements automatiques. Conserver les prises originales.

Le fichier corpus.tsv se lit dans LibreOffice Calc avec tabulation comme séparateur.
Dans les codes, u indique le « ou » français, s reste sourd comme dans « assis »,
k garde le son de « cou ». Les trois essais de chaque forme peuvent être enregistrés
séparément. Sélectionner la meilleure prise et en copier une version dans prises/.
Exemple pour deux prises retenues, avec l'entrée ALSA par défaut.

```bash
mkdir -p prises
arecord -f S16_LE -c 1 -r 48000 -d 3 prises/apa.wav
arecord -f S16_LE -c 1 -r 48000 -d 3 prises/ipi.wav
```

Ne pas relancer ces commandes sur une prise à conserver. Le format accepté est
WAV PCM mono 16 bits, par exemple à 16, 44,1 ou 48 kHz. L'outil filtre et rééchantillonne à 8 kHz.

## 3. Annoter chaque prise

Afficher le son et le spectrogramme dans Praat. Mesurer les instants depuis le
début du WAV. Deux modes de saisie sont possibles.

- Écrire les instants en millisecondes, séparés par des espaces, dans un texte
  du même nom, par exemple prises/apa.txt. Virgule ou point décimal acceptés.
- Créer un TextGrid avec un seul niveau de points, nommé reperes. Placer les points
  ci-dessous dans l'ordre et enregistrer au format texte long de Praat, par exemple
  prises/apa.TextGrid. Le script lit les champs number en secondes. Les noms des
  points sont libres. Si un .txt existe il est prioritaire.

| Repère | Exemple fictif « apa » (ms) | Comment le choisir |
|---|---:|---|
| Début V1 | 200 | Première voyelle audible |
| Coupe V1 | 295 | Zone stable de la première voyelle |
| V1 vers C | 390 | Début de la fermeture des lèvres |
| Coupe C | 430 | À l'intérieur de la fermeture silencieuse |
| Explosion | 463 | Début du relâchement, avant la reprise de la voix |
| C vers V2 | 485 | Début des vibrations régulières de la voyelle suivante |
| Coupe V2 | 580 | Partie stable de la deuxième voyelle |
| Fin V2 | 680 | Fin de la voix |

La ligne correspondante serait `200 295 390 430 463 485 580 680`.
Ces valeurs illustrent la méthode. Il faut relever les temps sur chaque prise,
y compris pour deux répétitions du même mot.

- Pour /p t k/, marquer de préférence l'explosion. Sans ce point facultatif, toute
  la consonne est modélisée en bruit modulé par le niveau local. Une erreur de quelques
  millisecondes peut déplacer ou effacer une explosion.
- Pour /m s/, omettre l'explosion. Repérer le début et la fin du murmure nasal
  ou de la friction. Couper au milieu d'une partie régulière de ce son.
- Pour les formes CV comme « ta », retirer les deux premiers points de la liste.
  Le premier repère est le début de la consonne. Pour une occlusive initiale, définir
  une courte fermeture prise dans le silence qui précède le relâchement.

Le script place automatiquement les coupes extérieures jusqu'à 50 ms de part et
d'autre de la parole. La prise entière reste disponible pour l'analyse.

## 4. Écouter sans l'électronique

Avec les seules formes apa et ipi, comparer les témoins et les deux recombinaisons.

```bash
python3 atelier.py apa ipi api ipa
aplay sorties/api_5ms.wav
aplay sorties/api_25ms.wav
```

Ajouter la forme ta pour construire « tapis ». La forme ata offre un témoin
supplémentaire et donne aussi a-t. Utiliser les codes phonétiques de mots.tsv.

```bash
python3 atelier.py tapi
python3 atelier.py --f0 140 tapi
```

Chaque exécution réécrit les fichiers de même nom dans sorties/. Garder une copie
si l'on souhaite comparer plusieurs hauteurs. Le débit temporel d'analyse est
indépendant de la fréquence audio de 8 kHz. Le fichier index.tsv dans sorties/
donne les couples, les prises et les positions en échantillons à 8 kHz, comptés
depuis zéro. L'intervalle commence au premier point inclus et s'arrête au dernier
point exclu. La frontière interne sert à attribuer les deux demi-sons.

Exemple de lecture de l'index fictif ci-dessus, à 8 échantillons par milliseconde.

| Paire | Début | Frontière | Fin exclue | Explosion |
|---|---:|---:|---:|---:|
| a-p | 2360 | 3120 | 3440 | — |
| p-a | 3440 | 3880 | 4640 | 3704 |

Le raccord entre a-p et p-i se fait à la coupe C de chacune des deux prises.
L'explosion de « ipi » est ainsi préservée avec sa voyelle. Une paire au milieu
d'une autre prise est utilisable aussi. Le programme minimise le nombre de
changements de prise quand plusieurs parcours sont possibles. Le journal affiche
la provenance de chaque segment.

## 5. Relier le Nano si le micrologiciel Ada 83 est déjà chargé

```bash
python3 atelier.py --port /dev/ttyUSB0 tapi
```

L'envoi est facultatif. Seul le rendu à 25 ms est transmis par parler.py avec le
protocole existant à 38 400 bauds. Les .tsv de sorties/ montrent les paramètres
développés, directement en Q15 et Q7. Ils diffèrent des indices du format Talkie.
Le script ne modifie ni le programme ni la mémoire Flash du Nano.

## 6. Comparer les résultats sans lire la réponse

Après annotation des 15 formes VCV, lancer `python3 campagne.py`.
Le programme crée 60 fichiers numérotés dans sorties/ecoute/ dans un ordre
mélangé reproductible. Écouter les fichiers sans regarder correction.tsv.
Dans ecoute.tsv, noter les trois sons entendus, puis la consonne seule.
Chaque combinaison de deux voyelles différentes et d'une consonne est présentée
aux deux cadences. Compter les identifications correctes sur 30 par cadence et
les confusions par exemple entre /p/, /t/ et /k/. Pour chaque consonne il y a
six réponses par cadence. Le nombre d'essais reste modeste.

Les intervalles entre trames sont de 5 ou 25 ms pour les deux versions de la méthode
par diphones. Cette comparaison mesure l'effet de la cadence. Pour mesurer l'effet
du choix des diphones lui-même, ajouter une troisième condition avec les phonèmes
interpolés de référence, au même pas, au même niveau et aux mêmes durées.

## 7. Ce que calcule le prototype

Le programme construit un index des prises puis compose les segments sur une grille
temporelle commune. Une seule horloge évite de cumuler les arrondis aux raccords.
Il calcule les coefficients sur demande dans le contexte original de chaque prise.
Les fichiers WAV sont conservés pour permettre une nouvelle analyse sans réenregistrer.

- Fenêtres de Hamming de 20 ms en voisé et 10 ms en non voisé. Autocorrélation,
  Levinson-Durbin d'ordre 10, légère régularisation et élargissement des résonances.
- Hauteur fixe de 125 Hz par défaut, réglable avec --f0. La période entière est
  arrondie à l'échantillon. Le voisement vient des annotations. Le gain est une
  estimation, calibrée sur une brève simulation du filtre.
- Le pas de 5 ms fournit une référence de travail sur PC. À 25 ms les instants
  de mesure sont plus espacés. Une explosion peut tomber entre deux centres.
- Conservation de l'état du treillis, du bruit et de la phase aux jonctions.
  Pas encore de lissage spectral, de modification des durées ou de prosodie.
  Sur une occlusive, ne pas répéter le relâchement pour allonger le son.
- Le passage à 8 kHz et l'excitation par impulsion ou bruit réduisent notamment
  l'information sur les fricatives. Le contrôle par réécoute reste essentiel.

Ce banc expérimental adopte le découpage en diphones de la synthèse concaténative.
La resynthèse utilise le filtre d'e-HobbyT et n'implémente pas MBROLA.
Pour passer au français courant, compléter l'inventaire à partir des phrases du
robot, inclure les enchaînements entre mots et conserver plusieurs candidats pour
les transitions mal rendues.

## Lectures

- [Dutoit et coll., 1996, section 5](https://www.isca-archive.org/icslp_1996/dutoit96_icslp.pdf)
- [Équipe MBROLA, outil de construction de bases](https://github.com/numediart/MBROLATOR)
- [FestVox, segmentation et LPC à excitation résiduelle](https://www.cs.cmu.edu/afs/cs/user/lenzo/html/areas/papers/festvox/festvox_5.html)
- [Praat, annotation TextGrid](https://praat.org/manual/TextGrid.html)

Le code de génération sonore et parler.py reprennent des éléments de Talkie,
copyright 2011 Peter Knight, et du projet e-HobbyT. Licence GPL version 2, voir COPYING.
