/*
  Arduino Nicla Sense ME TPU robot capsule V10
  Units: mm

  Two printable parts:
    1 = v10_tpu_robot_body_cup_4lock_deep
    2 = v10_tpu_robot_head_lid_4lock_deep
    9 = both parts flat for preview

  Design intent:
  - TPU 95A on a Creality printer.
  - Nicla Sense ME plus small 3.6 V cell.
  - Four deeper snap locks so the head/neck plug resists peel-out in drops.
*/

$fn = 56;
part_id = 0;

// Hardware dimensions from the project logbook.
nicla_xy = 22.86;
nicla_thick = 2.0;
battery_x = 30.0;
battery_y = 20.0;
battery_z = 6.0;

// Body/cup.
body_h = 40.0;
body_max_d = 64.0;
body_top_d = 61.5;
body_base_d = 60.0;
inner_d = 55.0;
floor_thick = 3.6;
entry_chamfer_h = 2.0;

// Deep four-lock TPU closure.
plug_depth = 19.5;
plug_od = 54.45;
plug_inner_d = 43.0;
snap_bead_d = 57.10;
snap_bead_h = 1.25;
snap_groove_d = 58.05;
snap_groove_h = 1.65;
snap_depths = [4.0, 7.9, 11.8, 15.7];

// External anti-peel skirt around the neck.
skirt_outer_d = 67.0;
skirt_inner_d = 62.7;
skirt_h = 10.0;

// Head exterior.
head_x = 66.0;
head_y = 54.0;
head_z = 34.0;
head_corner_r = 8.0;
head_lift = 2.0;
antenna_stem_d = 8.0;
antenna_ball_d = 11.0;
ear_d = 16.0;
ear_depth = 7.0;

// Internal retention.
rail_wall = 2.0;
rail_extra = 4.0;
board_gap_above_battery = 2.0;
board_post_d = 4.0;
board_post_h = 17.0;
board_lip_h = 1.2;
lid_pad_xy = nicla_xy + 8.0;
lid_pad_h = 17.0;

// Character details. Front is negative Y.
front_y = -head_y / 2;
eye_x = 13.0;
eye_z = 18.0;
eye_ring_od = 18.5;
eye_ring_id = 12.2;
eye_depth = 3.0;
mouth_z = 8.0;

module rounded_rect_2d(x, y, r) {
    hull() {
        translate([ x/2-r,  y/2-r]) circle(r=r);
        translate([-x/2+r,  y/2-r]) circle(r=r);
        translate([ x/2-r, -y/2+r]) circle(r=r);
        translate([-x/2+r, -y/2+r]) circle(r=r);
    }
}

module rounded_box(size, r) {
    hull() {
        for (sx=[-1,1], sy=[-1,1])
            translate([sx*(size[0]/2-r), sy*(size[1]/2-r), 0])
                cylinder(r=r, h=size[2], center=true);
    }
}

module tapered_body_outer() {
    rotate_extrude()
        polygon(points=[
            [0, 0],
            [body_base_d/2, 0],
            [body_max_d/2, 7.0],
            [body_max_d/2, 27.0],
            [body_top_d/2, body_h],
            [0, body_h]
        ]);
}

module snap_groove_at_depth(depth) {
    translate([0, 0, body_h - depth])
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
                cube([5.0, 2.7, board_lip_h], center=true);
    }
}

module arm(side) {
    translate([side*36.0, -6.0, 22.0])
        rotate([0, 90, 0])
            cylinder(d=11.0, h=18.0, center=true);
    translate([side*46.0, -9.0, 18.0])
        rotate([0, side*18, 0])
            scale([1.0, 0.85, 0.75])
                sphere(d=13.0);
}

module leg(side) {
    translate([side*15.0, 0.5, -2.0])
        rotate([8, side*15, 0])
            cylinder(d=9.0, h=14.0, center=true);
    translate([side*18.0, -3.5, -9.0])
        scale([1.45, 1.0, 0.55])
            sphere(d=14.0);
}

module body_cup() {
    render(convexity=10)
    union() {
        difference() {
            tapered_body_outer();

            translate([0, 0, floor_thick])
                cylinder(d=inner_d, h=body_h - floor_thick + 0.4);

            for (dpth = snap_depths)
                snap_groove_at_depth(dpth);

            translate([0, 0, body_h - entry_chamfer_h])
                cylinder(d1=inner_d, d2=inner_d + 3.0, h=entry_chamfer_h + 0.05);
        }

        battery_pocket();
        nicla_retainers();

