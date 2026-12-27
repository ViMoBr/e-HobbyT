# e-HobbyT · Le visage paramétrique

**Générateur 2.2 — définition du visage, expression et affichage sur deux dalles**

Le visage tient dans **44 nombres de référence, 4 couleurs et 10 variations**. Les deux tensions labiales appartiennent à la référence. Chaque Arduino peut conserver l’identité du personnage et recevoir uniquement son expression courante pendant l’animation.

## Visage sur deux cartes UNO

[Le montage à deux dalles](duo/) ajoute un aperçu à l’échelle des écrans, l’export des deux profils et le pilotage par USB. Le premier essai mono-écran reste disponible dans [uno/](uno/).

## Essai sur ordinateur

Ouvrir [visage.html](visage.html) depuis la copie locale du dépôt. Sous Ubuntu, depuis la racine du projet, on peut lancer le générateur ainsi.

```sh
firefox src/head/visage/visage.html
```

1. Cocher **Référence seule**, puis décocher pour comparer avec la pose initiale.
2. Cocher **Deux écrans TFT** et déplacer **Pupille X Δ**. Les deux yeux doivent regarder dans la même direction.
3. Utiliser **sauver JSON** pour garder les réglages ou **export Ada 83** pour retrouver la structure de [visage_parametres.ads](visage_parametres.ads).

Le générateur fonctionne sur ordinateur. [Le premier essai sur UNO](uno/) contient le programme autonome et les instructions de compilation.

## Régler la bouche

Cocher **Référence seule** pour voir la forme de base. Décocher pour retrouver la pose en cours. Les deux cases sous le dessin modifient seulement l’aperçu. JSON et Ada exportent toujours les valeurs des curseurs.

| Essai | Tension supérieure | Tension inférieure | Effet attendu avec les autres valeurs initiales |
|---|---:|---:|---|
| Tracé historique | 55 % | 55 % | Point bas assez étroit |
| Ouverture de la v2.2 | 55 % | 120 % | Bas plus arrondi, haut inchangé |
| Comparaison | 55 % | 160 % | Bas plus large et plus plat au centre |

![Comparaison des tensions inférieures à 55 %, 120 % et 160 %](tensions.png)

La tension règle la composante horizontale de la dérivée au point médian. Son unité est le pourcentage de la demi-largeur de bouche `r_cheil_x`. Pour une demi-largeur de 62, la poignée horizontale de Bézier passe de **11,37 à 24,80** unités quand la tension passe de 55 à 120 %. La borne basse de 1 % évite une dérivée nulle. Les valeurs extrêmes peuvent déformer les courbes, surtout si les commissures sont très rapprochées.

Pour chaque lèvre, calculer `h = r_cheil_x × tension / 100`. La lèvre supérieure est parcourue de droite à gauche de l’image, avec la dérivée `(−h, h × tan(angle))`. La lèvre inférieure est parcourue en sens inverse, avec `(+h, h × tan(angle))`. Convertir l’angle en radians avant d’appeler la tangente trigonométrique. Pour chaque cubique allant de P₀ à P₃, les points de contrôle sont P₁ = P₀ + T₀/3 et P₂ = P₃ − T₃/3. Les deux arcs adjacents partagent la même dérivée au centre de chaque lèvre. Le raccord est donc continu en position et en dérivée, même avec un angle non nul.

## Dictionnaire des réglages

Le repère logique mesure **480 × 320**. X croît vers la droite de l’image, Y vers le bas. Les abscisses anatomiques sont des distances à l’axe X = 240. Les ordonnées sont absolues avant application des variations. Les bornes sont inclusives et le pas vaut 1. Les composantes de tangente sont exprimées dans le repère logique, avant application des signes de parcours et des multiplicateurs signalés.

