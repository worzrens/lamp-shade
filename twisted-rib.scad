// E14 twisted-rib diffuser
//
// The shade slips over the threaded part of the holder, rests on the rim of the
// black cup and is clamped by a printed screw ring. LED bulbs only.
//
// z = 0 is the seat: the top of the cup rim = bottom of the shade.

/* [Output] */
part = "assembly"; // [assembly, shade, ring, fit_test]

/* [Holder - measured] */
thread_d     = 26;   // outer diameter of the holder thread
thread_len   = 27;   // threaded length above the cup rim
bulb_d       = 44;   // bulb diameter
bulb_h       = 60;   // bulb height above the holder

/* [Holder - estimated, check with calipers] */
thread_pitch = 2;    // distance between two thread crests
cup_d        = 32;   // cup rim diameter (preview only)

/* [Fit] */
hole_clear   = 0.6;  // base hole = thread_d + this
thread_clear = 0.5;  // ring thread major diameter = thread_d + this
thread_depth = 1.1;  // radial depth of the ring thread

/* [Shade] */
height     = 120;
// outer radius at equal height steps, bottom to top
profile    = [28, 41, 49, 52, 49.5, 44, 37];
wall       = 1.2;
base_t     = 3;
ribs       = 32;
rib_depth  = 1.4;
twist      = 45;     // degrees from bottom to top
rib_fade   = 14;     // ribs grow from zero over this height

/* [Vents] */
vents      = 6;
vent_r_in  = 19.5;
vent_r_out = 24.5;
vent_angle = 40;

/* [Ring] */
ring_d     = 35;
ring_h     = 12;
grips      = 20;

/* [Quality] */
segs   = ribs * 6;   // points around the shade
layers = 60;         // steps along the height

// ---------------------------------------------------------------- profile
function pt(i) = profile[max(0, min(len(profile) - 1, i))];

// Catmull-Rom spline through the profile points
function spline(p0, p1, p2, p3, t) =
    0.5 * (2 * p1 + (p2 - p0) * t
           + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t
           + (3 * p1 - p0 - 3 * p2 + p3) * t * t * t);

function radius(z) =
    let(n = len(profile) - 1,
        s = max(0, min(n, z / height * n)),
        i = min(floor(s), n - 1))
    spline(pt(i - 1), pt(i), pt(i + 1), pt(i + 2), s - i);

function rib(z, a) =
    rib_depth * min(1, z / rib_fade)
    * (0.5 + 0.5 * cos(ribs * (a - twist * z / height)));

// ---------------------------------------------------------------- shade
module shade_wall() {
    function p(i, j, off) =
        let(z = height * i / layers,
            a = 360 * j / segs,
            r = radius(z) + rib(z, a) - off)
        [r * cos(a), r * sin(a), z];

    n  = (layers + 1) * segs;                          // first inner index
    o  = function(i, j) i * segs + (j % segs);
    q  = function(i, j) n + i * segs + (j % segs);

    points = concat(
        [for (i = [0:layers], j = [0:segs - 1]) p(i, j, 0)],
        [for (i = [0:layers], j = [0:segs - 1]) p(i, j, wall)]);

    faces = concat(
        // outer skin
        [for (i = [0:layers - 1], j = [0:segs - 1]) [o(i, j), o(i + 1, j), o(i + 1, j + 1)]],
        [for (i = [0:layers - 1], j = [0:segs - 1]) [o(i, j), o(i + 1, j + 1), o(i, j + 1)]],
        // inner skin
        [for (i = [0:layers - 1], j = [0:segs - 1]) [q(i, j), q(i + 1, j + 1), q(i + 1, j)]],
        [for (i = [0:layers - 1], j = [0:segs - 1]) [q(i, j), q(i, j + 1), q(i + 1, j + 1)]],
        // top rim
        [for (j = [0:segs - 1]) [o(layers, j), q(layers, j), q(layers, j + 1)]],
        [for (j = [0:segs - 1]) [o(layers, j), q(layers, j + 1), o(layers, j + 1)]],
        // bottom rim
        [for (j = [0:segs - 1]) [o(0, j), q(0, j + 1), q(0, j)]],
        [for (j = [0:segs - 1]) [o(0, j), o(0, j + 1), q(0, j + 1)]]);

    polyhedron(points, faces, convexity = 10);
}

module arc_slot(r_in, r_out, angle, h) {
    steps = 12;
    linear_extrude(h)
        polygon(concat(
            [for (i = [0:steps]) let(a = angle * i / steps) r_out * [cos(a), sin(a)]],
            [for (i = [steps:-1:0]) let(a = angle * i / steps) r_in * [cos(a), sin(a)]]));
}

