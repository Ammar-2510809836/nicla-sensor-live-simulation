# OrcaSlicer Settings: `v2_top_lid_abs.stl`

Material: ABS  
Purpose: upper hard lid with twist-lock lugs.

## Orientation

Place the large outer/top disk face on the build plate if it gives the cleanest top surface. The skirt/lugs point upward.

If Orca shows poor overhangs on the lugs, rotate the part so the skirt side is closer to the build plate and enable supports.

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
| Supports | Yes if lug/skirt overhangs are unsupported |
| Support interface | On |
| Cooling | `0-15%` |

## Notes

Do not force the lock if it is too tight. Sanding the lugs slightly is acceptable for prototype fitting, but changing `bayonet_clearance` in the SCAD file is cleaner.

