# Un œil sur un UNO R3

**Premier essai autonome.** Le programme utilise un seul shield ILI9488 parallèle 8 bits et rejoue une séquence dès la mise sous tension. Il n’attend aucun message série. Les paramètres de référence sont ceux de l’œil initial du [générateur 2.2](../visage.html).

![Huit poses du modèle entier, agrandies trois fois](apercu.png)

Aperçu calculé par simulation des formules entières. La compilation AVR et l’essai sur le matériel restent à valider.

## 1. Vérifier la carte

Le pilote suit le brochage relevé sur le shield ILI9488 parallèle 8 bits du projet, monté sur un UNO R3 à ATmega328P de 16 MHz. [Brochage officiel de l’UNO R3](https://docs.arduino.cc/resources/datasheets/A000066-datasheet.pdf).

| Signal du shield | Broche UNO | Bit AVR |
|---|---|---|
| LCD_D0, LCD_D1 | D8, D9 | PB0, PB1 |
| LCD_D2 à LCD_D7 | D2 à D7 | PD2 à PD7 |
| CD_RD, CD_WR, CD_RS, CD_CS, CD_RST | A0, A1, A2, A3, A4 | PC0 à PC4 |
| SD_SS maintenu à 1 | D10 | PB2 |
| SD_DI, SD_DO, SD_SCK laissés en entrée côté UNO | D11, D12, D13 | PB3, PB4, PB5 |
| Mesure du temps de dessin | A5 (D19/SCL) | PC5 |

Pour ce premier essai, laisser le logement SD vide. Le tactile n’est pas utilisé. Le programme utilise Timer 1 sans interruption et laisse D0 et D1 disponibles.

## 2. Vérifier le dessin sur le PC

Depuis la racine du dépôt, avec GNAT natif et GNU Make :

```sh
cd src/head/visage/uno
make check
xdg-open host/oeil.ppm
```

`make check` commence par contrôler la syntaxe et la sémantique du pilote sur PC avec `-gnat83 -gnatc`. Cette étape n’exécute aucun accès aux registres.

[Le test](test_oeil.adb) vérifie la symétrie des contours, le dégagement des bords de la fenêtre, la réduction progressive de l’ouverture et la fermeture complète pour les 31 inclinaisons et les 101 taux de fermeture des deux côtés. Il vérifie aussi le centre de la pupille, le reflet et des poses extrêmes. Le fichier PPM de 80 × 64 montre le regard au repos.

## 3. Compiler et charger

Dans le même répertoire, utiliser un `avr-gcc` disposant du frontal Ada, des fichiers de support GNAT, du démarrage AVR et des outils binutils AVR. Le paquet GCC AVR limité au C/C++ ne suffit pas. Le [Makefile](Makefile) utilise `-gnat83` pour le pilote, le dessin et le test. Il sépare les fichiers du PC et de la cible.

```sh
make
# Vérifier le port de la carte avant de remplacer son programme.
make flash PORT=/dev/ttyACM0
```

Le résultat attendu est `build/oeil.hex`. Le chargement emploie avrdude et le chargeur d’amorçage UNO à 115200 bit/s. Adapter `PORT` et, au besoin, `BAUD`. Le préfixe des outils se règle avec `make AVR=/chemin/vers/bin/avr-`. La variable `RTSFLAGS` accepte les options de recherche du runtime de l’installation AVR-Ada.

L’édition de liens utilise le démarrage standard AVR et le symbole GNAT `_ada_essai_oeil` comme point d’entrée `main`. Les unités de bibliothèque n’ont pas d’initialisation dynamique. Cette construction sans lieur Ada vise ce programme autonome, sans tâche ni exception. Réexaminer ce choix si les dépendances évoluent.

## 4. Observer et mesurer

Le fond couleur peau apparaît d’abord. L’œil regarde devant lui, à gauche, à droite, puis vers le haut avec une pupille élargie. Il cligne, regarde vers le bas, change d’inclinaison deux fois et revient au centre avant de cligner à nouveau. Chaque regard dure environ 700 ms. Le cycle se répète.

- La constante `Face` de [essai_oeil.adb](essai_oeil.adb) vaut `Gauche` pour la dalle à gauche de l’observateur. Passer à `Droite` pour l’autre carte. Le décalage du regard garde le même signe.
- L’orientation portrait est réglée par `Orientation` (MADCTL). Pour une rotation de 180°, essayer 16#88# au lieu de 16#48#. Si le rouge et le bleu sont intervertis, changer le bit 3.
- A5 reste à 1 pendant le calcul et l’écriture d’une pose. Mesurer la largeur d’une impulsion à l’oscilloscope ou à l’analyseur logique. À 20 ms par dessin, il tient environ quatre intervalles dans les 80 ms de fermeture. Les attentes entre poses sont hors impulsion. A5 et la broche SCL de l’UNO R3 sont reliées. Si cette ligne est utilisée ailleurs, mettre la constante `Sonde` à `False` avant compilation pour laisser A5 en entrée.
- Si l’écran reste blanc, vérifier le modèle du contrôleur, le brochage et l’activité d’A5 et CD_WR. L’initialisation suppose les réglages électriques par défaut du module. Il n’y a pas de détection automatique.
- Vérifier que la pupille disparaît totalement quand l’œil se ferme et qu’aucune traînée ne reste après déplacement du regard.

## Comment fonctionne le dessin

[oeil.ads](oeil.ads) définit les cinq variations utiles et les sept teintes. [oeil.adb](oeil.adb) ne dépend d’aucun paquetage matériel. Il emploie le sous-ensemble Ada 83 et des entiers. Le pilote utilise un tableau de huit booléens avec `pragma Pack` pour le port C. Sur AVR, le premier élément correspond au bit de poids faible. Une copie en RAM conserve les niveaux des signaux, y compris A5. Chaque octet déclenche deux écritures complètes sur le port, WR bas puis WR haut.

Les données sont des entiers de 0 à 255 sur huit bits. Le reste de la division par quatre isole les deux bits destinés au port B. Le compteur de Timer 1 est lu en deux octets. La fonction `Ecoule` tient compte du passage de 65 535 à zéro. Les intervalles mesurés doivent rester inférieurs à un tour de compteur, soit 1,048576 s.

Pour le matériel, `System'To_Address` et `pragma Volatile` restent propres au support GNAT utilisé en mode Ada 83. Vérifier la représentation des ports sur la cible avant tout changement de compilateur.

Pour le modèle fourni, les deux paupières ont les mêmes abscisses de contrôle. Les constantes correspondent à une échelle de 4/3 et à huit unités par pixel. Les abscisses de la paupière gauche vont de 37 à 592, avec les deux contrôles à 101 et 528. Les ordonnées des poignées hautes varient de −320 à +28 et de +28 à +156 pendant la fermeture. À 100 %, les deux cubiques coïncident. Une subdivision en 16 segments permet de calculer les ordonnées par colonne. Cette spécialisation devra être revue pour charger des références arbitraires.

Le cœur utilise deux tableaux de 80 ordonnées et une ligne de 80 indices, soit 240 octets si chaque composante occupe un octet. La palette du pilote convertit chaque indice en deux octets RGB565 à l’écriture. Une pose transmet 10 240 octets de pixels. Mesurer la SRAM statique et la pile séparément. Le programme n’efface jamais la fenêtre avant de la redessiner.

Les couleurs opaques, le reflet et le contour entier approchent les transparences et l’anticrénelage du navigateur. Les deux coins s’arrêtent aux colonnes utiles. Le clignement vise 80 ms de fermeture, un maintien de 40 ms après le dessin fermé et 140 ms de réouverture. Le temps de dessin impose la cadence réelle. Les clignements sont déterministes pour faciliter les mesures.

[ATmega328P, registres et Timer 1](https://www.microchip.com/content/dam/mchp/documents/MCU08/ProductDocuments/DataSheets/ATmega48A-PA-88A-PA-168A-PA-328-P-DS-DS40002061B.pdf) · [ILI9488, interface 8080 et commandes](https://www.lcdwiki.com/res/MSP3520/ILI9488%20Data%20Sheet.pdf)
