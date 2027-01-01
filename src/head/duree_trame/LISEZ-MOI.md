# Durée de trame réglable

`Voix/` se superpose à `src/head/Voix` de la branche axial60-v0. Quatre
fichiers existants sont concernés, dont `voix.ads` inchangé. Le dossier
`avr/` est nouveau : Makefile, `system.ads`, essais et `voix.hex` à jour.
`duree_trame.patch` contient les mêmes modifications des trois fichiers, à
appliquer par `git apply` depuis la racine du dépôt.

```sh
cd src/head/Voix/avr
make flash-hex PORT=/dev/ttyUSB0          # ou BAUD_FLASH=57600 en plus
cd ../diphones_fr
python3 atelier.py --durees api            # calcul seul, sorties/api_var.wav
python3 atelier.py --durees --port /dev/ttyUSB0 api
```

Sans `--durees`, tout reste comme avant, sur l'ancien ou le nouveau micrologiciel.

## Protocole

- Purge `254, 0, ...` : réponse `R`, trames d'origine à 14 octets utiles.
- Purge `254, 1, 0, ...` : réponse `E`, puis chaque trame audio porte un
  quinzième octet utile, sa durée en échantillons de 125 us (1 à 255,
  0 vaut 200). La somme de contrôle suit. Les commandes 254 et 255 gardent
  leur longueur d'origine.
- L'ancien micrologiciel répond `R` à cette purge : `parler.py` le signale
  et n'envoie rien d'autre.

## Liaison USB

Une trame occupe 4 à 9 ms de liaison, et l'émetteur attend l'accusé avant
la suivante. La file de sept trames absorbe les rafales courtes. Selon le
calcul, il n'y a pas de rupture si l'aller-retour USB reste sous 4 ms ;
il y en a à 8 ms pour certains mots et à 16 ms pour tous.
Les puces FTDI attendent 16 ms par défaut. Si le fichier suivant existe,
la puce est une FTDI, et cette commande ramène l'attente à 1 ms :

```sh
echo 1 | sudo tee /sys/bus/usb-serial/devices/ttyUSB0/latency_timer
```

Une rupture est toujours signalée par « sous-alimentation de la file ».
