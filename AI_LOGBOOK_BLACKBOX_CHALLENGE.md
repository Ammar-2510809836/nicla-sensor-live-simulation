# AI Logbook - Blackbox Challenge

Project: Protective enclosure for wireless impact-data blackbox  
Course brief: Blackbox Challenge, Rapid Prototyping, FH Kufstein Tirol  
Kickoff: 10 June 2026  
Drop event: 24 June 2026  
Team hardware adaptation: challenge PDF says ESP32 with integrated battery; our team will use Arduino Nicla Sense ME plus a small cell power source.

## 1. Challenge Understanding

The challenge asks us to build an autonomous blackbox device that:

- Survives a `3 m` drop onto concrete.
- Records complete X, Y, Z acceleration data during impact.
- Detects that it has landed.
- Transmits the data wirelessly without opening or touching the device after impact.
- Uses no adhesives, no tape, and no bonding agents.
- Shows live telemetry retrieval and plotting on drop day.
- Documents the AI-supported engineering process in an AI Logbook.

Important grading weights from the PDF:

| Category | Weight |
|---|---:|
| AI integration and process documentation | `40%` |
| Functional execution and data integrity | `25%` |
| Mechanical engineering and fabrication | `20%` |
| Data visualisation and presentation | `15%` |

## 2. Hardware Interpretation

The PDF specifies an ESP32 with integrated battery. Our team is substituting:

- Arduino Nicla Sense ME
- Small cell power source
- Bluetooth/wireless data transfer to laptop

This substitution changes the enclosure requirements:

- The Nicla Sense ME is smaller than many ESP32 boards.
- BLE communication should not be blocked by metal or carbon-filled materials.
- The enclosure must hold both the Nicla and battery securely without glue, screws, tape, or zip ties.
- The device must remain closed after impact because the rules say it cannot be touched/opened after landing.

## 3. AI Workflow Summary

AI was used as the primary co-engineer for:

- Interpreting the challenge requirements.
- Comparing enclosure geometries: rectangular box, capsule/puck, sphere/hemisphere.
- Performing drop-energy calculations.
- Selecting material strategy.
- Creating parametric OpenSCAD CAD files.
- Exporting STL files using local OpenSCAD.
- Creating interactive browser-based assembly viewers.
- Checking STL dimensions and connected components.
- Reviewing a second design from another ChatGPT conversation.
- Creating OrcaSlicer print guidance.
- Creating this AI logbook.

## 4. Major Design Iterations

### 4.1 V1 - Flat Puck/Capsule

First concept:

- Compact round puck.
- ABS hard shell.
- TPU internal insert.
- Twist-lock lid.

AI identified a weakness after review:

- The design was too flat.
- A flat landing would create short stopping distance and high peak acceleration.
- It was printable, but not ideal for a `3-4 m` hard-floor impact.

Decision:

- Do not use V1 for final testing.
- Use it only as an early concept/reference.

### 4.2 V2 - Recommended Compact Protected Capsule

Second concept:

- Taller compact capsule.
- ABS structural bottom shell and lid.
- TPU internal cradle.
- TPU lid pad.
- TPU top, bottom, and side bumpers.
- Twist/bayonet lock.

Files created:

- `v2_bottom_shell_abs.stl`
- `v2_top_lid_abs.stl`
- `v2_internal_tpu_cradle.stl`
- `v2_tpu_lid_pad.stl`
- `v2_bottom_tpu_bumper.stl`
- `v2_top_tpu_bumper.stl`
- `v2_side_tpu_ring.stl`
- `nicla_drop_capsule_v2.scad`

Print-ready folder:

```text
D:\MASTER SPAI.2025\Semester 2\Rapid prototyping\Blackbox\V2_PRINT_READY_ORCA
```

Zip:

```text
D:\MASTER SPAI.2025\Semester 2\Rapid prototyping\Blackbox\V2_PRINT_READY_ORCA.zip
```

Why V2 became the recommended first print:

- Smaller than the hemisphere version.
- Lighter than the hemisphere version.
- Easier to print and validate.
- Includes battery holder and Nicla cradle.
- Includes external TPU impact bumpers.
- STL files were checked for connected components.
- OrcaSlicer settings were created for each part.

### 4.3 Friend Design Review

A friend provided a zip from another ChatGPT conversation:

```text
C:\Users\User\Downloads\twist_lock_sensor_drop_capsule_STL_parts.zip
```

AI inspection found:

- Upper hemisphere had `7` connected components.
- Lower hemisphere had `11` connected components.
- Nicla cradle had `13` connected components.
- Internal lattice had `19` connected components.
- Lock lugs and rails were disconnected mesh islands.
- The design was about `120 mm` diameter and much larger than needed.
- Battery holder was unclear.
- Lock clearance/contact was not reliable.

Decision:

- Do not print the original friend design as final.
- It is a concept, not verified print-ready geometry.

Review report:

```text
D:\MASTER SPAI.2025\Semester 2\Rapid prototyping\Blackbox\friend_design_review\geometry_review_report.md
```

### 4.4 V3 - Rounded Redesign Based on Friend Idea

AI created a V3 redesign with:

- Rounded capsule form.
- External TPU bumpers.
- ABS shell.
- Verified connected STL parts.

User feedback:

- V3 was still too similar to V2.
- It did not preserve the friend design's true hemisphere/sphere architecture.

Decision:

- V3 is technically useful, but not the requested friend-style redesign.
- Keep it as an alternative, not the main recommendation.

### 4.5 V4 - True Hemisphere Redesign

AI rebuilt the friend design as a true two-hemisphere version:

- Upper hemisphere.
- Lower hemisphere.
- Equator twist-lock.
- Internal TPU spherical lattice.
- Separate sensor/battery cradle.
- Six sacrificial TPU bumper pads.

Folder:

```text
D:\MASTER SPAI.2025\Semester 2\Rapid prototyping\Blackbox\friend_hemisphere_v4
```

Files:

- `v4_upper_hemisphere.stl`
- `v4_lower_hemisphere.stl`
- `v4_internal_lattice_tpu.stl`
- `v4_sensor_battery_cradle_tpu.stl`
- `v4_sacrificial_bumper_pads_tpu.stl`

Geometry checks:

- Upper hemisphere: `1` connected component.
- Lower hemisphere: `1` connected component.
- Internal lattice: `1` connected component.
- Sensor/battery cradle: `1` connected component.
- Bumper pads: `6` intentional components.

Decision:

- V4 best represents the friend design shape.
- V4 is larger and heavier.
- V4 may provide more stopping distance but needs more material and more validation.
- V2 is still recommended as the first print.

### 4.6 V2/V5 Material Pivot After Printer and Material Constraints

After preparing V2, the team found that the available practical materials and printers were different from the first assumption:

- Available hard material: PLA / PLA Pro
- Available flexible material: TPU 95A
- Printer used: Creality K1 Max for TPU tests
- ASA/ABS was not practically available for the final shell print

This changed the mechanical strategy.

The original V2 design assumed a rigid hard shell for the bayonet lock. PLA could print the shape, but PLA is brittle under impact and not ideal for small locking lugs.

### 4.7 PLA Hard-Shell Test - Failed

The team printed the hard outer shell/lid in PLA.

Observed result:

- The top lid did not fit properly into the bottom part because the lock/bayonet geometry was too tight.
- The team had to remove the top-lid lock features to make the parts fit.
- During a low-height drop test of about `3 ft`, the top lid broke/opened.
- The bottom part was also considered too heavy for the available material strategy.

Interpretation:

- The V2 bayonet lock was mechanically correct for a tougher rigid material, but not robust enough when printed in PLA.
- PLA was too brittle for the small lock features and impact loading.
- The design needed to move away from small rigid lugs and toward a flexible TPU closure.

Decision:

- Do not continue with PLA hard shell as the final approach.
- Use TPU 95A for the main enclosure.

### 4.8 V5 - TPU Press-Fit Capsule

AI created a new TPU-only design after the PLA failure.

Folder:

```text
D:\MASTER SPAI.2025\Semester 2\Rapid prototyping\Blackbox\V5_TPU_PRESS_FIT
```

Main files:

- `nicla_drop_capsule_v5_tpu_press_fit.scad`
- `v5_tpu_bottom_cup.stl`
- `v5_tpu_press_lid.stl`
- `V5_TPU_PRESS_FIT_VERIFICATION_AND_PRINT_SETTINGS.md`

Design:

- Bottom TPU cup.
- Press-fit TPU lid.
- Integrated battery pocket and Nicla retainers.
- Continuous circular snap bead instead of bayonet lugs.
- No screws, tape, glue, zip ties, or adhesives.

OpenSCAD/STL verification:

- `v5_tpu_bottom_cup.stl`: `1` connected component, `0` boundary edges, `0` non-manifold edges, `62 x 62 x 30 mm`.
- `v5_tpu_press_lid.stl`: `1` connected component, `0` boundary edges, `0` non-manifold edges, `63 x 63 x 19.2 mm`.
- Estimated TPU printed mass: about `74.3 g`.
- Estimated total with Nicla, battery, and wires: about `86 g`.

Physical test:

- V5 printed successfully in TPU.
- It was lightweight and flexible.
- It survived repeated drops without breaking.
- Drops from around human height did not break the capsule.
- Drops from higher levels were inconsistent:
  - Some drops stayed closed.
  - One drop opened.
  - Another later drop stayed closed.

User observation:

- The failure depended on landing orientation.
- If the capsule landed straight/flat, it tended to stay closed.
- If it hit an edge or landed at an angle, it could open.

### 4.9 Video-Based Failure Analysis and V6 Redesign

The team recorded three drop videos:

