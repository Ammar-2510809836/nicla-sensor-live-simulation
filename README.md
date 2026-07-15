# Blackbox Challenge — Autonomous Drop Capsule (Robot 4-Lock Edition)
**FH Kufstein Tirol · Rapid Prototyping SPS.BBM.24**  
*Co-engineered with Generative AI (Claude & ChatGPT)*

**Project Members:**
* Khalid Ammar
* Sarwar Muhammad Faheem
* Pathak Keyuri Dhaval
* Puri Ashna


---

## 1. Project Overview & Challenge Setup

The **Blackbox Challenge** requires teams to engineer an autonomous, wireless impact-data logging device. The device must:
1. **Survive a 3-metre free-fall** onto a bare concrete floor with its internal electronics remaining fully functional.
2. **Record high-frequency X, Y, Z acceleration telemetry** covering the entire duration of the free-fall, impact shock, and structural settlement.
3. **Detect landing autonomously**, transition states, and serve/transmit the captured data wirelessly.
4. **Remain completely untouched and sealed** post-impact (no opening, no resetting, and no manual connection).
5. **Use zero adhesives, tape, glue, screws, or zip ties**—all joints and seals must rely entirely on physical geometry.

### Team Hardware Adaptation
While the challenge guidelines specify an ESP32 with an integrated battery, our team selected a more compact, sensor-rich alternative:
* **Microcontroller:** Arduino Nicla Sense ME (ABX00050) — equipped with a Nordic nRF52832 SoC (64 KB RAM, 512 KB Flash) and BLE capability.
* **IMU Sensor:** Bosch BHI260AP (high-frequency accelerometer, gyroscope, and rotation vector quaternion).
* **Power Source:** A small 3.6V LiPo battery cell (~30 x 20 x 6 mm) secured directly inside the capsule body.
* **Transmission Protocol:** Bluetooth Low Energy (BLE) communicating with a desktop visualization client.

---

## 2. AI Integration & Process Documentation

Generative AI was used not as a search engine, but as an active **co-engineer** for structural design, mathematical verification, firmware implementation, and visualization.

### AI Co-Engineering Approach & Workflows
* **Physics & Impact Modeling:** Calculated free-fall velocity, drop energy, and peak decelerations depending on structural stopping distances.
* **Parametric OpenSCAD CAD Generation:** Generated SCAD scripts containing full geometry parameters (diameters, clearances, wall thickness, snap beads).
* **Firmware State-Machine Design:** Constructed the nRF52832 state-machine to handle real-time ring buffering, free-fall gates, and BLE transmission.
* **Data Visualization Pipelines:** Wrote the matplotlib dashboards, the Three.js WebSocket BLE bridge, and post-analysis phase-detection code.

### Prompts & AI Interaction Examples

#### Example 1: Physics-Driven Design Input
> **Prompt:** *Calculate the impact velocity and impact energy for a 3-meter drop onto concrete. The total mass is 86 grams. If our TPU capsule bumper provides a 12 mm stopping distance, what is the average deceleration in g? What if we increase the stopping distance to 20 mm?*
> 
> **AI Response:** 
> * Impact Velocity: $v = \sqrt{2gh} = \sqrt{2 \times 9.81 \times 3} \approx 7.67\text{ m/s}$.
> * Impact Energy: $E = mgh = 0.086\text{ kg} \times 9.81\text{ m/s}^2 \times 3\text{ m} \approx 2.53\text{ Joules}$.
> * Average Deceleration: $a_{\text{avg}} = \frac{v^2}{2s}$.
>   * At $12\text{ mm}$ stopping distance: $a_{\text{avg}} = \frac{7.67^2}{2 \times 0.012} \approx 2451\text{ m/s}^2 \approx 250g$.
>   * At $20\text{ mm}$ stopping distance: $a_{\text{avg}} = \frac{7.67^2}{2 \times 0.020} \approx 1471\text{ m/s}^2 \approx 150g$.
> * **Design Action:** To protect the Nicla sensor, we must maximize TPU flex and structural stopping distance.

#### Example 2: Resolving a Critical nRF52832 Startup Bug
> **Prompt:** *When I initialize both Arduino_BHY2 and ArduinoBLE on the Nicla Sense ME, the IMU returns 0 for all acceleration axes, but there are no compiler errors. What is causing this conflict?*
> 
> **AI Analysis & Solution:** 
> The BHI260AP sensor coprocessor shares resource pathways with the BLE stack. In the Arduino Nicla libraries, `BHY2.begin()` must run *before* `BLE.begin()`. If BLE is initialized first, it claims the hardware interfaces and silently blocks the sensor's event system. Rearranging the initialization sequence resolves the issue.

---

### Key Pivots & Critical Reflection (The Four Questions)

