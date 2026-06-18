/*
  Arduino Nicla Sense ME drop-test capsule V2
  Units: mm

  Goal: safer 3-4 m marble-floor drop prototype than the first flat puck.
  Print ABS for bottom_shell/top_lid.
  Print TPU for internal_cradle/external_bumpers.

  CLI export selector:
    0=assembly, 1=bottom, 2=lid, 3=internal_tpu_cradle,
    4=tpu_lid_pad, 5=bottom_tpu_bumper, 6=top_tpu_bumper,
    7=side_tpu_ring, 8=external_tpu_print_set, 9=all_flat
*/

$fn = 128;
part_id = 0;

// Device assumptions
nicla_xy = 22.86;
nicla_thick = 2.0;
battery_x = 30.0;       // update if your real battery differs
battery_y = 20.0;
battery_z = 6.0;

// Printer/process clearances
xy_clearance = 0.40;
z_clearance = 0.35;
bayonet_clearance = 0.45;
tpufit_clearance = 0.15; // TPU stretch fit, intentionally snug

// ABS structural shell
abs_outer_d = 58.0;
abs_total_h = 41.0;
bottom_h = 25.0;
lid_h = 16.0;
wall = 3.3;
floor_thick = 3.2;
lid_roof = 3.2;
cavity_x = 39.5;
cavity_y = 35.5;
cavity_h = 23.0;
corner_r = 4.0;
equator_rib_d = 60.0;
equator_rib_h = 2.2;

// Internal TPU shock system
tpu_floor = 5.0;
tpu_side_wall = 2.0;
board_gap_above_battery = 2.0;
board_post_h = 7.0;
tpu_lid_pad = 4.0;

// External TPU bumpers
bumper_outer_d = 68.0;
bumper_inner_d = abs_outer_d + 0.3;
bumper_lip_h = 7.0;
bumper_pad_h = 5.5;
bumper_total_h = bumper_lip_h + bumper_pad_h;
bumper_retention_bead = 1.2;
bumper_spacing = 150.0;

// Bayonet lock geometry
skirt_od = 49.0;
skirt_wall = 2.5;
skirt_h = 9.0;
lug_count = 4;
lug_w = 9.0;
lug_radial = 2.6;
lug_h = 2.6;
lock_rotation_deg = 38;
slot_extra = 0.75;
anti_reverse_bump_h = 0.85;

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

module abs_body(h) {
    union() {
        // Slight bevels reduce sharp flat-edge impact concentration.
        translate([0, 0, 1.0]) cylinder(d=abs_outer_d, h=h-2.0);
        cylinder(d1=abs_outer_d-3.0, d2=abs_outer_d, h=1.0);
        translate([0, 0, h-1.0]) cylinder(d1=abs_outer_d, d2=abs_outer_d-3.0, h=1.0);
    }
}

module inner_cavity(z0, h, clearance=0) {
    translate([0, 0, z0])
        rounded_box(cavity_x + clearance, cavity_y + clearance, h, corner_r);
}

module lug(angle, zc, clearance=0) {
    rotate([0, 0, angle])
        translate([skirt_od/2 + lug_radial/2 - 0.45 - clearance/2, 0, zc])
            cube([lug_radial + clearance, lug_w + clearance, lug_h + clearance], center=true);
}

module bottom_shell() {
    difference() {
        union() {
            abs_body(bottom_h);
            translate([0, 0, bottom_h - 5.0])
                cylinder(d=equator_rib_d, h=equator_rib_h);
            translate([0, 0, 1.8])
                cylinder(d=abs_outer_d + 0.8, h=1.2); // lower bumper retention bead
        }

        inner_cavity(floor_thick, cavity_h + 8.0, xy_clearance);

        // Lid skirt receiving bore.
        translate([0, 0, bottom_h - skirt_h - 0.8])
            cylinder(d=skirt_od + 2*bayonet_clearance, h=skirt_h + 1.8);

        // Vertical entries and swept locking pockets.
        for (i=[0:lug_count-1]) {
            a = i * 360 / lug_count;
            lug(a, bottom_h - 2.7, bayonet_clearance + slot_extra);
            rotate([0, 0, a + lock_rotation_deg/2])
                translate([skirt_od/2 + lug_radial/2 - 0.2, 0, bottom_h - 6.2])
                    cube([lug_radial + bayonet_clearance + 1.2,
                          lug_w + 8.0,
                          lug_h + bayonet_clearance], center=true);
        }
    }

