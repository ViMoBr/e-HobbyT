# AXIAL60 — note de conception V1

16 décembre 2026. Document de travail ; cotes en mm sauf mention contraire.

## 1. Objectifs et hypothèses

Rotor Ø60, actionneur sans fer au stator, deux étages cycloïdaux **en parallèle**, non en série. Les sorties lentes sont destinées à être solidarisées par une fourche ou un tambour à définir, de sorte que chacune porte environ la moitié du couple si le système est correctement calé et rigide. Alternative : un réducteur à deux disques voisins, en cas de difficulté d'équilibrage ou d'assemblage. Le stator et les porte-axes périphériques sont fixes.

| Paramètre | Cible V1 | Statut |
|---|---:|---|
| Puissance utile | 100 W après réduction | À mesurer ; hypothèse plus exigeante que 100 W moteur seul |
| Régime maximal sortie | 750 tr/min | Objectif, pas régime garanti sous charge |
| Couple de pointe sortie | 5 Nm | Transitoire, non simultané avec 750 tr/min |
| Couple permanent provisoire | 1–1,5 Nm | Objectif thermique à qualifier |
| Réduction | 10:1 (11 rouleaux / 10 lobes) | Comparer 8:1 si pertes excessives à 7 500 tr/min |
| Rendement transmission | 0,80 | Hypothèse, varie fortement avec charge et vitesse |
| Alimentation | 36 V nominal | Hypothèse ; 24 V possible avec autre bobinage |
| Enveloppe indicative | Ø72 (75,6 aux oreilles) × ~55 mm | Hors fourche, carter final, électronique ; non cotée définitive |

P = T*2*pi*n/60. À 750 tr/min, 100 W donnent 1,273 Nm. À 5 Nm, 100 W donnent 191 tr/min. 5 Nm à 750 tr/min demanderaient 393 W. Pour 100 W utiles à 750 tr/min et 80 % de rendement : 125 W mécaniques moteur, 7 500 tr/min et 0,159 Nm. Pour 5 Nm utiles au même rendement supposé (en mouvement) : 0,625 Nm moteur. Le rendement ne s'applique pas au blocage, où les pertes sont principalement électriques. La puissance en sortie ne définit pas la durée soutenable du couple.

## 2. Moteur : géométrie et variante allégée

Z = axe moteur ; stator centré en Z=0. Bobinage trapézoïdal (cuivre et résine : 5 mm), deux flasques isolants permanents de 0,5 mm, épaisseur totale stator 6 mm. Air mécanique nominal de 0,5 mm par face ; distance entre faces d’aimants 7 mm au lieu de 6 mm en V0. Rotor : 14 aimants NdFeB 12 × 6 × 4, aimantés dans les 4 mm, rayon moyen 22, polarité alternée N/S sur chaque disque ; deux polarités opposées se font face à la même azimut. Les aimants rectangulaires ne sont pas un optimum électromagnétique mais sont plus faciles à approvisionner. Les couleurs du modèle identifient la polarité visible côté stator, pas un matériau différent.

Culasse en acier doux de 3 mm d'épaisseur. La version pleine sert de référence. **Conserver le chemin de retour du flux entre aimants voisins : aucune découpe dans la couronne active r=16 à 30 mm** avant analyse magnétique. La version ventilée conserve le moyeu et comporte sept fenêtres oblongues symétriques (outil rayon 1,5 mm) uniquement en zone intérieure, r=8,8 à 14,6 mm. Elles enlèvent environ 2,5 g par disque ; le gain est modestement placé près de l'axe et ne justifie pas à lui seul un affaiblissement du rotor. Ne pas chercher à ajourer la culasse sous les aimants sans FEA et vérification de flexion/contraintes.

La variante `impeller_study` dispose sept aubes courbées sur la face arrière, en cohérence avec un flux centrifuge centre -> périphérie. C'est un tracé de recherche, pas une roue fixable. Les ouvertures centrales alimenteraient les passages entre les deux faces du stator et/ou un petit plénum. Prévoir des entrées d'air axiales, des sorties radiales libres et un chemin qui ne mélange pas poussières de réducteur et cuivre. Les deux couronnes des réducteurs risquent d'obstruer le trajet : concevoir des passages et des séparations dans le carter fixe. Comparer à une ventilation stationnaire indépendante et mesurer le débit, l'échauffement, le bruit et la consommation à vide. La ventilation par rotor ne refroidit pas au blocage ou à basse vitesse.

### Retenue et rigidité

