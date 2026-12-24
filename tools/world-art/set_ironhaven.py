# Ironhaven City: brick blocks with fire escapes, a yellow train on a steel viaduct, cranes, a cargo ship and the red bridge.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from worldkit import *
from deco import *
S = Set("ironhaven"); model = S.model
RED = lambda seed=3: tones("Brick", "Brick", "BrickLight", "Brick", "BrickDeep", seed=seed)
BROWN = lambda seed=4: tones("BrickBrown", "BrickBrown", "BrickDeep", "Clay", seed=seed)
DARK = lambda seed=5: tones("BrickDark", "BrickDark", "BrickDeep", seed=seed)
TAN = lambda seed=6: tones("StoneLight", "StoneWarm", "StoneLight", "Stone", seed=seed)

# --- brick blocks --------------------------------------------------------------------------------------------------
def escape(s, x, y0, floors, fh, z, w=4.6, out=1.6):
    """Fire escape: landings with rails and stairs that change direction."""
    a, b = x - w / 2, x + w / 2
    for f in range(floors):
        y = y0 + f * fh; s.box(a, y - .12, z, b, y, z + out, "Hull", 0)
        for q in (.5, 1.05): s.box(a, y + q, z + out - .09, b, y + q + .09, z + out, "Hull", 0)
        for k in (a, (a + b) / 2, b - .09): s.box(k, y, z + out - .09, k + .09, y + 1.1, z + out, "Hull", 0)
        for k in (a, b - .09): s.box(k, y + 1, z, k + .09, y + 1.1, z + out, "Hull", 0)
        if f < floors - 1:
            k = 1 if f % 2 else -1; x1, x2 = x - k * w * .34, x + k * w * .3
            for e in (.5, 1.15): s.loft([[(x1 - .16, y, z + e), (x1 + .16, y, z + e), (x1 + .16, y, z + e + .1), (x1 - .16, y, z + e + .1)], [(x2 - .16, y + fh, z + e), (x2 + .16, y + fh, z + e), (x2 + .16, y + fh, z + e + .1), (x2 - .16, y + fh, z + e + .1)]], "Hull", cap=(False, False))
            for i in range(1, 7): q = i / 7; X = x1 + (x2 - x1) * q; s.box(X - .2, y + fh * q - .04, z + .55, X + .2, y + fh * q + .04, z + 1.2, "HullLight", 0)
def brick(s, w, d, fl, wall, bays=5, side=4, fh=3.5, base=4.6, trim="StoneLight", escapes=(), awn=((0, None),), a="White", b="Peach", lit=.3, green=.16, cornice=1, shop="StoneDeep", hood=None, dress=True):
    top = base + fl * fh; g = lights(s.rng, lit); rng = s.rng
    s.box(-w / 2, 0, -d / 2, w / 2, .5, d / 2 + .1, "StoneDeep", 0)
    # ground floor: piers and shop windows on the street, plain brick behind
    for t, L, o, n in ((0, w, d / 2, bays), (90, d, w / 2, side), (-90, d, w / 2, side), (180, w, d / 2, bays)):
        with s.at(turn=t):
            if t == 0:
                s.faces([[(-L / 2, .5, o - .5), (L / 2, .5, o - .5), (L / 2, base, o - .5), (-L / 2, base, o - .5)]], "Hull"); m = max(2, round(L / 3.4)); q = L / m
                for i in range(m + 1): s.box(-L / 2 + q * i - .42, .3, o - .5, -L / 2 + q * i + .42, base, o + .12, shop, 0)
                for i in range(m):
                    x = -L / 2 + q * (i + .5)
                    if i == m // 2: s.door(x, 1.5, 2.7, "TimberDeep", "Hull", .4, "Window", z=o - .5)
                    else: s.window(x, 1, q - 1.5, 2.3, "Window" if i % 3 else "Glass", "Hull", "StoneLight", bars=0, z=o - .5)
                s.panel(-L / 2 - .2, base - .7, L / 2 + .2, base, .4, trim, z=o)
            else: s.wall(L, base - .5, wall, 3.4, 1.4, y=.5, z=o, brick=True); s.panel(-L / 2 - .1, base - .3, L / 2 + .1, base, .16, trim, z=o)
            s.wall(L, fl * fh, wall, 3.4, fh / 2, y=base, z=o, brick=True); bw = L / n; ww = min(1.7, bw * .46)
            for f in range(fl):
                for i in range(n):
                    x, y = -L / 2 + bw * (i + .5), base + f * fh + .95
                    if t == 180 and (f + i) % 2: continue
                    s.faces([[(x - ww / 2, y, o + .06), (x + ww / 2, y, o + .06), (x + ww / 2, y + 1.9, o + .06), (x - ww / 2, y + 1.9, o + .06)]], g(None, None)) if t else s.window(x, y, ww, 1.9, g(None, None), "Hull", None, bars=1 if t == 0 else 0, z=o, d=.08)
                    if t == 0: s.panel(x - ww / 2 - .3, y + 2.05, x + ww / 2 + .3, y + 2.42, .2, trim, z=o); s.panel(x - ww / 2 - .3, y - .36, x + ww / 2 + .3, y - .12, .3, trim, z=o)
                    else: s.faces([[(x - ww / 2 - .3, y1, o + .12), (x + ww / 2 + .3, y1, o + .12), (x + ww / 2 + .3, y2, o + .12), (x - ww / 2 - .3, y2, o + .12)] for y1, y2 in ((y + 2, y + 2.42), (y - .36, y - .08))], trim)
                    if t == 0 and dress and not any(abs(x - e) < 2.8 for e in escapes):
                        u = rng.random()
                        if u < green: [s.blob(x + k * .5, y - .02, o + .42, .55, .4, .34, leaves(rng)) for k in (-1, 0, 1)]
                        elif u < green + .1: s.box(x - .55, y - .1, o + .1, x + .55, y + .6, o + .85, "PavementDeep", 0); s.faces([[(x - .4, y, o + .87), (x + .4, y, o + .87), (x + .4, y + .5, o + .87), (x - .4, y + .5, o + .87)]], "Steel")
    # corner piers, cornice, parapet
    for x in (-w / 2, w / 2):
        for z in (-d / 2, d / 2): s.box(x - .35, base, z - .35, x + .35, top, z + .35, "BrickDeep" if trim != "Ceramic" else trim, 0)
    if cornice:
        s.box(-w / 2 - .5, top - .5, -d / 2 - .5, w / 2 + .5, top, d / 2 + .5, trim, 0); s.box(-w / 2 - .85, top, -d / 2 - .85, w / 2 + .85, top + .5, d / 2 + .85, trim, .08)
        n = round(w / 1.6)
        for i in range(n): x = -w / 2 + w * (i + .5) / n; s.box(x - .25, top - 1.05, d / 2, x + .25, top - .5, d / 2 + .55, trim, 0)
    for x1, z1, x2, z2 in ((-w / 2, d / 2 - .5, w / 2, d / 2), (-w / 2, -d / 2, w / 2, -d / 2 + .5), (-w / 2, -d / 2, -w / 2 + .5, d / 2), (w / 2 - .5, -d / 2, w / 2, d / 2)): s.box(x1, top + .4, z1, x2, top + 1.4, z2, wall if isinstance(wall, str) else "BrickDeep", 0); s.box(x1 - .12, top + 1.4, z1 - .12, x2 + .12, top + 1.62, z2 + .12, trim, 0)
    s.faces([[(-w / 2 + .5, top + .52, -d / 2 + .5), (w / 2 - .5, top + .52, -d / 2 + .5), (w / 2 - .5, top + .52, d / 2 - .5), (-w / 2 + .5, top + .52, d / 2 - .5)]], "Shelf", (0, 1, 0))
    for e in escapes: escape(s, e, base + fh * .27, fl, fh, d / 2)
    for x, wd in awn: s.awning(x, base - .75, wd or w - 1.6, 2.6, 1, a, b, z=d / 2 + .4)
    s.top = top + .52
