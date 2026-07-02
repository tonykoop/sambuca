// Boat-Shaped Arched Harp (Sambuca) - after museum example
include <BOSL2/std.scad>
include <BOSL2/beziers.scad>
include <BOSL2/skin.scad>

$fn = 48;

/* [Main Dimensions] */
// Number of strings / tuning pegs / anchors
string_count = 13;        // [5:1:21]
// Overall length of the boat hull resonator
body_length_mm = 650;     // [400:10:900]
// Width (beam) of the boat hull
body_width_mm = 150;      // [80:5:250]
// Depth of the hull from soundboard to keel
body_depth_mm = 200;      // [100:5:300]
// Overall height from keel bottom to neck top
neck_height_mm = 810;     // [500:10:1200]

/* [Construction] */
// Hull shell wall thickness
hull_wall_mm = 8;         // [4:1:15]
// Soundboard plate thickness
soundboard_thickness_mm = 6; // [3:1:12]
// Neck cross-section radius at its base
neck_radius_mm = 22;      // [12:1:35]
// Keel soundport radius (cut into curved hull bottom)
soundport_radius_mm = 26; // [10:1:50]
// Show thin decorative strings
show_strings = true;      //

/* [Colors] */
hull_color = "BurlyWood";
soundboard_color = "AntiqueWhite";
neck_color = "Sienna";
string_holder_color = "SaddleBrown";
peg_color = "Khaki";
anchor_color = "Gold";
string_color = "Gainsboro";

// ---------- derived values ----------
bow_x   = -body_length_mm / 2;                 // neck end of the hull
top_z   = neck_height_mm - body_depth_mm;      // neck top above soundboard plane
half_l  = body_length_mm / 2;
half_w  = body_width_mm / 2;

// Cubic bezier control points for the continuous neck arc
neck_ctrl = [
    [bow_x + 70, 0, -body_depth_mm * 0.55],    // rooted inside the hull bow
    [bow_x - 60, 0,  body_depth_mm * 0.20],    // sweeps out past the bow
    [bow_x + 30, 0,  top_z * 0.45],            // curves back over
    [bow_x + 40, 0,  top_z]                    // nearly vertical top
];
neck_path = bezier_curve(neck_ctrl, splinesteps = 80);

// String holder strip along the soundboard centerline
strip_x_start = bow_x + 150;
strip_x_end   = half_l - 90;
strip_width   = 22;
strip_height  = 10;

// ---------- helper modules ----------
module half_ellipsoid(rx, ry, rz) {
    intersection() {
        scale([rx, ry, rz]) sphere(r = 1, $fn = 96);
        translate([0, 0, -rz - 1])
            cube([rx * 2 + 4, ry * 2 + 4, rz + 1], center = false, anchor = BOTTOM);
    }
}

// lower-half ellipsoid (boat hull form), top opening at z = 0
module boat_half(rx, ry, rz) {
    intersection() {
        scale([rx, ry, rz]) sphere(r = 1, $fn = 96);
        translate([0, 0, -rz * 2]) cube([rx * 4, ry * 4, rz * 4], center = true);
    }
}

// ---------- distinct bodies ----------
module hull_body() {
    color(hull_color)
    difference() {
        boat_half(half_l, half_w, body_depth_mm);
        // hollow interior, opening upward
        boat_half(half_l - hull_wall_mm, half_w - hull_wall_mm,
                  body_depth_mm - hull_wall_mm);
        // soundport cut into the curved keel bottom (not the soundboard)
        translate([body_length_mm * 0.10, 0, -body_depth_mm - 20])
            cylinder(h = body_depth_mm * 0.45, r = soundport_radius_mm);
    }
}

module soundboard() {
    color(soundboard_color)
    linear_extrude(height = soundboard_thickness_mm)
        scale([half_l * 0.985, half_w * 0.985]) circle(r = 1, $fn = 96);
}

module neck_arc() {
    color(neck_color) {
        // continuous tapering curved neck
        path_sweep(circle(r = neck_radius_mm), neck_path, scale = 0.6);
        // flared finial at the top, like the museum piece
        p_top = neck_ctrl[3];
        translate(p_top - [0, 0, 4]) {
            cylinder(h = 30, r1 = neck_radius_mm * 0.55, r2 = neck_radius_mm * 1.15);
            translate([0, 0, 30]) cylinder(h = 6, r = neck_radius_mm * 1.25);
        }
    }
}

module string_holder_strip() {
    color(string_holder_color)
    translate([strip_x_start, -strip_width / 2, soundboard_thickness_mm])
        cube([strip_x_end - strip_x_start, strip_width, strip_height]);
}

// ---------- string anchor / peg positions ----------
function peg_t(i)  = 0.42 + i * (0.96 - 0.42) / (string_count - 1);
function peg_pt(i) = bezier_points(neck_ctrl, [peg_t(i)])[0];
function anchor_x(i) = strip_x_start + 15
    + i * (strip_x_end - strip_x_start - 30) / (string_count - 1);
function anchor_pt(i) = [anchor_x(i), 0,
    soundboard_thickness_mm + strip_height];

module tuning_peg(pos) {
    translate(pos) rotate([-90, 0, 0]) {
        color(peg_color) cylinder(h = 48, r = 4.5);
        color(anchor_color) translate([0, 0, 48]) sphere(r = 9);
    }
}

module string_anchor(pos) {
    color(anchor_color)
    translate(pos) {
        cylinder(h = 8, r = 3.2);
        translate([0, 0, 8]) sphere(r = 4.5);
    }
}

module strings() {
    color(string_color)
    for (i = [0 : string_count - 1])
        stroke([peg_pt(i), anchor_pt(i) + [0, 0, 8]], width = 1.6);
}

// ---------- assembly ----------
hull_body();
soundboard();
neck_arc();
string_holder_strip();

for (i = [0 : string_count - 1]) {
    tuning_peg(peg_pt(i));
    string_anchor(anchor_pt(i));
}

if (show_strings) strings();
