
# Blender Tools

Headless Blender helpers for inspecting and rendering character models. Inputs are explicit paths; no reference assets are included in this repository.

## Inspect a GLB

```sh
blender -b --python tools/blender/check_glb.py -- input.glb
blender -b --python tools/blender/check_glb.py -- input.glb output/inspection.blend
```

Reports objects, mesh counts, bounds, UV layers, vertex colours, loose/non-manifold geometry, materials, and images. The optional second argument saves an inspection `.blend`.

## Render views

```sh
blender -b --python tools/blender/render_glb.py -- input.glb output/workbench
blender -b --python tools/blender/render_glb_cycles.py -- input.glb output/cycles
```

Both render scripts also accept a `.blend` input. Workbench renders front/side/back; Cycles renders front/side on CPU. Optional resolution and Cycles sample-count arguments are documented in each script header.