@model("BrickCorner", 1, kind="brick", roof=37.12)
def _(s): brick(s, 19, 18, 9, RED(), 5, 5, awn=((-4.6, 7.4), (4.6, 7.4)), escapes=(0,))
@model("BrickRow", 2, kind="brick", roof=30.12)
def _(s): brick(s, 16, 16, 7, RED(8), 4, 4, trim="Ceramic", awn=((0, 13),), escapes=(5,))
@model("BrickLow", 3, kind="brick", roof=22.12)
def _(s): brick(s, 15, 15, 5, BROWN(), 4, 4, a="White", b="River", awn=((-3, 7),), escapes=(-4.6,), lit=.36)
@model("BrickTan", 4, kind="brick", roof=40.62)
def _(s): brick(s, 20, 17, 10, TAN(), 6, 5, trim="Ceramic", a="White", b="BarnDeep", awn=((-5.4, 7), (5.4, 7)), green=.05, lit=.34)
@model("BrickDark", 5, kind="brick", roof=26.62)
def _(s): brick(s, 18, 16, 6, DARK(), 5, 4, trim="StoneDeep", a="White", b="Rail", awn=((0, 9),), escapes=(-5.4, 5.4), shop="Hull")
# kit town blocks in brick
def preset(s, name, wall, trim, front, k, a="White", b="Peach", lit=.4, roof=("Shelf", "Steel")):
    both = lambda low: (lambda n, c, r: roof[r.randrange(len(roof))] if .2 < n.y < .97 and c.y > 8 else low)
    t = {"#84786c": wall, "#78786c": wall, "#786054": wall, "#a89c84": trim, "#908478": wall, "#6c6060": wall, "#605454": wall, "#786c60": wall, "#786c54": wall, "#908484": wall, "#9c9c90": trim, "#484848": "Steel", "#483c30": "Hull", "#303030": "Hull", "#3c3030": "Hull", "#3c4848": "Hull", "#54543c": "TimberDeep", "#6c543c": "Timber", "#60543c": "Timber", "#54603c": front, "#9c483c": front, "#546060": "Steel"}
    t = {h: both(v) for h, v in t.items()}; t["#789ca8"] = lambda n, c, r: "Window" if math.sin(c.x * 2.3 + round(c.y / 3) * 4.7) > 1 - 2 * lit else "Glass"; t["#242430"] = t["#789ca8"]; t["#000000"] = "GlassDeep"
    bm = kit("War", name, t, k, flat=3, outside=True); s.raw(bm)
@model("KitBrickA", 6, kind="brick")
def _(s): preset(s, "Bld_City_Preset_01", "Brick", "StoneLight", "Rail", 1.55)
@model("KitBrickD", 9, kind="brick")
def _(s): preset(s, "Bld_City_Preset_09", "BrickLight", "StoneLight", "SteelGreen", 1.7)
# taller blocks from the city kit
@model("HighBrick", 11, kind="office")
def _(s): tower(s, "03", "StoneLight", "Brick", rooms(.3), 2.1, (1, 1.45, 1.1))
@model("HighTan", 12, kind="office")
def _(s): tower(s, "11", "StoneWarm", "StoneDeep", rooms(.3), 2, (1, 1.3, 1.2))
@model("HighSteel", 13, kind="office")
def _(s): tower(s, "09", "Shelf", "Steel", rooms(.26), 1.75, (1, 1.5, 1.4))
@model("HighBrown", 14, kind="office")
def _(s): tower(s, "07", "BrickBrown", "StoneDeep", rooms(.3), 1.5, (1, 1.7, 1))
@model("HighStone", 15, kind="office")
def _(s): tower(s, "05", "Stone", "SlateSoft", rooms(.3), 1.9, (1, 1.3, 1.3))

