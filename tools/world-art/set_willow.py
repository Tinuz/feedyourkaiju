# Willow Creek Town: verandas, a shopping street with a clock tower, a red water tower and a river.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from worldkit import *
S = Set("willow"); model = S.model
SLATE = tones("Slate", "SlateMid", "Slate", "SlateSoft", seed=4)

# --- homes: gable to the street, porch on brick piers -------------------------------------------------------
def craftsman(s, wall, roof, shutter="Barn", door="Barn", mirror=1, lit=("Window", "Window", "Glass"), dormer=True, ridge="z"):
    w, d, h, rise = 9, 11, 5.4, 4
    s.box(-w / 2 - .2, 0, -d / 2 - .2, w / 2 + .2, .8, d / 2 + .2, "StoneDeep", .08, "Stone")
    for t, L, off in ((0, w, d / 2), (180, w, d / 2), (90, d, w / 2), (-90, d, w / 2)):
        with s.at(turn=t):
            s.wall(L, h - .8, wall, 0, .5, y=.8, z=off)
            for k in (-1, 1): s.panel(k * L / 2 - (.32 if k > 0 else 0), .8, k * L / 2 + (.32 if k < 0 else 0), h + .1, .1, "Porch", z=off)
            if t: 
                for i in range(3): s.window((i - 1) * L * .3, 1.9, 1.2, 1.7, lit[(i + (t > 0)) % 3], "Porch", "Porch", z=off)
    # upper floor front: twin window with shutters in the gable
    with s.at(turn=90): s.gable(d, w, h, rise, roof, over=.9, trim="Porch", rows=6, cols=6, ends=wall, board=.9)
    z = d / 2
    s.window(-.75, 5.7, 1.15, 1.6, "Window", "Porch", "Porch", z=z); s.window(.75, 5.7, 1.15, 1.6, "Window", "Porch", "Porch", z=z)
    for k in (-1, 1): s.panel(k * 2 - .42, 5.55, k * 2 + .42, 7.45, .16, shutter, z=z)
    for k in (-1, 1): s.faces([[(k * .1, h + rise - .2, z + .92), (k * 1.7, h + rise - 1.65, z + .92), (k * 1.7, h + rise - 2, z + .92), (k * .1, h + rise - .55, z + .92)]], "Porch")
    s.box(-1.6, h + rise - 1.75, z + .7, 1.6, h + rise - 1.5, z + .94, "Porch", 0)
    # porch
    p = 3.2; s.box(-w / 2 - .3, 0, z, w / 2 + .3, .8, z + p, "Timber", .05, "WheatLight"); s.box(-w / 2 - .5, 0, z + p - .1, w / 2 + .5, .72, z + p + .15, "Stone", 0)
    s.faces([[(-w / 2 - .9, 4.55, z), (w / 2 + .9, 4.55, z), (w / 2 + .9, 3.75, z + p + .7), (-w / 2 - .9, 3.75, z + p + .7)]], roof, (0, 1, .2)); s.box(-w / 2 - .9, 3.35, z + p + .5, w / 2 + .9, 3.78, z + p + .72, "Porch", 0)
    for e in (-1, 1): s.faces([[(e * (w / 2 + .9), 3.35, z), (e * (w / 2 + .9), 4.55, z), (e * (w / 2 + .9), 3.78, z + p + .7), (e * (w / 2 + .9), 3.35, z + p + .7)]], "Porch", (e, 0, 0))
    s.faces([[(-w / 2 - .9, 3.4, z), (w / 2 + .9, 3.4, z), (w / 2 + .9, 3.4, z + p + .6), (-w / 2 - .9, 3.4, z + p + .6)]], "PorchShade", (0, -1, 0))
    for x in (-w / 2, -1.5, 1.5, w / 2): s.box(x - .42, .8, z + p - .6, x + .42, 1.9, z + p + .2, "StoneDeep", .05, "StoneLight"); s.box(x - .26, 1.9, z + p - .46, x + .26, 3.5, z + p + .06, "Porch", 0, taper=(.8, .8))
    for a, b in ((-w / 2 + .4, -1.9), (1.9, w / 2 - .4)):
        s.box(a, 1.5, z + p - .26, b, 1.64, z + p - .1, "Porch", 0)
        for i in range(5): x = a + (b - a) * (i + .5) / 5; s.box(x - .06, .8, z + p - .22, x + .06, 1.5, z + p - .12, "Porch", 0)
    for i in range(3): s.box(-1.2, 0, z + p + .1 + i * .45, 1.2, .64 - i * .22, z + p + .55 + i * .45, "Stone", 0)
    s.door(0, 1.3, 2.35, door, "Porch", .8, "Window", z=z); s.window(-2.7, 1.7, 1.5, 1.6, lit[0], "Porch", "Porch", z=z); s.window(2.7, 1.7, 1.5, 1.6, lit[1], "Porch", "Porch", z=z)
    # chimney and side wing
    s.box(mirror * 2.4 - .6, h, -2.6, mirror * 2.4 + .6, h + rise + 1.6, -1.4, "Brick", .06, "BrickLight"); s.box(mirror * 2.4 - .72, h + rise + 1.3, -2.72, mirror * 2.4 + .72, h + rise + 1.6, -1.28, "StoneDeep", 0)
    if dormer:
        with s.at(mirror * -w / 2 * .56, 7, 0, mirror * -90): s.box(-1, -1.4, -1.4, 1, .6, .7, wall, 0); s.window(0, -.9, 1.1, 1.1, "Window", "Porch", None, z=.7); s.gable(2, 2.6, .55, .8, roof, .3, .2, rows=2, cols=2, ends=wall)
