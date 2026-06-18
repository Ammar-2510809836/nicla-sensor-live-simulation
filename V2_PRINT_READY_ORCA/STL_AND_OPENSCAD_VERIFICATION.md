# STL and OpenSCAD Verification

Date: 2026-06-11

Folder checked:

```text
D:\MASTER SPAI.2025\Semester 2\Rapid prototyping\Blackbox\V2_PRINT_READY_ORCA
```

OpenSCAD found:

```text
C:\Program Files (x86)\OpenSCAD\openscad.com
OpenSCAD version 2021.01
```

## Recursive STL Scan

The folder contains exactly seven STL files:

1. `v2_bottom_shell_abs.stl`
2. `v2_top_lid_abs.stl`
3. `v2_internal_tpu_cradle.stl`
4. `v2_tpu_lid_pad.stl`
5. `v2_bottom_tpu_bumper.stl`
6. `v2_top_tpu_bumper.stl`
7. `v2_side_tpu_ring.stl`

The `solidworks` subfolder contains only SolidWorks part files:

- `v2_bottom_shell_abs.SLDPRT`
- `v2_top_lid_abs.SLDPRT`

It contains no extra STL files.

## Mesh Integrity Check

Each STL was parsed and checked for:

- triangle count
- bounding box
- mesh volume
- connected components by shared vertices
- boundary edges
- non-manifold edges

Result: all seven STL files are single connected watertight meshes.

| STL | Components | Boundary edges | Non-manifold edges | Bounding box, mm | Volume, cm3 |
|---|---:|---:|---:|---:|---:|
| `v2_bottom_shell_abs.stl` | `1` | `0` | `0` | `60.0 x 60.0 x 25.0` | `29.098` |
| `v2_top_lid_abs.stl` | `1` | `0` | `0` | `58.8 x 58.8 x 24.6` | `19.087` |
| `v2_internal_tpu_cradle.stl` | `1` | `0` | `0` | `38.5 x 34.5 x 20.0` | `8.746` |
| `v2_tpu_lid_pad.stl` | `1` | `0` | `0` | `30.86 x 30.86 x 4.0` | `3.788` |
| `v2_bottom_tpu_bumper.stl` | `1` | `0` | `0` | `68.0 x 68.0 x 12.5` | `25.270` |
| `v2_top_tpu_bumper.stl` | `1` | `0` | `0` | `68.0 x 68.0 x 12.5` | `25.270` |
| `v2_side_tpu_ring.stl` | `1` | `0` | `0` | `68.0 x 68.0 x 8.0` | `5.322` |

## OpenSCAD Re-export Check

The seven print STLs were re-exported from `nicla_drop_capsule_v2.scad` using:

```text
openscad.com -o <output.stl> -D part_id=<1..7> nicla_drop_capsule_v2.scad
```

OpenSCAD part selector:

| part_id | Expected part |
|---:|---|
| `1` | `v2_bottom_shell_abs` |
| `2` | `v2_top_lid_abs` |
| `3` | `v2_internal_tpu_cradle` |
| `4` | `v2_tpu_lid_pad` |
| `5` | `v2_bottom_tpu_bumper` |
| `6` | `v2_top_tpu_bumper` |
| `7` | `v2_side_tpu_ring` |

The OpenSCAD-generated STLs match the existing STLs by:

- bounding box
- mesh volume
- triangle count
- file byte length

SHA hashes differ for most files because ASCII STL output can differ in text/order details, but the geometric measurements match.

| Part | Existing STL geometry | OpenSCAD re-export geometry | Match |
|---|---|---|---|
| `v2_bottom_shell_abs` | `60.0 x 60.0 x 25.0`, `29.098 cm3`, `4900` triangles | same | yes |
| `v2_top_lid_abs` | `58.8 x 58.8 x 24.6`, `19.087 cm3`, `4044` triangles | same | yes |
| `v2_internal_tpu_cradle` | `38.5 x 34.5 x 20.0`, `8.746 cm3`, `2796` triangles | same | yes |
| `v2_tpu_lid_pad` | `30.86 x 30.86 x 4.0`, `3.788 cm3`, `524` triangles | same | yes |
| `v2_bottom_tpu_bumper` | `68.0 x 68.0 x 12.5`, `25.270 cm3`, `2560` triangles | same | yes |
| `v2_top_tpu_bumper` | `68.0 x 68.0 x 12.5`, `25.270 cm3`, `2560` triangles | same | yes |
| `v2_side_tpu_ring` | `68.0 x 68.0 x 8.0`, `5.322 cm3`, `1488` triangles | same | yes |

## Fit Parameters From SCAD

Important hardware assumptions in `nicla_drop_capsule_v2.scad`:

```scad
nicla_xy = 22.86;
nicla_thick = 2.0;
battery_x = 30.0;
battery_y = 20.0;
battery_z = 6.0;
bayonet_clearance = 0.45;
```

Internal shell cavity:

```scad
cavity_x = 39.5;
cavity_y = 35.5;
xy_clearance = 0.40;
```

The TPU cradle bounding box is `38.5 x 34.5 mm`; the shell cavity cutout is about `39.9 x 35.9 mm`. This gives about `0.70 mm` side clearance in X and Y.

## Material Decision

With the available materials:

- Use `DuraPro ASA` for `v2_bottom_shell_abs.stl` and `v2_top_lid_abs.stl`.
- Use `TPU 95A` for all five TPU parts.
- Avoid `PLA` for the final drop-test enclosure because it is more brittle under impact. PLA is acceptable only for a non-final fit prototype.

## Verification Conclusion

The V2 print-ready STL set is internally consistent, generated from the included OpenSCAD file, and suitable for OrcaSlicer preparation.

Print only the seven listed STLs. Do not print any generated verification outputs or previous G-code unless intentionally reusing a known-good slice.