`magnet_cage()` représente seulement la place disponible pour un dispositif non magnétique de rétention. Les nervures internes sont minces : la géométrie n'est pas qualifiée et **ne doit pas être utilisée comme pièce tournante en l'état**. Un dispositif mécanique non magnétique correctement ancré doit retenir chaque aimant radialement et axialement, indépendamment de la colle. À 7 500 tr/min un aimant de ~2,16 g au rayon de 22 mm subit environ 29 N vers l'extérieur ; le dimensionnement doit prévoir marges, fatigue, température, chocs et vitesse d'essai. Ne pas percer/usiner les aimants. Examiner un anneau extérieur ou des butées individuelles usinées en matériau adapté ; éviter les grandes boucles conductrices près du champ. L'attraction entre les rotors (ordre 100–300 N, à mesurer) joue aussi sur la flexion des disques et les paliers. Garder la culasse plane ; vérifier jeu axial, empilage de tolérances et faux-rond au comparateur, et mesurer la flèche sous effort avant de réduire l'entrefer.

Les trois petits trous au moyeu du modèle sont des réserves de liaison ; ni vis, ni serrage, ni clavette ne sont dimensionnés. Étudier une liaison positive entre axe rapide, moyeux et culasses. L'arbre du modèle est une enveloppe de Ø8. Assurer un guidage radial et axial du rotor indépendant du jeu des réducteurs. Éviter qu'un effort dû à l'excentrique modifie l'entrefer.

## 3. Stator sans fer, support aluminium

12 bobines de section trapézoïdale, ouvertes au centre, 4 par phase. Comparer d'abord un bobinage de 20 tours par bobine, cuivre 0,35 mm² (ou plusieurs fils fins isolés en parallèle de section totale équivalente), avec facteur de remplissage mesuré. Les têtes des bobines dépassent légèrement la zone active et transfèrent leur chaleur au support fixe.

**Support V1 : une seule couronne en aluminium 6061/6082**, rayon intérieur 30,2, rayon extérieur 36, épaisseur 5, quatre oreilles à 45°, 135°, 225°, 315°, avec trous 3,4 au rayon 33,3 et bossages de rayon 4,5. Les douze empreintes pratiquées dans le bord interne de la couronne reçoivent les têtes des bobines (jeu nominal 0,15 pour isolation et résine thermoconductrice). Aluminium hors du rayon de balayage des rotors, mais champ de fuite non nul : mesurer le courant à vide et l'échauffement avec la couronne continue, puis avec la variante à fente radiale `support_slit=true` (1 mm entre deux bobines). Éviter de refermer cette fente électriquement par le carter ou les fixations. Les secteurs séparés de la V0 sont abandonnés pour simplifier la fabrication. L'assemblage est plus rigide et la chaleur peut se diffuser dans toute la couronne ; quatre attaches conduisent vers le bâti/dissipateur. Vérifier la conductance, l'isolation électrique des bobines et les interfaces de montage. Les trous M3 et bossages ne constituent pas une validation structurelle.

**Carcasse isolante permanente** : `bobbin_base` (flasque inférieur 0,5 mm et tube trapézoïdal creux de paroi 0,5 mm), `bobbin_flange` (flasque supérieur 0,5 mm collé sur le tube). Les deux flasques comportent une languette radiale jusqu'à 32,5 mm, qui chevauche le support aluminium sur ses deux faces, et deux passages pour les fils. Les carcasses s'insèrent radialement vers l'extérieur dans les découpes de la couronne ; elles sont immobilisées par résine/colle isolante thermique et par les languettes axiales. Monter le flasque supérieur sur le tube avant bobinage, utiliser un mandrin extérieur de manipulation si nécessaire, vérifier isolation et arêtes avant de poser le fil émaillé. Pas de démoulage des bobines ; l'isolant reste dans le moteur. Pour les premières maquettes, utiliser PLA/PETG uniquement sur établi froid et sans rotation ; pour le moteur en charge, qualifier un matériau isolant résistant à la température, à la résine et aux contraintes de bobinage (aucune classe thermique FDM supposée). Les parois fines de 0,5 mm sont un point de départ à éprouver, non une épaisseur garantie imprimable/rigide.

Mesurer le volume de cuivre, le taux de remplissage et la hauteur des trois premières bobines. La carcasse prend 1 mm de place axiale supplémentaire à largeur de cuivre inchangée. À distance d'aimants accrue, l'induction et la constante de couple peuvent diminuer : comparer des flasques plus fins ou un autre empilage après mesure réelle de Bz, sans réduire les jeux mécaniques au hasard.

### Pré-estimation électrique

