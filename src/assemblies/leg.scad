include <../parameters.scad>
use <../bones/long_bone.scad>

// X transversal, Y vers l'arrière, Z vers le haut.
module repere() {
    color("DarkOrange") rotate([0,90,0]) cylinder(d=10,h=largeur+22,center=true);
}
module segment(l) {
    color("LightSteelBlue")
        gabarit_os(l,largeur,profondeur,reserve,pas,trou);
    translate([0,0,l]) repere();
}
assert(flexion>=0 && flexion<=120);
repere();
segment(femur);
rotate([180+flexion,0,0]) segment(tibia);
