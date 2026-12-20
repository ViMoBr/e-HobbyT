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

Pour modifier plusieurs paramètres sans déclencher le calcul à chaque
changement, désactiver « Automatic Reload and Preview » dans le menu
Design, ainsi que « Automatic Preview » dans le Customizer. F5 déclenche
alors manuellement l'aperçu. Masquer éventuellement le tambour
(`show_drum=false`) et les autres solides encombrants pour observer les
câbles ; F6 n'est pas nécessaire pour l'étude d'implantation.

Repère : origine au centre du genou ; X positif vers l'arrière, Y positif
vers le haut, Z transversal (axe nominal du genou et du tambour).
Positions en mm et rotations OpenSCAD en degrés [X,Y,Z].

| Paramètre | Fonction |
|---|---|
| flex_deg | Angle du genou, 0 à 120° |
| animate | Avec Vue > Animer, fait varier l'angle de 0 à 120° |
| drum_center, drum_rot | Position et orientation du triple tambour |
| drum_spin_neutral | Indexation du tambour à l'angle neutre |
| reverse_ext_loop, reverse_flex_loop | Inversent indépendamment l'ordre des deux poulies du palan E ou F |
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
implantation optimisée ; topologie initiale) :

    openscad -D 'reverse_ext_loop=false' -D 'upper_ext_rot=[0,90,0]' -D 'upper_flex_rot=[0,-90,0]' \
      -D 'upper_ext_pos=[-42,305,2]' -D 'tension_ext=3' \
      src/actuators/femur_v0/femur.scad

## Câblage et cinématique

Un seul câble continu suit un circuit fermé. La nouvelle configuration
par défaut (`reverse_ext_loop=true`, `reverse_flex_loop=false`) est celle
proposée pour avoir les brins des deux poulies basses en regard du
tambour Ø70 et ceux des deux tensionneurs hauts en regard du Ø50.

En parcourant le câble de Ø70 vers le palan E (sens de lecture
opposé à l'ordre des noeuds affiché dans la console) :

| reverse_ext_loop | reverse_flex_loop | Parcours fermé |
|---|---|---|
| false | false | Ø70 → haute E → basse E → Ø50 → haute F → basse F → Ø70 |
| true | false | Ø70 → basse E → haute E → Ø50 → haute F → basse F → Ø70 |
| false | true | Ø70 → haute E → basse E → Ø50 → basse F → haute F → Ø70 |
| true | true | Ø70 → basse E → haute E → Ø50 → basse F → haute F → Ø70 |

Le sens de parcours circonférentiel est toujours commun aux deux
tambours (`drum_route_dir`), quelle que soit la topologie. La différence
des rayons 35 et 25 mm ne change pas, donc le rapport idéal reste 9:1.
Le sens de parcours de chaque paire de poulies est adapté à sa
permutation. Les indices des réglages des contacts restent physiques
et fixes : basse E, haute E, Ø70, basse F, haute F, Ø50.

E = extension, F = flexion. Vert pour l'intégralité des brins et arcs
du palan E, orange pour F, violet pour les enroulements sur tambours.
Le câble court en U (bleu clair) relie les chapes basses à la poulie
du tibia ; il est distinct du câble continu.

Le tambour est indexé à l'angle neutre (60° par défaut) ; la rotation idéale
est de 9° de tambour par degré du genou, compte tenu des rayons 35, 25
et 45 mm. Les centres des poulies mobiles se déplacent en sens opposés
de 45 mm par radian de flexion ; leurs positions sont prescrites,
sans simulation d'équilibre des efforts. Les enroulements suivent les
hélices réelles de pas 2,5 mm, avec deux tours nominaux complétés par la
fraction de tour imposée par les points d'entrée et de sortie.
Le choix du nombre de tours au neutre est conservé pendant le mouvement :
un écart de tangentes qui franchit 180° ne doit pas faire apparaître
ou disparaître artificiellement un tour. Avec des tangentes opposées,
deux tours nominaux peuvent correspondre à environ 1,5 tour effectif.
Le tambour Ø100 d'entraînement est visible mais pas encore son moteur.

## Diagnostics

La console donne, pour l'angle choisi, la topologie et l'ordre physique du parcours, puis :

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

### Comparaison des quatre topologies

OpenSCAD 2021.01, positions initiales inchangées (Z des renvois hauts
= 5 mm). Les quatre configurations ont été évaluées de 0 à 120° par
pas de 5° (100 évaluations, dont 20 assemblages CSG complets), sans
avertissement du logiciel. Les alertes géométriques propres au modèle
ne sont pas des avertissements d'OpenSCAD.

| Inversion E | Inversion F | Variation crête à crête de longueur (mm) | Angle latéral max (°) |
|---|---|---:|---:|
| false | false | 6,40 | 11,42 |
| true | false | 3,18 | 14,30 |
| false | true | 5,54 | 13,58 |
| true | true | 12,09 | 14,30 |

La nouvelle topologie divise presque par deux la variation de longueur
sans changer le rapport. Au neutre, l'angle du brin basse E vers Ø70 passe
à 0,57° au lieu de 9,25° (ancien brin basse E vers Ø50), mais le renvoi
haut E doit être réaligné avec le Ø50.

| Genou | Longueur boucle (mm), E inversé seul | Enroulements dans les gorges |
|---:|---:|---|
| 0° | 1559,16 | Oui |
| 30° | 1559,47 | Oui |
| 60° | 1560,10 | Oui |
| 90° | 1561,01 | Oui |
| 120° | 1562,34 | Non : Ø70, dépassement d'environ 0,08 tour |

Une première variante permet de réduire également les angles latéraux :
avec E inversé seul et les deux renvois hauts décalés vers le Ø50
(Z = 16 mm au lieu de 5 mm), on obtient une variation de longueur
de 1,21 mm et un angle maximal de 8,09° sur neuf positions
(0 à 120° par pas de 15°). Le dépassement mineur de gorge Ø70 à 120°
subsiste. Cette variante est à explorer ; les positions initiales
du fichier ne sont pas modifiées.

    openscad -D 'upper_ext_pos=[-45,305,16]' \
      -D 'upper_flex_pos=[45,305,16]' \
      src/actuators/femur_v0/femur.scad

Il reste à optimiser les positions/orientations, l'indexation et la
réserve de gorge, avant de définir les pièces du châssis et les
tensionneurs. Les longueurs ne sont pas contraintes par un solveur de
corde inextensible et les interférences ne font pas l'objet d'une
détection exhaustive. Les fixations, le guidage latéral des chapes
mobiles, les butées et le maintien sous charge ne sont pas validés.
Aucun calcul de résistance, de frottement ni d'élasticité n'a été fait.
Les premières manipulations restent des essais à la main sous faible
tension, sans motorisation.