# --- roofs: every block gets its own --------------------------------------------------------------------------------
@model("RoofTank", 21, roofprop=True)
def _(s):
    f = lambda n, c, r, H, slot: "Hull" if c.y < H * .42 else pick(r, "Rim", "PavementDeep") if c.y > H * .86 else pick(r, "Timber", "ClayLight", "TimberGrey")
    s.raw(kit("Military", "Bld_WaterTank_01", {h: f for h in ("#605448", "#546048", "#786c54", "#54483c", "#3c483c", "#242424", "#545454", "#303c30")}, 1.25, stretch=(1.35, 1, 1.2), flat=5))
@model("RoofTankBig", 22, roofprop=True)
def _(s):
    s.box(-3, 0, -3, 3, .5, 3, "Stone", 0); n = 12
    for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1)): s.box(a * 2.3 - .2, .5, b * 2.3 - .2, a * 2.3 + .2, 5, b * 2.3 + .2, "Hull", 0)
    for t in range(4):
        with s.at(turn=90 * t): s.box(-2.5, 4.7, 2.1, 2.5, 5.1, 2.5, "Hull", 0); [s.faces([[(-k * 2.2 - .14, .6, 2.32), (-k * 2.2 + .14, .6, 2.32), (k * 2.2 + .14, 4.7, 2.32), (k * 2.2 - .14, 4.7, 2.32)]], "Hull") or s.faces([[(-k * 2.2 - .14, .6, 2.28), (-k * 2.2 + .14, .6, 2.28), (k * 2.2 + .14, 4.7, 2.28), (k * 2.2 - .14, 4.7, 2.28)]], "Hull", (0, 0, -1)) for k in (-1, 1)]
    s.cyl(0, 0, 5.1, 5.5, 3.3, 3.3, n, "Hull"); s.cyl(0, 0, 5.5, 10.6, 3, 3, n, tones("Timber", "ClayLight", "Timber", "TimberGrey", seed=4), cap=(False, False)); s.cyl(0, 0, 8.2, 8.5, 3.08, 3.08, n, "Hull"); s.lathe(0, 0, [(3.5, 10.6), (3.4, 10.9), (.35, 13)], n, tones("Rim", "PavementDeep", "StoneLight", seed=5)); s.cyl(0, 0, 13, 13.5, .3, .2, 6, "Hull")
def duct(s, pts, r=.7):
    """Square air duct along points [(x, y, z)] with collars."""
    for a, b in zip(pts, pts[1:]):
        lo = [min(a[i], b[i]) - r for i in range(3)]; hi = [max(a[i], b[i]) + r for i in range(3)]; s.box(lo[0], lo[1], lo[2], hi[0], hi[1], hi[2], pick(s.rng, "Rim", "StoneLight", "PavementDeep"), .1, "Pavement")
@model("RoofVents", 23, roofprop=True)
def _(s):
    s.box(-4, 0, -2, 0, 2.2, 1.6, "PavementDeep", .12, "Pavement"); s.window(-2, .5, 2.6, 1.2, "Hull", "Steel", None, bars=0, z=1.6); duct(s, [(0, 1.3, -.6), (2.6, 1.3, -.6), (2.6, 1.3, 2.4), (2.6, .5, 2.4)]); aircon(s, -2, 2.2, -.2, 0, 1.7); aircon(s, 4.4, 0, -1.5, 90, 1.9)
    for x in (5, 6): s.cyl(x, 2.6, 0, 1.4, .3, .3, 6, "Rim"); s.cyl(x, 2.6, 1.4, 1.9, .55, .3, 6, "Steel")
@model("RoofStair", 24, roofprop=True)
def _(s):
    s.box(-4.4, 0, -2.2, -.8, 3.2, 1.6, RED(9), .06); s.box(-4.7, 3.2, -2.5, -.5, 3.5, 1.9, "StoneLight", 0); s.door(-2.6, 1.3, 2.4, "SteelGreen", "StoneLight", 0, "Window", z=1.6)
    for x in (1, 6.4): s.box(x - .1, 0, -.1, x + .1, 3, .1, "TimberDeep", 0); s.box(x - .1, 2.8, -1.4, x + .1, 3, 1.4, "TimberDeep", 0)
    for z in (-1.2, 0, 1.2):
        s.box(1, 2.92, z - .02, 6.4, 2.96, z + .02, "Rim", 0)
        for i in range(4): x = 1.8 + i * 1.2; c = pick(s.rng, "White", "Peach", "River", "White", "Rail", "Mint"); h = s.rng.uniform(1, 1.6); s.box(x - .4, 2.92 - h, z - .03, x + .4, 2.92, z + .03, c, 0)
@model("RoofDucts", 25, roofprop=True)
def _(s):
    s.box(-6, 0, -2.6, -1, 3, 2, "Shelf", .12, "PavementDeep"); s.box(-5.6, 3, -2.2, -3, 4.2, .4, "PavementDeep", .1, "Pavement"); duct(s, [(-1, 2, -1.4), (1.6, 2, -1.4), (1.6, 2, 1.8), (4.6, 2, 1.8), (4.6, .6, 1.8)], .8); s.window(-3.5, .8, 3.4, 1.4, "Hull", "Steel", None, bars=0, z=2); aircon(s, 5, 0, -2.4, 180, 2)
@model("RoofSign", 26, roofprop=True)
def _(s):
    text(s, "HARBOR", 0, 6.2, 3.6, "Rail", z=.3, d=.02); text(s, "HARBOR", 0, 6.2, 3.6, "RailDeep", z=.22, d=0)
    for x in range(-7, 9, 2): s.box(x - .12, 0, -.1, x + .12, 6.4, .1, "Hull", 0); s.loft([[(x - .1, 0, -2.6), (x + .1, 0, -2.6), (x + .1, 0, -2.4), (x - .1, 0, -2.4)], [(x - .1, 4.6, -.2), (x + .1, 4.6, -.2), (x + .1, 4.6, 0), (x - .1, 4.6, 0)]], "Hull", cap=(False, False))
    for y in (2.4, 6.3): s.box(-8.2, y, -.1, 8.2, y + .2, .1, "Hull", 0)
