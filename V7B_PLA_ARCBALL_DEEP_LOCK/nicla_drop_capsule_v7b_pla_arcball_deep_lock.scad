/*
  Arduino/Nicla ArcBall secondary containment capsule V7B
  Units: mm

  Purpose:
  - Keep the V6 dual-lock style, but redesign the inside for an already
    printed ArcBall instead of direct Nicla/battery retention.
  - Intended material: TPU 95A for the outer secondary box.
  - The ArcBall contains the sensor; this outer shell is a sacrificial
    secondary containment and impact spreader.

  Measured source STL:
  - ArcBall-D50.stl.stl is a multi-part STL.
  - Main printed ball halves measure about 52.5 mm diameter.
  - V7B uses a 56.5 mm internal ball clearance diameter.

  CLI export selector:
    0 = assembly/reference
    1 = v7b_tpu95_bottom_arcball_cup
    2 = v7b_tpu95_press_lid_six_rib_deep_lock
    9 = both parts flat for preview
*/

$fn = 160;
part_id = 0;

// ArcBall fit envelope.
ball_measured_d = 52.5;
ball_clear_d = 56.5;

// TPU 95A body geometry.
outer_d = 72.0;
bottom_h = 60.0;
floor_thick = 4.0;
lower_cavity_d = ball_clear_d;

// Deep lid receiver and closure.
receiver_d = 61.2;
plug_od = 60.2;
plug_inner_d = ball_clear_d;
plug_depth = 27.0;
lid_cap_d = 76.0;
lid_cap_h = 5.0;

// TPU 95A retention ribs: repeated shallow ribs reduce edge-peel opening.
rib_d = 61.05;
rib_h = 0.8;
groove_d = 61.75;
groove_h = 1.15;
lock_depths = [4.0, 7.5, 11.0, 14.5, 18.0, 21.5];

// External anti-peel skirt.
outer_skirt_outer_d = 76.0;
outer_skirt_inner_d = 72.8;
outer_skirt_h = 12.0;

// Top opening lead-in.
entry_chamfer_h = 2.0;

// Recessed outside lid label. The lid prints cap-down, so the text is mirrored
// in CAD and cut into the bed-facing exterior surface.
label_cut_depth = 0.6;
label_font = "Liberation Sans:style=Bold";

module soft_outer_body(d, h) {
    union() {
        translate([0, 0, 1.2]) cylinder(d=d, h=h-2.4);
        cylinder(d1=d-3.0, d2=d, h=1.2);
        translate([0, 0, h-1.2]) cylinder(d1=d, d2=d-1.0, h=1.2);
    }
}

module retention_groove(depth) {
    translate([0, 0, bottom_h - depth + rib_h/2])
        cylinder(d=groove_d, h=groove_h, center=true);
}

module bottom_cup() {
    difference() {
        soft_outer_body(outer_d, bottom_h);

        // Lower ball cavity. The ArcBall sits fully inside the bottom cup.
        translate([0, 0, floor_thick])
            cylinder(d=lower_cavity_d, h=bottom_h - floor_thick + 0.2);

        // Wider upper receiver for the deep lid plug.
        translate([0, 0, bottom_h - plug_depth - 0.2])
            cylinder(d=receiver_d, h=plug_depth + 0.4);

        // Six shallow retention grooves.
        for (dpth = lock_depths) {
            retention_groove(dpth);
        }

        // Chamfered mouth for easier lid insertion.
        translate([0, 0, bottom_h - entry_chamfer_h])
            cylinder(d1=receiver_d, d2=receiver_d + 2.4, h=entry_chamfer_h + 0.05);
    }
}

module retention_rib(depth) {
    z1 = lid_cap_h + depth;
    z0 = z1 - rib_h;
    rib_r = rib_d / 2;
    plug_r = plug_od / 2;

