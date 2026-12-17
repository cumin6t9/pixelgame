
"""Render front/side Cycles views of a .blend, .glb, or .gltf file.

Usage:
  blender -b --python tools/blender/render_glb_cycles.py -- input.glb output-dir [resolution] [samples]
"""

import os
import sys

import bpy
from mathutils import Vector


def script_args():
    argv = sys.argv
    return argv[argv.index("--") + 1:] if "--" in argv else []


def load_input(path):
    ext = os.path.splitext(path)[1].lower()
    if ext == ".blend":
        bpy.ops.wm.open_mainfile(filepath=path)
    elif ext in (".glb", ".gltf"):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=path)
    else:
        raise SystemExit("input must be a .blend, .glb, or .gltf file")


def mesh_bounds():
    corners = []
    for obj in bpy.context.scene.objects:
        if obj.type == "MESH":
            corners.extend(obj.matrix_world @ Vector(c) for c in obj.bound_box)
    if not corners:
        raise SystemExit("no mesh objects found")
    mins = Vector((min(v.x for v in corners), min(v.y for v in corners), min(v.z for v in corners)))
    maxs = Vector((max(v.x for v in corners), max(v.y for v in corners), max(v.z for v in corners)))
    return mins, maxs


def remove_cameras_and_lights():
    for obj in list(bpy.context.scene.objects):
        if obj.type in ("CAMERA", "LIGHT"):
            bpy.data.objects.remove(obj, do_unlink=True)


def main():
    args = script_args()
    if len(args) not in (2, 3, 4):
        raise SystemExit(
            "usage: render_glb_cycles.py -- input output-dir [resolution] [samples]"
        )

    src = os.path.abspath(args[0])
    outdir = os.path.abspath(args[1])
    resolution = int(args[2]) if len(args) >= 3 else 512
    samples = int(args[3]) if len(args) == 4 else 16
    if not os.path.isfile(src):
        raise SystemExit(f"input not found: {src}")
    os.makedirs(outdir, exist_ok=True)

    load_input(src)
    remove_cameras_and_lights()

    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.samples = samples
    scene.cycles.device = "CPU"
    scene.render.resolution_x = resolution
    scene.render.resolution_y = resolution
    scene.render.film_transparent = False
    if scene.world is None:
        scene.world = bpy.data.worlds.new("inspection-world")
    scene.world.color = (0.12, 0.12, 0.16)

    sun_data = bpy.data.lights.new("inspection-sun", "SUN")
    sun_data.energy = 3
    sun = bpy.data.objects.new("inspection-sun", sun_data)
    sun.rotation_euler = (0.8, 0.2, 0.5)
    scene.collection.objects.link(sun)

    mins, maxs = mesh_bounds()
    center = (mins + maxs) / 2
    size = maxs - mins
    ortho_scale = max(size.x, size.y, size.z) * 1.15
    distance = max(size.x, size.y, size.z) * 3 + 1

    cam_data = bpy.data.cameras.new("inspection-camera")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = ortho_scale
    cam = bpy.data.objects.new("inspection-camera", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam

    views = {
        "front": center + Vector((0, -distance, 0)),
        "side": center + Vector((distance, 0, 0)),
    }
    for name, eye in views.items():
        cam.location = eye
        cam.rotation_euler = (center - eye).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = os.path.join(outdir, f"cycles-{name}.png")
        bpy.ops.render.render(write_still=True)
        print(f"rendered cycles {name}: {scene.render.filepath}")


if __name__ == "__main__":
    main()
