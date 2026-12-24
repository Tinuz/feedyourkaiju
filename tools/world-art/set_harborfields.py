# Harborfields Village: farm yards on one side, the fishing harbour on the other.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from worldkit import *
S = Set("harborfields"); model = S.model

# --- the farm ----------------------------------------------------------------------------------
@model("RedBarn", 1)
def _(s):
    w, d, y0 = 15, 21, 5.6                                   # gambrel roof, ridge along z, doors at +z
    red, roof = tones("Barn", "Barn", "BarnDeep", "BarnLight"), tones("Slate", "SlateMid", "Slate", "SlateSoft", seed=5)
    s.box(-w / 2 - .25, 0, -d / 2 - .25, w / 2 + .25, .7, d / 2 + .25, "Stone", .12, "StoneLight")
    prof = [(w / 2, y0), (w / 2 * .62, 9.6), (0, 12)]          # x, y of the gable
    for t, off in ((0, d / 2), (180, d / 2)):
        with s.at(turn=t):
            n = 15; quads = []
            def top(x):
                x = abs(x)
                return 9.6 + (12 - 9.6) * (1 - x / (w * .31)) if x < w * .31 else y0 + (9.6 - y0) * (1 - (x - w * .31) / (w * .19))
            for i in range(n):
                a, b = -w / 2 + w * i / n, -w / 2 + w * (i + 1) / n
                quads.append([(a, .7, off), (b, .7, off), (b, top(b), off), (a, top(a), off)])
            s.faces(quads, red)
            s.panel(-w / 2, y0 - .25, w / 2, y0 + .2, .14, "Porch", z=off)
            for k in (-1, 1): s.panel(k * w / 2 - (.5 if k > 0 else 0), .7, k * w / 2 + (.5 if k < 0 else 0), y0, .14, "Porch", z=off)
            if t == 0:
                s.panel(-2.9, .1, 2.9, 5, .22, "Porch", z=off)       # two doors with a cross brace
                for k in (-1, 1):
                    x1, x2 = (.12, 2.65) if k > 0 else (-2.65, -.12)
                    s.faces([[(x1, .35, off + .26), (x2, .35, off + .26), (x2, 4.75, off + .26), (x1, 4.75, off + .26)]], "Barn")
                    for (a, b), (c, e) in (((x1, .35), (x2, 4.75)), ((x2, .35), (x1, 4.75))):
                        q = .2; s.faces([[(a - q, b, off + .32), (a + q, b, off + .32), (c + q, e, off + .32), (c - q, e, off + .32)]], "Porch")
                    s.faces([[(x1, 2.4, off + .33), (x2, 2.4, off + .33), (x2, 2.7, off + .33), (x1, 2.7, off + .33)]], "Porch")
                    s.window(k * 5.1, 2.1, 1.5, 1.7, "GlassDeep", "Porch", "Porch", z=off)
                s.panel(-1.5, 6.9, 1.5, 9.5, .2, "Porch", z=off); s.faces([[(-1.2, 7.15, off + .25), (1.2, 7.15, off + .25), (1.2, 9.2, off + .25), (-1.2, 9.2, off + .25)]], "BarnDark")
                for (a, b), (c, e) in (((-1.2, 7.15), (1.2, 9.2)), ((1.2, 7.15), (-1.2, 9.2))): s.faces([[(a - .14, b, off + .3), (a + .14, b, off + .3), (c + .14, e, off + .3), (c - .14, e, off + .3)]], "Porch")
                s.box(-.16, 10.6, off - .4, .16, 10.9, off + 1.9, "TimberDeep", 0)
            else: s.window(0, 7.2, 1.8, 1.8, "GlassDeep", z=off); s.panel(-2, .1, 2, 4, .16, "BarnDark", z=off)
    for t in (90, -90):
        with s.at(turn=t):
            s.boards(d, y0 - .7, red, 1.05, y=.7, z=w / 2)
            for i in range(4): s.window(-7.4 + i * 4.9, 2.1, 1.5, 1.5, "GlassDeep", "Porch", "Porch", z=w / 2)
    D = d / 2 + .9
    for k in (-1, 1):
        pts = [(k * (w / 2 + .75), y0 - .45), (k * w * .31, 9.95), (0, 12.35)]
        for (x1, y1), (x2, y2), rows in ((pts[0], pts[1], 4), (pts[1], pts[2], 3)):
            q = []
            for r in range(rows):
                a, b = r / rows, (r + 1) / rows; m = 7
                for i in range(m):
                    z1, z2 = -D + 2 * D * i / m, -D + 2 * D * (i + 1) / m; e = .12
                    q.append([(x1 + (x2 - x1) * a + k * e, y1 + (y2 - y1) * a + e, z1), (x1 + (x2 - x1) * a + k * e, y1 + (y2 - y1) * a + e, z2), (x1 + (x2 - x1) * b, y1 + (y2 - y1) * b, z2), (x1 + (x2 - x1) * b, y1 + (y2 - y1) * b, z1)])
            s.faces(q, roof, (k, 1, 0))
            for e in (-1, 1): s.faces([[(x1, y1 - .55, e * D), (x2, y2 - .55, e * D), (x2, y2 + .1, e * D), (x1, y1 + .1, e * D)]], "Porch", (0, 0, e)); s.faces([[(x1, y1 - .55, e * (D - .3)), (x2, y2 - .55, e * (D - .3)), (x2, y2 - .55, e * D), (x1, y1 - .55, e * D)]], "Porch", (0, -1, 0))
            s.faces([[(x1, y1 - .2, -D), (x2, y2 - .2, -D), (x2, y2 - .2, D), (x1, y1 - .2, D)]], "BarnDark", (-k * .2, -1, 0))
    for z in (-5, 4):                                         # ventilation towers
        s.box(-.9, 11.8, z - .9, .9, 13.6, z + .9, "Brick", .08, "BrickLight"); s.loft([[(-1.2, 13.6, z - 1.2), (1.2, 13.6, z - 1.2), (1.2, 13.6, z + 1.2), (-1.2, 13.6, z + 1.2)], [(-.1, 14.5, z - .1), (.1, 14.5, z - .1), (.1, 14.5, z + .1), (-.1, 14.5, z + .1)]], "SlateDeep")
