#!/usr/bin/env python3
"""Idle Down v0.2 — single frame, detailed attempt.
Goal: get closer to reference sheet detail at 96x96.
Method: code-drawn pixels, no AI, PIL aliased shapes only.
Improvements over v0.1: larger head/face, hair in 5 clumps with
highlight/shadow, 6x5 eyes, separated legs, fluffy tail with jagged tip.
"""
from PIL import Image, ImageDraw
import pathlib
OUT = pathlib.Path(__file__).parent
BLUE=(107,134,247,255); LBLUE=(147,167,253,255); DBLUE=(74,91,192,255)
WHITE=(249,243,253,255); PALE=(235,199,235,255); PINK=(215,94,168,255)
PURPLE=(118,65,175,255); DPURPLE=(96,57,163,255); DARK=(43,43,74,255)
SKIN_SH=(220,210,240,255)

def main():
    im=Image.new("RGBA",(96,96),(0,0,0,0))
    d=ImageDraw.Draw(im)
    # --- tail behind, viewer left, fluffy stepped ---
    # blue base
    d.polygon([(18,62),(14,70),(16,82),(22,88),(28,84),(30,70),(26,60)], fill=BLUE, outline=DARK)
    d.polygon([(16,82),(22,88),(28,84),(26,78),(20,76)], fill=WHITE)
    d.polygon([(20,66),(24,64),(24,72),(20,74)], fill=LBLUE)
    # --- back hair ---
    d.polygon([(28,14),(68,14),(72,34),(70,52),(66,56),(30,56),(26,52),(24,34)], fill=BLUE)
    # hair shadow right
    d.polygon([(62,16),(68,16),(70,40),(66,52),(60,52),(62,30)], fill=DBLUE)
    # hair highlight left
    d.polygon([(30,16),(36,16),(34,38),(30,48),(28,36)], fill=LBLUE)
    # --- legs ---
    # left thigh
    d.polygon([(34,58),(46,58),(46,80),(34,80)], fill=BLUE)
    d.polygon([(42,58),(46,58),(46,80),(42,80)], fill=DBLUE)
    # right thigh
    d.polygon([(50,58),(62,58),(62,80),(50,80)], fill=BLUE)
    # socks
    d.polygon([(34,78),(46,78),(46,88),(34,88)], fill=WHITE)
    d.polygon([(50,78),(62,78),(62,88),(50,88)], fill=WHITE)
    d.polygon([(34,84),(46,84),(46,88),(34,88)], fill=SKIN_SH)
    d.polygon([(50,84),(62,84),(62,88),(50,88)], fill=SKIN_SH)
    # paws, 3 toes hint
    d.ellipse([32,86,47,93], fill=WHITE, outline=DARK)
    d.ellipse([49,86,64,93], fill=WHITE, outline=DARK)
    d.line([(37,90),(37,93)], fill=DARK, width=1)
    d.line([(42,90),(42,93)], fill=DARK, width=1)
    d.line([(54,90),(54,93)], fill=DARK, width=1)
    d.line([(59,90),(59,93)], fill=DARK, width=1)
    # gap between legs
    d.rectangle([46,60,50,80], fill=(30,28,52,255))
    # --- torso ---
    d.polygon([(34,36),(62,36),(62,60),(34,60)], fill=BLUE)
    d.polygon([(42,36),(54,36),(54,60),(42,60)], fill=WHITE)
    # waist shadow
    d.polygon([(58,36),(62,36),(62,60),(58,60)], fill=DBLUE)
    # bikini bottom + ties
    d.polygon([(34,54),(62,54),(60,62),(36,62)], fill=PINK)
    d.polygon([(32,56),(36,56),(34,60),(32,60)], fill=PINK)
    d.polygon([(60,56),(64,56),(64,60),(62,60)], fill=PINK)
    # bikini top
    d.polygon([(35,38),(47,38),(47,47),(35,47)], fill=PINK)
    d.polygon([(49,38),(61,38),(61,47),(49,47)], fill=PINK)
    d.polygon([(47,38),(49,38),(49,47),(47,47)], fill=WHITE)
    d.polygon([(38,40),(44,40),(44,44),(38,44)], fill=LBLUE)
    # --- arms ---
    d.polygon([(26,38),(33,38),(33,60),(26,60)], fill=BLUE)
    d.polygon([(63,38),(70,38),(70,60),(63,60)], fill=BLUE)
    d.ellipse([25,58,34,65], fill=WHITE, outline=DARK)
    d.ellipse([62,58,71,65], fill=WHITE, outline=DARK)
    # --- head ---
    d.ellipse([32,14,64,36], fill=BLUE)
    # face white
    d.ellipse([36,22,60,36], fill=WHITE)
    # fringe: 4 clumps
    d.polygon([(32,14),(40,14),(38,24),(34,22)], fill=BLUE)
    d.polygon([(40,14),(48,14),(46,26),(42,22)], fill=BLUE)
    d.polygon([(48,14),(56,14),(54,22),(50,26)], fill=BLUE)
    d.polygon([(56,14),(64,14),(62,22),(58,24)], fill=BLUE)
    # side hair locks
    d.polygon([(28,20),(33,20),(31,44),(26,46),(24,30)], fill=BLUE)
    d.polygon([(63,20),(68,20),(72,30),(70,46),(65,44)], fill=BLUE)
    d.polygon([(28,20),(31,20),(30,34),(27,34)], fill=LBLUE)
    # ears
    d.polygon([(31,16),(35,4),(43,14)], fill=BLUE, outline=DARK)
    d.polygon([(53,14),(61,4),(65,16)], fill=BLUE, outline=DARK)
    d.polygon([(34,13),(36,7),(40,12)], fill=PALE)
    d.polygon([(56,12),(60,7),(62,13)], fill=PALE)
    # eyes 6x5
    d.rectangle([39,25,45,30], fill=PURPLE, outline=DARK)
    d.rectangle([51,25,57,30], fill=PURPLE, outline=DARK)
    d.rectangle([40,26,42,28], fill=WHITE)
    d.rectangle([52,26,54,28], fill=WHITE)
    # lashes
    d.line([(39,25),(45,25)], fill=DARK, width=2)
    d.line([(51,25),(57,25)], fill=DARK, width=2)
    # nose + mouth
    d.rectangle([47,31,49,33], fill=DARK)
    d.line([(46,34),(50,34)], fill=DARK, width=1)
    im.save(OUT/"idle_down_v2.png")
    big=im.resize((384,384), Image.NEAREST)
    # dark bg for preview like reference
    bg=Image.new("RGBA",(384,384),(30,28,52,255))
    bg.paste(big,(0,0),big)
    bg.save(OUT/"idle_down_v2_preview.png")
    print("wrote v2")

if __name__=="__main__":
    main()
