#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p STL
openscad --hardwarnings --export-format binstl -o STL/coque_superieure.stl -D 'part="upper"' tete.scad
openscad --hardwarnings --export-format binstl -o STL/coque_inferieure.stl -D 'part="lower"' tete.scad
openscad --hardwarnings --export-format binstl -o STL/ecran_factice_x2.stl -D 'part="screen"' tete.scad
