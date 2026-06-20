# V10 TPU Robot 4-Lock Deep Verification and Print Settings

Date: 2026-06-19

## Print These Two Files

1. `v10_tpu_robot_body_cup_4lock_deep.stl`
2. `v10_tpu_robot_head_lid_4lock_deep.stl`

Do not print `v10_tpu_robot_both_parts_preview.stl`; it is only for checking the two-part layout.

## Hardware Dimensions Used

- Arduino Nicla Sense ME: `22.86 x 22.86 mm`
- Small 3.6 V cell assumption from the logbook: `30 x 20 x 6 mm`
- Material target: TPU 95A

## Lock Geometry

The head/lid uses a long neck plug with four deep TPU snap ribs.

- Plug depth: `19.5 mm`
- Snap rib diameter: `57.10 mm`
- Body groove diameter: `58.05 mm`
- Snap rib height: `1.25 mm`
- Groove height: `1.65 mm`
- Lock depths from body top: `4.0`, `7.9`, `11.8`, `15.7 mm`
- External anti-peel skirt depth: `10.0 mm`

This is deeper than V9 and is intended to reduce head/neck peel-out during a `3.5 m` drop.

## Mesh Verification

Generated with:

```text
python V10_TPU_ROBOT_4LOCK_DEEP\generate_v10_tpu_robot_4lock_deep.py
```

Verification result:

| STL | Components | Watertight | Boundary edges | Non-manifold edges | Bounding box, mm | Mesh volume |
|---|---:|---|---:|---:|---:|---:|
| `v10_tpu_robot_body_cup_4lock_deep.stl` | `1` | `true` | `0` | `0` | `106.98 x 64.00 x 57.50` | `48.498 cm3` |
| `v10_tpu_robot_head_lid_4lock_deep.stl` | `1` | `true` | `0` | `0` | `76.00 x 67.00 x 64.50` | `118.994 cm3` |

## Creality TPU 95A Starting Settings

- Nozzle: `0.4 mm`
- Layer height: `0.20 mm`
- First layer: `0.24 mm`
- Nozzle temperature: `220-225 C`
- Bed temperature: `40-50 C`
- Outer wall speed: `25-35 mm/s`
- Inner wall speed: `35-45 mm/s`
- Infill: `15-25%` gyroid
- Walls: `5`
- Top layers: `6`
- Bottom layers: `6`
- Brim: outer brim, `5-8 mm`

Start with supports off. If the slicer preview shows weak underside paths on the hands, feet, antenna, or head plug, use tree supports touching build plate only.

## Fit Tuning

If the head is too tight, reduce `SNAP_BEAD_D` in `generate_v10_tpu_robot_4lock_deep.py` from `57.10` to `56.80` and regenerate.

If the head is too loose, increase `SNAP_BEAD_D` to `57.30` and regenerate.
