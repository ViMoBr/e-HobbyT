# Implantation réglable cuisse–genou V0

Assemblage OpenSCAD paramétrique et pièce de cuisse monobloc V0.
Les géométries existantes `triple_drum`, `knee_v0` et `pulley_v0`
sont réutilisées sans modification. Les axes et roulements 608ZZ sont
représentés ; les tensionneurs eux-mêmes restent des enveloppes.

Le monobloc est un prototype pour valider l'implantation et le montage
manuel sous faible charge. Il ne valide pas la résistance aux charges
définitives du robot.

## Cuisse monobloc

Les deux longerons sont intégrés dans une section creuse en U,
ouverte vers l'arrière (+X). Sa face avant arrondie comporte deux
ouvertures en losange. La platine supérieure elliptique ferme et
solidarise la section. La grille de fixation 20 x 20 mm et l'interface
des joues existantes sont conservées : trois rangées de fixation
communes à Y = 56, 76 et 96 mm. La traverse de genou séparée peut
toujours être utilisée ; les traverses internes de l'ancien fémur
sont supprimées par défaut.

| Dimension | V0 |
|---|---:|
| Longueur imprimée (Y=46 à 358 mm) | 312 mm |
| Platine elliptique (antéro-postérieur x transversal) | 170 x 120 mm |
| Épaisseur platine | 8 mm |
| Passage hanche-cuisse | Ø44 mm |
| Passages vis de tension | Ø6,5 mm |
| Épaisseur de la face avant | 4 mm |
| Longerons | 34 x 8 mm |
| Vide entre longerons / largeur aux axes | 68 / 84 mm |
| Section avant élargie, largeur max | 104 mm |
| Losanges, largeur x hauteur | 68 x 100 mm |
| Positions d'axe lisse Ø8, au-dessus du genou | Y=236 ou 266 mm |
| Trous d'axe | Ø8,5 mm, avec ogive supérieure d'impression |
| Grille de fixation M5 | Ø5,3 mm, pas 20 mm, avec ogive |

La platine est volontairement une ellipse de départ, à ajuster aux
proportions de la hanche d'e-HobbyT (stature ~1,45 m). Elle présente
un passage central et deux trous dont X/Z suivent les positions
des tensionneurs. Les attaches de hanche et le montage effectif des
tensionneurs restent à définir. Ajustement vertical vers le haut
de l'ordre de 4 mm avant contact des chapes avec la platine aux
positions de référence ; ne pas confondre avec la course totale
des paramètres.

Le paramètre `drum_mount=0` sélectionne l'axe initial, `1` l'axe 30 mm
plus haut pour l'implantation future du moteur. Les deux positions
sont percées dans chaque longeron quelle que soit la sélection.
Le moteur, sa platine et son interface de tension restent à définir.

### Export et impression

Sélectionner `piece="thigh"` dans le Customizer, puis F6 et exporter
le STL, ou en ligne de commande :

    openscad --hardwarnings --export-format binstl -D 'piece="thigh"' \
      -o e-HobbyT_cuisse_monobloc_v0.stl src/actuators/femur_v0/femur.scad

Le STL ne contient **que** la cuisse, déjà orientée platine elliptique
sur le plateau (Z=0). Hauteur 312 mm ; encombrement 170 x 120 mm.
Les losanges dépassent 45° par rapport à l'horizontale en orientation
d'impression, et les trous horizontaux ont un toit ogival en pente
à 45°. La géométrie a été conçue pour éviter les supports, mais
vérifier le tranchage, l'adhérence et la stabilité d'une pièce haute.
La hauteur est compatible avec les 325 mm nominaux de la H2D,
à vérifier dans le profil machine du slicer.

Contrôle STL OpenSCAD 2021.01 : 15 544 triangles, une composante
connexe fermée, aucune arête non-manifold ni triangle dégénéré,
volume géométrique 475 cm³. La quantité réellement extrudée dépend
des paramètres de parois et de remplissage du slicer. Analyse des
normales : pas de facette descendante au-delà de 45° hors plateau
dans le maillage nominal. Ce n'est pas un essai d'impression.

## Utilisation

Depuis la racine du dépôt :

    openscad src/actuators/femur_v0/femur.scad

