"""Store graphics from real app screenshots.

Each capture is framed as a phone (or tablet) under a caption on the Calm
dark background, at every size the App Store and Google Play ask for.
Also: the App Store header and search-results art (the logo and three
phones, no text), a preview of the App Store search result, and Play's
feature graphic and 512 px icon. Needs Pillow and macOS (it uses the
system SF Pro font).

    python3 app/tool/store/render.py [--raw DIR] [--out DIR]

Captures are portrait Android screenshots named as in SHOTS, taken with
`adb exec-out screencap -p > internal/store/raw/<name>.png` while the
emulator is in demo mode (see app/tool/store/README.md). They are used
whole, status bar included. Tablet captures (portrait, 1600x2560) go in
raw/tablet/ with the same names; tablet sets are skipped without them.
"""

import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

REPO = Path(__file__).resolve().parents[3]
APP = REPO / "app"

BG = (0x0F, 0x13, 0x12)
ACCENT = (0x8F, 0xBF, 0xAE)
ACCENT_SOFT = (0x1F, 0x35, 0x30)
TEXT = (0xEC, 0xEF, 0xED)
TEXT_2 = (0xA9, 0xB2, 0xAF)
FRAME = (0x2A, 0x31, 0x30)
FONT = "/System/Library/Fonts/SFNS.ttf"

# In order: the first three are what App Store search results show.
SHOTS = [
    ("01-counter.png", "Count without looking", "Tap anywhere and feel each count"),
    ("02-beads.png", "A ring or a string of beads", "Pick the view that suits you"),
    ("03-routine.png", "Routines, step by step", "Steps in order, counted as one session"),
    ("04-history.png", "See every day you counted", "Streaks, totals and a month at a glance"),
    ("05-summary.png", "A quiet summary", "Count, rounds and time for each session"),
    ("06-counters.png", "As many counters as you need", "Each with its own name and target"),
    ("07-light.png", "Light or dark, always calm", "Offline, and nothing leaves your phone"),
]

# (folder, size, capture kind). Tablet sets use raw/tablet/.
SETS = [
    # App Store iPhone: 6.9" and 6.3" (Dynamic Island), 6.5", iPhone Duo.
    ("app-store/iphone-6.9", (1320, 2868), "phone"),
    ("app-store/iphone-6.3", (1206, 2622), "phone"),
    ("app-store/iphone-6.5", (1284, 2778), "phone"),
    ("app-store/iphone-duo", (1398, 2034), "phone"),
    ("app-store/ipad-13", (2064, 2752), "tablet"),
    # Google Play: phone (9:16), 7" and 10" tablets.
    ("play/phone", (1080, 1920), "phone"),
    ("play/tablet-7", (1200, 1920), "tablet"),
    ("play/tablet-10", (1600, 2560), "tablet"),
]


def font(size, weight):
    f = ImageFont.truetype(FONT, size)
    axes = {a["name"]: a["default"] for a in f.get_variation_axes()}
    axes[b"Weight"] = weight
    f.set_variation_by_axes(list(axes.values()))
    return f


def wrap(draw, text, f, width):
    words, lines, line = text.split(), [], ""
    for w in words:
        test = f"{line} {w}".strip()
        if draw.textlength(test, font=f) <= width or not line:
            line = test
        else:
            lines.append(line)
            line = w
    return lines + [line]


def rounded(img, radius):
    mask = Image.new("L", img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, *img.size), radius, fill=255)
    out = Image.new("RGBA", img.size)
    out.paste(img, mask=mask)
    return out


def device(src, width, tablet=False):
    """A capture in a rounded bezel, as RGBA, `width` px wide overall."""
    bezel_k, radius_k = (0.028, 0.05) if tablet else (0.022, 0.09)
    sw = round(width / (1 + 2 * bezel_k))
    sh = round(src.height * sw / src.width)
    bezel, radius = max(6, round(sw * bezel_k)), round(sw * radius_k)
    out = Image.new("RGBA", (sw + 2 * bezel, sh + 2 * bezel))
    ImageDraw.Draw(out).rounded_rectangle(
        (0, 0, *out.size), radius + bezel, fill=FRAME + (255,)
    )
    screen = rounded(src.convert("RGB").resize((sw, sh), Image.LANCZOS), radius)
    out.paste(screen, (bezel, bezel), screen)
    return out


