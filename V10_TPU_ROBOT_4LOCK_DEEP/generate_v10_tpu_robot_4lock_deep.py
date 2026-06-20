from __future__ import annotations

from pathlib import Path

import numpy as np
import trimesh
from trimesh.transformations import rotation_matrix, translation_matrix


OUT = Path(__file__).resolve().parent

SECTIONS = 96
NICLA_XY = 22.86
BATTERY_X, BATTERY_Y, BATTERY_Z = 30.0, 20.0, 6.0

BODY_H = 40.0
INNER_D = 55.0
FLOOR = 3.6

PLUG_DEPTH = 19.5
PLUG_OD = 54.45
PLUG_INNER_D = 43.0
SNAP_BEAD_D = 57.10
SNAP_BEAD_H = 1.25
SNAP_GROOVE_D = 58.05
SNAP_GROOVE_H = 1.65
SNAP_DEPTHS = [4.0, 7.9, 11.8, 15.7]
SKIRT_OUTER_D = 67.0
SKIRT_INNER_D = 62.7
SKIRT_H = 10.0


def cyl(d: float, h: float, z: float, sections: int = SECTIONS) -> trimesh.Trimesh:
    return trimesh.creation.cylinder(
        radius=d / 2,
        height=h,
        sections=sections,
        transform=translation_matrix([0, 0, z]),
    )


def box(extents: tuple[float, float, float], center: tuple[float, float, float]) -> trimesh.Trimesh:
    return trimesh.creation.box(extents=extents, transform=translation_matrix(center))


def sphere(d: float, center: tuple[float, float, float]) -> trimesh.Trimesh:
    mesh = trimesh.creation.uv_sphere(radius=d / 2, count=[32, 16])
    mesh.apply_translation(center)
    return mesh


def moved(mesh: trimesh.Trimesh, offset: tuple[float, float, float]) -> trimesh.Trimesh:
    mesh.apply_translation(offset)
    return mesh


def segment_cylinder(d: float, start: tuple[float, float, float], end: tuple[float, float, float]) -> trimesh.Trimesh:
    return trimesh.creation.cylinder(radius=d / 2, sections=40, segment=np.array([start, end]))


def superellipsoid(extents: tuple[float, float, float], center: tuple[float, float, float], e: float = 0.36) -> trimesh.Trimesh:
    mesh = trimesh.creation.uv_sphere(radius=1.0, count=[72, 36])
    mesh.apply_scale(np.array(extents) / 2.0)
    mesh.apply_translation(center)
    mesh.fix_normals()
    return mesh


def revolve(points: list[tuple[float, float]]) -> trimesh.Trimesh:
    mesh = trimesh.creation.revolve(np.array(points), sections=SECTIONS)
    mesh.fix_normals()
    return mesh


def build_body(print_safe: bool = False) -> trimesh.Trimesh:
    outer = revolve(
        [
            (0, 0),
            (30.0, 0),
            (32.0, 7.0),
            (32.0, 27.0),
            (30.75, BODY_H),
            (0, BODY_H),
            (0, 0),
        ]
    )

    cuts = [
        cyl(INNER_D, BODY_H - FLOOR + 1.0, FLOOR + (BODY_H - FLOOR + 1.0) / 2),
        cyl(INNER_D + 3.0, 2.2, BODY_H - 1.0),
    ]
    for depth in SNAP_DEPTHS:
        cuts.append(cyl(SNAP_GROOVE_D, SNAP_GROOVE_H, BODY_H - depth))
    body_shell = trimesh.boolean.difference([outer, trimesh.boolean.union(cuts, engine="manifold")], engine="manifold")

    rail_h = BATTERY_Z + 1.0
    rail_z = FLOOR + rail_h / 2 - 0.5
    internals = [
        box((BATTERY_X + 4.0, 2.0, rail_h), (0, BATTERY_Y / 2 + 2.2, rail_z)),
        box((BATTERY_X + 4.0, 2.0, rail_h), (0, -BATTERY_Y / 2 - 2.2, rail_z)),
        box((2.0, BATTERY_Y + 3.0, rail_h), (BATTERY_X / 2 + 2.0, 0, rail_z)),
        box((2.0, 6.0, rail_h), (-BATTERY_X / 2 - 2.0, BATTERY_Y / 2 - 4.0, rail_z)),
        box((2.0, 6.0, rail_h), (-BATTERY_X / 2 - 2.0, -BATTERY_Y / 2 + 4.0, rail_z)),
    ]

    for sx in [-1, 1]:
        for sy in [-1, 1]:
            x = sx * (NICLA_XY / 2 + 2.0)
            y = sy * (NICLA_XY / 2 + 2.0)
            internals.append(moved(cyl(4.0, 17.5, FLOOR + 8.0, sections=36), (x, y, 0)))

    collar = trimesh.boolean.difference(
        [cyl(64.0, 2.0, BODY_H - 1.0), cyl(INNER_D + 1.0, 2.4, BODY_H - 1.0)],
        engine="manifold",
    )

    legs_and_feet = [
        segment_cylinder(9.0, (-13, 0, 2), (-18, -2, -8)),
        segment_cylinder(9.0, (13, 0, 2), (18, -2, -8)),
        sphere(15.0, (-20, -4, -10)),
        sphere(15.0, (20, -4, -10)),
    ]
    if print_safe:
        # Keep every decorative feature at or above Z=0 so the body's broad,
        # closed floor sits directly on the build plate instead of two feet.
        legs_and_feet = [
            segment_cylinder(9.0, (-23, 0, 12), (-28, -2, 7)),
            segment_cylinder(9.0, (23, 0, 12), (28, -2, 7)),
            sphere(13.0, (-28, -4, 6.5)),
            sphere(13.0, (28, -4, 6.5)),
        ]

    limbs = [
        segment_cylinder(11.0, (-29, -5, 24), (-45, -9, 18)),
        segment_cylinder(11.0, (29, -5, 24), (45, -9, 18)),
        sphere(13.0, (-47, -10, 17)),
        sphere(13.0, (47, -10, 17)),
        *legs_and_feet,
    ]

    merged = trimesh.boolean.union([body_shell, collar, *internals, *limbs], engine="manifold")
    merged.remove_unreferenced_vertices()
    merged.fix_normals()
    return merged


