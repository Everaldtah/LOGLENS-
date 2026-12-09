"""Draws the LogLens app icon (1024x1024, no alpha): a lens over log lines, one line flagged.

usage: python tools/make_icon.py
"""
from pathlib import Path
from PIL import Image, ImageDraw

S = 4096  # draw large, then shrink for smooth edges
OUT = Path(__file__).resolve().parent.parent / "ios/LogLens/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png"


def gradient(top, bottom):
    img = Image.new("RGB", (1, S))
    for y in range(S):
        t = y / (S - 1)
        img.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)))
    return img.resize((S, S))


def bar(draw, x0, x1, y, h, colour):
    draw.rounded_rectangle((x0, y - h / 2, x1, y + h / 2), radius=h / 2, fill=colour)


img = gradient((16, 38, 96), (41, 102, 230))
d = ImageDraw.Draw(img)
u = S / 1024

# faint log lines across the whole icon
for i, (x0, x1) in enumerate([(120, 700), (120, 860), (120, 560), (120, 800), (120, 640), (120, 900), (120, 520)]):
    bar(d, x0 * u, x1 * u, (170 + i * 115) * u, 34 * u, (74, 122, 232))

# lens handle, then the lens
cx, cy, r = 450 * u, 450 * u, 250 * u
d.line((cx + 190 * u, cy + 190 * u, 840 * u, 840 * u), fill="white", width=round(92 * u))
d.ellipse((840 * u - 46 * u, 840 * u - 46 * u, 840 * u + 46 * u, 840 * u + 46 * u), fill="white")
d.ellipse((cx - r - 50 * u, cy - r - 50 * u, cx + r + 50 * u, cy + r + 50 * u), fill="white")
d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(12, 27, 68))

# what the lens shows: clear lines, with the suspicious one picked out
bar(d, 300 * u, 560 * u, 350 * u, 46 * u, (255, 255, 255))
bar(d, 270 * u, 630 * u, 450 * u, 46 * u, (255, 122, 69))
bar(d, 300 * u, 520 * u, 550 * u, 46 * u, (255, 255, 255))

OUT.parent.mkdir(parents=True, exist_ok=True)
img.resize((1024, 1024), Image.LANCZOS).save(OUT, "PNG")
print(OUT)