Calcul de comparaison V0 maintenu avec B1 crête supposée 0,45 T (non confirmée pour la séparation de 7 mm en V1), kw effectif supposé 0,85, N=20, quatre bobines série par phase, p=7, rayon actif 16 à 28 mm. Approximation du flux fondamental lié par phase : lambda = B1*(r_ext²-r_int²)/p*kw*80 = 2,308 mWb-tour. Kt = (3/2)*p*lambda*sqrt(2) = 0,0343 Nm/A efficace phase. 45 mm par tour -> 3,6 m de cuivre/phase -> R20 ~0,18 ohm/phase, masse cuivre ~34 g. À 7 500 tr/min : 875 Hz, FCEM ligne-ligne efficace à vide ~15,5 V ; un bus 24 V laisse peu de marge pour chute résistive et réactance. 36 V est retenu provisoirement.

| Couple sortie estimé | Courant phase efficace | Joule cuivre à froid |
|---:|---:|---:|
| 1 Nm | 3,65 A | 7,2 W |
| 1,27 Nm | 4,63 A | 11,6 W |
| 5 Nm | 18,24 A | 179,6 W |

Le courant efficace désigne une sinusoïde par phase, non le courant d'alimentation DC. À basse vitesse, même si la puissance mécanique est faible, le cuivre chauffe. Les 5 Nm ne constituent pas une consigne d'essai soutenue : limiter le courant et intégrer une sonde au stator ; dériver la durée admissible de mesures thermiques. À 100 W utiles, avec les hypothèses ci-dessus, la transmission dissiperait ~25 W et le cuivre ~12 W ; compter également les pertes supplémentaires cuivre/aimants/acier/variateur. Ne pas présumer que le refroidissement est acquis.

Repérage bobines 0..11 suivant l'angle croissant XY, angles électriques 7*angle mécanique. Un schéma candidat, pour des bobines toutes bobinées dans le même sens, est A+, A−, C−, C+, B+, B−, A−, A+, C+, C−, B−, B+. Le signe signifie inversion des deux fils de la bobine. Vérifier chaque FCEM et la somme par phase à basse vitesse avec les rotors montés ; choisir l'ordre de phases et la convention de mesure seulement après ce contrôle. Ne pas connecter ce modèle au contrôleur sans mesure de courant, inductance et FCEM. Préférer commande FOC avec capteur de position rapide (et mesure de position de sortie pour articulation), régulation adaptée à faible inductance ; fréquence PWM à définir sur mesure.

## 4. Transmission cycloïdale

Chaque côté : 11 rouleaux sur cercle Ø54 (enveloppe rouleau Ø6/axe Ø3/largeur 5), disque 10 lobes, e=0,7, jeu radial nominal 0,15. Disque épaisseur 6, cinq trous pour rouleaux lents au rayon 18 (Ø nominal trou 7,7), roulement central candidat 6901 (12 × 24 × 6). Vérifier références réelles, ajustements, vitesse, charges radiales/axiales, fatigue, marge de température et durée de vie. Le roulement 6901 permet en principe une bague excentrique autour d'un axe de 8 mm ; il resterait une paroi géométrique minimale de 1,3 mm, **non validée en résistance**. Prévoir un moyeu excentrique métallique distinct, pas un roulement monté de travers sur l'arbre. Il n'y a pas de logement de roulement ni de tolérance d'ajustement définitifs dans V1.

Le profil est obtenu comme enveloppe des rouleaux fixes, dans le référentiel d'un disque orbitant. Pour N rouleaux, rayon R, excentricité e et paramètre t :

```
c(t) = (R cos(t) - e cos(Nt), R sin(t) - e sin(Nt))
d(t) = c'(t)
p(t) = c(t) + (rayon_rouleau + jeu) * (-d_y, d_x) / ||d||
```

Le disque translate de e*(cos(a),sin(a)) et pivote de −a/(N−1), où a est l'angle d'entrée. Le script `check.py` duplique indépendamment la formule et vérifie par parcours de 73 orientations que chaque rouleau reste à distance positive du profil, le plus proche restant au jeu prévu. Le jeu radial de profil n'est pas le jeu angulaire de sortie mesurable. Les ligaments géométriques les plus faibles mesurés sont ~1,3 mm (entre trou de sortie et contour) et ~2,15 mm (entre trou et alésage central) ; ils imposent un calcul de résistance avant de retenir un matériau définitif. Vérifier profil, dépouille, flexion du disque, contraintes de contact, pincement des rouleaux et tolérances d'usinage/impression. Les trous de sortie comportent le dégagement de l'orbite. Le champ de vitesses de sortie est modélisé en miroir axial et non en rotation XY.

