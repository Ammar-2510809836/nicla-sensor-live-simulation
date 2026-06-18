// ============================================================
//  BLACKBOX CHALLENGE — Floating Capsule in Spherical Shell
//  FH Kufstein Tirol · Rapid Prototyping · Drop: 3 m on concrete
//
//  Printer  : Creality K1 Max
//  Material : TPU (95A), all parts. No adhesives — threaded joints
//             and a clamped suspension spider only.
//  Payload  : Arduino Nicla Sense ME (22.86 x 22.86 x ~6 mm)
//             LiPo 3.7 V 250 mAh (~30 x 20 x 4 mm)
//
//  ---------------- DROP PHYSICS (documented math) ----------------
//  h = 3 m  ->  impact velocity v = sqrt(2*g*h) = 7.67 m/s
//  Total mass estimate m ~ 0.140 kg -> E = m*g*h ~ 4.1 J
//  Capsule suspension travel s ~ 16 mm radial / ~29 mm axial
//  Mean deceleration of inner capsule a = v^2/(2s)
//      radial worst case: 58.86 / 0.032 ~ 1840 m/s^2 ~ 188 g
//  Electronics tolerate >1000 g; spider + TPU shell flex reduce
//  the real peak further. Set BHI260AP accel range to +/-16 g.
//
//  ---------------- CONCEPT ----------------
//  5 printed parts, zero glue:
//   1) shell_bottom : hemisphere, external 4-start thread at equator
//   2) shell_top    : hemisphere + skirt, internal thread
//   3) spider       : flat 6-spoke suspension disk; its rim is
//                     CLAMPED between the two shell halves when the
//                     thread is tightened; its hub snaps between two
//                     ribs on the capsule (TPU stretches over rib)
//   4) capsule      : cylindrical pod for Nicla + LiPo
//   5) capsule_lid  : threaded plug, 2-start thread
//
//  Render one part:  set  part = "shell_bottom" | "shell_top" |
//        "spider" | "capsule" | "capsule_lid" | "assembly" | "plate"
//
//  K1 Max TPU print notes:
//   - shells: equator face on bed, dome up, no supports (poles are
//     flattened to print the closing cap cleanly)
//   - spider flat, capsule base-down, lid flange-down
//   - 0.2 mm layers, 3-4 walls, 15-20 % gyroid infill,
//     slow outer wall (~30 mm/s), retraction low, fan ~50 %
// ============================================================

part = "assembly";          // <-- change me
cross_section = true;       // halves the assembly view

$fa = 3; $fs = 0.4;
eps = 0.01;

// ---------------- PAYLOAD (measure & adjust!) ----------------
nicla_xy   = 22.86;             // board edge
nicla_diag = nicla_xy * sqrt(2);            // 32.33 mm
batt_l = 30; batt_w = 20; batt_t = 4;
batt_diag = sqrt(batt_l*batt_l + batt_w*batt_w);  // 36.06 mm

// ---------------- CAPSULE ----------------
cav_r      = 18.4;              // cavity Ø36.8 — fits battery diagonal
cap_wall   = 2.6;
cap_body_r = cav_r + cap_wall;  // 21.0 -> Ø42
cap_base_t = 2.5;
cav_depth  = 18.5;              // free depth under plug = 12.5 mm
cap_h      = cap_base_t + cav_depth;   // 21.0

// capsule lid (plug), 2-start internal thread in capsule top
lid_th_root  = 18.1;            // male root radius
lid_th_depth = 1.3;
lid_th_lead  = 8;  lid_th_starts = 2;   // pitch 4 mm
lid_th_h     = 6;
lid_clr      = 0.30;            // radial fit clearance (TPU)
lid_flange_t = 2.5;

// suspension ribs on capsule (spider hub snaps in between)
rib_r   = 24;                   // Ø48
rib_t   = 2.0;
rib_gap = 3.4;                  // groove width for hub
rib_z   = 6.5;                  // lower rib bottom height

