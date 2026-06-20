/*
  Arduino Nicla Sense ME rounded character capsule V9
  Units: mm

  Purpose:
  - Closer to the reference photo than V8:
    rounded lower body, domed head/lid, front goggles, no arms.
  - Nicla Sense ME + small LiPo internal retention.
  - TPU 95A.
  - Four shallow internal snap locks based on the V6 lock concept.

  CLI export selector:
    0 = assembly/reference
    1 = v9_tpu_rounded_body_cup_4lock
    2 = v9_tpu_domed_head_lid_4lock
    9 = both parts flat for preview
*/

$fn = 112;
part_id = 0;

// Hardware assumptions.
nicla_xy = 22.86;
nicla_thick = 2.0;
battery_x = 30.0;
battery_y = 20.0;
battery_z = 6.0;

// Lower rounded body/cup.
body_max_d = 64.0;
body_top_d = 61.5;
body_base_d = 47.0;
inner_d = 55.0;
bottom_h = 34.0;
floor_thick = 3.5;

// Domed head/lid.
lid_cap_d = 67.0;
lid_cap_h = 4.0;
head_h = 17.0;
plug_depth = 15.5;
plug_od = 54.6;
plug_inner_d = 44.5;
outer_skirt_outer_d = 67.0;
outer_skirt_inner_d = 62.8;
outer_skirt_h = 8.0;

// Four shallow TPU lock ribs/grooves. Depths measured downward from cup top.
snap_bead_d = 56.75;
snap_bead_h = 1.05;
snap_groove_d = 57.55;
snap_groove_h = 1.35;
snap_depths = [3.4, 6.6, 9.8, 13.0];
entry_chamfer_h = 1.8;

// Internal retention.
rail_wall = 2.0;
rail_extra = 4.0;
board_gap_above_battery = 2.0;
board_post_d = 4.0;
board_post_h = 15.0;
board_lip_h = 1.2;
lid_pad_xy = nicla_xy + 8.0;
lid_pad_h = 16.0;

// Character front details. Front is negative Y.
front_y = -body_max_d / 2;
goggle_z = 25.0;
goggle_x = 13.0;
goggle_ring_od = 20.5;
goggle_ring_id = 13.2;
goggle_depth = 4.2;
eye_d = 14.8;
mouth_z = 14.0;

module rounded_rect_2d(x, y, r) {
    hull() {
        translate([ x/2-r,  y/2-r]) circle(r=r);
        translate([-x/2+r,  y/2-r]) circle(r=r);
        translate([ x/2-r, -y/2+r]) circle(r=r);
        translate([-x/2+r, -y/2+r]) circle(r=r);
    }
}

module rounded_body_outer() {
    rotate_extrude()
        polygon(points=[
            [0, 0],
            [body_base_d/2, 0],
            [body_max_d/2, 5.0],
            [body_max_d/2, 23.0],
            [body_top_d/2, bottom_h],
            [0, bottom_h]
        ]);
}

module snap_groove_at_depth(depth) {
    translate([0, 0, bottom_h - depth + snap_bead_h/2])
        cylinder(d=snap_groove_d, h=snap_groove_h, center=true);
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
    for (sx=[-1,1], sy=[-1,1]) {
        translate([sx*(nicla_xy/2 + 2.0), sy*(nicla_xy/2 + 2.0), floor_thick])
            cylinder(d=board_post_d, h=board_post_h);

        translate([sx*(nicla_xy/2 + 2.0), sy*(nicla_xy/2 + 2.0),
                   floor_thick + battery_z + board_gap_above_battery + nicla_thick + 1.0])
            rotate([0, 0, sx*sy*25])
                cube([5.0, 2.6, board_lip_h], center=true);
    }
}

module goggle_ring(xpos) {
    translate([xpos, front_y + 1.6, goggle_z])
        rotate([90, 0, 0])
            linear_extrude(height=goggle_depth)
                difference() {
                    circle(d=goggle_ring_od);
                    circle(d=goggle_ring_id);
                }
}

module eye_disc(xpos) {
    translate([xpos, front_y + 0.5, goggle_z])
        rotate([90, 0, 0])
            cylinder(d=eye_d, h=2.4);
}