Les identifiants sont ceux de l’objet JSON `values`. Le préfixe `r_` désigne la référence et `d_` une variation. Les valeurs initiales sont celles d’une ouverture sans relecture. Le JSON passe en version 3. À la relecture d’une version antérieure, la valeur absolue de l’ancienne courbure est reportée sur les deux déplacements labiaux, dans les limites des curseurs. La courbure signée est remise à zéro, de même que les nouveaux champs absents. Les fichiers dépourvus de l’une des tensions retrouvent 55 % pour le champ manquant, même après modification des curseurs.

### Contour du visage · 6

| Identifiant | Plage | Initial | Rôle |
|---|---:|---:|---|
| `r_temp_x` | 80 à 240 | 209 | Demi-écartement des tempes. |
| `r_temp_y` | 40 à 200 | 69 | Hauteur des tempes. |
| `r_front_tg_dx` | 0 à 128 | 35 | Composante horizontale vers le front. |
| `r_front_tg_dy` | 0 à 128 | 128 | Composante verticale du front, multipliée par 8. |
| `r_menton_tg_dx` | 0 à 128 | 64 | Composante horizontale vers le menton, multipliée par 4. |
| `r_menton_tg_dy` | 0 à 128 | 125 | Composante verticale du menton, multipliée par 8. |

### Ouverture des yeux · 11

| Identifiant | Plage | Initial | Rôle |
|---|---:|---:|---|
| `r_exo_x` | 40 à 160 | 100 | Position du coin externe, côté tempe. |
| `r_endo_x` | 10 à 100 | 48 | Position du coin interne, côté nez. |
| `r_eye_y` | 60 à 180 | 130 | Ordonnée moyenne des deux coins. |
| `r_exo_utg_dx` | 0 à 128 | 18 | Coin externe, bord supérieur, composante horizontale. |
| `r_exo_utg_dy` | -128 à 128 | 90 | Coin externe, bord supérieur, composante verticale. |
| `r_exo_dtg_dx` | 0 à 128 | 18 | Coin externe, bord inférieur, composante horizontale. |
| `r_exo_dtg_dy` | -128 à 128 | 8 | Coin externe, bord inférieur, composante verticale. |
| `r_endo_utg_dx` | 0 à 128 | 18 | Coin interne, bord supérieur, composante horizontale. |
| `r_endo_utg_dy` | -128 à 128 | -8 | Coin interne, bord supérieur, composante verticale. |
| `r_endo_dtg_dx` | 0 à 128 | 18 | Coin interne, bord inférieur, composante horizontale. |
| `r_endo_dtg_dy` | -128 à 128 | 44 | Coin interne, bord inférieur, composante verticale. |

### Iris et pupilles · 4

| Identifiant | Plage | Initial | Rôle |
|---|---:|---:|---|
| `r_iris_r` | 5 à 35 | 16 | Rayon de l’iris. |
| `r_pupil_r` | 2 à 30 | 9 | Rayon de base de la pupille. |
| `r_ring` | 0 à 8 | 3 | Épaisseur de l’anneau sombre, nul pour le supprimer. |
| `r_reflet` | 0 à 100 | 70 | Intensité du reflet en %, opacité maximale de 0,88. |

### Sourcils · 11

| Identifiant | Plage | Initial | Rôle |
|---|---:|---:|---|
| `r_bext_x` | 40 à 160 | 104 | Position de la pointe externe. |
| `r_bint_x` | 10 à 100 | 44 | Position de la pointe interne. |
| `r_brow_y` | 40 à 140 | 100 | Ordonnée moyenne des pointes. |
| `r_bext_utg_dx` | 0 à 128 | 0 | Pointe externe, bord supérieur, composante horizontale. |
| `r_bext_utg_dy` | -128 à 128 | 58 | Pointe externe, bord supérieur, composante verticale. |
| `r_bext_dtg_dx` | 0 à 128 | 70 | Pointe externe, bord inférieur, composante horizontale. |
| `r_bext_dtg_dy` | -128 à 128 | 5 | Pointe externe, bord inférieur, composante verticale. |
| `r_bint_utg_dx` | 0 à 128 | 20 | Pointe interne, bord supérieur, composante horizontale. |
| `r_bint_utg_dy` | -128 à 128 | -5 | Pointe interne, bord supérieur, composante verticale. |
| `r_bint_dtg_dx` | 0 à 128 | 20 | Pointe interne, bord inférieur, composante horizontale. |
| `r_bint_dtg_dy` | -128 à 128 | 5 | Pointe interne, bord inférieur, composante verticale. |

