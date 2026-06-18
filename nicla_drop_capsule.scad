/*
  Arduino Nicla Sense ME drop-test capsule
  Units: mm

  Print ABS for bottom_shell/top_lid, TPU for tpu_inserts.
  Set `part` to: "assembly", "bottom", "lid", "tpu", or "all_flat".
*/

$fn = 96;
part = "assembly";
// Numeric selector for Windows CLI export:
// 0=assembly, 1=bottom, 2=lid, 3=tpu, 4=all_flat
part_id = 0;

// Primary assumptions
nicla_xy = 22.86;
nicla_thick = 2.0;
battery_x = 30.0;       // assumed small 1S LiPo/pouch cell
battery_y = 20.0;
battery_z = 6.0;

// Printer/process clearances
radial_clearance = 0.35;
vertical_clearance = 0.30;
bayonet_clearance = 0.40;

// External envelope
outer_d = 58.0;
total_h = 29.0;
bottom_h = 18.0;
lid_h = 11.0;
wall = 3.2;
floor_thick = 3.0;
lid_roof = 3.0;
corner_r = 4.0;

// Internal cavity and insert dimensions
cavity_x = 39.0;
cavity_y = 35.0;
cavity_h = 15.2;
tpu_floor = 2.5;
tpu_lid_pad = 1.5;
board_gap_above_battery = 1.2;

// Bayonet lock geometry
skirt_od = 49.2;
skirt_wall = 2.4;
skirt_h = 7.0;
lug_count = 4;
lug_w = 8.0;            // tangential width
lug_radial = 2.2;       // radial protrusion
lug_h = 2.2;
lug_z = bottom_h - 5.6;
lock_rotation_deg = 35;
slot_extra = 0.7;
anti_reverse_bump_h = 0.7;

module rounded_rect_2d(x, y, r) {
    hull() {
        translate([ x/2-r,  y/2-r]) circle(r=r);
        translate([-x/2+r,  y/2-r]) circle(r=r);
        translate([ x/2-r, -y/2+r]) circle(r=r);
        translate([-x/2+r, -y/2+r]) circle(r=r);
    }
}

module rounded_box(x, y, z, r) {
    linear_extrude(height=z) rounded_rect_2d(x, y, r);
}

module lug(angle, zc, clearance=0) {
    rotate([0, 0, angle])
        translate([skirt_od/2 + lug_radial/2 - 0.35 - clearance/2, 0, zc])
            cube([lug_radial + clearance, lug_w + clearance, lug_h + clearance], center=true);
}

module outer_capsule(h) {
    cylinder(d=outer_d, h=h);
}

module inner_cavity(z0, h, clearance=0) {
    translate([0, 0, z0])
        rounded_box(cavity_x + clearance, cavity_y + clearance, h, corner_r);
}

module bottom_shell() {
    difference() {
        union() {
            outer_capsule(bottom_h);
            // External equator rib improves impact stiffness and gives grip.
            translate([0, 0, bottom_h - 4.8])
                cylinder(d=outer_d + 1.4, h=2.0);
        }

        inner_cavity(floor_thick, cavity_h + 8, radial_clearance);

        // Lid skirt receiving bore.
        translate([0, 0, bottom_h - skirt_h - 0.6])
            cylinder(d=skirt_od + 2*bayonet_clearance, h=skirt_h + 1.4);

        // Four vertical bayonet entry windows and horizontal locking pockets.
        for (i=[0:lug_count-1]) {
            a = i * 360 / lug_count;
            lug(a, bottom_h - 2.2, bayonet_clearance + slot_extra);
            rotate([0, 0, a + lock_rotation_deg/2])
                translate([skirt_od/2 + lug_radial/2, 0, lug_z])
                    cube([lug_radial + bayonet_clearance + 0.9,
                          lug_w + 7.0,
                          lug_h + bayonet_clearance], center=true);
        }
    }