- `WhatsApp Video 2026-06-12 at 18.27.44.mp4`
- `WhatsApp Video 2026-06-12 at 18.28.25.mp4`
- `WhatsApp Video 2026-06-12 at 18.29.43.mp4`

AI installed/used `ffmpeg` through `winget` and extracted video frames for analysis.

Frame-analysis folder:

```text
D:\MASTER SPAI.2025\Semester 2\Rapid prototyping\Blackbox\V5_TPU_PRESS_FIT\video_frame_analysis
```

Finding:

- The videos confirmed that the TPU did not tear or crack.
- In the failure video, the capsule separated into two white pieces after impact/bounce.
- The failure happened during rebound/rolling, consistent with lid peel-out.

Root-cause hypothesis:

```text
The V5 single snap bead was strong enough for straight axial impacts, but edge impacts ovalized the TPU cup and peeled the lid out from one side.
```

AI created V6 to fix this failure mode.

Folder:

```text
D:\MASTER SPAI.2025\Semester 2\Rapid prototyping\Blackbox\V6_TPU_DUAL_LOCK
```

Main files:

- `nicla_drop_capsule_v6_tpu_dual_lock.scad`
- `v6_tpu_bottom_cup_dual_lock.stl`
- `v6_tpu_press_lid_dual_lock.stl`
- `V6_TPU_DUAL_LOCK_VERIFICATION_AND_PRINT_SETTINGS.md`

V6 changes:

- Added two internal snap beads instead of one.
- Increased lid plug depth.
- Added an external overlap skirt around the rim.
- The skirt is intended to protect the seam from edge-impact peel-out.

OpenSCAD/STL verification:

- `v6_tpu_bottom_cup_dual_lock.stl`: `1` connected component, `0` boundary edges, `0` non-manifold edges, `62 x 62 x 31 mm`.
- `v6_tpu_press_lid_dual_lock.stl`: `1` connected component, `0` boundary edges, `0` non-manifold edges, `67 x 67 x 19.2 mm`.
- Estimated TPU printed mass: about `83.4 g`.
- Estimated total with Nicla, battery, and wires: about `95 g`.

Current decision:

- V5 proved that TPU is the right material direction.
- V6 is the current recommended mechanical design because it directly addresses the observed opening failure.

## 5. Impact Calculations

Basic impact equations:

```text
v = sqrt(2gh)
E = mgh
a_avg = v^2 / (2s)
```

Where:

- `v` = impact velocity
- `g` = `9.81 m/s^2`
- `h` = drop height
- `m` = total mass
- `s` = effective stopping distance

At `3 m`:

```text
v = sqrt(2 * 9.81 * 3)
v = 7.67 m/s
```

At `4 m`:

```text
v = sqrt(2 * 9.81 * 4)
v = 8.86 m/s
```

Main insight:

- Drop height controls velocity.
- Total mass controls energy.
- Stopping distance controls acceleration.
- TPU bumpers and internal TPU cradle increase stopping distance.

## 6. Digital Twin Checks

The AI created simplified digital twin scripts:

V2:

```text
digital_twin_drop_model.py
v2_digital_twin_report.json
v2_impact_cases.csv
```

V4:

```text
friend_hemisphere_v4\digital_twin_v4.py
friend_hemisphere_v4\v4_digital_twin_report.json
friend_hemisphere_v4\v4_impact_cases.csv
```

Limitation:

These are lumped mass / stopping-distance calculations, not finite element analysis.

V2 estimated total mass:

```text
about 135 g
```

V2 estimated impact at `3 m`:

- Velocity: `7.67 m/s`
- Energy: about `3.98 J`
- Average deceleration at `10 mm` stopping distance: about `300 g`
- Average deceleration at `14 mm` stopping distance: about `214 g`

V4 estimated total mass:

```text
about 178.8 g
```

V4 estimated impact at `3 m`:

- Velocity: `7.67 m/s`
- Energy: about `5.26 J`
- Average deceleration at `15 mm` stopping distance: about `200 g`
- Average deceleration at `30 mm` stopping distance: about `100 g`

Interpretation:

- V4 may reduce acceleration if it really achieves larger stopping distance.
- V4 has higher energy because it is heavier.
- V2 is a better first prototype because it is more compact and simpler.

## 7. Final Current Recommendation

Use V6 as the current mechanical prototype.

Reason:

- PLA hard-shell testing failed because the lock was too tight/brittle and the lid broke/opened.
- V5 TPU testing proved that a flexible TPU enclosure survives impact much better than PLA.
- V5 did not break, but video analysis showed that the lid can separate during edge-impact rebound.
- V6 directly addresses that root cause with a deeper plug, dual snap beads, and an outer anti-peel skirt.
- V6 keeps the no-adhesive/no-screw/no-tape/no-zip-tie requirement.
- V6 still fits the assumed Nicla Sense ME and small LiPo battery package.

