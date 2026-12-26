# e-HobbyT

**Endosquelette humanoïde expérimental à fabriquer sur une imprimante 3D de bureau.**

Peut-on changer le moteur d’un genou, ajouter un capteur ou déplacer un tendon sans réimprimer la cuisse ? Cette question guide le projet. Le premier objectif est une jambe passive que l’on peut manipuler et instrumenter sur établi.

[Note de conception](DESIGN.md) · [Premier essai PLA et TPU](doc/E01.md) · [Journal des essais](doc/essais.md) · [Visage paramétrique](src/head/visage/)

## État initial · 0.1.0

| Ouvrir dans OpenSCAD | Ce que l’on peut faire |
|---|---|
| `src/assemblies/leg.scad` | Examiner les entraxes, les surfaces de fixation et les réserves articulaires. Les trois axes orange sont des repères. |
| `tests/E01.scad` | Voir une lame souple prise entre deux paires de mors. La visserie est omise. |
| `src/parameters.scad` | Régler les cotes communes et l’angle de flexion en degrés. |

La jambe est une étude d’encombrement. Seules les pièces de l’éprouvette E01 sont proposées pour un premier tirage. Aucun essai physique n’a encore été consigné.

## Démarrage sous Ubuntu

Depuis la racine du dépôt, avec OpenSCAD 2021.01, GNU Make et Python 3 sans dépendances supplémentaires, exécuter les commandes suivantes.

```sh
make check
openscad tests/E01.scad
openscad src/assemblies/leg.scad
```

Dans OpenSCAD, utiliser F5 pour l’aperçu et F6 pour le rendu. Pour observer la jambe tendue, régler `flexion` à 0 dans les paramètres puis relancer l’aperçu.

- `make` produit les deux STL dans `build/`.
- `make check` vérifie aussi la génération des deux assemblages CSG et contrôle les STL ASCII de référence (dimensions, arêtes, caractéristique d’Euler). Les cotes attendues dans `tools/check.py` sont volontairement fixes. Pour une variante dimensionnelle, utiliser `make` seul.
- `make clean` efface le répertoire de génération.

## Organisation

Les primitives sont dans `src/common/`, les os dans `src/bones/`, les articulations dans `src/joints/` et les montages dans `src/assemblies/`. Les supports de motorisation et de mesure ont leurs propres répertoires. Les essais associent un modèle dans `tests/` à une fiche dans `doc/`.

## Échanges par Git

Conserver les sources, les cotes d’essai et les observations dans Git. Pour transmettre un état déjà commité, lancer depuis la racine du dépôt la commande suivante.

```sh
git archive --format=zip --prefix=e-HobbyT/ -o ../e-HobbyT.zip HEAD
git rev-parse --short HEAD
```

Joindre l’identifiant affiché à l’archive. Sur un arbre de travail propre, examiner une proposition de modification avec `git apply --stat changement.patch`, puis `git apply --check changement.patch`. Pour l’appliquer, utiliser `git apply changement.patch`, examiner `git diff` et relancer `make check` avant le commit.

## Licence

Le choix de la licence reste ouvert pour les sources, les modèles mécaniques et la documentation.
