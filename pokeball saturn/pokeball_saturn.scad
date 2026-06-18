// ═══════════════════════════════════════════════════════════════════
//  POKEBALL SATURN  ·  Drop Protector for Nicla Sense ME
//  Blackbox Challenge · FH Kufstein Tirol · 24 June 2026
//
//  Concept: Three orbital rings (atom-style) surround the inner ball.
//  When dropped from any angle, a ring hits the ground first — not
//  the electronics. Pure snap-fit, ZERO adhesive or tape.
//
//  Hardware that must fit inside:
//    Nicla Sense ME board  : 22.86 × 22.86 × ~4 mm
//    Nicla LiPo battery    : ~25 × 15 × 5 mm
//    Combined (stacked)    : 25 × 25 × 9 mm  ──  diagonal ≈ 36 mm
//    Inner sphere diameter : 46 mm  → inner radius = 23 mm  ✓
//
//  Print settings (FDM PLA):
//    Bottom half : flat equatorial face DOWN  – no supports needed
//    Top half    : flat equatorial face DOWN  – no supports needed
//    Both parts  : 3–4 shells, 25% infill, 0.2 mm layers
// ═══════════════════════════════════════════════════════════════════

$fn = 128;   // Set to 64 for fast preview, 128 for export

// ───────────────────────────────────────────────────────
//  KEY DIMENSIONS  (all mm)
// ───────────────────────────────────────────────────────

// Ball shell
BR  = 26.5;       // ball outer radius   (measured from STL: Y=52.488 → r=26.244, +0.25 mm margin)
WT  = 3.0;        // shell wall thickness
IR  = BR - WT;    // inner cavity radius = 23.5 mm   Nicla diagonal/2 ≈ 18 mm  ✓

// Snap-fit at equatorial joint
//   Bottom half carries a snap BEAD on its inner rim.
//   Top half carries a matching GROOVE on its outer collar.
SNAP_H   = 3.0;   // height of the mating collar zone
SNAP_R   = 1.0;   // radial size of the bead / groove
CLR      = 0.3;   // FDM print clearance

// Orbital ring protection
OR  = 37;         // orbit radius  (torus centreline from ball centre)
TR  = 5.5;        // tube cross-section radius  →  tube Ø = 11 mm
//  Check clearance from ball surface:  OR - BR - TR = 37-26.5-5.5 = 5 mm  ✓
//  Ring sticks out beyond ball:         OR + TR - BR = 37+5.5-26.5 = 16 mm  ✓
//  At 3 m drop impact velocity ≈ 7.7 m/s; ring tube flex absorbs peak G

// Ring orientations (atom / electron-orbital style, matching sketch)
TILT    = 55;          // degrees each ring is tilted from horizontal
AZIMUTHS = [0, 60, 120];  // three rings evenly spread around vertical axis

// ───────────────────────────────────────────────────────
//  PRIMITIVE MODULES
// ───────────────────────────────────────────────────────

// One orbital ring (torus) in XZ plane, tilted TILT° from horizontal,
// rotated to azimuth AZ° around the vertical (Z) axis.
module orbital_ring(az) {
    rotate([0, 0, az])
    rotate([0, TILT, 0])
    rotate_extrude($fn = 128)
        translate([OR, 0, 0])
        circle(r = TR, $fn = 32);
}

// All three orbital rings
module all_rings() {
    for (az = AZIMUTHS) orbital_ring(az);
}

// Lower ring arcs only  (Z ≤ 0 — belong to bottom half)
module rings_lower() {
    intersection() {
        all_rings();
        translate([0, 0, -(OR + TR + 1)])
            cube(2 * (OR + TR + 2), center = true);
    }
}

// Upper ring arcs only  (Z ≥ 0 — belong to top half)
module rings_upper() {
    intersection() {
        all_rings();
        translate([0, 0, (OR + TR + 1)])
            cube(2 * (OR + TR + 2), center = true);
    }
}

// Hollow sphere shell (outer sphere minus inner sphere)
module shell() {
    difference() {
        sphere(r = BR);
        sphere(r = IR);
    }
}

// ───────────────────────────────────────────────────────
//  BOTTOM HALF
//  • Lower hemisphere shell (Z = -BR … 0)
//  • Solid flat base plate so no support is needed
//  • Snap BEAD on inner rim at equator
//  • Lower arcs of all three orbital rings
//  Print orientation: flip 180° so flat equatorial face sits on bed
// ───────────────────────────────────────────────────────
module bottom_half() {
    union() {
        // ── shell (lower hemisphere only) ──
        intersection() {
            shell();
            translate([0, 0, -BR])          // keep Z ≤ 0
                cube(2 * (BR + 1), center = true);
        }

