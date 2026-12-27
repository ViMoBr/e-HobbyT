# e-HobbyT · Profils EHV1 et deux dalles

Ce guide décrit le chargement de l’identité et les contrôles hérités de R2a. Pour les expressions courtes et le premier démarrage de R3, voir le [guide de pilotage](README.md).

Les côtés sont définis **du point de vue de l’observateur**. La bouche touche le bord droit de la dalle de gauche et le bord gauche de la dalle de droite. Le nez occupe environ 14 mm entre les deux surfaces actives. Les deux pupilles vont dans la même direction.

![Aperçu calculé à partir du profil de repos](exemples/repos.png)

## Vérifier le retour des yeux

Décompresser `duo_visage_r3` à côté de la version précédente. Cette révision change le programme des UNO. Un transfert .ehv seul ne suffit pas. Les commandes suivantes supposent la carte de gauche sur /dev/ttyACM0 et celle de droite sur /dev/ttyUSB0. Elles remplacent le programme de ces cartes. Chaque chargement est conditionné à la réussite de la compilation correspondante.

```sh
cd duo_visage_r3
sh mk.sh gauche && sh load.sh gauche /dev/ttyACM0
sh mk.sh droite && sh load.sh droite /dev/ttyUSB0
python3 charger.py exemples/repos.ehv --bilan --gauche /dev/ttyACM0 --droite /dev/ttyUSB0
```

Dès le démarrage, chaque dalle doit montrer un œil ouvert, un sourcil et une demi-bouche. La dernière commande renvoie le profil de repos et vérifie les compteurs logiciels de chaque carte. Pour isoler une carte, omettre l’autre option et son port.

| Profil | Côté | Colonnes | Pixels écrits pour l’œil | Blancs | Pupille |
|---|---|---:|---:|---:|---:|
| repos | gauche ou droite | 192 | 8 687 | 4 388 | 714 |
| sourire | gauche | 192 | 7 548 | 3 929 | 701 |
| sourire | droite | 192 | 7 548 | 3 499 | 714 |

Les compteurs sont incrémentés après les appels d’écriture du premier tracé complet. Ils restent stables pendant les clignements. Ils ne mesurent ni les fronts électriques ni le contenu de la dalle. Si l’œil manque encore, conserver le texte de la commande et la ligne de tailles de la compilation. Si les compteurs sont conformes malgré un œil absent, vérifier en priorité le transfert de la fenêtre TFT et les couleurs. L’absence de réponse à la demande de bilan après acceptation peut aussi indiquer un ancien programme encore chargé.

La version R2 supprime les trois tableaux de 208 octets et le tampon de 144 pixels. Elle lit directement les couples de bords du profil par le même calcul que pour les sourcils. L’œil est envoyé par la même routine Point que les autres éléments. L’installation déclenche un dessin intégral inconditionnel. Pour chaque animation seule la fermeture précédente est conservée. Le recalcul des bords peut modifier la cadence sur AVR. Une saturation de la SRAM de la version précédente reste une hypothèse.

## Premier essai sur une seule carte

Décompresser `duo_visage_r3/` à côté du précédent essai, au même niveau que les répertoires partagés `avr-gnat/` et `src/`. Depuis ce nouveau répertoire, vérifier le port puis lancer les commandes ci-dessous. Le chargement par avrdude remplace le programme de la carte. Pour revenir à l’essai précédent, recharger son HEX.

```sh
sh mk.sh gauche
sh load.sh gauche /dev/ttyACM0
```

Le profil de repos intégré s’affiche. Pour voir immédiatement l’autre côté **sur cette même carte** sans la recompiler, lancer ensuite

```sh
python3 charger.py exemples/repos.ehv --droite /dev/ttyACM0
```

Puis essayer le second profil. La pupille garde le même diamètre malgré le déplacement vers le haut et la droite.

```sh
python3 charger.py exemples/sourire.ehv --droite /dev/ttyACM0
```

Le profil chargé par USB reste en RAM jusqu’à une réinitialisation. L’ouverture du port peut redémarrer l’UNO. Le chargeur prévoit une attente de 2,5 s, puis attend une confirmation de la carte. Aucune écriture EEPROM.