    // Lock stop posts.
    for (i=[0:lug_count-1]) {
        rotate([0, 0, i * 360 / lug_count + lock_rotation_deg])
            translate([skirt_od/2 + 0.8, lug_w/2 + 4.3, bottom_h - 7.5])
                cube([4.8, 1.9, lug_h + 1.2], center=true);
    }
}

module top_lid() {
    union() {
        difference() {
            union() {
                abs_body(lid_h);
                translate([0, 0, lid_h - 3.0])
                    cylinder(d=abs_outer_d + 0.8, h=1.2); // upper bumper retention bead
            }
            translate([0, 0, -0.2])
                cylinder(d=abs_outer_d - 2*wall, h=lid_h - lid_roof + 0.2);
        }

        translate([0, 0, -skirt_h + 0.4])
            difference() {
                cylinder(d=skirt_od, h=skirt_h);
                translate([0, 0, -0.1])
                    cylinder(d=skirt_od - 2*skirt_wall, h=skirt_h + 0.2);
            }

        // Four ribs tie the bayonet skirt into the hollow lid wall.
        for (i=[0:3]) {
            rotate([0, 0, i*90 + 45])
                translate([(skirt_od/2 + (abs_outer_d - wall)/2)/2, 0, 0.7])
                    cube([(abs_outer_d - wall)/2 - skirt_od/2 + 1.2, 3.0, 2.0], center=true);
        }

        for (i=[0:lug_count-1]) {
            lug(i * 360 / lug_count, -skirt_h + 3.3, 0);
        }

        for (i=[0:lug_count-1]) {
            rotate([0, 0, i * 360 / lug_count + lock_rotation_deg - 7])
                translate([skirt_od/2 - 0.9, -lug_w/2 - 2.0, -skirt_h + 2.5])
                    cube([3.0, 2.6, anti_reverse_bump_h], center=true);
        }
    }
}

module internal_tpu_cradle() {
    union() {
        rounded_box(cavity_x - 1.0, cavity_y - 1.0, tpu_floor, 3.0);

        // Battery pocket: rails plus end stops.
        translate([0,  battery_y/2 + 2.2, tpu_floor + (battery_z + 1.0)/2 - 0.3])
            cube([battery_x + 4.0, tpu_side_wall, battery_z + 1.0], center=true);
        translate([0, -battery_y/2 - 2.2, tpu_floor + (battery_z + 1.0)/2 - 0.3])
            cube([battery_x + 4.0, tpu_side_wall, battery_z + 1.0], center=true);
        translate([ battery_x/2 + 2.0, 0, tpu_floor + (battery_z + 1.0)/2 - 0.3])
            cube([tpu_side_wall, battery_y + 3.0, battery_z + 1.0], center=true);
        translate([-battery_x/2 - 2.0, 0, tpu_floor + (battery_z + 1.0)/2 - 0.3])
            cube([tpu_side_wall, battery_y + 3.0, battery_z + 1.0], center=true);

        // Four vertical compliant board retainers.
        for (sx=[-1,1], sy=[-1,1]) {
            translate([sx*(nicla_xy/2 + 2.0), sy*(nicla_xy/2 + 2.0), tpu_floor - 0.3])
                cylinder(d=4.0, h=battery_z + board_gap_above_battery + board_post_h + 0.3);
            translate([sx*(nicla_xy/2 + 2.0), sy*(nicla_xy/2 + 2.0),
                       tpu_floor + battery_z + board_gap_above_battery + board_post_h - 0.6])
                cube([4.8, 2.6, 1.2], center=true);
        }

    }
}

module tpu_lid_compression_pad() {
    rounded_box(nicla_xy + 8.0, nicla_xy + 8.0, tpu_lid_pad, 2.5);
}

