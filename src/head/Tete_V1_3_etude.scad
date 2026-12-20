// e-HobbyT — tete V1.2 : integration du releve ecran / UNO.
// Enveloppe externe V1 de Vincent CONSERVEE.
// Les modules sont issus du relevé encombrement_ecran_UNO.scad.
// La coque reste un volume d'aspect plein : ne pas exporter la tete en STL.
// Les tests CSG ont ete realises pour les configurations suivantes :
// angle / ecart / face_y / screen_z (en degres et mm)
// 15 / 23 / -51 / -7 : interpenetration, debord et occultation vides.
// 10 / 18 / -48 / -7 : interpenetration et debord vides.
//  6 / 14 / -46 / -7 : interpenetration et debord vides.
// Tests hors visserie, chassis et epaisseur de coque; les fiches sont provisoires.
// Le support UNO est un prototype d'interface de fixation, pas encore le chassis.

/* [Vue] */
part = "assembly"; // [assembly,study,electronics,collision,collision_modules,outside,obstruction,cables_outside,support,support_pair]
// collision : interpenetration entre ensembles gauche/droite (support inclus)
// outside : volumes sortant de l'enveloppe V1, hors reserve cables
// obstruction : partie des surfaces actives masquee par la coque
// support : une platine UNO, orientee pour impression

/* [Silhouette V1] */
head_diameter = 170;
top_diameter = 115;
base_diameter = 88;
upper_height = 105;
lower_height = 95;

/* [Implantation LCD] */
active_width = 50;
active_height = 75;
screen_angle = 6;
screen_pitch = -3;
active_gap = 14; // ecart horizontal a mi-hauteur des surfaces actives
screen_z = -10;
face_y = -51; // sommet fictif du V de la face avant

/* [Releve de Vincent, dans son repere original] */
// X : largeur, Y : profondeur, Z : hauteur.
// Origine du modele d'origine : coin bas gauche du shield, face avant.
shield_size = [55,7,86];
active_origin = [2.5,0,8];
uno_origin = [0.5,7,25];
uno_size = [54,15,68];
dc_origin = [4,7,85];
dc_size = [9,11,14];
mounting_points = [[8,27],[37,27],[3,79],[51.5,78]];
mounting_hole_d = 3;
mounting_hole_y = 20;
// Face arriere du volume UNO : y = 22.
uno_rear = uno_origin[1]+uno_size[1];
// Reference de placement : centre de la surface active.
lcd_center = [active_origin[0]+active_width/2,0,active_origin[2]+active_height/2];

/* [Platine de fixation prototype] */
standoff_height = 4;
frame_thickness = 3;
boss_d = 7.5;
screw_clearance = 3.3;

/* [Reserves pour cables, provisoires] */
show_cables = true;
cable_height = 25;
// Le connecteur USB-C est a 25 mm du centre du DC, dans le volume UNO.
// Emplacement Y et encombrement des fiches non releves : a confirmer.
usb_center_x = dc_origin[0]+dc_size[0]/2+25;
usb_plug_width = 12;
usb_plug_depth = 10;
usb_plug_y = 8;
dc_plug_width = 14;
dc_plug_depth = 15;

/* [Ouverture V1] */
opening_margin = 2;
aperture_depth = 5;
flare_half_width = 100;
flare_height = 210;
$fn = 120;

R = head_diameter/2;
Rt = top_diameter/2;
Rb = base_diameter/2;
H = upper_height+lower_height;
t = tan(screen_angle);
front_y = -head_diameter;
E = 0.05;
opening_half_width = active_gap/2+active_width*cos(screen_angle)+opening_margin;
opening_height = active_height+2*opening_margin;
aperture_back_y = face_y+aperture_depth;

assert(screen_angle >= 0 && screen_angle < 45);
assert(active_gap >= 0);
assert(boss_d>screw_clearance);
assert(standoff_height>0 && frame_thickness>0);

// Formule indicative, coupe horizontale sans pitch.
echo("JEU ESTIME AU DOS UNO",active_gap-(uno_size[0]-active_width)*cos(screen_angle)
                         -2*uno_rear*sin(screen_angle));