        // ── solid base plate at the south pole ──
        translate([0, 0, -BR])
            cylinder(h = WT, r = IR - 0.1, $fn = 128);

        // ── snap BEAD on inner rim (sits at Z = -SNAP_H … 0) ──
        //    The bead is a thin ring projecting inward;
        //    the top half's outer collar presses past it.
        translate([0, 0, -SNAP_H])
        rotate_extrude($fn = 128)
            translate([IR - SNAP_R, 0, 0])
            circle(r = SNAP_R, $fn = 32);

        // ── lower arcs of the three orbital rings ──
        rings_lower();
    }
}

// ───────────────────────────────────────────────────────
//  TOP HALF
//  • Upper hemisphere shell (Z = 0 … BR)
//  • Outer collar that slides into bottom half (with snap groove)
//  • Upper arcs of all three orbital rings
//  Print orientation: flat equatorial face DOWN on bed
// ───────────────────────────────────────────────────────
module top_half() {
    difference() {
        union() {
            // ── shell (upper hemisphere only) ──
            intersection() {
                shell();
                translate([0, 0, BR])       // keep Z ≥ 0
                    cube(2 * (BR + 1), center = true);
            }

            // ── outer collar: fits inside bottom half opening ──
            //    Collar outer radius  = IR - CLR  (slides in with clearance)
            //    Collar inner radius  = IR - CLR - WT  (same wall thickness)
            //    Collar height        = SNAP_H + 1 mm
            translate([0, 0, -(SNAP_H + 1)])
            difference() {
                cylinder(h = SNAP_H + 1, r = IR - CLR, $fn = 128);
                cylinder(h = SNAP_H + 2, r = IR - CLR - WT, $fn = 128);
            }

            // ── upper arcs of the three orbital rings ──
            rings_upper();
        }

        // ── snap GROOVE on collar — recesses into which bottom bead locks ──
        translate([0, 0, -SNAP_H + 0.5])
        rotate_extrude($fn = 128)
            translate([IR - CLR - SNAP_R, 0, 0])
            circle(r = SNAP_R + CLR, $fn = 32);

        // ── remove inner cavity from collar ──
        translate([0, 0, -SNAP_H - 2])
            cylinder(h = SNAP_H + 3, r = IR - CLR - WT - 0.1, $fn = 128);

        // ── trim any ring material that punches into the cavity ──
        sphere(r = IR - 0.2);
    }
}

// ───────────────────────────────────────────────────────
//  DIMENSION VERIFICATION  (visible in console on F5)
// ───────────────────────────────────────────────────────
echo("=== POKEBALL SATURN — DIMENSION CHECK ===");
echo(str("Ball outer diameter  : ", 2*BR,   " mm  (nominal D50 = 50 mm, actual ~53 mm)"));
echo(str("Inner cavity diameter: ", 2*IR,   " mm  (Nicla stack diagonal ≈ 36 mm  ✓)"));
echo(str("Shell wall thickness : ", WT,     " mm"));
echo(str("Ring orbit radius    : ", OR,     " mm"));
echo(str("Ring tube diameter   : ", 2*TR,   " mm"));
echo(str("Ring sticks out      : ", OR+TR-BR, " mm beyond ball surface"));
echo(str("Ring ground clearance: ", OR-TR-BR, " mm gap between ring & ball surface"));
echo(str("Snap bead radius     : ", SNAP_R, " mm"));
echo(str("Print clearance      : ", CLR,    " mm"));
echo(str("Total outer diameter : ", 2*(OR+TR), " mm  (fits in 165×165 mm print bed ✓)"));

// ───────────────────────────────────────────────────────
//  RENDER — assembly view
//  Comment/uncomment for single-part export
// ───────────────────────────────────────────────────────

// ── ASSEMBLY PREVIEW ──────────────────────────────────────────────
// Both halves shown assembled at the equatorial plane (Z = 0).
// Bottom half dome points DOWN (Z = -BR … 0).
// Top half dome points UP   (Z =  0 … +BR).
// They snap together at Z = 0.  No rotation needed here.
color("OrangeRed",   0.9)  bottom_half();
color("WhiteSmoke",  0.85) top_half();

// ── EXPORT BOTTOM HALF only (uncomment, comment above, press F6, export STL) ──
// bottom_half();

// ── EXPORT TOP HALF only (uncomment, comment above, press F6, export STL) ──
// rotate([180, 0, 0]) top_half();   // flipped so flat face is at Z=0 for slicing
