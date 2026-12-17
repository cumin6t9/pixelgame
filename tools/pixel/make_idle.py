#!/usr/bin/env python3
"""Real pixel art, code-drawn on a fixed 96x96 grid.
Route B: hand-drawn keys from the model sheet, no AI output.
Palette locked from Stage 1 spec. No anti-aliasing: PIL draws aliased shapes
directly at 96x96, then we save RGBA PNG with transparency.
Idle: 4 frames x 4 directions (Down, Up, Left, Right).
Frame motion: bob 0/-1/0/+1, tail sway, blink on frame 2.
"""
from PIL import Image, ImageDraw
import pathlib

W = H = 96
OUT = pathlib.Path(__file__).parent

BLUE = (107,134,247,255)
LBLUE = (147,167,253,255)
DBLUE = (74,91,192,255)
WHITE = (249,243,253,255)
PALE = (235,199,235,255)
PINK = (215,94,168,255)
PURPLE = (118,65,175,255)
DPURPLE = (96,57,163,255)
DARK = (43,43,74,255)
TRANS = (0,0,0,0)

def new_frame():
    im = Image.new("RGBA", (W,H), TRANS)
    return im, ImageDraw.Draw(im)

def poly(d, pts, fill, outline=None):
    d.polygon(pts, fill=fill, outline=outline)
def rect(d, x0,y0,x1,y1, fill, outline=None):
    d.rectangle([x0,y0,x1,y1], fill=fill, outline=outline)
def ell(d, x0,y0,x1,y1, fill, outline=None):
    d.ellipse([x0,y0,x1,y1], fill=fill, outline=outline)

def draw_down(d, f):
    bob = [0,-1,0,1][f]
    sway = [0,1,2,1][f]  # tail sway right
    blink = (f==2)
    # tail behind, viewer left
    poly(d, [(16+sway,78+bob),(12+sway,64+bob),(18+sway,52+bob),(28+sway,54+bob),(32+sway,68+bob),(26+sway,84+bob)], BLUE)
    poly(d, [(16+sway,78+bob),(26+sway,84+bob),(22+sway,90+bob),(14+sway,86+bob)], WHITE)
    # back hair mass
    poly(d, [(26,18+bob),(70,18+bob),(74,52+bob),(68,58+bob),(28,58+bob),(22,52+bob)], BLUE)
    # legs: thighs blue, socks white
    # left leg
    rect(d, 34,58+bob,45,82+bob, BLUE)
    rect(d, 34,78+bob,45,90+bob, WHITE)
    # right leg
    rect(d, 51,58+bob,62,82+bob, BLUE)
    rect(d, 51,78+bob,62,90+bob, WHITE)
    # paws
    ell(d, 32,88+bob,47,94+bob, WHITE, DARK)
    ell(d, 49,88+bob,64,94+bob, WHITE, DARK)
    # torso: blue sides, white belly
    rect(d, 34,36+bob,62,60+bob, BLUE)
    rect(d, 42,36+bob,54,60+bob, WHITE)
    # bikini bottom
    poly(d, [(34,56+bob),(62,56+bob),(60,62+bob),(36,62+bob)], PINK)
    # bikini top
    poly(d, [(34,38+bob),(48,38+bob),(48,46+bob),(34,46+bob)], PINK)
    poly(d, [(48,38+bob),(62,38+bob),(62,46+bob),(48,46+bob)], PINK)
    rect(d, 46,38+bob,50,46+bob, WHITE)
    # arms
    rect(d, 26,38+bob,33,60+bob, BLUE)
    rect(d, 63,38+bob,70,60+bob, BLUE)
    ell(d, 26,58+bob,34,64+bob, WHITE)
    ell(d, 62,58+bob,70,64+bob, WHITE)
    # head
    ell(d, 32,16+bob,64,36+bob, BLUE)
    # face white muzzle / cheeks
    ell(d, 36,24+bob,60,36+bob, WHITE)
    # front hair fringe
    poly(d, [(30,16+bob),(66,16+bob),(64,26+bob),(58,22+bob),(54,28+bob),(48,22+bob),(42,28+bob),(38,22+bob),(32,26+bob)], BLUE)
    # ears
    poly(d, [(30,18+bob),(34,4+bob),(42,16+bob)], BLUE, DARK)
    poly(d, [(54,16+bob),(62,4+bob),(66,18+bob)], BLUE, DARK)
    poly(d, [(33,15+bob),(35,8+bob),(39,14+bob)], PALE)
    poly(d, [(57,14+bob),(61,8+bob),(63,15+bob)], PALE)
    # eyes
    if blink:
        d.line([(38,28+bob),(44,28+bob)], fill=DPURPLE, width=2)
        d.line([(52,28+bob),(58,28+bob)], fill=DPURPLE, width=2)
    else:
        ell(d, 38,26+bob,45,31+bob, PURPLE)
        ell(d, 51,26+bob,58,31+bob, PURPLE)
        rect(d, 40,27+bob,42,29+bob, WHITE)
        rect(d, 53,27+bob,55,29+bob, WHITE)
    # nose
    rect(d, 47,31+bob,49,33+bob, DARK)
    # hair side locks
    poly(d, [(26,22+bob),(32,22+bob),(30,44+bob),(24,44+bob)], BLUE)
    poly(d, [(64,22+bob),(70,22+bob),(72,44+bob),(66,44+bob)], BLUE)

