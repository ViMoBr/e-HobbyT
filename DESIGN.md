# e-HobbyT · Note de conception initiale

**12 décembre 2026 · Révision 0.1 · Étude de principe**

## 1. Le volume à conserver

Prenons une cuisse équipée d’un servomoteur fixé sur sa face avant. Demain, on voudra peut-être déplacer ce moteur sur le bassin, faire descendre un câble jusqu’au genou et installer une cellule de mesure à la place du servo. Si cette opération oblige à refaire le fémur, la structure remplit mal son rôle expérimental.

On retient donc une ossature centrale, étroite, avec des faces accessibles. Le volume occupé par les muscles chez l’humain reste disponible pour les dispositifs rapportés. La première maquette devra rester assemblée et manipulable après dépose des moteurs et des capteurs. On l’essaiera sur établi, bassin ou segment supérieur soutenu. La station debout autonome et la marche relèvent d’étapes ultérieures.

### Repères de conception

| Projet | Idée retenue | Choix pour e-HobbyT |
|---|---|---|
| [Poppy](https://github.com/poppy-project/poppy-humanoid) | Modularité des membres | Garder les faces de montage accessibles et éviter les treillis périphériques dans le volume utile. |
| [InMoov](https://inmoov.fr/) | Fabrication amateur d’un grand humanoïde par éléments | Reporter les enveloppes anatomiques à une étape où l’implantation mécanique sera connue. |
| [Roboy](https://roboy.org/research/) | Séparation du squelette et des actionneurs, transmission par tendons | Permettre l’actionnement déporté. Pour la tête, viser une silhouette stylisée, expressive, avec une façade démontable et des capteurs accessibles. |

Ces références orientent la réflexion. Les géométries du dépôt sont originales.

## 2. Échelle et découpage

L’hypothèse de travail est un humanoïde d’environ 1,43 m. Les 350 mm de cuisse désignent la distance entre centres articulaires. L’échelle pourra évoluer après les premiers essais de masse et de rigidité. Les cotes de quincaillerie restent indépendantes de la stature.

| Grandeur | Valeur de départ | Statut |
|---|---:|---|
| Hanche–genou et genou–cheville | 350 mm chacun | Gabarit OpenSCAD |
| Section extérieure du corps d’os | 36 × 28 mm | Gabarit plein provisoire |
| Retrait du corps par rapport à chaque axe | 35 mm | Réserve d’étude des embouts |
| Épaules / bassin, largeurs indicatives | 370 / 240 mm | À définir avec les articulations |
| Bras / avant-bras | 265 / 210 mm | À vérifier en posture |
| Pied / hauteur de tête | 220 / 185 mm | Enveloppes indicatives |

Le corps droit mesure donc 350 − 2 × 35 = **280 mm**. Sur la Sidewinder X1, cela laisse peu de marge à plat dans 300 mm. Sur la Bambu Lab X1, on visera des sous-ensembles de moins de 240 mm par direction, dans un volume nominal de 256 mm de côté. Deux tronçons de 140 mm utiles et un manchon interne constituent une première piste commune. Vérifier la place du manchon, des vis et du câblage avant de choisir la coupe. Comparer la flèche et la masse à celles d’un témoin monobloc.

## 3. Contrat mécanique proposé

- **Repère.** Jambe tendue, origine au genou, X transversal, Y vers l’arrière, Z vers le haut. La flexion positive amène la cheville vers l’arrière. Les axes orange du dessin donnent les centres théoriques. Un mécanisme à roulement pourra s’en écarter.
- **Os.** Étudier une section creuse à angles arrondis, des faces planes et des renforts locaux. Une paroi de 2,4 mm est un point de départ à tester. Prévoir des entretoises aux boulons traversants pour éviter d’écraser la section.
- **Accessoires.** Deux rangées distantes de 20 mm, au pas longitudinal de 20 mm, centrées sur la face de 36 mm. Le gabarit comporte 14 stations. Les perçages de 3,4 mm pour M3 sont à étalonner. Préserver l’accès au tournevis et à l’écrou une fois les accessoires voisins installés.
- **Assemblages démontables.** Comparer écrous prisonniers et inserts pour les montages fréquents. Réserver M4 ou M5 aux premiers essais structurels selon les efforts. Les axes de pivot feront l’objet d’un choix distinct.
- **Cheminements.** Séparer les fils des tendons en mouvement. Prévoir des guides démontables, une boucle de câble à chaque articulation et un accès aux connecteurs sans dépose de l’os.
- **Interfaces d’extrémité.** Définir un plan d’appui, un centrage et une fixation commune aux variantes de genou. Le dessin actuel réserve le volume. Le choix du centrage et des perçages reste ouvert.

## 4. Articulations interchangeables

Imprimer le PLA et le TPU séparément. Immobiliser les parties souples par des mors démontables. Repérer au feutre la limite de serrage pour distinguer glissement et allongement. Arrondir les arêtes au contact des lames sur les futurs embouts.

| Variante | Principe | Mesure décisive |
|---|---|---|
| G0 · pivot de référence | Axe mécanique, butées et rappel TPU amovible | Jeu, frottement à vide et couple de rappel |
| G1 · lame | Lame TPU entre pièces rigides | Déplacement du centre apparent et dérive au repos |
| G2 · condyles | Surfaces rigides maintenues par ligaments TPU réglables | Stabilité latérale et maintien du contact pendant la flexion |
| G3 · lames croisées | Deux lames décalées latéralement définissent un pivot virtuel | Débattement sans contact parasite et rigidité transversale |

Commencer par E01 pour étudier le serrage et la flexion. Construire ensuite G0 afin de disposer d’une référence reproductible. Comparer G1 et G2 à entraxes identiques. Une lame souple peut convenir au rachis même si elle guide mal le genou.

## 5. Actionnement et mesure

Le premier entraînement envisagé est un servo de modélisme sur platine, avec tambour, câble et rappel élastique. Une deuxième platine pourra recevoir un antagoniste. Chaque ancrage devra être déplaçable sans modifier les os.

Le couple transmis dépend du bras de levier perpendiculaire à la ligne du câble. Pour 20 N et 25 mm, le couple idéal vaut 0,50 N·m. Si ce bras descend à 5 mm en fin de course, il tombe à 0,10 N·m. Relever le bras effectif à plusieurs angles avant de choisir le moteur. Ces valeurs illustrent la géométrie et ne constituent pas un dimensionnement.

Mesurer l’angle entre les deux os indépendamment de la commande moteur. Un repère visuel sur chaque segment et une caméra fixe suffisent pour commencer. Pour G0, prévoir ensuite un capteur coaxial. Pour G2, suivre deux repères par segment afin de mesurer aussi la translation.

## 6. Progression et critères de passage

1. **E01, éprouvette.** Obtenir une flexion répétable, documenter le glissement, le retour et l’état des trous. Voir la [fiche d’essai](doc/E01.md).
2. **Os seul.** Imprimer d’abord quelques stations de fixation. Monter deux accessoires voisins, les déposer séparément puis vérifier l’accès au câblage. Peser ensuite un os complet et relever sa flèche sous une charge connue.
3. **Genou passif.** Monter fémur et tibia sur banc. Vérifier le débattement, les butées et le maintien de l’assemblage sans moteur. Documenter les interférences en flexion.
4. **Jambe instrumentée.** Comparer les variantes sur un même mouvement lent. Consigner effort, angle aller-retour, masse et dérive. Examiner les pièces après chaque série.
5. **Extension du squelette.** Ajouter bassin, hanche à trois rotations, cheville à deux rotations et pied. Étudier ensuite rachis segmenté, thorax, épaules, coudes et avant-bras. Terminer les poignets par une interface libre. Les mains sont hors du premier périmètre.

## 7. Mémoire des décisions

Tenir à jour le [journal des essais](doc/essais.md). Lorsqu’une cote devient commune à plusieurs modules, la centraliser dans `src/parameters.scad`. Pour toute modification d’interface, noter ici la raison, les pièces devenues incompatibles et le numéro de l’essai qui motive la décision.

| Date | Décision | Motif |
|---|---|---|
| 2026-12-12 | Ossature centrale et équipements rapportés | Conserver le volume disponible autour des os. |
| 2026-12-12 | TPU démontable fabriqué séparément | Changer de souplesse ou remplacer une pièce usée sans refaire le support. |
| 2026-12-12 | Première étude limitée à une jambe et une éprouvette | Comparer les mécanismes avant de reproduire une interface sur tout le corps. |
