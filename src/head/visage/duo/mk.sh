#!/bin/sh
set -eu
cd "$(dirname "$0")"
cote=${1:-gauche}
modele=${2:-exemples/repos.ehv}
case "$cote" in gauche|droite) ;; *) echo "Usage : sh mk.sh gauche|droite [profil.ehv]" >&2; exit 2;; esac
proj=$(pwd)
build="$proj/build/$cote"
bins="$proj/../avr-gnat"
mkdir -p "$build"
python3 charger.py "$modele" --ada "$cote" > "$build/profil.ads.tmp"
mv "$build/profil.ads.tmp" "$build/profil.ads"
cd "$build"
"$bins/avr-gnatmake" "-aI$build" "-aI$proj/src" "-aI$proj/../src" \
   "-aI$proj/../src/chips/atmega_328p" "-aI$proj/../src/boards/uno" \
   "-aI$bins/adainclude" -D./ -aO./ -a -v -gnat83 --RTS="$bins" \
   "$proj/src/uno_visage.adb" -cargs -O2 -mmcu=atmega328p \
   -largs --GCC="avr-gcc -mmcu=atmega328p" "-B$bins" -mmcu=atmega328p -Wl,-Map=visage.map
"$bins/avr-objcopy" -O ihex -R .eeprom uno_visage "$proj/visage_$cote.hex"
if [ -x "$bins/avr-size" ]; then
    "$bins/avr-size" uno_visage
elif command -v avr-size >/dev/null 2>&1; then
    avr-size uno_visage
fi