module bottom_bumper() {
    difference() {
        union() {
            cylinder(d=bumper_outer_d, h=bumper_total_h);
            translate([0, 0, 0])
                cylinder(d1=bumper_outer_d-6.0, d2=bumper_outer_d, h=2.0);
        }
        translate([0, 0, bumper_pad_h])
            cylinder(d=bumper_inner_d - 2*tpufit_clearance, h=bumper_lip_h + 0.4);
        // Retention groove for ABS bead.
        translate([0, 0, bumper_pad_h + 1.9])
            cylinder(d=abs_outer_d + 1.5, h=1.6);
        translate([0, 0, -0.2])
            cylinder(d=18, h=bumper_pad_h + 0.4); // lightens center, preserves annular crush rim
    }
}

module top_bumper() {
    translate([0, 0, bumper_total_h])
        rotate([180, 0, 0])
            bottom_bumper();
}

module side_bumper_ring() {
    difference() {
        cylinder(d=bumper_outer_d, h=8.0);
        translate([0, 0, -0.1])
            cylinder(d=equator_rib_d - 0.4, h=8.2);
        // Four finger openings reduce mass and make it stretchable.
        for (i=[0:3]) {
            rotate([0, 0, i*90])
                translate([0, bumper_outer_d/2 - 2.0, 4.0])
                    cube([18, 8, 4.6], center=true);
        }
    }
}

module external_tpu_bumpers() {
    translate([-bumper_spacing/2, 0, 0]) bottom_bumper();
    translate([ bumper_spacing/2, 0, 0]) top_bumper();
    translate([0, 0, 0]) side_bumper_ring();
}

module assembly() {
    color([0.72,0.72,0.72,0.58]) bottom_shell();
    translate([0, 0, bottom_h])
        rotate([0, 0, lock_rotation_deg])
            color([0.30,0.50,0.85,0.58]) top_lid();
    translate([0, 0, floor_thick + 0.2])
        color([0.0,0.82,0.85,0.90]) internal_tpu_cradle();
    translate([0, 0, floor_thick + tpu_floor + battery_z + board_gap_above_battery + nicla_thick + 0.3])
        color([0.0,0.82,0.85,0.90]) tpu_lid_compression_pad();

    // Installed positions for external TPU bumpers.
    translate([0, 0, -bumper_pad_h + 0.2])
        color([0.08,0.85,0.34,0.70]) bottom_bumper();
    translate([0, 0, abs_total_h - bumper_lip_h - 0.2])
        color([0.08,0.85,0.34,0.70]) top_bumper();
    translate([0, 0, bottom_h - 5.8])
        color([0.08,0.85,0.34,0.70]) side_bumper_ring();

    // Reference outlines only.
    %translate([0, 0, floor_thick + tpu_floor + battery_z/2])
        cube([battery_x, battery_y, battery_z], center=true);
    %translate([0, 0, floor_thick + tpu_floor + battery_z + board_gap_above_battery + nicla_thick/2])
        cube([nicla_xy, nicla_xy, nicla_thick], center=true);
}

if (part_id == 1) {
    bottom_shell();
} else if (part_id == 2) {
    translate([0, 0, skirt_h - 0.4]) top_lid();
} else if (part_id == 3) {
    internal_tpu_cradle();
} else if (part_id == 4) {
    tpu_lid_compression_pad();
} else if (part_id == 5) {
    bottom_bumper();
} else if (part_id == 6) {
    top_bumper();
} else if (part_id == 7) {
    side_bumper_ring();
} else if (part_id == 8) {
    external_tpu_bumpers();
} else if (part_id == 9) {
    translate([-90, 0, 0]) bottom_shell();
    translate([-20, 0, skirt_h]) translate([0, 0, skirt_h - 0.4]) top_lid();
    translate([45, 0, 0]) internal_tpu_cradle();
    translate([85, 0, 0]) tpu_lid_compression_pad();
    translate([145, 0, 0]) external_tpu_bumpers();
} else {
    assembly();
}
