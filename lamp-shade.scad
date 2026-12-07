// E14 triangular shade, printed in parts
//
//   base     (x1)  vented connector ring with a groove for the walls; slips over
//                  the holder thread and is clamped by the existing locking ring
//   wall     (x3)  identical, printed flat
//   diffuser (x1)  thin top plate; its barbed tabs click through slots in the
//                  walls and tie them together
//
// LED bulbs only.
// z = 0 is the seat: the top of the cup rim = bottom of the base.

/* [Output] */
part = "assembly"; // [assembly, base, wall, diffuser]

/* [Holder - measured] */
thread_d   = 26;    // outer diameter of the holder thread
thread_len = 27;    // threaded length above the cup rim
bulb_d     = 44;    // bulb diameter
bulb_h     = 60;    // bulb height above the holder
hole_d     = 29;    // hole in the base for the holder thread

/* [Holder - preview only, estimated] */
cup_d      = 32;    // cup rim diameter
lock_d     = 35;    // locking ring diameter
lock_h     = 8;     // locking ring height

/* [Shade] */
height     = 130;
top_side   = 180;   // outer side length of the top triangle
bottom_r   = 26.5;  // inner inradius of the triangle at z = 0
wall       = 0.8;
corner_gap = 0.1;   // each wall is trimmed by this at the corners

/* [Connector ring] */
base_t     = 3;
ring_r     = 28;
vents      = 6;
vent_r_in  = 19.5;
vent_r_out = 24.5;
vent_angle = 40;

/* [Wall groove] */
rail_h     = 8;     // height of the rails beside the groove
groove_z   = 1.5;   // floor of the groove
lip        = 1.6;   // rail thickness on each side of the wall
groove_c   = 0.15;  // gap on each side of the wall
click_w    = 12;    // length of the click bump in each groove

/* [Diffuser] */
diff_t     = 0.48;  // plate thickness (trial; was 1.0)
slot_h     = 1.3;   // slot height in the walls, takes plates up to 1.0 mm
diff_depth = 6;     // underside of the plate, below the top edge
diff_clear = 0.3;   // gap to the walls
corner_cut = 15;    // cut off each corner to let heat out (0 = full triangle)

/* [Diffuser tabs] */
tabs       = 3;     // tabs and slots per side
tab_w      = 5;
tab_pitch  = 9;
tab_clear  = 0.15;  // slot gap on each side of a tab
barb       = 0.35;  // barb on each side of a tab, outside the wall

/* [Ledges] */
notch_w    = 10;
notch_pos  = 0.25;  // distance from the wall middle, as a fraction of the side
ledge      = 2;     // support under the diffuser

// ---------------------------------------------------------------- geometry
// wall thickness measured horizontally, allowing for the lean
th    = wall / cos(atan((top_side / (2 * sqrt(3)) - wall - bottom_r) / height));
top_r = top_side / (2 * sqrt(3)) - th;   // inner inradius at the top
lean  = atan((top_r - bottom_r) / height);

// inner inradius at height z
function r(z) = bottom_r + (top_r - bottom_r) * z / height;

diff_z = height - diff_depth;
tab_x  = [for (i = [0:tabs - 1]) (i - (tabs - 1) / 2) * tab_pitch];

// equilateral triangle by inradius, one side facing +y
module tri(inr) {
    polygon([for (a = [270, 30, 150]) 2 * inr * [cos(a), sin(a)]]);
}

// tapered triangular solid following the walls, grown outwards by `off`
module taper(off, z0, z1) {
    translate([0, 0, z0])
        linear_extrude(z1 - z0, scale = (r(z1) + off) / (r(z0) + off))
            tri(r(z0) + off);
}

module shell(inner, outer, z0, z1) {
    difference() {
        taper(outer, z0, z1);
        taper(inner, z0 - 1, z1 + 1);
    }
}

module arc_slot(r_in, r_out, angle, h) {
    steps = 12;
    linear_extrude(h)
        polygon(concat(
            [for (i = [0:steps]) let(a = angle * i / steps) r_out * [cos(a), sin(a)]],
            [for (i = [steps:-1:0]) let(a = angle * i / steps) r_in * [cos(a), sin(a)]]));
}

// rounded bar on the +y side: the click bump and its dimple
module click_bar(radius, length) {
    translate([0, r(groove_z + 3.5) + th + groove_c + 0.85, groove_z + 3.5])
        rotate([0, 90, 0])
            cylinder(r = radius, h = length, center = true, $fn = 32);
}

