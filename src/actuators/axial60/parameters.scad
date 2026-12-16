// AXIAL60 - e-HobbyT. mm, degrees. V1: geometry/fixtures only.
$fn = 96;
rotor_r = 30;
shaft_d = 8;
hub_r = 8.8;
steel_t = 3;
mag_n = 14;
mag_l = 12;
mag_w = 6;
mag_t = 4;
mag_r = 22;
coil_n = 12;
coil_t = 5; // winding pack only
bobbin_flange_t = 0.5;
bobbin_wall = 0.5;
bobbin_lip = 0.25;
bobbin_tab_end = 32.5;
bobbin_tab_w = 5;
stator_t = coil_t+2*bobbin_flange_t;
airgap = 0.5;
coil_outline = [[13.8,-3.1],[30.5,-7.3],[30.5,7.3],[13.8,3.1]];
coil_window = [[16.4,-1.0],[27.9,-4.7],[27.9,4.7],[16.4,1.0]];
stator_r = 36;
support_inner = 30.2; // outside magnetic rotor sweep
support_pocket_clear = 0.15;
support_slit = false;  // optional single radial cut for eddy-current A/B test
support_slit_w = 1;
mount_n = 4;
mount_phase = 45;
mount_boss_r = 4.5;
support_bolt_r = 33.3;
support_bolt_d = 3.4;
rotor_outer_z = stator_t/2 + airgap + mag_t + steel_t;
retainer_clearance = 0.15;  // layout only; retention needs engineering
retainer_t = 2;
vented = true;
vent_n = 7;
vent_r1 = 10.3;
vent_r2 = 13.1;
vent_tool_r = 1.5;
// Cycloid: one disk per side, same fixed crown, independent clocking.
roller_n = 11;
lobes = roller_n-1;
roller_pitch_r = 27;
roller_od = 6;
roller_id = 3;
roller_t = 5;
ecc = 0.7;
profile_clear = 0.15;
output_n = 5;
output_r = 18;
output_roller_od = 6;
output_pin_d = 3;
output_clear = 0.15;
ecc_bearing_od = 24; // candidate 6901 (12x24x6); check catalog and loads
ecc_bearing_id = 12;
ecc_bearing_t = 6;
cycloid_t = 6;
crown_r = 36;
crown_t = 3.5;
crown_cover_inner = 24.7;
axial_clear = 0.3;
output_plate_r = 24;
ring_rollers = false; // false: fixed Ø6 spacers clamped by Ø3 studs; true: rolling sleeves
fixed_pin_d = roller_id; // same small through-stud in both variants
output_plate_t = 4;
gear_gap = 5.5; // packaging reservation for fixed crown plate and hub, not a bearing design
profile_samples = 1440;
assert(mag_n%2==0 && coil_n%3==0);
assert(sqrt(pow(mag_r+mag_l/2,2)+pow(mag_w/2,2)) < rotor_r);
assert(vent_r2+vent_tool_r < mag_r-mag_l/2-1);
assert(vent_r1-vent_tool_r >= hub_r-1e-6);
assert(support_inner > rotor_r);
assert(crown_cover_inner > output_plate_r);
assert(ecc*roller_n < roller_pitch_r);
assert(2*roller_pitch_r*sin(180/roller_n)>roller_od);
assert(output_r-(output_roller_od/2+ecc+output_clear)>ecc_bearing_od/2+1.5);
assert(ecc_bearing_id/2-shaft_d/2-ecc>1);
assert(output_r+output_roller_od/2+ecc+output_clear < roller_pitch_r-roller_od/2-ecc-profile_clear);
