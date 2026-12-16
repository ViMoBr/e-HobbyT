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
// Crown fixed annular SUPPORT PLATE underneath the disk, with axle holes.
// This is not a continuous wall in the disk's swept plane. Axial pin locking,
// bearing pads, cover and plate bending checks are still to be designed.
module crown() {
    difference() {
        annulus(crown_r,22,crown_t);
        polar_array(roller_n) translate([roller_pitch_r,0,-0.1]) cylinder(d=roller_id+0.1,h=crown_t+0.2);
        polar_array(6) translate([support_bolt_r,0,-0.1]) cylinder(d=3.4,h=crown_t+0.2);
    }
}
module roller_set() {
    color("silver") polar_array(roller_n) translate([roller_pitch_r,0,0.5]) annulus(roller_od/2,roller_id/2,roller_t);
    color("gray") polar_array(roller_n) translate([roller_pitch_r,0,-crown_t-0.3]) cylinder(d=roller_id,h=crown_t+roller_t+0.8);
}
// Approximate output plate, bolt circle on pin centers.
module output_plate() {
    difference() {
        cylinder(r=24,h=output_plate_t);
        translate([0,0,-0.1]) cylinder(d=shaft_d+2,h=output_plate_t+0.2);
        polar_array(output_n) translate([output_r,0,-0.1]) cylinder(d=output_pin_d,h=output_plate_t+0.2);
    }
}
module output_rollers() { color("silver") polar_array(output_n) translate([output_r,0,0]) annulus(output_roller_od/2,output_pin_d/2,roller_t); }
// Input angle a in degrees. Output turns in opposite direction, -a/(N-1).
// Ring roller #0 on +X. Second side uses a+180 (eccentric orbit opposed).
// Output plate clocking must be adjusted at final common-yoke integration.
module gearbox(a=0) {
    color("lightgray",0.6) translate([0,0,-crown_t-0.3]) crown();
    roller_set();
    translate([ecc*cos(a),ecc*sin(a),0]) {
        rotate([0,0,-a/lobes]) color("steelblue") cycloid_disk();
        color("silver") annulus(ecc_bearing_od/2,ecc_bearing_id/2,ecc_bearing_t);
        // Eccentric journal and shaft contact mockup, not a validated torque connection.
        color("dimgray") difference() { cylinder(d=ecc_bearing_id,h=ecc_bearing_t);
            translate([-ecc*cos(a),-ecc*sin(a),-0.1]) cylinder(d=shaft_d,h=ecc_bearing_t+0.2); }
    }
    rotate([0,0,-a/lobes]) {
        translate([0,0,0.5]) output_rollers();
        color("gray") polar_array(output_n) translate([output_r,0,0.5]) cylinder(d=output_pin_d,h=cycloid_t+output_plate_t+0.5);
        color("gray") translate([0,0,cycloid_t+1]) output_plate();
    }
}
