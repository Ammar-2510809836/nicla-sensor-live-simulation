# V7 PLA ArcBall Dual-Lock Verification and Print Settings

Date: 2026-06-17

## Purpose

V7 keeps the V6 dual-lock idea but changes the inside:

- No direct Nicla Sense ME pocket.
- No battery pocket.
- The sensor is assumed to be inside the already printed ArcBall.
- V7 is a secondary outer containment shell for that ArcBall.
- If the outer shell opens, the sensor is still protected by the inner ArcBall.

## Reference Ball STL

Reference file copied into this folder:

```text
reference_ArcBall-D50.stl.stl
```

Measured from the supplied STL:

- The STL is not one simple sphere; it contains `4` separate mesh components.
- The two main printed ball components are about `52.5 mm` diameter.
- Full STL layout bounding box is about `118.9 x 52.5 x 29.3 mm`, because the file contains multiple pieces laid out side-by-side.

V7 assumes the assembled ArcBall fit envelope is:

```text
ball_clear_d = 56.5 mm
```

This gives about `4 mm` diameter clearance over the measured `52.5 mm` ball parts.

## Files to Print

Print only:

1. `v7_pla_bottom_arcball_cup.stl`
2. `v7_pla_press_lid_deep_lock.stl`

Do not print:

- `v7_pla_both_parts_preview.stl`

The preview file is only for visual/reference checking.

Source CAD:

```text
nicla_drop_capsule_v7_pla_arcball_dual_lock.scad
```

## Design Changes From V6

V6 was a TPU enclosure for direct Nicla/battery retention.

V7 is a PLA/PLA Pro secondary container for an assembled ArcBall:

- Larger internal ball cavity.
- Removed Nicla and battery retainers.
- Deeper lid plug: `22 mm`.
- Three shallow PLA-friendly retention ribs instead of two TPU snap beads.
- External anti-peel skirt around the rim.
- Larger outer body to contain the ball.

Important note:

PLA does not absorb impact like TPU. V7 should be treated as a sacrificial outer shell. The inner ArcBall is the main sensor protection.

## Fit Dimensions

ArcBall fit:

- Measured main ArcBall component diameter: about `52.5 mm`
- V7 ball clearance diameter: `56.5 mm`
- Diameter clearance: about `4.0 mm`
- Radial clearance: about `2.0 mm`

Bottom cup:

- Outer diameter: `72.0 mm`
- Height: `60.0 mm`
- Internal lower ball cavity: `56.5 mm`
- Upper lid receiver diameter: `61.2 mm`

Lid:

- Cap diameter: `76.0 mm`
- Total printed lid height: `27.0 mm`
- Plug outer diameter: `60.2 mm`
- Plug inner diameter: `56.5 mm`
- Plug depth: `22.0 mm`
- External skirt inner diameter: `72.8 mm`
- External skirt outer diameter: `76.0 mm`
- External skirt depth: `12.0 mm`

Retention ribs:

- Rib diameter: `61.05 mm`
- Groove diameter: `61.75 mm`
- Rib height: `0.8 mm`
- Rib depths from cup top: `5.0 mm`, `10.5 mm`, `16.0 mm`

If lid is too tight:

```scad
rib_d = 60.7;
```

If lid is too loose:

```scad
rib_d = 61.3;
```

## STL Verification

OpenSCAD export completed successfully using:

```text
C:\Program Files (x86)\OpenSCAD\openscad.com
```

Mesh checks:

| STL | Components | Boundary edges | Non-manifold edges | Bounding box, mm | Mesh volume, cm3 | PLA mass estimate at 100% solid |
|---|---:|---:|---:|---:|---:|---:|
| `v7_pla_bottom_arcball_cup.stl` | `1` | `0` | `0` | `72.0 x 72.0 x 60.0` | `93.539` | `116.0 g` |
| `v7_pla_press_lid_deep_lock.stl` | `1` | `0` | `0` | `76.0 x 76.0 x 27.0` | `34.816` | `43.2 g` |

The actual printed mass will be lower than the 100% solid estimate if printed with sparse infill.

## OrcaSlicer Settings for PLA / PLA Pro

Printer:

- Creality K1 Max
- Nozzle: `0.4 mm`

Material:

- PLA / PLA Pro
- Nozzle first layer: `215 C`
- Nozzle other layers: `210 C`
- Bed: `55-60 C`
- Fan: normal PLA cooling

Quality:

- Layer height: `0.20 mm`
- First layer height: `0.24 mm`

Strength:

- Wall loops: `5`
- Top shell layers: `6`
- Bottom shell layers: `6`
- Sparse infill density: `25-35%`
- Sparse infill pattern: `Gyroid`

Adhesion:

- Brim type: `Outer brim only`
- Brim width: `5-8 mm`

Supports:

- `OFF`

Orientation:

- Bottom cup: flat base on bed, open side upward.
- Press lid: flat cap on bed, plug/skirt upward.

## Test Procedure

1. Print the lid first if you want to quickly check lock feel.
2. Print the bottom cup.
3. Insert the assembled ArcBall.
4. Close the lid fully past all three retention ribs.
5. Pull from one side by hand to check peel resistance.
6. Start with low-height dummy tests.
7. Do not use the real sensor test until the ArcBall is secured and repeated drops are acceptable.

Suggested acceptance test:

```text
10 random-orientation drops from the required height.
Pass = ArcBall remains inside the V7 shell or, if the V7 shell opens, the ArcBall remains intact and closed.
```
