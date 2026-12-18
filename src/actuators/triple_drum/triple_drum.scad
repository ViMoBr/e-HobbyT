// e-HobbyT — triple drum V0, geometric prototype for 608ZZ bearings.
// Units: mm, degrees. Print drive drum down, axis vertical.
// All working diameters refer to the centreline of the loaded cord.
// Not a qualified load-bearing component.
/* [Drive drum] */
drive_d = 100;
drive_cord_d = 1.5;
drive_grooves = 5;
drive_pitch = 2.0;

/* [Differential hoist] */
large_d = 70;
small_d = 50;
hoist_cord_d = 2.0;
hoist_pitch = 2.5;
hoist_turns = 5;
large_hand = 1;    // [1: right-handed, -1: left-handed]
small_hand = -1;   // [1: right-handed, -1: left-handed]
large_phase = 0;
small_phase = 0;

/* [Bearings and axle] */
bearing_od = 22;
bearing_width = 7;
bearing_seat_clearance = 0.15;  // diametral; tune with fit coupon
bearing_recess = 0.10;
bearing_entry_chamfer = 0.45;
shaft_d = 8;
through_d = 14;  // fixed axle clearance, not a bearing seat
relief_d = 18;   // clears the inner ring and leaves outer-ring shoulder

/* [Printing] */
groove_clearance = 0.10; // radial clearance, root stays at nominal cord radius
flange_lip = 1.2;
flange_flat = 0.9;
end_margin = 3.6;
piece = "drum";  // [drum: full part, fit_coupon: bearing test ring]
segments_per_turn = 144;
groove_segments = 16;

/* [Hidden] */
$fn = segments_per_turn;
eps = 0.02;
drive_h = 2*end_margin + (drive_grooves-1)*drive_pitch;
hoist_h = 2*end_margin + hoist_turns*hoist_pitch;
large_z = drive_h;
small_z = drive_h+hoist_h;
total_h = drive_h+2*hoist_h;
seat_r = (bearing_od+bearing_seat_clearance)/2;
seat_h = bearing_width+bearing_recess;
through_r = through_d/2;
relief_r = relief_d/2;
relief_h = relief_r-through_r;
flange_run = flange_flat+flange_lip;

assert(drive_d>large_d && large_d>small_d);
assert(drive_grooves>=1 && drive_grooves==floor(drive_grooves));
assert(hoist_turns>=1 && hoist_turns==floor(hoist_turns));
assert(abs(large_hand)==1 && abs(small_hand)==1);
assert(drive_pitch>drive_cord_d+2*groove_clearance);
assert(hoist_pitch>hoist_cord_d+2*groove_clearance);
assert(end_margin>flange_run+max(drive_cord_d,hoist_cord_d)/2+groove_clearance,
       "Cord groove must not cut the end flange.");
assert(shaft_d<through_d && through_d<relief_d && relief_d<bearing_od);
assert(bearing_od/2-relief_r>=1.5, "Bearing outer-ring shoulder too narrow.");
assert(2*(seat_h+relief_h)<total_h);
assert(segments_per_turn>=72 && groove_segments>=12);
assert(piece=="drum" || piece=="fit_coupon");

// Revolved section: lands at nominal cable-centre radius; 45 deg flange
// transitions avoid wide horizontal overhangs.
function section_profile(r,h,z) =
    [[r+flange_lip,z],[r+flange_lip,z+flange_flat],
     [r,z+flange_run],[r,z+h-flange_run],
     [r+flange_lip,z+h-flange_flat],[r+flange_lip,z+h]];

module body() {
    // One revolved profile, not three solids with coplanar interfaces.
    rotate_extrude(convexity=8)
        polygon(concat([[0,0]],
            section_profile(drive_d/2,drive_h,0),
            section_profile(large_d/2,hoist_h,large_z),
            section_profile(small_d/2,hoist_h,small_z),
            [[0,total_h]]));
}

