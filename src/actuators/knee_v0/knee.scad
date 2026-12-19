// e-HobbyT – genou à palans antagonistes, V0 (mm, degrés).
// Repère local d'impression : axe Z, X vers l'arrière, Y vers le haut.
// Montage dans le repère du projet : (X,Y,Z)_projet = (Z,X,Y)_local.
// V0 : uniquement essais manuels à faible effort.
/* [Pièce] */
piece = "assembly"; // [assembly,knee_pulley,fork_cheek,tibia_link,fork_bridge]
flex_deg = 60; // [0:1:120]
show_reference = true;
/* [Poulie tibiale] */
working_r = 45;
cord_d = 2;
groove_clear = 0.10;
pulley_w = 36;
lip = 1.2;
/* [608ZZ et axe] */
bearing_od = 22;
bearing_id = 8;
bearing_w = 7;
seat_clearance = 0.15; // jeu diamétral validé sur le coupon du triple tambour
seat_recess = 0.20;
shaft_clearance = 0.30;
relief_d = 18;
through_d = 14;
/* [Fourche et interfaces] */
cheek_t = 8;
link_t = 6;
side_gap = 2;
fastener_d = 5.3;
mount_pitch = 20;
/* [Ancrage du câble court V0] */
anchor_phase = -150; // angle en extension ; à 60° l'ancre est en bas
anchor_r = 34;
anchor_pin_d = 8.3; // axe lisse acier Ø8, éventuellement douille lisse Ø12
anchor_window_w = 30;
anchor_window_h = 14;
anchor_window_inner = 25;
/* [Hidden] */
$fn=144;
eps=.02;
half_w = pulley_w/2;
seat_r=(bearing_od+seat_clearance)/2;
seat_depth=2*bearing_w+seat_recess;
inner_seat_z=half_w-seat_depth;
link_outer=half_w+link_t;
fork_inner=link_outer+side_gap;
fork_outer=fork_inner+cheek_t;
anchor_outer=working_r+lip+5;
assert(flex_deg>=0 && flex_deg<=120);
assert(inner_seat_z > (relief_d-through_d)/2);
assert(anchor_window_h<pulley_w-12);
assert(anchor_r-anchor_pin_d/2>anchor_window_inner);
assert(anchor_r+anchor_pin_d/2<working_r-cord_d/2-2);
assert(anchor_phase>=-180 && anchor_phase+120<=0);
assert(piece=="assembly" || piece=="knee_pulley" || piece=="fork_cheek" || piece=="tibia_link" || piece=="fork_bridge");

