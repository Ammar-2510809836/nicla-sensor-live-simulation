"""
Simplified digital twin for the Nicla Sense ME drop capsule V2.

This is not FEA. It is a transparent lumped-mass energy model:
  - Reads STL volumes as geometry-derived estimates.
  - Estimates printed mass from density and a conservative print factor.
  - Computes impact velocity, energy, average force, and average g-load
    for several effective stopping distances.

Run:
  python digital_twin_drop_model.py
"""

from __future__ import annotations

import csv
import json
import math
import re
from pathlib import Path


G = 9.81

PARTS = [
    ("v2_bottom_shell_abs.stl", "ABS", 1.04, 0.90),
    ("v2_top_lid_abs.stl", "ABS", 1.04, 0.90),
    ("v2_internal_tpu_cradle.stl", "TPU", 1.20, 0.95),
    ("v2_tpu_lid_pad.stl", "TPU", 1.20, 0.95),
    ("v2_bottom_tpu_bumper.stl", "TPU", 1.20, 0.95),
    ("v2_top_tpu_bumper.stl", "TPU", 1.20, 0.95),
    ("v2_side_tpu_ring.stl", "TPU", 1.20, 0.95),
]

ELECTRONICS_G = {
    "Arduino Nicla Sense ME": 2.0,
    "assumed small LiPo/cell": 8.0,
    "wires/connector allowance": 2.0,
}

STOPPING_DISTANCES_MM = [4, 6, 8, 10, 12, 14]
DROP_HEIGHTS_M = [3.0, 4.0]


def read_ascii_stl_triangles(path: Path):
    vertices = []
    current = []
    vertex_re = re.compile(
        r"\s*vertex\s+([-+0-9.eE]+)\s+([-+0-9.eE]+)\s+([-+0-9.eE]+)"
    )
    for line in path.read_text(errors="ignore").splitlines():
        match = vertex_re.match(line)
        if not match:
            continue
        current.append(tuple(float(match.group(i)) for i in range(1, 4)))
        if len(current) == 3:
            vertices.append(tuple(current))
            current = []
    return vertices


def dot(a, b):
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]


def cross(a, b):
    return (
        a[1] * b[2] - a[2] * b[1],
        a[2] * b[0] - a[0] * b[2],
        a[0] * b[1] - a[1] * b[0],
    )


def stl_volume_mm3(path: Path) -> float:
    signed = 0.0
    for v1, v2, v3 in read_ascii_stl_triangles(path):
        signed += dot(v1, cross(v2, v3)) / 6.0
    return abs(signed)


def main() -> None:
    part_rows = []
    printed_mass_g = 0.0
    for filename, material, density_g_cm3, print_factor in PARTS:
        volume_mm3 = stl_volume_mm3(Path(filename))
        volume_cm3 = volume_mm3 / 1000.0
        mass_g = volume_cm3 * density_g_cm3 * print_factor
        printed_mass_g += mass_g
        part_rows.append(
            {
                "file": filename,
                "material": material,
                "stl_volume_cm3": round(volume_cm3, 2),
                "density_g_cm3": density_g_cm3,
                "print_factor": print_factor,
                "estimated_mass_g": round(mass_g, 1),
            }
        )

    electronics_mass_g = sum(ELECTRONICS_G.values())
    total_mass_g = printed_mass_g + electronics_mass_g
    total_mass_kg = total_mass_g / 1000.0

    impact_rows = []
    for height_m in DROP_HEIGHTS_M:
        velocity = math.sqrt(2 * G * height_m)
        energy = total_mass_kg * G * height_m
        for stop_mm in STOPPING_DISTANCES_MM:
            stop_m = stop_mm / 1000.0
            avg_decel_g = velocity * velocity / (2 * stop_m * G)
            avg_force_n = energy / stop_m
            impact_rows.append(
                {
                    "drop_height_m": height_m,
                    "impact_velocity_m_s": round(velocity, 2),
                    "impact_energy_j": round(energy, 2),
                    "effective_stopping_distance_mm": stop_mm,
                    "average_deceleration_g": round(avg_decel_g),
                    "average_force_n": round(avg_force_n, 1),
                    "note": "Peak g can be higher than average; TPU response is nonlinear.",
                }
            )

    report = {
        "model_type": "lumped mass energy model, not FEA",
        "assumptions": {
            "gravity_m_s2": G,
            "electronics_mass_g": ELECTRONICS_G,
            "stopping_distances_mm": STOPPING_DISTANCES_MM,
            "mass_note": "Weigh the printed assembly for final calculations.",
        },
        "parts": part_rows,
        "estimated_printed_part_mass_g": round(printed_mass_g, 1),
        "estimated_total_mass_g": round(total_mass_g, 1),
        "impact_cases": impact_rows,
    }

    Path("v2_digital_twin_report.json").write_text(json.dumps(report, indent=2))
    with Path("v2_impact_cases.csv").open("w", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=impact_rows[0].keys())
        writer.writeheader()
        writer.writerows(impact_rows)

    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
