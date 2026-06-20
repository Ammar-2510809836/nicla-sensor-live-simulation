# V8 TPU Nicla Character 4-Lock Verification and Print Settings

Date: 2026-06-19

## Purpose

V8 is a Nicla-sized TPU 95A enclosure with a simple character/goggle body style inspired by the supplied photo.

Design choices:

- Based on the V6 TPU dual-lock capsule.
- Changed from 2 lock ribs to 4 shallow lock ribs.
- Keeps the Nicla Sense ME and small LiPo retention layout.
- Adds goggles and a small mouth feature on the front.
- No arms, because arms are weak protrusions for drop impact.

## Files to Print

Print only:

1. `v8_tpu_bottom_character_cup_4lock.stl`
2. `v8_tpu_press_lid_4lock.stl`

Do not print:

- `v8_tpu_both_parts_preview.stl`

Source CAD:

```text
nicla_drop_capsule_v8_tpu_nicla_character_4lock.scad
```

## Key Dimensions

Electronics assumptions:

- Nicla Sense ME board: `22.86 x 22.86 mm`
- Small LiPo battery: about `30 x 20 x 6 mm`

Body:

- Outer body diameter: `62.0 mm`
- Maximum decorative body width: `63.8 mm`
- Bottom cup height: `33.0 mm`
- Internal diameter: `55.0 mm`

Lid:

- Cap diameter: `67.0 mm`
- Total printed lid height: `20.2 mm`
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
| `v8_tpu_bottom_character_cup_4lock.stl` | `1` | `0` | `0` | `62.0 x 63.8 x 33.0` | `31.612` | `37.9 g` |
| `v8_tpu_press_lid_4lock.stl` | `1` | `0` | `0` | `67.0 x 67.0 x 20.2` | `43.158` | `51.8 g` |

The preview STL contains both parts and correctly reports `2` components.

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

- Start with supports `OFF`.
- If the front goggles look bad in preview, use tree supports only touching build plate.

Orientation:

- Bottom cup: flat base on bed, open side upward.
- Lid: flat cap on bed, plug/skirt upward.

## Fit Tuning

If the lid is too tight:

```scad
snap_bead_d = 56.4;
```

If the lid is too loose:

```scad
snap_bead_d = 57.0;
```

For TPU 95A, a slightly tight press fit is acceptable, but do not force the lid so hard that it compresses the Nicla board or battery.