### Bouche · 12

| Identifiant | Plage | Initial | Rôle |
|---|---:|---:|---|
| `r_cheil_x` | 20 à 128 | 62 | Demi-écartement des commissures et unité des tensions. |
| `r_cheil_y` | 140 à 255 | 196 | Ordonnée commune aux commissures. |
| `r_lsup_y` | 0 à 320 | 182 | Ordonnée médiane du bord supérieur. |
| `r_linf_y` | 0 à 320 | 212 | Ordonnée médiane du bord inférieur. |
| `r_cheil_utg_dx` | 0 à 128 | 20 | Commissure, bord supérieur, composante horizontale. |
| `r_cheil_utg_dy` | -128 à 128 | -8 | Commissure, bord supérieur, composante verticale. |
| `r_cheil_dtg_dx` | 0 à 128 | 20 | Commissure, bord inférieur, composante horizontale. |
| `r_cheil_dtg_dy` | -128 à 128 | 8 | Commissure, bord inférieur, composante verticale. |
| `r_lsup_ang` | -15 à 15 | 0 | Angle en degrés au milieu du bord supérieur. |
| `r_lsup_tension` | 1 à 200 | 55 | Tension supérieure en % de la demi-largeur. |
| `r_linf_ang` | -15 à 15 | 0 | Angle en degrés au milieu du bord inférieur. |
| `r_linf_tension` | 1 à 200 | 120 | Tension inférieure en % de la demi-largeur. |

### Couleurs de référence · 4

Chaque palette propose huit teintes. Le JSON accepte aussi une couleur RVB personnalisée au format `#RRGGBB`.

| Clé JSON | Initial | Surface |
|---|---|---|
| `colors.background` | `#f2d6c2` | Peau à l’intérieur du contour |
| `colors.iris` | `#7fa6c2` | Iris des deux yeux |
| `colors.brow` | `#c9a36b` | Sourcils |
| `colors.mouth` | `#c28b82` | Intérieur de la bouche, dont dérive le trait plus sombre |

### Variations d’expression · 10

| Identifiant | Plage | Initial | Rôle |
|---|---:|---:|---|
| `d_brow_y` | -40 à 40 | 0 | Translation des deux sourcils. Une valeur négative les relève. |
| `d_brow_ang` | -25 à 25 | -6 | Angle en degrés. Une valeur positive descend les pointes externes et monte les pointes internes, symétriquement. |
| `d_eye_cant` | -15 à 15 | 0 | Décalage vertical en unités du dessin. Ajouté au coin externe et soustrait au coin interne. |
| `d_eye_close` | 0 à 100 | 0 | Fermeture des paupières en %. À 100 %, les deux bords coïncident. |
| `d_lsup_y` | -128 à 128 | 66 | Translation verticale du point supérieur médian. |
| `d_linf_y` | -128 à 128 | 102 | Translation verticale du point inférieur médian. |
| `d_mouth_curve` | -30 à 30 | 0 | Une valeur positive relève les commissures et une valeur négative les abaisse. Les deux points médians restent fixes. |
| `d_pupil_x` | -14 à 14 | 0 | Déplacement horizontal commun des deux iris et pupilles, positif vers la droite de l’image. |
| `d_pupil_y` | -10 à 10 | 0 | Déplacement vertical commun, positif vers le bas. |
| `d_pupil_r` | -8 à 8 | 0 | Variation du rayon de la pupille, rayon effectif borné à 1 au minimum. |

## Construire un répertoire d’expressions