def draw_up(d, f):
    bob = [0,-1,0,1][f]
    sway = [0,1,2,1][f]
    # tail centre, large
    poly(d, [(38+sway,54+bob),(58+sway,54+bob),(66+sway,76+bob),(58+sway,90+bob),(48+sway,92+bob),(38+sway,90+bob),(30+sway,76+bob)], BLUE)
    poly(d, [(36+sway,72+bob),(60+sway,72+bob),(58+sway,90+bob),(48+sway,92+bob),(38+sway,90+bob)], WHITE)
    # back hair covers head/back
    poly(d, [(26,14+bob),(70,14+bob),(74,50+bob),(68,56+bob),(28,56+bob),(22,50+bob)], BLUE)
    poly(d, [(30,30+bob),(66,30+bob),(70,48+bob),(26,48+bob)], DBLUE)
    # legs back
    rect(d, 34,58+bob,45,82+bob, BLUE)
    rect(d, 51,58+bob,62,82+bob, BLUE)
    rect(d, 34,78+bob,45,90+bob, WHITE)
    rect(d, 51,78+bob,62,90+bob, WHITE)
    ell(d, 32,88+bob,47,94+bob, WHITE, DARK)
    ell(d, 49,88+bob,64,94+bob, WHITE, DARK)
    # torso back blue
    rect(d, 34,36+bob,62,60+bob, BLUE)
    # bikini back ties
    rect(d, 34,40+bob,62,42+bob, PINK)
    poly(d, [(46,42+bob),(50,42+bob),(52,48+bob),(44,48+bob)], PINK)
    rect(d, 34,56+bob,62,62+bob, PINK)
    # arms back
    rect(d, 26,38+bob,33,60+bob, BLUE)
    rect(d, 63,38+bob,70,60+bob, BLUE)
    # head back: hair only, ears
    ell(d, 32,14+bob,64,34+bob, BLUE)
    poly(d, [(30,16+bob),(34,2+bob),(42,14+bob)], BLUE, DARK)
    poly(d, [(54,14+bob),(62,2+bob),(66,16+bob)], BLUE, DARK)
    # hair clumps
    poly(d, [(28,20+bob),(36,20+bob),(34,38+bob),(26,38+bob)], LBLUE)
    poly(d, [(60,20+bob),(68,20+bob),(70,38+bob),(62,38+bob)], LBLUE)

