"""Draws the Beads app icon (concept A, the bead ring) from Calm tokens.

Run from app/: python3 tool/make_icon.py, then
dart run flutter_launcher_icons. Needs Pillow.

Writes to assets/icon/:
  icon.png        1024 px, full bleed, opaque (iOS and legacy Android)
  foreground.png  1024 px, transparent, sized for the Android adaptive
                  icon's safe zone
  monochrome.png  1024 px, white on transparent (Android themed icons)
"""

import math
from pathlib import Path

from PIL import Image, ImageDraw

BG = (0x0F, 0x13, 0x12, 255)  # dark bg token
BEAD = (0x2A, 0x31, 0x30, 255)  # dark divider token
ACCENT = (0x8F, 0xBF, 0xAE, 255)  # dark accent token
WHITE = (255, 255, 255, 255)

SIZE = 1024
SS = 4  # supersampling for smooth edges
OUT = Path(__file__).resolve().parent.parent / "assets" / "icon"

# Geometry as fractions of the icon's width (matches the approved SVG,
# a 100-unit square: ring radius 30, beads 4.2, the top bead 7.5).
RING, BEAD_R, TOP_R, COUNT = 0.30, 0.042, 0.075, 12

# Android adaptive icons are 108 dp with 72 dp visible; keep the artwork
# at the same share of what is visible as on iOS.
ADAPTIVE = 72 / 108


def ring(scale, bead, top, bg=None):
    s = SIZE * SS
    img = Image.new("RGBA", (s, s), bg or (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = s / 2

    def dot(angle, r, fill):
        x = c + RING * scale * s * math.sin(angle)
        y = c - RING * scale * s * math.cos(angle)
        rr = r * scale * s
        d.ellipse((x - rr, y - rr, x + rr, y + rr), fill=fill)

    for i in range(1, COUNT):
        dot(2 * math.pi * i / COUNT, BEAD_R, bead)
    dot(0, TOP_R, top)
    return img.resize((SIZE, SIZE), Image.LANCZOS)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    ring(1, BEAD, ACCENT, BG).convert("RGB").save(OUT / "icon.png")
    ring(ADAPTIVE, BEAD, ACCENT).save(OUT / "foreground.png")
    # Themed icons tint one colour, so the beads stay solid and the
    # larger top bead alone marks the place.
    ring(ADAPTIVE, WHITE, WHITE).save(OUT / "monochrome.png")


if __name__ == "__main__":
    main()