// ---------------- SPIDER (suspension disk) ----------------
sp_t       = 2.6;               // thickness (fits rib_gap w/ play)
hub_ri     = 20.7;              // ID 41.4 grips Ø42 body (0.3 interf.)
hub_ro     = 24.5;
rim_ri     = 38.0;
rim_ro     = 42.4;              // must pass female bore (42.95)
n_spokes   = 6;
spoke_d    = 4.5;               // spoke width (= compliance tuning!)
spoke_sweep= 45;                // tangential angle -> radial+axial flex

// ---------------- OUTER SHELL ----------------
sh_or   = 45;                   // sphere outer r -> Ø90
sh_wall = 3;
sh_ir   = sh_or - sh_wall;      // 42
throat_r = 39.5;                // bore of threaded neck zone
th_zone  = 12;                  // male thread zone height
pole_flat = 44;                 // flatten poles at |z|=44 (Ø~19 pad)

// shell thread: 4-start trapezoidal
sh_th_root  = 42.5;             // male root radius
sh_th_depth = 2.0;
sh_th_lead  = 24; sh_th_starts = 4;   // pitch 6 mm, ~half-turn lock
sh_clr      = 0.45;
skirt_len   = 13;
skirt_or    = 47.5;             // skirt OD 95 (widest point)

// ---------------- SANITY CHECKS (OpenSCAD verifies the math) ----
assert(2*cav_r > batt_diag + 0.6, "battery won't fit cavity");
assert(2*cav_r > nicla_diag + 0.6, "Nicla won't fit cavity");
assert(cav_depth - lid_th_h >= batt_t + 7.5, "stack too tall under plug");
assert(rim_ro < sh_th_root + sh_clr - 0.05, "spider rim can't pass bore");
assert(throat_r - rib_r >= 14, "radial suspension travel < 14 mm");
assert(sh_ir - (cap_h + lid_flange_t) > 15, "axial travel too small");
echo(str("Radial travel: ", throat_r - rib_r, " mm"));
echo(str("Impact v = ", sqrt(2*9.81*3), " m/s"));

// ============================================================
//  THREAD GENERATOR  (no libraries needed)
//  Solid core + helical trapezoid teeth via twisted extrusion.
//  Subtract it (with clr) to make the matching internal thread.
// ============================================================
module thread_solid(r_root, depth, lead, starts, h, clr=0, t1=3.5, t2=1.2){
    rr = r_root + clr;
    rc = rr + depth;
    linear_extrude(height=h, twist=-360*h/lead,
                   slices=max(24, ceil(h*4)), convexity=10)
        union(){
            circle(r=rr);
            for(i=[0:starts-1]) rotate(i*360/starts)
                polygon([[rr-1,-t1],[rc,-t2],[rc,t2],[rr-1,t1]]);
        }
}

// ============================================================
//  PART 1 — SHELL BOTTOM  (rim face at z=0, dome below)
// ============================================================
module shell_bottom(){
    difference(){
        union(){
            // hemisphere below thread zone
            intersection(){
                sphere(r=sh_or);
                translate([0,0,-sh_or-th_zone])
                    cylinder(r=sh_or+1, h=sh_or);  // z in [-57,-12]... cap below
            }
            // threaded neck zone
            translate([0,0,-th_zone])
                thread_solid(sh_th_root, sh_th_depth, sh_th_lead,
                             sh_th_starts, th_zone, clr=0, t1=4, t2=1.4);
        }
        // inner cavity
        sphere(r=sh_ir);
        translate([0,0,-th_zone-eps]) cylinder(r=throat_r, h=th_zone+1);
        // flatten pole (printable closing cap)
        translate([0,0,-pole_flat-sh_or]) cylinder(r=sh_or+2, h=sh_or, center=false);
        // remove everything above rim
        translate([0,0,0]) cylinder(r=sh_or+5, h=sh_or);
    }
}

// ============================================================
//  PART 2 — SHELL TOP  (equator at z=0, dome above, skirt below)
// ============================================================
module shell_top(){
    union(){
        // dome
        difference(){
            intersection(){ sphere(r=sh_or); cylinder(r=sh_or+1, h=sh_or); }
            sphere(r=sh_ir);
            translate([0,0,pole_flat]) cylinder(r=sh_or+2, h=sh_or);
        }
        // internally threaded skirt
        translate([0,0,-skirt_len])
            difference(){
                cylinder(r=skirt_or, h=skirt_len+eps);
                translate([0,0,-eps])
                    thread_solid(sh_th_root, sh_th_depth, sh_th_lead,
                                 sh_th_starts, skirt_len+1,
                                 clr=sh_clr, t1=4, t2=1.4);
            }
    }
}