Current print recommendation:

```text
D:\MASTER SPAI.2025\Semester 2\Rapid prototyping\Blackbox\V6_TPU_DUAL_LOCK
```

Print:

1. `v6_tpu_bottom_cup_dual_lock.stl`
2. `v6_tpu_press_lid_dual_lock.stl`

Do not print:

- `v6_tpu_both_parts_preview.stl`

V2 remains useful as documentation of the original hard-shell strategy, but it is no longer the current physical recommendation under the team's material constraints.

## 8. V2 Print Package

Print-ready folder:

```text
D:\MASTER SPAI.2025\Semester 2\Rapid prototyping\Blackbox\V2_PRINT_READY_ORCA
```

Required V2 STL files:

ABS:

1. `v2_bottom_shell_abs.stl`
2. `v2_top_lid_abs.stl`

TPU:

3. `v2_internal_tpu_cradle.stl`
4. `v2_tpu_lid_pad.stl`
5. `v2_bottom_tpu_bumper.stl`
6. `v2_top_tpu_bumper.stl`
7. `v2_side_tpu_ring.stl`

Do not print both separate bumpers and `v2_external_tpu_print_set.stl`; use the separate files for safer control.

OrcaSlicer setting files created:

- `00_PRINT_ORDER_AND_ORCA_GLOBAL_SETTINGS.md`
- `v2_bottom_shell_abs_SETTINGS.md`
- `v2_top_lid_abs_SETTINGS.md`
- `v2_internal_tpu_cradle_SETTINGS.md`
- `v2_tpu_lid_pad_SETTINGS.md`
- `v2_bottom_tpu_bumper_SETTINGS.md`
- `v2_top_tpu_bumper_SETTINGS.md`
- `v2_side_tpu_ring_SETTINGS.md`
- `ASSEMBLY_AND_DROP_TEST_CHECKLIST.md`

## 8.1 V5 and V6 TPU Print Packages

V5 folder:

```text
D:\MASTER SPAI.2025\Semester 2\Rapid prototyping\Blackbox\V5_TPU_PRESS_FIT
```

V5 files:

- `v5_tpu_bottom_cup.stl`
- `v5_tpu_press_lid.stl`
- `nicla_drop_capsule_v5_tpu_press_fit.scad`
- `V5_TPU_PRESS_FIT_VERIFICATION_AND_PRINT_SETTINGS.md`

V5 result:

- Printed successfully.
- Lightweight and flexible.
- Survived without material breakage.
- Opened on at least one edge/angled impact.

V6 folder:

```text
D:\MASTER SPAI.2025\Semester 2\Rapid prototyping\Blackbox\V6_TPU_DUAL_LOCK
```

V6 files:

- `v6_tpu_bottom_cup_dual_lock.stl`
- `v6_tpu_press_lid_dual_lock.stl`
- `nicla_drop_capsule_v6_tpu_dual_lock.scad`
- `V6_TPU_DUAL_LOCK_VERIFICATION_AND_PRINT_SETTINGS.md`

V6 intended print settings:

- Material: TPU 95A
- Nozzle: `0.4 mm`
- Layer height: `0.20 mm`
- First layer height: `0.24 mm`
- Wall loops: `4`
- Top/bottom shell layers: `5`
- Infill: `25% gyroid`
- Supports: off
- Brim: outer brim only, `4-5 mm`
- Speed: slow TPU speeds, about `25-40 mm/s`

## 9. V2 Compliance Check Against Challenge

| Challenge Requirement | V2 Status | Notes |
|---|---|---|
| Survive `3 m` drop | Partially satisfies, needs physical test | V2 includes ABS shell and TPU bumpers, but must be tested. |
| Concrete floor | Designed for hard floor | Original user mentioned marble; concrete is similar hard-impact case. |
| Electronics intact | Intended | TPU cradle and lid pad hold electronics. |
| Record X/Y/Z acceleration | Outside mechanical design scope | Nicla Sense ME can provide IMU data; firmware still needed. |
| Wireless transfer | Outside mechanical design scope | Nicla BLE should work through ABS/TPU. |
| Do not touch after landing | Mechanical design supports sealed enclosure | Firmware must auto-detect landing and advertise/serve data. |
| No adhesives/tape | Satisfies | Uses twist-lock and press-fit TPU parts. |
| Fabrication | Satisfies | Designed for FDM on Creality K1 Max. |
| AI Logbook | Satisfies starting point | This file documents AI process and decisions. |

Conclusion:

V2 follows the mechanical and fabrication requirements of the challenge, except that final proof still requires real physical drop testing and firmware/data-transfer implementation.

## 9.1 Current V6 Compliance Check Against Challenge