        // Rounded neck collar, shallow so the head skirt can cover it.
        translate([0, 0, body_h - 2.0])
            difference() {
                cylinder(d=64.0, h=2.0);
                translate([0, 0, -0.1]) cylinder(d=inner_d + 1.0, h=2.3);
            }

        arm(-1);
        arm(1);
        leg(-1);
        leg(1);
    }
}

module lid_lock_core_assembled() {
    plug_outer_r = plug_od / 2;
    plug_inner_r = plug_inner_d / 2;
    bead_r = snap_bead_d / 2;
    pad_r = lid_pad_xy / 2;
    skirt_outer_r = skirt_outer_d / 2;
    skirt_inner_r = skirt_inner_d / 2;

    rotate_extrude()
        polygon(points=[
            [0, -plug_depth],
            [plug_outer_r, -plug_depth],

            [plug_outer_r, -snap_depths[3]],
            [bead_r, -snap_depths[3]],
            [bead_r, -snap_depths[3] + snap_bead_h],
            [plug_outer_r, -snap_depths[3] + snap_bead_h],

            [plug_outer_r, -snap_depths[2]],
            [bead_r, -snap_depths[2]],
            [bead_r, -snap_depths[2] + snap_bead_h],
            [plug_outer_r, -snap_depths[2] + snap_bead_h],

            [plug_outer_r, -snap_depths[1]],
            [bead_r, -snap_depths[1]],
            [bead_r, -snap_depths[1] + snap_bead_h],
            [plug_outer_r, -snap_depths[1] + snap_bead_h],

            [plug_outer_r, -snap_depths[0]],
            [bead_r, -snap_depths[0]],
            [bead_r, -snap_depths[0] + snap_bead_h],
            [plug_outer_r, -snap_depths[0] + snap_bead_h],

            [plug_outer_r, 0],
            [skirt_inner_r, 0],
            [skirt_inner_r, -skirt_h],
            [skirt_outer_r, -skirt_h],
            [skirt_outer_r, 0],
            [pad_r, 0],
            [pad_r, -lid_pad_h],
            [plug_inner_r, -lid_pad_h],
            [plug_inner_r, -plug_depth],
            [0, -plug_depth]
        ]);
}

module eye_ring(xpos) {
    translate([xpos, front_y - 1.0, head_lift + eye_z])
        rotate([90, 0, 0])
            linear_extrude(height=eye_depth)
                difference() {
                    circle(d=eye_ring_od);
                    circle(d=eye_ring_id);
                }
}

module eye_disc(xpos) {
    translate([xpos, front_y - 2.0, head_lift + eye_z])
        rotate([90, 0, 0])
            cylinder(d=eye_ring_id + 0.8, h=1.8);
}

module mouth_mark() {
    translate([0, front_y - 1.2, head_lift + mouth_z])
        rotate([90, 0, 0])
            linear_extrude(height=1.4)
                rounded_rect_2d(20.0, 2.2, 1.0);
}

module ear(side) {
    translate([side*(head_x/2 + 1.8), 0, head_lift + 17.0])
        rotate([0, 90, 0])
            cylinder(d=ear_d, h=ear_depth, center=true);
}

module antenna() {
    translate([0, 0, head_lift + head_z + 1.5])
        cylinder(d=antenna_stem_d, h=7.0);
    translate([0, 0, head_lift + head_z + 10.5])
        sphere(d=antenna_ball_d);
}

module robot_head_assembled() {
    render(convexity=10)
    union() {
        lid_lock_core_assembled();

        translate([0, 0, head_lift + head_z/2])
            rounded_box([head_x, head_y, head_z], head_corner_r);

        eye_ring(-eye_x);
        eye_ring(eye_x);
        eye_disc(-eye_x);
        eye_disc(eye_x);
        mouth_mark();
        ear(-1);
        ear(1);
        antenna();
    }
}

// Print orientation: plug and skirt start on the bed, head upward.
module robot_head_print_orientation() {
    translate([0, 0, plug_depth])
        robot_head_assembled();
}

module assembly() {
    body_cup();
    translate([0, 0, body_h])
        robot_head_assembled();

    %translate([0, 0, floor_thick + battery_z/2])
        cube([battery_x, battery_y, battery_z], center=true);

    %translate([0, 0, floor_thick + battery_z + board_gap_above_battery + nicla_thick/2])
        cube([nicla_xy, nicla_xy, nicla_thick], center=true);
}

if (part_id == 1) {
    body_cup();
} else if (part_id == 2) {
    robot_head_print_orientation();
} else if (part_id == 9) {
    translate([-60, 0, 10]) body_cup();
    translate([60, 0, 0]) robot_head_print_orientation();
} else {
    assembly();
}