def garage(s, x, z, wall, roof, open_=False):
    with s.at(x, 0, z):
        s.box(-3.1, 0, -3, 3.1, .3, 3, "Stone", 0)
        for t, L, off in ((180, 6, 2.8), (90, 5.6, 3), (-90, 5.6, 3)):
            with s.at(turn=t): s.wall(L, 2.9, wall, 0, .5, y=.3, z=off)
        s.wall(6, .7, wall, 0, .4, y=2.5, z=2.8); s.panel(-3, .1, -2.35, 3.2, .1, "Porch", z=2.75); s.panel(2.35, .1, 3, 3.2, .1, "Porch", z=2.75)
        if open_: s.faces([[(-2.35, .3, 2.2), (2.35, .3, 2.2), (2.35, 2.5, 2.2), (-2.35, 2.5, 2.2)]], "Shadow"); s.box(-2.35, 2.3, 1, 2.35, 2.5, 3.2, "PorchShade", 0)
        else:
            for i in range(4): s.panel(-2.35, .15 + i * .59, 2.35, .7 + i * .59, .1, "Porch" if i < 3 else "Porch", z=2.75)
            for i in range(4): s.faces([[(-2 + i * 1.1, 2.02, 2.88), (-1.3 + i * 1.1, 2.02, 2.88), (-1.3 + i * 1.1, 2.4, 2.88), (-2 + i * 1.1, 2.4, 2.88)]], "Glass")
        s.gable(6, 5.6, 3.2, 2, roof, .5, .25, rows=3, cols=4, ends=wall)
@model("HouseBlue", 1, kind="house")
def _(s): craftsman(s, tones("WallBlue", "WallBlue", "WallBlueDeep"), SLATE, "Barn", "Barn")
@model("HouseSage", 2, kind="house")
def _(s): craftsman(s, tones("Sage", "Sage", "SageLight", seed=5), tones("BrickDeep", "BrickBrown", "BrickDeep", seed=5), "Porch", "Rail", -1, ("Glass", "Window", "Glass"))
@model("HouseCream", 3, kind="house")
def _(s): craftsman(s, tones("WallCream", "Porch", "WallCream", seed=6), SLATE, "River", "River", 1, ("Glass", "Glass", "Window"), False)
@model("GarageBlue", 4, kind="shed")
def _(s): garage(s, 0, 0, tones("WallBlue", "WallBlue", "WallBlueDeep"), SLATE)
@model("GarageOpen", 5, kind="shed")
def _(s): garage(s, 0, 0, tones("WallCream", "Porch", seed=6), SLATE, True)
# kit homes in clean paint
HOUSE = {"#54543c": "TimberDeep", "#786054": "Timber", "#a89c84": "PorchShade", "#c0b49c": "Porch", "#181818": "GlassDeep", "#605454": "StoneDeep", "#484848": "Hull", "#9c9c90": "StoneLight"}
def kithouse(s, name, wall, roof, shutter, door, stone=("Stone", "StoneLight"), lit=.35, **k):
    t = dict(HOUSE); t.update({"#908478": wall, "#90786c": wall, "#6c6060": stone, "#78786c": stone, "#603c30": roof, "#483024": roof, "#78543c": roof, "#54603c": shutter, "#9c483c": door})
    t["#789ca8"] = lambda n, c, r: "Window" if math.sin(c.x * 3.1 + c.z * 5.3 + round(c.y / 3) * 2.7) > 1 - 2 * lit else "Glass"
    s.raw(kit("War", name, t, turn=180, flat=3, outside=True, **k))
