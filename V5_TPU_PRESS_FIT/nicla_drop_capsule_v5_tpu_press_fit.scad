/*
  Arduino Nicla Sense ME drop-test capsule V5
  Units: mm

  Purpose:
  - TPU 95A-only two-part enclosure after PLA bayonet failure.
  - No brittle bayonet lugs.
  - Continuous press-fit bead/groove closure.
  - Integrated battery pocket and Nicla retainers in the bottom cup.

  CLI export selector:
    0 = assembly/reference
    1 = v5_tpu_bottom_cup
    2 = v5_tpu_press_lid
    9 = both parts flat for preview
*/

$fn = 128;
part_id = 0;

// Hardware assumptions. Measure the real battery before final drop testing.
nicla_xy = 22.86;
nicla_thick = 2.0;
battery_x = 30.0;
battery_y = 20.0;
battery_z = 6.0;

// TPU closure and body geometry.
outer_d = 62.0;
lid_cap_d = 63.0;
inner_d = 55.0;
bottom_h = 30.0;
floor_thick = 3.5;
lid_cap_h = 4.2;
plug_depth = 11.0;
plug_od = 54.4;
plug_inner_d = 44.5;
snap_bead_d = 56.0;
snap_bead_h = 1.4;
snap_groove_d = 56.6;
snap_groove_h = 1.7;
snap_z_from_top = 6.0;
entry_chamfer_h = 1.6;
union_overlap = 0.25;

// Integrated internal retention.
rail_wall = 2.0;
rail_extra = 4.0;
board_gap_above_battery = 2.0;
board_post_d = 4.0;
board_post_h = 14.5;
board_lip_h = 1.2;
lid_pad_xy = nicla_xy + 8.0;
lid_pad_h = 15.0;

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

module soft_outer_body(d, h) {
    union() {
        translate([0, 0, 1.2]) cylinder(d=d, h=h-2.4);
        cylinder(d1=d-3.0, d2=d, h=1.2);
        translate([0, 0, h-1.2]) cylinder(d1=d, d2=d-2.0, h=1.2);
    }
}

module battery_pocket() {
    rail_h = battery_z + 1.0;
    rail_z = floor_thick + rail_h/2;

    // Long side rails.
    translate([0, battery_y/2 + 2.2, rail_z])
        cube([battery_x + rail_extra, rail_wall, rail_h], center=true);
    translate([0, -battery_y/2 - 2.2, rail_z])
        cube([battery_x + rail_extra, rail_wall, rail_h], center=true);

    // End stops. One end has a shallow cable relief gap in the center.
    translate([battery_x/2 + 2.0, 0, rail_z])
        cube([rail_wall, battery_y + 3.0, rail_h], center=true);
    difference() {
        translate([-battery_x/2 - 2.0, 0, rail_z])
            cube([rail_wall, battery_y + 3.0, rail_h], center=true);
        translate([-battery_x/2 - 2.0, 0, rail_z + 0.5])
            cube([rail_wall + 0.4, 7.0, rail_h], center=true);
    }
}

module nicla_retainers() {
    post_z = floor_thick;
    for (sx=[-1,1], sy=[-1,1]) {
        translate([sx*(nicla_xy/2 + 2.0), sy*(nicla_xy/2 + 2.0), post_z])
            cylinder(d=board_post_d, h=board_post_h);

        // Small flexible lip near the board top. Printed in TPU, so it can deflect.
        translate([sx*(nicla_xy/2 + 2.0), sy*(nicla_xy/2 + 2.0),
                   floor_thick + battery_z + board_gap_above_battery + nicla_thick + 1.0])
            rotate([0, 0, sx*sy*25])
                cube([5.0, 2.6, board_lip_h], center=true);
    }
}

module bottom_cup() {
    union() {
        difference() {
            soft_outer_body(outer_d, bottom_h);

            // Main internal cavity.
            translate([0, 0, floor_thick])
                cylinder(d=inner_d, h=bottom_h - floor_thick + 0.2);

            // Larger receiving groove for the lid's continuous bead.
            translate([0, 0, bottom_h - snap_z_from_top + snap_bead_h/2])
                cylinder(d=snap_groove_d, h=snap_groove_h, center=true);

            // Top entry chamfer to help the TPU bead start without tearing.
            translate([0, 0, bottom_h - entry_chamfer_h])
                cylinder(d1=inner_d, d2=inner_d + 2.4, h=entry_chamfer_h + 0.05);
        }

        battery_pocket();
        nicla_retainers();
    }
}

module press_lid() {
    cap_r = lid_cap_d / 2;
    plug_outer_r = plug_od / 2;
    plug_inner_r = plug_inner_d / 2;
    bead_r = snap_bead_d / 2;
    pad_r = lid_pad_xy / 2;
    bead_z0 = lid_cap_h + snap_z_from_top - snap_bead_h;
    bead_z1 = lid_cap_h + snap_z_from_top;
    plug_top_z = lid_cap_h + plug_depth;
    pad_top_z = lid_cap_h + lid_pad_h;

    // One continuous surface of revolution. This avoids overlapping/disconnected
    // STL shells and keeps the cap, skirt, snap bead, and compression pad fused.
    rotate_extrude()
        polygon(points=[
            [0, 0],
            [cap_r, 0],
            [cap_r, lid_cap_h],
            [plug_outer_r, lid_cap_h],
            [plug_outer_r, bead_z0],
            [bead_r, bead_z0],
            [bead_r, bead_z1],
            [plug_outer_r, bead_z1],
            [plug_outer_r, plug_top_z],
            [plug_inner_r, plug_top_z],
            [plug_inner_r, lid_cap_h],
            [pad_r, lid_cap_h],
            [pad_r, pad_top_z],
            [0, pad_top_z]
        ]);
}

module assembly() {
    color([0.05, 0.75, 0.85, 0.65]) bottom_cup();

    // Installed orientation: lid is flipped so the plug enters downward.
    translate([0, 0, bottom_h + lid_cap_h])
        rotate([180, 0, 0])
            color([0.08, 0.90, 0.35, 0.70]) press_lid();

    // Reference hardware outlines only.
    %translate([0, 0, floor_thick + battery_z/2])
        cube([battery_x, battery_y, battery_z], center=true);

    %translate([0, 0, floor_thick + battery_z + board_gap_above_battery + nicla_thick/2])
        cube([nicla_xy, nicla_xy, nicla_thick], center=true);
}

if (part_id == 1) {
    bottom_cup();
} else if (part_id == 2) {
    press_lid();
} else if (part_id == 9) {
    translate([-42, 0, 0]) bottom_cup();
    translate([42, 0, 0]) press_lid();
} else {
    assembly();
}