def draw_side(d, f, flip=False):
    # side view facing left by default; flip=True faces right
    bob = [0,-1,0,1][f]
    sway = [0,1,2,1][f]
    # we draw facing left, then flip horizontally if needed
    # tail behind to the right
    poly(d, [(58,56+bob),(72,52+bob),(80,62+bob),(78,80+bob),(66,88+bob),(58,78+bob)], BLUE)
    poly(d, [(66,74+bob),(78,80+bob),(72,88+bob),(62,86+bob)], WHITE)
    # back hair
    poly(d, [(34,16+bob),(62,16+bob),(66,54+bob),(58,58+bob),(36,58+bob),(30,50+bob)], BLUE)
    # far leg (darker)
    rect(d, 46,60+bob,56,82+bob, DBLUE)
    rect(d, 46,78+bob,56,90+bob, WHITE)
    # near leg
    rect(d, 36,58+bob,48,82+bob, BLUE)
    rect(d, 36,78+bob,48,90+bob, WHITE)
    ell(d, 34,88+bob,50,94+bob, WHITE, DARK)
    ell(d, 44,88+bob,58,94+bob, WHITE, DARK)
    # torso profile
    poly(d, [(36,36+bob),(60,36+bob),(62,60+bob),(36,60+bob)], BLUE)
    rect(d, 38,36+bob,46,60+bob, WHITE)
    # bikini
    poly(d, [(36,38+bob),(52,38+bob),(52,46+bob),(36,46+bob)], PINK)
    poly(d, [(36,56+bob),(60,56+bob),(60,62+bob),(36,62+bob)], PINK)
    # arm
    rect(d, 40,38+bob,47,60+bob, BLUE)
    ell(d, 40,58+bob,48,64+bob, WHITE)
    # head profile facing left
    ell(d, 30,16+bob,58,36+bob, BLUE)
    # muzzle pointing left
    poly(d, [(30,26+bob),(38,26+bob),(38,34+bob),(30,32+bob)], WHITE)
    rect(d, 29,28+bob,31,30+bob, DARK)
    # hair fringe
    poly(d, [(32,16+bob),(60,16+bob),(58,26+bob),(52,22+bob),(46,28+bob),(40,22+bob),(34,26+bob)], BLUE)
    # ear (near)
    poly(d, [(38,16+bob),(42,2+bob),(50,14+bob)], BLUE, DARK)
    poly(d, [(41,13+bob),(43,7+bob),(47,12+bob)], PALE)
    # far ear small
    poly(d, [(50,14+bob),(54,4+bob),(60,14+bob)], DBLUE)
    # eye
    if f==2:
        d.line([(38,28+bob),(44,28+bob)], fill=DPURPLE, width=2)
    else:
        ell(d, 38,26+bob,44,31+bob, PURPLE)
        rect(d, 40,27+bob,42,29+bob, WHITE)
    if flip:
        # flip handled by caller via Image.FLIP_LEFT_RIGHT
        pass

DRAW = {"Down": draw_down, "Up": draw_up, "Left": lambda d,f: draw_side(d,f,False)}
DIRS = ["Down","Up","Left","Right"]

def make_frame(direction, f):
    im, d = new_frame()
    if direction == "Right":
        # draw Left then flip
        draw_side(d, f, True)
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    elif direction == "Left":
        draw_side(d, f, False)
    elif direction == "Down":
        draw_down(d, f)
    elif direction == "Up":
        draw_up(d, f)
    return im

def main():
    frames = {}
    for di, direction in enumerate(DIRS):
        for f in range(4):
            frames[(direction,f)] = make_frame(direction, f)
            frames[(direction,f)].save(OUT / f"idle_{direction.lower()}_{f}.png")
    # sheet 4 cols (frames) x 4 rows (dirs)
    sheet = Image.new("RGBA", (96*4, 96*4), (30,28,52,255))
    sd = ImageDraw.Draw(sheet)
    for di, direction in enumerate(DIRS):
        for f in range(4):
            sheet.paste(frames[(direction,f)], (f*96, di*96), frames[(direction,f)])
    sheet.save(OUT / "idle_sheet_96.png")
    # enlarged preview 4x nearest
    big = sheet.resize((96*4*4, 96*4*4), Image.NEAREST)
    big.save(OUT / "idle_sheet_preview_4x.png")
    # single-frame preview down f0 enlarged
    big1 = frames[("Down",0)].resize((384,384), Image.NEAREST)
    big1.save(OUT / "idle_down_0_preview.png")
    print("wrote", OUT / "idle_sheet_96.png")

if __name__ == "__main__":
    main()