@model("Chimney", 27, kind="chimney")
def _(s):
    s.box(-3, 0, -3, 3, 4, 3, "BrickDeep", 0); s.box(-3.3, 4, -3.3, 3.3, 4.5, 3.3, "StoneLight", 0)
    for i in range(6): s.cyl(0, 0, 4.5 + i * 6, 4.5 + (i + 1) * 6, 2.5 - i * .15, 2.35 - i * .15, 10, "Brick" if i % 2 else "BrickLight" if i < 5 else "Ceramic", cap=(False, i == 5))
    s.cyl(0, 0, 40.3, 41.2, 1.9, 1.9, 10, "Hull")
@model("Smoke", 28)
def _(s):
    for x, y, r in ((0, 0, 1.6), (1.4, 2, 2.2), (3.6, 3.8, 2.8), (6.6, 5, 2.4), (9, 6, 1.6)): s.blob(x, y, 0, r * 1.2, r, r, lambda n, c: "Cloud" if n.y > -.2 else "CloudShade", jitter=.16)

# --- viaduct and train: rail height 58, clear height 52 -----------------------------------------------------------------
GREEN = lambda seed=3: tones("SteelGreen", "SteelGreen", "SteelGreenDeep", seed=seed)
@model("ViaSpan", 31, kind="viaduct")
def _(s):
    # 20 long along z, a little longer than its step so bends stay closed
    L = 10.35; s.box(-6.4, 55.6, -L, 6.4, 56.4, L, "SteelGreenDeep", 0)
    for k in (-1, 1):
        x1, x2 = sorted((k * 6.4, k * 7)); s.box(x1, 53, -L, x2, 57.6, L, "SteelGreen", 0); x3, x4 = sorted((k * 6.2, k * 7.35)); s.box(x3, 57.6, -L, x4, 58, L, "SteelGreenLight", 0); s.box(x3, 52.6, -L, x4, 53, L, "SteelGreenDeep", 0)
        for i in range(5): z = -8 + i * 4; q1, q2 = sorted((k * 7, k * 7.3)); s.box(q1, 53, z - .16, q2, 57.6, z + .16, "SteelGreenDeep", 0)
        for i in range(5):
            z1, z2 = -10 + i * 4, -6 + i * 4; X = k * 7.05; q = (z1, z2) if i % 2 else (z2, z1); s.faces([[(X, 53.1, q[0] - .2), (X, 53.1, q[0] + .2), (X, 57.5, q[1] + .2), (X, 57.5, q[1] - .2)]], "SteelGreenLight", (k, 0, 0))
        for y in (58.9, 59.7): s.box(k * 7.1 - .07, y, -L, k * 7.1 + .07, y + .14, L, "Hull", 0)
        for i in range(6): s.box(k * 7.1 - .09, 58, -10 + i * 4 - .09, k * 7.1 + .09, 59.8, -10 + i * 4 + .09, "Hull", 0)
    for x in (-3, 3):
        s.box(x - 1.7, 56.4, -L, x + 1.7, 56.9, L, "ClayDeep", 0)
        for e in (-.9, .9): s.box(x + e - .1, 56.9, -L, x + e + .1, 57.2, L, "Rim", 0)
@model("ViaPier", 32, kind="pier")
def _(s):
    for k in (-1, 1):
        s.box(k * 5 - 2.1, 0, -2.1, k * 5 + 2.1, 3, 2.1, "Stone", .15, "StoneLight"); s.box(k * 5 - .3, 3, -1.1, k * 5 + .3, 52.6, 1.1, "SteelGreen", 0); s.box(k * 5 - 1.1, 3, -1.25, k * 5 + 1.1, 52.6, -.95, "SteelGreenDeep", 0); s.box(k * 5 - 1.1, 3, .95, k * 5 + 1.1, 52.6, 1.25, "SteelGreenLight", 0); s.box(k * 5 - 1.5, 3, -1.5, k * 5 + 1.5, 3.8, 1.5, "SteelGreenDeep", 0)
        for e in (-1, 1):   # braces along the track
            s.loft([[(k * 5 - .4, 41, e * 1.1), (k * 5 + .4, 41, e * 1.1), (k * 5 + .4, 42.4, e * 1.1), (k * 5 - .4, 42.4, e * 1.1)], [(k * 5 - .4, 51.6, e * 9.4), (k * 5 + .4, 51.6, e * 9.4), (k * 5 + .4, 52.6, e * 9.4), (k * 5 - .4, 52.6, e * 9.4)]], "SteelGreen")
    for y in (26, 38): s.box(-5, y, -.4, 5, y + 1.2, .4, "SteelGreenDeep", 0)
    for y1, y2 in ((27.2, 38), (39.2, 50.8)):
        for k in (-1, 1): s.loft([[(-k * 4.6 - .35, y1, -.3), (-k * 4.6 + .35, y1, -.3), (-k * 4.6 + .35, y1, .3), (-k * 4.6 - .35, y1, .3)], [(k * 4.6 - .35, y2, -.3), (k * 4.6 + .35, y2, -.3), (k * 4.6 + .35, y2, .3), (k * 4.6 - .35, y2, .3)]], "SteelGreen", cap=(False, False))
    s.box(-7.4, 50.8, -1.3, 7.4, 52.6, 1.3, "SteelGreen", .1, "SteelGreenLight")