    // Stop posts at end of each bayonet pocket.
    for (i=[0:lug_count-1]) {
        rotate([0, 0, i * 360 / lug_count + lock_rotation_deg])
            translate([skirt_od/2 - 1.2, lug_w/2 + 3.5, lug_z - lug_h/2])
                cube([2.0, 1.4, lug_h + 1.0], center=true);
    }
}

module top_lid() {
    union() {
        // Low domed disk approximated by stacked cylinders for rounded impact edges.
        cylinder(d=outer_d, h=lid_h - 1.5);
        translate([0, 0, lid_h - 1.5]) cylinder(d1=outer_d, d2=outer_d - 5.0, h=1.5);

        // Internal skirt.
        translate([0, 0, -skirt_h + 0.3])
            difference() {
                cylinder(d=skirt_od, h=skirt_h);
                translate([0, 0, -0.1]) cylinder(d=skirt_od - 2*skirt_wall, h=skirt_h + 0.2);
            }

        // Bayonet lugs.
        for (i=[0:lug_count-1]) {
            lug(i * 360 / lug_count, -skirt_h + 2.8, 0);
        }

        // Small anti-reverse bumps: lugs ride over them when closing.
        for (i=[0:lug_count-1]) {
            rotate([0, 0, i * 360 / lug_count + lock_rotation_deg - 7])
                translate([skirt_od/2 + lug_radial/2 - 0.35, -lug_w/2 - 2.0, -skirt_h + 2.1])
                    cube([1.1, 1.5, anti_reverse_bump_h], center=true);
        }
    }
}

module tpu_inserts() {
    // Bottom battery cradle and floor pad.
    color("cyan")
    union() {
        translate([0, 0, 0]) rounded_box(cavity_x - 1.2, cavity_y - 1.2, tpu_floor, 3.0);

        // Battery pocket rails.
        translate([0,  battery_y/2 + 2.2, tpu_floor + (battery_z + 1.0)/2])
            cube([battery_x + 3, 2.0, battery_z + 1.0], center=true);
        translate([0, -battery_y/2 - 2.2, tpu_floor + (battery_z + 1.0)/2])
            cube([battery_x + 3, 2.0, battery_z + 1.0], center=true);

        // Four compliant corner towers for Nicla board, with small overhanging lips.
        for (sx=[-1,1], sy=[-1,1]) {
            translate([sx*(nicla_xy/2 + 1.8), sy*(nicla_xy/2 + 1.8), tpu_floor + battery_z + board_gap_above_battery])
                cylinder(d=3.4, h=5.0);
            translate([sx*(nicla_xy/2 + 1.8), sy*(nicla_xy/2 + 1.8), tpu_floor + battery_z + board_gap_above_battery + 4.2])
                cube([4.0, 2.2, 1.0], center=true);
        }

        // Lid compression pad, printed separately in TPU.
        translate([0, 0, 18])
            rounded_box(nicla_xy + 6.0, nicla_xy + 6.0, tpu_lid_pad, 2.0);
    }
}

module assembly() {
    color("lightgray") bottom_shell();
    translate([0, 0, total_h]) rotate([180, 0, lock_rotation_deg]) color("gainsboro") top_lid();
    translate([0, 0, floor_thick + 0.2]) tpu_inserts();

    // Reference outlines only.
    %translate([0, 0, floor_thick + tpu_floor + battery_z + board_gap_above_battery])
        cube([nicla_xy, nicla_xy, nicla_thick], center=true);
    %translate([0, 0, floor_thick + tpu_floor + battery_z/2])
        cube([battery_x, battery_y, battery_z], center=true);
}

if (part_id == 1 || part == "bottom") {
    bottom_shell();
} else if (part_id == 2 || part == "lid") {
    top_lid();
} else if (part_id == 3 || part == "tpu") {
    tpu_inserts();
} else if (part_id == 4 || part == "all_flat") {
    translate([-40, 0, 0]) bottom_shell();
    translate([40, 0, skirt_h]) top_lid();
    translate([0, 55, 0]) tpu_inserts();
} else {
    assembly();
}
