#!/usr/bin/env python3
"""Generate The Misstruck Coin level and daily-assay data (120 plates, 366 days)."""
from __future__ import annotations

import datetime as dt
import json
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "data" / "levels.json"

OBVERSE = {
    "missing_ring", "double_ring", "missing_petal", "extra_petal",
    "rotated_rosette", "lily_shift", "legend_tick",
}
REVERSE = {
    "extra_leaf", "missing_leaf", "branch_fork", "privy_dot", "mintmark_turn",
}
RIM = {"extra_bead", "missing_bead"}

DEFECTS = [
    "missing_ring", "double_ring", "missing_petal", "extra_petal", "rotated_rosette",
    "lily_shift", "legend_tick", "extra_leaf", "missing_leaf", "branch_fork",
    "privy_dot", "mintmark_turn", "extra_bead", "missing_bead",
]

MINTS = [
    {
        "name": "Florence", "code": "FLR", "year": "1478", "metal": "Gold florin",
        "seal": "The Die", "motto": "One stroke too many",
    },
    {
        "name": "Venice", "code": "VEN", "year": "1479", "metal": "Silver grosso",
        "seal": "The Thorn", "motto": "A fork in the leaf",
    },
    {
        "name": "Rome", "code": "ROM", "year": "1480", "metal": "Bronze quattrino",
        "seal": "The Cellar", "motto": "The ledger remembers",
    },
    {
        "name": "Paris", "code": "PAR", "year": "1481", "metal": "Billon blanc",
        "seal": "The List", "motto": "Count the petals",
    },
    {
        "name": "London", "code": "LON", "year": "1482", "metal": "Gold noble",
        "seal": "The Five Dots", "motto": "Five marks, one hand",
    },
]

POOLS = [
    ["missing_ring", "extra_leaf", "extra_bead", "missing_petal", "rotated_rosette", "branch_fork"],
    ["branch_fork", "extra_petal", "lily_shift", "privy_dot", "missing_leaf", "extra_bead"],
    ["double_ring", "mintmark_turn", "rotated_rosette", "extra_leaf", "missing_bead", "lily_shift"],
    ["missing_petal", "extra_leaf", "lily_shift", "legend_tick", "branch_fork", "double_ring"],
    ["branch_fork", "privy_dot", "mintmark_turn", "legend_tick", "rotated_rosette", "double_ring"],
]


def defect_side(defect: str) -> int:
    if defect in REVERSE:
        return 1
    return 0


def grid_for(mint: int, plate: int) -> tuple[int, int]:
    """Return (cols, rows) for plate 1..24."""
    if mint == 0:
        if plate <= 6:
            return 3, 3
        if plate <= 14:
            return 4, 4
        return 4, 5
    if mint == 1:
        if plate <= 4:
            return 4, 4
        if plate <= 14:
            return 5, 4
        return 5, 5
    if mint == 2:
        if plate <= 12:
            return 5, 5
        return 6, 5
    if mint == 3:
        if plate <= 8:
            return 5, 5
        if plate <= 16:
            return 5, 6
        return 6, 6
    if plate <= 12:
        return 6, 5
    return 6, 6


def face_for(mint: int, plate: int, defect: str) -> tuple[int, int]:
    """Return (shown_face, defect_side). Shown face is 0 obverse, 1 reverse."""
    ds = defect_side(defect)
    if plate <= 8:
        face = ds
    elif plate <= 16:
        face = 1 - ds
    else:
        face = ds if plate % 2 == 1 else 1 - ds
    return face, ds


def build_campaign() -> list[dict]:
    levels: list[dict] = []
    for m in range(5):
        pool = POOLS[m]
        for p in range(1, 25):
            defect = pool[(p - 1) % len(pool)]
            cols, rows = grid_for(m, p)
            face, ds = face_for(m, p, defect)
            idx = len(levels)
            rng = random.Random(0x5C0FFE + idx * 7919)
            odd = rng.randrange(cols * rows)
            levels.append({
                "id": idx,
                "mint": m,
                "plate": p,
                "cols": cols,
                "rows": rows,
                "count": cols * rows,
                "odd": odd,
                "face": face,
                "defect": defect,
                "defect_side": ds,
                "seed": rng.randrange(1, 1_000_000),
            })
    return levels


