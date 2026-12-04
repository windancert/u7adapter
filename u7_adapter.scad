// UniFi U7 In-Wall adapter, sits on the wall to the right of a 2-gang
// Gira Standard 55 frame (horizontal). All dimensions in mm.
//
// Origin: centre of the data box, on the wall surface.
// +x right, +y up, +z into the room. Values marked MEASURE are nominal/derived.

/* [Output] */
variant = "socket"; // [wire, socket] bare cable in the box, or a UTP socket that stays
part = "adapter"; // [adapter, gauge, key_gauge, assembly, clash_frame, clash_insert, clash_screw, clash_plate, clash_ring]

/* [Height] */
frame_depth  = 11.4;  // Gira Standard 55, per Gira datasheet
frame_offset = 5;     // above the frame; insert_notch + frame_gap_z + 3.5 keeps the left side closed and stiff

socket_height = 55;   // wall to backplate, for variant "socket"

/* [Gira frame] */
frame_height  = 80.7;
frame_width   = 151.8;   // 2-gang
frame_edge_x  = -30.65;  // MEASURE: right edge of the 2-gang frame from the box centre
insert_edge_x = -43.5;   // MEASURE: right edge of the middle socket insert
insert_size   = 55;
insert_notch  = 0;       // MEASURE: notch height above the frame pocket = how far the insert sticks out past the frame
frame_gap     = 0.4;     // sideways gap between adapter and frame
frame_r       = 0;       // frame corner radius (datasheet: 4); 0 keeps a square, roomier pocket at the hidden frame end
frame_side_h  = 6;       // measured: straight part of the frame's side, from the wall
frame_round_w = 12.1;    // measured: the rounded front edge reaches this far in from the side
frame_gap_y   = 0.5;     // gap above and below the frame
frame_gap_z   = 1.5;     // gap between frame front and the support lip

/* [U7] */
u7_w = 98.7;
u7_h = 137;
u7_r = 18;       // outline corner radius
plate_w = 98.4;  // measured: backplate outside
plate_h = 136.3; // measured
reveal = 0.5;    // adapter is this much smaller than the U7, per side

/* [Skirt] */
taper  = 10;     // inset at the wall, per side
wall_r = 10;     // corner radius at the wall
rim    = 1.2;    // straight edge at the U7 side

/* [Box and cable] */
box_screw_spacing = 60;  // MEASURE
screw_d   = 3.4;         // M3 clearance
opening   = 46;
opening_r = 8;
box_relief_d = 72;       // shallow pocket over the rim of the wall box
box_relief_z = 1;        // 0 disables it
pad_d        = 10;       // contact pads kept around the screws

/* [Lip and gauge] */
min_lip  = 2;    // thinner lips are left out
lip_gap  = 1.5;  // distance from the lip to the socket insert
gauge_t  = 1.2;

/* [Anti-slide keys: fit the outer diagonal slots of the backplate] */
keys      = true;
key_x     = 27.9;  // slot centre, sideways; checked: opposite slots measure 74.5 inner edge to inner edge
key_y     = 27.8;  // slot centre, up/down (model gives 74.4)
key_slot_w = 4.5;  // measured
key_slot_l = 9.0;  // measured
key_gap   = 0.5;   // clearance per side
key_h     = 1.8;   // backplate is 2.3 thick (measured)
key_chamfer = 0.4;

/* [Sloped rim around the bevelled edge of the backplate] */
cradle    = true;
cradle_h  = 2;     // rim height above the backplate's flat underside
floor_w   = 89.4;  // measured: flat part of the backplate's wall side
floor_h   = 127.8; // measured
floor_r   = 7.5;
bevel_h   = 5;     // MEASURE: height of the sloped edge (estimated from a render)
cradle_gap = 0.8;  // clearance per side

/* [Hollow interior] */
hollow  = true;
shell_t = 3.2;  // outer wall
open_w  = 72;   // opening at the top of the hollow interior (rest is ledge)
open_h  = 109.6;
ledge_t = 2;
rib_l_wire   = 8; // left rib (carries the lip)
rib_l_socket = 5; // thinner, to clear the UTP module
rib_r   = 4;    // right rib
cross_t = 3;    // cross ribs on the right
post_d  = 10;   // screw posts
lip_t   = 4.4;  // lip thickness; a 45 degree wedge is added below when there is room

