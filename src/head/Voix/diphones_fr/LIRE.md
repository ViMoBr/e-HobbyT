# e-HobbyT · Les vingt premières prises

Les vingt TextGrid correspondent aux WAV de la [révision 0f1b7f7](https://github.com/ViMoBr/e-HobbyT/tree/0f1b7f7e674ff51c35d87940b37b4e3920941033/src/head/Voix/prises).
Les repères sont proposés à la milliseconde près après inspection des formes d’onde et des spectrogrammes. Les transitions phonétiques progressives restent approximatives. Le début de la fermeture des occlusives initiales est conventionnel, puisqu’il se confond avec le silence initial. Pour « oumou », les deux frontières du /m/ sont particulièrement incertaines.

## Écouter sans installer de logiciel

Ouvrir reperes.html dans Firefox ou Chromium après décompression. Les extraits sont inclus. Les boutons au-dessus du graphe permettent d’écouter la prise ou ses diphones. Les traits verts sont les coupes, les traits jaunes les limites des sons et les traits roses le relâchement des occlusives. La hauteur du son baisse pendant l’écoute ralentie. Le temps affiché reste celui du fichier d’origine.

Pour corriger, cliquer sur un repère puis utiliser les flèches du clavier ou déplacer le trait. Exporter le TextGrid de la prise avant de fermer la page. Copier le fichier téléchargé dans prises/ en conservant le nom exact. La page conserve les corrections dans l’onglet ouvert et ne relit pas les exports. Elle montre les enregistrements de cette version uniquement.

## Utilisation avec l’atelier

Copier les fichiers prises/*.TextGrid à côté des WAV de même nom dans le dossier prises/ de diphones_fr. Sauvegarder les éventuelles annotations existantes avant remplacement. Si un fichier de temps comme apa.txt existe, l’atelier le lit en priorité. Le déplacer ailleurs pour utiliser apa.TextGrid. Les WAV originaux restent inchangés.

Depuis diphones_fr, exécuter

```sh
python3 atelier.py api kukupapi
```

Le bilan attendu est de 20 prises annotées et 41 diphones distincts. Les 75 candidats sont dans sorties/index.tsv après calcul. index_initial.tsv est une copie de contrôle. Les avertissements de niveau sont attendus. Pour les 60 essais d’écoute à l’aveugle, exécuter python3 campagne.py dans le même dossier.

Avec Praat, ouvrir le WAV et son TextGrid, sélectionner les deux objets puis utiliser « View & Edit ». Conserver un seul niveau de points nommé reperes et, pour cet atelier, sauvegarder au format texte long. Les temps des TextGrid sont en secondes. Le tableau reperes.tsv les donne en millisecondes.

## Comparaisons audio

Le dossier essais contient « api » et « Coucou papi » en trois versions. Commencer à volume modéré.

- raccord.wav utilise les fragments du locuteur à 48 kHz, avec atténuation générale et fondus de 1,5 ms de part et d’autre des changements de prise. Cette écoute sert à juger les coupes.
- 5ms.wav et 25ms.wav sont les sorties de l’atelier à 8 kHz, avec excitation à 125 Hz pour les sons voisés. Les TSV correspondants contiennent les paramètres. Le pas de 25 ms est celui du Nano. Les deux rendus ont été calculés sur PC.
- Dans « api », le /p/ se relâche vers 293 ms et le /i/ démarre vers 303 ms sur la séquence assemblée. À 25 ms, les centres voisins sont à 287,5 et 312,5 ms. Aucun ne capture ce bref relâchement. À 5 ms, deux centres le capturent. Conserver les annotations réelles même si un futur traitement doit réserver une trame au relâchement.

## Qualité des prises

Les 20 fichiers sont en PCM 16 bits mono à 48 kHz et durent 3 s. Le tableau indique la part des échantillons égaux à −32768 ou +32767 entre le premier et le dernier repère, et la plus longue suite au même seuil. Les valeurs sont calculées sur les originaux. Les quatre prises les plus touchées sont umu, utu, ama, usu. Pour une base définitive, baisser le gain de capture avant la conversion, viser des crêtes vers −12 à −6 dBFS et contrôler une prise. Réduire le volume après coup ne rétablit pas les crêtes perdues. De nouvelles prises demandent de nouveaux repères.
