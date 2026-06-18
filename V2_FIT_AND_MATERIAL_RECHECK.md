# V2 Fit and Material Recheck

Date: 2026-06-11

## Hardware Checked

- Arduino Nicla Sense ME reference board size: `22.86 x 22.86 mm`
- Nicla mass assumption: about `2 g`
- Battery assumption in CAD: `30 x 20 x 6 mm`
- Available materials:
  - TPU 95A
  - PLA
  - DuraPro ASA

## STL Geometry Recheck

Measured from the exported STL files in `V2_PRINT_READY_ORCA`.

| File | Bounding box, mm | Mesh volume, cm3 | Intended material |
|---|---:|---:|---|
| `v2_bottom_shell_abs.stl` | `60.0 x 60.0 x 25.0` | `29.10` | ASA or ABS |
| `v2_top_lid_abs.stl` | `58.8 x 58.8 x 24.6` | `19.09` | ASA or ABS |
| `v2_internal_tpu_cradle.stl` | `38.5 x 34.5 x 20.0` | `8.75` | TPU 95A |
| `v2_tpu_lid_pad.stl` | `30.86 x 30.86 x 4.0` | `3.79` | TPU 95A |
| `v2_bottom_tpu_bumper.stl` | `68.0 x 68.0 x 12.5` | `25.27` | TPU 95A |
| `v2_top_tpu_bumper.stl` | `68.0 x 68.0 x 12.5` | `25.27` | TPU 95A |
| `v2_side_tpu_ring.stl` | `68.0 x 68.0 x 8.0` | `5.32` | TPU 95A |

## Fit Check

### Internal Cradle into Shell

The SCAD bottom-shell cavity cutout is:

- `cavity_x + xy_clearance = 39.5 + 0.40 = 39.9 mm`
- `cavity_y + xy_clearance = 35.5 + 0.40 = 35.9 mm`

The exported TPU cradle bounding box is:

- `38.5 x 34.5 mm`

Estimated insertion clearance:

- X clearance: `(39.9 - 38.5) / 2 = 0.70 mm` per side
- Y clearance: `(35.9 - 34.5) / 2 = 0.70 mm` per side

Conclusion: the TPU cradle should fit inside the ABS/ASA shell with reasonable clearance.

### Battery Pocket

The battery pocket is designed around:

- Battery: `30 x 20 x 6 mm`
- Approximate inner pocket length: `32 mm`
- Approximate inner pocket width: `22.4 mm`
- Rail height allowance: about `7 mm`

Estimated clearance for a `30 x 20 x 6 mm` battery:

- X clearance: about `1.0 mm` per side
- Y clearance: about `1.2 mm` per side
- Z allowance: about `1.0 mm`

Conclusion: a `30 x 20 x 6 mm` LiPo should fit, but it is not a loose pocket. If the actual battery is thicker than `6 mm`, wider than `20 mm`, or longer than `30 mm`, update the SCAD before printing the TPU cradle.

### Nicla Sense ME

The board outline assumption in CAD is:

- `22.86 x 22.86 mm`

The TPU lid pad is:

- `30.86 x 30.86 x 4.0 mm`

Conclusion: the lid pad covers the board footprint with about `4 mm` extra per side. The board outline fits. Check the real board thickness, connector height, and battery plug/wire exit before final assembly.

## Material Recommendation

Use:

- Hard shell and lid: DuraPro ASA
- Internal cradle, lid pad, and external bumpers: TPU 95A

Avoid PLA for the final drop device. PLA is easy to print but more brittle and less impact-tolerant than ASA. PLA is acceptable only for a non-final fit prototype.

## Updated Impact Estimate

Using the existing V2 estimated total mass:

- Printed parts: about `123.1 g`
- Electronics and battery allowance: about `12 g`
- Estimated total: about `135.1 g`

For a `3 m` drop:

- Impact velocity: `sqrt(2 * 9.81 * 3) = 7.67 m/s`
- Impact energy: `0.1351 * 9.81 * 3 = 3.98 J`

Average deceleration depends on stopping distance:

| Effective stopping distance | Average deceleration |
|---:|---:|
| `4 mm` | about `750 g` |
| `6 mm` | about `500 g` |
| `8 mm` | about `375 g` |
| `10 mm` | about `300 g` |
| `12 mm` | about `250 g` |
| `14 mm` | about `214 g` |

This is a simplified lumped-mass estimate, not finite element analysis. Real peak acceleration can be higher than the average value.

## Decision

The V2 design is dimensionally consistent for:

- Arduino Nicla Sense ME board footprint
- A small battery around `30 x 20 x 6 mm`
- TPU 95A internal and external shock parts
- ASA hard shell and lid

Before TPU printing, physically measure the battery. If it is larger than `30 x 20 x 6 mm`, revise `battery_x`, `battery_y`, and `battery_z` in `nicla_drop_capsule_v2.scad` and re-export `v2_internal_tpu_cradle.stl`.
