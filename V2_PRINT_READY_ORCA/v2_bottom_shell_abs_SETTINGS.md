# OrcaSlicer Settings: `v2_bottom_shell_abs.stl`

Material: ABS  
Purpose: lower hard structural shell and bayonet receiver.

## Orientation

Place the flat bottom face on the build plate. The open cavity faces upward.

## OrcaSlicer Settings

| Setting | Value |
|---|---:|
| Filament | ABS |
| Nozzle temperature | `250 C` first layer, `245 C` other layers |
| Bed temperature | `100 C` |
| Layer height | `0.20 mm` |
| First layer height | `0.24 mm` |
| Wall loops | `5` |
| Top shell layers | `6` |
| Bottom shell layers | `6` |
| Infill | `40% gyroid` |
| Brim | `8 mm` |
| Supports | Normal supports only if Orca flags the bayonet pockets |
| Support type | Tree or normal, build plate only preferred |
| Seam | Back or aligned |
| Cooling | `0-15%` |

## Notes

Print this first with `v2_top_lid_abs.stl`, then test the lock empty.