module shade_base() {
    difference() {
        cylinder(r1 = radius(0) - wall / 2, r2 = radius(base_t) - wall / 2,
                 h = base_t, $fn = segs);
        translate([0, 0, -1])
            cylinder(d = thread_d + hole_clear, h = base_t + 2, $fn = 120);
        for (k = [0:vents - 1])
            rotate(k * 360 / vents)
                translate([0, 0, -1])
                    arc_slot(vent_r_in, vent_r_out, vent_angle, base_t + 2);
    }
}

module shade() {
    shade_wall();
    shade_base();
}

// ---------------------------------------------------------------- ring
// Solid with a right-hand external thread, subtracted to cut the ring thread.
module thread_tap(h) {
    around  = 96;
    per_p   = 16;
    steps   = ceil(h / thread_pitch * per_p);
    r_major = (thread_d + thread_clear) / 2;

    function tooth(t) = max(0, min(1, 2.6 * abs(t - 0.5) - 0.15));
    function p(i, j) =
        let(z = h * i / steps,
            a = 360 * j / around,
            u = z / thread_pitch - j / around,
            r = r_major - thread_depth * tooth(u - floor(u)))
        [r * cos(a), r * sin(a), z];

    v = function(i, j) i * around + (j % around);

    polyhedron(
        [for (i = [0:steps], j = [0:around - 1]) p(i, j)],
        concat(
            [for (i = [0:steps - 1], j = [0:around - 1]) [v(i, j), v(i + 1, j), v(i + 1, j + 1)]],
            [for (i = [0:steps - 1], j = [0:around - 1]) [v(i, j), v(i + 1, j + 1), v(i, j + 1)]],
            [[for (j = [0:around - 1]) v(0, j)]],
            [[for (j = [around - 1:-1:0]) v(steps, j)]]),
        convexity = 10);
}

module ring() {
    difference() {
        // chamfered body
        rotate_extrude($fn = 120)
            polygon([[0, 0], [ring_d / 2 - 0.8, 0], [ring_d / 2, 0.8],
                     [ring_d / 2, ring_h - 0.8], [ring_d / 2 - 0.8, ring_h],
                     [0, ring_h]]);
        translate([0, 0, -thread_pitch])
            thread_tap(ring_h + 2 * thread_pitch);
        for (k = [0:grips - 1])
            rotate(k * 360 / grips)
                translate([ring_d / 2 + 0.7, 0, -1])
                    cylinder(r = 1.8, h = ring_h + 2, $fn = 24);
        // lead-in chamfers
        for (z = [-0.01, ring_h - 0.99])
            translate([0, 0, z])
                cylinder(d1 = thread_d + (z < 1 ? 1.4 : -1.4),
                         d2 = thread_d + (z < 1 ? -1.4 : 1.4), h = 1, $fn = 96);
    }
}

// Small coupon to check hole size and thread before the long shade print
module fit_test() {
    difference() {
        cylinder(d = thread_d + 8, h = base_t, $fn = 96);
        translate([0, 0, -1])
            cylinder(d = thread_d + hole_clear, h = base_t + 2, $fn = 120);
    }
    translate([thread_d / 2 + ring_d / 2 + 8, 0, 0]) ring();
}

// ---------------------------------------------------------------- preview
module holder_ghost() {
    color("dimgray") {
        translate([0, 0, -30]) cylinder(d = cup_d, h = 30, $fn = 64);
        cylinder(d = thread_d, h = thread_len, $fn = 64);
    }
    // bulb: cone neck plus round top
    color("ivory") translate([0, 0, thread_len]) {
        cylinder(d1 = 24, d2 = bulb_d, h = bulb_h - bulb_d / 2, $fn = 64);
        translate([0, 0, bulb_h - bulb_d / 2]) sphere(d = bulb_d, $fn = 64);
    }
}

module assembly() {
    // quarter cut away to show the inside
    color("gainsboro") difference() {
        shade();
        translate([0, -80, -1]) cube([80, 80, height + 2]);
    }
    color("orange") translate([0, 0, base_t]) ring();
    holder_ghost();
}

if (part == "shade") shade();
else if (part == "ring") ring();
else if (part == "fit_test") fit_test();
else assembly();

// ---------------------------------------------------------------- checks
assert(base_t + ring_h <= thread_len, "ring does not fit on the thread");
assert(height > thread_len + bulb_h, "bulb sticks out of the shade");
assert(2 * (profile[len(profile) - 1] - wall) > bulb_d + 10,
       "top opening too small to change the bulb");
assert(vent_r_in > ring_d / 2 && vent_r_in > cup_d / 2,
       "vents are covered by the ring or cup");
