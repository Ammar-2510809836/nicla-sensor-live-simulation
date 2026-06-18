# V7B PLA ArcBall Deep-Lock Verification and Print Settings

Date: 2026-06-18

## Purpose

V7B is the deeper-lock version of V7 for the printed ArcBall secondary container.

Changes from V7:

- Same ArcBall clearance: `56.5 mm`.
- Same bottom cup outer size: `72.0 mm diameter x 60.0 mm height`.
- Deeper lid plug: `27.0 mm` instead of `22.0 mm`.
- Six shallow PLA-friendly retention ribs instead of three.
- Matching six internal grooves in the bottom cup.

This is still a PLA / PLA Pro sacrificial outer shell. The ArcBall inside remains the main sensor protection.

## Files to Print

Print only:

1. `v7b_pla_bottom_arcball_cup.stl`
2. `v7b_pla_press_lid_six_rib_deep_lock.stl`

Do not print:

- `v7b_pla_both_parts_preview.stl`

Source CAD:

```text
nicla_drop_capsule_v7b_pla_arcball_deep_lock.scad
```

Reference ArcBall file:

```text
reference_ArcBall-D50.stl.stl
```

## Key Dimensions

ArcBall fit:

- Measured main ArcBall component diameter: about `52.5 mm`
- Internal clearance diameter used in V7B: `56.5 mm`
- Diameter clearance: about `4.0 mm`
- Radial clearance: about `2.0 mm`

Bottom cup:

- Outer diameter: `72.0 mm`
- Height: `60.0 mm`
- Lower ball cavity diameter: `56.5 mm`
- Lid receiver diameter: `61.2 mm`

Lid:

- Cap diameter: `76.0 mm`
- Total printed lid height: `32.0 mm`
- Plug outer diameter: `60.2 mm`
- Plug inner diameter: `56.5 mm`
- Plug depth: `27.0 mm`
- External skirt outer diameter: `76.0 mm`
- External skirt inner diameter: `72.8 mm`
- External skirt depth: `12.0 mm`

Retention ribs and grooves:

- Rib diameter: `61.05 mm`
- Groove diameter: `61.75 mm`
- Rib height: `0.8 mm`
- Groove height: `1.15 mm`
- Rib/groove depths from cup top: `4.0`, `7.5`, `11.0`, `14.5`, `18.0`, `21.5 mm`

## Fit Tuning

If the lid is too tight and cannot be fully seated:

```scad
rib_d = 60.7;
```

If the lid is too loose:

```scad
rib_d = 61.3;
```

Do not make the ribs much deeper for PLA. More shallow ribs are safer than one aggressive rib because aggressive PLA ribs can crack or become impossible to close.

## STL Verification

OpenSCAD export completed successfully using:

```text
C:\Program Files (x86)\OpenSCAD\openscad.com
```

Mesh checks:

| STL | Components | Boundary edges | Non-manifold edges | Bounding box, mm | Mesh volume, cm3 | PLA mass estimate at 100% solid |
|---|---:|---:|---:|---:|---:|---:|
| `v7b_pla_bottom_arcball_cup.stl` | `1` | `0` | `0` | `72.0 x 72.0 x 60.0` | `91.184` | `113.1 g` |
| `v7b_pla_press_lid_six_rib_deep_lock.stl` | `1` | `0` | `0` | `76.0 x 76.0 x 32.0` | `36.706` | `45.5 g` |

The actual printed mass will be lower with sparse infill.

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
- Lid: flat cap on bed, plug/skirt upward.

## Test Procedure

1. Print the lid first if you want to quickly test the lock feel.
2. Print the bottom cup.
3. Insert the printed ArcBall.
4. Press the lid fully until all six ribs seat into the cup grooves.
5. Pull from one side by hand to check edge-peel resistance.
6. Run dummy drops before using the real sensor.

Target acceptance:

```text
10 random-orientation drops from the required height.
Pass = ArcBall remains inside the V7B shell, or the outer shell opens but the ArcBall remains intact and closed.
```
