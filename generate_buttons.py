#!/usr/bin/env python3
"""
generate_buttons.py
Creates btn_prev.png, btn_play.png, btn_pause.png, btn_next.png
Renders at 4x then downscales for smooth anti-aliasing.
Run: python generate_buttons.py
"""
from PIL import Image, ImageDraw
import os

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
SCALE  = 4
W, H   = 24, 20          # final pixel size of each icon
SW, SH = W * SCALE, H * SCALE
C      = (255, 255, 255, 255)   # solid white


def make(draw_fn):
    img  = Image.new("RGBA", (SW, SH), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw_fn(draw)
    return img.resize((W, H), Image.LANCZOS)


# |<  previous: thin bar on left + left-pointing triangle
def draw_prev(d):
    d.rectangle([4, 8, 16, 72], fill=C)            # bar
    d.polygon([(88,8),(32,40),(88,72)], fill=C)    # left triangle


# >   play: right-pointing triangle
def draw_play(d):
    d.polygon([(12,8),(84,40),(12,72)], fill=C)


# ||  pause: two vertical bars
def draw_pause(d):
    d.rectangle([20,8,40,72], fill=C)
    d.rectangle([56,8,76,72], fill=C)


# >|  next: right-pointing triangle + thin bar on right
def draw_next(d):
    d.polygon([(8,8),(64,40),(8,72)], fill=C)      # right triangle
    d.rectangle([72,8,84,72], fill=C)              # bar


for fname, fn in [
    ("btn_prev.png",  draw_prev),
    ("btn_play.png",  draw_play),
    ("btn_pause.png", draw_pause),
    ("btn_next.png",  draw_next),
]:
    path = os.path.join(SCRIPT_DIR, fname)
    make(fn).save(path)
    print(f"Generated: {path}")

print("Done.")