/* [UTP socket that stays (variant "socket")] */
ring_size = 71;  // MEASURE: metal support ring
ring_t    = 1.5; // MEASURE: ring thickness at the screws
ring_gap  = 1;   // per side
ring_z    = 4;   // depth of the pocket over the ring

/* [Hidden] */
$fn = 96;
eps = 0.01;
big = 400;
is_socket = variant == "socket";
rib_l   = is_socket ? rib_l_socket : rib_l_wire;
H       = is_socket ? socket_height : frame_depth + frame_offset;
lip_z   = frame_depth + frame_gap_z;
has_lip = H - lip_z >= min_lip - eps;
cut_x   = frame_edge_x + frame_gap;
lip_x   = insert_edge_x + lip_gap;
cut_y   = frame_height + 2 * frame_gap_y;
sx      = box_screw_spacing / 2;
top_z   = H + (cradle ? cradle_h : 0);
insert_top = frame_depth + insert_notch; // front of the middle insert, from the wall
insert_z = insert_top + frame_gap_z;
// close the left side above the frame when there is room over the insert
fill_left = has_lip && H - max(lip_z, insert_z) >= min_lip - eps;
wall_w  = u7_w - 2 * reveal - 2 * taper;
wall_h  = u7_h - 2 * reveal - 2 * taper;

module rrect(w, h, r) {
    offset(r) square([w - 2 * r, h - 2 * r], center = true);
}

// everything with x < x0 and |y| < h/2, from z0 to z1
// Pocket for the frame end, following its rounded corners.
module frame_pocket(z0, z1) {
    intersection() {
        translate([0, 0, z0]) linear_extrude(z1 - z0) intersection() {
            translate([cut_x - big, -cut_y / 2]) square([big, cut_y]);
            offset(r = frame_gap_y) frame_2d();
        }
        // follow the rounded front edge, with the side gap and the larger gap over the front
        along_x() hull() for (dz = [0, frame_gap_z - frame_gap_y])
            translate([0, dz]) offset(r = frame_gap_y) frame_profile();
    }
}

// Cross-section of the frame (y across, z from the wall): straight sides, then a
// quarter ellipse onto the flat front.
module frame_profile() {
    a = frame_round_w;
    b = frame_depth - frame_side_h;
    hull() {
        translate([-frame_height / 2, -5]) square([frame_height, frame_side_h + 5]);
        translate([-frame_height / 2 + a, -5]) square([frame_height - 2 * a, frame_depth + 5]);
        for (s = [-1, 1]) translate([s * (frame_height / 2 - a), frame_side_h])
            scale([a, b]) circle(r = 1, $fn = 192);
    }
}

