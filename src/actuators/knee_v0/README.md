# e-HobbyT — genou à palans antagonistes V0

Etude géométrique démontable pour le premier essai manuel du triple tambour. Le fémur et le tibia complets, le moteur, les renvois et les poulies mobiles restent à concevoir. **Ne pas utiliser ce prototype pour un essai à 1 000 N ni pour porter le robot.**

## Principe du câble

Le segment court en U relie les **axes** des deux poulies mobiles basses et s'appuie dans une gorge de rayon primitif 45 mm sur la poulie solidaire du tibia. Il DOIT être immobilisé à son milieu par rapport à cette poulie. Les boucles du palan différentiel passent, elles, autour des deux poulies mobiles ; elles ne s'attachent pas au moyeu du genou. Le modèle d'assemblage montre seulement leurs enveloppes, et non le routage des boucles.

La poche d'ancrage est placée à -150° dans le repère local lorsque le genou est tendu. Elle se trouve en bas à 60° de flexion et à -30° à 120°. Ainsi elle reste dans la partie en contact du U (marge angulaire de 30° aux tangences, avant prise en compte de la largeur de la poche). Le déplacement nominal de chaque poulie mobile sur 120° est de 94,25 mm dans des sens opposés.

La poche, ouverte sur la périphérie, offre 30 mm dans la direction tangentielle et 14 mm axialement. Un axe lisse acier Ø8 mm la traverse, avec possibilité d'une douille lisse extérieure Ø12 mm ; les deux joues de la poulie reprennent l'effort. Il faut un verrouillage effectif du milieu du câble (par exemple une bride métallique large et arrondie associée à un enroulement sur la douille). La simple boucle dessinée est indicative, **elle ne verrouille pas le câble**. Eviter les arêtes, le filetage sur les fibres et les nœuds serrés ; pour la version définitive comparer la bride à deux terminaisons épissées indépendantes sur le même ancrage, si le câble s'y prête. La méthode et la résistance des terminaisons doivent être testées séparément.

## Géométrie

| Donnée | V0 |
|---|---:|
| Rayon primitif de la poulie tibiale | 45 mm |
| Câble court | Ø2 mm |
| Ø extérieur de la poulie | 92,4 mm |
| Largeur de la poulie | 36 mm |
| Roulements | 4 × 608ZZ (deux par côté) |
| Sièges | Ø22,15 × 14,2 mm |
| Axe du genou | acier Ø8 mm, immobilisé dans la fourche |
| Vide entre joues de fourche | 52 mm |
| Largeur hors tout de la fourche | 68 mm |
| Epaisseur d'une joue / patte tibiale | 8 / 6 mm |
| Montage modulaire | 2 rangées de trous Ø5,3 sur grille 20 × 20 mm |
| Flexion étudiée | 0 à 120°, sans butées mécaniques V0 |

Deux pattes tibiales sont fixées aux faces du moyeu par quatre vis M5 traversantes (2 rangées × 2). Elles laissent le canal central libre pour le câble. Elles ne préjugent pas de la structure finale du mollet. Les deux joues identiques de la fourche sont fixées à une entretoise provisoire, ou directement aux futurs longerons. Dans le repère local d'impression : X postérieur, Y supérieur, axe Z. Le repère du projet s'obtient par permutation (X,Y,Z)_projet = (Z,X,Y)_local.

## Impressions V0

| Fichier | Quantité | Orientation fournie |
|---|---:|---|
| knee_pulley.stl | 1 | Axe vertical |
| fork_cheek.stl | 2 | Face plane sur le plateau |
| tibia_link.stl | 2 | Face plane sur le plateau |
| fork_bridge.stl | 1 | Axe des trous vertical |

Pour le PETG, commencer comme pour le triple tambour (0,20 mm, 4 périmètres, 20–25 % de remplissage). Vérifier le surplomb du plafond du siège inférieur, ainsi que la poche d'ancrage centrale : support local si nécessaire. Débavurer et arrondir les contacts du câble ; ne pas mettre les supports dans la gorge. Le coupon de siège déjà imprimé valide uniquement le diamètre sur cette imprimante, pas la tenue mécanique.

Matériel indicatif : 4 roulements 608ZZ, axe lisse Ø8 (prévoir ~80 mm utiles plus retenue selon assemblage), axe d'ancrage lisse Ø8 (~38–42 mm plus retenue), douille Ø12/8 de longueur adaptée, quatre boulons M5 traversants pour les pattes tibiales, quatre M5 traversants pour l'entretoise (longueur à ajuster aux écrous/rondelles), entretoises métalliques appuyant uniquement sur les bagues intérieures. L'écart entre épaules des deux paires est de 7,6 mm ; les bagues intérieures peuvent être séparées par une entretoise de cette cote **à mesurer** en montage réel. Entre chaque paire et la face interne de la joue : environ 8,2 mm. Régler la retenue axiale sans précharger ou coincer les roulements ; vérifier libre rotation après serrage. Quatre roulements n'impliquent pas une répartition égale de la charge.

## OpenSCAD

Depuis la racine du dépôt :

```sh
openscad src/actuators/knee_v0/knee.scad
# Aperçu F5 : assembly, flex_deg = 0 ou 60 ou 120.
for p in knee_pulley fork_cheek tibia_link fork_bridge; do
    openscad --hardwarnings --export-format binstl -D "piece=\"$p\"" -o "$p.stl" src/actuators/knee_v0/knee.scad
done
```

La référence verte en aperçu représente le câble court ; elle ne décrit pas une terminaison qualifiée. Les roulements, axes, poulies mobiles et câble ne sont pas inclus dans les STL imprimables.

## Contrôles et limites

Rendu des quatre STL avec OpenSCAD 2021.01, tous monoblocs et fermés : arêtes en paires opposées, sans triangles dégénérés par sommets répétés. Respectivement 15 430, 5 612, 6 004 et 2 332 triangles. Vérification des deux sièges à Z=14,2 et 21,8 mm dans le STL de la poulie. Assemblage CSG généré aux angles de 0°, 60° et 120°. Les pattes tibiales sont à 2 mm des joues, axialement ; le rayon extérieur de la poulie est inférieur au départ de la traverse. Aucune validation complète de collision des boucles de palan, ni résistance mécanique, fatigue, ancrage, durabilité, frottement ou charge de l'axe Ø8. Prévoir des butées et un codeur lors de l'intégration. Essayer à la main avec de faibles efforts ; vérifier la tenue du câble et du montage avant tout motorisation.
