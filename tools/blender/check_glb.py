
"""Inspect a glTF/GLB file in headless Blender.

Usage:
  blender -b --python tools/blender/check_glb.py -- input.glb [inspection.blend]
"""

import os
import sys

import bmesh
import bpy
import mathutils


def script_args():
    argv = sys.argv
    return argv[argv.index("--") + 1:] if "--" in argv else []


def main():
    args = script_args()
    if len(args) not in (1, 2):
        raise SystemExit("usage: check_glb.py -- input.glb [inspection.blend]")

    src = os.path.abspath(args[0])
    if not os.path.isfile(src):
        raise SystemExit(f"input not found: {src}")

    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)

    print("=== OBJECTS ===")
    for obj in bpy.data.objects:
        print(
            f"{obj.type}: {obj.name} "
            f"loc={tuple(round(v, 3) for v in obj.location)} "
            f"scale={tuple(round(v, 3) for v in obj.scale)}"
        )
        if obj.type != "MESH":
            continue

        mesh = obj.data
        print(
            f"  verts={len(mesh.vertices)} edges={len(mesh.edges)} "
            f"faces={len(mesh.polygons)} materials={len(mesh.materials)}"
        )
        print(f"  dimensions={tuple(round(v, 3) for v in obj.dimensions)}")

        corners = [obj.matrix_world @ mathutils.Vector(c) for c in obj.bound_box]
        xs = [v.x for v in corners]
        ys = [v.y for v in corners]
        zs = [v.z for v in corners]
        print(
            f"  bbox X {min(xs):.3f}..{max(xs):.3f}  "
            f"Y {min(ys):.3f}..{max(ys):.3f}  "
            f"Z {min(zs):.3f}..{max(zs):.3f}"
        )
        print(
            f"  has_uv={bool(mesh.uv_layers)} "
            f"uv_layers={[layer.name for layer in mesh.uv_layers]}"
        )
        print(f"  vertex_colors={[c.name for c in mesh.color_attributes]}")

        bm = bmesh.new()
        bm.from_mesh(mesh)
        print(
            f"  bmesh verts={len(bm.verts)} faces={len(bm.faces)} "
            f"loose_verts={sum(1 for v in bm.verts if not v.link_faces)} "
            f"nonmanifold_edges={sum(1 for e in bm.edges if not e.is_manifold)}"
        )
        bm.free()

        for material in mesh.materials:
            if material is None:
                continue
            print(f"  material: {material.name} use_nodes={material.use_nodes}")
            if material.use_nodes:
                for node in material.node_tree.nodes:
                    print(f"    node {node.type}: {node.name}")
                    if node.type == "TEX_IMAGE" and node.image:
                        print(
                            f"      image {node.image.name} "
                            f"{node.image.size[0]}x{node.image.size[1]}"
                        )

    print("=== IMAGES ===")
    for image in bpy.data.images:
        print(f"{image.name} {image.size[0]}x{image.size[1]} has_data={image.has_data}")

    print("=== MATERIALS ===")
    for material in bpy.data.materials:
        print(material.name)

    if len(args) == 2:
        out = os.path.abspath(args[1])
        os.makedirs(os.path.dirname(out) or ".", exist_ok=True)
        bpy.ops.wm.save_as_mainfile(filepath=out)
        print(f"saved blend: {out}")


if __name__ == "__main__":
    main()
