# e-HobbyT · Pilotage des expressions R4

**Version expérimentale.** La [R2a validée sur les deux cartes](https://github.com/ViMoBr/e-HobbyT/tree/49db38c90443319d346c01797f5fea38f9ed5a75/src/head/visage/duo) reste accessible indépendamment. Les profils EHV1, la commande de chargement, l’inversion des couleurs et le diagnostic du tracé initial sont conservés.

![Six expressions simulées avec le profil de repos](exemples/expressions.png)

La carte garde la géométrie et les couleurs du profil. Le PC ou l’Orange Pi envoie jusqu’à onze valeurs par côté. Le programme écrit les zones modifiées de chaque colonne et efface les anciennes positions avec la couleur de peau. La pupille garde son rayon pendant les mouvements verticaux, sauf commande explicite.

## Essai immédiat dans le navigateur

Ouvrir [visage.html](visage.html) puis **Pose en direct**. Choisir **oh !**, puis **étonnement indigné**. Passer de 100 % à 0 % avec **Arrondi des lèvres** pour retrouver la forme du profil. **Retour au repos** désactive toute la pose.

À 100 %, deux cercles concentriques forment les lèvres et l’ouverture sombre. Le rayon extérieur de 84 pixels laisse 39 colonnes sur chaque dalle après les 45 pixels masqués par le demi-nez. Le diamètre est d’environ 26,2 mm. Le centre remonte de 12 pixels pour ménager le bord inférieur. Pour ouvrir davantage, monter la lèvre supérieure (valeur négative) et descendre l’inférieure (valeur positive). Le rayon intérieur varie de 39 à 73 pixels. En dessous de 46, l’ouverture est cachée par le nez.

Avec **Joie**, chaque commissure remonte de 20 pixels et s’écarte de 10 pixels du centre sur le profil de repos. Avec **Coin**, seule la commissure souriante s’écarte. La largeur visible est plafonnée à 152 colonnes par dalle.

**Sauver la pose** produit le JSON pour `piloter.py --pose`. Le JSON de paramètres et l’export EHV1 concernent le profil de base. Le dessin classique, la courbure Δ du profil et les fichiers EHV1 ne portent pas les mouvements R4.

## 1. Installer dans un répertoire d’essai séparé

Copier ce dossier `duo` sous le nom `duo_visage_r4` à côté des répertoires partagés `avr-gnat/` et `src/` de l’installation Ada Arduino. La chaîne AVR et les paquetages matériels restent externes au dépôt. Conserver l’essai R2a pour pouvoir le recharger.

Les commandes supposent la gauche de l’observateur sur ACM0 et la droite sur USB0. Vérifier les ports avant toute écriture. Les scripts compilent en mode Ada 83 avec `-O2`. Le chargement remplace le programme des UNO. Un transfert de profil seul ne met pas à jour le programme.

```sh
cd duo_visage_r4
sh mk.sh gauche && sh load.sh gauche /dev/ttyACM0
sh mk.sh droite && sh load.sh droite /dev/ttyUSB0
python3 charger.py exemples/repos.ehv --bilan --gauche /dev/ttyACM0 --droite /dev/ttyUSB0
python3 piloter.py --demo --gauche /dev/ttyACM0 --droite /dev/ttyUSB0
```

La démonstration vérifie les quatre directions, la dilatation isolée, les clignements et les expressions. Les deux pupilles doivent aller dans le même sens. Pour une seule carte, omettre l’autre port. En fin de démonstration, le visage reprend sa pose de profil et son clignement autonome.

## 2. Régler et conserver une expression

```sh
python3 piloter.py --gauche /dev/ttyACM0 --droite /dev/ttyUSB0 --profil exemples/repos.ehv
```

Le panneau utilise Tkinter (`python3-tk` sous Ubuntu). Les modes sans fenêtre utilisent uniquement Python 3 sous Linux. Cliquer sur une expression, modifier les curseurs puis enregistrer la pose en JSON. Le temps affiché couvre le dialogue et les acquittements des deux cartes. Une seule pose est en vol. L’interface reprend la dernière position des curseurs après chaque acquittement.

```sh
python3 piloter.py --gauche /dev/ttyACM0 --droite /dev/ttyUSB0 --preset indignation --secondes 5
python3 piloter.py --gauche /dev/ttyACM0 --droite /dev/ttyUSB0 --preset joie --secondes 5
python3 piloter.py --gauche /dev/ttyACM0 --droite /dev/ttyUSB0 --pose essai.json --secondes 5
```

Une pose JSON R3 ou R4 peut contenir uniquement les champs utiles. Les autres valent zéro. L’exemple ci-dessous regarde vers la droite en relevant les sourcils.

```json
{"x": 20, "y": -3, "sourcil": -8, "sourire": 8}
```

Les clés `gauche` et `droite` remplacent les valeurs communes du côté indiqué, vu de face. L’exemple suivant associe un clin d’œil et un sourire en coin.

```json
{"sourire": 4, "gauche": {"fermeture": 100}, "droite": {"sourire": 24}}
```

Pour garder les mêmes yeux bleus ou verts tout au long des essais, choisir une seule identité au démarrage. L’ouverture USB peut redémarrer les cartes. L’option `--profil` recharge le même fichier après cette ouverture. Fermer tout autre programme utilisant les ports.

## 3. Programmer une séquence

```python
import time
from piloter import connexion, pose, transition

with connexion('/dev/ttyACM0', '/dev/ttyUSB0', 'exemples/repos.ehv') as duo:
    origine = pose()
    cible = pose(x=25, sourcil=-6, sourire=12)
    duo.jouer(origine)
    transition(duo, origine, cible, 0.4)
    duo.jouer(cible, b'B')
    time.sleep(1)
```

| Champ dans l’ordre de transmission | Plage | Sens |
|---|---:|---|
| x | −42 à 42 | Regard vers la droite si positif |
| y | −30 à 30 | Regard vers le bas si positif |
| rayon | −12 à 12 | Variation du rayon initial, limitée par l’iris |
| fermeture | 0 à 100 | Pourcentage absolu de fermeture |
| inclinaison | −16 à 16 | Déplacement vertical du coin externe, inverse au coin interne |
| sourcil | −24 à 24 | Translation verticale, vers le bas si positive |
| pente | −18 à 18 | Abaisse le côté tempe si positive |
| haut | −24 à 24 | Déplacement vertical de la lèvre supérieure au centre |
| bas | −24 à 24 | Déplacement vertical de la lèvre inférieure au centre |
| sourire | −28 à 28 | Relève et écarte la commissure si positif |
| arrondi | 0 à 100 | Pourcentage de transformation vers le O |

Sauf la fermeture et l’arrondi, les unités sont des pixels. X et Y sont mesurés depuis le centre et la hauteur nominale de l’œil. Les autres déplacements sont relatifs au profil. La pose neutre fixe le regard au centre, paupières ouvertes. La commande de retour autonome rétablit aussi la direction et la fermeture du profil.

## 4. Liaison série et limites

Chaque port reste ouvert à 38 400 bit/s, 8N1. La requête `v` retourne le caractère `4` et le numéro binaire du côté, 0 à gauche ou 1 à droite. Les commandes historiques `?` et `!` sont décrites dans le [guide EHV1](LISEZ-MOI.md).

Le pilote R4 accepte les cartes R3 pour les poses sans arrondi. Une R3 garde sa largeur de sourire fixe. Pour reproduire l’aperçu complet, mettre à jour le pilote et les deux cartes. L’ancien pilote R3 ne reconnaît pas la réponse de version R4.

1. Le pilote écrit `@` (arrondi nul) ou `&` (pose étendue) à chaque carte et attend `R` suivi du côté sur chaque port.
2. Chaque carte reçoit dix octets de pose, éventuellement un onzième pour l’arrondi, puis les deux sommes EHV1. Les champs signés sont décalés de 128. La fermeture et l’arrondi sont transmis directement.
3. Après validation, la carte répond `P`. Le pilote attend tous les accords avant de diffuser le signal de départ. Le délai limite de préparation, signal de départ compris, est de 800 ms par carte.
4. `G` applique la pose, `B` applique puis cligne et `Z` rend la main au mode autonome. Chaque carte répond 06h après exécution ou 15h en cas de rejet. Une pose identique déjà affichée ne génère pas de nouvel envoi, sauf pour un clignement ou le retour autonome.

Les deux écritures USB sont successives. Le délai réel entre dalles et la cadence restent à mesurer. Une coupure après le premier signal de départ peut laisser les deux côtés dans des états différents. Après déconnexion brutale, la dernière pose peut rester fixe. Relancer le pilote ou réinitialiser les cartes. Une fermeture normale du panneau rend la main au clignement autonome. L’articulation audio et la synchronisation électrique ne font pas partie de cette version.

## Contrôles

```sh
python3 -B tests/verifier.py
python3 -B tests/pilotage.py
node tests/raster.cjs
node tests/transitions.cjs
sh tests/natif.sh
```

Les tests Python et JavaScript couvrent les trames, deux ports simulés, le refus d’une préparation, le retour autonome et les transitions graphiques simulées. Le dernier script utilise GNAT natif pour contrôler le noyau Ada. La compilation AVR, la SRAM et la fluidité de R4 restent à vérifier sur la cible.