@model("Silo", 2)
def _(s):
    n = 12; q = tones("WheatLight", "ClayLight", "Timber", "WheatLight", seed=8)
    for i in range(7): s.cyl(0, 0, i * 1.9, i * 1.9 + 1.9, 3.1, 3.1, n, q, cap=(False, False))
    for y in (1.9, 5.7, 9.5): s.cyl(0, 0, y - .12, y + .12, 3.2, 3.2, n, "ClayDeep")
    s.cyl(0, 0, 13.2, 13.5, 3.35, 3.35, n, "PorchShade"); s.lathe(0, 0, [(3.2, 13.5), (2.7, 14.7), (1.6, 15.6), (.4, 16)], n, tones("Ceramic", "PorchShade", "Porch")); s.cyl(0, 0, 16, 16.4, .4, .3, 6, "Slate")
    for k in (-.3, .3): s.box(k - .05, .4, 3.05, k + .05, 13.4, 3.35, "Steel", 0)
    for i in range(10): s.box(-.3, 1 + i * 1.25, 3.2, .3, 1.1 + i * 1.25, 3.32, "Steel", 0)
    s.box(-1.4, 0, 2.7, 1.4, 1.6, 4, "ClayLight", .1)
@model("WindmillTower", 3)
def _(s):
    H = 19.2
    for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        s.loft([[(a * 2.7 + dx, 0, b * 2.7 + dz) for dx, dz in ((-.24, -.24), (.24, -.24), (.24, .24), (-.24, .24))], [(a * .7 + dx, H, b * .7 + dz) for dx, dz in ((-.17, -.17), (.17, -.17), (.17, .17), (-.17, .17))]], tones("Timber", "TimberDeep"))
    def at(a, b, y): k = 2.7 + (0.7 - 2.7) * y / H; return a * k, b * k
    lv = [0, 4.6, 8.8, 12.6, 16, H - .4]
    for y1, y2 in zip(lv, lv[1:]):
        for t in range(4):
            with s.at(turn=90 * t):
                k1, k2 = 2.7 - 2 * y1 / H, 2.7 - 2 * y2 / H
                for p, q, o in (((-k1, y1), (k2, y2), .02), ((k1, y1), (-k2, y2), .1)):
                    zf = lambda y: 2.7 - 2 * y / H + o
                    s.faces([[(p[0] - .13, p[1], zf(p[1])), (p[0] + .13, p[1], zf(p[1])), (q[0] + .13, q[1], zf(q[1])), (q[0] - .13, q[1], zf(q[1]))]], "TimberDeep"); s.faces([[(p[0] - .13, p[1], zf(p[1]) - .05), (p[0] + .13, p[1], zf(p[1]) - .05), (q[0] + .13, q[1], zf(q[1]) - .05), (q[0] - .13, q[1], zf(q[1]) - .05)]], "BarkDeep", (0, 0, -1))
                s.box(-k2 - .15, y2 - .14, k2 - .12, k2 + .15, y2 + .14, k2 + .14, "Timber", 0)
    s.box(-1.5, 12.5, -1.5, 1.5, 12.75, 1.5, "Timber", 0)
    s.box(-.5, H - .2, -1.3, .5, H + .9, 1.1, "Steel", .1); s.cyl(0, 0, 0, H, .1, .1, 5, "Steel", cap=(False, False))
    s.box(-.06, H + .1, -5, .06, H + .3, -1.2, "Steel", 0)     # tail vane
    s.loft([[(-.05, H - .8, -5.2), (.05, H - .8, -5.2), (.05, H + 1.6, -5.2), (-.05, H + 1.6, -5.2)], [(-.05, H - .3, -3.2), (.05, H - .3, -3.2), (.05, H + .9, -3.2), (-.05, H + .9, -3.2)]], "Barn")
