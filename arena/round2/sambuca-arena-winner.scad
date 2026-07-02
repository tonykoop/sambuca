// =====================================================================
// SAMBUCA — 13-string Sumerian boat harp (SAM-13-ROOT proportions)
// Boat-shaped hull + flat soundboard + single-arc neck + string holder.
// Four distinct part modules, assembled (not fused) in playing position.
// =====================================================================

// ---------- Global proportions (mm) ----------
body_length        = 650;   // bow-to-stern length of the hull, along X
body_width         = 150;   // beam of the hull, along Y
body_depth         = 200;   // keel depth, hull rim (z=0) down to keel bottom
instrument_height  = 810;   // total height, keel bottom to neck finial
wall_t             = 6;     // hull shell wall thickness (>> 1.0mm min)
soundboard_t       = 4;     // soundboard plank thickness
string_count       = 13;

$fn = 32;

// ---------- Neck arc geometry ----------
// The neck is a single circular arc, tangent-vertical at its root on the
// bow, that curves back over the hull.  Parametrised by sweep angle phi
// (deg): neck_point(0) = root on the deck, neck_point(phi_tip) = finial.
neck_x0           = body_length/2 - 50;                 // root x, set back from the bow tip so it lands on solid deck/rim
neck_target_rise  = instrument_height - body_depth;      // vertical rise the arc must deliver above the hull rim
phi_tip           = 82;                                  // sweep angle at the neck finial
phi_attach_min    = 18;                                  // first string position up the neck
phi_attach_max    = 78;                                  // last string position, near the finial
neck_R            = neck_target_rise / sin(phi_tip);      // arc radius solved so the finial hits instrument_height
neck_r_base       = 16;                                  // neck cross-section radius at the root
neck_r_tip        = 9;                                   // neck cross-section radius at the finial

function neck_point(phi)  = [ neck_x0 - neck_R*(1-cos(phi)), 0, neck_R*sin(phi) ];
function neck_radius(phi) = neck_r_base + (neck_r_tip - neck_r_base) * (phi/phi_tip);
function neck_attach_point(i) = neck_point(phi_attach_min + i*(phi_attach_max-phi_attach_min)/(string_count-1));

// ---------- String-holder strip geometry ----------
holder_start     = 105;    // x of pin 0 (nearest the bow / neck root)
holder_length    = 320;    // x-span covered by the strip
holder_strip_h   = 30;     // strip height above the soundboard
holder_z         = soundboard_t + holder_strip_h;   // top of the strip = pin base

function holder_point(i) = [ holder_start - i*(holder_length/(string_count-1)), 0, holder_z ];

// =====================================================================
// PARTS
// =====================================================================

// Boat-shaped resonator hull: an ellipsoid boat form (tapers to points at
// bow & stern, curved keel), cut flat at z=0 for the soundboard opening,
// hollowed to a thin shell, with a soundport cut through the keel.
// (named hull_body to avoid clashing with the OpenSCAD builtin hull())
module hull_body() {
    difference() {
        // outer boat form: bottom half of a scaled sphere (ellipsoid)
        intersection() {
            scale([body_length/2, body_width/2, body_depth])
                sphere(r=1, $fn=64);
            translate([0,0,-body_depth/2 - 0.5])
                cube([body_length+20, body_width+20, body_depth+1], center=true);
        }
        // hollow interior, open through the top deck for the soundboard
        intersection() {
            scale([body_length/2-wall_t, body_width/2-wall_t, body_depth-wall_t])
                sphere(r=1, $fn=64);
            translate([0,0,-(body_depth-wall_t)/2 + 1])
                cube([body_length, body_width, (body_depth-wall_t)+4], center=true);
        }
        // keel soundport: an oval hole cut through the curved hull bottom
        translate([0,0,-(body_depth-25)])
            scale([45,18,55])
                sphere(r=1, $fn=32);
    }
}

// Flat soundboard plank covering the hull's deck opening.
module soundboard() {
    linear_extrude(height = soundboard_t)
        scale([body_length/2 - 1, body_width/2 - 1])
            circle(r=1, $fn=64);
}

// Single continuous arc neck rising from the bow, carrying 13 tuning pegs
// (string anchor points) spaced along its curve.
module neck_arc() {
    steps = 36;
    for (i = [0:steps-1]) {
        phi1 = i     * phi_tip/steps;
        phi2 = (i+1) * phi_tip/steps;
        hull() {
            translate(neck_point(phi1)) sphere(r = neck_radius(phi1), $fn=16);
            translate(neck_point(phi2)) sphere(r = neck_radius(phi2), $fn=16);
        }
    }
    // tuning pegs — the neck-side string anchor points
    for (i = [0:string_count-1]) {
        p = neck_attach_point(i);
        translate(p)
            rotate([90,0,0])
                cylinder(h=14, r=2.5, center=true, $fn=12);
    }
}

// String-holder strip fixed to the soundboard, carrying the 13 hitch pins
// (string anchor points) that the fanned strings tie off to.
module string_holder_strip() {
    strip_len = holder_length + 20;
    x_center  = holder_start - holder_length/2;

    translate([x_center, 0, soundboard_t + holder_strip_h/2])
        cube([strip_len, 14, holder_strip_h], center=true);

    for (i = [0:string_count-1]) {
        p = holder_point(i);
        translate(p)
            cylinder(h=4, r=2.5, $fn=12);
    }
}

// Stylized strings connecting each neck peg to its holder pin (optional
// visual only — the anchor points above are what actually define the span).
module strings() {
    for (i = [0:string_count-1]) {
        a = neck_attach_point(i);
        b = holder_point(i);
        b_top = [b[0], b[1], b[2] + 4];
        hull() {
            translate(a)     sphere(r=0.5, $fn=8);
            translate(b_top) sphere(r=0.5, $fn=8);
        }
    }
}

// =====================================================================
// ASSEMBLY — places every part in playing position.
// Parts stay in separate modules/instances (touching only at their
// natural joints), not boolean-fused into one blob.
// =====================================================================
module sambuca_assembly(show_strings = true) {
    // lift so the keel bottom rests on z = 0
    translate([0, 0, body_depth]) {
        color("Peru")          hull_body();
        color("Wheat")         soundboard();
        color("SaddleBrown")   neck_arc();
        color("DarkGoldenrod") string_holder_strip();
        if (show_strings)
            color("Silver") strings();
    }
}

sambuca_assembly();