echo("PCB: decalage en hauteur par rapport au LCD",
      uno_origin[2]+uno_size[2]/2-lcd_center[2]);

// ----- Geometrie exterieure du fichier V1 -----
module coque(alpha=1) {
      
    union(){
        
// "casque"
        color("SkyBlue",alpha) intersection() {
        translate([0,-15,-lower_height]) cylinder( H, 2.97*Rt, Rb, false);      
        rotate([-33, 0, 0 ]) translate([-2*R,-2*R,0]) color("SkyBlue",alpha) cube([4*R,4*R,H]);
        translate([0,-10,0]) cylinder( H, R+25, R, true );
      }
      
// "bas de tête" il faudra quelques fentes pour un ou deux hauts-parleurs
      color("white",alpha) intersection() {
        translate([0,0,-upper_height]) cylinder( H, Rb, 3*Rt, false);      
        rotate([-25, 0, 0 ]) translate([-2*R,-2*R,-H]) cube([4*R,4*R,H]);
        cylinder( H, R+8, R-14, true );
      }
 
// "oreilles" il faudra mettre des fentes pour les micros   
      color("white",alpha) translate([43,0,0]) rotate([0, 90, 0 ]) cylinder( 45, 55, 25, false );
      color("white",alpha) translate([-43,0,0]) rotate([0, -90, 0 ]) cylinder( 45, 55, 25, false );

// "orifices caméras"
      color("white",alpha) difference(){
        translate([-72,0,15]) rotate([90, 0, 0 ]) cylinder( 45, 9, 9, false );
        translate([-72,0,15]) rotate([90, 0, 0 ]) cylinder( 57, 3.5, 3.5, false );
      }
      color("white",alpha) difference(){
        translate([72,0,15]) rotate([90, 0, 0 ]) cylinder( 45, 9, 10, false );
        translate([72,0,15]) rotate([90, 0, 0 ]) cylinder( 57, 3.5, 3.5, false );
      }
      
    };

}



module wing(backW,backH,frontW,frontH,backY) {
    hull() {
        translate([-0.01,backY,-backH/2])
            rotate([0,0,screen_angle])
                translate([0,-E,0])
                    cube([backW/cos(screen_angle),E,backH]);
        translate([0,front_y,-frontH/2]) cube([frontW,E,frontH]);
    }
}

module ouverture(extra=0) {
    translate([0,0,screen_z])
        union() {
            wing(opening_half_width+extra, opening_height+2*extra,
                 flare_half_width+extra, flare_height+2*extra, aperture_back_y+extra);
            mirror([1,0,0])
                wing(opening_half_width+extra, opening_height+2*extra,
                     flare_half_width+extra, flare_height+2*extra, aperture_back_y+extra);
        }
}



// Deux modules identiques, non miroites; prises orientees vers le haut.
module at_screen(s) {
    translate([s*active_gap/2,face_y+t*active_gap/2,screen_z])
        rotate([screen_pitch,0,s*screen_angle])
            translate([s*active_width/2,0,0])
                translate(-lcd_center)
                    children();
}

module y_cylinder(x,z,y,h,d) {
    translate([x,y,z]) rotate([-90,0,0]) cylinder(h=h,d=d,$fn=48);
}

// Releve exact (les seuls trous declares dans le releve sont reproduits).
module shield() {
    difference() {
        cube(shield_size);
        translate(active_origin+[0,-0.01,0]) cube([active_width,1,active_height]);
    }
}
module active_surface() {
    translate(active_origin+[0,0.98,0])
        cube([active_width,0.02,active_height]);
}
module uno() {
    difference() {
        translate(uno_origin) cube(uno_size);
        for (p=mounting_points)
            y_cylinder(p[0],p[1],mounting_hole_y,5,mounting_hole_d);
    }
}
module dc_connector() {
    translate(dc_origin) cube(dc_size);
}

