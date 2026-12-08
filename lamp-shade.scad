// E14 hexagonal kumiko lantern, printed in parts
//
//   base   (x1)  vented plate with six post sockets; slips over the holder
//                thread and is clamped by the existing locking ring
//   post   (x6)  one-piece corner post with a slot on each side, braced at both ends
//   panel  (x6)  kumiko lattice, paper glued to the inner face, slides down
//                into the post slots
//   ring   (x1)  top ring, drops onto the six posts and clicks
//   top    (x1)  top lattice, snaps into the ring from above
//
// LED bulbs only.
// z = 0 is the seat: the top of the cup rim = bottom of the base.

/* [Output] */
part = "assembly"; // [assembly, base, post, panel, ring, top]

/* [Holder - measured] */
thread_d   = 26;    // outer diameter of the holder thread
thread_len = 27;    // threaded length above the cup rim
bulb_d     = 44;    // bulb diameter
bulb_h     = 60;    // bulb height above the holder
hole_d     = 29;    // hole in the base for the holder thread

/* [Frame] */
frame_in   = 44.4;  // inner apothem of base rim and top ring
frame_out  = 53.0;  // outer apothem of base and top ring
base_t     = 3;     // plate under the holder's locking ring
base_h     = 9;     // total height of the base
ring_h     = 9;     // total height of the top ring

/* [Vents] */
vents      = 6;
vent_r_in  = 19.5;
vent_a     = 38.5;  // outer edge of the openings, as a hexagon apothem
vent_angle = 40;

/* [Corner posts] */
post_in    = 46.55;  // inner face, as apothem
post_out   = 51.45;  // outer face, as apothem
hub        = 1.0;   // solid part, from the corner to the bottom of a slot
arm        = 2.5;   // from the corner to the end of each arm
brace      = 6;     // how far the braces at both ends reach past the arm
brace_h    = 2;     // straight part of a brace, above base / below ring
socket_d   = 7;     // how deep a post sits in base and ring
base_c     = 0.10;  // gap around a post in the base (smaller = tighter)
ring_c     = 0.20;  // gap around a post in the ring (larger = easier to lift)
bump       = 0.35;  // click rib on the outer faces of a post end
mouth      = 0.6;   // lead-in chamfer around each socket

/* [Panels] */
panel_r    = 49;    // middle of a panel, as apothem
panel_t    = 2;
slot_w     = 2.5;   // panel plus paper plus play
panel_c    = 0.1;   // gap at the bottom of each slot
panel_h    = 123;   // panel body, between base and ring
tongue     = 2;     // tongue into the groove in base and ring
tongue_w   = 34;
kumiko_sx  = 0.94;  // horizontal squeeze of the lattice pattern

/* [Top lattice] */
top_t      = 2;
top_c      = 0.2;   // gap around the top lattice
top_drop   = 1;     // how far it sits below the top of the ring
nub        = 0.4;   // snap nub above the lattice

// ---------------------------------------------------------------- geometry
side_s   = panel_r * tan(30);               // half a side at the panels
panel_w2 = side_s - hub - panel_c;          // half panel width
gap_h    = panel_h + 0.3;                   // between base and ring
ring_z   = base_h + gap_h;
post_len = gap_h + 2 * socket_d - 0.3;
height   = ring_z + ring_h;

// hexagon by apothem, flats facing +y and -y
module hex(a) circle(r = a / cos(30), $fn = 6);

// point at apothem r, s along the side from its middle towards the corner on +x
function P(r, s) = r * [cos(30), sin(30)] + s * [sin(30), -cos(30)];

// ---------------------------------------------------------------- post
end_len = arm + brace;            // reach of a post end, from the corner
end_h   = socket_d + brace_h;     // height of the full-width post end

// cross-section of the corner post on the +x axis, arms reaching `reach`
module post2d(reach = arm) {
    for (m = [0, 1]) mirror([0, m])
        difference() {
            polygon([P(post_in, side_s - reach), P(post_out, side_s - reach),
                     P(post_out, post_out * tan(30)), P(post_in, post_in * tan(30))]);
            for (n = [0, 1]) mirror([0, n])
                polygon([P(panel_r - slot_w / 2, side_s - reach - 1),
                         P(panel_r + slot_w / 2, side_s - reach - 1),
                         P(panel_r + slot_w / 2, side_s - hub),
                         P(panel_r - slot_w / 2, side_s - hub)]);
        }
}