def coach(s, head=False):
    # y = 0 is the top of the rail
    L, W = 9.2, 2; s.box(-1.7, .35, -L + .6, 1.7, 1, L - .8, "Hull", 0)
    for z in (-6, 6): s.box(-1.6, 0, z - 1.6, 1.6, .7, z + 1.6, "GlassDeep", 0)
    f = L if not head else L - 1.6; s.loft([[(-W, .9, -L), (W, .9, -L), (W, .9, f), (-W, .9, f)], [(-W, 4.2, -L), (W, 4.2, -L), (W, 4.2, f), (-W, 4.2, f)], [(-W * .8, 4.9, -L), (W * .8, 4.9, -L), (W * .8, 4.9, f - .2), (-W * .8, 4.9, f - .2)]], lambda n, c: "Rail" if n.y < .7 else "Rim")
    if head: s.loft([[(-W, .7, f), (W, .7, f), (W, 4.2, f), (-W, 4.2, f)], [(-W * .8, .7, L + .5), (W * .8, .7, L + .5), (W * .72, 2.5, L + .3), (-W * .72, 2.5, L + .3)]], "Rail"); s.faces([[(-W * .72, 2.35, L + .42), (W * .72, 2.35, L + .42), (W * .86, 4, f + .2), (-W * .86, 4, f + .2)]], "GlassDeep", (0, .5, 1)); [s.panel(k * 1.05 - .28, 1.15, k * 1.05 + .28, 1.6, .06, "@Window", z=L + .48) for k in (-1, 1)]; s.box(-1.5, .5, f, 1.5, .95, L + .7, "Hull", 0)
    for t in (90, -90):
        with s.at(turn=t):
            s.panel(-L + .05, 1.35, f - .1 if t == -90 else L - .05, 1.75, .05, "White", z=W) if not head else s.panel(-f + .1 if t == 90 else -L + .05, 1.35, L - .05 if t == 90 else f - .1, 1.75, .05, "White", z=W)
            for i in range(7):
                x = -7.6 + i * 2.5
                if head and (x > 6 if t == -90 else x < -6): continue
                if i in (1, 5): s.panel(x - .85, 1.05, x + .85, 4, .06, "RailDeep", z=W); s.faces([[(x - .6, 2.3, W + .09), (x + .6, 2.3, W + .09), (x + .6, 3.7, W + .09), (x - .6, 3.7, W + .09)]], "GlassDeep")
                else: s.window(x, 2.2, 1.9, 1.45, "GlassSky" if i % 3 else "Window", "Hull", None, bars=0, z=W, d=.05)
    for z in (-4.6, 3.6): s.box(-1.1, 4.85, z - 1.6, 1.1, 5.3, z + 1.6, "PavementDeep", .08)
@model("TrainCar", 33)
def _(s): coach(s)
@model("TrainHead", 34)
def _(s): coach(s, True)

# --- harbour -----------------------------------------------------------------------------------------------------------------
def box40(s, x, y, z, c, deep, L=6.1):
    s.box(x - 1.22, y, z - L, x + 1.22, y + 2.6, z + L, c, 0)
    for k in (-1, 1):
        for i in range(9): q = -L + (i + .5) * 2 * L / 9; s.faces([[(x + k * 1.225, y + .25, z + q - .28), (x + k * 1.225, y + .25, z + q + .28), (x + k * 1.225, y + 2.35, z + q + .28), (x + k * 1.225, y + 2.35, z + q - .28)]], deep, (k, 0, 0))
        s.faces([[(x - 1, y + .2, z + k * (L + .01)), (x - .08, y + .2, z + k * (L + .01)), (x - .08, y + 2.4, z + k * (L + .01)), (x - 1, y + 2.4, z + k * (L + .01))], [(x + .08, y + .2, z + k * (L + .01)), (x + 1, y + .2, z + k * (L + .01)), (x + 1, y + 2.4, z + k * (L + .01)), (x + .08, y + 2.4, z + k * (L + .01))]], deep, (0, 0, k))
CONT = [("Brick", "BrickDeep"), ("River", "RiverDeep"), ("Rail", "RailDeep"), ("Bridge", "BridgeDeep"), ("SteelGreenLight", "SteelGreen"), ("Ceramic", "StoneLight"), ("Steel", "Slate")]
for i, n in enumerate(("Red", "Blue", "Gold")): model("Container" + n, 41 + i, kind="container")(lambda s, i=i: box40(s, 0, 0, 0, *CONT[i]))
def stack(name, seed, cols, levels):
    @model(name, seed, kind="container")
    def _(s):
        for i in range(cols):
            for j in range(levels - s.rng.randrange(2)): box40(s, (i - (cols - 1) / 2) * 2.62, j * 2.62, s.rng.uniform(-.12, .12), *CONT[s.rng.randrange(7)])
stack("StackA", 44, 3, 3); stack("StackB", 45, 4, 4); stack("StackC", 46, 2, 2)
@model("Crane", 47, kind="crane")
def _(s):
    # quay crane: water on the +z side, rails along x, boom at 46
    c, e = "Rail", "RailDeep"
    for x in (-10, 10):
        for z in (0, -20):
            s.box(x - 1.6, 0, z - 1.8, x + 1.6, 2, z + 1.8, "Hull", .1); s.box(x - 1.05, 2, z - 1.05, x + 1.05, 46, z + 1.05, c, 0)
        s.box(x - .9, 13, -20, x + .9, 15.2, 0, c, 0); s.loft([[(x - .5, 15.2, -19.4), (x + .5, 15.2, -19.4), (x + .5, 15.2, -18), (x - .5, 15.2, -18)], [(x - .5, 44, -2), (x + .5, 44, -2), (x + .5, 44, -.6), (x - .5, 44, -.6)]], e)
    for z in (0, -20): s.box(-10, 13, z - .9, 10, 15, z + .9, c, 0); s.box(-10, 44, z - 1, 10, 46.6, z + 1, c, 0)
    for x in (-3.4, 3.4):
        s.box(x - .7, 46.6, -36, x + .7, 49, 46, c, 0)
        for i in range(16): z = -33 + i * 5; s.box(x - .75, 46.9, z - .1, x + .75, 48.7, z + .1, e, 0)
    for z in (-35.4, -20, 0, 22, 45.4): s.box(-3.4, 46.9, z - .6, 3.4, 48.6, z + .6, e, 0)
    for x in (-3.4, 3.4): s.loft([[(x - .6, 49, -1.4), (x + .6, 49, -1.4), (x + .6, 49, .2), (x - .6, 49, .2)], [(x * .4 - .5, 66, -5), (x * .4 + .5, 66, -5), (x * .4 + .5, 66, -4), (x * .4 - .5, 66, -4)]], c); s.tube([(x * .4, 65.6, -4.4), (x, 49, 38)], .2, 5, "Hull"); s.tube([(x * .4, 65.6, -4.4), (x, 49, 18)], .2, 5, "Hull"); s.tube([(x * .4, 65.6, -4.6), (x, 49, -33)], .2, 5, "Hull")
    s.box(-2.2, 65.4, -5.4, 2.2, 66.6, -3.6, e, 0); s.box(-4.6, 49, -31, 4.6, 54, -21, "Ceramic", .15, "White"); s.box(-4.9, 54, -31.3, 4.9, 54.5, -20.7, "BridgeDeep", 0); s.window(0, 50.4, 5, 2, "Glass", "Hull", None, z=-21); s.panel(-10, 13.4, 10, 14.6, .06, "Hull", z=.9) if False else None; text(s, "IRON", 0, 14.7, 1.4, "Hull", z=.92)