// Les volumes reserves a la manipulation des fiches ne sont pas un releve.
module cable_space() {
    dc_center=dc_origin[0]+dc_size[0]/2;
    translate([dc_center-dc_plug_width/2,dc_origin[1]-2,dc_origin[2]+dc_size[2]])
        cube([dc_plug_width,dc_plug_depth,cable_height]);
    translate([usb_center_x-usb_plug_width/2,usb_plug_y,uno_origin[2]+uno_size[2]])
        cube([usb_plug_width,usb_plug_depth,cable_height]);
}

// Cadre ajoure avec quatre bossages, au dos de l'UNO.
// Les vis M3 traversent les trous (jeu Ø3.3) et le cadre.
// Ecrous / fixation au chassis restent a definir apres essai de l'interface.
module support() {
    frame_y=uno_rear+standoff_height;
    // ordre autour du contour : bas gauche, bas droit, haut droit, haut gauche
    order=[0,1,3,2];
    difference() {
        union() {
            for(p=mounting_points)
                y_cylinder(p[0],p[1],uno_rear,
                           standoff_height+frame_thickness,boss_d);
            for (i=[0:3]) hull() {
                p=mounting_points[order[i]];
                q=mounting_points[order[(i+1)%4]];
                y_cylinder(p[0],p[1],frame_y,frame_thickness,boss_d);
                y_cylinder(q[0],q[1],frame_y,frame_thickness,boss_d);
            }
        }
        for (p=mounting_points)
            y_cylinder(p[0],p[1],uno_rear-E,
                       standoff_height+frame_thickness+2*E,screw_clearance);
    }
}

module stack_envelope(with_support=true) {
    union() {
        cube(shield_size);
        translate(uno_origin) cube(uno_size);
        dc_connector();
        if(with_support) support();
    }
}

module stack_visual(s,internal=true) {
    at_screen(s) {
        color(internal?"FireBrick":"DarkSlateGray") shield();
        color("DarkSlateGray") active_surface();
        if (internal) {
            color("RoyalBlue") uno();
            color("Black") dc_connector();
            color("Silver") support();
            if (show_cables) color([1,0.57,0.12,0.35]) cable_space();
        }
    }
}

module shell_visual(alpha=1) {
    difference() {
        coque(alpha);
        ouverture();
    }
// "nez" séparation écrans    
    color( "SkyBlue" ) translate([-7,-60, -15]) rotate([-10, 0, 0 ]) cube( [14, 14, 60], false );
    color( "White" ) translate([-7,-54, -65]) rotate([0, 0, 0 ]) cube( [14, 14, 50], false );

}

module overlap(with_support=true) {
    intersection() { at_screen(-1) stack_envelope(with_support); at_screen(1) stack_envelope(with_support); }
}
module outside() {
    difference() {
        union() { for (s=[-1,1]) at_screen(s) stack_envelope(); }
        coque();
    }
}
// Volumes provisoires des fiches / cables hors enveloppe.
module cables_outside() {
    difference() {
        union() { for(s=[-1,1]) at_screen(s) cable_space(); }
        coque();
    }
}
// Test strict sur le rectangle actif, en avant du plan LCD.
// Ne teste pas les angles de vision hors de l'axe frontal.
module obstruction() {
    intersection() {
        shell_visual();
        union() {
            for(s=[-1,1]) at_screen(s)
                translate(active_origin+[0,-0.1,0])
                    cube([active_width,1.08,active_height]);
        }
    }
}

module support_print() {
    // Surface plane du cadre sur le plateau ; bossages vers le haut.
    translate([0,0,uno_rear+standoff_height+frame_thickness])
        rotate([-90,0,0]) support();
}

if (part=="support") support_print();
else if (part=="support_pair") {
    for(s=[-1,1]) at_screen(s) support();
}
else if (part=="collision") color("Red") overlap();
else if (part=="collision_modules") color("Red") overlap(false);
else if (part=="cables_outside") color("Orange") cables_outside();
else if (part=="outside") color("Magenta") outside();
else if (part=="obstruction") color("Orange") obstruction();
else {
    if (part=="assembly") shell_visual();
    if (part=="study") shell_visual(0.20);
    for (s=[-1,1]) stack_visual(s,part!="assembly");
    if (part!="assembly") color("Red") overlap();
}