// extrude a 2D (y, z) profile along x
module along_x() {
    translate([-big / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(big) children();
}

module frame_2d() {
    translate([frame_edge_x - frame_width / 2, 0]) rrect(frame_width, frame_height, frame_r);
}

module left_of(x0, h, z0, z1) {
    translate([x0 - big, -h / 2, z0]) cube([big, h, z1 - z0]);
}

module body() {
    hull() {
        linear_extrude(eps) rrect(wall_w, wall_h, wall_r);
        translate([0, 0, top_z - rim])
            linear_extrude(rim) rrect(u7_w - 2 * reveal, u7_h - 2 * reveal, u7_r);
    }
}

module screw_holes() {
    for (s = [-1, 1]) translate([s * sx, 0, -1]) cylinder(d = screw_d, h = H + key_h + 2);
}

module cable_opening() {
    translate([0, 0, -1]) linear_extrude(H + 2) rrect(opening, opening, opening_r);
}

module box_relief() {
    if (box_relief_z > 0) difference() {
        translate([0, 0, -1]) cylinder(d = box_relief_d, h = 1 + box_relief_z);
        for (s = [-1, 1]) translate([s * sx, 0, -2]) cylinder(d = pad_d, h = 4 + box_relief_z);
    }
}

// Space taken by the backplate: flat floor, then sloping out to the U7 outline.
module plate_space(g = 0) {
    hull() {
        translate([0, 0, H]) linear_extrude(eps)
            rrect(floor_w + 2 * g, floor_h + 2 * g, floor_r);
        translate([0, 0, H + bevel_h]) linear_extrude(eps)
            rrect(plate_w + 2 * g, plate_h + 2 * g, u7_r);
    }
}

// Slots run tangentially: +45 and -45 degrees in alternating quadrants.
module at_keys() {
    for (a = [-1, 1], b = [-1, 1])
        translate([a * key_x, b * key_y]) rotate(-a * b * 45) children();
}

module key() {
    w = key_slot_w - 2 * key_gap;
    l = key_slot_l - 2 * key_gap;
    hull() {
        translate([0, 0, -1]) linear_extrude(1 + key_h - key_chamfer)
            rrect(l, w, w / 2 - eps);
        linear_extrude(key_h)
            offset(-key_chamfer) rrect(l, w, w / 2 - eps);
    }
}

// half width of the outside at height z
function half_w(z) = wall_w / 2 + taper * min(1, max(0, z / (top_z - rim)));

// Room for the frame and the socket insert. Closed above them when there is room;
// otherwise a lip that stops short of the insert.
module left_cut() {
    if (fill_left) {
        frame_pocket(-1, lip_z);
        left_of(lip_x, insert_size + 2 * lip_gap, -1, insert_z); // notch for the insert
    } else if (has_lip) {
        z1 = max(lip_z, H - lip_t);
        z0 = max(lip_z, z1 - (cut_x - lip_x));
        translate([0, cut_y / 2, 0]) rotate([90, 0, 0]) linear_extrude(cut_y)
            polygon([[-big, -1], [cut_x, -1], [cut_x, z0], [lip_x, z1 + eps],
                     [lip_x, top_z + 1], [-big, top_z + 1]]);
    } else left_of(cut_x, cut_y, -1, top_z + key_h + 1);
}

// Solid outside shape, before hollowing.
module outside() {
    difference() {
        body();
        if (cradle) {
            plate_space(cradle_gap);
            if (!fill_left) left_of(cut_x, cut_y, H, top_z + 1); // no rim beside the socket
        }
        left_cut();
    }
}

// Interior: widens with the skirt, then closes at about 45 degrees to the ledge.
module cavity() {
    k  = taper / (top_z - rim);
    a  = wall_w / 2 - shell_t;
    o  = open_w / 2;
    zl = (H - ledge_t + o - a) / (1 + k);
    g  = k * zl;
    module sec(z, d) translate([0, 0, z]) linear_extrude(eps)
        rrect(wall_w - 2 * shell_t + 2 * d, wall_h - 2 * shell_t + 2 * d, wall_r - shell_t + max(0, d));
    module open(z) translate([0, 0, z]) linear_extrude(eps)
        rrect(open_w, open_h, floor_r);
    difference() {
        union() {
            hull() { sec(-1, 0); sec(0, 0); sec(zl, g); }
            hull() { sec(zl, g); open(H - ledge_t); }
            hull() { open(H - ledge_t); open(top_z + 1); }
        }
        // keep the left rib, the lip and the walls of the two left corners
        // (when filled: only the corner walls and a ceiling over the frame pocket)
        zc = max(lip_z, half_w(insert_z) > -lip_x ? insert_z : 0) + shell_t;
        left_of(cut_x + (fill_left ? 0 : rib_l), cut_y + 2 * shell_t, -2,
                fill_left && H - zc > 10 ? zc : top_z + 2);
    }
}

// Full-height ribs, posts and key supports; all self-supporting, wall side down.
module structure() {
    intersection() {
        outside();
        union() {
            translate([cut_x, -big / 2, 0]) cube([rib_l, big, H]);
            translate([sx - rib_r / 2, -big / 2, 0]) cube([rib_r, big, H]);
            for (y = [-key_y, 0, key_y])
            {
                translate([sx, y - cross_t / 2, 0]) cube([big, cross_t, H]);
                if (fill_left) translate([-big, y - cross_t / 2, 0]) cube([big + cut_x + 1, cross_t, H]);
            }
            for (s = [-1, 1]) translate([s * sx, 0, 0]) cylinder(d = post_d, h = H);
            for (a = [-1, 1], b = [-1, 1]) hull() {
                translate([a * key_x, b * key_y, H - 3]) cylinder(d = 11, h = 3);
                translate([a < 0 ? cut_x + rib_l / 2 : sx, b * key_y, max(0, H - 13)])
                    cylinder(d = min(rib_l, rib_r) - 0.5, h = 1);
            }
        }
    }
}

module wall_side_relief() {
    if (is_socket) difference() {
        translate([0, 0, -1]) linear_extrude(1 + ring_z)
            square(ring_size + 2 * ring_gap, center = true);
        // the screw posts rest on the ring
        for (s = [-1, 1]) translate([s * sx, 0, ring_t]) cylinder(d = post_d, h = ring_z);
    } else box_relief();
}

module adapter() {
    difference() {
        union() {
            if (hollow) {
                difference() { outside(); cavity(); }
                structure();
            } else difference() { outside(); cable_opening(); }
            if (keys) difference() {
                translate([0, 0, H]) at_keys() key();
                left_cut();
            }
        }
        screw_holes();
        wall_side_relief();
    }
}

// Thin fit template: wall footprint, frame edge, screw holes, cable opening.
module gauge() {
    difference() {
        linear_extrude(gauge_t) rrect(wall_w, wall_h, wall_r);
        frame_pocket(-1, gauge_t + 1);
        cable_opening();
        screw_holes();
    }
}

// Top slice with the keys, to test the fit on the backplate.
module key_gauge() {
    translate([0, 0, gauge_t - H]) intersection() {
        adapter();
        translate([-big / 2, -big / 2, H - gauge_t]) cube([big, big, gauge_t + key_h + cradle_h + 1]);
    }
}

// ---- reference geometry (never exported as a part) ----
module ghost_frame() {
    intersection() {
        linear_extrude(frame_depth) frame_2d();
        along_x() frame_profile();
    }
}
module ghost_insert() {
    translate([insert_edge_x - insert_size, -insert_size / 2, 0])
        cube([insert_size, insert_size, insert_top]);
}
module ghost_ring() {
    linear_extrude(ring_t - 0.01) square(ring_size, center = true);
}
module ghost_module() { // UTP module without its cover
    translate([-24.5, -25, 0]) cube([49, 50, 14]);
}
module ghost_screws() {
    for (s = [-1, 1]) translate([s * sx, 0, -8]) cylinder(d = 3, h = H + 10);
}
module ghost_plate() {
    difference() {
        translate([0, 0, 0.05]) plate_space();
        translate([0, 0, H - 1]) linear_extrude(bevel_h + 3) {
            rrect(40.4, 40.4, 6);
            for (s = [-1, 1]) translate([s * 29.9, 0]) rrect(4.4, 8.8, 2.19);
            at_keys() rrect(key_slot_l, key_slot_w, key_slot_w / 2 - eps);
        }
    }
}

t_rim = min(1, cradle_h / bevel_h);
crest = min((u7_w - 2 * reveal) / 2 - (floor_w / 2 + cradle_gap + (plate_w - floor_w) / 2 * t_rim),
            (u7_h - 2 * reveal) / 2 - (floor_h / 2 + cradle_gap + (plate_h - floor_h) / 2 * t_rim));
echo(H = H, lip = has_lip ? H - lip_z : 0, rim_top_width = crest);
assert(!cradle || crest >= 0.8, "rim too thin at its top edge: lower cradle_h or cradle_gap");

if (part == "adapter") adapter();
else if (part == "gauge") gauge();
else if (part == "clash_ring") intersection() { adapter(); union() { ghost_ring(); ghost_module(); } }
else if (part == "key_gauge") key_gauge();
else if (part == "clash_plate") intersection() { adapter(); ghost_plate(); }
else if (part == "clash_frame") intersection() { adapter(); ghost_frame(); }
else if (part == "clash_insert") intersection() { adapter(); ghost_insert(); }
else if (part == "clash_screw") intersection() { adapter(); ghost_screws(); }
else if (part == "assembly") {
    color("SteelBlue") adapter();
    color("Gainsboro", 0.6) ghost_frame();
    color("Tomato") ghost_screws();
    color("White", 0.35) ghost_plate();
}