module goggle_bridge() {
    translate([0, front_y + 0.8, goggle_z])
        cube([8.5, 4.0, 3.0], center=true);
}

module mouth_mark() {
    translate([0, front_y + 0.6, mouth_z])
        rotate([90, 0, 0])
            linear_extrude(height=1.5)
                rounded_rect_2d(21.0, 2.0, 1.0);
}

module front_features() {
    goggle_ring(-goggle_x);
    goggle_ring(goggle_x);
    eye_disc(-goggle_x);
    eye_disc(goggle_x);
    goggle_bridge();
    mouth_mark();
}

module bottom_cup() {
    render(convexity=10)
    union() {
        difference() {
            rounded_body_outer();

            translate([0, 0, floor_thick])
                cylinder(d=inner_d, h=bottom_h - floor_thick + 0.3);

            for (dpth = snap_depths)
                snap_groove_at_depth(dpth);

            translate([0, 0, bottom_h - entry_chamfer_h])
                cylinder(d1=inner_d, d2=inner_d + 2.8, h=entry_chamfer_h + 0.05);
        }

        battery_pocket();
        nicla_retainers();
        front_features();
    }
}

module lid_lock_core_assembled() {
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

            [plug_outer_r, lid_cap_h + snap_depths[0] - snap_bead_h],
            [bead_r, lid_cap_h + snap_depths[0] - snap_bead_h],
            [bead_r, lid_cap_h + snap_depths[0]],
            [plug_outer_r, lid_cap_h + snap_depths[0]],

            [plug_outer_r, lid_cap_h + snap_depths[1] - snap_bead_h],
            [bead_r, lid_cap_h + snap_depths[1] - snap_bead_h],
            [bead_r, lid_cap_h + snap_depths[1]],
            [plug_outer_r, lid_cap_h + snap_depths[1]],

            [plug_outer_r, lid_cap_h + snap_depths[2] - snap_bead_h],
            [bead_r, lid_cap_h + snap_depths[2] - snap_bead_h],
            [bead_r, lid_cap_h + snap_depths[2]],
            [plug_outer_r, lid_cap_h + snap_depths[2]],

            [plug_outer_r, lid_cap_h + snap_depths[3] - snap_bead_h],
            [bead_r, lid_cap_h + snap_depths[3] - snap_bead_h],
            [bead_r, lid_cap_h + snap_depths[3]],
            [plug_outer_r, lid_cap_h + snap_depths[3]],

            [plug_outer_r, plug_top_z],
            [plug_inner_r, plug_top_z],
            [plug_inner_r, lid_cap_h],
            [pad_r, lid_cap_h],
            [pad_r, pad_top_z],
            [0, pad_top_z]
        ]);
}

module dome_head_assembled() {
    rotate_extrude()
        polygon(points=[
            [0, -head_h],
            [13.0, -head_h + 1.8],
            [26.0, -head_h + 7.0],
            [lid_cap_d/2, -1.0],
            [lid_cap_d/2, 0],
            [0, 0]
        ]);
}

module lid_assembled() {
    render(convexity=10)
    union() {
        lid_lock_core_assembled();
        dome_head_assembled();
    }
}

// Print orientation: plug/skirt on the bed, rounded head upward.
module press_lid_print_orientation() {
    translate([0, 0, lid_cap_h + plug_depth])
        rotate([180, 0, 0])
            lid_assembled();
}

module assembly() {
    color([0.02, 0.02, 0.02, 0.88]) bottom_cup();
    translate([0, 0, bottom_h])
        color([0.04, 0.04, 0.04, 0.82])
            lid_assembled();

    %translate([0, 0, floor_thick + battery_z/2])
        cube([battery_x, battery_y, battery_z], center=true);

    %translate([0, 0, floor_thick + battery_z + board_gap_above_battery + nicla_thick/2])
        cube([nicla_xy, nicla_xy, nicla_thick], center=true);
}

if (part_id == 1) {
    bottom_cup();
} else if (part_id == 2) {
    press_lid_print_orientation();
} else if (part_id == 9) {
    translate([-50, 0, 0]) bottom_cup();
    translate([50, 0, 0]) press_lid_print_orientation();
} else {
    assembly();
}
