#!/usr/bin/env python3
"""Compose App Store frames for The Misstruck Coin.

Outputs into store/:
    iphone-01..08.png   1320x2868  (iPhone 6.9")
    ipad-01..06.png     2064x2752  (iPad 13")
Raw captures: shots_tall/ (360x780) and shots_wide/ (480x640).
Palette: espresso velvet, antique gold, parchment cream, deep burgundy.
"""
import os
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT_DIR = os.path.join(ROOT, "web", "fonts")
F_BLACK = os.path.join(FONT_DIR, "Lato-Black.ttf")
F_BOLD = os.path.join(FONT_DIR, "Lato-Bold.ttf")
F_SEMI = os.path.join(FONT_DIR, "Lato-Semibold.ttf")

BG_TOP = (12, 7, 5)
BG_MID = (44, 20, 15)
BG_BOT = (12, 7, 5)
CREAM = (241, 228, 198)
GOLD = (227, 184, 91)
GOLD_HI = (255, 230, 166)
GREEN = (106, 163, 140)
MUTED = (188, 167, 131)

SHOTS_IPHONE = [
    ("01_title.png", "COMPILE ERRORS · VOLUME II", "ONE COIN\nWAS STRUCK\nWRONG.", GOLD),
    ("02_plate_01_fresh.png", "FIVE RENAISSANCE MINTS", "FIND THE ONE\nFALSE STRIKE.", GOLD),
    ("03_plate_01_lamp.png", "A LAMP FOR THE STUCK", "WARM THE RIM.\nSEAL THE PLATE.", GOLD),
    ("04_plate_01_solved.png", "FLAWLESS SCAN", "THE MISSING\nRING SHOWS.", GOLD),
    ("10_five_mints.png", "120 PLATES · FIVE MINTS", "TRACE EVERY\nWORKSHOP.", GOLD),
    ("12_daily_assay.png", "A FRESH DAILY ASSAY", "ONE MISSTRUCK\nCOIN A DAY.", GOLD),
    ("14_settings.png", "QUIET BY DESIGN", "OFFLINE.\nNO ADS. NO IAP.", GREEN),
    ("13_daily_solved.png", "NO TIMER · NO FAIL", "READ THE DIE.\nCLEAR THE ASSAY.", GREEN),
]
SHOTS_IPAD = [
    ("01_title.png", "COMPILE ERRORS · VOLUME II", "ONE COIN\nWAS STRUCK\nWRONG.", GOLD),
    ("10_five_mints.png", "120 PLATES · FIVE MINTS", "TRACE EVERY\nWORKSHOP.", GOLD),
    ("07_plate_10_obverse.png", "FLIP THE FIELD", "THE FAULT HIDES\nON THE OTHER FACE.", GOLD),
    ("12_daily_assay.png", "A FRESH DAILY ASSAY", "ONE MISSTRUCK\nCOIN A DAY.", GOLD),
    ("02_plate_01_fresh.png", "FIVE RENAISSANCE MINTS", "FIND THE ONE\nFALSE STRIKE.", GOLD),
    ("14_settings.png", "QUIET BY DESIGN", "OFFLINE.\nNO ADS. NO IAP.", GREEN),
]
FOOTER = "PREMIUM  ·  OFFLINE  ·  NO ADS  ·  NO IAP"


def font(path, size):
    return ImageFont.truetype(path, size)


def vertical_gradient(w, h, top, mid, bottom):
    img = Image.new("RGB", (w, h))
    px = img.load()
    for y in range(h):
        t = y / max(1, h - 1)
        if t < 0.5:
            k = t / 0.5
            c = tuple(int(top[i] + (mid[i] - top[i]) * k) for i in range(3))
        else:
            k = (t - 0.5) / 0.5
            c = tuple(int(mid[i] + (bottom[i] - mid[i]) * k) for i in range(3))
        for x in range(w):
            px[x, y] = c
    return img


def add_glow(img, cx, cy, rx, ry, color, strength):
    w, h = img.size
    ov = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=color + (int(255 * strength),))
    ov = ov.filter(ImageFilter.GaussianBlur(max(rx, ry) * 0.45))
    return Image.alpha_composite(img.convert("RGBA"), ov).convert("RGB")


def draw_spaced(draw, text, cx, y, fnt, fill, spacing):
    widths = [draw.textlength(ch, font=fnt) for ch in text]
    total = sum(widths) + spacing * max(0, len(text) - 1)
    x = cx - total / 2.0
    for ch, wch in zip(text, widths):
        draw.text((x, y), ch, font=fnt, fill=fill)
        x += wch + spacing


def draw_centered_block(draw, text, cx, y, fnt, fill, line_gap):
    for line in text.split("\n"):
        w = draw.textlength(line, font=fnt)
        draw.text((cx - w / 2.0, y), line, font=fnt, fill=fill)
        y += fnt.size + line_gap
    return y


def rounded_mask(size, radius):
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius=radius, fill=255)
    return m