#### Q1: What did we assume at the start — and what turned out to be wrong?
* **Assumption:** A rigid ABS outer puck with a twist-lock/bayonet mechanism (V1/V2) would protect the internal electronics best.
* **Reality:** Real print availability restricted us to PLA and TPU. PLA was too brittle for small bayonet lock rails and cracked upon drop impacts. The rigid twist-lock mechanism failed at low heights (~3 ft). We had to abandon rigid PLA shells and pivot entirely to flexible, energy-absorbing TPU 95A enclosures.

#### Q2: Where did the AI suggest a fundamentally different approach?
* **Lid Retention Design:** When the first press-fit TPU design (V5) popped open on edge impacts, the AI suggested adding a dual concentric snap-bead profile combined with an overlapping outer "anti-peel skirt". This prevented local ovalization from peeling the lid from the side during bouncing.
* **Phase Detection Algorithm:** Rather than searching forward for free-fall, the AI suggested a backward search starting from the peak impact index to detect the exact start of the free-fall state, preventing false positives from initial handling.

#### Q3: Where did the AI fail, and we had to decide ourselves?
* **Print-bed Adhesion & Stable Geometry:** In V10, the AI generated a robot-styled TPU capsule with small rounded feet resting at $Z=0$. During printing, the heavy overhangs and tall organic supports caused the print to peel off the build plate, resulting in spaghetti. The AI failed to predict the high elastic shear force of TPU printing. 
* **Our Solution (V10.1):** We manually moved the feet upward and flattened the capsule base so the entire bottom face rested flat on the bed at $Z=0$ (resulting in `v10_1_tpu_robot_body_FLAT_BASE_PRINT_SAFE.stl`).

#### Q4: What would we prompt differently next time?
> *"Generate FDM-optimized, single-envelope OpenSCAD geometries that feature a continuous flat base resting at Z=0. Avoid floating features requiring structural supports taller than 10mm. Ensure snap-fit clearances account for 0.2mm TPU material expansion."*

---

## 3. Mechanical Engineering & Fabrication

### Mechanical Design Evolution

```
[V1: Flat ABS Puck] ──> [V2: ABS Shell + TPU Cradle] ──> [PLA Failure: Brittle Locks]
                                                                  │
[V6: TPU Dual-Lock] <── [V5: TPU Press-Fit (Peeling)] <───────────┘
         │
[V10 / V10.1: Final TPU Robot 4-Lock Deep] (Flat Base, Anti-Peel Skirt, 4-Snap Ribs)
```

1. **V1 Puck:** Too flat, minimal stopping distance, high acceleration.
2. **V2 Capsule:** Multi-part ABS outer shell and TPU cradle. Abandoned after physical testing showed PLA was too brittle for the lock lugs.
3. **V5 Press-Fit TPU:** Pivot to TPU-only. Survived drops but popped open on angled/edge impacts.
4. **V6 Dual-Lock TPU:** Deeper plug, dual snap-bead grooves, and an anti-peel outer skirt.
5. **V10 / V10.1 TPU Robot (Final Design):** A thematic robot enclosure featuring a deep four-lock plug and stable printing geometry.

### Final V10 / V10.1 Design Details & Geometry
The final design uses a robot form factor, where the head acts as the lid and the body acts as the storage cup for the Nicla and battery.

#### Final 3D-Printed TPU Robot Capsule Design
![Final Robot Design](IMG_20260622_175009.jpg)

* **Lid Plug Depth:** $19.5\text{ mm}$ deep neck insertion to prevent tilting.
* **Four Snap Ribs:** Rib diameter $57.10\text{ mm}$ engaging into $58.05\text{ mm}$ grooves.
* **Lock Depths:** Grooves located at $4.0$, $7.9$, $11.8$, and $15.7\text{ mm}$ from the rim.
* **Anti-Peel Skirt:** External TPU skirt wrapping $10.0\text{ mm}$ down the body's outer wall to seal the seam from lateral impacts.
* **Flat-Base Print Safety (V10.1):** The feet and hands were raised so that the body cup has a completely flat, wide base on the print bed, eliminating support failure.

