# e-HobbyT — poulie commune Ø40 mm (V0)

Poulie de câble montée sur roulement(s) 608ZZ pour les quatre renvois des palans antagonistes du genou. Le modèle sert aussi bien aux deux poulies mobiles basses qu'aux deux renvois supérieurs réglables. Prototype cinématique pour essais manuels à faibles efforts, non qualifié pour 1 000 N.

## Dimensions

| Donnée | Version simple | Version double (option) |
|---|---:|---:|
| Diamètre primitif (centre du câble) | 40 mm | 40 mm |
| Diamètre hors tout | 42,4 mm | 42,4 mm |
| Câble | Ø2 mm | Ø2 mm |
| Rayon de fond de gorge | 19 mm | 19 mm |
| Largeur de la poulie | 12 mm | 18 mm |
| 608ZZ | 1 | 2 |
| Diamètre des sièges | 22,15 mm | 22,15 mm |
| Ecart entre joues de chape | 15 mm | 21 mm |
| Largeur de chape hors tout | 27 mm | 33 mm |
| Entretoises latérales sur bagues intérieures | 2 × 4 mm | 2 × 1,7 mm |

Les gorges sont arrondies et ouvertes, avec lèvres de retenue ; le diamètre primitif est une cote géométrique nominale, pas une mesure du câble comprimé. La version simple place le centre du roulement dans le plan du câble. Le 608 s'insère par la face qui était en bas à l'impression (siège de profondeur 9,5 mm ; roulement de 7 mm posé sur son épaulement). L'autre face est dégagée au Ø18. La version double comporte deux sièges de profondeur 7,2 mm, aux deux bouts, séparés par un épaulement central de 3,6 mm.

## Chape démontable

Deux joues identiques de 18 × 50 × 6 mm, réalisées à plat. Deux trous Ø8,3 mm distants de 32 mm, pour axes lisses Ø8 mm : l'un porte le roulement (ou les deux), l'autre reçoit soit la liaison avec le câble court en U (poulie basse), soit le support réglable (renvoi haut). Pour le U, le second axe est une attache déportée, symétrique et colinéaire avec le résultant des efforts ; ce n'est pas littéralement une fixation au milieu de l'axe du roulement, où la roue et le câble de palan prennent la place. Le déport de 32 mm doit être intégré au réglage de la longueur du U et à l'enveloppe des déplacements. La chape ne doit pas toucher la poulie de genou ou le triple tambour en bout de course.

Utiliser deux axes acier lisses (ou vis à épaulement, pas de filetage sous les roulements ou le câble), des rondelles et retenues adaptées, deux entretoises rigides sur les bagues intérieures (Ø extérieur à ajuster aux bagues réelles, 11,5 mm indicatif), et une douille lisse Ø12/8 (longueur correspondant à l'écartement de la chape) sur l'axe d'attache. En montage à deux roulements, ajouter l'entretoise des bagues intérieures au centre (~3,6 mm, à mesurer). Ne pas serrer les bagues extérieures axialement avec le montage de l'axe : les entretoises portent uniquement sur les bagues intérieures. Vérifier la libre rotation et la rétention axiale des roulements ; retenue positive des bagues extérieures à définir si le montage présente du jeu axial. Le verrouillage du câble court sur sa douille reste à mettre au point. Le tensionneur supérieur sera conçu séparément avec les longerons.

## Fichiers et impression

- `pulley.scad` : source paramétrique, modes assembly, pulley, cheek. Le paramètre `upper` retourne la chape. `bearing_count=2` active la version double, sans modification des joues.
- `pulley.stl` : une poulie simple par renvoi.
- `pulley_2bearings.stl` : variante optionnelle, à utiliser à la place du modèle simple.
- `cheek.stl` : deux pièces identiques par chape.

Pour les quatre poulies V0 : 4 poulies simples et 8 joues, quatre 608ZZ. Imprimer d'abord un seul ensemble pour confirmer le passage du câble et la tenue du roulement. PETG, couches de 0,20 mm, 4 périmètres, 20–25 % de remplissage pour le prototype de forme. Les STL sont orientés pour impression à plat. Vérifier le surplomb de l'épaulement inférieur (environ 2,1 mm radialement), avec support local si nécessaire. Débavurer et lisser les surfaces en contact avec le câble. Les axes et entretoises représentés en aperçu ne sont pas à imprimer.

```sh
openscad src/actuators/pulley_v0/pulley.scad
openscad --hardwarnings --export-format binstl -D 'piece="pulley"' -o pulley.stl src/actuators/pulley_v0/pulley.scad
openscad --hardwarnings --export-format binstl -D 'piece="pulley"' -D 'bearing_count=2' -o pulley_2bearings.stl src/actuators/pulley_v0/pulley.scad
openscad --hardwarnings --export-format binstl -D 'piece="cheek"' -o cheek.stl src/actuators/pulley_v0/pulley.scad
```

## Validation numérique

OpenSCAD 2021.01, rendus CGAL des trois STL, trois maillages monoblocs fermés, arêtes appariées avec orientations opposées et pas de triangle à sommets répétés. Respectivement 11 168, 12 032 et 1 068 triangles pour la poulie simple, la double et la joue. Diamètres et épaulements vérifiés sur les STL. Les CSG des assemblages haut et bas ont été générés. Aucune validation complète des collisions, de l'endurance du câble, des efforts sur roulements, du maintien des axes ni de la résistance de la chape. Les quatre renvois ne sont pas encore positionnés précisément dans le fémur et le guidage latéral des brins reste à déterminer.