@model("HouseStone", 6, kind="house")
def _(s): kithouse(s, "Bld_TownHouse_02", "Porch", ("Slate", "Slate", "SlateMid"), "Sage", "Barn")
@model("HouseRose", 7, kind="house")
def _(s): kithouse(s, "Bld_TownHouse_06", "PeachPale", ("BrickDeep", "BrickBrown"), "Porch", "River")

# --- shopping street: the kit's town buildings with clean fronts and own shop windows -----------------------------
def shop(s, name, wall, trim, roof, front, a, b, w, depth, sign, scale=.92, lit=.4):
    slates = roof
    def both(low):      # the roof tiles share colours with the stone trim: a sloping face high up is a tile
        return lambda n, c, r: slates[r.randrange(len(slates))] if .2 < n.y < .96 and c.y > 6 else low
    trim = both(trim)
    t = {"#84786c": wall, "#78786c": wall, "#786054": wall, "#6c6060": trim, "#605454": trim, "#908478": trim, "#908484": trim, "#484848": roof, "#303030": roof, "#3c4848": roof, "#483c30": roof, "#54543c": "TimberDeep", "#6c543c": "BrickBrown", "#786048": "BrickBrown", "#60543c": "BrickBrown", "#786c60": trim, "#a89c84": both("Porch"), "#9c9c90": both("Porch"),
        "#9c483c": front, "#54603c": front, "#546060": "Porch", "#0c0c0c": "GlassDeep", "#789ca8": None, "#242430": "GlassDeep"}
    t = {k: both(v) if isinstance(v, str) else v for k, v in t.items()}
    t["#789ca8"] = lambda n, c, r: "Window" if math.sin(c.x * 2.3 + round(c.y / 3) * 4.7) > 1 - 2 * lit else "Glass"
    bm = kit("War", name, t, scale, turn=0, flat=3, outside=True); z = max(-v.co.y for v in bm.verts if v.co.z < 3); s.raw(bm)
    # a new ground floor in front of the old one
    s.box(-w / 2, 0, z - .2, w / 2, 3.3, z + .7, front, .05); s.box(-w / 2 - .1, 3.3, z - .2, w / 2 + .1, 3.9, z + .95, "Porch", .05)
    n = max(1, round((w - 2) / 2.2)); L = (w - 2) / n
    for i in range(n): x = -w / 2 + .35 + L * (i + .5); s.window(x, .7, L - .5, 2, "Window", "Porch", "Porch", bars=0, z=z + .7)
    s.door(w / 2 - 1.05, 1.15, 2.5, "Hull", "Porch", 0, "Window", z=z + .7)
    s.awning(-.55, 3.35, w - 1.6, 1.9, .75, a, b, z=z + .72)
    s.panel(-w / 2 + .5, 3.42, w / 2 - .5, 3.82, .12, sign, z=z + .95)
@model("ShopRed", 11, kind="shop")
def _(s): shop(s, "Bld_City_Preset_02", "Porch", "StoneLight", ("Slate", "SlateMid"), "Barn", "White", "Barn", 7.4, 1, "Barn")
@model("ShopBlue", 12, kind="shop")
def _(s): shop(s, "Bld_City_Preset_03", "StoneWarm", "Porch", ("Slate", "SlateMid"), "River", "White", "River", 7.4, 1, "River")
@model("ShopGreen", 13, kind="shop")
def _(s): shop(s, "Bld_City_Preset_05", "WallCream", "StoneLight", ("SlateMid", "SlateDeep"), "SageDeep", "White", "Sage", 9.6, 1, "SageDeep")
@model("ShopGold", 14, kind="shop")
def _(s): shop(s, "Bld_City_Preset_06", "BrickLight", "Porch", ("Slate", "SlateMid"), "ClayDeep", "White", "Rail", 5, 1, "Rail")
@model("TownHall", 15, kind="hall")
def _(s):
    t = {"#9c9c90": "Porch", "#c0b49c": "StoneLight", "#908478": "StoneLight", "#90786c": "Porch", "#84786c": "Porch", "#54603c": "Sage", "#78786c": "StoneLight", "#786054": "Porch", "#000000": "GlassDeep", "#54543c": "Timber", "#6c543c": "Timber", "#84603c": "Timber", "#789ca8": "Glass", "#3c60c0": "River"}
    s.raw(kit("War", "Bld_State_Building_01", t, .01, turn=0, flat=3, outside=True))
