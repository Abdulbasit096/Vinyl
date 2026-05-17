#!/usr/bin/env python3
"""
generate_vinyl.py
Generates vinyl.png (250x250) and circle_mask.png (90x90) for the Rainmeter skin.
Run once: python generate_vinyl.py
Requires: pip install Pillow
"""

from PIL import Image, ImageDraw
import os

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
VINYL_SIZE = 250
HOLE_DIAMETER = 90


def generate_vinyl(size=VINYL_SIZE, hole_diameter=HOLE_DIAMETER):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    cx = size // 2
    cy = size // 2
    outer_r = size // 2 - 1
    hole_r = hole_diameter // 2

    # Solid black disc
    draw.ellipse(
        [cx - outer_r, cy - outer_r, cx + outer_r, cy + outer_r],
        fill=(10, 10, 10, 255)
    )

    # Outer edge highlight (very subtle dark grey ring)
    draw.ellipse(
        [cx - outer_r, cy - outer_r, cx + outer_r, cy + outer_r],
        outline=(35, 35, 35, 255),
        width=2
    )

    # Concentric groove rings — alternate subtle lighter/darker bands
    groove_start = hole_r + 18
    groove_end = outer_r - 6
    step = 3

    for r in range(groove_start, groove_end, step):
        if (r // step) % 2 == 0:
            color = (28, 28, 28, 255)
        else:
            color = (7, 7, 7, 255)
        draw.ellipse(
            [cx - r, cy - r, cx + r, cy + r],
            outline=color,
            width=1
        )

    # Label area — slightly lighter inner zone around the hole
    label_r = hole_r + 17
    draw.ellipse(
        [cx - label_r, cy - label_r, cx + label_r, cy + label_r],
        fill=(18, 18, 18, 255)
    )

    # Inner groove rings (over the label area)
    for r in range(hole_r + 4, label_r, step):
        if (r // step) % 2 == 0:
            color = (32, 32, 32, 255)
        else:
            color = (12, 12, 12, 255)
        draw.ellipse(
            [cx - r, cy - r, cx + r, cy + r],
            outline=color,
            width=1
        )

    # Transparent center hole (album art shows through here)
    draw.ellipse(
        [cx - hole_r, cy - hole_r, cx + hole_r, cy + hole_r],
        fill=(0, 0, 0, 0)
    )

    # Spindle dot at center (tiny detail)
    spindle_r = 3
    draw.ellipse(
        [cx - spindle_r, cy - spindle_r, cx + spindle_r, cy + spindle_r],
        fill=(38, 38, 38, 255)
    )

    return img


def generate_circle_mask(size=HOLE_DIAMETER):
    """White circle on transparent — can be used as an overlay to soften album art corners."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    r = size // 2 - 1
    cx = cy = size // 2
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(255, 255, 255, 255))
    return img


if __name__ == "__main__":
    vinyl_path = os.path.join(SCRIPT_DIR, "vinyl.png")
    vinyl = generate_vinyl()
    vinyl.save(vinyl_path)
    print(f"Generated: {vinyl_path}")

    mask_path = os.path.join(SCRIPT_DIR, "circle_mask.png")
    mask = generate_circle_mask()
    mask.save(mask_path)
    print(f"Generated: {mask_path}")

    print("\nDone. Both files are in the skin folder.")
    print("If Pillow is not installed: pip install Pillow")
