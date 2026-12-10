"""Generates the game's pixel art. Run from the project root:

    python tools/generate_art.py

Outputs: assets/sprites/<marcela|messias>.png + _frames.tres, amora.png,
nala.png, assets/fx/lantern.png, heart.png, assets/ui/logo.png and
assets/ui/panorama.png.
"""

import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFont

import marcela_art as marcela
import messias_art as messias

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT_BOLD = os.path.join(ROOT, "assets", "fonts", "Silkscreen-Bold.ttf")

VIEWS = ["down", "up", "left", "right"]
# Sheet columns: idle, blink, walk 0..3.
COLUMNS = 6


def out(*parts):
    path = os.path.join(ROOT, *parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    return path


# --- Characters (Marcela, Messias) -----------------------------------------

def paint(img, rows, ox, oy, palette):
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c != ".":
                img.putpixel((ox + x, oy + y), palette[c] + (255,))


def build_character(art, name):
    w, h = art.W, art.H
    sheet = Image.new("RGBA", (w * COLUMNS, h * len(VIEWS)), (0, 0, 0, 0))
    for row, view in enumerate(VIEWS):
        body, legs = art.views()[view]
        frames = [
            marcela.compose(body, legs[0]),
            marcela.compose(art.blink(body), legs[0]),
            marcela.compose(body, legs[1]),
            marcela.compose(body, legs[0], 1),
            marcela.compose(body, legs[2]),
            marcela.compose(body, legs[0], 1),
        ]
        for col, rows in enumerate(frames):
            paint(sheet, rows, col * w, row * h, art.PALETTE)
    sheet.save(out("assets", "sprites", f"{name}.png"))
    write_sprite_frames(w, h, name)


def write_sprite_frames(w, h, name):
    subs, anims = [], []
    def atlas(row, col):
        sid = f"AtlasTexture_{VIEWS[row]}_{col}"
        subs.append(
            f'[sub_resource type="AtlasTexture" id="{sid}"]\n'
            f'atlas = ExtResource("1_sheet")\n'
            f"region = Rect2({col * w}, {row * h}, {w}, {h})\n"
        )
        return sid

    def anim(name, frames, speed):
        items = ",\n".join(
            '{\n"duration": %.1f,\n"texture": SubResource("%s")\n}' % (d, s) for s, d in frames
        )
        anims.append('{\n"frames": [%s],\n"loop": true,\n"name": &"%s",\n"speed": %.1f\n}' % (items, name, speed))

    for row, view in enumerate(VIEWS):
        idle = atlas(row, 0)
        if view == "up":
            anim(f"idle_{view}", [(idle, 1.0)], 1.0)
        else:
            anim(f"idle_{view}", [(idle, 14.0), (atlas(row, 1), 1.0)], 6.0)
        anim(f"walk_{view}", [(atlas(row, c), 1.0) for c in range(2, 6)], 8.0)

    text = (
        '[gd_resource type="SpriteFrames" format=3]\n\n'
        f'[ext_resource type="Texture2D" path="res://assets/sprites/{name}.png" id="1_sheet"]\n\n'
        + "\n".join(subs)
        + "\n[resource]\nanimations = [" + ", ".join(anims) + "]\n"
    )
    with open(out("assets", "sprites", f"{name}_frames.tres"), "w", encoding="utf-8") as f:
        f.write(text)


# --- Dogs (Amora, Nala) ----------------------------------------------------
# Side view facing left, 18x14. Columns: idle, walk A, walk B.

DOG_W, DOG_H = 18, 14
DOG_IDLE = [
    "..................",
    "..OOO.............",
    ".OBBBO............",
    "OBEBbbO...........",
    "OBBBBbO........OO.",
    "NWWBOBO.......ObO.",
    "OWWWWBBOOOOOOObO..",
    ".OTWWBBBBBBBBBBO..",
    "..OWWBBBBLBBBBBO..",
    "..OWWbBBBBBBBbBO..",
    "..OwWObbbbbbbObO..",
    "..OWO.ObO..ObOOBO.",
    "..OWO.ObO..ObO.ObO",
    "..OOO.OOO..OOO.OOO",
]
DOG_WALK = [
    DOG_IDLE[:11] + [
        ".OWO..ObO.ObO.ObO.",
        "OWO....ObOObO..ObO",
        "OOO....OOOOOO..OOO",
    ],
    DOG_IDLE[:11] + [
        "..OWO.ObO..OBObO..",
        "..OWO.ObO...OOBO..",
        "..OOO.OOO....OOO..",
    ],
]
DOGS = {
    # Amora: caramel, shaggy, white chest and muzzle.
    "amora": {"O": (54, 32, 20), "B": (184, 118, 62), "b": (146, 88, 46), "L": (214, 156, 96),
              "W": (242, 234, 222), "w": (206, 196, 184), "E": (24, 16, 14), "N": (24, 16, 14),
              "T": (232, 112, 124)},
    # Nala: placeholder look (golden), change once we know her colors.
    "nala": {"O": (60, 42, 24), "B": (226, 184, 110), "b": (192, 148, 82), "L": (244, 212, 150),
             "W": (248, 242, 230), "w": (214, 206, 192), "E": (24, 16, 14), "N": (24, 16, 14),
             "T": (232, 112, 124)},
}


def build_dogs():
    for name, palette in DOGS.items():
        sheet = Image.new("RGBA", (DOG_W * 3, DOG_H), (0, 0, 0, 0))
        for col, rows in enumerate([DOG_IDLE] + DOG_WALK):
            assert len(rows) == DOG_H and all(len(r) == DOG_W for r in rows), (name, col)
            paint(sheet, rows, col * DOG_W, 0, palette)
        sheet.save(out("assets", "sprites", f"{name}.png"))


# --- Heart (kiss particles) ------------------------------------------------

HEART = [".XX.XX.", "XWXXXXX", "XXXXXXX", ".XXXXX.", "..XXX..", "...X..."]


def build_heart():
    img = Image.new("RGBA", (7, 6), (0, 0, 0, 0))
    paint(img, HEART, 0, 0, {"X": (236, 72, 104), "W": (255, 205, 215)})
    img.save(out("assets", "fx", "heart.png"))


# --- Lantern ---------------------------------------------------------------

LANTERN = [
    "OAAAO",
    "AYYYA",
    "AYWYA",
    "AYYYA",
    ".AYA.",
    ".OAO.",
    "..F..",
]
LANTERN_COLORS = {
    "O": (170, 70, 28), "A": (255, 170, 70), "Y": (255, 220, 130),
    "W": (255, 248, 215), "F": (255, 140, 50),
}


def build_lantern():
    img = Image.new("RGBA", (5, 7), (0, 0, 0, 0))
    for y, row in enumerate(LANTERN):
        for x, c in enumerate(row):
            if c != ".":
                img.putpixel((x, y), LANTERN_COLORS[c] + (255,))
    img.save(out("assets", "fx", "lantern.png"))


# --- Logo ------------------------------------------------------------------

GOLD_TOP = np.array([255, 243, 176])
GOLD_MID = np.array([255, 201, 74])
GOLD_LOW = np.array([214, 124, 40])
EXTRUDE = (92, 42, 16)
OUTLINE = (34, 14, 8)


def glyph_mask(text):
    font = ImageFont.truetype(FONT_BOLD, 8)
    left, top, right, bottom = font.getbbox(text)
    img = Image.new("1", (right - left + 2, bottom - top + 2), 0)
    draw = ImageDraw.Draw(img)
    draw.fontmode = "1"
    draw.text((1 - left, 1 - top), text, font=font, fill=1)
    return np.array(img, dtype=bool)


def gold(t):
    if t < 0.5:
        c = GOLD_TOP + (GOLD_MID - GOLD_TOP) * (t / 0.5)
    else:
        c = GOLD_MID + (GOLD_LOW - GOLD_MID) * ((t - 0.5) / 0.5)
    return tuple(int(v) for v in c)


def block_line(text, block):
    """Each font pixel becomes a beveled gold block, with a dark extrusion."""
    mask = glyph_mask(text)
    mh, mw = mask.shape
    depth = max(2, block // 2)
    img = Image.new("RGBA", (mw * block + 2, mh * block + depth + 2), (0, 0, 0, 0))
    px = img.load()
    rows = [y for y in range(mh) if mask[y].any()]
    y0, y1 = min(rows), max(rows) + 1
    for gy in range(mh):
        for gx in range(mw):
            if not mask[gy, gx]:
                continue
            for dy in range(block + depth):
                for dx in range(block):
                    px[1 + gx * block + dx, 1 + gy * block + dy] = EXTRUDE + (255,)
    for gy in range(mh):
        for gx in range(mw):
            if not mask[gy, gx]:
                continue
            for dy in range(block):
                t = ((gy - y0) * block + dy) / ((y1 - y0) * block - 1)
                base = gold(t)
                for dx in range(block):
                    c = base
                    if dy == 0 or dx == 0:
                        c = tuple(min(255, v + 34) for v in base)
                    elif dy == block - 1 or dx == block - 1:
                        c = tuple(max(0, v - 30) for v in base)
                    px[1 + gx * block + dx, 1 + gy * block + dy] = c + (255,)
    return outline(img)


def outline(img):
    alpha = np.array(img)[:, :, 3] > 0
    grown = alpha.copy()
    for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
        grown |= np.roll(np.roll(alpha, dy, 0), dx, 1)
    data = np.array(img)
    edge = grown & ~alpha
    data[edge] = OUTLINE + (255,)
    return Image.fromarray(data)


def sparkle(img, x, y):
    for dx, dy, c in ((0, 0, (255, 255, 240)), (-1, 0, (255, 220, 120)), (1, 0, (255, 220, 120)),
                      (0, -1, (255, 220, 120)), (0, 1, (255, 220, 120)), (-2, 0, (255, 200, 90)),
                      (2, 0, (255, 200, 90)), (0, -2, (255, 200, 90)), (0, 2, (255, 200, 90))):
        img.putpixel((x + dx, y + dy), c + (255,))


def build_logo():
    top = block_line("MEMÓRIAS DO", 2)
    bottom = block_line("FIO DOURADO", 4)
    width = max(top.width, bottom.width) + 8
    logo = Image.new("RGBA", (width, top.height + bottom.height + 6), (0, 0, 0, 0))
    logo.alpha_composite(top, ((width - top.width) // 2, 0))
    logo.alpha_composite(bottom, ((width - bottom.width) // 2, top.height + 2))
    sparkle(logo, width - 6, top.height + 4)
    sparkle(logo, (width - top.width) // 2 - 2, 4)
    logo.save(out("assets", "ui", "logo.png"))


# --- Panorama --------------------------------------------------------------

PW, PH = 960, 270
HORIZON = 186
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0
SKY = [(0, (12, 10, 36)), (60, (24, 17, 62)), (110, (45, 26, 88)), (150, (84, 40, 104)), (HORIZON, (132, 62, 112))]
WATER = [(HORIZON, (74, 38, 98)), (214, (36, 22, 70)), (PH, (14, 10, 34))]
WARM = (255, 200, 100)


def dither_bands(px, stops):
    for (ya, ca), (yb, cb) in zip(stops, stops[1:]):
        for y in range(ya, yb):
            t = (y - ya) / max(1, yb - ya)
            for x in range(PW):
                px[x, y] = cb if BAYER[y % 4, x % 4] < t else ca


def periodic(x, terms):
    return sum(a * math.sin(2 * math.pi * k * x / PW + p) for a, k, p in terms)


def silhouette(px, base, terms, color, top_limit=0):
    for x in range(PW):
        top = int(base - periodic(x, terms))
        for y in range(max(top, top_limit), base + 1):
            px[x, y] = color


def rect(px, x, y, w, h, color):
    for yy in range(y, y + h):
        for xx in range(x, x + w):
            if 0 <= xx < PW and 0 <= yy < PH:
                px[xx, yy] = color


def cone(px, cx, base_y, half_width, height, color):
    for i in range(height):
        half = round(half_width * (1 - i / height))
        rect(px, cx - half, base_y - i, half * 2 + 1, 1, color)


def castle(px, cx, base):
    stone, roof = (30, 18, 58), (44, 22, 66)
    rect(px, cx - 22, base - 26, 44, 26, stone)
    for tx, th in ((-24, 40), (-9, 52), (9, 46), (22, 36)):
        rect(px, cx + tx - 3, base - th, 7, th, stone)
        cone(px, cx + tx, base - th, 4, 10, roof)
    for wx, wy in ((-9, 44), (9, 38), (-24, 32), (22, 28), (-14, 16), (0, 18), (14, 14), (-4, 10)):
        rect(px, cx + wx, base - wy, 1, 2, WARM)


def tower(px, cx, base):
    stone, roof = (34, 20, 60), (58, 28, 74)
    for y in range(base - 34, base + 1):
        spread = int((y - (base - 34)) * 0.9)
        rect(px, cx - 10 - spread, y, 20 + spread * 2, 1, (24, 15, 46))
    rect(px, cx - 7, base - 104, 14, 72, stone)
    rect(px, cx - 9, base - 106, 18, 4, stone)
    cone(px, cx, base - 106, 11, 26, roof)
    rect(px, cx - 2, base - 98, 4, 5, WARM)
    rect(px, cx - 1, base - 99, 2, 1, WARM)


def houses(px, x0, x1, base, rng):
    x = x0
    while x < x1:
        w, h = rng.randint(10, 16), rng.randint(8, 14)
        rect(px, x, base - h, w, h, (22, 14, 42))
        cone(px, x + w // 2, base - h, w // 2 + 1, w // 2 + 1, (28, 16, 50))
        for _ in range(rng.randint(1, 2)):
            rect(px, x + rng.randint(2, w - 3), base - h + rng.randint(2, max(3, h - 4)), 2, 2, WARM)
        x += w + rng.randint(0, 4)


def build_panorama():
    rng = random.Random(14)
    img = Image.new("RGB", (PW, PH))
    px = img.load()
    dither_bands(px, SKY)
    dither_bands(px, WATER)

    for _ in range(170):
        x, y = rng.randrange(PW), rng.randrange(0, 140)
        px[x, y] = rng.choice([(255, 240, 200), (210, 200, 255), (170, 160, 230)])
    for _ in range(12):
        x, y = rng.randrange(2, PW - 2), rng.randrange(4, 110)
        for dx, dy in ((0, 0), (-1, 0), (1, 0), (0, -1), (0, 1)):
            px[x + dx, y + dy] = (255, 236, 190)

    silhouette(px, HORIZON - 8, [(10, 2, 1.0), (6, 5, 2.0), (3, 11, 0.4)], (40, 25, 72), 120)
    castle(px, 640, HORIZON - 14)
    silhouette(px, HORIZON, [(5, 3, 0.5), (4, 7, 1.3), (2, 13, 2.2)], (27, 17, 52), 150)
    houses(px, 330, 520, HORIZON, rng)
    houses(px, 740, 900, HORIZON, rng)
    tower(px, 170, HORIZON)

    # Reflections: warm streaks under lit windows, sky ripples elsewhere.
    for x in range(PW):
        for y in range(HORIZON - 40, HORIZON):
            if px[x, y] == WARM and rng.random() < 0.9:
                ry = HORIZON + (HORIZON - y) + 2
                for k in range(0, 12, 3):
                    if ry + k < PH:
                        rect(px, x - 1, ry + k, 3, 1, (200, 140, 80))
    for _ in range(260):
        x, y = rng.randrange(PW), rng.randrange(HORIZON + 3, PH)
        rect(px, x, y, rng.randint(2, 6), 1, (96, 54, 110) if y < 220 else (44, 28, 78))
    for _ in range(46):
        x, y = rng.randrange(PW), rng.randrange(HORIZON + 6, PH)
        rect(px, x, y, rng.randint(1, 3), 1, (240, 160, 80))
    img.save(out("assets", "ui", "panorama.png"))


if __name__ == "__main__":
    build_character(marcela, "marcela")
    build_character(messias, "messias")
    build_dogs()
    build_heart()
    build_lantern()
    build_logo()
    build_panorama()
    print("art generated")
