#!/usr/bin/env python3
"""Render every page of cards/cards.pdf to a per-card-named PNG.

Page order (see generate.py) is front,back,... in CSV row order:
  page 2i+1 -> <file_name>-front.png ; page 2i+2 -> <file_name>-back.png

Run build.sh first so cards/cards.pdf exists. Requires pdftoppm
(poppler-utils). Standard library only, to match generate.py.
"""
import csv
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CSV = ROOT / "data" / "CodeBlade Characters.csv"
CARDS = ROOT / "cards"
PDF = CARDS / "cards.pdf"


def main():
    if not PDF.exists():
        sys.exit(f"missing {PDF} — run cards/src/build.sh first")

    rows = list(csv.DictReader(open(CSV)))

    # Clear any stale page-*.png from a previous run so the count check is exact.
    for stale in CARDS.glob("page-*.png"):
        stale.unlink()

    subprocess.run(
        ["pdftoppm", "-png", "-r", "200", str(PDF), str(CARDS / "page")],
        check=True,
    )

    pages = sorted(CARDS.glob("page-*.png"))  # zero-padded -> lexical == numeric
    if len(pages) != 2 * len(rows):
        sys.exit(f"expected {2 * len(rows)} pages, got {len(pages)}")

    for i, row in enumerate(rows):
        slug = row["file_name"].strip()
        pages[2 * i].rename(CARDS / f"{slug}-front.png")
        pages[2 * i + 1].rename(CARDS / f"{slug}-back.png")

    print(f"wrote {2 * len(rows)} per-card PNGs -> {CARDS}")


if __name__ == "__main__":
    main()