def build_lock_core_print_orientation() -> trimesh.Trimesh:
    points = [
        (0, -PLUG_DEPTH),
        (PLUG_OD / 2, -PLUG_DEPTH),
    ]
    for depth in reversed(SNAP_DEPTHS):
        points += [
            (PLUG_OD / 2, -depth),
            (SNAP_BEAD_D / 2, -depth),
            (SNAP_BEAD_D / 2, -depth + SNAP_BEAD_H),
            (PLUG_OD / 2, -depth + SNAP_BEAD_H),
        ]
    points += [
        (PLUG_OD / 2, 0),
        (SKIRT_INNER_D / 2, 0),
        (SKIRT_INNER_D / 2, -SKIRT_H),
        (SKIRT_OUTER_D / 2, -SKIRT_H),
        (SKIRT_OUTER_D / 2, 0),
        (0, 0),
        (0, -PLUG_DEPTH),
    ]
    core = revolve(points)
    core.apply_translation([0, 0, PLUG_DEPTH])
    return core


def build_head() -> trimesh.Trimesh:
    core = build_lock_core_print_orientation()
    base_z = PLUG_DEPTH - 1.5
    head = superellipsoid((66.0, 54.0, 34.0), (0, 0, base_z + 17.0), e=0.34)

    front_y = -54.0 / 2
    eyes = []
    for x in [-13.0, 13.0]:
        ring_outer = segment_cylinder(18.5, (x, front_y - 3.0, base_z + 18.0), (x, front_y + 1.0, base_z + 18.0))
        ring_inner = segment_cylinder(12.2, (x, front_y - 3.3, base_z + 18.0), (x, front_y + 1.3, base_z + 18.0))
        eyes.append(trimesh.boolean.difference([ring_outer, ring_inner], engine="manifold"))
        eyes.append(segment_cylinder(12.8, (x, front_y - 4.0, base_z + 18.0), (x, front_y - 2.5, base_z + 18.0)))

    ears = [
        segment_cylinder(16.0, (-38, 0, base_z + 17.0), (-30, 0, base_z + 17.0)),
        segment_cylinder(16.0, (30, 0, base_z + 17.0), (38, 0, base_z + 17.0)),
    ]
    antenna = [
        cyl(8.0, 8.0, base_z + 36.5, sections=40),
        sphere(11.0, (0, 0, base_z + 41.0)),
    ]
    mouth = [box((20.0, 5.0, 2.0), (0, front_y + 1.0, base_z + 8.0))]

    merged = trimesh.boolean.union([core, head, *eyes, *ears, *antenna, *mouth], engine="manifold")
    merged.remove_unreferenced_vertices()
    merged.fix_normals()
    return merged


def edge_counts(mesh: trimesh.Trimesh) -> tuple[int, int]:
    edges = np.sort(mesh.edges, axis=1)
    unique, counts = np.unique(edges, axis=0, return_counts=True)
    return int(np.sum(counts == 1)), int(np.sum(counts > 2))


def report(name: str, mesh: trimesh.Trimesh) -> None:
    boundary, nonmanifold = edge_counts(mesh)
    bounds = mesh.bounds
    dims = bounds[1] - bounds[0]
    components = len(mesh.split(only_watertight=False))
    print(
        f"{name}: components={components}, watertight={mesh.is_watertight}, "
        f"boundary_edges={boundary}, nonmanifold_edges={nonmanifold}, "
        f"bbox={dims[0]:.2f} x {dims[1]:.2f} x {dims[2]:.2f} mm, "
        f"volume={mesh.volume / 1000:.3f} cm3"
    )


def main() -> None:
    body = build_body()
    body_print_safe = build_body(print_safe=True)
    head = build_head()

    body_path = OUT / "v10_tpu_robot_body_cup_4lock_deep.stl"
    head_path = OUT / "v10_tpu_robot_head_lid_4lock_deep.stl"
    body.export(body_path)
    head.export(head_path)

    safe_body_path = OUT / "v10_1_tpu_robot_body_FLAT_BASE_PRINT_SAFE.stl"
    safe_head_path = OUT / "v10_1_tpu_robot_head_4lock_PRINT_SAFE.stl"
    body_print_safe.export(safe_body_path)
    head.export(safe_head_path)

    preview = trimesh.util.concatenate(
        [
            moved(body.copy(), (-62, 0, 12)),
            moved(head.copy(), (62, 0, 0)),
        ]
    )
    preview.export(OUT / "v10_tpu_robot_both_parts_preview.stl")

    report(body_path.name, body)
    report(head_path.name, head)
    report(safe_body_path.name, body_print_safe)
    report(safe_head_path.name, head)


if __name__ == "__main__":
    main()