    // Local outward rib on the plug profile.
    polygon(points=[
        [plug_r, z0],
        [rib_r, z0],
        [rib_r, z1],
        [plug_r, z1]
    ]);
}

module press_lid() {
    cap_r = lid_cap_d / 2;
    plug_outer_r = plug_od / 2;
    plug_inner_r = plug_inner_d / 2;
    skirt_outer_r = outer_skirt_outer_d / 2;
    skirt_inner_r = outer_skirt_inner_d / 2;
    plug_top_z = lid_cap_h + plug_depth;
    skirt_top_z = lid_cap_h + outer_skirt_h;

    difference() {
        // One connected body of revolution: cap, deep plug, shallow ribs, and
        // external skirt. Printed with the cap on the bed and plug/skirt upward.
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
                [plug_outer_r, lid_cap_h + lock_depths[0] - rib_h],
                [rib_d/2, lid_cap_h + lock_depths[0] - rib_h],
                [rib_d/2, lid_cap_h + lock_depths[0]],
                [plug_outer_r, lid_cap_h + lock_depths[0]],
                [plug_outer_r, lid_cap_h + lock_depths[1] - rib_h],
                [rib_d/2, lid_cap_h + lock_depths[1] - rib_h],
                [rib_d/2, lid_cap_h + lock_depths[1]],
                [plug_outer_r, lid_cap_h + lock_depths[1]],
                [plug_outer_r, lid_cap_h + lock_depths[2] - rib_h],
                [rib_d/2, lid_cap_h + lock_depths[2] - rib_h],
                [rib_d/2, lid_cap_h + lock_depths[2]],
                [plug_outer_r, lid_cap_h + lock_depths[2]],
                [plug_outer_r, lid_cap_h + lock_depths[3] - rib_h],
                [rib_d/2, lid_cap_h + lock_depths[3] - rib_h],
                [rib_d/2, lid_cap_h + lock_depths[3]],
                [plug_outer_r, lid_cap_h + lock_depths[3]],
                [plug_outer_r, lid_cap_h + lock_depths[4] - rib_h],
                [rib_d/2, lid_cap_h + lock_depths[4] - rib_h],
                [rib_d/2, lid_cap_h + lock_depths[4]],
                [plug_outer_r, lid_cap_h + lock_depths[4]],
                [plug_outer_r, lid_cap_h + lock_depths[5] - rib_h],
                [rib_d/2, lid_cap_h + lock_depths[5] - rib_h],
                [rib_d/2, lid_cap_h + lock_depths[5]],
                [plug_outer_r, lid_cap_h + lock_depths[5]],
                [plug_outer_r, plug_top_z],
                [plug_inner_r, plug_top_z],
                [plug_inner_r, lid_cap_h],
                [0, lid_cap_h]
            ]);

        lid_label_cut();
    }
}

module lid_label_cut() {
    translate([0, 0, -0.05])
        mirror([1, 0, 0])
            linear_extrude(height=label_cut_depth + 0.1)
                union() {
                    translate([0, 8.5])
                        text("SPAI-SS26 CHL", size=5.0, font=label_font,
                             halign="center", valign="center");
                    translate([0, -1.5])
                        text("AK  MFS  KP  AP", size=5.0, font=label_font,
                             halign="center", valign="center");
                }
}

module assembly() {
    color([0.9, 0.9, 0.9, 0.65]) bottom_cup();
    translate([0, 0, bottom_h + lid_cap_h])
        rotate([180, 0, 0])
            color([0.2, 0.6, 1.0, 0.65]) press_lid();

    // Reference ArcBall fit envelope only.
    %translate([0, 0, floor_thick + ball_clear_d/2])
        sphere(d=ball_clear_d);
}

if (part_id == 1) {
    bottom_cup();
} else if (part_id == 2) {
    press_lid();
} else if (part_id == 9) {
    translate([-50, 0, 0]) bottom_cup();
    translate([50, 0, 0]) press_lid();
} else {
    assembly();
}
