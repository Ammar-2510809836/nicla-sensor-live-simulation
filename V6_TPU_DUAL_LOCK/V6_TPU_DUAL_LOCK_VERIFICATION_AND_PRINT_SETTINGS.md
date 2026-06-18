# V6 TPU Dual-Lock Verification and Print Settings

Date: 2026-06-12

## Why V6 Exists

V5 survived drops and did not break, but the lid opened on some impacts. The observed pattern suggests the failure depends on landing orientation:

- Straight/flat impacts usually keep the lid closed.
- Edge impacts can ovalize the TPU cup and peel the lid out from one side.

Root-cause hypothesis:

```text
The V5 single snap bead is strong enough for axial impacts, but not enough for edge-impact peel-out.
```

V6 fixes that by adding:

1. A second internal snap bead.
2. A deeper lid plug.
3. An external overlap skirt that wraps around the outside of the cup rim and protects the seam.

## Files to Print

Print only:

1. `v6_tpu_bottom_cup_dual_lock.stl`
2. `v6_tpu_press_lid_dual_lock.stl`

Do not print:

- `v6_tpu_both_parts_preview.stl`

The preview file is only for visual/reference checking.

Source CAD:

```text
nicla_drop_capsule_v6_tpu_dual_lock.scad
```

## Closure Geometry

V6 dimensions:

- Bottom outer diameter: `62.0 mm`
- Bottom height: `31.0 mm`
- Lid cap / outer skirt diameter: `67.0 mm`
- Lid height: `19.2 mm`
- Lid plug diameter: `54.7 mm`
- Cup inner bore: `55.0 mm`
- Dual snap bead diameter: `56.8 mm`
- Dual snap groove diameter: `57.4 mm`
- First snap depth from cup top: `4.6 mm`
- Second snap depth from cup top: `9.0 mm`
- External skirt inner diameter: `62.7 mm`
- External skirt outer diameter: `67.0 mm`
- External skirt depth: `7.0 mm`

This is intentionally tighter than V5.

If too tight:

```scad
snap_bead_d = 56.4;
```

If still too loose:

```scad
snap_bead_d = 57.0;
```

## STL Verification

OpenSCAD export completed successfully using:

```text
C:\Program Files (x86)\OpenSCAD\openscad.com
```

Mesh checks:

| STL | Components | Boundary edges | Non-manifold edges | Bounding box, mm | Volume, cm3 | TPU mass estimate |
|---|---:|---:|---:|---:|---:|---:|
| `v6_tpu_bottom_cup_dual_lock.stl` | `1` | `0` | `0` | `62.0 x 62.0 x 31.0` | `29.164` | `35.0 g` |
| `v6_tpu_press_lid_dual_lock.stl` | `1` | `0` | `0` | `67.0 x 67.0 x 19.2` | `40.302` | `48.4 g` |

Estimated TPU-only mass:

```text
about 83.4 g
```

Estimated total with Nicla, battery, and wires:

```text
about 95 g
```

Approximate impact energy:

```text
3 ft / 0.914 m: about 0.85 J
3 m: about 2.80 J
4 m: about 3.73 J
```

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

Adhesion:

- Brim type: `Outer brim only`
- Brim width: `4-5 mm`

Supports:

- `OFF`

Orientations:

- Bottom cup: flat base on bed, open side upward.
- Press lid: flat cap on bed, plug/post/skirt upward.

## Fit-Test Procedure

1. Print the V6 lid first if you want a quick retention comparison with the V5 bottom, but final use should be V6 bottom + V6 lid together.
2. Test empty closure.
3. Confirm the lid seats past both snap beads.
4. Try pulling from one edge by hand. It should resist peeling more than V5.
5. Test with dummy mass before using the real Nicla.
6. Repeat drops with random orientations, not only straight vertical drops.

Suggested acceptance test:

```text
10 drops from challenge height with dummy mass.
Pass = lid stays closed in all 10.
```

Only install the real Nicla after the dummy-mass test passes.
