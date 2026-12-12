use <../common/grid.scad>

// Même motif de quatre vis par extrémité pour les deux matériaux.
module piece_e01(lame, prise, bande, portee, epaisseur, plaque, pas, trou) {
    assert(min(prise,bande)>pas+trou && pas>trou && trou>0);
    assert(min(portee,epaisseur,plaque)>0);
    l = lame ? 2*prise+portee : prise;
    h = lame ? epaisseur : plaque;
    difference() {
        translate([-l/2,-bande/2,0]) cube([l,bande,h]);
        for (x = lame ? [-(prise+portee)/2,(prise+portee)/2] : [0])
            translate([x,0,0]) grille(2,2,pas,trou,h);
    }
}
