#!/usr/bin/env python3
# Puts finished cards together on one dark sheet, to judge them side by side.
#   python3 tools/kaiju-cards/sheet.py <out.png> <cards in a row> <height of a card> <card.png ...>
# 330 is how high a card is on a small phone, 210 how high it is in the album.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import card

if len(sys.argv) < 5:
    sys.exit("Usage: sheet.py <out.png> <cards in a row> <height> <card.png ...>")
out, row, high, cards = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4:]
gone = [f for f in cards if not os.path.exists(f)]
if gone:
    sys.exit("Error: missing " + ", ".join(gone))
wide, gap = round(high * card.W / card.H), max(8, high // 40)
lines = -(-len(cards) // row)
W, H = row * wide + (row + 1) * gap, lines * high + (lines + 1) * gap
body = "".join('<div style="display:flex;justify-content:center;gap:%dpx">%s</div>' % (gap, "".join('<img src="file://%s" width="%d" height="%d">' % (os.path.abspath(f), wide, high) for f in cards[i:i + row])) for i in range(0, len(cards), row))
card.draw('<!doctype html><style>*{margin:0}body{width:%dpx;height:%dpx;padding:%dpx 0;box-sizing:border-box;display:flex;flex-direction:column;gap:%dpx;overflow:hidden;background:radial-gradient(ellipse at 50%% 40%%,#24345c,#0a0f22 80%%)}</style>%s' % (W, H, gap, gap, body), out, (W, H))