@model("WindmillRotor", 4, pivot="center")
def _(s):
    n = 12; R = 4.7
    for i in range(n):
        a = i * tau / n
        with s.at(turn=0):
            c, q = math.cos(a), math.sin(a); w1, w2 = .28, .82
            def p(r, o, z): return (c * r - q * o, q * r + c * o, z)
            for f, o in ((0, 1), (-.07, -1)):
                s.faces([[p(1.2, -w1, .16 + f), p(R, -w2, .3 + f), p(R, w2, -.12 + f), p(1.2, w1, -.02 + f)]], pick(s.rng, "ClayLight", "WheatLight", "PorchShade") if o > 0 else "Timber", (0, 0, o))
            s.faces([[p(.2, -.07, .12), p(R * .96, -.07, .3), p(R * .96, .07, .3), p(.2, .07, .12)]], "ClayDeep")
    for r in (1.6, 3.6):
        for i in range(n):
            a, b = i * tau / n, (i + 1) * tau / n
            s.faces([[(math.cos(a) * (r - .09), math.sin(a) * (r - .09), .3), (math.cos(b) * (r - .09), math.sin(b) * (r - .09), .3), (math.cos(b) * (r + .09), math.sin(b) * (r + .09), .3), (math.cos(a) * (r + .09), math.sin(a) * (r + .09), .3)]], "Timber")
    with s.at(tilt=90): s.cyl(0, 0, -.7, .5, .5, .4, 8, "Barn")

HOUSE = {"#908478": None, "#90786c": None, "#6c6060": ("Stone", "StoneDeep", "Stone"), "#78786c": ("StoneLight", "Stone"), "#603c30": None, "#483024": None, "#78543c": None,
    "#54543c": "TimberDeep", "#786054": "Timber", "#a89c84": "PorchShade", "#c0b49c": "Porch", "#54603c": None, "#789ca8": "Glass", "#181818": "GlassDeep", "#9c483c": None, "#605454": "StoneDeep", "#484848": "Hull", "#9c9c90": "StoneLight"}
def house(s, name, wall, roof, shutter, door, lit=.3, turn=180, scale=1, base=None):
    """A kit town house in clean paint: plaster patches and weathered bricks take the wall colour."""
    t = dict(HOUSE); t["#908478"] = t["#90786c"] = wall; t["#603c30"] = t["#483024"] = t["#78543c"] = roof; t["#54603c"] = shutter; t["#9c483c"] = door
    if base: t["#6c6060"] = t["#78786c"] = base
    t["#789ca8"] = lambda n, c, r: "Window" if math.sin(c.x * 3.1 + c.z * 5.3 + round(c.y / 3) * 2.7) > 1 - 2 * lit else "Glass"
    s.raw(kit("War", name, t, scale, turn=turn, flat=3, outside=True))
@model("FarmHouse", 11, kind="house")
def _(s): house(s, "Bld_TownHouse_02", "WallYellow", ("Slate", "Slate", "SlateMid", "SlateSoft"), "Sage", "Barn")
@model("CottageCream", 12, kind="house")
def _(s): house(s, "Bld_TownHouse_06", "Porch", ("Barn", "Barn", "BarnMid", "BarnSoft"), "River", "River")
@model("CottageBlue", 13, kind="house")
def _(s): house(s, "Bld_TownHouse_06", "WallBlue", ("Slate", "Slate", "SlateMid", "SlateSoft"), "Porch", "Rail")