// 45 degree braces above a post end: the two lips of each slot carry on
// from the full-width end and run into the arm
module braces() {
    s0 = side_s - end_len;                      // tip of the brace
    s1 = side_s - arm;                          // end of the arm
    for (m = [0, 1]) mirror([0, m, 0])
        // drawing x = along the side, drawing y = height, extrusion = outwards
        multmatrix([[sin(30), 0, cos(30), 0],
                    [-cos(30), 0, sin(30), 0],
                    [0, 1, 0, 0]])
            for (r = [[post_in, panel_r - slot_w / 2], [panel_r + slot_w / 2, post_out]])
                translate([0, 0, r[0]])
                    linear_extrude(r[1] - r[0])
                        polygon([[s0, end_h - 0.01], [s1 + 0.3, end_h - 0.01],
                                 [s1 + 0.3, end_h + brace], [s1, end_h + brace],
                                 [s0, end_h]]);
}

// click ribs on the two outer faces of a post end, centred at height z
module ribs(z, radius, length) {
    for (m = [0, 1]) mirror([0, m, 0])
        translate(concat(P(post_out + bump - 0.8, side_s - end_len / 2), [z]))
            rotate([0, 0, -60])
                rotate([0, 90, 0])
                    cylinder(r = radius, h = length, center = true, $fn = 48);
}

// lower end of a post: full width, then the braces
module post_end() {
    // the first 0.4 mm is slightly smaller, to start easily
    linear_extrude(0.4) offset(delta = -0.25) post2d(end_len);
    translate([0, 0, 0.4]) linear_extrude(end_h - 0.4) post2d(end_len);
    braces();
}

// post as it sits in the lamp, from z = 0 to post_len; both ends are alike
module post_upright() {
    post_end();
    translate([0, 0, post_len]) mirror([0, 0, 1]) post_end();
    translate([0, 0, end_h - 0.01]) linear_extrude(post_len - 2 * end_h + 0.02) post2d();
    ribs(socket_d / 2, 0.8, 3);
    ribs(post_len - socket_d / 2, 0.8, 3);
}

// socket for a post end, opening upwards, floor at z = 0
module socket(c, rib_z) {
    linear_extrude(socket_d + 1) offset(delta = c) post2d(end_len);
    for (i = [1, 2])
        translate([0, 0, socket_d - i * mouth / 2])
            linear_extrude(mouth / 2 + 0.01)
                offset(delta = c + mouth * (3 - i) / 2) post2d(end_len);
    ribs(rib_z, 0.85, 3.6);
}

// groove for the panel tongue on the +y side, floor at z = 0
module groove() {
    translate([-tongue_w / 2 - 0.3, panel_r - slot_w / 2, 0])
        cube([tongue_w + 0.6, slot_w, tongue + 1]);
}

// ---------------------------------------------------------------- base
// one vent opening, centred on the +x corner: a wedge ending in a point that
// follows the outline of the hexagon
module vent2d() {
    difference() {
        intersection() {
            hex(vent_a);
            polygon([[0, 0], 100 * [cos(vent_angle / 2), -sin(vent_angle / 2)],
                             100 * [cos(vent_angle / 2),  sin(vent_angle / 2)]]);
        }
        circle(r = vent_r_in, $fn = 120);
    }
}

module base() {
    difference() {
        linear_extrude(base_h) hex(frame_out);
        translate([0, 0, base_t]) linear_extrude(base_h) hex(frame_in);
        translate([0, 0, -1]) cylinder(d = hole_d, h = base_t + 2, $fn = 120);
        for (k = [0:vents - 1])
            rotate(k * 360 / vents)
                translate([0, 0, -1])
                    linear_extrude(base_t + 2) vent2d();
        for (k = [0:5]) rotate(k * 60) {
            translate([0, 0, base_h - socket_d]) socket(base_c, socket_d / 2);
            translate([0, 0, base_h - tongue - 0.2]) groove();
        }
    }
}

