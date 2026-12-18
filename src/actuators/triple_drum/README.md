# Triple tambour e-HobbyT — V0

Prototype **géométrique** monobloc du réducteur à câble et du palan différentiel du genou. Le moteur, le guide/renvoi du câble, la mise en tension, les terminaisons des tendons et le châssis ne sont pas modélisés dans cette version.

## Ouverture et impression

Depuis la racine du dépôt :

```sh
openscad src/actuators/triple_drum/triple_drum.scad
openscad --hardwarnings --export-format binstl -o triple_drum_v0.stl src/actuators/triple_drum/triple_drum.scad
```

La pièce est monobloc ; son axe est Z, grande poulie vers le plateau. Exporter le mode `piece="drum"`. Pour régler d'abord le jeu du roulement sur l'imprimante (optionnel), modifier `bearing_seat_clearance` et exporter :

```sh
openscad --hardwarnings -D 'piece="fit_coupon"' -o fit_coupon.stl src/actuators/triple_drum/triple_drum.scad
```

Pour un essai d'agencement : PETG, couches de 0,20 mm, 4 périmètres, 5 couches pleines inférieures et supérieures, remplissage 20–25 % (valeurs initiales non qualifiées). Axe vertical, Ø 100 en bas. La petite entrée du logement inférieur comporte un chanfrein ; les flasques ont des transitions à 45°. Vérifier dans le trancheur le plafond annulaire du logement inférieur (épaulement d'environ 2,1 mm de largeur radiale) ; utiliser un support local si nécessaire. Eviter les supports dans les gorges. Pas d'essai à pleine charge avec ce prototype.

## Paramètres initiaux

| Caractéristique | Valeur |
|---|---:|
| Diamètres primitifs (centre du câble) | 100 / 70 / 50 mm |
| Gorges circulaires (entraînement) | 5, pas 2,0 mm |
| Câble entraînement | 1,5 mm |
| Gorges hélicoïdales (palan) | 5 tours complets chacune, pas 2,5 mm |
| Sens d'hélice par défaut | opposés, modifiables individuellement |
| Câble palan | 2,0 mm |
| Diamètre extérieur maximal, flasques compris | 102,4 mm |
| Largeur étage de transmission | 15,2 mm |
| Largeur de chaque étage de palan | 19,7 mm |
| Longueur axiale totale | 54,6 mm |
| Roulements | 2 × 608ZZ (8 × 22 × 7 mm) |
| Sièges de roulements | Ø 22,15 × 7,10 mm, aux deux bouts |
| Axe traversant fixe | Ø 8 mm |
| Passage interne dégagé | Ø 14 mm |

Les gorges sont ouvertes, arrondies et calculées de manière que leur fond se trouve à `R - d_câble/2`. Le jeu radial de 0,10 mm est géométrique ; le rayon effectif dépend de la compression et du diamètre réels du câble. Les diamètres de 100/70/50 mm ne sont donc pas les diamètres de fond. Les collerettes sont légèrement saillantes. Les gorges du Ø 100 sont indépendantes (circulaires, non hélicoïdales) ; la poulie motrice et son renvoi font l'objet de l'étape suivante.

## Montage d'essai

Les deux bagues extérieures tournent avec le tambour. Les épaulements dégagent les bagues intérieures, immobilisées sur l'axe fixe. Le jeu diamétral initial de 0,15 mm est à ajuster aux mesures de l'impression, sans forcer le roulement ni le coincer axialement. Un épaulement axial et une rétention extérieure adaptés seront à prévoir après validation de la disposition. Les roulements fournis graissés conviennent aux premiers essais.

La pièce ne comporte volontairement pas de points d'ancrage définitifs des câbles ni de poches supplémentaires d'allègement : l'orientation des départs et la géométrie de l'entraînement/tension restent ouvertes. Les paramètres `large_hand`, `small_hand`, `large_phase`, `small_phase` permettent de changer les hélices. Les sens doivent être vérifiés selon le routage réel du câble.

**Sécurité et limites :** aucune validation de résistance, de tenue des logements sous charge, de fatigue, de glissement, de rendement ni de réversibilité dynamique. Utiliser uniquement pour contrôler l'encombrement et l'enroulement à la main ou à faible vitesse/charge sur banc protégé. Le calcul du genou à 1 000 N ne constitue pas une qualification du tambour imprimé.

## Vérifications numériques V0

OpenSCAD 2021.01, rendu CGAL sans avertissement. STL binaire : 71 460 triangles, 35 730 sommets distincts, un seul composant connexe ; chaque arête est incidente à deux triangles d'orientations opposées, sans triangle dégénéré par sommets répétés. Enveloppe mesurée : 102,4 × 102,4 × 54,6 mm. Les deux épaules de sièges de rayon 11,075 mm sont à Z = 7,1 et 47,5 mm. Le coupon de siège a également été exporté et contrôlé (un seul composant connexe).