@model("ClockTower", 16, kind="tower")
def _(s):
    w = 5.2; st = tones("WallCream", "Porch", "StoneWarm", "WallCream", seed=3)
    s.box(-3.3, 0, -3.3, 3.3, 1.2, 3.3, "Stone", .15, "StoneLight")
    for t in range(4):
        with s.at(turn=90 * t):
            s.wall(w, 13.6, st, 1.7, 1.15, y=1.2, z=w / 2, brick=True)
            s.window(0, 4.4, .9, 2.4, "Window" if t % 2 else "Glass", "StoneLight", "StoneLight", z=w / 2); s.window(0, 9, .9, 2.4, "Glass", "StoneLight", "StoneLight", z=w / 2)
            s.wall(5.8, 4.8, st, 1.9, 1.2, y=15.4, z=2.9, brick=True)
            n = 16; r = 1.75; cy = 17.8
            s.faces([[(math.cos(i * tau / n) * (r + .3), cy + math.sin(i * tau / n) * (r + .3), 3.05) for i in range(n)]], "TimberDeep"); s.faces([[(math.cos(i * tau / n) * r, cy + math.sin(i * tau / n) * r, 3.15) for i in range(n)]], "Paper")
            for i in range(12): a = i * tau / 12; s.faces([[(math.cos(a) * 1.35 - .08, cy + math.sin(a) * 1.35 - .08, 3.22), (math.cos(a) * 1.35 + .08, cy + math.sin(a) * 1.35 - .08, 3.22), (math.cos(a) * 1.35 + .08, cy + math.sin(a) * 1.35 + .08, 3.22), (math.cos(a) * 1.35 - .08, cy + math.sin(a) * 1.35 + .08, 3.22)]], "Hull")
            s.faces([[(-.09, cy - .15, 3.26), (.09, cy - .15, 3.26), (.05, cy + 1.2, 3.26), (-.05, cy + 1.2, 3.26)], [(-.1, cy - .1, 3.27), (.05, cy + .1, 3.27), (-.68, cy + .72, 3.27), (-.8, cy + .6, 3.27)]], "Hull")
    s.box(-3, 14.8, -3, 3, 15.4, 3, "StoneLight", .1); s.box(-3.3, 20.2, -3.3, 3.3, 20.8, 3.3, "Porch", .12); s.hip(6.2, 6.2, 20.8, 5.4, SLATE, .3, (.02, .02)); s.cyl(0, 0, 26, 27.6, .1, .06, 6, "Rail"); s.blob(0, 27.7, 0, .28, .28, .28, "Rail", jitter=0)
    s.door(0, 1.5, 2.7, "Barn", "StoneLight", 1.2, "Window", z=w / 2)
@model("WaterTower", 17, kind="tower")
def _(s):
    H = 17
    for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1)): s.loft([[(a * 4 + dx, 0, b * 4 + dz) for dx, dz in ((-.36, -.36), (.36, -.36), (.36, .36), (-.36, .36))], [(a * 2.9 + dx, H, b * 2.9 + dz) for dx, dz in ((-.28, -.28), (.28, -.28), (.28, .28), (-.28, .28))]], tones("Timber", "TimberDeep"))
    for t in range(4):
        with s.at(turn=90 * t):
            for y1, y2 in ((.6, 5.6), (5.8, 11), (11.2, 16.4)):
                f = lambda y: 4 - 1.1 * y / H
                s.box(-f(y2) - .1, y2 - .2, f(y2) - .18, f(y2) + .1, y2 + .2, f(y2) + .18, "Timber", 0)
                for k in (-1, 1): s.faces([[(-k * f(y1) - .16, y1, f(y1) + .05 * k), (-k * f(y1) + .16, y1, f(y1) + .05 * k), (k * f(y2) + .16, y2, f(y2) + .05 * k), (k * f(y2) - .16, y2, f(y2) + .05 * k)]], "TimberDeep"); s.faces([[(-k * f(y1) - .16, y1, f(y1) - .08), (-k * f(y1) + .16, y1, f(y1) - .08), (k * f(y2) + .16, y2, f(y2) - .08), (k * f(y2) - .16, y2, f(y2) - .08)]], "BarkDeep", (0, 0, -1))
    n = 14; s.cyl(0, 0, H, H + .5, 4.8, 4.8, n, "Timber"); s.cyl(0, 0, H + .5, H + 6.8, 4.1, 4.1, n, tones("Barn", "BarnMid", "Barn", "BarnSoft", seed=5), cap=(False, False))
    for y in (H + 2.4, H + 4.8): s.cyl(0, 0, y, y + .22, 4.2, 4.2, n, "BarnDark")
    for i in range(n): a = i * tau / n; s.box(math.cos(a) * 4.65 - .06, H + .5, math.sin(a) * 4.65 - .06, math.cos(a) * 4.65 + .06, H + 1.5, math.sin(a) * 4.65 + .06, "Hull", 0)
    s.lathe(0, 0, [(4.6, H + 6.8), (4.5, H + 7.1), (.4, H + 9.8)], n, tones("SlateLight", "Rim", "SlateSoft")); s.cyl(0, 0, H + 9.8, H + 10.6, .3, .2, 6, "Hull"); s.cyl(0, 0, 0, H, .3, .3, 6, "Steel", cap=(False, False))