def cottage(s, w, d, h, rise, wall, roof, door="Barn", frame="Porch", porch=0, chimney=True, lit=(1,), ends=None, base="Stone"):
    """Small own house with the ridge along x; for places where the kit houses are too heavy or too big."""
    s.box(-w / 2 - .15, 0, -d / 2 - .15, w / 2 + .15, .5, d / 2 + .15, base, .06)
    for t, L, off in ((0, w, d / 2), (180, w, d / 2), (90, d, w / 2), (-90, d, w / 2)):
        with s.at(turn=t):
            s.wall(L, h - .5, wall, 0, .8, y=.5, z=off)
            for k in (-1, 1): s.panel(k * L / 2 - (.3 if k > 0 else 0), .5, k * L / 2 + (.3 if k < 0 else 0), h, .08, frame, z=off)
            n = max(1, int(L // 3))
            for i in range(n):
                x = (i - (n - 1) / 2) * L / n
                if t == 0 and i == n // 2: s.door(x, 1.2, 2.3, door, frame, .5, z=off)
                else: s.window(x, 1.4, 1.05, 1.25, "Window" if (i + t) % 3 in lit else "Glass", frame, frame, z=off)
    s.gable(w, d, h, rise, roof, ends=wall, trim=frame, rows=4, cols=5)
    if chimney: s.box(w * .22, h + rise * .3, -.55, w * .22 + 1, h + rise + 1.3, .45, "Brick", .06, "BrickLight"); s.box(w * .22 - .1, h + rise + 1.3, -.65, w * .22 + 1.1, h + rise + 1.5, .55, "StoneDeep", 0)
    if porch:
        z = d / 2; s.box(-w / 2, 0, z, w / 2, .45, z + porch, "Timber", 0); s.faces([[(-w / 2 - .3, h + .3, z), (w / 2 + .3, h + .3, z), (w / 2 + .3, h - .5, z + porch + .4), (-w / 2 - .3, h - .5, z + porch + .4)]], roof, (0, 1, .3)); s.box(-w / 2 - .3, h - .75, z + porch + .3, w / 2 + .3, h - .45, z + porch + .45, frame, 0)
        for i in range(4): x = -w / 2 + .2 + (w - .4) * i / 3; s.box(x - .14, .45, z + porch - .2, x + .14, h - .6, z + porch + .08, frame, 0)
SHED = tones("TimberGrey", "Timber", "TimberGrey", "ClayLight")
@model("FarmStand", 14, kind="house")
def _(s): cottage(s, 9, 6.5, 3.6, 2.6, tones("Clay", "Timber", "Clay"), tones("BarnDeep", "BrickBrown", "Barn", seed=4), porch=2.2, chimney=False)
@model("HarborHouse", 15, kind="house")
def _(s): cottage(s, 9.5, 7, 4.4, 3.6, tones("Porch", "Porch", "PorchShade"), tones("Barn", "BarnDeep", "Brick", seed=6), door="River")
@model("CottageGreen", 19, kind="house")
def _(s): cottage(s, 9, 7.5, 4.2, 4.2, tones("SageLight", "SageLight", "Sage"), tones("Slate", "SlateMid", "Slate", seed=6), door="Barn", porch=2)
@model("NetShed", 16, kind="house")
def _(s): cottage(s, 11, 7.5, 4, 3.2, tones("WallBlue", "WallBlueDeep", "WallBlue"), tones("Slate", "SlateDeep", "SlateLight", seed=6), door="Porch", chimney=False)
@model("FishHall", 17, kind="warehouse")
def _(s):
    cottage(s, 18, 11, 5.6, 4, tones("Barn", "BarnDeep", "Barn", "BarnLight"), tones("SlateLight", "Slate", "SlateLight", seed=6), door="Porch", chimney=False)
    s.panel(-3.2, 0, 3.2, 4.4, .3, "Porch", z=5.5); s.faces([[(-2.8, .1, 5.85), (2.8, .1, 5.85), (2.8, 4, 5.85), (-2.8, 4, 5.85)]], "GlassDeep")
@model("Greenhouse", 18, kind="greenhouse")
def _(s):
    w, d, h, r = 9, 16, 3, 2.4
    s.box(-w / 2, 0, -d / 2, w / 2, .7, d / 2, "Stone", .06, "StoneLight")
    g = tones("GlassPale", "GlassPale", "GlassSky", "LeafSoft", "GlassPale", seed=9)
    for t, L, off in ((90, d, w / 2), (-90, d, w / 2), (0, w, d / 2), (180, w, d / 2)):
        with s.at(turn=t):
            n = round(L / 2); s.boards(L, h - .7, g, 2, y=.7, z=off)
            for i in range(n + 1): x = -L / 2 + L * i / n; s.panel(max(-L / 2, x - .09), .7, min(L / 2, x + .09), h, .08, "White", z=off)
    for k in (-1, 1):
        n = 8; s.faces([[(k * w / 2, h, -d / 2 + d * i / n), (k * w / 2, h, -d / 2 + d * (i + 1) / n), (0, h + r, -d / 2 + d * (i + 1) / n), (0, h + r, -d / 2 + d * i / n)] for i in range(n)], g, (k, 1, 0))
        for i in range(n + 1): z = -d / 2 + d * i / n; s.faces([[(k * (w / 2 + .05), h + .06, z - .09), (k * (w / 2 + .05), h + .06, z + .09), (0, h + r + .08, z + .09), (0, h + r + .08, z - .09)]], "White", (k, 1, 0))
        for z in (-d / 2, d / 2): s.faces([[(0, h, z), (k * w / 2, h, z), (0, h + r, z)]], "GlassPale", (0, 0, 1 if z > 0 else -1))
    s.box(-w / 2 - .1, h - .1, -d / 2 - .1, w / 2 + .1, h + .08, d / 2 + .1, "White", 0); s.box(-.12, h + r - .05, -d / 2, .12, h + r + .15, d / 2, "White", 0); s.door(0, 1.5, 2.4, "GlassPale", "White", .1, None, z=d / 2)

# --- machines -------------------------------------------------------------------------------------
def tyre(s, x, z, r, w, hub="Rail"):
    n = 12
    for rad, col, a in ((r, "Tire", w / 2), (r * .6, hub, w / 2 + .04), (r * .2, "Hull", w / 2 + .1)):
        s.loft([[(x + e * a, r + math.cos(i * tau / n) * rad, z + math.sin(i * tau / n) * rad) for i in range(n)] for e in (-1, 1)], col)
@model("Tractor", 21)
def _(s):
    s.box(-.62, .95, -.4, .62, 1.75, 2.3, "Barn", .1, "BarnLight", taper=(.86, 1)); s.panel(-.42, 1.05, .42, 1.6, .05, "Hull", z=2.3); s.box(-.5, .55, -1.5, .5, 1, 2.1, "Hull", 0)
    s.box(-.8, .95, -1.6, .8, 1.35, -.3, "Barn", .06); s.box(-.38, 1.35, -1.35, .38, 1.5, -.7, "Hull", 0); s.box(-.38, 1.5, -1.45, .38, 2.05, -1.3, "Hull", 0)
    for k in (-1, 1):
        tyre(s, k * 1.05, -.95, .98, .55); tyre(s, k * .85, 1.65, .55, .34)
        s.loft([[(k * .78 - .02, 1.5, -2), (k * 1.36, 1.5, -2), (k * 1.36, 1.5, -1.95), (k * .78 - .02, 1.5, -1.95)], [(k * .78 - .02, 2.12, -1.4), (k * 1.36, 2.12, -1.4), (k * 1.36, 2.12, -.5), (k * .78 - .02, 2.12, -.5)]], "BarnDeep")
    s.cyl(.3, 1.3, 1.7, 2.9, .07, .07, 6, "Steel"); s.box(-.04, 1.75, .02, .04, 2.05, .3, "Hull", 0)
    with s.at(0, .72, -1.02, 0, 1): # driver
        for k in (-1, 1): s.box(k * .14 - .1, .78, -.1, k * .14 + .1, .96, .62, "River", 0); s.box(k * .34 - .07, .98, -.05, k * .34 + .07, 1.42, .5, "Porch", 0)
        s.box(-.26, .76, -.17, .26, 1.45, .16, "River", .04); s.box(-.19, 1.45, -.17, .19, 1.8, .18, "Skin", .04); s.cyl(0, 0, 1.76, 1.8, .42, .42, 8, "Wheat"); s.cyl(0, 0, 1.78, 2, .24, .19, 8, "Wheat")
@model("Trailer", 22)
def _(s):
    s.box(-1.05, .85, -1.7, 1.05, 1, 1.5, "Hull", 0); s.box(-1.1, 1, -1.75, 1.1, 1.85, 1.55, "Barn", .05, "BarnLight"); s.box(-.95, 1.6, -1.6, .95, 1.9, 1.4, "Wheat", 0); s.box(-.07, .8, 1.5, .07, .95, 2.9, "Hull", 0)
    for i in range(6): s.blob(s.rng.uniform(-.7, .7), 1.95, s.rng.uniform(-1.3, 1.2), .42, .28, .42, pick(s.rng, "Wheat", "WheatLight"))
    for k in (-1, 1): tyre(s, k * 1.1, -.4, .6, .34)
@model("Combine", 23)
def _(s):
    s.box(-1.7, 1.2, -4, 1.7, 3.6, 1.4, "Sage", .16, "SageLight"); s.box(-1.5, 3.6, -3.6, 1.5, 4.3, .2, "SageDeep", .1); s.box(-1.72, 2.2, -3.8, 1.72, 2.6, 1.2, "Rail", 0)
    s.box(-1.3, 1.9, 1.4, 1.3, 4.4, 3, "GlassSky", .1); s.box(-1.45, 4.3, 1.2, 1.45, 4.6, 3.2, "Sage", .08); s.box(-1.3, 1.5, 1.3, 1.3, 2.1, 3.05, "SageDeep", .06)
    s.box(-3.4, .5, 3.6, 3.4, 1.5, 4.9, "Rail", .1, "WheatLight"); s.box(-.5, .9, 2.6, .5, 1.6, 3.8, "Hull", 0)
    for i in range(6):
        a = i * tau / 6; s.box(-3.2, 1.35 + math.sin(a) * .75 - .06, 5 + math.cos(a) * .75 - .06, 3.2, 1.35 + math.sin(a) * .75 + .06, 5 + math.cos(a) * .75 + .06, "Barn", 0)
    s.box(1.5, 3.9, -1.6, 5, 4.2, -1.2, "Sage", 0)
    for k in (-1, 1): tyre(s, k * 1.75, 1.2, 1.25, .8); tyre(s, k * 1.5, -3, .75, .5)
@model("Sprinkler", 24)
def _(s):
    s.cyl(0, 0, 0, 1.2, .07, .07, 6, "Steel"); s.cyl(0, 0, 0, .1, .4, .3, 6, "Hull"); s.box(-.3, 1.2, -.05, .3, 1.3, .05, "Rail", 0)
@model("Ladder", 25)
def _(s):
    with s.at(tilt=-16):
        for k in (-.42, .42): s.box(k - .06, 0, -.05, k + .06, 5, .05, "Timber", 0)
        for i in range(8): s.box(-.42, .5 + i * .58, -.04, .42, .59 + i * .58, .04, "ClayLight", 0)

# --- crops ------------------------------------------------------------------------------------------
@model("CornPatch", 31)
def _(s):
    s.box(-4, 0, -4, 4, .14, 4, "Soil", 0)
    for r in range(4):
        z = -3 + r * 2
        for i in range(5):
            x = -3.2 + i * 1.6 + s.rng.uniform(-.2, .2); h = s.rng.uniform(2.3, 2.9); a = s.rng.random() * 6
            s.cyl(x, z, .1, h * .8, .09, .05, 4, "Leaf", cap=(False, False))
            for k in range(5): s.blade((x, h * (.18 + k * .13), z), a + k * 2.4, 1.15, .15, .55, .75, (pick(s.rng, "Leaf", "LeafDeep"), pick(s.rng, "LeafLight", "LeafSoft", "LeafSun")), segments=2)
            s.loft([[(x + math.cos(q * tau / 5) * .16, h * .62, z + .16 + math.sin(q * tau / 5) * .16) for q in range(5)], [(x + math.cos(q * tau / 5) * .1, h * .62 + .62, z + .16 + math.sin(q * tau / 5) * .1) for q in range(5)]], "Rail")
            for k in range(3): s.blade((x, h * .78, z), a + k * 2.1, .35, .05, .55, .1, "WheatLight", segments=2)
@model("Sunflowers", 32)
def _(s):
    s.box(-3, 0, -2, 3, .1, 2, "Soil", 0)
    for i in range(9):
        x, z = -2.4 + (i % 5) * 1.2 + s.rng.uniform(-.25, .25), (-1 if i < 5 else .9) + s.rng.uniform(-.3, .3); h = s.rng.uniform(1.7, 2.5)
        if i >= 5: x += .6
        s.cyl(x, z, .1, h, .08, .06, 4, "Leaf", cap=(False, False))
        for k in range(3): s.blade((x, h * (.3 + k * .16), z), s.rng.random() * 6, .75, .24, .3, .3, ("Leaf", "LeafLight"), segments=2)
        with s.at(x, h, z + .1, s.rng.uniform(-30, 30), 1, 58):
            n = 10
            for k in range(n):
                a, b = k * tau / n, (k + 1) * tau / n; m = (a + b) / 2
                s.faces([[(math.cos(a) * .28, .06, math.sin(a) * .28), (math.cos(b) * .28, .06, math.sin(b) * .28), (math.cos(m) * .72, .12, math.sin(m) * .72)]], pick(s.rng, "Rail", "Iris", "Build"), (0, 1, 0)); s.faces([[(math.cos(a) * .28, .02, math.sin(a) * .28), (math.cos(b) * .28, .02, math.sin(b) * .28), (math.cos(m) * .72, .08, math.sin(m) * .72)]], "RailDeep", (0, -1, 0))
            s.cyl(0, 0, 0, .16, .34, .26, 8, "BarkDeep")
@model("WheatPatch", 33)
def _(s):
    s.box(-5, 0, -5, 5, .5, 5, "WheatDeep", 0)
    for r in range(8):
        z = -4.4 + r * 1.25; n = 8; pts = [(-5 + 10 * i / n, 1.25 + s.rng.uniform(-.2, .25)) for i in range(n + 1)]
        for (a, h1), (b, h2) in zip(pts, pts[1:]):
            t = pick(s.rng, "Wheat", "Wheat", "WheatLight")
            s.faces([[(a, .3, z + .55), (b, .3, z + .55), (b, h2, z + .12), (a, h1, z + .12)]], t); s.faces([[(a, .3, z - .55), (b, .3, z - .55), (b, h2, z + .12), (a, h1, z + .12)]], "WheatDeep", (0, .3, -1))
@model("VegRows", 34)
def _(s): s.raw(kit("War", "Env_FarmRows_01", {"#786c54": ("Soil", "TimberDeep"), "#3c4830": ("LeafLight", "Leaf", "LeafSun")}, 1, flat=0))
@model("AppleTree", 35)
def _(s):
    tree(s, "Tree_Round_04", 6.4, wide=1.15)
    for i in range(16):
        a, h = i * 2.4, s.rng.uniform(3, 5.4); r = 2.1 * math.sqrt(max(.1, 1 - ((h - 4.1) / 2.3) ** 2)) * 1.05
        s.blob(math.cos(a) * r, h, math.sin(a) * r * .8, .2, .2, .2, "Barn", jitter=0)
@model("HayBale", 36)
def _(s): s.raw(kit("War", "Prop_Hay_Bale_03", {"#907854": ("Wheat", "WheatLight", "WheatDeep"), "#786054": "ClayDeep"}, 1.35, flat=2))
@model("HayPile", 37)
def _(s): s.raw(kit("War", "Prop_Hay_Pile_01", {"#907854": ("Wheat", "WheatLight", "WheatDeep"), "#786054": "ClayDeep", "#54543c": "ClayDeep"}, 1.3, flat=2))
@model("CrateApples", 38)
def _(s):
    s.box(-.7, 0, -.5, .7, .62, .5, "Timber", .04, "ClayLight")
    for i in range(12): s.blob(-.5 + (i % 4) * .34, .68, -.28 + (i // 4) * .28, .17, .17, .17, pick(s.rng, "Barn", "Bio", "Barn"), jitter=0)
@model("Coop", 39)
def _(s): s.raw((kit("War", "Prop_ChickenCoop_01", {"#78786c": ("Timber", "ClayLight"), "#603c30": ("Barn", "BarnDeep"), "#786c6c": "TimberDeep", "#9c9c90": "Porch", "#a8a89c": "Porch", "#908484": "PorchShade"}, 1.25, flat=2)))
@model("Washing", 40)
def _(s): s.raw(kit("War", "Prop_WashingLine_01", {"#b4b4b4": "White", "#c0b49c": "Porch", "#54543c": "Timber", "#545448": "TimberDeep", "#6c7878": "River", "#606060": "Hull", "#786054": "Timber", "#b46c84": "Rose", "#6c7854": "Sage"}, 1, flat=2))
@model("Shelter", 41)
def _(s):
    for x in (-3, 3):
        for z in (-2, 2): s.box(x - .14, 0, z - .14, x + .14, 2.9, z + .14, "Timber", 0)
    s.gable(6.2, 4.4, 2.8, 1.5, tones("Barn", "BarnDeep", "BarnLight", seed=2), ends="Timber", trim="Timber", rows=3, cols=3); s.box(-2.6, 0, -1.2, 2.6, 1, -.2, "Timber", .04, "ClayLight")
    for i in range(7): s.blob(-2.1 + i * .7, 1.1, -.7, .26, .22, .26, pick(s.rng, "Feed", "LeafLight", "Barn", "Rail"), jitter=0)

# --- harbour -------------------------------------------------------------------------------------------
WOOD = {"#786c54": ("Timber", "TimberGrey", "Timber"), "#605448": "ClayDeep", "#54483c": "TimberDeep", "#6c606c": "Steel", "#484848": "Steel"}
@model("Dock", 51)
def _(s): s.raw(kit("Pirates", "Bld_Dock_01", WOOD, 1.5, stretch=(1, 1, 1.02), flat=2))
def hull(s, paint, deep, scale=1.15):
    s.raw(kit("Pirates", "Veh_Boat_Small_01_Hull", {"#a89078": paint, "#b49c84": paint, "#786c54": "Timber", "#54483c": deep, "#605448": deep, "#483c30": "TimberDeep", "#90786c": "ClayLight", "#6c6c60": "Steel"}, scale, flat=2))
@model("FishingBoat", 52)
def _(s):
    hull(s, "White", "Barn"); s.box(-.95, .9, -1.9, .95, 3, .5, "Porch", .08); s.box(-1.15, 3, -2.1, 1.15, 3.2, .8, "River", .05); s.window(0, 1.9, 1.3, .8, "Glass", None, None, None, 0, z=.5, d=.03)
    for t in (90, -90):
        with s.at(turn=t): s.window(.7 if t > 0 else -.7, 1.9, 1.5, .8, "Glass", None, None, None, 0, z=.95, d=.03)
    s.cyl(0, 1.7, 1, 6.2, .09, .06, 6, "Timber"); s.box(-.05, 4.2, 1.7, .05, 4.32, 4, "Timber", 0); s.box(-.8, 1, -3.8, .8, 1.5, -2.6, "Rail", .04)
@model("SailBoat", 53)
def _(s):
    hull(s, "White", "River", 1.4); s.cyl(0, .6, 1, 13, .13, .08, 6, "Timber")
    s.faces([[(0, 2.4, .4), (0, 12.4, .4), (.5, 2.4, -5)]], "Paper", (1, 0, 0)); s.faces([[(-.03, 2.4, .4), (-.03, 12.4, .4), (.47, 2.4, -5)]], "PorchShade", (-1, 0, 0))
    s.faces([[(0, 2.2, 5), (0, 11, .9), (.4, 2.2, 1)]], "Barn", (1, 0, 0)); s.faces([[(-.03, 2.2, 5), (-.03, 11, .9), (.37, 2.2, 1)]], "BarnDeep", (-1, 0, 0))
@model("RowBoat", 54)
def _(s): s.raw(kit("Pirates", "Veh_Boat_Rowing_01_Hull", {"#786c54": "Timber", "#3c5460": "Barn", "#605448": "TimberDeep", "#543c24": "TimberDeep", "#90786c": "ClayLight", "#6c4830": "Clay", "#6c6c60": "Steel"}, 1, flat=2))
@model("DockCrane", 55)
def _(s): s.raw(kit("Pirates", "Prop_Crane_01", {"#605448": "TimberDeep", "#786c54": "Timber", "#54483c": "BarkDeep", "#84786c": "Steel", "#605454": "Steel", "#a89078": "WheatLight", "#543c30": "ClayDeep", "#908478": "Rim", "#90786c": "Clay"}, 1.25, flat=2))
@model("Lighthouse", 56)
def _(s):
    s.cyl(0, 0, 0, 1.6, 4.4, 4, 10, "Stone")
    for i, c in enumerate(("Porch", "Barn", "Porch", "Barn", "Porch")): r1, r2 = 3 - i * .22, 3 - (i + 1) * .22; s.cyl(0, 0, 1.6 + i * 3.4, 1.6 + (i + 1) * 3.4, r1, r2, 10, c, cap=(False, False))
    s.cyl(0, 0, 18.6, 19, 2.8, 2.8, 10, "Hull"); s.cyl(0, 0, 19, 21.6, 1.5, 1.5, 8, "Window"); s.cyl(0, 0, 21.6, 23.4, 2.1, .2, 8, "Barn")
    for i in range(10): a = i * tau / 10; s.box(math.cos(a) * 2.7 - .06, 19, math.sin(a) * 2.7 - .06, math.cos(a) * 2.7 + .06, 20, math.sin(a) * 2.7 + .06, "Hull", 0)
    s.door(0, 1.4, 2.4, "River", "StoneLight", 1.6, z=2.85)
    with s.at(7, 0, 1): cottage(s, 7, 5.5, 3.6, 2.4, "Porch", tones("Barn", "BarnDeep"), door="River")
@model("Buoy", 57)
def _(s): s.cyl(0, 0, -.4, .5, .8, .8, 8, "Barn"); s.cyl(0, 0, .5, 2.2, .5, .12, 6, "Porch"); s.blob(0, 2.4, 0, .22, .22, .22, "Rail", jitter=0)
S.export()
for f in S.flags:
    if f.startswith("--sheet="): S.sheet(f[8:], 9)
