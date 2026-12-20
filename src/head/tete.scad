// e-HobbyT — tête v0, maquette d'aspect (mm)
// z=0 : jonction des cônes ; avant = -Y ; haut = +Z.
// F5 pour l'assemblage ; F6 puis export STL pour une pièce.
/* [Sortie] */
part = "assembly"; // [assembly,upper,lower,screen,section]
/* [Coque] */
head_diameter = 170;
top_diameter = 115;
base_diameter = 88;
upper_height = 105;
lower_height = 95;
wall = 2.5;
neck_hole = 48;
/* [Ecrans factices] */
screen_angle = 12;  // angle de CHAQUE dalle avec le plan frontal
screen_gap = 3;     // entre bords intérieurs des deux plaquettes
active_width = 49.3;
active_height = 74.0;
// Encombrement de la maquette seulement, PAS celui des modules LCD
dummy_width = 52.3;
dummy_height = 78;
dummy_thickness = 2.6;
screen_z = 0;
// Position Y du plan d'appui des dalles à x=0, avant = -Y
seat_y = -44;
/* [Renfoncement facial] */
opening_half_width = 56;
opening_height = 84;
flare_half_width = 80;
flare_height = 116;
well_wall = 3.2;
/* [Ajustement des coques] */
collar_height = 4;
collar_clearance = 0.6; // radial, maquette sans vis
collar_wall = 2.5;
/* [Qualite] */
$fn = 160;

R = head_diameter/2;
Rt = top_diameter/2;
Rb = base_diameter/2;
H = upper_height+lower_height;
t = tan(screen_angle);
front_y = -head_diameter;
E = 0.05;

assert(R > Rt && R > Rb && Rb > wall);
assert(neck_hole < base_diameter-2*wall);
assert(opening_half_width > screen_gap/2+dummy_width*cos(screen_angle)+dummy_thickness*sin(screen_angle),
       "Ouverture trop etroite pour les dalles");
assert(opening_height > dummy_height, "Ouverture trop basse");
assert(screen_angle >= 0 && screen_angle < 35);
assert(abs(screen_z)+opening_height/2 < min(upper_height,lower_height));

function ru(z) = R+(Rt-R)*z/upper_height;
function rl(z) = R+(R-Rb)*z/lower_height;

module envelope() {
    rotate_extrude(convexity=6)
        polygon([[0,-lower_height],[Rb,-lower_height],[R,0],
                 [Rt,upper_height],[0,upper_height]]);
}

module inner_void() {
    rotate_extrude(convexity=6)
        polygon([[0,-lower_height+wall],[rl(-lower_height+wall)-wall,-lower_height+wall],
                 [R-wall,0],[ru(upper_height-wall)-wall,upper_height-wall],
                 [0,upper_height-wall]]);
}

// Un demi-volume de l'ouverture. Face arrière inclinée,
// bouche évasée vers l'avant pour dégager le champ de vision.
module wing(backW,backH,frontW,frontH,backY) {
    hull() {
        translate([0,backY,-backH/2])
            rotate([0,0,screen_angle])
                translate([0,-E,0])
                    cube([backW/cos(screen_angle),E,backH]);
        translate([0,front_y,-frontH/2]) cube([frontW,E,frontH]);
    }
}

module aperture(extra=0) {
    translate([0,0,screen_z])
        union() {
            wing(opening_half_width+extra, opening_height+2*extra,
                 flare_half_width+extra, flare_height+2*extra, seat_y+extra);
            mirror([1,0,0])
                wing(opening_half_width+extra, opening_height+2*extra,
                     flare_half_width+extra, flare_height+2*extra, seat_y+extra);
        }
}

// La paroi du puits facial reste solidaire de la coque.
// La surface d'appui est en V et la jonction passe derrière les dalles.
module shell_complete() {
    difference() {
        union() {
            difference() { envelope(); inner_void(); }
            intersection() { envelope(); aperture(well_wall); }
        }
        aperture();
        translate([0,0,-lower_height-E])
            cylinder(h=wall+2*E,d=neck_hole);
    }
}

module upper() {
    intersection() {
        shell_complete();
        translate([-2*R,-2*R,0]) cube([4*R,4*R,upper_height+E]);
    }
}

// Collerette partielle, à l'arrière ; l'avant est libre pour le puits.
module rear_collar() {
    bottom=-3;
    rbot=rl(bottom)-wall+1;
    rtop=ru(collar_height)-wall-collar_clearance;
    intersection() {
        difference() {
            translate([0,0,bottom])
                cylinder(h=collar_height-bottom,r1=rbot,r2=rtop);
            translate([0,0,bottom-E])
                cylinder(h=collar_height-bottom+2*E,
                         r1=rbot-collar_wall,r2=rtop-collar_wall);
        }
        translate([-2*R,3,bottom-E]) cube([4*R,2*R,collar_height-bottom+2*E]);
    }
}

module lower() {
    union() {
        intersection() {
            shell_complete();
            translate([-2*R,-2*R,-lower_height-E])
                cube([4*R,4*R,lower_height+E]);
        }
        rear_collar();
    }
}

module dummy() {
    // Une plaquette plate, à imprimer 2 fois.
    cube([dummy_width,dummy_height,dummy_thickness]);
}

// place le même rectangle de gauche et de droite, face vers -Y
module placed_screen(s) {
    translate([s*screen_gap/2,seat_y+t*screen_gap/2,screen_z])
        rotate([0,0,s*screen_angle])
            translate([s<0?-dummy_width:0,-dummy_thickness,-dummy_height/2])
                cube([dummy_width,dummy_thickness,dummy_height]);
}

module assembly() {
    color([0.89,0.89,0.86]) upper();
    color([0.82,0.83,0.81]) lower();
    for (s=[-1,1]) color([0.055,0.09,0.115]) placed_screen(s);
}

// Les pièces exportées sont orientées pour l'impression.
if (part=="upper") translate([0,0,upper_height]) rotate([180,0,0]) upper();
else if (part=="lower") translate([0,0,lower_height]) lower();
else if (part=="screen") dummy();
else if (part=="section") intersection() {
    assembly();
    translate([0,-2*R,-lower_height-E]) cube([2*R,4*R,H+2*E]);
}
else assembly();