// ============================================================
//  PART 3 — SUSPENSION SPIDER (print flat)
// ============================================================
module spider(){
    linear_extrude(height=sp_t, convexity=10){
        // hub ring
        difference(){ circle(r=hub_ro); circle(r=hub_ri); }
        // rim ring
        difference(){ circle(r=rim_ro); circle(r=rim_ri); }
        // tangential spokes (flex radially AND axially)
        for(i=[0:n_spokes-1]) rotate(i*360/n_spokes)
            hull(){
                translate([hub_ro-1.5,0]) circle(d=spoke_d);
                rotate(spoke_sweep) translate([rim_ri+1,0]) circle(d=spoke_d);
            }
    }
}

// ============================================================
//  PART 4 — CAPSULE BODY (base at z=0)
// ============================================================
module capsule(){
    difference(){
        union(){
            cylinder(r=cap_body_r, h=cap_h);
            // two snap ribs for the spider hub
            translate([0,0,rib_z])               cylinder(r=rib_r, h=rib_t);
            translate([0,0,rib_z+rib_t+rib_gap]) cylinder(r=rib_r, h=rib_t);
        }
        // cavity
        translate([0,0,cap_base_t]) cylinder(r=cav_r, h=cap_h);
        // internal thread for plug (cut into top of wall)
        translate([0,0,cap_h-lid_th_h])
            thread_solid(lid_th_root, lid_th_depth, lid_th_lead,
                         lid_th_starts, lid_th_h+eps,
                         clr=lid_clr, t1=2.2, t2=0.9);
    }
}

// ============================================================
//  PART 5 — CAPSULE LID (threaded plug; print flange-down)
// ============================================================
module capsule_lid(){
    union(){
        cylinder(r=cap_body_r, h=lid_flange_t);          // flange
        translate([0,0,lid_flange_t-eps])
            thread_solid(lid_th_root, lid_th_depth, lid_th_lead,
                         lid_th_starts, lid_th_h-0.4,
                         clr=0, t1=2.2, t2=0.9);
        // grip bars on flange underside? -> coin slot on top instead
    }
}
// (tip: add a coin slot by subtracting a 2x10 mm bar if you like)

// ============================================================
//  ASSEMBLY VIEW
// ============================================================
module assembly(){
    sp_mid = sp_t/2;                      // spider sits on rim z=0
    cap_groove_mid = rib_z + rib_t + rib_gap/2;
    top_eq = sp_t - 0.4;                  // shell_top clamps spider

    difference(){
        union(){
            color("SteelBlue")   shell_bottom();
            color("SkyBlue")     translate([0,0,top_eq]) shell_top();
            color("Orange")      spider();
            color("Tomato")      translate([0,0,sp_mid-cap_groove_mid]) capsule();
            color("FireBrick")
                translate([0,0,sp_mid-cap_groove_mid+cap_h+lid_flange_t])
                    rotate([180,0,0]) capsule_lid();
        }
        if(cross_section) translate([0,-200,-200]) cube(400);
    }
}

// ============================================================
//  PRINT PLATE — all parts in print orientation
// ============================================================
module plate(){
    rotate([180,0,0]) shell_bottom();   // rim on bed, dome up
    translate([115,0,skirt_len]) shell_top();
    translate([220,0,0]) spider();
    translate([220,70,0]) capsule();
    translate([220,-60,0]) capsule_lid();
}

// ---------------- dispatcher ----------------
if (part=="assembly")     assembly();
if (part=="shell_bottom") rotate([180,0,0]) shell_bottom();  // print orientation
if (part=="shell_top")    translate([0,0,skirt_len]) shell_top();
if (part=="spider")       spider();
if (part=="capsule")      capsule();
if (part=="capsule_lid")  capsule_lid();
if (part=="plate")        plate();
