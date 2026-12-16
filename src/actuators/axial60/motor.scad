// Modules use globals from parameters.scad included by caller.
// Local rotor: steel from z=0 to steel_t; magnets face +Z.
module annulus(ro,ri,h) {
    difference() { cylinder(r=ro,h=h); translate([0,0,-0.1]) cylinder(r=ri,h=h+0.2); }
}
module polar_array(n,phase=0) { for(i=[0:n-1]) rotate([0,0,phase+360*i/n]) children(); }
// Four integral ears outside the ring; machine from a single flat plate.
module mounting_ring(ro,ri,h) {
    difference() {
        union() {
            cylinder(r=ro,h=h);
            polar_array(mount_n,mount_phase) translate([support_bolt_r,0,0])
                cylinder(r=mount_boss_r,h=h);
        }
        translate([0,0,-0.1]) cylinder(r=ri,h=h+0.2);
    }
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
// Permanent insulating bobbin: bottom flange with hollow former, loose top flange.
// Both flanges have an outer radial tongue resting on the aluminium ring face.
// Assemble the two parts before winding; test epoxy joint and deburr edges.
module bobbin_flange_2d() {
    difference() {
        union() {
            coil_envelope(bobbin_lip);
            translate([coil_outline[1][0]-0.6,-bobbin_tab_w/2])
                square([bobbin_tab_end-coil_outline[1][0]+0.6,bobbin_tab_w]);
        }
        offset(delta=-bobbin_wall) polygon(coil_window);
        // Two lead exits through the tongue, outside rotor sweep; finish edges.
        for(y=[-1.1,1.1]) translate([30.3,y-0.45]) square([bobbin_tab_end-30.3+0.2,0.9]);
    }
}
module bobbin_flange() { linear_extrude(height=bobbin_flange_t) bobbin_flange_2d(); }
module bobbin_base() {
    union() {
        bobbin_flange();
        translate([0,0,bobbin_flange_t-0.01]) linear_extrude(height=coil_t+0.01)
            difference() { polygon(coil_window); offset(delta=-bobbin_wall) polygon(coil_window); }
    }
}
module bobbin() {
    color("ivory") {
        translate([0,0,-stator_t/2]) bobbin_base();
        translate([0,0,coil_t/2]) bobbin_flange();
    }
    coil();
}
module coils() { polar_array(coil_n) coil(); }
module bobbins() { polar_array(coil_n) bobbin(); }
// Single machined aluminium annulus, no metal inside the rotor sweep.
// 12 scallops receive outer winding ends, with electrically insulating resin.
// The two bobbin tongues straddle the ring. Four peripheral attachment holes.
// A single optional slit interrupts circumferential conduction, unless bridged
// by the housing/fasteners. Compare loss/no-load current before adopting it.
module support_ring(slit=support_slit) {
    difference() {
        mounting_ring(stator_r,support_inner,coil_t);
        polar_array(coil_n) translate([0,0,-0.1])
            linear_extrude(height=coil_t+0.2) coil_envelope(support_pocket_clear);
        polar_array(mount_n,mount_phase) translate([support_bolt_r,0,-0.1])
            cylinder(d=support_bolt_d,h=coil_t+0.2);
        if(slit) rotate([0,0,180/coil_n]) translate([support_inner-1,-support_slit_w/2,-0.1])
            cube([stator_r-support_inner+2,support_slit_w,coil_t+0.2]);
    }
}
module support() { color("silver") translate([0,0,-coil_t/2]) support_ring(); }
// OPTIONAL ventilation study only: separate back-face impeller envelope, no mounting
// nor overspeed validation. 7 swept channels, same phase as the central ports.
// Not a printable rotating part for service. Test at low speed behind guard only.
module impeller_vane_2d() {
    hull() { translate([15.8,0]) circle(r=0.6); translate([21,-2.5]) circle(r=0.6); }
    hull() { translate([21,-2.5]) circle(r=0.6); translate([28.7,-6]) circle(r=0.6); }
}
module impeller_study() { polar_array(vent_n) linear_extrude(height=1.5) impeller_vane_2d(); }
