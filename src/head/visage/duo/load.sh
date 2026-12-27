#!/bin/sh
set -eu
cd "$(dirname "$0")"
case "${1:-}" in gauche|droite) ;; *) echo "Usage : sh load.sh gauche|droite /dev/ttyACM..." >&2; exit 2;; esac
port=${2:?Indiquer le port série}
hex="visage_$1.hex"
test -s "$hex" || { echo "Compiler avant le chargement." >&2; exit 1; }
exec ../avr-gnat/avrdude -v -p atmega328P -c arduino -b 115200 -P "$port" -U "flash:w:$hex:i"