def build_daily() -> dict:
    daily: dict[str, dict] = {}
    start = dt.date(2024, 1, 1)
    patterns = [(4, 4), (5, 5), (5, 6), (6, 6)]
    for day in range(366):
        d = start + dt.timedelta(days=day)
        key = d.strftime("%m-%d")
        rng = random.Random(0xDA11 + day * 104729)
        m = day % 5
        defect = DEFECTS[(day * 5 + day // 5) % len(DEFECTS)]
        cols, rows = patterns[(day // 3) % len(patterns)]
        # Daily assays always mix faces: every third day starts on the reverse.
        ds = defect_side(defect)
        face = ds if day % 3 != 0 else 1 - ds
        daily[key] = {
            "id": -1,
            "mint": m,
            "plate": 0,
            "cols": cols,
            "rows": rows,
            "count": cols * rows,
            "odd": rng.randrange(cols * rows),
            "face": face,
            "defect": defect,
            "defect_side": ds,
            "seed": rng.randrange(1, 1_000_000),
            "date": d.isoformat(),
        }
    return daily


def main() -> None:
    levels = build_campaign()
    daily = build_daily()
    assert len(levels) == 120
    assert sum(1 for l in levels if l["mint"] == 0) == 24
    for l in levels:
        assert 0 <= l["odd"] < l["count"]
        assert l["cols"] * l["rows"] == l["count"]
    assert len(daily) == 366
    used = sorted({l["defect"] for l in levels})
    assert set(used) == set(DEFECTS), sorted(set(DEFECTS) - set(used))
    payload = {
        "title": "The Misstruck Coin",
        "series": "Compile Errors - Volume II, third of twelve",
        "version": 1,
        "mints": MINTS,
        "defects": {
            "missing_ring": {"name": "Missing Inner Ring", "face": 0, "note": "No raised inner ring"},
            "double_ring": {"name": "Double Inner Ring", "face": 0, "note": "Second ring inside"},
            "missing_petal": {"name": "Missing Petal", "face": 0, "note": "Rosette: 5 petals"},
            "extra_petal": {"name": "Extra Petal", "face": 0, "note": "Rosette: 7 petals"},
            "rotated_rosette": {"name": "Turned Rosette", "face": 0, "note": "Rosette turned off-axis"},
            "lily_shift": {"name": "Shifted Lily", "face": 0, "note": "Lily leans off-centre"},
            "legend_tick": {"name": "Extra Legend Tick", "face": 0, "note": "One extra legend tick"},
            "extra_leaf": {"name": "Extra Leaf", "face": 1, "note": "Branch: one extra leaf"},
            "missing_leaf": {"name": "Missing Leaf", "face": 1, "note": "Branch: one leaf short"},
            "branch_fork": {"name": "Forked Branch", "face": 1, "note": "Short thorn forks out"},
            "privy_dot": {"name": "Privy Dot", "face": 1, "note": "Stray dot by mintmark"},
            "mintmark_turn": {"name": "Turned Mint Mark", "face": 1, "note": "Mintmark upside-down"},
            "extra_bead": {"name": "Extra Bead", "face": 0, "note": "Rim: one extra bead"},
            "missing_bead": {"name": "Missing Bead", "face": 0, "note": "Rim: one bead short"},
        },
        "levels": levels,
        "daily": daily,
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(payload, separators=(",", ":")), encoding="utf-8")
    print("levels", len(levels), "daily", len(daily), "bytes", OUT.stat().st_size)
    sizes = sorted({(l["cols"], l["rows"]) for l in levels})
    print("sizes", sizes)
    print("defects", {d: sum(1 for l in levels if l["defect"] == d) for d in DEFECTS})


if __name__ == "__main__":
    main()