// e-HobbyT — poulie commune aux quatre renvois des palans, V0.
// mm, degrés. Axe d'impression et d'assemblage Z. Essais manuels seuls.
/* [Pièce] */
piece = "assembly"; // [assembly,pulley,cheek]
upper = false; // inverse la chape pour un renvoi fixe supérieur
show_hardware = true;
/* [Poulie] */
working_d = 40;       // diamètre primitif au centre du câble
cord_d = 2;
groove_clear = 0.10;
lip = 1.20;
bearing_count = 1;    // [1,2]
width_single = 12;
width_double = 18;
/* [Roulements] */
bearing_od = 22;
bearing_id = 8;
bearing_w = 7;
seat_clearance = 0.15;  // diamètre du coupon déjà validé
relief_d = 18;        // dégage les flasques métalliques et la bague intérieure
entry_chamfer = 0.45;
double_recess = 0.20;
/* [Chape] */
cheek_t = 6;
cheek_r = 9;
side_gap = 1.50;
pin_clearance = 0.30;
anchor_pitch = 32;    // axe poulie -> axe d'attache
anchor_sleeve_d = 12;
/* [Hidden] */
$fn=144;
eps=.02;
R=working_d/2;
W=bearing_count==1 ? width_single : width_double;
H=W/2;
seat_r=(bearing_od+seat_clearance)/2;
relief_r=relief_d/2;
// One bearing is centred (two 2.5 mm recesses by default).
face_recess=bearing_count==1 ? (W-bearing_w)/2 : double_recess;
inner_shoulder=H-(bearing_w+double_recess);
cheek_inner=H+side_gap;
cheek_outer=cheek_inner+cheek_t;
spacer_h=face_recess+side_gap;
assert(bearing_count==1 || bearing_count==2);
assert(R-cord_d/2 > seat_r+3, "Wall between cable groove and bearing too thin.");
assert(face_recess>=0 && W>=(bearing_count==1?bearing_w+3:2*bearing_w+2));
assert(relief_d<bearing_od-2 && relief_d>bearing_id+4);
assert(anchor_pitch-anchor_sleeve_d/2 > R+lip+1);
assert(cheek_r>bearing_id/2+pin_clearance/2+3);
assert(piece=="assembly" || piece=="pulley" || piece=="cheek");

// Circular open groove, its floor at R-cord_d/2. At the nominal cord
// centreline the working diameter is 40 mm, not the flange diameter.
module wheel_blank(){
    ghalf=cord_d/2+groove_clear+0.35;
    assert(H>ghalf+lip+0.5);
    rotate_extrude(convexity=6)
        polygon([[0,-H],[R+lip,-H],[R+lip,-ghalf-lip],[R,-ghalf],
                 [R,ghalf],[R+lip,ghalf+lip],[R+lip,H],[0,H]]);
}
module bearing_void(){
    // Single bearing enters from the negative-Z face, seats on the
    // annular shoulder; opposite face has a Ø18 relief.
    if(bearing_count==1){
        rotate_extrude(convexity=6)
            polygon([[0,-H-eps],[seat_r+entry_chamfer,-H-eps],
                 [seat_r+entry_chamfer,-H],[seat_r,-H+entry_chamfer],
                 [seat_r,bearing_w/2],[relief_r,bearing_w/2],
                 [relief_r,H+eps],[0,H+eps]]);
    }else{
        rotate_extrude(convexity=6)
            polygon([[0,-H-eps],[seat_r+entry_chamfer,-H-eps],
                 [seat_r+entry_chamfer,-H],[seat_r,-H+entry_chamfer],
                 [seat_r,-inner_shoulder],[relief_r,-inner_shoulder],
                 [relief_r,inner_shoulder],[seat_r,inner_shoulder],
                 [seat_r,H-entry_chamfer],[seat_r+entry_chamfer,H],
                 [seat_r+entry_chamfer,H+eps],[0,H+eps]]);
    }
}
module pulley_centered(){
    difference(){
        wheel_blank();
        rotate_extrude(convexity=4) translate([R+groove_clear,0])
            circle(r=cord_d/2+groove_clear,$fn=48);
        bearing_void();
    }
}
// Two identical cheeks enclose the pulley without covering the groove.
// The close-to-vertical line of force joins the two Ø8 pins.
module cheek(){
    difference(){
        linear_extrude(cheek_t)
            hull(){circle(r=cheek_r,$fn=72);translate([0,-anchor_pitch]) circle(r=cheek_r,$fn=72);}
        for(y=[0,-anchor_pitch]) translate([0,y,-eps])
            cylinder(d=bearing_id+pin_clearance,h=cheek_t+2*eps,$fn=96);
    }
}
module bearing(){difference(){
    cylinder(d=bearing_od,h=bearing_w);
    translate([0,0,-eps]) cylinder(d=bearing_id,h=bearing_w+2*eps);
}}
module spacer(h,od=11.5){difference(){
    cylinder(d=od,h=h,$fn=72);
    translate([0,0,-eps]) cylinder(d=bearing_id+0.1,h=h+2*eps,$fn=72);
}}
module assembly(){
    rotate([0,0,upper?180:0]){
        color([.83,.58,.23]) pulley_centered();
        for(z=[-cheek_outer,cheek_inner]) color([.27,.48,.68]) translate([0,0,z]) cheek();
        if(show_hardware){
            color("silver"){
                if(bearing_count==1)translate([0,0,-bearing_w/2]) bearing();
                else for(z=[-H+face_recess,H-face_recess-bearing_w]) translate([0,0,z]) bearing();
                for(z=[-cheek_inner,H-face_recess]) translate([0,0,z])spacer(spacer_h);
                if(bearing_count==2)translate([0,0,-inner_shoulder])spacer(2*inner_shoulder);
                for(y=[0,-anchor_pitch])translate([0,y,-cheek_outer-3])cylinder(d=bearing_id,h=2*cheek_outer+6,$fn=72);
                translate([0,-anchor_pitch,-cheek_inner])spacer(2*cheek_inner,anchor_sleeve_d);
            }
        }
    }
}
echo(pulley_OD=2*(R+lip), pulley_width=W, seat_d=2*seat_r,
     chape_inner=2*cheek_inner, chape_outer=2*cheek_outer,
     bearing_count=bearing_count, spacer_length=spacer_h);
if(piece=="pulley") translate([0,0,H]) pulley_centered();
else if(piece=="cheek") cheek();
else assembly();
