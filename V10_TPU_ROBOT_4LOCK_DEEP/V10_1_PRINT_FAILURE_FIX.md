# V10.1 Print Failure Fix

The failed print photo shows that one part detached from the build plate. The
nozzle then continued extruding TPU in mid-air. The original V10 body rested on
two small feet, leaving its large body floor 17.5 mm above the plate and making
the body dependent on tall support.

## Print these files

Print one file at a time:

1. `v10_1_tpu_robot_body_FLAT_BASE_PRINT_SAFE.stl`
2. `v10_1_tpu_robot_head_4lock_PRINT_SAFE.stl`

Do not use the combined preview STL. Place both files exactly in their supplied
orientation; do not rotate them or use automatic orientation.

## Creality Print settings for TPU 95A

- Build plate: wash with dish soap and warm water, dry, then avoid touching it.
- Nozzle: `225 C` first layer, `220-225 C` after the first layer.
- Bed: `50 C` first layer, `45-50 C` afterward.
- Layer height: `0.20 mm`; first layer: `0.24 mm`.
- First-layer speed: `15 mm/s`.
- First-layer line width: `120%`.
- Brim: outer brim, `10 mm`, gap `0 mm`.
- Walls: `5`; infill: `20%` gyroid.
- Print speed: `25 mm/s` outer walls, maximum `35 mm/s` elsewhere.
- Retraction: minimize it; start at `0.8 mm` direct drive or `2.0 mm` Bowden.
- Z-hop: enable `0.4 mm` when retracted to reduce nozzle strikes.
- Cooling: `0%` for layers 1-3, then `40-60%`.
- Supports: tree/organic, build plate only, for the arms and head details.
- Support speed: `20 mm/s`; support brim: enable if available.

Watch the complete first layer. It should be continuous and slightly squashed,
with no round loose strands. Stop immediately if an edge lifts or a part moves.

## What changed

The body shell and lock dimensions are unchanged. The feet were moved upward
and outward so no feature extends below `Z=0`. The body's full closed floor now
sits directly on the build plate, giving a much larger and more stable contact
area. The head already has a broad flat plug face and did not need a geometry
change.