**La pose affichée à l’ouverture est déjà expressive.** Les décalages de +66 et +102 placent le haut de la bouche à Y = 248 et le bas à Y = 314. Les commissures restent à Y = 196 et les sourcils sont à −6°. Avec les dix variations à zéro, les points médians retrouvent Y = 182 et Y = 212. Le neutre mathématique peut donc déjà montrer une bouche entrouverte.

Les variations sont des écarts absolus à la référence. À chaque trame, recalculer la pose à partir de la référence et du dernier bloc reçu. Une trame perdue ne crée ainsi aucune dérive.

| Essai sur la référence initiale | `d_lsup_y` | `d_linf_y` | Milieux haut et bas | Lecture géométrique |
|---|---:|---:|---|---|
| Repos | 0 | 0 | 182 et 212 | Centre moyen à 197 |
| Sourire | +18 | +10 | 200 et 222 | Deux commissures plus hautes que le centre |
| Mouvement inverse | −12 | −20 | 170 et 192 | Deux commissures plus basses que le centre |
| Ouverture | −5 | +20 | 177 et 232 | Écart central de 55 |

Les huit autres variations valent zéro dans ces essais. On peut aussi laisser les lèvres au repos et essayer `d_mouth_curve` à +10 puis à −10. Les commissures passent de Y = 186 à Y = 206, et les tangentes s’adaptent à la courbure.

La fermeture interpole les tangentes du bord supérieur vers celles du bord inférieur parcouru en sens inverse. Le clignement du navigateur prend 80 ms pour fermer, 40 ms pour maintenir et 140 ms pour rouvrir. Il se superpose par maximum à `d_eye_close` et ne modifie ni le JSON ni les constantes exportées. Le mode référence seule masque ce mouvement.

Pour réutiliser un sourire sur des visages de largeurs différentes, enregistrer son déplacement en fraction de la demi-largeur de bouche sur le calculateur principal. Reconvertir en unités du modèle avant transmission. Le même principe s’applique au regard en prenant le rayon de l’iris pour unité.

## Implantation proposée en Ada 83

### Du navigateur au calculateur

Le bouton **export Ada 83** produit une spécification autonome `VISAGE_PARAMETRES` qui contient les types contraints `REFERENCE`, `VARIATION`, `RGB`, `PALETTE` et les constantes `MODELE`, `COULEURS`, `NEUTRE` et `EXPRESSION`. Les identifiants des champs reprennent les clés du JSON en majuscules. Le fichier fourni en exemple correspond à l’ouverture du générateur. L’export facilite un premier essai sans lecteur JSON sur cible. Le générateur graphique reste en JavaScript.

### Premier essai sur UNO

[Le programme autonome et son test sur ordinateur](uno/) dessinent un œil dans une fenêtre fixe de 80 × 64 pixels. Le choix du côté se fait à la compilation. Le pilote redessine chaque ligne en entier et utilise un tampon de 80 indices de couleur. L’essai utilise la géométrie initiale intégrée au programme et une séquence de poses locale. La liaison série décrite plus bas est prévue pour l’étape suivante.

| Côté vu de face | Fenêtre sur la dalle, bornes incluses |
|---|---|
| `Gauche` | X 182 à 261, Y 165 à 228 |
| `Droite` | X 58 à 137, Y 165 à 228 |

Le rendu Canvas de la v2.2 a été simulé pour les 31 inclinaisons et les 101 fermetures entières. Les jointures du trait en pointe atteignent parfois X = 179 à gauche ou X = 140 à droite. Le tracé entier du prototype limite le contour aux coins de l’œil et tient dans les fenêtres indiquées.

### Liaison série et choix du côté

Le même programme dessert les deux cartes. La constante Ada `Face`, de type `Cote` à deux valeurs `(Gauche, Droite)`, sélectionne la dalle. Pour le premier essai, une seule carte suffit.

| Envoi par le calculateur | Contenu proposé | Charge utile |
|---|---|---:|
| Une fois au démarrage ou après chaque reset de la carte | 44 paramètres de référence sur 16 bits et 4 couleurs RGB565 | 96 octets |
| À chaque nouvelle expression | Les 10 variations signées sur 16 bits, même si une seule change | 20 octets |

