# Phonémiseur français en Ada 83

Du texte français vers des phonèmes SAMPA, avec durées et mélodie.
Adaptation en Ada 83 du moteur de Cicero TTS 0.7.2 (Nicolas Pitre et
Stéphane Doyon, 2003-2008), sous GPL v2 comme l'original. Il tourne sur le
PC ou l'Orange Pi, pas sur l'Uno.

```sh
sudo apt install gnat make
make test
echo "Bonjour, je suis un robot." | ./ecrire_phonemes
echo "Bonjour, je suis un robot." | ./ecrire_pho > bonjour.pho
```

Lancer les programmes depuis ce dossier : ils y lisent `regles.fr`.

| Fichier | Rôle |
|---|---|
| `textes` | Lettres sur 8 bits, décodage UTF-8 ou Latin-1, typographie |
| `motifs` | Comparateur de contextes, avec retour arrière |
| `phonemiseur` | Chargement des règles, filtres, phonétisation, prosodie |
| `ecrire_phonemes` | Texte vers suite de phonèmes |
| `ecrire_pho` | Texte vers phonèmes, durées en ms et hauteurs en Hz |
| `verifier_regles` | Contrôle de non-régression sur `controle.fr` |
| `regles.fr`, `controle.fr` | Fichiers de Cicero, inchangés |

## Déroulement

1. Les 123 filtres développent nombres, abréviations et symboles.
2. À chaque position, la première des 371 règles qui convient est appliquée.
   Exemple : `(ba|com) [[ p ]] t ->` rend muet le p de « compter ».
3. La prosodie part de la durée propre à chaque phonème, puis la modifie
   selon la ponctuation et le nombre de voyelles du mot.

Pour corriger un mot, ajouter une règle avant la règle générale dans
`regles.fr`, ajouter le cas dans `controle.fr`, puis relancer `make test`.

## Limites

- Aucune analyse grammaticale : « ils content » est lu comme « content ».
- Une ligne d'entrée au-delà de 2000 octets est coupée, même dans un mot.
- Une lettre sans règle est ignorée ; `Lettres_Ignorees` en donne le compte.
- La norme Ada 83 limite Character à l'ASCII. Les accents supposent que
  Text_IO livre les octets 128 à 255, ce que fait GNAT. Cette hypothèse
  n'intervient que dans `Textes.Decoder`.
- Débit (115 %) et hauteur (115 Hz) sont des constantes de `ecrire_pho.adb`.