# --- river and park -------------------------------------------------------------------------------------------------------
@model("StoneBridge", 21)
def _(s):
    # runs along z, 30 wide between the parapets, 34 long over the water, flat on top for the route
    W, L = 15, 19; st = tones("Stone", "StoneLight", "Stone", "StoneDeep", seed=8)
    s.box(-W, -.9, -L, W, .1, L, "Pavement", 0)
    for k in (-1, 1):
        quads = []; n = 14
        for i in range(n):
            z1, z2 = -L + 2 * L * i / n, -L + 2 * L * (i + 1) / n; f = lambda z: max(-7, -1.7 - 5.2 * (abs(z) / 13) ** 2.4) if abs(z) < 13 else -7
            quads.append([(k * (W + .8), f(z1), z1), (k * (W + .8), f(z2), z2), (k * (W + .8), .1, z2), (k * (W + .8), .1, z1)])
        s.faces(quads, st, (k, 0, 0))
        for i in range(13): a = -1.35 + 2.7 * i / 12; z, y = math.sin(a) * 12.6, -7 + math.cos(a) * 5.6; s.box(k * (W + .8) - .1, y - .5, z - .8, k * (W + .8) + .35, y + .5, z + .8, "StoneLight", 0)
        x1, x2 = sorted((k * W, k * (W + .8))); s.box(x1, 0, -L, x2, 1.2, L, st, 0); s.box(x1 - .12, 1.2, -L, x2 + .12, 1.5, L, "StoneLight", .04)
        for z in (-L, 0, L): s.box(k * (W + .4) - .75, -2, z - .75, k * (W + .4) + .75, 2.1, z + .75, "StoneLight", .08)
    s.faces([[(-W - .8, -1.75, -12.8), (W + .8, -1.75, -12.8), (W + .8, -1.75, 12.8), (-W - .8, -1.75, 12.8)]], "StoneDeep", (0, -1, 0))
@model("Hoop", 22)
def _(s):
    s.cyl(0, 0, 0, 3.1, .09, .08, 6, "Hull"); s.box(-.06, 2.9, 0, .06, 3.05, .6, "Hull", 0); s.box(-.9, 2.8, .6, .9, 4, .7, "White", 0); s.panel(-.4, 3, .4, 3.5, .03, "Barn", z=.7); s.panel(-.32, 3.08, .32, 3.42, .05, "White", z=.7)
    for i in range(8): a, b = i * tau / 8, (i + 1) * tau / 8; s.box(math.cos(a) * .3 - .05, 2.95, 1.06 + math.sin(a) * .3 - .05, math.cos(a) * .3 + .05, 3.03, 1.06 + math.sin(a) * .3 + .05, "Peach", 0)
@model("Bicycle", 23)
def _(s):
    def ringx(z, r):
        n = 10
        for i in range(n):
            a, b = i * tau / n, (i + 1) * tau / n
            s.loft([[(-.04, r + math.sin(a) * q, z + math.cos(a) * q) for q in (r - .07, r)] + [(.04, r + math.sin(a) * q, z + math.cos(a) * q) for q in (r, r - .07)], [(-.04, r + math.sin(b) * q, z + math.cos(b) * q) for q in (r - .07, r)] + [(.04, r + math.sin(b) * q, z + math.cos(b) * q) for q in (r, r - .07)]], "Tire", cap=(False, False))
    ringx(-.58, .4); ringx(.58, .4)
    for a, b in (((0, .4, -.58), (0, .92, -.2)), ((0, .92, -.2), (0, .95, .4)), ((0, .4, -.05), (0, .95, .4)), ((0, .4, -.05), (0, .92, -.2)), ((0, .4, -.58), (0, .4, -.05)), ((0, .4, .58), (0, 1.1, .38))): s.tube([a, b], .045, 5, "Barn")
    s.box(-.08, .94, -.36, .08, 1.02, -.04, "Hull", 0); s.box(-.32, 1.08, .34, .32, 1.14, .4, "Hull", 0)