| Component / STL File | Watertight | Boundary Edges | Non-Manifold Edges | Bounding Box (mm) | Volume |
|---|---|---|---|---|---|
| **Body:** [v10_1_tpu_robot_body_FLAT_BASE_PRINT_SAFE.stl](file:///d:/MASTER%20SPAI.2025/Semester%202/Rapid%20prototyping/Blackbox/V10_TPU_ROBOT_4LOCK_DEEP/v10_1_tpu_robot_body_FLAT_BASE_PRINT_SAFE.stl) | `true` | `0` | `0` | $106.98 \times 64.00 \times 57.50$ | $48.5\text{ cm}^3$ |
| **Lid:** [v10_1_tpu_robot_head_4lock_PRINT_SAFE.stl](file:///d:/MASTER%20SPAI.2025/Semester%202/Rapid%20prototyping/Blackbox/V10_TPU_ROBOT_4LOCK_DEEP/v10_1_tpu_robot_head_4lock_PRINT_SAFE.stl) | `true` | `0` | `0` | $76.00 \times 67.00 \times 64.50$ | $119.0\text{ cm}^3$ |

### Creality TPU 95A Print Settings (Creality K1 Max)
TPU 95A is highly flexible and requires slow extrusion speeds and high bed adhesion:
* **Nozzle Temperature:** $225^\circ\text{C}$ (First Layer), $220^\circ\text{C}$ (Active Layers).
* **Bed Temperature:** $50^\circ\text{C}$ (First Layer), $45^\circ\text{C}$ (Active Layers).
* **Print Speeds:** First Layer: $15\text{ mm/s}$, Outer Walls: $25\text{ mm/s}$, Infill/Inner: $35\text{ mm/s}$.
* **Extrusion & Walls:** $5$ wall loops, $6$ top/bottom layers.
* **Infill:** $20\%$ Gyroid (provides isotropic energy absorption).
* **Brim:** $10\text{ mm}$ outer brim with $0\text{ mm}$ gap for absolute plate adhesion.
* **Supports:** Tree/organic supports (build plate only) for the hands and antenna overhangs.

---

## 4. Firmware & BLE Protocol

The Nicla Sense ME runs a state-machine that logs data autonomously to RAM and streams telemetry via BLE.

```
IDLE ──[R < 0.25g]──> FREEFALL ──[80ms confirmed]──> RECORDING (Red LED) ──[Settle]──> DATA READY (White Pulse)
```

### Critical Scaler Fix: BHI260AP Q12 Format
A critical discovery was that the Bosch BHI260AP outputs accelerometer values in **Q12 fixed-point format** ($1g = 4096\text{ LSB}$) rather than $1000\text{ LSB/g}$. 
Using a standard $1000$ scale factor caused the resting resultant to read $4.1g$, keeping the device in constant "impact" mode. Dividing by $4096.0$ resolved this bug, allowing stationary acceleration to calibrate correctly at $1.0g$.

### BLE Characteristic Mapping (Service UUID Suffixes)
* `...1214` [STATUS]: Notifies current state (0=IDLE, 1=FF, 2=REC, 3=READY, 4=SENDING).
* `...1314` [DATA]: Notifies 6-byte packets (`[int16 ax, int16 ay, int16 az]`) or 20-byte live packets.
* `...1414` [CTRL]: Writes command bytes (`0x01` = Request download, `0x02` = Start live stream, `0xFF` = Reset).

---

## 5. Data Visualization & Presentation

We created three distinct visualization clients to display telemetry.

### 1. Live Matplotlib Dashboard (`live_stream.py`)
Features a 3×2 plotting grid showing rolling acceleration waveforms, gyroscope data, resultant force, and a **quaternion-driven 3D rendering of the Nicla board orientation** using `Poly3DCollection`. 
* **Latching Logic:** Keeps the red "IMPACT" banner active for $1500\text{ ms}$ post-impact, ensuring short millisecond shock waves remain visible.
* **Performance Throttling:** Re-renders the 3D board every 5th frame (~300 ms) to avoid freezing Matplotlib during fast rescales.

### 2. Post-Drop Analyzer (`visualizer.py`)
Automatically triggers after download, isolates a $\pm 6$-second event window around the peak impact, detects drop phases, and plots them.

### 3. Three.js browser dashboard (`dashboard.html`)
Combines a Python websocket bridge (`ble_bridge.py`) with a Three.js web app. It rotates a 3D model of the Nicla board (`niclaSenseME.glb`) in real time and flashes red ambient light coordinates to indicate the directional vector of the impact force.

---

### Dashboard Previews & Telemetry Output

#### Matplotlib Telemetry Run
Shows the free-fall signature, the clipped $16g$ impact spike, and structural damping.
![Matplotlib Telemetry Dashboard](blackbox_sim_20260612_224435.png)

#### Web-based Three.js Dashboard
Real-time rotation vector tracking and 3D visual twin.
![Three.js Web Dashboard](Blackbox_Simulation/nicla%20html/HTML%20live%20dashboard.png)

#### Post-Drop Phase Analysis
Color-coded phases showing the exact free-fall duration and settling signature.
![Post-Drop Phase Analysis](Blackbox_Simulation/nicla%20html/live_stream_20260624_161857.png)

---

## How to Run

### 1. Flash Firmware
1. Open [nicla_blackbox.ino](file:///d:/MASTER%20SPAI.2025/Semester%202/Rapid%20prototyping/Blackbox/Blackbox_Simulation/nicla_blackbox/nicla_blackbox.ino) in Arduino IDE.
2. Install `Arduino_BHY2` and `ArduinoBLE` libraries.
3. Select **Arduino Nicla Sense ME** and upload.

### 2. Live Stream Dashboard
```bash
cd Blackbox_Simulation
pip install bleak matplotlib numpy
python live_stream.py
```

### 3. 3D Web Dashboard
```bash
cd "Blackbox_Simulation/nicla html"
pip install bleak websockets
python ble_bridge.py
# Open http://localhost:8000/dashboard.html in Google Chrome
```