Mécanisme classique, rendu explicite en V1 : deux platines annulaires **fixes** portent les onze piliers périphériques ; leurs rouleaux engrènent avec le contour du disque bleu. Avec `ring_rollers=false` (défaut), les piliers sont des entretoises Ø6 serrées entre les deux plaques par des axes traversants Ø3. `ring_rollers=true` remplace ces entretoises par des manchons/rouleaux Ø6 sur les mêmes axes Ø3, sans changer le profil ni les perçages des plaques ; comparer les frottements au banc lent. Le modèle fixe n’est pas présumé apte à la vitesse maximale. Le plateau de sortie orange est coaxial, et ses cinq axes portent les rouleaux dorés Ø6 qui traversent chacun un trou Ø7,7 de la roue cycloïdale. Les centres des trous décrivent l'orbite e=0,7 autour des axes de sortie, tandis que le plateau et les axes tournent ensemble suivant −a/10. Diamètre de trou = diamètre de rouleau + 2e + 2jeu radial (6 + 1,4 + 0,3 = 7,7). Le contrôle numérique vérifie à 73 positions que les rouleaux restent dans les trous ; ceci ne prédit ni le jeu angulaire sous charge ni la répartition des efforts. Afficher `piece="gearbox"`, `gear_explode=0`, `show_fixed_cover=false`, `show_output_plate=false` pour examiner le mécanisme assemblé, puis `gear_explode=5` pour voir les composants séparés.

La plaque fixe supérieure (alésage Ø49,4) entoure sans contact le plateau de sortie (Ø48), jeu radial de 0,7. Les piliers traversent les deux supports fixes et les entraxes des quatre attaches correspondent à ceux de la couronne du stator. Le maintien axial des rouleaux, le guidage du plateau lent, les ajustements et blocages des axes, entretoises, lubrification et carter restent à dimensionner. Les plateaux lents ne sont pas encore reliés : le calage angulaire gauche/droite doit être ajusté au montage d'une fourche commune sans précharge parasite. Si la charge n'est pas partagée, reprendre les calculs pour une seule transmission supportant tout le couple.

À e=0,7 mm et T_m=0,625 Nm, effort tangentiel idéal 446 N par excentrique si répartition égale. La charge réelle, dont la composante radiale, peut être bien supérieure. À 5 Nm utiles, au rayon 18 mm, effort tangentiel total ~278 N côté sortie. Le faible rapport rend possible l'usage de rouleaux standards, mais leur nombre effectivement en charge n'est pas connu.

### Équilibrage

Le déphasage des excentriques à 180° annule idéalement les efforts centrifuges résultants mais laisse un couple transversal si les deux plans sont éloignés. Avec une masse orbitante de 20 g, e=0,7 mm, 7 500 tr/min, force ~8,6 N par côté et moment de ~0,26 Nm avec 30 mm d'écart : à 125 Hz. Prévoir un contrepoids local à chaque joue et mesurer la masse orbitante complète, y compris excentrique, bague et roulement. Équilibrer chaque rotor nu, puis avec aimants/excentrique et enfin l'ensemble dans deux plans. Ne pas créer de trous de correction arbitraires dans la couronne active ou affaiblir un moyeu. Les contrepoids seront définis sur la base de mesures, pas de cotes arbitraires V1.

## 5. Fabriquer avec les équipements disponibles

| Pièce | Première méthode | Suite possible |
|---|---|---|
| Carcasses isolantes permanentes, témoins dimensionnels, carter de montage non rotatif | H2D ou Sidewinder X1, impression FDM | Ajuster les jeux avec des éprouvettes, pas avec des pièces en rotation à pleine vitesse |
| Disque cycloïdal / couronne / plateau lent | Maquette FDM statique puis banc lent, axes métal et rouleaux réels | Makera Z1 : aluminium ou polymère technique usinable pour tester la géométrie, puis matériau de frottement/tenue à choisir selon essais |
| Couronne thermique monobloc à quatre attaches | Makera Z1, aluminium | Usinage 2,5D, rayons d'outil et ébavurage ; définir bridage et tolérances |
| Culasses | Flans d'acier doux plats et découpés à façon, plans de contour très simples | Z1 uniquement si fabricant/outillage/expérience permettent un essai acier sûr ; éviter l'acier si doute |
| Fixations et axes | Vis, entretoises, axes rectifiés et roulements du commerce | Réduire les variantes, pas la tenue mécanique |
| Ventilation et retenue | Gabarits et essais statiques séparés | Réalisation non magnétique qualifiée ; pas de roue imprimée non qualifiée à 7 500 tr/min |

