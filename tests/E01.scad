include <../src/parameters.scad>
use <../src/joints/flexure.scad>

piece = "ensemble"; // [ensemble,lame,mors]
module element(lame) {
    piece_e01(lame,prise,bande,portee,epaisseur,plaque,pas,trou);
}
if (piece=="mors") element(false);
else if (piece=="lame") element(true);
else {
    assert(piece=="ensemble");
    color("Orange") element(true);
    for (s=[-1,1], z=[-plaque,epaisseur])
        translate([s*(prise+portee)/2,0,z])
            color("SteelBlue") element(false);
}