| Challenge Requirement | V6 Status | Notes |
|---|---|---|
| Survive `3 m` drop | In progress | V5 TPU survived material-wise; V6 must now be tested for lid retention. |
| Concrete/hard floor | In progress | Tests were performed on a hard indoor stone/tile floor, similar hard-impact behavior. |
| Electronics intact | Intended, needs final proof | V6 includes integrated battery pocket and Nicla retainers. |
| Record X/Y/Z acceleration | Outside mechanical design scope | Nicla firmware still needed. |
| Wireless transfer | Outside mechanical design scope | BLE retrieval still needed. |
| Do not touch after landing | Mechanical design in progress | V6 is designed to stay closed after impact; must pass repeated dummy-mass drops. |
| No adhesives/tape/glue/screws/zip ties | Satisfies | Closure is geometry-only TPU press/snap fit. |
| Fabrication | Satisfies | Designed for TPU 95A FDM on Creality K1 Max. |
| AI Logbook | Satisfies, ongoing | Includes design iterations, failed tests, video analysis, and redesign decisions. |

V6 acceptance target:

```text
10 dummy-mass drops from challenge height, random orientation.
Pass = lid remains closed in all 10 drops.
```

## 10. Known Risks and Open Questions

1. Battery dimensions are still assumed as `30 x 20 x 6 mm`; real battery must be measured.
2. V6 lid may be too tight or too loose depending on TPU brand, slicer flow, and print tolerance.
3. If V6 is too tight, reduce `snap_bead_d` from `56.8` to `56.4` in the SCAD.
4. If V6 is too loose, increase `snap_bead_d` from `56.8` to `57.0`.
5. V6 needs repeated random-orientation dummy-mass drops before using the real Nicla.
6. Firmware must detect impact/landing automatically.
7. Wireless data retrieval must work without opening or touching the enclosure after landing.

## 11. What We Assumed Initially and What Changed

Initial assumption:

- A compact flat puck would be enough.

What changed:

- AI and user critique showed that a flat puck could produce high peak impact because of short stopping distance.
- The design pivoted to taller V2 with TPU bumpers.

Initial assumption:

- Friend's hemisphere ChatGPT design might be ready to print.

What changed:

- STL inspection showed disconnected lock features and many mesh islands.
- It was not print-ready.

Initial assumption:

- A sphere/hemisphere is automatically better.

What changed:

- It is better for rounded impact, but also heavier and harder to print.
- V2 is better for the first prototype.

Initial assumption:

- A hard shell with small bayonet lugs would be the best closure.

What changed:

- PLA was the practical hard material available, and PLA was too brittle for the lock features.
- Physical testing showed the hard-shell direction was not reliable with available materials.
- The design pivoted to a TPU-only press-fit capsule.

Initial assumption:

- A single TPU snap bead would be enough to keep the lid closed.

What changed:

- V5 survived impact without breaking, but video analysis showed that edge impacts could peel the lid open.
- V6 added a second snap bead and an outer anti-peel skirt.

## 12. Where AI Helped Most

- Quickly compared design geometries.
- Calculated drop speed and impact energy.
- Generated parametric OpenSCAD.
- Exported STL files with OpenSCAD.
- Found disconnected mesh islands in the friend design.
- Created digital twin calculation scripts.
- Created slicer settings and print package.
- Adapted the design after real physical test failures.
- Used video-frame extraction with `ffmpeg` to analyze drop-test behavior.
- Converted the observed failure into a specific mechanical redesign: V6 dual-lock TPU closure.

## 13. Where AI Failed or Needed Correction

- The first design was too flat.
- V3 did not match the requested hemisphere architecture closely enough.
- Some early STL exports needed geometry fixes for disconnected components.
- The user had to challenge the AI to preserve the friend design concept instead of drifting back to the compact V2 idea.
- The V2 rigid bayonet lock was not appropriate once the real available hard material became PLA.
- The first TPU press-fit V5 design underestimated edge-impact peel-out.
- The user had to provide physical test results and videos before the AI could identify the real closure failure mode.

## 14. What We Would Prompt Differently Next Time

Better prompt:

```text
Create a true two-hemisphere enclosure with the same architecture as the reference STL, but rebuild all geometry parametrically and verify every STL for connected components, lock clearances, and internal fit. Do not switch to a puck/capsule design unless explicitly approved.
```

Why:

- It would prevent AI from optimizing toward a different shape too early.
- It would preserve design intent while still improving engineering quality.

## 15. Next Actions

1. Print V6 TPU bottom cup and V6 TPU dual-lock lid.
2. Test empty lid fit:
   - lid should seat fully,
   - lid should resist edge peeling by hand,
   - lid should still be removable before final assembly.
3. If V6 lid is too tight, edit `snap_bead_d = 56.4` in `nicla_drop_capsule_v6_tpu_dual_lock.scad`.
4. If V6 lid is too loose, edit `snap_bead_d = 57.0`.
5. Measure the real LiPo battery and confirm it is within the assumed `30 x 20 x 6 mm` range.
6. Assemble with dummy mass first.
7. Run repeated random-orientation dummy drops:
   - `0.5 m`,
   - `1 m`,
   - `2 m`,
   - `3 m`,
   - then at least `10` challenge-height drops.
