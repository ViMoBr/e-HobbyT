// Original implementation of the roller-envelope construction.
// Roller's center locus in disk coordinates c(theta) = R*exp(i*theta)-e*exp(i*N*theta).
// Offset inwards by roller radius + radial profile clearance via unit normal.
function profile_c(t) = [roller_pitch_r*cos(t)-ecc*cos(roller_n*t), roller_pitch_r*sin(t)-ecc*sin(roller_n*t)];
function profile_d(t) = [-roller_pitch_r*sin(t)+ecc*roller_n*sin(roller_n*t),roller_pitch_r*cos(t)-ecc*roller_n*cos(roller_n*t)];
function profile_p(t) = let(c=profile_c(t),d=profile_d(t),rr=roller_od/2+profile_clear)
    c+rr*[-d[1],d[0]]/norm(d);
module cycloid_profile() { polygon([for(i=[0:profile_samples-1]) profile_p(360*i/profile_samples)]); }
module cycloid_disk() {
    difference() {
        linear_extrude(height=cycloid_t) cycloid_profile();
        translate([0,0,-0.1]) cylinder(d=ecc_bearing_od,h=cycloid_t+0.2);
        polar_array(output_n) translate([output_r,0,-0.1])
            cylinder(r=output_roller_od/2+ecc+output_clear,h=cycloid_t+0.2);
    }
}
// Conventional ring-pin carrier: two FIXED plates, one on each end of the pins.
// Pins engage peripheral lobes, optionally through sleeves/miniature bearings.
// Both plates have four common housing attachment points. The end plate's
// aperture clears the moving output flange. Fits and pin end locking are open.
module crown(cover=false) {
    difference() {
        mounting_ring(crown_r,cover?crown_cover_inner:22,crown_t);
        polar_array(roller_n) translate([roller_pitch_r,0,-0.1])
            cylinder(d=fixed_pin_d+0.1,h=crown_t+0.2);
        polar_array(mount_n,mount_phase) translate([support_bolt_r,0,-0.1])
            cylinder(d=support_bolt_d,h=crown_t+0.2);
    }
}
module ring_pins(extend=0) {
    // Fixed to chassis: base starts below cycloid, cover at cycloid_t+axial_clear.
    color("gray") polar_array(roller_n) translate([roller_pitch_r,0,-crown_t-axial_clear])
        cylinder(d=fixed_pin_d,h=2*crown_t+cycloid_t+2*axial_clear+extend);
    if(ring_rollers) color("silver") polar_array(roller_n)
        translate([roller_pitch_r,0,(cycloid_t-roller_t)/2])
            annulus(roller_od/2,roller_id/2,roller_t);
    else color("gray") polar_array(roller_n)
        translate([roller_pitch_r,0,-axial_clear])
            annulus(roller_od/2,roller_id/2,cycloid_t+2*axial_clear);
}
// Conventional slow carrier: pins fixed to plate, sleeves in oversized disk holes.
// Pin diameter and sleeve outer diameter are independent parameters.
module output_plate() {
    difference() {
        cylinder(r=output_plate_r,h=output_plate_t);
        translate([0,0,-0.1]) cylinder(d=shaft_d+2,h=output_plate_t+0.2);
        polar_array(output_n) translate([output_r,0,-0.1])
            cylinder(d=output_pin_d,h=output_plate_t+0.2);
    }
}
module output_rollers() { color("gold") polar_array(output_n)
    translate([output_r,0,(cycloid_t-roller_t)/2])
        annulus(output_roller_od/2,output_pin_d/2,roller_t); }
module output_carrier(show_plate=true) {
    // One rigid, concentric carrier: pins and plate turn together.
    color("darkgoldenrod") polar_array(output_n) translate([output_r,0,(cycloid_t-roller_t)/2])
        cylinder(d=output_pin_d,h=cycloid_t+axial_clear+output_plate_t-(cycloid_t-roller_t)/2);
    output_rollers();
    if(show_plate) color("darkorange") translate([0,0,cycloid_t+axial_clear]) output_plate();
}
module eccentric(a=0) {
    color("silver") annulus(ecc_bearing_od/2,ecc_bearing_id/2,ecc_bearing_t);
    // Journal envelope: fast shaft passes at world origin, not eccentric center.
    color("dimgray") difference() { cylinder(d=ecc_bearing_id,h=ecc_bearing_t);
        translate([-ecc*cos(a),-ecc*sin(a),-0.1]) cylinder(d=shaft_d,h=ecc_bearing_t+0.2); }
}
// Input angle a in degrees. Output rotation = -a/(N-1).
// sep adds visual separation only. At sep=0 the orange rollers lie inside the
// oversized holes of the blue orbiting disk, with gray ring pins on the outside.
module gearbox(a=0,sep=0,cover=true,show_plate=true) {
    color("dimgray") translate([0,0,-gear_gap]) cylinder(d=shaft_d,h=gear_gap+ecc_bearing_t);
    color("lightgray") translate([0,0,-crown_t-axial_clear-sep]) crown();
    translate([0,0,-sep]) ring_pins();
    translate([ecc*cos(a),ecc*sin(a),0]) {
        rotate([0,0,-a/lobes]) color("steelblue") cycloid_disk();
        eccentric(a);
    }
    if(cover) color("lightgray",0.8) translate([0,0,cycloid_t+axial_clear+sep]) crown(true);
    translate([0,0,2*sep]) rotate([0,0,-a/lobes]) output_carrier(show_plate);
}