La Z1 est annoncée pour l'aluminium et les autres non-ferreux ; la documentation Makera avertit que les ferreux sont plus difficiles et déconseillés sans expérience ([fiche officielle](https://global.makera.com/en-gb/products/makera-z1-desktop-cnc)). Les flans acier ne nécessitent aucune pièce industrielle complexe : découpe plane ordinaire par prestataire ou méthode compatible avec l'atelier. Ne pas confondre résolution de rendu STL et précision réelle ; préférer DXF 2D (à générer dans une prochaine version) pour usiner les contours plats, avec compensation de rayon dans le CAM. Pas de G-code avant choix réel des outils et bridages. Les tests FDM servent au contrôle de géométrie, pas à démontrer l'aptitude à la fatigue ou l'usage chargé à haute vitesse.

## 6. Campagne d'essais et critères de passage

| Banc | Mesures | Condition avant suite |
|---|---|---|
| A0 : une bobine sur carcasse permanente | 20 tours, encombrement, masse, R20, isolation, fixation, thermocouple | Trois bobines reproductibles ; montage dans couronne isolée électriquement |
| A1 : circuit magnétique immobilisé | Bz en fonction de r/azimut/z, force d'attraction, flèche, entrefer ; comparaison culasse pleine/ventilée | Couronne non saturée, jeu garanti sous effort, induction mesurée exploitable |
| B0 : moteur seul à faible régime | FCEM de chaque bobine, phase/signes, résistance, inductance, courant à vide, couple/A | Champ et Kt compatibles, commande et protection validées |
| B1 : moteur sur banc instrumenté | P_in DC, couple/vitesse, vibration, température cuivre, débit/bruit si variantes de ventilation | Rétention, confinement et équilibrage qualifiés avant augmentation graduelle de vitesse ; courbes réelles |
| C0 : un réducteur lent | Jeu, frottements, calage, couple à la main, usure, assemblage | Pas de collision, guidage et réversibilité acceptables |
| C1 : double réducteur séparé du moteur axial | Rendement par charge/vitesse, partage couple, température, vibration | Valider transmission avec moteur d'essai ; pas de pleine vitesse sans qualification |
| D : ensemble | Courbes couple/vitesse, courant, rendement, températures, contrôle de force, endurance | 100 W utiles et 750 tr/min à démontrer, 5 Nm en transitoire borné et mesuré |

Tous les essais de rotation doivent être à distance et confinés dans un carter protecteur dimensionné pour les pièces éjectables, avec arrêt d'urgence, limitation de courant et de vitesse, arrêt automatique en cas d'échauffement ou vibration. Commencer sans aimants, puis à basse vitesse selon une procédure de montage empêchant le pincement par attraction. Ne pas poursuivre si le faux-rond, les jeux ou la tenue sont inconnus. Prévoir également limitation mécanique/électrique de force sur les tendons (500 N théoriques à 5 Nm sur un rayon de 10 mm) et protection contre rupture/projection de câble ; ne pas essayer sur un humain ni sur le robot avant qualification du banc.

## 7. Références et prochaines décisions

- W. Roozing et G. Roozing, *3D-printable low-reduction cycloidal gearing for robotics*, 2022 : [article](https://ris.utwente.nl/ws/portalfiles/portal/295490006/3D_printable_low_reduction_cycloidal_gearing_for_robotics.pdf), [dépôt](https://github.com/geez0x1/2022-cycloidal-drive). Prototype 104 mm, 11:1, deux disques à 180°, rouleaux sur roulements. Inspiration de principe, pas de reprise de leurs fichiers. À vérifier : licences respectives avant toute intégration de code/CAO externe.
- *Design and Analysis of Coreless Axial Flux Permanent Magnet Machine with Novel Composite Structure Coils*, Energies 2022, 15, 5162 : [article](https://psecommunity.org/wp-content/plugins/wpor/includes/file/2302/LAPSE-2023.11794-1v1.pdf), exemple 200 W, Ø100, 3 000 tr/min. Ce n'est pas une validation du Ø60.
- [Elmer FEM](https://github.com/ElmerCSC/elmerfem) pour un futur modèle magnétostatique 3D ; mesurer avant de figer les matériaux ou la géométrie.

Décisions ouvertes : référence exacte et grade des aimants ; conception du maintien mécanique ; acier et épaisseur utile ; carcasses et fils effectivement disponibles ; conduction thermique de la couronne vers les fixations ; palier central et moyeu excentrique ; axes et roulements périphériques ; contrepoids ; synchronisation des sorties lentes et liaison au tambour ; carter fixe, circulation de l'air et interface du squelette. Aucun fichier tiers, aucune licence nouvelle imposée au dépôt.