@model("CraneLoad", 48)
def _(s):
    # trolley at y = 0, the load hangs 16 below
    s.box(-3.9, -.6, -1.6, 3.9, .6, 1.6, "Hull", .08); s.box(-2.4, -2.6, -1.2, -.4, -.6, 1, "Ceramic", .06); s.faces([[(-2.3, -2.3, 1.02), (-.5, -2.3, 1.02), (-.5, -1, 1.02), (-2.3, -1, 1.02)]], "Glass")
    for x in (-2.6, 2.6):
        for z in (-.8, .8): s.box(x - .06, -15.4, z - .06, x + .06, -.6, z + .06, "Hull", 0)
    s.box(-5.6, -15.9, -1.1, 5.6, -15.4, 1.1, "Rail", 0)
    with s.at(turn=90): box40(s, 0, -18.5, 0, "Bridge", "BridgeDeep")
@model("CargoShip", 49, kind="ship")
def _(s):
    # bow = +z, waterline at y = 0
    H = 8.4; sec = [(-58, 7.6, 7.2), (-52, 9.6, 8.6), (28, 9.8, 9.2), (44, 7.4, 6.2), (54, 3.4, 2.2), (61, .4, .3)]
    rings = [[(-b, -3, z - (3 if z > 50 else 0)), (b, -3, z - (3 if z > 50 else 0)), (w, 1.2, z), (w, H + (2.4 if z > 40 else 0), z + (1.5 if z > 50 else 0)), (-w, H + (2.4 if z > 40 else 0), z + (1.5 if z > 50 else 0)), (-w, 1.2, z)] for z, w, b in sec]
    s.loft(rings, lambda n, c: "PavementDeep" if n.y > .7 else "BridgeDeep" if c.y < .2 else "Hull"); 
    for k in (-1, 1): s.faces([[(k * 9.84, 1.3, -52), (k * 9.84, 1.3, 28), (k * 9.84, 2.1, 28), (k * 9.84, 2.1, -52)]], "Ceramic", (k, 0, 0))
    r = s.rng
    for b in range(5):
        z = -30 + b * 13.2
        for i in range(6):
            for j in range(3 + (b + i) % 3 - (b == 4)): box40(s, (i - 2.5) * 2.75, H + .3 + j * 2.62, z, *CONT[r.randrange(7)])
    for y1, y2, w, z1, z2 in ((8.4, 13, 8.6, -55, -41), (13, 17, 7.8, -54, -42), (17, 21, 7.2, -53, -42.5), (21, 24.5, 9.4, -51.5, -43)): s.box(-w, y1, z1, w, y2 - .3, z2, "White", .1); s.box(-w - .4, y2 - .3, z1 - .4, w + .4, y2, z2 + .4, "Rim", 0)
    for y, w, z, n in ((14, 6.6, -42, 5), (18, 6, -42.5, 5), (22, 8.2, -43, 8)):
        for i in range(n): x = -w + 2 * w * (i + .5) / n; s.window(x, y, 2 * w / n - .5, 1.5, "Glass" if y < 21 else "GlassDeep", None, None, bars=0, z=z, d=.04)
    s.box(-2.4, 24.5, -52, 2.4, 30, -48.6, "Bridge", .1); s.box(-2.5, 28.6, -52.1, 2.5, 30.2, -48.5, "Hull", 0); s.cyl(0, -45, 24.5, 34, .3, .15, 6, "White"); s.box(-3, 30.5, -45.1, 3, 30.8, -44.9, "White", 0); s.cyl(0, 48, H + 2.4, 20, .35, .2, 6, "Rail")
    with s.at(turn=90): text(s, "IRON", 24, 7.3, 3, "Ceramic", z=9.86)
    with s.at(turn=-90): text(s, "IRON", -24, 7.3, 3, "Ceramic", z=9.86)
@model("Tug", 50, kind="ship")
def _(s):
    s.loft([[(-b, -1, z), (b, -1, z), (w, 1.6 + u, z), (-w, 1.6 + u, z)] for z, w, b, u in ((-7, 2.6, 2, 0), (0, 3, 2.4, 0), (4.6, 2.4, 1.6, .5), (7.4, .3, .2, 1.1))], lambda n, c: "Timber" if n.y > .7 else "Hull" if c.y > 0 else "BridgeDeep"); s.box(-1.7, 1.6, -2.6, 1.7, 4, 2.6, "Bridge", .1); s.box(-1.4, 4, -.6, 1.4, 6, 2.2, "White", .08); s.box(-1.7, 6, -.9, 1.7, 6.3, 2.6, "Bridge", 0); s.window(0, 4.6, 2, 1, "Glass", None, None, bars=0, z=2.2, d=.04); s.cyl(0, -1.6, 4, 7, .6, .5, 8, "Rail"); s.cyl(0, -1.6, 7, 7.6, .62, .55, 8, "Hull")
    for k in (-1, 1):
        for z in (-4, -1, 2): s.cyl(k * 3.05, z, .8, 1.5, .4, .4, 6, "Tire")
