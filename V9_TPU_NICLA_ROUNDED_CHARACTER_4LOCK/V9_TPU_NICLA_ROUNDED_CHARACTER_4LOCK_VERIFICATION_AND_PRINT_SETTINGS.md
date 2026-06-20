# V9 TPU Nicla Rounded Character 4-Lock Verification and Print Settings

Date: 2026-06-19

## Purpose

V9 corrects the V8 shape. V8 was too cylindrical. V9 is closer to the supplied reference photo:

- Rounded lower body.
- Domed head/lid.
- Front goggles.
- Small mouth detail.
- No arms.
- Nicla Sense ME + small LiPo internal retention.
- Four-lock press-fit system based on V6.

## Files to Print

Print only:

1. `v9_tpu_rounded_body_cup_4lock.stl`
2. `v9_tpu_domed_head_lid_4lock.stl`

Do not print:

- `v9_tpu_both_parts_preview.stl`

Source CAD:

```text
nicla_drop_capsule_v9_tpu_rounded_character_4lock.scad
```

## Design Notes

The body is intentionally not a straight cylinder:

- Smaller flat base for bed adhesion.
- Wider rounded belly.
- Slightly smaller top rim.
- Goggles are fused into the front body.

The lid is intentionally taller than V8:

- It forms the domed head shape.
- The lock plug is still inside the lid.
- Print the lid in the exported orientation: plug/skirt on the bed, dome upward.

## Key Dimensions

Electronics assumptions:

- Nicla Sense ME board: `22.86 x 22.86 mm`
- Small LiPo battery: about `30 x 20 x 6 mm`

Body:

- Maximum body diameter: `64.0 mm`
- Maximum decorative width: `66.6 mm`
- Body/cup height including goggles: `35.25 mm`
- Internal cavity diameter: `55.0 mm`

Domed lid:

- Lid cap diameter: `67.0 mm`
- Total printed lid height: `37.0 mm`
- Plug depth: `15.5 mm`
- External anti-peel skirt depth: `8.0 mm`

Four-lock system:

- Snap rib diameter: `56.75 mm`
- Groove diameter: `57.55 mm`
- Snap rib height: `1.05 mm`
- Groove height: `1.35 mm`
- Lock depths from cup top: `3.4`, `6.6`, `9.8`, `13.0 mm`

## STL Verification

OpenSCAD export completed successfully using:

```text
C:\Program Files (x86)\OpenSCAD\openscad.com
```

Mesh checks:

| STL | Components | Boundary edges | Non-manifold edges | Bounding box, mm | Mesh volume, cm3 | TPU 95A mass estimate at 100% solid |
|---|---:|---:|---:|---:|---:|---:|
| `v9_tpu_rounded_body_cup_4lock.stl` | `1` | `0` | `0` | `64.0 x 66.6 x 35.25` | `34.589` | `41.5 g` |
| `v9_tpu_domed_head_lid_4lock.stl` | `1` | `0` | `0` | `67.0 x 67.0 x 37.0` | `77.872` | `93.4 g` |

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
- Sparse infill density: `15-25%`
- Sparse infill pattern: `Gyroid`

Adhesion:

- Brim type: `Outer brim only`
- Brim width: `5-8 mm`

Supports:

- Body: start with supports `OFF`.
- Lid: start with supports `OFF` because it is exported plug/skirt-down and dome-up.
- If Orca preview shows poor underside paths around the plug/skirt, use tree supports touching build plate only.

## Fit Tuning

If the lid is too tight:

```scad
snap_bead_d = 56.4;
```

If the lid is too loose:

```scad
snap_bead_d = 57.0;
```
