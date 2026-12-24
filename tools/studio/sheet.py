#!/usr/bin/env python3
"""Puts pictures of battle.py side by side, cut to the middle where it happens. Needs Pillow (python3 -m venv, pip install pillow).

  python sheet.py OUT.jpg COLUMNS PICTURE.jpg ...
"""
import os, sys
from PIL import Image, ImageDraw

if len(sys.argv) < 4: raise SystemExit(__doc__)
out, cols, files, tiles = sys.argv[1], int(sys.argv[2]), sys.argv[3:], []
for f in files:
    im = Image.open(f).convert("RGB")
    w, h = im.size
    half = h * .7 * 760 / 537 / 2  # the same shape whatever the size of the Studio window was
    im = im.crop((int(w / 2 - half), int(h * .1), int(w / 2 + half), int(h * .8))).resize((760, 537))
    ImageDraw.Draw(im).text((10, 8), os.path.basename(f)[:-4], fill="white")
    tiles.append(im)
sheet = Image.new("RGB", (760 * cols, 537 * ((len(tiles) + cols - 1) // cols)))
for i, t in enumerate(tiles): sheet.paste(t, (i % cols * 760, i // cols * 537))
sheet.save(out, quality=86)
