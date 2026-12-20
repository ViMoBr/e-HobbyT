# e-HobbyT — tête v0

Maquette d'aspect à l'échelle 1:1 pour un humanoïde de 1,43 m.
La silhouette est constituée de deux troncs de cône circulaires opposés.
Le modèle 3D est indépendant de l'expression numérique : les deux écrans
factices permettent d'évaluer les proportions avant l'achat ou la mesure
des afficheurs réels.

## Géométrie initiale (mm)

| Paramètre | Valeur |
|---|---:|
| Diamètre à la jonction | 170 |
| Diamètre au sommet | 115 |
| Diamètre à la base | 88 |
| Hauteur supérieure | 105 |
| Hauteur inférieure | 95 |
| Hauteur totale hors cou | 200 |
| Épaisseur radiale des coques | 2,5 |
| Perçage du cou | Ø 48 |
| Angle de chaque dalle (par rapport au plan frontal) | 12° |
| Écart entre bords intérieurs des plaquettes | 3 |
| Surface LCD utile théorique (portrait, 320 × 480) | 49,3 × 74 |
| Plaquette factice (largeur × hauteur × épaisseur) | 52,3 × 78 × 2,6 |

La position d'appui des dalles est à Y = -44 mm au plan médian ; l'avant
est dans la direction -Y. Le renfoncement s'évase vers l'extérieur. Les
surfaces d'appui suivent l'angle des écrans et sont intégrées aux coques.
La collerette de centrage arrière est solidaire de la coque inférieure.

Les traverses et le masque amovible définitifs ne sont pas réalisés à ce
stade : l'objectif est de valider la silhouette et la lisibilité des expressions.
Le raccord au cou est uniquement un trou de passage, pas une articulation.

## Impression

Les STL sont en millimètres et déjà orientés avec une face d'appui sur Z=0.

| Fichier dans STL/ | Quantité | Encombrement approximatif X × Y × Z (mm) |
|---|---:|---|
| coque_superieure.stl | 1 | 170 × 158,0 × 105 |
| coque_inferieure.stl | 1 | 170 × 150,7 × 99 |
| ecran_factice_x2.stl | 2 | 52,3 × 78 × 2,6 |

- PLA pour cette maquette ; les deux fausses dalles peuvent être imprimées
  dans une couleur noire ou sombre.
- Les coques sont creuses. Examiner l'aperçu du trancheur, notamment
  autour du puits facial et de la collerette : des supports locaux peuvent
  être nécessaires selon la machine et les paramètres choisis.
- L'épaisseur nominale est 2,5 mm ; une coque imprimée entièrement pleine
  ou une paroi comportant plusieurs périmètres consommera plus de filament
  qu'une maquette imprimée avec des réglages allégés. Le volume total de
  plastique des trois modèles (deux dalles) est de 297 cm³, soit environ
  369 g de PLA à 1,24 g/cm³ si tout est plein, hors supports.
- Pour une validation rapide de la silhouette uniquement, il est possible
  d'imprimer toutes les pièces à une même échelle réduite ; cette option
  ne permet pas de vérifier les écrans de 3,5 pouces en vraie grandeur.

## Montage provisoire

1. Positionner la coque supérieure sur la collerette arrière de la coque
   inférieure. Le jeu radial nominal minimal au sommet de la collerette
   est de 0,6 mm. Le montage n'est pas verrouillé mécaniquement : employer
   de petites bandes adhésives pour le maintenir pendant les essais.
2. Présenter les deux plaquettes dans le logement en V, orientées en portrait.
   Les maintenir provisoirement par de l'adhésif double face mince (pas
   de collage définitif).
3. Pour simuler un visage, imprimer à 100 % deux images de 49,3 × 74 mm
   extraites de l'image 640 × 480 de ton générateur et les appliquer au
   centre des plaquettes. L'image de gauche est la moitié 320 × 480
   gauche, l'autre la moitié droite. Laisser le pourtour sombre.
4. Le dessin dans l'aperçu est uniquement une illustration ; il ne fait
   pas partie des STL.

## Modifier le modèle

Ouvrir `tete.scad` dans OpenSCAD. Le Customizer ou les variables en tête
du fichier permettent de modifier les diamètres, hauteurs, angle, position
verticale, profondeur, écart et évasement des écrans. Les valeurs sont
interdépendantes : un grand changement impose de vérifier visuellement
les dégagements au niveau des coins et l'épaisseur des parois.

`part = "assembly"` affiche l'assemblage ; `section` affiche une demi-tête ;
`upper`, `lower`, `screen` sélectionnent les pièces orientées pour impression.

Pour régénérer les STL sous Linux :

```sh
./export.sh
```

OpenSCAD 2021.01 a été utilisé pour l'export. Le script s'arrête sur les
avertissements géométriques. Les trois STL initiaux ont été contrôlés
comme maillages fermés (aucune arête frontière ou non-manifold) et à
une seule composante connexe chacun. Ce contrôle ne remplace ni le
tranchage ni l'essai d'impression.

## Évolutions après la maquette

- Mesurer les véritables modules LCD, y compris PCB, vitre, bordures et
  connecteurs ; redessiner le berceau et le masque facial.
- Tester l'angle des dalles, leur profondeur et la position verticale.
- Prévoir les fixations de service des coques (vis ou autres éléments).
- Préparer l'interface réelle du cou et la platine électronique.
- Réserver les implantations de caméra, microphones, HP et ventilation.
