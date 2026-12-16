# AXIAL60 — actionneur expérimental e-HobbyT

**V1 · 16 décembre 2026 · étude paramétrique et bancs élémentaires.**

Actionneur à flux axial, stator sans fer, deux rotors coaxiaux portant les aimants, et deux réducteurs cycloïdaux en parallèle (un par joue). Objectif : limiter les pièces industrielles complexes et permettre un développement progressif avec une Makera Z1, une Bambu Lab H2D et une Artillery Sidewinder X1.

**Ce dépôt V1 ne contient pas de plan validé pour fabriquer et faire tourner l'ensemble à 7 500 tr/min.** Il contient des gabarits, des enveloppes et des pièces d'étude géométrique. Les liaisons mécaniques, la rétention des aimants, la tenue des roulements, le carter de confinement et le refroidissement doivent être dimensionnés et testés avant un essai à puissance/vitesse élevée.

## Ouvrir sous Ubuntu

Depuis la racine du dépôt :

```sh
openscad src/actuators/axial60/assembly.scad
cd src/actuators/axial60
make check
make stl
```

OpenSCAD 2021.01, GNU Make et Python 3 (bibliothèque standard). Dans OpenSCAD : F5 pour l'aperçu ; `piece="assembly"`, `explode=0` et `gear_explode=0` pour l'encombrement nominal ; `show_gears=false` pour le moteur seul ; `input_angle` en degrés pour suivre l'orbite. Sélectionner une pièce dans le personnalisateur ou en ligne de commande. Les deux disques cycloïdaux sont déphasés en position excentrique de 180° ; les angles de sortie doivent encore être calés sur une liaison commune.

### V1 — changements demandés après examen de la V0

- Mécanisme cycloïdal classique explicité : onze piliers gris solidaires du châssis, entretoises Ø6 immobilisées par axes Ø3, avec rouleaux optionnels, disque excentré bleu, cinq rouleaux dorés dans ses trous sur le plateau de sortie orange. Deux plaques fixes portent les piliers. `piece="gearbox"`, `gear_explode=0`, `show_fixed_cover=false`, `show_output_plate=false` pour suivre l'engrènement ; `gear_explode=5` pour séparer les éléments. `ring_rollers=false` (défaut) utilise des entretoises Ø6 fixes sur axes Ø3 ; `ring_rollers=true` les remplace par des manchons/rouleaux tournants Ø6 pour comparer le rendement. La sortie reste concentrique.
- Stator : support aluminium annulaire monobloc Ø72 de base, quatre oreilles de fixation sur Ø66,6 (enveloppe oreilles Ø75,6), douze découpes recevant les têtes de bobines. L'aluminium reste hors du balayage Ø60. `support_slit=true` ouvre une fente de 1 mm entre deux bobines pour une comparaison des pertes par courants de Foucault.
- Carcasses isolantes permanentes en deux parties : `piece="bobbin_base"` et `piece="bobbin_flange"` ; `piece="bobbin"` montre un bobinage complet et `piece="stator"` le stator assemblé. Les languettes extérieures chevauchent la couronne ; les deux encoches guident les fils. Cuivre sur 5 mm + flasques 2 × 0,5 mm = stator de 6 mm et séparation entre faces des aimants de 7 mm. Le calcul du couple garde provisoirement les hypothèses V0, à confirmer avec cette nouvelle géométrie.

```sh
openscad --hardwarnings -D 'piece="rotor"' -D 'vented=false' -o rotor_ref.stl assembly.scad
openscad --hardwarnings -D 'piece="cycloid"' -o cycloid.stl assembly.scad
```

Le premier STL représente la culasse pleine (témoin). Pour la comparaison, `vented=true` génère les sept fenêtres oblongues centrales. `show_impeller=true` montre des aubes optionnelles sur les faces externes : uniquement une esquisse aérodynamique, sans fixation ni qualification mécanique. Le modèle `impeller` est un motif d'aubes disjointes, pas un composant autonome. Aucun fichier G-code n'est fourni.

| Fichier | Contenu |
|---|---|
| `parameters.scad` | Cotes et contraintes élémentaires, unités mm/degrés |
| `motor.scad` | Culasse pleine/allégée, aimants, retenue schématique, bobinage, couronne aluminium à quatre attaches, carcasses permanentes et motif de ventilation |
| `cycloid.scad` | Profil mathématique, disque, deux couronnes fixes porte-piliers, rouleaux et plateau lent solidaire des axes de sortie |
| `assembly.scad` | Assemblage et sélection des pièces, vues éclatées |
| `check.py` | Contrôle indépendant de l'enveloppe cycloïdale sur 73 positions, ligaments, estimations électromagnétiques |
| `Makefile` | Exports des pièces d'étude en STL ASCII et contrôles |
| `DESIGN.md` | Note de conception, fabrication, critères d'essai et décisions ouvertes |
| `BOM.csv` | Approvisionnement indicatif — ni nomenclature définitive ni commande |

Le répertoire ne modifie pas les paramètres du squelette. L'interface de fixation future sur la trame commune e-HobbyT (pas 20 mm) sera rapportée après validation du banc. Le fichier `DESIGN.md` à la racine du dépôt fixe actuellement l'échelle de travail à environ 1,43 m, avec des segments de 350 mm.

## État des vérifications

- Compilation CSG et génération de 11 STL individuels avec OpenSCAD 2021.01 ; contrôle de fermeture des arêtes.
- Contrôle géométrique indépendant du profil et de la présence des rouleaux de sortie dans leurs trous orbitants ; aucune interférence rouleau/profil détectée sur les positions échantillonnées (les autres collisions de l’assemblage ne sont pas testées).
- Aucune validation FEA, thermique, mécanique, aérodynamique, endurance ou essai physique. Prévisualisation graphique de l'assemblage à examiner localement (environnement de contrôle sans serveur X).
- Les modèles de roulements, de retenue, de moyeux et de plateaux sont des enveloppes ; aucun STL n'autorise à faire tourner les pièces imprimées à pleine vitesse.