def add_velvet_rings(img, spacing_hint):
    w, h = img.size
    ov = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    for cx, cy in [(0, 0), (w, 0), (0, h), (w, h)]:
        for k in range(3):
            rr = int(spacing_hint * (1.9 + k * 0.62))
            d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=(227, 184, 91, 28), width=max(2, spacing_hint // 55))
    return Image.alpha_composite(img.convert("RGBA"), ov).convert("RGB")


def compose(raw_path, kicker, head, accent, out_size, layout):
    W, H = out_size
    base = vertical_gradient(W, H, BG_TOP, BG_MID, BG_BOT)
    base = add_glow(base, W * 0.2, H * 0.1, W * 0.4, W * 0.34, (120, 42, 28), 0.22)
    base = add_glow(base, W * 0.85, H * 0.68, W * 0.38, W * 0.34, (120, 42, 28), 0.13)
    base = add_velvet_rings(base, int(W / 3.4))
    draw = ImageDraw.Draw(base)

    fk = font(F_BOLD, layout["kicker"])
    fh = font(F_BLACK, layout["head"])
    ff = font(F_SEMI, layout["footer"])

    draw_spaced(draw, kicker, W / 2.0, layout["kicker_y"], fk, accent + (235,), layout["kicker_sp"])
    ry = layout["kicker_y"] + layout["kicker"] + layout["rule_gap"]
    draw.line([(W / 2.0 - layout["rule"], ry), (W / 2.0 + layout["rule"], ry)], fill=(227, 184, 91, 120), width=3)

    end_y = draw_centered_block(draw, head, W / 2.0, layout["head_y"], fh, CREAM, layout["line_gap"])

    shot = Image.open(raw_path).convert("RGB")
    sw = layout["shot_w"]
    sh = int(round(sw * shot.size[1] / shot.size[0]))
    shot = shot.resize((sw, sh), Image.LANCZOS)
    sx = (W - sw) // 2
    sy = max(end_y + layout["shot_gap"], layout["shot_min_y"])

    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle([sx + 10, sy + 26, sx + sw + 10, sy + sh + 26], radius=layout["radius"], fill=(0, 0, 0, 210))
    shadow = shadow.filter(ImageFilter.GaussianBlur(34))
    base = Image.alpha_composite(base.convert("RGBA"), shadow).convert("RGB")

    mask = rounded_mask((sw, sh), layout["radius"])
    base.paste(shot, (sx, sy), mask)
    draw = ImageDraw.Draw(base)
    draw.rounded_rectangle([sx, sy, sx + sw - 1, sy + sh - 1], radius=layout["radius"], outline=(241, 228, 198, 75), width=layout["border"])
    draw.rounded_rectangle([sx - 3, sy - 3, sx + sw + 2, sy + sh + 2], radius=layout["radius"] + 3, outline=accent + (150,), width=layout["border"])

    fy = H - layout["footer_y"]
    draw.line([(W / 2.0 - layout["rule"], fy - 34), (W / 2.0 + layout["rule"], fy - 34)], fill=(227, 184, 91, 70), width=2)
    draw_spaced(draw, FOOTER, W / 2.0, fy, ff, MUTED + (255,), layout["footer_sp"])
    return base


LAYOUT_IPHONE = dict(
    kicker=32, kicker_y=84, kicker_sp=9, rule_gap=20, rule=110,
    head=132, head_y=140, line_gap=10,
    shot_w=940, shot_gap=58, shot_min_y=585, radius=72, border=6,
    footer=30, footer_y=92, footer_sp=6,
)
LAYOUT_IPAD = dict(
    kicker=40, kicker_y=90, kicker_sp=12, rule_gap=26, rule=150,
    head=150, head_y=172, line_gap=10,
    shot_w=1320, shot_gap=68, shot_min_y=690, radius=84, border=7,
    footer=34, footer_y=94, footer_sp=8,
)


def main():
    tall = os.path.join(ROOT, "shots_tall")
    wide = os.path.join(ROOT, "shots_wide")
    out = os.path.join(ROOT, "store")
    os.makedirs(out, exist_ok=True)
    made = 0
    for i, (name, kicker, head, accent) in enumerate(SHOTS_IPHONE, 1):
        img = compose(os.path.join(tall, name), kicker, head, accent, (1320, 2868), LAYOUT_IPHONE)
        p = os.path.join(out, "iphone-%02d.png" % i)
        img.save(p)
        made += 1
        print("wrote", p, img.size)
    for i, (name, kicker, head, accent) in enumerate(SHOTS_IPAD, 1):
        img = compose(os.path.join(wide, name), kicker, head, accent, (2064, 2752), LAYOUT_IPAD)
        p = os.path.join(out, "ipad-%02d.png" % i)
        img.save(p)
        made += 1
        print("wrote", p, img.size)
    print("frames:", made)


if __name__ == "__main__":
    sys.exit(main())