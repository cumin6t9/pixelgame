
# Pixel Tools

These are starting-point tools, not final-art generators. Generated PNGs are ignored by Git; approved sprites belong in a dedicated asset directory with provenance recorded.

Requires Python 3 and Pillow.

## Image to pixel converter

```sh
python3 tools/pixel/image_to_pixel.py   --input input.png   --crop x0,y0,x1,y1   --canvas 128   --out output.png
```

The converter removes a uniform background by colour distance, trims, scales to the target height, quantizes to the locked palette, centres the result on a transparent canvas, and writes a preview beside the output. Hand cleanup is still required.

## Idle blockouts

```sh
python3 tools/pixel/make_idle.py
python3 tools/pixel/make_idle_down_v2.py
```

These generate the unapproved 96x96 Idle v0.1 blockout and Idle Down v0.2 attempt beside the scripts. `idle.json` contains the v0.1 frame metadata.