// Circular cord groove. Cutter centre is offset by groove_clearance
// so the root radius is precisely R-cord_d/2. Rounded, open profile.
module circular_groove(R,z,d) {
    rotate_extrude(convexity=4)
        translate([R+groove_clearance,z])
            circle(r=d/2+groove_clearance,$fn=groove_segments*2);
}

// Closed triangular mesh of a helical tool swept through a radial/axial
// circle. (Radial/axial section, not normal to the tangent; pitch angle is
// small for these drums.) Caps at both ends; one mesh per drum.
function idx(i,j,m) = i*m+(j%m);
function winding(f,hand) = hand>0 ? f : [for(k=[len(f)-1:-1:0]) f[k]];
module helix_groove(R,z,d,pitch,turns,hand,phase=0) {
    n=ceil(turns*segments_per_turn);
    m=groove_segments;
    q=d/2+groove_clearance;
    pts=[for(i=[0:n],j=[0:m-1])
        let(a=phase+hand*360*turns*i/n,
            b=360*j/m,
            r=R+groove_clearance+q*cos(b))
        [r*cos(a),r*sin(a),z+turns*pitch*i/n+q*sin(b)]];
    // Clockwise faces as seen from outside (OpenSCAD convention).
    side=[for(i=[0:n-1],j=[0:m-1]) each [
        winding([idx(i,j,m),idx(i,j+1,m),idx(i+1,j+1,m)],hand),
        winding([idx(i,j,m),idx(i+1,j+1,m),idx(i+1,j,m)],hand)]];
    caps=[winding([for(j=[m-1:-1:0]) idx(0,j,m)],hand),
          winding([for(j=[0:m-1]) idx(n,j,m)],hand)];
    polyhedron(points=pts,faces=concat(side,caps),convexity=12);
}

// Symmetric bearing seats: shallow entry chamfers, flat shoulders on
// the outer rings, relief around inner rings. No preload imposed by CAD.
// Internal cones avoid a broad unsupported horizontal ceiling.
module bearing_void(h) {
    rotate_extrude(convexity=8)
        polygon([[0,-eps],
                 [seat_r+bearing_entry_chamfer,-eps],
                 [seat_r+bearing_entry_chamfer,0],
                 [seat_r,bearing_entry_chamfer],
                 [seat_r,seat_h],[relief_r,seat_h],
                 [through_r,seat_h+relief_h],
                 [through_r,h-seat_h-relief_h],
                 [relief_r,h-seat_h],[seat_r,h-seat_h],
                 [seat_r,h-bearing_entry_chamfer],
                 [seat_r+bearing_entry_chamfer,h],
                 [seat_r+bearing_entry_chamfer,h+eps],[0,h+eps]]);
}

module triple_drum() {
    difference() {
        body();
        bearing_void(total_h);
        for(i=[0:drive_grooves-1])
            circular_groove(drive_d/2,end_margin+i*drive_pitch,drive_cord_d);
        helix_groove(large_d/2,large_z+end_margin,hoist_cord_d,
                     hoist_pitch,hoist_turns,large_hand,large_phase);
        helix_groove(small_d/2,small_z+end_margin,hoist_cord_d,
                     hoist_pitch,hoist_turns,small_hand,small_phase);
    }
}

// Short ring with the identical nominal seat and entry geometry.
// Only export this optional calibration piece if needed.
module fit_coupon() {
    h=seat_h+relief_h+2;
    difference() {
        cylinder(d=bearing_od+8,h=h);
        rotate_extrude(convexity=4)
            polygon([[0,-eps],[seat_r+bearing_entry_chamfer,-eps],
                     [seat_r+bearing_entry_chamfer,0],
                     [seat_r,bearing_entry_chamfer],
                     [seat_r,seat_h],[relief_r,seat_h],
                     [through_r,seat_h+relief_h],
                     [through_r,h+eps],[0,h+eps]]);
    }
}

echo(total_h=total_h, max_od=drive_d+2*flange_lip,
     nominal_bearing_seat_d=2*seat_r, bearing_seat_depth=seat_h);
if(piece=="fit_coupon") fit_coupon();
else triple_drum();
