# Implantation réglable cuisse–genou V0

Étude d'assemblage OpenSCAD, et non jeu de pièces à imprimer. Elle réutilise
les géométries existantes `triple_drum`, `knee_v0` et `pulley_v0` sans les
modifier. Les axes et roulements 608ZZ sont représentés, ainsi que des
enveloppes provisoires pour les deux longerons, les traverses et les
tensionneurs supérieurs à vis.

## Utilisation

Depuis la racine du dépôt :

    openscad src/actuators/femur_v0/femur.scad

F5 pour la prévisualisation. Les paramètres sont groupés en tête de fichier
et accessibles également dans le Customizer d'OpenSCAD. Ne pas exporter
l'assemblage entier en STL. Les pièces originales gardent leurs propres
fichiers d'impression.

Repère : origine au centre du genou ; X positif vers l'arrière, Y positif
vers le haut, Z transversal (axe nominal du genou et du tambour).
Positions en mm et rotations OpenSCAD en degrés [X,Y,Z].

| Paramètre | Fonction |
|---|---|
| flex_deg | Angle du genou, 0 à 120° |
| animate | Avec Vue > Animer, fait varier l'angle de 0 à 120° |
| drum_center, drum_rot | Position et orientation du triple tambour |
| drum_spin_neutral | Indexation du tambour à l'angle neutre |
| lower_ext_pos, lower_flex_pos | Positions neutres des deux poulies mobiles |
| lower_ext_rot, lower_flex_rot | Orientations des deux poulies mobiles |
| upper_ext_pos, upper_flex_pos | Positions des renvois hauts |
| upper_ext_rot, upper_flex_rot | Orientations indépendantes des renvois hauts |
| tension_ext, tension_flex | Déplacement vertical de chaque renvoi |
| tension_common | Déplacement vertical commun des deux renvois |
| rail_clear, rail_width, rail_t, rail_length, rail_x, rail_start_y | Géométrie des longerons |
| bridge_heights | Liste des hauteurs de traverses |
| contact_in_delta, contact_out_delta | Corrections angulaires facultatives aux points de tangence, 6 entrées |
| show_* | Affichage sélectif du châssis, câbles, poulies, axes, etc. |

Une rotation `upper_ext_rot = [0,90,0]` place la gorge dans le plan
transversal YZ au lieu du plan sagittal XY. Il faut ajuster séparément
la position du renvoi en fonction des deux brins qui le rejoignent.
Les chapes sont orientées avec leurs poulies. La vis de tension est
seulement un volume représentatif, pas encore une liaison mécanique définie.

Exemple de commande pour explorer une disposition transversale (pas une
implantation optimisée) :

    openscad -D 'upper_ext_rot=[0,90,0]' -D 'upper_flex_rot=[0,-90,0]' \
      -D 'upper_ext_pos=[-42,305,2]' -D 'tension_ext=3' \
      src/actuators/femur_v0/femur.scad

## Câblage et cinématique

Un seul câble continu suit le circuit fermé :

    basse E -> haute E -> Ø70 -> basse F -> haute F -> Ø50 -> basse E

E = extension, F = flexion. Les deux couleurs (vert et orange) distinguent
les portions antagonistes du même câble. Violet pour les enroulements
et leurs sorties vers les palans opposés. Le câble court en U (bleu clair)
relie les chapes basses à la poulie du tibia ; il est distinct du câble continu.

Le tambour est indexé à l'angle neutre (60° par défaut) ; la rotation idéale
est de 9° de tambour par degré du genou, compte tenu des rayons 35, 25
et 45 mm. Les centres des poulies mobiles se déplacent en sens opposés
de 45 mm par radian de flexion ; leurs positions sont prescrites,
sans simulation d'équilibre des efforts. Les enroulements suivent les
hélices réelles de pas 2,5 mm, avec deux tours nominaux complétés par la
fraction de tour imposée par les points d'entrée et de sortie.
Le tambour Ø100 d'entraînement est visible mais pas encore son moteur.

## Diagnostics

La console donne, pour l'angle choisi :

- la longueur géométrique du circuit et son écart à la valeur neutre ;
- la longueur géométrique du câble court U ;
- chaque longueur de brin, ses angles de déviation latérale aux deux
  extrémités, et son écart à la tangence dans le plan de la gorge ;
- les indices fractionnaires de spires sur les deux tambours (0 à 5) ;
- les alertes pour les brins qui traversent l'enveloppe d'un autre étage
  du tambour ou une des traverses paramétrables, et pour les sorties
  des limites de gorge. Les segments concernés sont colorés en rouge.

Les angles latéraux indiquent l'écart de direction du câble par rapport
au plan de la gorge ; l'objectif géométrique est de les réduire.
Les points de contact sont déterminés par tangences projetées itératives ;
ce calcul n'est pas une résolution exacte de la statique d'un câble 3D.

### Valeurs de départ

Prévisualisation CSG contrôlée avec OpenSCAD 2021.01, sans avertissement
du logiciel, pour cinq angles. Les alertes géométriques propres au
modèle ne sont pas des avertissements d'OpenSCAD.

| Genou | Longueur boucle (mm) | Écart au neutre (mm) | Enroulements dans les gorges |
|---:|---:|---:|---|
| 0° | 1787,65 | +5,30 | Non : Ø70 |
| 30° | 1784,26 | +1,91 | Oui |
| 60° | 1782,35 | 0 | Oui |
| 90° | 1781,42 | -0,94 | Oui |
| 120° | 1781,31 | -1,04 | Non : Ø70 et Ø50 |

L'écart maximal entre ces cinq positions est de 6,34 mm. À 60°, la
plus forte déviation latérale est 9,25° (sortie Ø50 vers poulie E basse).
La rotation seule d'un renvoi de 90° ne résout pas nécessairement
l'alignement : l'exemple ci-dessus présente une déviation de 57,45°
sur le brin haute E vers Ø70 et une interférence sur l'autre côté.

Il reste à optimiser les positions/orientations, l'indexation et la
réserve de gorge, avant de définir les pièces du châssis et les
tensionneurs. Les longueurs ne sont pas contraintes par un solveur de
corde inextensible et les interférences ne font pas l'objet d'une
détection exhaustive. Les fixations, le guidage latéral des chapes
mobiles, les butées et le maintien sous charge ne sont pas validés.
Aucun calcul de résistance, de frottement ni d'élasticité n'a été fait.
Les premières manipulations restent des essais à la main sous faible
tension, sans motorisation.