## Créer un profil

1. Ouvrir `visage.html` dans Firefox, hors ligne. Relire un JSON du générateur 2.2 ou partir des réglages proposés. Les deux exemples incluent le JSON, le fichier des cartes et son aperçu PNG.
2. Laisser **Aperçu UNO** coché pour juger les proportions. Le gris central représente le nez. Le dessin classique, accessible en décochant cette case, conserve le contour du crâne et le repère logique d’origine. Les six champs du contour ne sont pas transmis aux cartes.
3. Régler la référence, les couleurs et les variations. Les avertissements orange indiquent les corrections appliquées aux dalles. Les valeurs des curseurs restent disponibles dans le JSON. Si les coins interne et externe sont inversés, corriger leurs abscisses avant l’export.
4. **Sauver JSON** pour garder les paramètres modifiables. **Exporter les deux côtés** pour produire `visage.ehv`. Le fichier contient les deux profils et inclut les variations, même si « Référence seule » est cochée. Le clignement transitoire de l’aperçu n’est jamais enregistré. Le menu « Clignement UNO » règle la pause entre deux clignements sur carte.
5. Le bouton historique d’export Ada génère les paramètres logiques du modèle. La compilation des cartes emploie le fichier .ehv et génère elle-même `profil.ads`.

Les anciens JSON peuvent contenir des variations très élevées, notamment +66 et +102 pour les lèvres. Si la bouche est écrasée au bas de l’écran, commencer par remettre à zéro les deux variations verticales des lèvres. Les valeurs de départ de cet éditeur les fixent à zéro.

## Montage sur deux cartes

L’exemple suppose que la carte de gauche est sur ACM0 et celle de droite sur USB0. Vérifier cette attribution, qui peut changer après débranchement. Les chemins sous `/dev/serial/by-id/` conviennent aussi si les cartes ont des identifiants distincts.

```sh
sh mk.sh gauche exemples/repos.ehv
sh mk.sh droite exemples/repos.ehv
sh load.sh gauche /dev/ttyACM0
sh load.sh droite /dev/ttyUSB0
```

Les deux exécutables sont séparés, `visage_gauche.hex` et `visage_droite.hex`. Pour démarrer définitivement sur un autre visage, remplacer `exemples/repos.ehv` dans les deux compilations, puis recharger les deux HEX.

Une fois les programmes installés, envoyer à volonté un autre fichier sans recompiler. Le premier appel ci-dessous vérifie simplement le fichier. Le second met à jour les deux écrans successivement.

```sh
python3 charger.py exemples/sourire.ehv
python3 charger.py exemples/sourire.ehv --gauche /dev/ttyACM0 --droite /dev/ttyUSB0
```

Pour garder les ports ouverts et appliquer chaque nouvelle sauvegarde d’un même fichier, ajouter `--suivre`. Le navigateur doit remplacer **ce fichier précis**. Un téléchargement renommé automatiquement en « visage (1).ehv » ne sera pas détecté. Ctrl-C rend les ports à avrdude.

```sh
python3 charger.py "$HOME/Téléchargements/visage.ehv" --gauche /dev/ttyACM0 --droite /dev/ttyUSB0 --suivre
```

Chaque UNO gère sa propre horloge. Les clignements peuvent donc se décaler. Le chargement intégral redessine le fond, les sourcils, les lèvres et les yeux. Il convient à des changements de configuration et de pose. Pendant le clignement, seule la partie balayée par la paupière est réécrite. La démo de balayage automatique du regard a été retirée pour que la pose choisie reste visible.

## Limites du modèle

| Grandeur | Limite appliquée |
|---|---|
| Largeur d’œil | 144 à 208 px, soit 22,5 à 32,5 mm |
| Centre de l’œil sur la dalle de gauche | X de 144 à 194, Y de 128 à 180 |
| Ouverture verticale avant contour | 80 px maximum |
| Regard | ±42 px en X, ±30 px en Y, rayon indépendant |
| Rayon de pupille | 3 px au minimum, 2 px de marge sur le rayon intérieur de l’iris |
| Sourcil | 144 à 224 colonnes, écart entre les deux bords limité à 28 px |
| Demi-bouche visible | 64 à 152 colonnes, écart entre les lèvres limité à 84 px |
| Clignement | 0 à 100 %, retour à la fermeture choisie |

