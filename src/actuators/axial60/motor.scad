// Modules use globals from parameters.scad included by caller.
// Local rotor: steel from z=0 to steel_t; magnets face +Z.
module annulus(ro,ri,h) {
    difference() { cylinder(r=ro,h=h); translate([0,0,-0.1]) cylinder(r=ri,h=h+0.2); }
}
module polar_array(n,phase=0) { for(i=[0:n-1]) rotate([0,0,phase+360*i/n]) children(); }
module annular_sector(ro,ri,a,h) {
    linear_extrude(height=h)
        polygon(concat([for(i=[0:40]) [ro*cos(-a/2+a*i/40),ro*sin(-a/2+a*i/40)]],
                       [for(i=[40:-1:0]) [ri*cos(-a/2+a*i/40),ri*sin(-a/2+a*i/40)]]));
}
module magnet_outline(extra=0) {
    translate([mag_r,0]) square([mag_l+2*extra,mag_w+2*extra],center=true);
}
module hub_holes(h) {
    translate([0,0,-0.1]) cylinder(d=shaft_d,h=h+0.2);
    // positions for comparison mockup; not a validated torque-transmitting joint
    polar_array(3,30) translate([6.1,0,-0.1]) cylinder(d=2.2,h=h+0.2);
}
module rotor_plate(relief=vented) {
    difference() {
        cylinder(r=rotor_r,h=steel_t);
        hub_holes(steel_t);
        if(relief) polar_array(vent_n,180/vent_n)
            translate([0,0,-0.1]) hull() {
                translate([vent_r1,0,0]) cylinder(r=vent_tool_r,h=steel_t+0.2);
                translate([vent_r2,0,0]) cylinder(r=vent_tool_r,h=steel_t+0.2);
            }
    }
}
module magnets(reverse=false) {
    for(i=[0:mag_n-1]) rotate([0,0,i*360/mag_n])
        color((i+(reverse?1:0))%2==0?"firebrick":"royalblue")
        translate([0,0,steel_t]) linear_extrude(height=mag_t) magnet_outline();
}
// Clearance mockup only. G10/FR4 etc. attachment and stress NOT validated.
// No steel removed under the active magnetic annulus.
module magnet_cage() {
    difference() {
        annulus(rotor_r,15,retainer_t);
        polar_array(mag_n) translate([0,0,-0.1])
            linear_extrude(height=retainer_t+0.2) magnet_outline(retainer_clearance);
    }
}
module rotor(reverse=false, cage=true) {
    color("dimgray") rotor_plate();
    magnets(reverse);
    if(cage) color("khaki",0.8) translate([0,0,steel_t]) magnet_cage();
}
module coil_2d() { difference() { polygon(coil_outline); polygon(coil_window); } }
module coil_envelope(extra=0) { offset(delta=extra) polygon(coil_outline); }
module coil() { color("peru") linear_extrude(height=coil_t,center=true) coil_2d(); }
module coils() { polar_array(coil_n) coil(); }
// Segmented heat spreader in aluminium; do not electrically bridge all sectors.
// A thin electrically insulating, thermally conductive bond fills pocket clearance.
module support_sector() {
    difference() {
        annular_sector(stator_r,support_inner,360/coil_n-support_gap_deg,coil_t);
        translate([0,0,-0.1]) linear_extrude(height=coil_t+0.2) coil_envelope(0.2);
        translate([support_bolt_r,0,-0.1]) cylinder(d=support_bolt_d,h=coil_t+0.2);
    }
}
module support() { color("silver") polar_array(coil_n) translate([0,0,-coil_t/2]) support_sector(); }
// Simple two-piece winding tool: reusable lower flange with mandrel, loose upper flange.
// Geometry allows manual winding; wire lead routing, release and screw clamping to test.
module winding_flange() {
    difference() {
        linear_extrude(height=2) offset(delta=2) polygon(coil_outline);
        translate([22,0,-0.1]) cylinder(d=2.7,h=2.2);
        translate([30.5,0,-0.1]) cube([4,1.5,2.2],center=false);
    }
}
module winding_base() {
    difference() {
        union() { winding_flange(); translate([0,0,2]) linear_extrude(height=coil_t) offset(delta=-0.15) polygon(coil_window); }
        translate([22,0,-0.1]) cylinder(d=2.7,h=coil_t+2.2);
    }
}
// OPTIONAL ventilation study only: separate back-face impeller envelope, no mounting
// nor overspeed validation. 7 swept channels, same phase as the central ports.
// Not a printable rotating part for service. Test at low speed behind guard only.
module impeller_vane_2d() {
    hull() { translate([15.8,0]) circle(r=0.6); translate([21,-2.5]) circle(r=0.6); }
    hull() { translate([21,-2.5]) circle(r=0.6); translate([28.7,-6]) circle(r=0.6); }
}
module impeller_study() { polar_array(vent_n) linear_extrude(height=1.5) impeller_vane_2d(); }
