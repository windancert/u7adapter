// UniFi U7 In-Wall adapter, sits on the wall to the right of a 2-gang
// Gira Standard 55 frame (horizontal). All dimensions in mm.
//
// Origin: centre of the data box, on the wall surface.
// +x right, +y up, +z into the room. Values marked MEASURE are nominal/derived.

/* [Output] */
part = "adapter"; // [adapter, gauge, key_gauge, assembly, clash_frame, clash_insert, clash_screw, clash_plate]

/* [Height] */
frame_depth  = 11.4;  // Gira Standard 55, per Gira datasheet
frame_offset = 5;     // MEASURE: clearance above the frame (must clear the socket insert)

/* [Gira frame] */
frame_height  = 80.7;
frame_width   = 151.8;   // 2-gang
frame_edge_x  = -30.65;  // MEASURE: right edge of the 2-gang frame from the box centre
insert_edge_x = -43.5;   // MEASURE: right edge of the middle socket insert
insert_size   = 55;
frame_gap     = 0.4;     // sideways gap between adapter and frame
frame_gap_y   = 0.5;     // gap above and below the frame
frame_gap_z   = 0.6;     // gap between frame front and the support lip

/* [U7] */
u7_w = 98.7;
u7_h = 137;
u7_r = 18;       // outline corner radius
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
key_x     = 27.4;  // MEASURE: slot centre, sideways
key_y     = 27.65; // MEASURE: slot centre, up/down
key_slot_w = 4.4;  // MEASURE
key_slot_l = 8.7;  // MEASURE
key_gap   = 0.4;   // clearance per side
key_h     = 1.2;   // MEASURE: keep below the backplate thickness
key_chamfer = 0.4;

/* [Sloped rim around the bevelled edge of the backplate] */
cradle    = true;
cradle_h  = 3;     // rim height above the U7 face
floor_w   = 82;    // MEASURE: flat part of the backplate's wall side
floor_h   = 119.6; // MEASURE
floor_r   = 7.5;
bevel_h   = 5;     // MEASURE: height of the sloped edge (estimated from a render)
cradle_gap = 0.6;  // clearance per side

/* [Hidden] */
$fn = 96;
eps = 0.01;
big = 400;
H       = frame_depth + frame_offset;
lip_z   = frame_depth + frame_gap_z;
has_lip = H - lip_z >= min_lip;
cut_x   = frame_edge_x + frame_gap;
lip_x   = insert_edge_x + lip_gap;
cut_y   = frame_height + 2 * frame_gap_y;
sx      = box_screw_spacing / 2;
top_z   = H + (cradle ? cradle_h : 0);
wall_w  = u7_w - 2 * reveal - 2 * taper;
wall_h  = u7_h - 2 * reveal - 2 * taper;

module rrect(w, h, r) {
    offset(r) square([w - 2 * r, h - 2 * r], center = true);
}

// everything with x < x0 and |y| < h/2, from z0 to z1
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
            rrect(u7_w + 2 * g, u7_h + 2 * g, u7_r);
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

module adapter() {
    difference() {
        union() {
            difference() {
                body();
                if (cradle) {
                    plate_space(cradle_gap);
                    left_of(cut_x, cut_y, H, top_z + 1); // no rim beside the socket
                }
            }
            if (keys) translate([0, 0, H]) at_keys() key();
        }
        if (has_lip) {
            left_of(cut_x, cut_y, -1, lip_z);   // pocket for the frame
            left_of(lip_x, cut_y, -1, top_z + 1);   // keep off the insert
        } else {
            left_of(cut_x, cut_y, -1, top_z + key_h + 1);
        }
        cable_opening();
        screw_holes();
        box_relief();
    }
}

// Thin fit template: wall footprint, frame edge, screw holes, cable opening.
module gauge() {
    difference() {
        linear_extrude(gauge_t) rrect(wall_w, wall_h, wall_r);
        left_of(cut_x, cut_y, -1, gauge_t + 1);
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
    translate([frame_edge_x - frame_width, -frame_height / 2, 0])
        cube([frame_width, frame_height, frame_depth]);
}
module ghost_insert() {
    translate([insert_edge_x - insert_size, -insert_size / 2, 0])
        cube([insert_size, insert_size, H + 5]);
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

echo(H = H, lip = has_lip ? H - lip_z : 0);

if (part == "adapter") adapter();
else if (part == "gauge") gauge();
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
