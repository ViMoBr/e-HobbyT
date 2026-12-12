use <../common/grid.scad>

// Gabarit plein. L'axe longitudinal est Z et les perçages suivent Y.
module gabarit_os(l, w, h, r, p, d) {
    utile = l-2*r;
    n = floor(utile/p);
    assert(n>=2 && w>p+d && p>d && h>0 && r>0);
    translate([0,0,l/2]) rotate([90,0,0]) translate([0,0,-h/2])
        difference() {
            translate([-w/2,-utile/2,0]) cube([w,utile,h]);
            grille(2,n,p,d,h);
        }
}
