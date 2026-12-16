// AXIAL60 - open this file in OpenSCAD 2021.01+.
// V0 is a packaging study, not a ready-to-run motor or gearbox.
include <parameters.scad>
include <motor.scad>
include <cycloid.scad>
/* [Display] */
piece = "assembly"; // [assembly,motor,rotor,cage,coil,support,winding_base,winding_flange,cycloid,crown,output,gearbox,impeller]
explode = 4;          // mm between groups
input_angle = 0;      // degrees, same world XY for both ends
show_gears = true;
show_impeller = false;
show_cage = true;
module motor_assembly(sep=0) {
    coils(); support();
    translate([0,0,-rotor_outer_z-sep]) rotor(false,show_cage);
    translate([0,0,rotor_outer_z+sep]) mirror([0,0,1]) rotor(true,show_cage);
    // Fast shaft envelope only; eccentric adapters and bearings are not designed.
    color("gray") translate([0,0,-rotor_outer_z-sep-gear_gap]) cylinder(d=shaft_d,h=2*(rotor_outer_z+sep+gear_gap));
    if(show_impeller) {
        color("silver") translate([0,0,rotor_outer_z+sep]) impeller_study();
        color("silver") translate([0,0,-rotor_outer_z-sep]) mirror([0,0,1]) impeller_study();
    }
}
module full_assembly() {
    motor_assembly(explode);
    if(show_gears) {
        g_z=rotor_outer_z+gear_gap+2*explode;
        translate([0,0,g_z]) gearbox(input_angle);
        // Reflection in Z, not rotation in XY, keeps world eccentric phase explicit.
        translate([0,0,-g_z]) mirror([0,0,1]) gearbox(input_angle+180);
    }
}
if(piece=="assembly") full_assembly();
else if(piece=="motor") motor_assembly(explode);
else if(piece=="rotor") rotor_plate();
else if(piece=="cage") magnet_cage();
else if(piece=="coil") coil();
else if(piece=="support") support_sector();
else if(piece=="winding_base") winding_base();
else if(piece=="winding_flange") winding_flange();
else if(piece=="cycloid") cycloid_disk();
else if(piece=="crown") crown();
else if(piece=="output") output_plate();
else if(piece=="gearbox") gearbox(input_angle);
else if(piece=="impeller") impeller_study();
else assert(false,str("Unknown piece: ",piece));
