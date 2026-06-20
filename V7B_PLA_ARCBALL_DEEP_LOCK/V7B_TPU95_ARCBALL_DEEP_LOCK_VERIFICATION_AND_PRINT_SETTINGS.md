# V7B TPU 95A ArcBall Deep-Lock Verification and Print Settings

Date: 2026-06-18

## Purpose

V7B is the TPU 95A deeper-lock outer container for the printed ArcBall.

This version keeps the same ArcBall fit dimensions from V7B, but the print material is now TPU 95A instead of PLA.

Changes included in this update:

- Same ArcBall clearance: `56.5 mm`.
- Same bottom cup outer size: `72.0 mm diameter x 60.0 mm height`.
- Deep lid plug: `27.0 mm`.
- Six shallow retention ribs with matching grooves.
- Recessed lid label on the outside face:
  - `SPAI-SS26 CHL`
  - `AK  MFS  KP  AP`

The folder name still contains `PLA` because it was the original V7B folder, but the updated print files below are TPU 95A files.

## Files to Print

Print only:

1. `v7b_tpu95_bottom_arcball_cup.stl`
2. `v7b_tpu95_press_lid_six_rib_deep_lock_with_label.stl`

Do not print the older PLA-named STL files unless you intentionally want the previous unlabeled version.

Source CAD:

```text
nicla_drop_capsule_v7b_tpu95_arcball_deep_lock.scad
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
- Label recess depth: `0.6 mm`

Retention ribs and grooves:

- Rib diameter: `61.05 mm`
- Groove diameter: `61.75 mm`
- Rib height: `0.8 mm`
- Groove height: `1.15 mm`
- Rib/groove depths from cup top: `4.0`, `7.5`, `11.0`, `14.5`, `18.0`, `21.5 mm`

## STL Verification

OpenSCAD export completed successfully using:

```text
C:\Program Files (x86)\OpenSCAD\openscad.com
```

Mesh checks:

| STL | Components | Boundary edges | Non-manifold edges | Bounding box, mm | Mesh volume, cm3 | TPU 95A mass estimate at 100% solid |
|---|---:|---:|---:|---:|---:|---:|
| `v7b_tpu95_bottom_arcball_cup.stl` | `1` | `0` | `0` | `72.0 x 72.0 x 60.0` | `91.184` | `109.4 g` |
| `v7b_tpu95_press_lid_six_rib_deep_lock_with_label.stl` | `1` | `0` | `0` | `76.0 x 76.0 x 32.0` | `36.576` | `43.9 g` |

Actual printed mass will be lower with sparse infill.

## OrcaSlicer Settings for TPU 95A

Printer:

- Creality K1 Max
- Nozzle: `0.4 mm`

Material:

- TPU 95A
- Nozzle first layer: `225 C`
- Nozzle other layers: `220-225 C`
- Bed: `40-50 C`
- Part cooling fan: `20-40%`

Quality:

- Layer height: `0.20 mm`
- First layer height: `0.24 mm`

Speed:

- Outer wall: `25-35 mm/s`
- Inner wall: `35-45 mm/s`
- Infill: `45-60 mm/s`
- First layer: `20 mm/s`

Strength:

- Wall loops: `5`
- Top shell layers: `6`
- Bottom shell layers: `6`
- Sparse infill density: `20-30%`
- Sparse infill pattern: `Gyroid`

Adhesion:

- Brim type: `Outer brim only`
- Brim width: `5-8 mm`

Supports:

- `OFF`

Orientation:

- Bottom cup: flat base on bed, open side upward.
- Lid: flat cap with label on bed, plug/skirt upward.

Important label note:

- The label is recessed into the bed-facing outside lid surface.
- It is mirrored in CAD so it should read correctly on the printed part.

## Fit Tuning

If the lid is too tight and cannot be fully seated:

```scad
rib_d = 60.7;
```

If the lid is too loose:

```scad
rib_d = 61.3;
```

For TPU 95A, a slightly tight fit is acceptable because the material flexes. Do not force it so hard that the ArcBall or electronics are compressed.