@model("VegGarden", 24)
def _(s):
    s.box(-3, 0, -2, 3, .35, 2, "Timber", 0); s.box(-2.8, .3, -1.8, 2.8, .4, 1.8, "Soil", 0)
    for i in range(6):
        for j in range(3): s.blob(-2.3 + i * .92, .6, -1.2 + j * 1.2, .34, .3, .34, ("LeafLight", "Sage", "Leaf")[j]); 
        s.blob(-2.3 + i * .92, .82, 1.2, .12, .12, .12, "Barn", jitter=0)
@model("Fountain", 25)
def _(s):
    s.cyl(0, 0, 0, .9, 4.2, 4, 12, "Stone"); s.cyl(0, 0, .9, 1.05, 4.3, 4.3, 12, "StoneLight"); s.cyl(0, 0, 1.0, 1.1, 3.6, 3.6, 12, "RiverLight"); s.cyl(0, 0, 0, 2.6, .5, .35, 8, "StoneLight"); s.cyl(0, 0, 2.4, 2.8, .5, 1.7, 10, "StoneLight"); s.cyl(0, 0, 2.8, 2.9, 1.5, 1.5, 10, "RiverLight"); s.cyl(0, 0, 2.8, 3.9, .22, .06, 6, "Foam")
    for i in range(6): a = i * tau / 6; s.blade((math.cos(a) * .2, 3.7, math.sin(a) * .2), a, 1.6, .16, .3, 1.8, "Foam", segments=3)
@model("Swing", 26)
def _(s):
    for x in (-2, 2):
        for k in (-1, 1): s.tube([(x, 0, k * 1.1), (x, 2.9, 0)], .08, 6, "Barn")
    s.tube([(-2.1, 2.9, 0), (2.1, 2.9, 0)], .09, 6, "Barn")
    for x in (-.9, .9):
        for k in (-.28, .28): s.box(x + k - .02, .75, -.02, x + k + .02, 2.9, .02, "Steel", 0)
        s.box(x - .34, .66, -.16, x + .34, .75, .16, "Rail", 0)
@model("Slide", 27)
def _(s):
    s.loft([[(-.4, 2.2, -1), (.4, 2.2, -1), (.4, 2.3, -1), (-.4, 2.3, -1)], [(-.4, .3, 2), (.4, .3, 2), (.4, .4, 2), (-.4, .4, 2)]], "Rail"); s.box(-.5, 2.1, -1.9, .5, 2.25, -.95, "River", 0)
    for x in (-.45, .45): s.tube([(x, 0, -1.9), (x, 3, -1.9)], .06, 5, "River"); s.tube([(x, 0, -1), (x, 3, -1)], .06, 5, "River")
    s.hip(1.2, 1.2, 3, .8, "Barn", .2)
@model("Boardwalk", 28)
def _(s):
    for i in range(6): s.box(-1.6, .22, -2.4 + i * .8, 1.6, .34, -1.68 + i * .8, pick(s.rng, "Timber", "TimberGrey"), 0)
    for x in (-1.5, 1.5):
        for z in (-2.2, 2.2): s.box(x - .1, -2, z - .1, x + .1, 1.3, z + .1, "TimberDeep", 0)
        s.box(x - .06, 1.1, -2.4, x + .06, 1.22, 2.4, "Timber", 0)
@model("Mailbox", 29)
def _(s): s.box(-.07, 0, -.07, .07, 1.05, .07, "Porch", 0); s.box(-.16, 1.05, -.34, .16, 1.38, .34, "River", .05); s.box(.17, 1.2, -.1, .2, 1.5, .02, "Barn", 0)
@model("FarHouse", 30)
def _(s):
    for x, z, t, c in ((0, 0, 0, "FarBlueLight"), (9, 3, 40, "FarWarm")):
        with s.at(x, 0, z, t): s.box(-3.5, -2, -2.5, 3.5, 3.4, 2.5, c, 0); s.gable(7, 5, 3.4, 2.4, "FarBlueDeep" if x == 0 else "FarBlue", .5, .1, c, 1, 1, c)
S.export()
for f in S.flags:
    if f.startswith("--sheet="): S.sheet(f[8:], 9)
