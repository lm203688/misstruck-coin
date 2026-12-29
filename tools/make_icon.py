#!/usr/bin/env python3
"""Generate the 1024x1024 App Store icon for The Misstruck Coin."""
from pathlib import Path
import math
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
FONT_TITLE = ROOT / "assets" / "fonts" / "NotoSerifDisplay-Bold.ttf"
FONT_BODY = ROOT / "assets" / "fonts" / "Lato-Bold.ttf"
OUT = ROOT / "assets" / "icon.png"
WEB_OUT = ROOT / "web" / "icon.png"


def main():
    S = 2048
    img = Image.new("RGB", (S, S), "#120b08")
    glow = Image.new("RGB", (S, S), "#120b08")
    gd = ImageDraw.Draw(glow)
    gd.ellipse((180, 140, 1868, 1828), fill="#5a2116")
    glow = glow.filter(ImageFilter.GaussianBlur(220))
    img = Image.blend(img, glow, 0.62)
    d = ImageDraw.Draw(img)

    # guilloche rings in the velvet corners
    rings = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rings)
    for ccx, ccy in [(90, 90), (S - 90, 90), (90, S - 90), (S - 90, S - 90)]:
        for rr in (210, 290, 370):
            rd.ellipse((ccx - rr, ccy - rr, ccx + rr, ccy + rr), outline=(227, 184, 91, 42), width=6)
    img = Image.alpha_composite(img.convert("RGBA"), rings).convert("RGB")
    d = ImageDraw.Draw(img)

    # coin shadow
    cx, cy, R = 1024, 840, 610
    shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.ellipse((cx - R, cy - R + 50, cx + R, cy + R + 50), fill=(0, 0, 0, 170))
    shadow = shadow.filter(ImageFilter.GaussianBlur(46))
    img = Image.alpha_composite(img.convert("RGBA"), shadow).convert("RGB")
    d = ImageDraw.Draw(img)

    # outer rim
    d.ellipse((cx - R, cy - R, cx + R, cy + R), fill="#3a2409")
    d.ellipse((cx - int(R * 0.94), cy - int(R * 0.94), cx + int(R * 0.94), cy + int(R * 0.94)), fill="#d6a548")
    d.ellipse((cx - int(R * 0.86), cy - int(R * 0.86), cx + int(R * 0.86), cy + int(R * 0.86)), fill="#b17e2f")
    # sheen
    sheen = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    shd = ImageDraw.Draw(sheen)
    shd.arc((cx - int(R * 0.89), cy - int(R * 0.89), cx + int(R * 0.89), cy + int(R * 0.89)), 198, 284, fill=(255, 231, 168, 150), width=46)
    sheen = sheen.filter(ImageFilter.GaussianBlur(12))
    img = Image.alpha_composite(img.convert("RGBA"), sheen).convert("RGB")
    d = ImageDraw.Draw(img)

    # beads
    n = 20
    for i in range(n):
        a = -math.pi / 2 + 2 * math.pi * i / n
        bx = cx + math.cos(a) * R * 0.885
        by = cy + math.sin(a) * R * 0.885
        br = R * 0.043
        d.ellipse((bx - br, by - br, bx + br, by + br), fill="#3a2409")
        d.ellipse((bx - br * 0.55 - 2, by - br * 0.55 - 2, bx + br * 0.55 - 2, by + br * 0.55 - 2), fill="#ffe7a8")

    # inner rings
    for rr, w, col in [(0.70, 0.050, "#3a2409"), (0.59, 0.040, "#3a2409")]:
        d.ellipse((cx - R * rr, cy - R * rr, cx + R * rr, cy + R * rr), outline=col, width=int(R * w))
    # legend ticks
    for i in range(12):
        a = -math.pi / 2 + 2 * math.pi * (i + 0.5) / 12
        x1, y1 = cx + math.cos(a) * R * 0.72, cy + math.sin(a) * R * 0.72
        x2, y2 = cx + math.cos(a) * R * 0.775, cy + math.sin(a) * R * 0.775
        d.line((x1, y1, x2, y2), fill="#3a2409", width=12)

    # rosette (seven petals: the misstrike)
    rx, ry, rr = cx, cy - R * 0.44, R * 0.34
    for i in range(7):
        a = -math.pi / 2 + 2 * math.pi * i / 7
        px, py = rx + math.cos(a) * rr * 0.58, ry + math.sin(a) * rr * 0.58
        pr = rr * 0.30
        d.ellipse((px - pr, py - pr, px + pr, py + pr), fill="#3a2409")
    d.ellipse((rx - rr * 0.33, ry - rr * 0.33, rx + rr * 0.33, ry + rr * 0.33), fill="#3a2409")

    # fleur-de-lis lily, slightly shifted off-centre as the flaw
    lx, ly = cx + R * 0.055, cy + R * 0.02
    def poly(pts, fill, dx=0, dy=0):
        d.polygon([(lx + dx + x * R, ly + dy + y * R) for x, y in pts], fill=fill)
    def petal(cx0, cy0, ang, length, width):
        ca, sa = math.cos(ang), math.sin(ang)
        pts = [(-0.5 * length, 0), (0, -0.55 * width), (0.5 * length, 0), (0, 0.55 * width)]
        return [(cx0 + x * ca - y * sa, cy0 + x * sa + y * ca) for x, y in pts]
    shapes = [petal(0, 0, -math.pi / 2, 0.95, 0.36), petal(-0.06, 0.16, -math.pi / 2 - 0.68, 0.72, 0.31), petal(0.06, 0.16, -math.pi / 2 + 0.68, 0.72, 0.31)]
    for sh in shapes:
        poly(sh, "#3a2409", R * 0.045, R * 0.055)
    for sh in shapes:
        poly(sh, "#ffe7a8", 0, 0)
    poly([(-0.26, 0.16), (0.26, 0.16), (0.22, 0.30), (-0.22, 0.30)], "#3a2409", R * 0.045, R * 0.055)
    poly([(-0.26, 0.16), (0.26, 0.16), (0.22, 0.30), (-0.22, 0.30)], "#ffe7a8")

    # specular glint
    gx, gy = cx - R * 0.40, cy - R * 0.50
    d.ellipse((gx - 34, gy - 34, gx + 34, gy + 34), fill="#fff7dd")

    # title plate
    d.line((320, 1575, 1728, 1575), fill="#e3b85b", width=6)
    f1 = ImageFont.truetype(str(FONT_BODY), 70)
    t1 = "THE MISSTRUCK COIN"
    tw = d.textlength(t1, font=f1)
    d.text(((S - tw) / 2, 1625), t1, font=f1, fill="#f1e4c6")
    f2 = ImageFont.truetype(str(FONT_TITLE), 54)
    t2 = "FIVE MINTS  ·  ONE FALSE STRIKE"
    tw2 = d.textlength(t2, font=f2)
    d.text(((S - tw2) / 2, 1745), t2, font=f2, fill="#c8a556")

    img = img.resize((1024, 1024), Image.LANCZOS)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    img.save(OUT, "PNG", optimize=True)
    WEB_OUT.parent.mkdir(parents=True, exist_ok=True)
    img.resize((512, 512), Image.LANCZOS).save(WEB_OUT, "PNG", optimize=True)
    print("icon", OUT, OUT.stat().st_size, "web", WEB_OUT, WEB_OUT.stat().st_size)


if __name__ == "__main__":
    main()