@model("QuayEdge", 51)
def _(s):
    # 12 long along x, water on the +z side, top at y = 0
    s.box(-6, -9, -.6, 6, -.02, 1, tones("Stone", "StoneDeep", "Stone", seed=4), 0); s.box(-6, -.05, -1.4, 6, .5, 1.15, "StoneLight", .08); s.box(-6, .5, .1, 6, .53, .5, "Rail", 0)
    for x in (-3, 3): s.box(x - .7, -5, 1, x + .7, -.6, 1.7, "Tire", .1)
    s.cyl(0, -.2, .5, 1.1, .34, .26, 7, "Hull"); s.cyl(0, -.2, 1.1, 1.35, .52, .46, 7, "Hull")
@model("StorageTank", 52, kind="tank")
def _(s):
    t = {"#484848": "Steel", "#545454": "Shelf", "#cccccc": "Ceramic", "#60606c": "PavementDeep", "#485454": "Steel", "#ccc0c0": "Ceramic", "#9cb4c0": "Rim", "#6c90b4": "River", "#3c3c3c": "Hull", "#84909c": "Rim"}
    s.raw(kit("Military", "Bld_GasTower_01", t, .62, stretch=(1, 1.35, 1), flat=5, outside=True))
@model("Terminal", 53, kind="terminal")
def _(s):
    t = {"#6c786c": ("SteelGreenLight", "SteelGreen"), "#b4a89c": "Ceramic", "#546054": "SteelGreenDeep", "#30303c": "GlassDeep", "#484848": "Hull", "#606060": "Steel", "#6c3024": "Bridge", "#9c9c9c": "Rim", "#c0b49c": "Ceramic", "#787878": "Steel"}
    s.raw(kit("Military", "Bld_Hangar_01", t, 1.15, stretch=(1.1, 1.15, .7), flat=4, outside=True)); s.box(-16, 14, 14.2, 16, 17.6, 15, "BridgeDeep", .1, "Ceramic"); text(s, "TERMINAL", 0, 17, 2.6, "Ceramic", z=15.02)
def warehouse(s, wall, roof, word, door):
    w, d, h = 34, 22, 11; g = lights(s.rng, .4)
    for t, L, o in ((0, w, d / 2), (180, w, d / 2), (90, d, w / 2), (-90, d, w / 2)):
        with s.at(turn=t):
            s.wall(L, h - .8, wall, 4, 1.6, y=.8, z=o, brick=True); s.panel(-L / 2, 0, L / 2, .8, .2, "StoneDeep", z=o); n = 5 if L > 25 else 3; q = L / n
            for i in range(n):
                x = -L / 2 + q * (i + .5); s.panel(x - q / 2 - .3, .8, x - q / 2 + .3, h, .3, "BrickDeep", z=o)
                if i % 2 == 0 and abs(t) != 90: s.panel(x - 2.2, .1, x + 2.2, 4.8, .12, door, z=o); [s.panel(x - 2.2, .9 + k * 1.2, x + 2.2, 1.02 + k * 1.2, .2, "Hull", z=o) for k in range(4)]; s.box(x - 2.8, 5, o, x + 2.8, 5.3, o + 2.2, "Steel", 0)
                else: s.window(x, 2, 2.6, 2.2, g(None, None), "Hull", "StoneLight", z=o)
                s.window(x, 6.8, 3.2, 2, g(None, None), "Hull", "StoneLight", z=o)
    for i in range(3):      # sawtooth roof with north light
        a, b = -w / 2 + i * w / 3, -w / 2 + (i + 1) * w / 3; s.faces([[(a, h, -d / 2 - .4), (b, h + 4, -d / 2 - .4), (b, h + 4, d / 2 + .4), (a, h, d / 2 + .4)]], roof, (-.3, 1, 0)); s.faces([[(b, h, -d / 2), (b, h, d / 2), (b, h + 4, d / 2), (b, h + 4, -d / 2)]], "OceanLight", (1, 0, 0)); [s.box(b - .05, h, z - .15, b + .2, h + 4, z + .15, "Hull", 0) for z in (-9, -4.5, 0, 4.5, 9)]
        for e in (-1, 1): s.faces([[(a, h, e * d / 2), (b, h, e * d / 2), (b, h + 4, e * d / 2)]], wall, (0, 0, e))
        s.box(b - .3, h + 3.8, -d / 2 - .5, b + .4, h + 4.3, d / 2 + .5, "StoneLight", 0)
    s.box(-w / 2 - .3, h - .3, -d / 2 - .3, w / 2 + .3, h + .1, d / 2 + .3, "StoneLight", 0); s.panel(-5, 9.2, 5, 10.7, .25, "Ceramic", z=d / 2) if False else None
@model("WarehouseRed", 54, kind="warehouse")
def _(s): warehouse(s, RED(11), tones("Steel", "Slate", "Steel", seed=2), "", "SteelGreen")
@model("WarehouseTan", 55, kind="warehouse")
def _(s): warehouse(s, BROWN(12), tones("Shelf", "Steel", "Shelf", seed=3), "", "River")
@model("Forklift", 56)
def _(s):
    s.box(-.8, .4, -1.3, .8, 1.3, .8, "Rail", .08); s.box(-.75, 2.4, -1, .75, 2.55, .6, "Hull", 0); s.box(-.3, 1.3, -.7, .3, 1.8, -.2, "Hull", 0)
    for x in (-.7, .7): s.box(x - .06, 1.3, -.9, x + .06, 2.4, -.8, "Hull", 0); s.box(x - .06, 1.3, .5, x + .06, 2.4, .6, "Hull", 0); s.box(x * .7 - .08, .2, .85, x * .7 + .08, 3.2, 1, "Steel", 0); s.box(x * .6 - .12, .15, 1, x * .6 + .12, .24, 2.4, "Steel", 0); [s.cyl(x * 1.1, z, 0, .75, .36, .36, 7, "Tire") for z in (-.9, .5)] if False else None
    for z in (-.9, .5): s.tube([(-.9, .4, z), (.9, .4, z)], .4, 8, "Tire")
