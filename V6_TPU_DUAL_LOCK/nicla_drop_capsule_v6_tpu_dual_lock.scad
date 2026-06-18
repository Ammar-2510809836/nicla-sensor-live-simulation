/*
  Arduino Nicla Sense ME drop-test capsule V6
  Units: mm

  Purpose:
  - TPU 95A-only two-part enclosure after V5 opened on some edge impacts.
  - Adds dual internal snap beads plus an external overlap skirt.
  - The external skirt shields the seam and reduces edge-impact peel-out.

  CLI export selector:
    0 = assembly/reference
    1 = v6_tpu_bottom_cup_dual_lock
    2 = v6_tpu_press_lid_dual_lock
    9 = both parts flat for preview
*/

$fn = 128;
part_id = 0;

// Hardware assumptions.
nicla_xy = 22.86;
nicla_thick = 2.0;
battery_x = 30.0;
battery_y = 20.0;
battery_z = 6.0;

// Body geometry.
outer_d = 62.0;
inner_d = 55.0;
bottom_h = 31.0;
floor_thick = 3.5;

// Lid geometry.
lid_cap_d = 67.0;
lid_cap_h = 4.2;
plug_depth = 13.5;
plug_od = 54.7;
plug_inner_d = 44.5;
outer_skirt_outer_d = 67.0;
outer_skirt_inner_d = 62.7;
outer_skirt_h = 7.0;

// Dual snap lock. Both beads are measured downward from the cup top in assembly.
snap_bead_d = 56.8;
snap_bead_h = 1.35;
snap_groove_d = 57.4;
snap_groove_h = 1.75;
snap_depth_1 = 4.6;
snap_depth_2 = 9.0;
entry_chamfer_h = 1.8;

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
        translate([0, 0, h-1.2]) cylinder(d1=d, d2=d-1.0, h=1.2);
    }
}

module battery_pocket() {
    rail_h = battery_z + 1.0;
    rail_z = floor_thick + rail_h/2;

    translate([0, battery_y/2 + 2.2, rail_z])
        cube([battery_x + rail_extra, rail_wall, rail_h], center=true);
    translate([0, -battery_y/2 - 2.2, rail_z])
        cube([battery_x + rail_extra, rail_wall, rail_h], center=true);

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

        translate([sx*(nicla_xy/2 + 2.0), sy*(nicla_xy/2 + 2.0),
                   floor_thick + battery_z + board_gap_above_battery + nicla_thick + 1.0])
            rotate([0, 0, sx*sy*25])
                cube([5.0, 2.6, board_lip_h], center=true);
    }
}

module snap_groove_at_depth(depth) {
    translate([0, 0, bottom_h - depth + snap_bead_h/2])
        cylinder(d=snap_groove_d, h=snap_groove_h, center=true);
}

module bottom_cup() {
    union() {
        difference() {
            soft_outer_body(outer_d, bottom_h);

            translate([0, 0, floor_thick])
                cylinder(d=inner_d, h=bottom_h - floor_thick + 0.2);

            snap_groove_at_depth(snap_depth_1);
            snap_groove_at_depth(snap_depth_2);

            translate([0, 0, bottom_h - entry_chamfer_h])
                cylinder(d1=inner_d, d2=inner_d + 2.6, h=entry_chamfer_h + 0.05);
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
    skirt_outer_r = outer_skirt_outer_d / 2;
    skirt_inner_r = outer_skirt_inner_d / 2;

    plug_top_z = lid_cap_h + plug_depth;
    pad_top_z = lid_cap_h + lid_pad_h;
    skirt_top_z = lid_cap_h + outer_skirt_h;

    bead1_z0 = lid_cap_h + snap_depth_1 - snap_bead_h;
    bead1_z1 = lid_cap_h + snap_depth_1;
    bead2_z0 = lid_cap_h + snap_depth_2 - snap_bead_h;
    bead2_z1 = lid_cap_h + snap_depth_2;

    // One continuous surface of revolution. The cap connects the internal plug,
    // central compression post, and external anti-peel skirt.
    rotate_extrude()
        polygon(points=[
            [0, 0],
            [cap_r, 0],
            [cap_r, lid_cap_h],
            [skirt_outer_r, lid_cap_h],
            [skirt_outer_r, skirt_top_z],
            [skirt_inner_r, skirt_top_z],
            [skirt_inner_r, lid_cap_h],
            [plug_outer_r, lid_cap_h],
            [plug_outer_r, bead1_z0],
            [bead_r, bead1_z0],
            [bead_r, bead1_z1],
            [plug_outer_r, bead1_z1],
            [plug_outer_r, bead2_z0],
            [bead_r, bead2_z0],
            [bead_r, bead2_z1],
            [plug_outer_r, bead2_z1],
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
    translate([0, 0, bottom_h + lid_cap_h])
        rotate([180, 0, 0])
            color([0.08, 0.90, 0.35, 0.70]) press_lid();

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
    translate([-45, 0, 0]) bottom_cup();
    translate([45, 0, 0]) press_lid();
} else {
    assembly();
}
