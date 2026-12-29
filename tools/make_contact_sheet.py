#!/usr/bin/env python3
"""Build docs/contact_sheet.png (14 captures at 360x640) for review and delivery."""
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT_DIR = os.path.join(ROOT, "web", "fonts")
F_BOLD = os.path.join(FONT_DIR, "Lato-Bold.ttf")
F_REG = os.path.join(FONT_DIR, "Lato-Regular.ttf")

BG = (14, 8, 6)
CREAM = (241, 228, 198)
GOLD = (227, 184, 91)
MUTED = (188, 167, 131)

SHOTS = [
    ("01_title.png", "01 · TITLE"),
    ("02_plate_01_fresh.png", "02 · PLATE 01 · FLORENCE"),
    ("03_plate_01_lamp.png", "03 · LAMP LIT"),
    ("04_plate_01_solved.png", "04 · FLAWLESS SCAN"),
    ("05_two_strikes.png", "05 · TWO STRIKES"),
    ("06_plate_10_reverse.png", "06 · PLATE 10 · REVERSE"),
    ("07_plate_10_obverse.png", "07 · FLIP FACE"),
    ("08_plate_23_dense.png", "08 · LONDON · 6x6"),
    ("09_venice_plate_15.png", "09 · VENICE · 5x5"),
    ("10_five_mints.png", "10 · THE FIVE MINTS"),
    ("11_die_book.png", "11 · DIE BOOK"),
    ("12_daily_assay.png", "12 · DAILY ASSAY"),
    ("13_daily_solved.png", "13 · DAILY CLEARED"),
    ("14_settings.png", "14 · SETTINGS"),
]

COLS = 4
CELL_W, CELL_H = 360, 640
PAD = 26
CAP_H = 54


def main():
    rows = (len(SHOTS) + COLS - 1) // COLS
    head_h = 118
    W = PAD + COLS * (CELL_W + PAD)
    H = head_h + rows * (CELL_H + CAP_H + PAD) + PAD
    sheet = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(sheet)
    fb = ImageFont.truetype(F_BOLD, 34)
    fr = ImageFont.truetype(F_REG, 20)
    title = "THE MISSTRUCK COIN  ·  M2 CAPTURE SHEET"
    tw = d.textlength(title, font=fb)
    d.text(((W - tw) / 2, 32), title, font=fb, fill=CREAM)
    sub = "14 captures at 360x640  ·  Godot 4.8  ·  120 plates + 366 daily assays  ·  English only"
    sw = d.textlength(sub, font=fr)
    d.text(((W - sw) / 2, 78), sub, font=fr, fill=GOLD)
    for i, (name, cap) in enumerate(SHOTS):
        r, c = divmod(i, COLS)
        x = PAD + c * (CELL_W + PAD)
        y = head_h + r * (CELL_H + CAP_H + PAD)
        im = Image.open(os.path.join(ROOT, "shots", name)).convert("RGB")
        sheet.paste(im, (x, y))
        d.rectangle([x - 1, y - 1, x + CELL_W, y + CELL_H], outline=(86, 54, 36))
        cw = d.textlength(cap, font=fr)
        d.text((x + (CELL_W - cw) / 2, y + CELL_H + 14), cap, font=fr, fill=MUTED)
    out = os.path.join(ROOT, "docs", "contact_sheet.png")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    sheet.save(out)
    print("wrote", out, sheet.size)


if __name__ == "__main__":
    main()