@model("Hydrant", 57)
def _(s): s.cyl(0, 0, 0, .75, .2, .18, 7, "Bridge"); s.cyl(0, 0, .75, .95, .24, .08, 7, "Bridge"); s.box(-.32, .4, -.1, .32, .58, .1, "BridgeLight", 0); s.cyl(0, 0, 0, .1, .28, .28, 7, "BridgeDeep")
@model("NewsStand", 58, kind="kiosk")
def _(s):
    s.box(-2, 0, -1.2, 2, 2.6, .5, "SteelGreen", .06); s.box(-1.8, .9, .5, 1.8, 2.3, .56, "Window", 0); s.box(-1.9, .7, .5, 1.9, .9, 1.4, "Timber", 0); s.awning(0, 2.9, 4.4, 1.7, .5, "White", "Peach", 5, z=.4); s.box(-2.2, 2.6, -1.4, 2.2, 2.9, .5, "SteelGreenDeep", .05)
    for i in range(5): s.box(-1.7 + i * .72, .9, .7, -1.2 + i * .72, 1.3, 1, pick(s.rng, "Peach", "River", "Rail", "White"), 0)
@model("TreeGrate", 59)
def _(s): s.box(-1.3, 0, -1.3, 1.3, .12, 1.3, "Hull", 0); s.box(-.9, .1, -.9, .9, .16, .9, "Soil", 0)
@model("QuayRail", 60)
def _(s):
    for x in (-1.96,): s.box(x - .08, 0, -.08, x + .08, 1.2, .08, "Hull", 0)
    for y in (.6, 1.1): s.box(-2, y, -.04, 2, y + .1, .04, "Rail" if y > 1 else "Hull", 0)

# --- the red bridge: towers 320 apart, deck 52 above the water, towers 150 -------------------------------------------------------
@model("RedBridge", 61, far=True)
def _(s):
    D, T, H, Z = 52, 320, 150, 10; c, e, l = "Bridge", "BridgeDeep", "BridgeLight"
    for x in (0, T):
        for z in (-26, 26): s.box(x - 14, -8, min(z, z * .1), x + 14, 9, max(z, z * .1), tones("Stone", "StoneLight", "Stone", seed=4), .6, "StoneLight")
        for z in (-Z - 2, Z + 2):
            s.box(x - 5, 9, z - 4, x + 5, D - 5, z + 4, c, .5, l, taper=(.9, .9)); s.box(x - 4.4, D - 5, z - 3.4, x + 4.4, H - 8, z + 3.4, c, .5, l, taper=(.82, .85)); s.box(x - 4.6, H - 8, z - 3.8, x + 4.6, H, z + 3.8, l, .4)
            for y in range(16, 140, 12): s.box(x - 5.05, y, z - 1.2, x + 5.05, y + 6, z + 1.2, e, 0) if y < 42 or y > 58 else None
        for y1, y2 in ((38, 46), (78, 86), (112, 120), (136, 144)): s.box(x - 3, y1, -Z, x + 3, y2, Z, e if y1 < 60 else c, .3, l)
    x0, x1 = -170, T + 170; s.box(x0, D - .8, -Z, x1, D, Z, "Asphalt", 0)
    for z in (-Z, Z):
        s.box(x0, D, z - .6, x1, D + 1.2, z + .6, l, 0); s.box(x0, D - 9, z - .6, x1, D - 7.8, z + .6, c, 0); n = 41; w = (x1 - x0) / n
        for i in range(n):
            a, b = x0 + w * i, x0 + w * (i + 1); m = (a + b) / 2
            for p, q in ((a, m), (m, b)):
                y1, y2 = (D - 8, D) if p == a else (D, D - 8)
                s.faces([[(p - .5, y1, z), (p + .5, y1, z), (q + .5, y2, z), (q - .5, y2, z)]], c, (0, 0, 1 if z > 0 else -1)); s.faces([[(p - .5, y1, z), (p + .5, y1, z), (q + .5, y2, z), (q - .5, y2, z)]], e, (0, 0, -1 if z > 0 else 1))
        def cable(x): return D + 8 + (H - 2 - D - 8) * ((x - T / 2) / (T / 2)) ** 2 if 0 <= x <= T else D + 2 + (H - 2 - D - 2) * max(0, 1 - (abs(x if x < 0 else x - T)) / 170) ** 1.35
        pts = [(x0 + (x1 - x0) * i / 66, 0, 0) for i in range(67)]; pts = [(x, cable(x), z * 1.15) for x, _, _ in pts]; s.tube(pts, .75, 5, l)
        for i in range(1, 66):
            x, y, zz = pts[i]
            if y > D + 3: s.box(x - .16, D, zz - .16, x + .16, y, zz + .16, l, 0)
    for x in range(-150, -20, 42): s.box(x - 3, -8, -Z, x + 3, D - 9, Z, "Stone", .4) if x < -60 else None
for a in (("IronA", "07", 104, 71, "FarBlue", "FarBlueDeep", ("FarBlueDeep", "FarBlueLight"), 1.7, 5), ("IronB", "09", 84, 72, "FarBlueLight", "FarBlue", ("FarBlue", "FarBlueDeep"), 1.9), ("IronC", "11", 72, 73, "FarWarm", "FarBlue", ("FarBlue", "FarBlueDeep"), 2.1, 3), ("IronD", "03", 60, 74, "FarBlue", "FarBlueLight", ("FarBlueDeep", "FarWarm"), 2.6)): far(model, *a)
S.export()
for f in S.flags:
    if f.startswith("--sheet="): S.sheet(f[8:], 9)