8. Only after dummy tests pass, install the real Nicla and battery.
9. Develop firmware for Nicla Sense ME:
   - record acceleration,
   - detect impact/landing,
   - advertise or serve data over Bluetooth,
   - allow retrieval without opening device.
10. Build live plotting script for X/Y/Z/resultant acceleration.
11. Add final drop-test results and telemetry screenshots to this AI logbook.

---

## 16. Firmware and Software Development (AI-Assisted)

This section documents the complete firmware and Python software stack built with AI assistance after the mechanical design was established.

### 16.1 Overview

Once the enclosure direction was confirmed, the challenge required:

- Firmware on the Nicla Sense ME that autonomously detects a drop and records acceleration.
- BLE transmission of the recorded data without opening the device.
- A Python script to receive, visualise, and export the data on drop day.
- A live-stream bonus mode showing real-time orientation and phase detection.

All code was written collaboratively using Claude (Anthropic) as AI co-engineer across multiple sessions.

Files produced:

| File | Purpose |
|---|---|
| `Blackbox_Simulation/nicla_blackbox/nicla_blackbox.ino` | Arduino firmware for Nicla Sense ME |
| `Blackbox_Simulation/visualizer.py` | BLE download + post-analysis dashboard |
| `Blackbox_Simulation/live_stream.py` | Live rolling BLE stream viewer |
| `Blackbox_Simulation/simulate_drop.py` | Offline drop simulator (no hardware needed) |

### 16.2 Firmware Architecture (`nicla_blackbox.ino`)

The firmware runs a five-state machine on the nRF52832 SoC:

```
IDLE → FREEFALL_DETECT → RECORDING → DATA_READY → (download via BLE)
         ↕
     LIVE_STREAM  (parallel mode, activated by Python CMD_STREAM command)
```

State transitions:

- `IDLE`: Sensor warms up for 30 stable samples (0.7–1.3 g window). Once armed, fills a 100-sample pre-impact ring buffer and watches for free-fall.
- `FREEFALL_DETECT`: Triggered when resultant drops below 0.25 g. Confirmed after 80 ms. If the device recovers before 80 ms, it returns to IDLE (prevents false triggers from vibrations).
- `RECORDING`: Captures 400 post-impact samples. LED turns red.
- `DATA_READY`: Pulses white LED. Waits for Python `visualizer.py` to connect and download the 500-sample buffer over BLE.
- `LIVE_STREAM`: Activated by a `0x02` command byte from `live_stream.py`. Streams 20-byte packets continuously at 200 Hz until disconnected.

Critical init order discovered during development:

```
BHY2.begin() MUST come before BLE.begin()
```

Reversing this order silently kills all BHI260AP sensor events — the sensors return 0,0,0 with no error message. This was found by testing and confirmed by inspecting the Arduino_BHY2 library internals with AI assistance.

### 16.3 BLE Packet Design

Two packet formats were designed, both fitting within the BLE default ATT MTU payload limit:

**Download packet — 6 bytes** (used by `visualizer.py`):

```
[int16 ax]  [int16 ay]  [int16 az]
```

**Live-stream packet — 20 bytes** (used by `live_stream.py`):

```
[int16 ax]  [int16 ay]  [int16 az]   ← acceleration
[int16 gx]  [int16 gy]  [int16 gz]   ← gyroscope
[int16 qx]  [int16 qy]  [int16 qz]  [int16 qw]  ← quaternion rotation vector
```

20 bytes is exactly the BLE ATT MTU default payload (23 bytes MTU minus 3 bytes header). This was chosen deliberately to avoid MTU negotiation, which is unreliable across BLE stacks on Windows.

Python unpack format: `struct.unpack("<hhhhhhhhhh", data)` — 10 signed int16 little-endian values.

### 16.4 Critical Scale Bug — BHI260AP Q12 Fixed-Point Format

**This was the single most important technical discovery of the software development phase.**

The BHI260AP IMU outputs acceleration in Q12 fixed-point format:

```
1 g = 4096 LSB
```

The initial firmware and Python code divided all raw values by 1000, which is the scale factor for many other IMU sensors. This produced a stationary resultant of approximately 4.1 g instead of the correct 1.0 g.

Verification with real sensor CSV data:

```
sqrt(3075² + 91² + 2727²) / 4096 = 1.003 g   ← correct
sqrt(3075² + 91² + 2727²) / 1000 = 4.11 g    ← wrong, constant false IMPACT
```

Consequence of the bug before fix:

- The device always read IMPACT when sitting on a table.
- The sensor armed gate (0.3–3.0 g) was never satisfied because stationary R was 4.1 g.
- Free-fall detection and impact detection both showed wrong results.
- The live dashboard always displayed IMPACT at rest.

Fix applied in both firmware and Python:

