# V2 Print Order and OrcaSlicer Global Settings

OrcaSlicer version target: `OrcaSlicer_Windows_V2.3.2_portable`

Printer: Creality K1 Max  
Nozzle assumed: `0.4 mm`

## Print Order

1. `v2_bottom_shell_abs.stl`
2. `v2_top_lid_abs.stl`
3. Test twist lock empty.
4. `v2_internal_tpu_cradle.stl`
5. `v2_tpu_lid_pad.stl`
6. `v2_bottom_tpu_bumper.stl`
7. `v2_top_tpu_bumper.stl`
8. `v2_side_tpu_ring.stl`

Do not print `v2_external_tpu_print_set.stl`; it is not included here because separate bumper files are safer.

## ABS Global Settings

Use for:

- `v2_bottom_shell_abs.stl`
- `v2_top_lid_abs.stl`

Recommended OrcaSlicer settings:

| Setting | Value |
|---|---:|
| Filament | ABS |
| Nozzle temperature | `250 C` first layer, `245 C` other layers |
| Bed temperature | `100 C` first layer, `100 C` other layers |
| Chamber/enclosure | Closed |
| Cooling fan | `0-15%` |
| Layer height | `0.20 mm` |
| First layer height | `0.24 mm` |
| Wall loops | `5` |
| Top shell layers | `6` |
| Bottom shell layers | `6` |
| Sparse infill density | `40%` |
| Sparse infill pattern | Gyroid |
| Seam position | Back or Aligned |
| Brim | `8 mm` brim recommended |
| Support | See per-part files |
| Print speed outer wall | `80 mm/s` |
| Print speed inner wall | `120 mm/s` |
| Sparse infill speed | `160 mm/s` |

## TPU Global Settings

Use for:

- `v2_internal_tpu_cradle.stl`
- `v2_tpu_lid_pad.stl`
- `v2_bottom_tpu_bumper.stl`
- `v2_top_tpu_bumper.stl`
- `v2_side_tpu_ring.stl`

Recommended OrcaSlicer settings:

| Setting | Value |
|---|---:|
| Filament | TPU 95A |
| Nozzle temperature | `225 C` first layer, `220 C` other layers |
| Bed temperature | `45 C` |
| Cooling fan | `30-60%` |
| Layer height | `0.20 mm` |
| First layer height | `0.24 mm` |
| Wall loops | `3` |
| Top shell layers | `4` |
| Bottom shell layers | `4` |
| Sparse infill density | `20%` for cradle/pad, `25-30%` for bumpers |
| Sparse infill pattern | Gyroid |
| Retraction | Low; start with TPU profile default |
| Print speed outer wall | `25 mm/s` |
| Print speed inner wall | `35 mm/s` |
| Sparse infill speed | `40 mm/s` |
| Brim | `3-5 mm` if adhesion is weak |

## Critical First Print Check

After printing the two ABS parts, test the twist lock before printing the TPU parts.

If the lid is too tight, edit `nicla_drop_capsule_v2.scad`:

```scad
bayonet_clearance = 0.50;
```

Then re-export the ABS STL files.

If the lid is too loose, try:

```scad
bayonet_clearance = 0.35;
```

