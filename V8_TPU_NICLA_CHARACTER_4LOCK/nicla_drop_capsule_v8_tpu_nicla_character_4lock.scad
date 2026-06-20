/*
  Arduino Nicla Sense ME drop-test capsule V8
  Units: mm

  Purpose:
  - Nicla-sized TPU 95A enclosure using the V6 press-fit dual-lock concept.
  - Updated to four shallow internal lock ribs/grooves.
  - External character/goggle style inspired by the reference photo.
  - No arms, to avoid weak protrusions during drop impact.

  CLI export selector:
    0 = assembly/reference
    1 = v8_tpu_bottom_character_cup_4lock
    2 = v8_tpu_press_lid_4lock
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

// Body geometry, kept close to V6 Nicla-sized envelope.
outer_d = 62.0;
inner_d = 55.0;
bottom_h = 33.0;
floor_thick = 3.5;

// Lid geometry.
lid_cap_d = 67.0;
lid_cap_h = 4.2;
plug_depth = 15.5;
plug_od = 54.6;
plug_inner_d = 44.5;
outer_skirt_outer_d = 67.0;
outer_skirt_inner_d = 62.8;
outer_skirt_h = 8.0;

// Four shallow TPU lock ribs. Depths are measured downward from cup top.
snap_bead_d = 56.75;
snap_bead_h = 1.05;
snap_groove_d = 57.55;
snap_groove_h = 1.35;
snap_depths = [3.4, 6.6, 9.8, 13.0];
entry_chamfer_h = 1.8;

// Internal retention for battery + Nicla.
rail_wall = 2.0;
rail_extra = 4.0;
board_gap_above_battery = 2.0;
board_post_d = 4.0;
board_post_h = 15.0;
board_lip_h = 1.2;
lid_pad_xy = nicla_xy + 8.0;
lid_pad_h = 16.0;

// Decorative character features. Front is negative Y.
front_y = -outer_d / 2;
goggle_z = 23.0;
goggle_x = 13.2;
goggle_ring_od = 20.0;
goggle_ring_id = 13.8;
goggle_depth = 3.0;
eye_d = 14.8;
mouth_z = 13.5;

module rounded_rect_2d(x, y, r) {
    hull() {
        translate([ x/2-r,  y/2-r]) circle(r=r);
        translate([-x/2+r,  y/2-r]) circle(r=r);
        translate([ x/2-r, -y/2+r]) circle(r=r);
        translate([-x/2+r, -y/2+r]) circle(r=r);
    }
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

module goggle_ring(xpos) {
    translate([xpos, front_y + 1.2, goggle_z])
        rotate([90, 0, 0])
            linear_extrude(height=goggle_depth)
                difference() {
                    circle(d=goggle_ring_od);
                    circle(d=goggle_ring_id);
                }
}

module eye_disc(xpos) {
    translate([xpos, front_y + 0.4, goggle_z])
        rotate([90, 0, 0])
            cylinder(d=eye_d, h=2.0);
}

module goggle_bridge() {
    translate([0, front_y + 0.6, goggle_z])
        cube([8.0, 4.0, 3.0], center=true);
}

module mouth_mark() {
    translate([0, front_y + 0.5, mouth_z])
        rotate([90, 0, 0])
            linear_extrude(height=1.6)
                rounded_rect_2d(22.0, 2.0, 1.0);
}

module character_features() {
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
            soft_outer_body(outer_d, bottom_h);

            translate([0, 0, floor_thick])
                cylinder(d=inner_d, h=bottom_h - floor_thick + 0.2);

            for (dpth = snap_depths) {
                snap_groove_at_depth(dpth);
            }

            translate([0, 0, bottom_h - entry_chamfer_h])
                cylinder(d1=inner_d, d2=inner_d + 2.6, h=entry_chamfer_h + 0.05);
        }

        battery_pocket();
        nicla_retainers();
        character_features();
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

module assembly() {
    color([0.02, 0.02, 0.02, 0.85]) bottom_cup();
    translate([0, 0, bottom_h + lid_cap_h])
        rotate([180, 0, 0])
            color([0.05, 0.05, 0.05, 0.70]) press_lid();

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