Au reset, la carte signale qu’elle est prête. Le calculateur lui renvoie la configuration, puis l’expression courante. Sur réception, la carte lit les champs dans l’ordre et conserve uniquement ceux qui servent à son dessin. Pour l’œil seul, les variations utiles sont `d_eye_cant`, `d_eye_close`, `d_pupil_x`, `d_pupil_y` et `d_pupil_r`. Les références communes aux deux yeux sont nécessaires des deux côtés.

Utiliser l’ordre des déclarations de [visage_parametres.ads](visage_parametres.ads), avec les couleurs dans l’ordre iris, peau, bouche, sourcils. Une convention possible est de transmettre l’octet de poids fort en premier et les entiers signés en complément à deux. La plage −128 à +128 dépasse celle d’un octet signé. Éviter la transmission brute des records Ada, dont le rangement dépend de la cible.

Le calculateur envoie le même bloc de variations aux deux cartes. À 115 200 bit/s en 8N1, les 20 octets utiles prennent environ 1,74 ms par liaison hors en-tête. Le temps de dessin est à mesurer séparément.

### Projection et raccord des deux écrans

Deux dalles portrait de 320 × 480 donnent 640 × 480 pixels actifs. Le dessin original est au rapport 3:2, l’assemblage au rapport 4:3. Pour conserver des iris circulaires, l’aperçu applique le même facteur 4/3 sur les deux axes.

- X global = 4 x / 3. L’axe médian tombe à 320.
- Y global = 4 y / 3 + 80 / 3. La marge théorique est de 26,67 pixels en haut et en bas.
- La carte de gauche, vue de face, garde les colonnes 0 à 319. Celle de droite garde les colonnes 320 à 639 et soustrait 320.
- Calculer les deux moitiés dans le même repère. Arrondir de façon identique au dernier moment. Découper après construction des courbes. Ne pas ajouter de trait vertical à la fermeture de la demi-bouche.

L’aperçu montre un écart illustratif de 16 pixels entre dalles. Il ne soustrait aucune colonne au dessin. Pour un réglage mécanique, mesurer la distance entre les deux surfaces actives. Avec une largeur active de 50 mm par dalle, 1 mm équivaut à 6,4 pixels. Par exemple, les 14 mm du [modèle d’étude V1.3](../Tete_V1_3_etude.scad) correspondent à environ 90 pixels en négligeant l’inclinaison. Comparer ensuite le simple écart et une projection simulant des colonnes masquées derrière le nez. Le décalage horizontal des iris garde le même signe sur les deux écrans. Un miroir intégral ferait loucher le personnage.

## Repères et lectures

- [Face and 2-D mesh animation in MPEG-4](https://www.sciencedirect.com/science/article/pii/S0923596599000557) décrit le modèle neutre, les actions et leur normalisation par des distances faciales.
- [FLEX-SDK, outil FaceEdit](https://robotdesign.studio/publications/89.pdf) présente un éditeur de visage de robot à paramètres continus, sélecteurs de couleurs et aperçu.
- [Vizij sur Quori](https://quori.org/software/vizij/) décrit la commande du regard, des expressions et des visèmes de visages robotiques.
- [Arduino UNO R3](https://docs.arduino.cc/hardware/uno-rev3/) et [fiche technique](https://docs.arduino.cc/resources/datasheets/A000066-datasheet.pdf) pour les ressources de la carte.
- [Fiche ILI9488](https://www.lcdwiki.com/res/MSP3520/ILI9488%20Data%20Sheet.pdf), sections 4.7.3 et 5.2.24, pour le bus parallèle 8 bits et l’écriture par fenêtre avec les commandes 2Ah, 2Bh et 2Ch.
- [AVR-Ada](https://sourceforge.net/p/avr-ada/wiki/Home/) pour la chaîne GNAT et le support des AVR 8 bits.