Les limites géométriques garantissent les coordonnées du dessin. Des combinaisons extrêmes peuvent masquer la pupille, aplatir un contour ou donner une expression peu naturelle. Le maximum de chaque bord inférieur est aussi limité par la place restante. Les axes sont calibrés séparément sur l’essai 30 mm. Les courbes du navigateur sont rééchantillonnées sur 33 abscisses par élément. Le trait de bouche et le reflet opaque sont des approximations pour le TFT.

## Implantation

La compilation reprend le montage ILI9488 parallèle 8 bits, l’inversion 21h, le mode portrait 48h, RGB565, Timer 1, la sonde A5 et les options GNAT `-gnat83 -O2`. La liaison USB utilise D0 et D1. Python 3 sous Linux suffit, sans pyserial.

Le fichier EHV1 fait 476 octets. Il contient les quatre octets ASCII EHV1 puis, pour chaque côté dans l’ordre gauche et droite, 234 octets et deux octets de contrôle. Les offsets ci-dessous sont locaux au côté.

| Octets | Contenu |
|---|---|
| 0 à 4 | version 1, côté 0 ou 1, origine X avant miroir, largeur, origine Y |
| 5 à 8 | rayons extérieur et intérieur de l’iris, pupille, reflet |
| 9 à 12 | déplacement X + 42, déplacement Y + 30, fermeture, pause en secondes |
| 13 à 15 | origine et largeur du sourcil, largeur de demi-bouche |
| 16 à 35 | 10 couleurs RGB565, octet fort d’abord, ordre de Teinte dans oeil.ads |
| 36 à 101 | paupières, 33 paires haut et bas relatives à l’origine Y |
| 102 à 167 | sourcil, 33 paires en coordonnées verticales écran |
| 168 à 233 | lèvres, 33 paires relatives à Y = 256 |

Les sommes s et t partent de zéro. Pour chaque octet b, calculer s = (s + b) mod 251, puis t = (t + s) mod 251. Transmettre s puis t. À 38 400 bit/s, 8N1, l’hôte envoie « ? », attend « V », puis envoie A5h suivi des 234 octets et des deux sommes. La carte attend au plus 800 ms pour la trame. Après installation elle renvoie « G » ou « D ». En cas de rejet elle renvoie 15h. Une trame incorrecte ne remplace pas le profil actif. Chaque côté est traité séparément. Si le second port échoue, le premier peut déjà afficher le nouveau profil.

La commande optionnelle `!` après acquittement renvoie dix octets. Les deux premiers valent 45h puis 00h (gauche) ou 01h (droite). Suivent quatre entiers non signés de 16 bits, poids fort en premier, dans l’ordre colonnes, pixels, blancs, pupille.

Les deux profils actif et candidat occupent ensemble 468 octets. La palette ajoute 20 octets, soit 488 octets pour ces seuls objets. Les compteurs, les variables scalaires, la pile, le runtime et les éventuelles copies du compilateur s’y ajoutent. La somme data + bss affichée par avr-size exclut notamment les variables locales sur la pile. Le fichier de liaison se trouve dans `build/<côté>/visage.map`.

## Vérifications

- `python3 -B tests/verifier.py` contrôle les exemples, les trames corrompues et tronquées, les limites, le tracé différentiel simulé et la transmission du bilan par deux pseudo-terminaux.
- `node tests/raster.cjs` compare une simulation de l’algorithme de la R2 au rendu HTML pour 820 poses couvrant les deux profils et les deux côtés. Aucun paquet supplémentaire n’est requis.
- `sh tests/natif.sh` compile et exécute les essais du noyau Ada en mode 83 si GNAT natif est installé, sans accès aux registres AVR.

Les tests Python et JavaScript ont été exécutés. La R2a a été compilée et essayée sur les deux cartes avec les profils repos et sourire. Les tailles mémoire et la cadence ne sont pas mesurées ici.