def clean_tablet(src):
    """Hide iPadOS's window-resize grabber in the bottom-right corner by
    filling that corner with the background just left of it."""
    src = src.convert("RGB").copy()
    w, h = src.size
    box = round(w * 0.035)
    fill = src.getpixel((w - box - 4, h - 4))
    ImageDraw.Draw(src).rectangle((w - box, h - box, w, h), fill=fill)
    return src


def framed(shot, size, tablet=False):
    w, h = size
    canvas = Image.new("RGB", size, BG)
    d = ImageDraw.Draw(canvas)
    src, title, sub = shot
    tf, sf = font(round(w * 0.066), 640), font(round(w * 0.036), 420)
    y = round(h * 0.055)
    for line in wrap(d, title, tf, w * 0.86):
        d.text((w / 2, y), line, font=tf, fill=TEXT, anchor="mt")
        y += round(tf.size * 1.18)
    y += round(h * 0.008)
    for line in wrap(d, sub, sf, w * 0.86):
        d.text((w / 2, y), line, font=sf, fill=TEXT_2, anchor="mt")
        y += round(sf.size * 1.3)
    top = y + round(h * 0.035)

    # The device fills the rest, scaled to fit the width or the height.
    src = shot[0]
    if tablet:
        src = clean_tablet(src)
    room_w, room_h = w * (0.84 if tablet else 0.80), h - top - h * 0.04
    k = 1 + 2 * (0.028 if tablet else 0.022)
    width = min(room_w, room_h * src.width / src.height * k)
    dev = device(src, width, tablet)
    canvas.paste(dev, ((w - dev.width) // 2, top), dev)
    return canvas


def feature_graphic(icon):
    w, h = 1024, 500
    canvas = Image.new("RGB", (w, h), BG)
    art = icon.resize((360, 360), Image.LANCZOS)
    canvas.paste(art, (70, 70))
    d = ImageDraw.Draw(canvas)
    d.text((480, 190), "Beads", font=font(96, 640), fill=TEXT, anchor="ls")
    sf = font(36, 420)
    y = 250
    for line in ["A quiet counter.", "Tap anywhere, eyes closed."]:
        d.text((482, y), line, font=sf, fill=TEXT_2, anchor="lt")
        y += 50
    return canvas


def glow(canvas, center, radius, color, blur):
    layer = Image.new("RGB", canvas.size, (0, 0, 0))
    x, y = center
    ImageDraw.Draw(layer).ellipse((x - radius, y - radius, x + radius, y + radius), fill=color)
    layer = layer.filter(ImageFilter.GaussianBlur(blur))
    return Image.composite(layer, canvas, layer.convert("L").point(lambda v: min(255, v * 3)))


def promo(size, raw):
    """App Store header and search-results art: the bead ring and three
    phones on the dark background. No text: the store may crop or cover it."""
    w, h = size
    k = w / 3840
    canvas = Image.new("RGB", size, BG)
    canvas = glow(canvas, (round(w * 0.74), round(h * 0.38)), round(760 * k), ACCENT_SOFT, round(220 * k))
    ring = Image.open(APP / "assets/icon/foreground.png").convert("RGBA")
    side = round(min(h * 0.62, w * 0.24) / (72 / 108))
    ring = ring.resize((side, side), Image.LANCZOS)
    canvas.paste(ring, (round(w * 0.2 - side / 2), round(h / 2 - side / 2)), ring)

    shots = [Image.open(raw / f) for f in ("04-history.png", "01-counter.png", "03-routine.png")]
    # The front phone is 84% of the art's height, and no wider than a fifth.
    aspect = shots[1].height / shots[1].width
    pw = min(h * 0.84 / aspect, w * 0.2)
    for img, x, scale, angle, dy in (
        (shots[0], 0.55, 0.88, 5, 0.03),
        (shots[2], 0.83, 0.88, -5, 0.03),
        (shots[1], 0.69, 1.0, 0, 0),
    ):
        dev = device(img, pw * scale).rotate(angle, resample=Image.BICUBIC, expand=True)
        cx, cy = w * x, h * (0.5 + dy)
        canvas.paste(dev, (round(cx - dev.width / 2), round(cy - dev.height / 2)), dev)
    return canvas


def search_preview(shots, icon):
    """How the listing looks in App Store search: icon, name, subtitle and
    the first three screenshots."""
    w, pad = 1170, 48
    sw = 342
    sh = round(shots[0].height * sw / shots[0].width)
    canvas = Image.new("RGB", (w, pad + 150 + 36 + sh + pad), (255, 255, 255))
    d = ImageDraw.Draw(canvas)
    ic = rounded(icon.resize((150, 150), Image.LANCZOS), 34)
    canvas.paste(ic, (pad, pad), ic)
    d.rounded_rectangle((pad, pad, pad + 150, pad + 150), 34, outline=(235, 235, 235), width=1)
    d.text((pad + 178, pad + 38), "Beads: Quiet Counter", font=font(40, 600), fill=(17, 17, 17))
    d.text((pad + 178, pad + 92), "Tap to count, eyes closed", font=font(30, 400), fill=(136, 136, 136))
    gf = font(30, 700)
    gw = d.textlength("Get", font=gf) + 88
    d.rounded_rectangle((w - pad - gw, pad + 50, w - pad, pad + 100), 40, fill=(240, 240, 245))
    d.text((w - pad - gw / 2, pad + 75), "Get", font=gf, fill=(10, 102, 255), anchor="mm")
    y = pad + 150 + 36
    for i, img in enumerate(shots):
        t = rounded(img.convert("RGB").resize((sw, sh), Image.LANCZOS), 24)
        x = pad + i * (sw + 18)
        canvas.paste(t, (x, y), t)
        d.rounded_rectangle((x, y, x + sw, y + sh), 24, outline=(235, 235, 235), width=1)
    return canvas


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--raw", default=REPO / "internal/store/raw", type=Path)
    p.add_argument("--out", default=REPO / "internal/store/assets", type=Path)
    a = p.parse_args()

    for folder, size, kind in SETS:
        raw = a.raw / "tablet" if kind == "tablet" else a.raw
        found = [(Image.open(raw / f), t, s, f) for f, t, s in SHOTS if (raw / f).exists()]
        if not found:
            print(f"{folder}: skipped, no captures in {raw}")
            continue
        out = a.out / folder
        out.mkdir(parents=True, exist_ok=True)
        for img, title, sub, name in found:
            if kind == "tablet":
                sub = sub.replace("your phone", "your device")
            framed((img, title, sub), size, kind == "tablet").save(out / name)
        missing = len(SHOTS) - len(found)
        note = f" ({missing} missing)" if missing else ""
        print(f"{folder}: {len(found)} at {size[0]}x{size[1]}{note}")

    icon = Image.open(APP / "assets/icon/icon.png").convert("RGB")
    store = a.out / "app-store"
    store.mkdir(parents=True, exist_ok=True)
    promo((3840, 1646), a.raw).save(store / "header-3840x1646.png")
    promo((3840, 2560), a.raw).save(store / "search-results-3840x2560.png")
    first3 = [Image.open(store / "iphone-6.9" / f) for f, _, _ in SHOTS[:3]]
    search_preview(first3, icon).save(store / "search-result-preview.png")
    print("app-store: header, search results art, search-result preview")

    play = a.out / "play"
    play.mkdir(parents=True, exist_ok=True)
    icon.resize((512, 512), Image.LANCZOS).save(play / "icon-512.png")
    feature_graphic(icon).save(play / "feature-graphic.png")
    print("play: icon-512.png, feature-graphic.png")


if __name__ == "__main__":
    main()