// ---------------------------------------------------------------- top lattice
// outline and openings of the top lattice
top_outline = [[-34.21,31.54],[-44.42,13.86],[-44.42,-13.86],[-34.21,-31.54],
               [-10.21,-45.4],[10.21,-45.4],[34.21,-31.54],[44.42,-13.86],
               [44.42,13.86],[34.21,31.54],[10.21,45.4],[-10.21,45.4]];
top_holes = [
    [[26.56,-33.65],[15.86,-39.83],[19.43,-33.65]],
    [[42.42,-6.18],[38.86,0],[42.42,6.18]],
    [[-20.18,-32.35],[-28.81,-32.35],[-32.75,-30.08],[-42.42,-13.32],[-42.42,-8.78],[-38.11,-1.3]],
    [[-15.86,39.83],[-19.43,33.65],[-26.56,33.65]],
    [[42.42,-8.78],[42.42,-13.32],[32.75,-30.08],[28.81,-32.35],[20.18,-32.35],[38.11,-1.3]],
    [[18.68,-32.35],[-18.68,-32.35],[-37.35,0],[-18.68,32.35],[18.68,32.35],[37.35,0]],
    [[-38.11,1.3],[-42.42,8.78],[-42.42,13.32],[-32.75,30.08],[-28.81,32.35],[-20.18,32.35]],
    [[-9.68,-43.4],[-13.61,-41.13],[-17.93,-33.65],[17.93,-33.65],[13.61,-41.13],[9.68,-43.4]],
    [[-38.86,0],[-42.42,-6.18],[-42.42,6.18]],
    [[-15.86,-39.83],[-26.56,-33.65],[-19.43,-33.65]],
    [[-13.61,41.13],[-9.68,43.4],[9.68,43.4],[13.61,41.13],[17.93,33.65],[-17.93,33.65]],
    [[15.86,39.83],[26.56,33.65],[19.43,33.65]],
    [[38.11,1.3],[20.18,32.35],[28.81,32.35],[32.75,30.08],[42.42,13.32],[42.42,8.78]]];

module top_lattice() {
    linear_extrude(top_t)
        difference() {
            polygon(top_outline);
            for (h = top_holes) polygon(h);
        }
}

// ---------------------------------------------------------------- ring
// seat of the top lattice, measured from the underside of the ring
seat_z = ring_h - top_drop - top_t;

module ring() {
    difference() {
        linear_extrude(ring_h) hex(frame_out);
        translate([0, 0, -1]) linear_extrude(ring_h + 2) hex(frame_in);
        translate([0, 0, seat_z])
            linear_extrude(ring_h) offset(delta = top_c) polygon(top_outline);
        for (k = [0:5]) rotate(k * 60) {
            // sockets and grooves open downwards
            // (the post stops 0.3 short of the socket floor)
            translate([0, 0, socket_d]) mirror([0, 0, 1]) socket(ring_c, socket_d / 2 + 0.3);
            translate([0, 0, tongue + 0.2]) mirror([0, 0, 1]) groove();
        }
    }
    // snap nubs just above the lattice, one per side
    wall_r = 45.4 + top_c;
    for (k = [0:5]) rotate(k * 60)
        translate([0, 0, seat_z + top_t + 0.15])
            hull() {
                translate([-5, wall_r, 0]) cube([10, 0.1, 0.7]);
                translate([-5, wall_r - nub, 0.32]) cube([10, 0.1, 0.06]);
            }
}

// ---------------------------------------------------------------- panel
// openings of the kumiko pattern: x is squeezed by kumiko_sx when used.
// One quarter is listed; the others are its mirror images.
kumiko_quarter = [
    [[6.55,52.85],[0,52.85],[0,59.5],[6.55,59.5]],
    [[7.85,52.85],[7.85,59.5],[9.85,59.5],[9.85,52.85]],
    [[21.32,52.85],[11.15,52.85],[11.15,59.5],[26.37,59.5],[26.37,45.95],[21.32,45.95]],
    [[20.02,51.55],[20.02,45.95],[11.15,45.95],[11.15,51.55]],
    [[21.32,42.35],[21.32,44.65],[26.37,44.65],[26.37,42.35]],
    [[20.02,44.65],[20.02,42.35],[7.85,42.35],[7.85,51.55],[9.85,51.55],[9.85,44.65]],
    [[26.37,0],[21.32,0],[21.32,41.05],[26.37,41.05]],
    [[0,51.55],[6.55,51.55],[6.55,41.05],[20.02,41.05],[20.02,0],[0,0]]];

