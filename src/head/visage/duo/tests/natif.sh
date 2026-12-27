#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
base=$(pwd)
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
for cote in gauche droite; do
    for fichier in "$base"/exemples/*.ehv; do
        python3 "$base/charger.py" "$fichier" --ada "$cote" > "$dir/profil.ads"
        (cd "$dir" && gnatmake -f -q -gnat83 -gnato "-I$base/src" "$base/tests/essai.adb" && ./essai)
    done
done
echo "Noyau testé pour les deux côtés."