// Rotor d'une seule révolution (pas de faces jointives entre solides).
module rotor_blank(){
    ghalf=cord_d/2+groove_clear+0.3;
    rotate_extrude(convexity=6)
        polygon([[0,-half_w],[working_r+lip,-half_w],
                 [working_r+lip,-ghalf-lip],[working_r,-ghalf],
                 [working_r,ghalf],[working_r+lip,ghalf+lip],
                 [working_r+lip,half_w],[0,half_w]]);
}
module bearing_void(){
    rr=relief_d/2; tr=through_d/2; ch=.45;
    rotate_extrude(convexity=8)
        polygon([[0,-half_w-eps],[seat_r+ch,-half_w-eps],[seat_r+ch,-half_w],
          [seat_r,-half_w+ch],[seat_r,-inner_seat_z],[rr,-inner_seat_z],
          [tr,-inner_seat_z+(rr-tr)],[tr,inner_seat_z-(rr-tr)],
          [rr,inner_seat_z],[seat_r,inner_seat_z],[seat_r,half_w-ch],
          [seat_r+ch,half_w],[seat_r+ch,half_w+eps],[0,half_w+eps]]);
}
module link_pattern(h){
    for(x=[-mount_pitch/2,mount_pitch/2],y=[-16,-36])
        translate([x,y,-h/2-eps]) cylinder(d=fastener_d,h=h+2*eps);
}
// Poche ouverte de l'ancrage : axe acier transversal, deux joues
// robustes géométriquement. Pas de verrouillage définitif du Dyneema.
module anchor_window(){
    rotate([0,0,anchor_phase]){
        translate([anchor_window_inner,-anchor_window_w/2,-anchor_window_h/2])
            cube([anchor_outer-anchor_window_inner,anchor_window_w,anchor_window_h]);
        translate([anchor_r,0,-half_w-eps]) cylinder(d=anchor_pin_d,h=pulley_w+2*eps);
    }
}
module knee_pulley_centered(){
    difference(){
        rotor_blank();
        rotate_extrude(convexity=4) translate([working_r+groove_clear,0])
            circle(r=cord_d/2+groove_clear,$fn=48);
        bearing_void();
        link_pattern(pulley_w);
        anchor_window();
    }
}
// Flasque identique gauche/droite. 2 rangées de trous sur pas 20 mm.
module fork_cheek(){
    difference(){
        linear_extrude(cheek_t) hull(){
            circle(r=17);
            for(x=[-13,13],y=[36,98]) translate([x,y]) circle(r=4,$fn=48);
        }
        translate([0,0,-eps]) cylinder(d=bearing_id+shaft_clearance,h=cheek_t+2*eps);
        for(x=[-mount_pitch/2,mount_pitch/2],y=[36,56,76,96])
            translate([x,y,-eps]) cylinder(d=fastener_d,h=cheek_t+2*eps);
    }
}
// Patte tibiale courte (interface, pas le tibia définitif). 2 identiques.
module tibia_link(){
    difference(){
        linear_extrude(link_t) hull()
            for(x=[-13,13],y=[-16,-96]) translate([x,y]) circle(r=4,$fn=48);
        for(x=[-mount_pitch/2,mount_pitch/2],y=[-16,-36,-56,-76,-96])
            translate([x,y,-eps]) cylinder(d=fastener_d,h=link_t+2*eps);
    }
}
// Entretoise provisoire entre joues. Sert au montage sur établi et
// pourra être remplacée par une traverse du futur fémur.
module fork_bridge(){
    difference(){
        translate([-17,-16,0]) cube([34,32,2*fork_inner]);
        for(x=[-mount_pitch/2,mount_pitch/2],y=[-mount_pitch/2,mount_pitch/2])
            translate([x,y,-eps]) cylinder(d=fastener_d,h=2*fork_inner+2*eps);
    }
}
module bearing(){
    difference(){ cylinder(d=bearing_od,h=bearing_w); translate([0,0,-eps]) cylinder(d=bearing_id,h=bearing_w+2*eps); }
}
// Enveloppes de deux poulies mobiles, pas des pièces à exporter.
// Le câble U est raccordé à leurs AXES; les boucles de palan passent
// autour de leurs gorges (boucles non dessinées ici).
function polar(r,a)=[r*cos(a),r*sin(a),0];
module cord_line(a,b) { hull(){translate(a) sphere(d=cord_d,$fn=16); translate(b) sphere(d=cord_d,$fn=16);} }
module cord_arc(r,a,b) {
    rotate([0,0,a]) rotate_extrude(angle=b-a,convexity=3) translate([r,0]) circle(d=cord_d,$fn=20);
}
module reference_cable(){
    mid_y=115; shift=working_r*(flex_deg-60)*PI/180;
    yl=mid_y-shift; yr=mid_y+shift;
    a=anchor_phase+flex_deg;
    g=asin(anchor_window_w/(2*working_r));
    pr=6+cord_d/2; // enveloppe de la douille Ø12
    color([.15,.62,.34]){
        cord_arc(working_r,-180,a-g);
        cord_arc(working_r,a+g,0);
        // Bight de principe autour de la douille, PAS un verrou qualifié.
        rotate([0,0,a]){
            cord_line(polar(working_r,-g),[anchor_r,-pr,0]);
            cord_line(polar(working_r,g),[anchor_r,pr,0]);
            translate([anchor_r,0,0]) cord_arc(pr,90,270);
        }
        translate([-working_r,0,0]) rotate([-90,0,0]) cylinder(d=cord_d,h=yl,$fn=20);
        translate([working_r,0,0]) rotate([-90,0,0]) cylinder(d=cord_d,h=yr,$fn=20);
    }
    for(p=[[-working_r,yl],[working_r,yr]]){
        color([.6,.65,.7,.5]) translate([p[0],p[1],-5]) difference(){cylinder(d=30,h=10,$fn=72);translate([0,0,-eps])cylinder(d=8,h=10+2*eps);}
        color("silver") translate([p[0],p[1],-7]) cylinder(d=8,h=14,$fn=48);
    }
}
module assembly(){
    for(z=[-fork_outer,fork_inner]) color([.25,.48,.7]) translate([0,0,z]) fork_cheek();
    color([.35,.48,.62]) translate([0,86,-fork_inner]) fork_bridge();
    rotate([0,0,flex_deg]){
        color([.8,.57,.26]) knee_pulley_centered();
        for(z=[-link_outer,half_w]) color([.3,.57,.70]) translate([0,0,z]) tibia_link();
        for(z=[-inner_seat_z-2*bearing_w,-inner_seat_z-bearing_w,inner_seat_z,inner_seat_z+bearing_w])
            color("silver") translate([0,0,z]) bearing();
        color("silver") rotate([0,0,anchor_phase]) translate([anchor_r,0,-half_w-1]) cylinder(d=8,h=pulley_w+2);
        color([.6,.6,.65]) rotate([0,0,anchor_phase]) translate([anchor_r,0,-anchor_window_h/2])
            difference(){cylinder(d=12,h=anchor_window_h); translate([0,0,-eps]) cylinder(d=8.1,h=anchor_window_h+2*eps);}
    }
    color([.45,.46,.48]) translate([0,0,-fork_outer-6]) cylinder(d=8,h=2*fork_outer+12);
    if(show_reference) reference_cable();
}
if(piece=="knee_pulley") translate([0,0,half_w]) knee_pulley_centered();
else if(piece=="fork_cheek") fork_cheek();
else if(piece=="tibia_link") tibia_link();
else if(piece=="fork_bridge") fork_bridge();
else assembly();