F5 pour la prévisualisation. Les paramètres sont groupés en tête de fichier
et accessibles également dans le Customizer d'OpenSCAD. Ne pas exporter
l'assemblage entier en STL ; utiliser `piece="thigh"` pour le monobloc. Les pièces originales gardent leurs propres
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
| piece | assembly : étude d'implantation ; thigh : monobloc orienté impression |
| flex_deg | Angle du genou, 0 à 120° |
| animate | Avec Vue > Animer, fait varier l'angle de 0 à 120° |
| drum_center, drum_rot | Position principale et orientation du triple tambour |
| drum_mount, drum_alt_dy | Choix du perçage d'axe (0, 1) et décalage vertical |
| wraps70_delta, wraps50_delta | Correction entière indépendante du nombre de tours au neutre |
| drum_spin_neutral | Indexation du tambour à l'angle neutre |
| reverse_ext_loop, reverse_flex_loop | Inversent indépendamment l'ordre des deux poulies du palan E ou F |
| lower_ext_pos, lower_flex_pos | Positions neutres des deux poulies mobiles |
| lower_ext_rot, lower_flex_rot | Orientations des deux poulies mobiles |
| upper_ext_pos, upper_flex_pos | Positions des renvois hauts |
| upper_ext_rot, upper_flex_rot | Orientations indépendantes des renvois hauts |
| tension_ext, tension_flex | Déplacement vertical de chaque renvoi |
| tension_common | Déplacement vertical commun des deux renvois |
| rail_clear, rail_width, rail_t, rail_length, rail_x, rail_start_y | Géométrie des longerons |
| shell_t, front_depth, front_curve_center, front_extra_width | Forme et épaisseur du U avant |
| window_centers_y, window_width_z, window_height_y | Position et dimensions des ouvertures |
| tensioner_plate_width, plate_transverse, plate_x, tensioner_plate_t | Dimensions, position et épaisseur de l'ellipse |
| hip_pass_d, hip_pass_pos | Diamètre et position X/Z du passage central |
| bridge_heights | Liste facultative de traverses, vide par défaut (ajouts pouvant nécessiter des supports) |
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
deux tours nominaux peuvent correspondre à environ 1,5 ou 2,5 tours
effectifs. Pour comparer une autre branche d'enroulement, les corrections
entières `wraps70_delta` et `wraps50_delta` sont indépendantes.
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

### Configuration de référence monobloc

Les réglages du fichier envoyé par Vincent sont repris sans modification :

    lower_ext_pos  = [-48,120,5];
    lower_flex_pos = [48,120,5];
    lower_ext_rot  = [0,20,0];
    lower_flex_rot = [0,-20,0];
    upper_ext_pos  = [-45,305,18];
    upper_flex_pos = [45,305,18];
    upper_ext_rot  = [0,-5,0];
    upper_flex_rot = [0,5,0];

Évaluation géométrique des deux positions d'axe sur 25 angles de flexion
(0 à 120° par 5°) ; 10 assemblages CSG complets parmi les 50 évaluations.

| Axe tambour | Variation boucle (mm) | Angle latéral maximal (°) |
|---|---:|---:|
| Y=236 (initial) | 0,55 | 7,40 |
| Y=266 (alternative) | 0,78 | 12,16 |

Au neutre, avec l'axe initial, les brins haut E vers Ø50 et haut F
vers Ø50 forment des angles latéraux maximaux de 1,32° et 3,86°.
La longueur géométrique totale varie de seulement 0,55 mm avec ces
réglages. Contrôle par échantillonnage des brins, enveloppes simplifiées
des quatre poulies et du tambour sur les 50 positions : aucun passage
dans le U ni dans les longerons détecté ; marges estimées minimales
respectives ~8,2 / 7,4 / 6,7 mm (hors fixation des axes). Ce contrôle
ne constitue pas une détection exhaustive des interférences 3D.

Avec les nouveaux azimuts, le solveur sélectionne au neutre environ
2,5 tours sur Ø50 et 1,5 tour sur Ø70. Le Ø50 dépasse les cinq gorges
à partir de 100° dans les angles échantillonnés ; le Ø70 dépasse aussi
légèrement à 120°. Pour essayer 1,5 tour sur Ø50 sans changer le
rapport, régler `wraps50_delta=-1` : à 0, 60 et 120° le Ø50 reste dans
les gorges, mais le Ø70 dépasse encore d'environ 0,07 tour à 120°.
La réserve de gorge et l'adhérence avec moins de spires sont à vérifier ;
ne pas faire de mouvement forcé au-delà des limites de gorge.

### Comparaison des quatre topologies (historique, anciens réglages)

OpenSCAD 2021.01, anciens réglages (Z des renvois hauts = 5 mm,
poulies basses à X=±45, Z=0, rotations nulles). Les quatre configurations ont été évaluées de 0 à 120° par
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
subsiste. Cette variante a précédé la nouvelle implantation monobloc.

    openscad -D 'upper_ext_pos=[-45,305,16]' \
      -D 'upper_flex_pos=[45,305,16]' \
      src/actuators/femur_v0/femur.scad

Il reste à optimiser les positions/orientations, l'indexation et la
réserve de gorge, avant de définir les interfaces de hanche, moteur et tensionneurs. Les longueurs ne sont pas contraintes par un solveur de
corde inextensible et les interférences ne font pas l'objet d'une
détection exhaustive. Les fixations, le guidage latéral des chapes
mobiles, les butées et le maintien sous charge ne sont pas validés.
Aucun calcul de résistance, de frottement ni d'élasticité n'a été fait.
Les premières manipulations restent des essais à la main sous faible
tension, sans motorisation.