```cpp
// Firmware
#define ACCEL_SCALE  4096.0f
float R = sqrtf((x/4096.f)² + (y/4096.f)² + (z/4096.f)²);
```

```python
# Python
ACCEL_SCALE = 4096.0
ax = ax_raw / ACCEL_SCALE
```

After this fix, stationary R settled correctly at approximately 1.0 g and all phase detection logic worked as designed.

### 16.5 Sensors Used

Three BHI260AP sensors were activated:

| Sensor | ID | Purpose | Scale |
|---|---|---|---|
| Accelerometer | `SENSOR_ID_ACC` | Impact and free-fall detection | 4096 LSB/g (Q12) |
| Gyroscope | `SENSOR_ID_GYRO` | Rotation rate during impact | ÷16 ≈ deg/s |
| Rotation Vector | `SENSOR_ID_RV` | 3D orientation quaternion | ×10000 packed as int16 |

Sensors explicitly excluded: temperature, humidity, pressure, CO2, gas. These were not relevant to the drop challenge and removing them reduced heap and processing load on the nRF52832 (64 KB RAM).

### 16.6 Live Stream Dashboard (`live_stream.py`)

The live stream dashboard connects to the Nicla before the drop and provides a real-time view. It was built iteratively across multiple AI sessions.

Layout (3×2 grid):

| Panel | Content |
|---|---|
| Top-left | Phase banner (IDLE / FREE-FALL / IMPACT / SETTLE) |
| Top-right | 3D rotating board model driven by BHI260AP quaternion |
| Mid-left | Acceleration X/Y/Z waveforms |
| Mid-right | Gyroscope X/Y/Z waveforms |
| Bottom-left | Resultant |g| with threshold lines |
| Bottom-right | Live stats (current g, max g, Roll/Pitch/Yaw, sample count) |

#### Phase Detection Logic

A naive approach of reading the instantaneous resultant R once per animation frame (every 60–100 ms) would miss impact spikes that last only 5–20 ms. Two mechanisms were added to solve this:

**Window maximum:** Phase detection checks `max(last 20 samples)` rather than the current value. At 200 Hz, 20 samples = 100 ms of data, guaranteed to catch any spike that arrived during the animation gap.

**Impact latch:** Once IMPACT is triggered, the badge is held for 1500 ms regardless of current R. This ensures the red IMPACT indicator is always visible to the user even if they blink or look away at the wrong moment.

```python
if R_max > IMP_THRESH_G:          # 4.0 g threshold
    _impact_latch_until = now_ms + 1500
    return "IMPACT", R_med
if now_ms < _impact_latch_until:  # latch still active
    return "IMPACT", R_med
if R_min < FF_THRESH_G:           # 0.25 g threshold
    return "FREE-FALL", R_med
```

#### 3D Orientation Visualisation

The `draw_board_3d()` function renders a flat rectangular board model (representing the Nicla PCB) rotated by the live BHI260AP rotation vector quaternion. A quaternion-to-rotation-matrix conversion is applied each frame, and `Poly3DCollection` (matplotlib 3D) renders 6 coloured faces. Axis arrows show the board X/Y/Z frame in red/green/blue. Roll, Pitch, and Yaw angles are computed from the quaternion and shown as text overlay.

During IMPACT, the board face colours switch from blue to red as a secondary visual cue.

Redraw is throttled to every 5th animation frame (~300 ms) because `ax3d.cla()` (full 3D axis clear and rebuild) takes 30–50 ms on Windows and was causing the animation to freeze if called every frame simultaneously with axis rescaling.

#### Animation Freeze Bug and Fix

After adding the 3D panel, the dashboard was observed to freeze completely whenever the Nicla received a physical jerk. Root cause analysis identified three contributing factors:

1. `fig.canvas.draw_idle()` was called at the end of every animation frame. `FuncAnimation(blit=False)` already schedules redraws, so this caused a double-draw. During a jerk (all axes rescale + phase changes + 3D redraws simultaneously), the Tk event queue backed up faster than it drained and the window locked.
2. The 3D redraw ran every 60 ms frame, exceeding the budget during heavy frames.
3. No exception handler existed in the update callback — any exception silently killed the animation timer.

Fixes applied:

- Removed `fig.canvas.draw_idle()`.
- Throttled 3D redraw to every 5th frame.
- Wrapped animation update in `try/except` so errors print and continue rather than killing the animation.
- Increased animation interval from 60 ms to 100 ms to give the Tk event loop breathing room.

### 16.7 Post-Analysis Dashboard (`visualizer.py`)

After the live stream session ends (Ctrl+C or window close), `live_stream.py` automatically calls `visualizer.py` to produce a full post-analysis dashboard.

The dashboard extracts a ±6-second window around the largest detected impact from the full recording. This avoids showing 5 minutes of idle data and focuses on the event of interest.