// ---------------------------------------------------------------- base
module base() {
    difference() {
        union() {
            // connector ring
            intersection() {
                cylinder(r = ring_r, h = base_t, $fn = 180);
                taper(th + lip, 0, base_t);
            }
            // rails along the three sides
            shell(-lip, th + lip, 0, rail_h);
        }
        // wall groove
        shell(-groove_c, th + groove_c, groove_z, rail_h + 1);
        translate([0, 0, -1])
            cylinder(d = hole_d, h = base_t + 2, $fn = 120);
        // turned so that a spoke points at the middle of each wall
        for (k = [0:vents - 1])
            rotate(40 + k * 360 / vents)
                translate([0, 0, -1])
                    arc_slot(vent_r_in, vent_r_out, vent_angle, base_t + 2);
    }
    for (a = [0, 120, 240])
        rotate(a)
            intersection() {
                click_bar(1.2, click_w);
                taper(th + lip, 0, rail_h);
            }
}

// ---------------------------------------------------------------- wall
// shelf under the diffuser; profile points are [protrusion, z]
module ledges() {
    pts = [[-0.4, diff_z - 2.6], [ledge, diff_z - 0.5],
           [ledge, diff_z], [-0.4, diff_z]];
    for (s = [-1, 1])
        translate([s * notch_pos * 2 * sqrt(3) * r(diff_z), 0, 0])
            rotate([0, 0, 90])
                rotate([90, 0, 0])
                    linear_extrude(notch_w, center = true)
                        polygon([for (p = pts) [r(p[1]) - p[0], p[1]]]);
}

// one wall in its assembled position, facing +y
module wall_upright() {
    difference() {
        intersection() {
            union() {
                shell(0, th, groove_z, height);
                ledges();
            }
            // vertical cuts through the corners give mitred edges
            translate([0, 0, -1])
                linear_extrude(height + 2)
                    offset(delta = -corner_gap)
                        polygon([[0, 0], 400 * [cos(30), sin(30)],
                                 [0, 400], 400 * [cos(150), sin(150)]]);
        }
        for (x = tab_x)
            translate([x - tab_w / 2 - tab_clear, r(diff_z) - 2, diff_z - 0.1])
                cube([tab_w + 2 * tab_clear, th + 4, slot_h]);
        click_bar(1.25, click_w + 1);   // 0.25 deep dimple in the thin wall
    }
}

// the same wall lying on its outer face, ready to print
module wall_flat() {
    rotate([lean - 90, 0, 0])
        translate([0, -(r(0) + th), 0])
            wall_upright();
}

// ---------------------------------------------------------------- diffuser
module tab(x) {
    out = r(diff_z) + th + 0.25;          // just outside the wall
    h = tab_w / 2;
    translate([x, 0])
        polygon([[-h, r(diff_z) - 2], [-h, out], [-h - barb, out],
                 [-h + 0.5, out + 0.9], [h - 0.5, out + 0.9],
                 [h + barb, out], [h, out], [h, r(diff_z) - 2]]);
}

module diffuser() {
    inr = r(diff_z) - diff_clear;
    linear_extrude(diff_t) {
        intersection() {
            tri(inr);
            if (corner_cut > 0)
                rotate(180) tri(2 * inr - corner_cut * cos(30));
        }
        for (a = [0, 120, 240], x = tab_x)
            rotate(a) tab(x);
    }
}

// ---------------------------------------------------------------- preview
module holder_ghost() {
    color("dimgray") {
        translate([0, 0, -30]) cylinder(d = cup_d, h = 30, $fn = 64);
        cylinder(d = thread_d, h = thread_len, $fn = 64);
        translate([0, 0, base_t]) cylinder(d = lock_d, h = lock_h, $fn = 32);
    }
    color("ivory") translate([0, 0, thread_len]) {
        cylinder(d1 = 24, d2 = bulb_d, h = bulb_h - bulb_d / 2, $fn = 64);
        translate([0, 0, bulb_h - bulb_d / 2]) sphere(d = bulb_d, $fn = 64);
    }
}

// exploded view: one wall pulled off, diffuser lifted
module assembly() {
    color("steelblue") base();
    color("gainsboro") for (a = [0, 120]) rotate(a) wall_upright();
    color("gainsboro") rotate(240) translate([0, 45, 25]) wall_upright();
    color("orange") translate([0, 0, height + 30]) diffuser();
    holder_ghost();
}

if (part == "base") base();
else if (part == "wall") wall_flat();
else if (part == "diffuser") diffuser();
else if (part == "assembly") assembly();

// ---------------------------------------------------------------- checks
assert(diff_z - 2.6 > thread_len + bulb_h, "diffuser hits the bulb");
assert(diff_z + slot_h + 2.5 <= height, "too little wall above the slots");
assert(diff_t < slot_h, "diffuser is thicker than the wall slots");
assert(lean < 40, "walls lean too far");
assert(r(0) - lip > vent_r_out, "groove rails cover the vents");
assert(vent_r_in > lock_d / 2 && vent_r_in > cup_d / 2,
       "vents are covered by the locking ring or cup");