module kumiko_openings() {
    for (mx = [0, 1], my = [0, 1])
        mirror([mx, 0]) mirror([0, my])
            for (h = kumiko_quarter)
                // grown by a hair so the mirrored halves merge
                offset(delta = 0.01) polygon([for (p = h) [p[0] * kumiko_sx, p[1]]]);
}

// flat panel, centred; print as is, glue the paper to the upper face
module panel() {
    linear_extrude(panel_t)
        difference() {
            union() {
                square([2 * panel_w2, panel_h], center = true);
                for (m = [0, 1]) mirror([0, m])
                    polygon([[-tongue_w / 2, panel_h / 2 - 0.1],
                             [-tongue_w / 2, panel_h / 2 + tongue - 0.7],
                             [-tongue_w / 2 + 0.7, panel_h / 2 + tongue],
                             [tongue_w / 2 - 0.7, panel_h / 2 + tongue],
                             [tongue_w / 2, panel_h / 2 + tongue - 0.7],
                             [tongue_w / 2, panel_h / 2 - 0.1]]);
            }
            kumiko_openings();
        }
}

// panel in its place on the +y side
module panel_upright() {
    translate([0, panel_r + panel_t / 2, base_h + 0.1 + panel_h / 2])
        rotate([90, 0, 0])
            panel();
}

// ---------------------------------------------------------------- preview
module holder_ghost() {
    color("dimgray") {
        translate([0, 0, -30]) cylinder(d = 32, h = 30, $fn = 64);
        cylinder(d = thread_d, h = thread_len, $fn = 64);
    }
    color("khaki") translate([0, 0, thread_len]) {
        cylinder(d1 = 24, d2 = bulb_d, h = bulb_h - bulb_d / 2, $fn = 64);
        translate([0, 0, bulb_h - bulb_d / 2]) sphere(d = bulb_d, $fn = 64);
    }
}

wood  = [0.43, 0.29, 0.20];
light = [0.72, 0.55, 0.37];

// lift_* pull parts apart for the exploded view
module assembly(lift_panel = 60, lift_ring = 55, lift_top = 25) {
    color(wood) base();
    color(wood) for (k = [0:5]) rotate(k * 60)
        translate([0, 0, base_h - socket_d]) post_upright();
    color(light) for (k = [0:5]) rotate(k * 60)
        translate([0, 0, k == 1 ? lift_panel : 0]) panel_upright();
    color(wood) translate([0, 0, ring_z + lift_ring]) ring();
    color(light) translate([0, 0, ring_z + seat_z + lift_ring + lift_top]) top_lattice();
    holder_ghost();
}

if (part == "base") base();
else if (part == "post") translate([-panel_r / cos(30), 0, 0]) post_upright();
else if (part == "panel") panel();
else if (part == "ring") translate([0, 0, ring_h]) rotate([180, 0, 0]) ring();  // top face down
else if (part == "top") top_lattice();
else if (part == "assembly") assembly();

// ---------------------------------------------------------------- checks
assert(ring_z + seat_z > thread_len + bulb_h + 10, "top lattice is too close to the bulb");
assert(post_in - ring_c - frame_in >= 1.2, "socket wall too thin on the inside");
assert(frame_out - post_out - ring_c >= 1.2, "socket wall too thin on the outside");
assert(tongue_w / 2 + 0.3 < side_s - end_len - 0.8, "panel groove runs into the sockets");
assert(26.37 * kumiko_sx < panel_w2 - 1.5, "panel side frame too narrow");
assert(base_h - socket_d >= 1.5 && ring_h - socket_d >= 1.5, "socket floor too thin");
assert(vent_a < frame_in - 4, "vents reach too close to the rim");
