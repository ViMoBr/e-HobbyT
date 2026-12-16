# AXIAL60 — actionneur expérimental e-HobbyT

**V0 · 16 décembre 2026 · étude paramétrique et bancs élémentaires.**

Actionneur à flux axial, stator sans fer, deux rotors coaxiaux portant les aimants, et deux réducteurs cycloïdaux en parallèle (un par joue). Objectif : limiter les pièces industrielles complexes et permettre un développement progressif avec une Makera Z1, une Bambu Lab H2D et une Artillery Sidewinder X1.

**Ce dépôt V0 ne contient pas de plan validé pour fabriquer et faire tourner l'ensemble à 7 500 tr/min.** Il contient des gabarits, des enveloppes et des pièces d'étude géométrique. Les liaisons mécaniques, la rétention des aimants, la tenue des roulements, le carter de confinement et le refroidissement doivent être dimensionnés et testés avant un essai à puissance/vitesse élevée.

## Ouvrir sous Ubuntu

Depuis la racine du dépôt :

```sh
openscad src/actuators/axial60/assembly.scad
cd src/actuators/axial60
make check
make stl
```

OpenSCAD 2021.01, GNU Make et Python 3 (bibliothèque standard). Dans OpenSCAD : F5 pour l'aperçu ; `piece="assembly"`, `explode=0` pour l'encombrement nominal ; `show_gears=false` pour le moteur seul ; `input_angle` en degrés pour suivre l'orbite. Sélectionner une pièce dans le personnalisateur ou en ligne de commande. Les deux disques cycloïdaux sont déphasés en position excentrique de 180° ; les angles de sortie doivent encore être calés sur une liaison commune.

```sh
openscad --hardwarnings -D 'piece="rotor"' -D 'vented=false' -o rotor_ref.stl assembly.scad
openscad --hardwarnings -D 'piece="cycloid"' -o cycloid.stl assembly.scad
```

Le premier STL représente la culasse pleine (témoin). Pour la comparaison, `vented=true` génère les sept fenêtres oblongues centrales. `show_impeller=true` montre des aubes optionnelles sur les faces externes : uniquement une esquisse aérodynamique, sans fixation ni qualification mécanique. Le modèle `impeller` est un motif d'aubes disjointes, pas un composant autonome. Aucun fichier G-code n'est fourni.

| Fichier | Contenu |
|---|---|
| `parameters.scad` | Cotes et contraintes élémentaires, unités mm/degrés |
| `motor.scad` | Culasse pleine/allégée, aimants, retenue schématique, bobinage, supports aluminium, gabarit d'enroulement et motif de ventilation |
| `cycloid.scad` | Profil mathématique, disque, couronne porte-axes, rouleaux et plateau lent |
| `assembly.scad` | Assemblage et sélection des pièces, vues éclatées |
| `check.py` | Contrôle indépendant de l'enveloppe cycloïdale sur 73 positions, ligaments, estimations électromagnétiques |
| `Makefile` | Exports des pièces d'étude en STL ASCII et contrôles |
| `DESIGN.md` | Note de conception, fabrication, critères d'essai et décisions ouvertes |
| `BOM.csv` | Approvisionnement indicatif — ni nomenclature définitive ni commande |

Le répertoire ne modifie pas les paramètres du squelette. L'interface de fixation future sur la trame commune e-HobbyT (pas 20 mm) sera rapportée après validation du banc. Le fichier `DESIGN.md` à la racine du dépôt fixe actuellement l'échelle de travail à environ 1,43 m, avec des segments de 350 mm.

## État des vérifications

- Compilation CSG et génération de 10 STL individuels avec OpenSCAD 2021.01 ; contrôle de fermeture des arêtes.
- Contrôle géométrique indépendant du profil par distance minimale des rouleaux à l'enveloppe du disque ; aucune interférence rouleau/profil détectée sur les positions échantillonnées (les autres collisions de l’assemblage ne sont pas testées).
- Aucune validation FEA, thermique, mécanique, aérodynamique, endurance ou essai physique. Prévisualisation graphique de l'assemblage à examiner localement (environnement de contrôle sans serveur X).
- Les modèles de roulements, de retenue, de moyeux et de plateaux sont des enveloppes ; aucun STL n'autorise à faire tourner les pièces imprimées à pleine vitesse.
