# V5 TPU Press-Fit Verification and Print Settings

Date: 2026-06-11

Reason for V5:

- The first PLA hard-shell print failed during a low-height drop.
- The bayonet lock was too brittle/tight in PLA.
- The new design removes small bayonet lugs and uses a continuous TPU press-fit bead instead.

## Files to Print

Print these two files:

1. `v5_tpu_bottom_cup.stl`
2. `v5_tpu_press_lid.stl`

Do not print `v5_tpu_both_parts_preview.stl`. It is only a visual/reference export.

Source CAD:

```text
nicla_drop_capsule_v5_tpu_press_fit.scad
```

OpenSCAD used:

```text
C:\Program Files (x86)\OpenSCAD\openscad.com
OpenSCAD version 2021.01
```

## Design Summary

V5 is a two-part TPU 95A enclosure:

- Bottom cup with integrated battery pocket and Nicla retainers.
- Press-fit top lid with continuous circular snap bead.
- No screws, tape, glue, zip ties, or adhesives.
- No bayonet lugs.

Closure geometry:

- Bottom receiving bore: `55.0 mm`
- Lid plug diameter: `54.4 mm`
- Lid snap bead diameter: `56.0 mm`
- Bottom snap groove diameter: `56.6 mm`
- Snap bead height: `1.4 mm`
- Lid insertion depth: `11.0 mm`

This gives a flexible TPU snap fit. If it is too tight, reduce `snap_bead_d` in the SCAD from `56.0` to `55.6`. If it is too loose, increase it to `56.3`.

## Hardware Fit

Assumed hardware:

- Arduino Nicla Sense ME: `22.86 x 22.86 mm`
- Battery: `30 x 20 x 6 mm`

Battery pocket:

- Designed around `30 x 20 x 6 mm`
- Includes a small cable relief at one end

Board retention:

- Four TPU posts around the Nicla footprint
- Flexible top lips
- Lid has a central compression post that reaches near the board-retainer height after closure

Measure the real battery before final assembly. If it is larger than about `32 x 22 x 7 mm`, revise the SCAD before printing.

## STL Verification

Each printable STL was checked for:

- connected components
- boundary edges
- non-manifold edges
- bounding box
- volume

| STL | Components | Boundary edges | Non-manifold edges | Bounding box, mm | Volume, cm3 | TPU mass estimate |
|---|---:|---:|---:|---:|---:|---:|
| `v5_tpu_bottom_cup.stl` | `1` | `0` | `0` | `62.0 x 62.0 x 30.0` | `29.003` | `34.8 g` |
| `v5_tpu_press_lid.stl` | `1` | `0` | `0` | `63.0 x 63.0 x 19.2` | `32.952` | `39.5 g` |

Estimated TPU-only printed mass:

```text
about 74.3 g
```

Estimated total with Nicla, battery, and wires:

```text
about 86 g
```

Estimated impact energy:

```text
3 ft / 0.914 m drop: about 0.77 J
3 m drop: about 2.54 J
```

This is lower than the previous V2 estimate because the new enclosure is lighter.

## OrcaSlicer Settings for TPU 95A

Printer:

- Creality K1 Max
- Nozzle: `0.4 mm`

Filament:

- Material: TPU 95A
- Nozzle first layer: `225 C`
- Nozzle other layers: `220 C`
- Bed: `45 C`
- Cooling fan: `30-60%`

Quality:

- Layer height: `0.20 mm`
- First layer height: `0.24 mm`

Strength:

- Wall loops: `4`
- Top shell layers: `5`
- Bottom shell layers: `5`
- Sparse infill density: `25%`
- Sparse infill pattern: `Gyroid`

Speed:

- Outer wall: `25 mm/s`
- Inner wall: `35 mm/s`
- Infill: `40 mm/s`
- First layer: `20 mm/s`

Retraction:

- Use the Orca TPU profile default
- Keep retraction low

Adhesion:

- Brim type: `Outer brim only`
- Brim width: `4-5 mm`

Supports:

- `OFF`

Both parts are designed to print without supports:

- Bottom cup: print flat on its base, open side upward.
- Press lid: print with the flat cap on the bed, plug and compression post upward.

## Fit-Test Procedure

1. Print `v5_tpu_bottom_cup.stl`.
2. Print `v5_tpu_press_lid.stl`.
3. Test empty closure first.
4. If the lid is too tight, do not force it. Re-export with `snap_bead_d = 55.6`.
5. If the lid is too loose, re-export with `snap_bead_d = 56.3`.
6. Insert dummy battery/Nicla-sized mass.
7. Shake by hand. Nothing should rattle loudly.
8. Drop-test with dummy mass before using the real Nicla.

Suggested staged drops:

1. `0.5 m`
2. `1.0 m`
3. `2.0 m`
4. `3.0 m`

Only use the real Nicla after the dummy-mass tests pass.
