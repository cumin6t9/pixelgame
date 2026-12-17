#!/usr/bin/env python3
"""Image -> pixel sprite converter, starting point only, not final art.
Pipeline:
 1. crop a sprite from a sheet / model sheet
 2. remove background by colour distance (dark sheet bg, or light sheet bg)
 3. resize to target height on a fixed canvas (96x96 default, also 128)
 4. quantize to locked palette (7 base + shades, up to 24)
 5. save transparent PNG + enlarged preview
Limitations, stated in code: AI / sheet art has anti-aliasing, inconsistent
proportions, merged hair/tail, extra details that will not survive the
downscale cleanly. Hand cleanup is still required.
Usage:
  python3 image_to_pixel.py --input <png> --crop x0,y0,x1,y1 --out idle_converted
"""
import argparse, pathlib
from PIL import Image
import math

PALETTE = [
    (107,134,247), # blue main
    (147,167,253), # light blue
    (74,91,192),   # dark blue shadow
    (249,243,253), # white
    (235,199,235), # pale pink
    (215,94,168),  # bikini pink
    (118,65,175),  # purple
    (96,57,163),   # dark purple
    (43,43,74),    # outline
    (30,28,52),    # sheet bg dark (will be transparent, not in palette)
]

def closest(c):
    best=None; bd=1e9
    for p in PALETTE[:9]:
        d=sum((a-b)**2 for a,b in zip(c,p))
        if d<bd: bd=d; best=p
    return best

def remove_bg(im, bg=(30,28,52), thresh=45):
    im=im.convert("RGBA")
    px=im.load()
    w,h=im.size
    for y in range(h):
        for x in range(w):
            r,g,b,a=px[x,y]
            dist=math.sqrt((r-bg[0])**2+(g-bg[1])**2+(b-bg[2])**2)
            if dist < thresh:
                px[x,y]=(0,0,0,0)
    return im

def convert(input_path, crop, canvas=96, target_h=None, bg=(30,28,52)):
    if target_h is None:
        target_h = int(canvas * 0.875)
    src=Image.open(input_path).convert("RGB")
    x0,y0,x1,y1=crop
    cropped=src.crop((x0,y0,x1,y1))
    # remove bg on cropped, at full res first for cleaner edges
    cropped_rgba=remove_bg(cropped, bg=bg, thresh=50)
    # trim transparent borders
    bbox=cropped_rgba.getbbox()
    if bbox:
        cropped_rgba=cropped_rgba.crop(bbox)
    # resize to target height, keep aspect, LANCZOS then quantize
    w,h=cropped_rgba.size
    scale=target_h/h
    nw=max(1,int(w*scale)); nh=target_h
    small=cropped_rgba.resize((nw,nh), Image.LANCZOS)
    # quantize colours to palette: per-pixel nearest
    px=small.load()
    for y in range(nh):
        for x in range(nw):
            r,g,b,a=px[x,y]
            if a<20:
                px[x,y]=(0,0,0,0)
            else:
                cr,cg,cb=closest((r,g,b))
                px[x,y]=(cr,cg,cb,255)
    # paste centred on canvas
    out=Image.new("RGBA",(canvas,canvas),(0,0,0,0))
    ox=(canvas-nw)//2; oy=canvas-nh-2  # feet near bottom
    out.paste(small,(ox,oy),small)
    return out, cropped_rgba

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--input", required=True)
    ap.add_argument("--crop", required=True, help="x0,y0,x1,y1")
    ap.add_argument("--canvas", type=int, default=96)
    ap.add_argument("--out", required=True)
    ap.add_argument("--bg", default="30,28,52")
    a=ap.parse_args()
    crop=tuple(map(int,a.crop.split(",")))
    bg=tuple(map(int,a.bg.split(",")))
    out,_=convert(a.input, crop, canvas=a.canvas, bg=bg)
    out_path=pathlib.Path(a.out)
    out.save(out_path)
    big=out.resize((out.width*4,out.height*4), Image.NEAREST)
    bgim=Image.new("RGBA",(big.width,big.height),(30,28,52,255))
    bgim.paste(big,(0,0),big)
    bgim.save(out_path.with_name(out_path.stem+"_preview.png"))
    print(f"wrote {out_path} {out.size}")

if __name__=="__main__":
    main()