Multiple drop detection: the script finds all peaks in the resultant that exceed 4.0 g and are separated by at least 1.5 seconds. Each event is reported to the console with its timestamp and peak g value.

#### Phase Detection in Post-Analysis (`detect_phases`)

A separate phase detection algorithm runs on the stored data to produce a colour-coded timeline:

- `IDLE` (grey) — device at rest
- `FREE-FALL` (blue) — resultant < 0.25 g
- `IMPACT` (red) — peak impact region
- `SETTLE` (yellow) — coming to rest after impact

**Bug found and fixed:** The initial backward-search algorithm to find the free-fall start began at the impact index itself. The impact sample has a very high resultant (e.g., 13 g), so the search stopped immediately on the first iteration, returning zero free-fall duration for every drop.

Fix:

```python
# Wrong — starts at impact peak (R=13g), stops immediately
for i in range(imp, 0, -1):

# Correct — starts one sample before impact, walks back through the free-fall region
for i in range(imp-1, -1, -1):
    if R[i] > 0.60:
        ffi = i; break
```

After this fix, short free-fall phases (low-height drops) are correctly detected and displayed. The fix was verified with synthetic test scenarios in the sandbox before being applied to the file.

**Bug found and fixed — 8873 ms impossible free-fall:** In an early version using a forward search, the algorithm found the first-ever R < 0.30 g dip anywhere in the recording as the free-fall start. For a 175-second session, this dip occurred 8873 ms before the actual impact, making the free-fall duration appear physically impossible. Switching to a backward search from the impact peak eliminated this entirely.

**Phase label overlap fix:** For very short free-fall durations (low-height drops), phase text labels overlapped in the timeline bar. Text is now suppressed for any segment narrower than 4% of the total time span.

### 16.8 Simulation (`simulate_drop.py`)

An offline drop simulator was created to test and validate the Python visualisation code without needing the physical hardware. It generates synthetic X/Y/Z acceleration data for a 3-metre drop using:

- Free-fall profile (R approaching 0 g over 782 ms).
- Impact spike (clipped at 16 g, the BHI260AP hardware limit).
- Ringing and settle profile post-impact.
- Noise and orientation variation.

This allowed the full dashboard pipeline to be tested and debugged without waiting for hardware availability.

### 16.9 Key Numbers for the Drop Challenge

| Quantity | Value |
|---|---|
| Drop height | 3 m |
| Free-fall time | ~782 ms |
| Impact velocity | 7.67 m/s |
| BHI260AP range | ±16 g (clips at impact — expected) |
| Accel scale | 4096 LSB / g (Q12) |
| Gyro scale | ÷16 ≈ deg/s (approximate) |
| Free-fall threshold | < 0.25 g resultant |
| Impact threshold | > 4.0 g resultant |
| Firmware sample rate | 200 Hz |
| BLE packet size | 20 bytes (live), 6 bytes (download) |
| Pre-impact buffer | 100 samples (500 ms) |
| Post-impact buffer | 400 samples (2000 ms) |

### 16.10 Where AI Helped Most in Software Phase

- Identified the Q12 scale factor mismatch (1000 vs 4096) — the root cause of all false phase detections.
- Reconstructed the complete firmware after it was accidentally overwritten with a BLE example sketch.
- Diagnosed and fixed the `const uint8_t*` → `uint8_t` compilation error in the BLE characteristic read.
- Designed the 20-byte StreamPkt to exactly fit the BLE ATT MTU default payload.
- Built the 3D quaternion board visualisation using `Poly3DCollection`.
- Diagnosed the animation freeze caused by `draw_idle()` double-draw and 3D redraw overhead.
- Fixed the backward-search bug in `detect_phases` that returned 0 ms free-fall for every drop.
- Verified fixes using synthetic test scenarios in a sandboxed Python environment before applying to files.

### 16.11 Where AI Needed Correction in Software Phase

- First live stream packet was 12 bytes (accel + gyro only). The quaternion was added later, requiring the firmware struct, BLE characteristic size, and Python unpack format all to be updated consistently across three files.
- The initial sensorArmed gate was too wide (0.3–3.0 g), which was only relevant before the scale fix. After the scale fix it was tightened to 0.7–1.3 g.
- The GYRO_SCALE value of 16.0 is approximate. The actual deg/s conversion depends on the BHI260AP gyro range setting and was not formally characterised; it is adequate for visual display but not for precision measurement.
- The impact latch duration (1500 ms) was chosen empirically to ensure visibility on the live dashboard. It may cause the IMPACT badge to remain visible longer than the true physical event.

### 16.12 Git Repository

A local git repository was initialised for the full Blackbox project folder to track all firmware, Python scripts, CAD files, and documentation from this point forward.

Repository root:

```
D:\MASTER SPAI.2025\Semester 2\Rapid prototyping\Blackbox
```

Branch: `main`

Initial commit covers all files produced from project kickoff through firmware completion and live dashboard development.
