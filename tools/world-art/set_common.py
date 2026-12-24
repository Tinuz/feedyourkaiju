# Parts that every attack world shares, so the same lamp, car and person set the scale everywhere.
# blender -b --factory-startup --python set_common.py -- [names] [--sheet=file.png]
import os, sys, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from worldkit import *
S = Set("common"); model = S.model

@model("TreeOak", 1)
def _(s): tree(s, "Tree_Round_01", 10.5, wide=1.12)
@model("TreeRound", 2)
def _(s): tree(s, "Tree_Round_04", 9)
@model("TreeWide", 3)
def _(s): tree(s, "Tree_Round_02", 9.5, wide=1.05)
@model("TreeBig", 4)
def _(s): tree(s, "Tree_Round_05", 14, wide=1.15)
@model("TreeTall", 5)
def _(s): tree(s, "Tree_Round_03", 11)
@model("Cypress", 6)
def _(s): tree(s, "Tree_PolyPine_01", 11, leaves(s.rng, "Leaf", "LeafDeep", "LeafDeep", "Canopy", "Canopy"), wide=.8, split=.16)
@model("Grove", 7)
def _(s):
    # a group for hills in the distance: three crowns, no detail below them
    p = leaves(s.rng, "LeafLight", "Leaf", "Leaf", "LeafDeep", "Canopy")
    for x, z, r, h in ((0, 0, 4.2, 5), (5, 1.5, 3.4, 4), (-4.6, 2, 3.2, 3.6), (1.5, 4.4, 2.8, 3.1)):
        s.cyl(x, z, 0, h * .7, .5, .4, 5, "Bark", cap=(False, False))
        s.blob(x, h + r * .35, z, r, r * .82, r, p, jitter=.16)
@model("BushRound", 8)
def _(s):
    p = leaves(s.rng)
    bm = kit("City", "Gen_Env_Bush_01", {"*": "Leaf", "#48543c": lambda n, c, r: p(n, c), "#546048": lambda n, c, r: p(n, c)}, .82, flat=0); s.raw(bm)
@model("BushTall", 9)
def _(s):
    p = leaves(s.rng, "LeafLight", "LeafSoft", "Leaf")
    bm = kit("City", "Gen_Env_Bush_02", {"#48543c": lambda n, c, r: p(n, c)}, 1, flat=0); s.raw(bm)
@model("Hedge", 10)
def _(s):
    p = leaves(s.rng, "LeafSoft", "Leaf", "LeafDeep", "Canopy", "Canopy")
    s.raw(kit("War", "Env_Hedge_01", {"#545430": lambda n, c, r: p(n, c)}, 1.1, stretch=(1, 1.2, 1), turn=90, flat=0))
def bloom(name, colors, seed):
    @model(name, seed)
    def _(s):
        p = leaves(s.rng, "LeafLight", "Leaf", "LeafDeep")
        for x, z, r in ((-.75, 0, .75), (.6, .2, .8), (0, -.4, .7)): s.blob(x, .45, z, r, .62, r, p)
        s.flowers(0, .78, 0, 1.25, 13, colors, size=.27)
bloom("FlowersLilac", ("Lab", "Lilac", "Lab", "Bloom"), 11)
bloom("FlowersWarm", ("Bloom", "Rose", "Peach"), 12)
bloom("FlowersGold", ("Rail", "Wheat", "Peach"), 13)
@model("Planter", 14)
def _(s):
    s.box(-1.5, 0, -.8, 1.5, .75, .8, "Stone", .1, "StoneLight", taper=(1.05, 1.08)); s.box(-1.35, .7, -.68, 1.35, .8, .68, "Soil", 0)
    p = leaves(s.rng, "LeafLight", "LeafSoft", "Leaf")
    for x in (-.85, 0, .85): s.blob(x, 1, 0, .68, .5, .6, p)
    s.flowers(0, 1.22, 0, 1.15, 14, ("Lab", "Lilac", "Lab"), size=.24)
@model("Tuft", 15)
def _(s):
    for i in range(7): s.blade((s.rng.uniform(-.35, .35), 0, s.rng.uniform(-.35, .35)), i * tau / 7, .55, .1, .7, .2, pick(s.rng, "LeafLight", "LeafSun", "Leaf"), segments=2)

@model("Pebbles", 16)
def _(s):
    for i in range(5):
        a = i * 1.3; s.blob(math.cos(a) * .8, .1, math.sin(a) * .7, .34 - i * .04, .24, .3, pick(s.rng, "Stone", "RockSun", "StoneLight"), jitter=.2)
# --- rocks, clouds, hills ----------------------------------------------------------------
def stones(name, src, size, seed, k="nature", moss=False):
    @model(name, seed)
    def _(s):
        p = rock(s.rng, ("LeafSoft", "Leaf", "RockSun") if moss else ("RockSun", "RockSun", "Stone"))
        bm = kit(k, src, {"*": lambda n, c, r: p(n, c), "#3c4848": lambda n, c, r: p(n, c)}, 1, flat=0)
        q = size / max(v.co.z for v in bm.verts)
        for v in bm.verts: v.co *= q
        s.raw(bm)
stones("Boulder", "Rock_Boulder_01", 2.6, 21); stones("RockPile", "Rock_Pile_01", 3, 22); stones("Crag", "Rock_Cluster_Large_01", 14, 23, moss=True); stones("Cliff", "Gen_Env_Cliff_01", 18, 24, "City", True)
@model("Cloud", 25)
def _(s):
    def p(n, c, r): return "Cloud" if n.y > -.1 else pick(r, "CloudShade", "CloudShade", "Haze")
    s.raw(kit("City", "Gen_Env_Cloud_01", {"*": p, "#ffffff": p, "#242424": p}, 1, stretch=(1, 1.25, 1.2), flat=0))
@model("Gull", 26)
def _(s):
    s.loft([[(-.12, 0, -.7), (.12, 0, -.7), (.1, .14, -.7), (-.1, .14, -.7)], [(-.16, -.05, 0), (.16, -.05, 0), (.13, .2, 0), (-.13, .2, 0)], [(-.05, .02, .8), (.05, .02, .8), (.04, .08, .8), (-.04, .08, .8)]], "White")
    for k in (-1, 1):
        s.faces([[(k * .12, .1, -.3), (k * .12, .1, .3), (k * 1, .5, .22), (k * 1, .5, -.2)], [(k * 1, .5, -.2), (k * 1, .5, .22), (k * 2, .28, .3)]], "White", (0, 1, 0)); s.faces([[(k * .12, .06, -.3), (k * .12, .06, .3), (k * 1, .46, .22), (k * 1, .46, -.2)], [(k * 1, .46, -.2), (k * 1, .46, .22), (k * 2, .24, .3)]], "Mist", (0, -1, 0))

@model("HillFar", 27)
def _(s):
    p = leaves(s.rng, "FarGreen", "FarGreen", "FarGreenDeep", "FarGreenDeep", "FarGreenDeep")
    s.raw(kit("City", "Gen_Env_Hill_01", {"*": lambda n, c, r: p(n, c), "#48543c": lambda n, c, r: p(n, c)}, 1, flat=0, stretch=(1, 1.15, 1)))
@model("Waterfall", 28)
def _(s):
    prof = [(0, 21, -2), (0, 20.6, 1.4), (0, 17, 2.4), (0, 9, 3), (0, 1, 3.6), (0, .2, 6)]
    n = 6; w = 3.4
    for (_, y1, z1), (_, y2, z2) in zip(prof, prof[1:]):
        for i in range(n):
            a, b = -w + 2 * w * i / n, -w + 2 * w * (i + 1) / n
            s.faces([[(a, y1, z1), (b, y1, z1), (b, y2, z2), (a, y2, z2)]], pick(s.rng, "Foam", "GlassPale", "Lagoon", "LagoonLight"), (0, .5, 1))
    for i in range(9): s.blob(-w + i * .85, .5, 5.2 + s.rng.random(), 1, .8, .9, pick(s.rng, "Foam", "White"))
    s.cyl(0, 10, -.3, .25, 11, 10, 11, lambda n, c: "Lagoon" if n.y > .5 else "RockLight")

# --- vehicles: 4.6 long, the same car in every world ------------------------------------------
def wheel(s, x, z, r=.42, w=.32):
    part = bmesh.new(); n = 10
    for rad, col, a in ((r, "Tire", w / 2), (r * .58, "Chrome", w / 2 + .03)):
        ring = [[(x + e * a, r + math.cos(i * tau / n) * rad, z + math.sin(i * tau / n) * rad) for i in range(n)] for e in (-1, 1)]
        s.loft(ring, col)
    part.free()
def car(s, body, deep, roof=None, length=4.6, width=2, taxi=False, bed=False, high=1.05):
    L, W = length / 2, width / 2; roof = roof or body
    s.loft([[(-W, .34, -L), (W, .34, -L), (W, .34, L), (-W, .34, L)], [(-W, .62, -L), (W, .62, -L), (W, .62, L), (-W, .62, L)], [(-W * .97, .98, -L * .985), (W * .97, .98, -L * .985), (W * .97, .92, L * .97), (-W * .97, .92, L * .97)]], lambda n, c: deep if c.y < .5 or n.y < -.5 else body)
    front, back = (.42, -.72) if not bed else (.36, -.12)
    y1, y2 = .94, .94 + .74 * high
    f1, f2, b1, b2 = L * front, L * (front - .26), L * back, L * (back + (.2 if not bed else .04))
    s.loft([[(-W * .9, y1, b1), (W * .9, y1, b1), (W * .9, y1, f1), (-W * .9, y1, f1)], [(-W * .74, y2, b2), (W * .74, y2, b2), (W * .74, y2, f2), (-W * .74, y2, f2)]], lambda n, c: roof if n.y > .8 else "Glass")
    for k in (-1, 1):   # pillars and roof edge
        for z1, z2 in ((f1, f2), (b1, b2), ((f1 + b1) / 2, (f2 + b2) / 2)):
            s.loft([[(k * W * .9 - .06, y1, z1 - .07), (k * W * .9 + .06, y1, z1 - .07), (k * W * .9 + .06, y1, z1 + .07), (k * W * .9 - .06, y1, z1 + .07)], [(k * W * .74 - .06, y2, z2 - .07), (k * W * .74 + .06, y2, z2 - .07), (k * W * .74 + .06, y2, z2 + .07), (k * W * .74 - .06, y2, z2 + .07)]], roof, cap=(False, False))
        s.panel(k * W * .62 - .2, .62, k * W * .62 + .2, .82, .04, "WheatLight", z=L - .01)
        with s.at(turn=180): s.panel(k * W * .66 - .2, .62, k * W * .66 + .2, .82, .04, "Danger", z=L - .01)
    s.box(-W * .74, y2 - .04, b2, W * .74, y2 + .06, f2, roof, 0)
    for z in (-L, L): s.box(-W * .98, .34, z - .1, W * .98, .54, z + .1, "Chrome" if not bed else "Hull", .04)
    s.faces([[(-W * .36, .6, L + .02), (W * .36, .6, L + .02), (W * .36, .82, L + .02), (-W * .36, .82, L + .02)]], "Hull")
    if bed:
        s.box(-W * .82, .985, -L * .94, W * .82, 1.0, b1 - .06, "Shadow", 0)
        for k in (-1, 1): s.box(k * W * .93 - .08, .9, -L * .97, k * W * .93 + .08, 1.28, b1, body, 0)
        s.box(-W * .97, .9, -L * .985, W * .97, 1.28, -L * .94, body, 0)
    if taxi: s.box(-.42, y2 + .06, (b2 + f2) / 2 - .16, .42, y2 + .34, (b2 + f2) / 2 + .16, "White", .05); s.faces([[(k * W * 1.005, .66, L * .5), (k * W * 1.005, .66, -L * .5), (k * W * 1.005, .78, -L * .5), (k * W * 1.005, .78, L * .5)] for k in (1,)], "Ink", (1, 0, 0)); s.faces([[(-W * 1.005, .66, L * .5), (-W * 1.005, .66, -L * .5), (-W * 1.005, .78, -L * .5), (-W * 1.005, .78, L * .5)]], "Ink", (-1, 0, 0))
    for k in (-1, 1):
        for z in (-L * .62, L * .62): wheel(s, k * W * .9, z, .43 if not bed else .5)
@model("CarWhite", 31)
def _(s): car(s, "White", "Rim")
@model("CarBlue", 32)
def _(s): car(s, "River", "Hull")
@model("CarRed", 33)
def _(s): car(s, "Barn", "BarnDark")
@model("CarGreen", 34)
def _(s): car(s, "Sage", "SageDeep", "Porch")
@model("Taxi", 35)
def _(s): car(s, "Rail", "RailDeep", taxi=True)
@model("Pickup", 36)
def _(s): car(s, "Rail", "Hull", length=5, width=2.1, bed=True, high=1.12)
def box_truck(s, cab, load, length, stripe=None):
    L = length / 2
    s.box(-1.05, .5, -L, 1.05, .8, L, "Hull", 0)
    s.loft([[(-1.1, .55, L - 2.2), (1.1, .55, L - 2.2), (1.1, .55, L), (-1.1, .55, L)], [(-1.1, 1.5, L - 2.2), (1.1, 1.5, L - 2.2), (1.1, 1.5, L), (-1.1, 1.5, L)], [(-1, 2.6, L - 2.2), (1, 2.6, L - 2.2), (1, 2.6, L - .7), (-1, 2.6, L - .7)]], lambda n, c: "Glass" if c.y > 1.5 and abs(n.y) < .7 and n.z > -.5 else cab)
    s.box(-1.2, .85, -L, 1.2, 3.5, L - 2.4, load, .1)
    if stripe: s.box(-1.23, 1.5, -L + .4, 1.23, 2, L - 2.9, stripe, 0)
    for k in (-1, 1):
        for z in (-L + 1.3, L - 1.1): wheel(s, k * 1, z, .55, .4)
        s.panel(k * .75 - .2, .75, k * .75 + .2, 1, .04, "WheatLight", z=L)
@model("Van", 37)
def _(s): box_truck(s, "White", "White", 6.4, "Peach")
@model("Truck", 38)
def _(s): box_truck(s, "River", "Ceramic", 10, "River")
@model("Bus", 39)
def _(s):
    L = 5.2
    s.loft([[(-1.25, .45, -L), (1.25, .45, -L), (1.25, .45, L), (-1.25, .45, L)], [(-1.25, 3, -L), (1.25, 3, -L), (1.25, 3, L), (-1.25, 3, L)], [(-1.05, 3.25, -L + .15), (1.05, 3.25, -L + .15), (1.05, 3.25, L - .15), (-1.05, 3.25, L - .15)]], "Ceramic")
    s.box(-1.28, .5, -L - .03, 1.28, .95, L + .03, "Hull", 0); s.box(-1.29, .95, -L - .04, 1.29, 1.2, L + .04, "Rail", 0)
    for t in (90, -90):
        with s.at(turn=t):
            for i in range(6): s.window(-L + 1.2 + i * 1.56, 1.5, 1.35, 1.15, "GlassDeep", None, None, None, 0, z=1.26, d=.02)
    s.window(0, 1.3, 2.1, 1.35, "Glass", None, None, None, 0, z=L, d=.02); s.panel(-.8, 2.72, .8, 3, .06, "Build", z=L)
    with s.at(turn=180): s.window(0, 1.6, 1.9, 1, "GlassDeep", None, None, None, 0, z=L, d=.02)
    s.box(-.8, 3.2, -2.6, .8, 3.5, -.6, "PavementDeep", .08); s.box(-.7, 3.2, .8, .7, 3.42, 2.4, "PavementDeep", .08)
    for k in (-1, 1):
        s.panel(k * .85 - .18, .68, k * .85 + .18, .88, .05, "WheatLight", z=L + .03)
        for z in (-3.2, 3.3): wheel(s, k * 1.12, z, .55, .36)

# --- people: 1.7 high ----------------------------------------------------------------------------
def person(s, top, legs, skin="Skin", hair="Hair", hat=None, pack=None, dress=False, bag=None, small=1):
    with s.at(scale=small):
        for k in (-1, 1):
            s.box(k * .13 - .1, 0, -.1, k * .13 + .1, .72, .12, legs, 0); s.box(k * .13 - .1, 0, -.1, k * .13 + .1, .1, .2, "Ink", 0)
            with s.at(k * .34, 1.22, 0, 0, 1, 0): s.box(-.075, -.52, -.08, .075, .04, .09, top, 0, taper=(1.15, 1.15)); s.box(-.07, -.64, -.07, .07, -.52, .08, skin, 0)
        s.box(-.26, .7, -.15, .26, 1.27, .16, top, .04, taper=(.95, .9))
        if dress: s.loft([[(-.36, .42, -.26), (.36, .42, -.26), (.36, .42, .26), (-.36, .42, .26)], [(-.25, .86, -.16), (.25, .86, -.16), (.25, .86, .17), (-.25, .86, .17)]], top)
        s.box(-.19, 1.27, -.17, .19, 1.62, .18, skin, .05); s.box(-.21, 1.44, -.21, .21, 1.68, .1, hair, .05); s.box(-.21, 1.58, -.2, .21, 1.7, .2, hair, .04)
        for k in (-1, 1): s.faces([[(k * .09 - .03, 1.42, .19), (k * .09 + .03, 1.42, .19), (k * .09 + .03, 1.5, .19), (k * .09 - .03, 1.5, .19)]], "Ink")
        if hat: s.cyl(0, 0, 1.62, 1.66, .36, .36, 8, hat); s.cyl(0, 0, 1.64, 1.84, .22, .18, 8, hat)
        if pack: s.box(-.2, .8, -.36, .2, 1.24, -.14, pack, .05)
        if bag: s.box(.34, .3, -.16, .46, .58, .18, bag, 0)
for i, a in enumerate((dict(top="River", legs="Hull"), dict(top="Barn", legs="Slate", hair="ClayDeep", dress=True), dict(top="White", legs="Hull", pack="Rail"), dict(top="Rail", legs="ClayDeep", skin="SkinDeep"), dict(top="Hull", legs="Hull", bag="ClayDeep"), dict(top="Peach", legs="River", skin="SkinDeep", dress=True), dict(top="Sage", legs="ClayDeep", hat="WheatLight"), dict(top="Mint", legs="Slate", small=.72))):
    model("Person%d" % (i + 1), 40 + i)(lambda s, a=a: person(s, **a))

# --- street furniture ----------------------------------------------------------------------------
@model("Lamp", 51)
def _(s):
    s.raw(kit("War", "Prop_LightPost_City_01", {"#3c4848": "Hull", "#9c9c90": "Window"}, 1.38, flat=0))
    s.box(-.26, 5.12, -.26, .26, 5.52, .26, "Window", .04)
@model("LampTall", 52)
def _(s):
    s.cyl(0, 0, 0, .8, .32, .2, 8, "Hull"); s.cyl(0, 0, .8, 6.6, .13, .09, 6, "Hull")
    for k in (-1, 1): s.box(min(0, k * 1.15), 6.3, -.06, max(0, k * 1.15), 6.42, .06, "Hull", 0); s.blob(k * 1.15, 6, 0, .36, .4, .36, "WheatLight", jitter=0)
    s.box(.16, 3.5, -.03, 1.15, 5.5, .03, "Rose", 0); s.box(.13, 5.5, -.05, 1.2, 5.6, .05, "Hull", 0)
@model("Bench", 53)
def _(s):
    for y, z1, z2 in ((.5, -.3, -.02), (.5, .06, .34)): s.box(-1.1, y, z1, 1.1, y + .1, z2, "Timber", 0)
    s.box(-1.1, .72, -.42, 1.1, 1.1, -.34, "Timber", 0)
    for k in (-.8, .8): s.box(k - .07, 0, -.4, k + .07, .5, .34, "Hull", 0); s.box(k - .07, .5, -.42, k + .07, 1.1, -.34, "Hull", 0)
@model("Bin", 54)
def _(s): s.cyl(0, 0, 0, .95, .28, .34, 8, "SageDeep"); s.cyl(0, 0, .95, 1.08, .38, .3, 8, "Hull")
@model("BusStop", 55)
def _(s):
    s.box(-2.2, 0, -.9, 2.2, .1, .9, "PavementDeep", 0)
    for x in (-2, 2): s.box(x - .07, 0, -.8, x + .07, 2.7, -.66, "Hull", 0)
    s.box(-2, .5, -.78, 2, 2.4, -.7, "GlassSky", 0); s.box(-2.3, 2.7, -1, 2.3, 2.88, .9, "Rail", .05, "WheatLight"); s.box(-1.6, .55, -.62, 1.2, .67, -.2, "Timber", 0)
    s.cyl(2.7, .5, 0, 3.4, .07, .07, 6, "Hull"); s.box(2.4, 2.5, .44, 3, 3.3, .56, "River", 0); s.panel(2.5, 2.75, 2.9, 3.1, .04, "White", z=.56)
@model("TrafficLight", 56)
def _(s):
    s.cyl(0, 0, 0, 5.6, .14, .1, 6, "Hull"); s.box(-3, 5.3, -.07, 0, 5.44, .07, "Hull", 0)
    for x in (-2.8, 0): 
        s.box(x - .2, 4.2, .05, x + .2, 5.3, .35, "Ink", .04)
        for y, c in ((4.95, "Danger"), (4.62, "Rail"), (4.29, "Safe")): s.panel(x - .11, y, x + .11, y + .22, .04, c, z=.35)
@model("Table", 57)
def _(s):
    s.cyl(0, 0, .72, .8, .6, .6, 8, "White"); s.cyl(0, 0, 0, .72, .08, .06, 6, "Hull", cap=(False, False))
    for a in (0, 2.1, 4.2):
        x, z = math.cos(a) * .95, math.sin(a) * .95
        s.box(x - .22, .42, z - .22, x + .22, .5, z + .22, "Timber", 0); s.box(x - .18, 0, z - .18, x + .18, .42, z + .18, "ClayDeep", 0, taper=(.9, .9)); s.box(x * 1.24 - .2, .5, z * 1.24 - .06, x * 1.24 + .2, .98, z * 1.24 + .06, "Timber", 0, turn=pi / 2 - a)
def parasol(name, a, b, seed):
    @model(name, seed)
    def _(s):
        s.cyl(0, 0, 0, 2.7, .05, .05, 6, "White", cap=(False, False)); n = 8
        for i in range(n):
            t, u = i * tau / n, (i + 1) * tau / n; r = 1.55
            c = a if i % 2 else b
            s.faces([[(0, 2.9, 0), (math.cos(t) * r, 2.2, math.sin(t) * r), (math.cos(u) * r, 2.2, math.sin(u) * r)]], c, (math.cos(t), 1.5, math.sin(t))); s.faces([[(0, 2.82, 0), (math.cos(t) * r, 2.12, math.sin(t) * r), (math.cos(u) * r, 2.12, math.sin(u) * r)]], c, (0, -1, 0))
            s.faces([[(math.cos(t) * r, 1.98, math.sin(t) * r), (math.cos(u) * r, 1.98, math.sin(u) * r), (math.cos(u) * r, 2.2, math.sin(u) * r), (math.cos(t) * r, 2.2, math.sin(t) * r)]], c, (math.cos(t), 0, math.sin(t)))
parasol("ParasolRose", "White", "Rose", 58); parasol("ParasolGold", "White", "Feed" if False else "Rail", 59); parasol("ParasolMint", "White", "Mint", 60)
@model("CratePile", 61)
def _(s): s.raw(kit("War", "Prop_Crate_Pile_01", {"#54543c": "Timber", "#483c30": "ClayDeep"}, .8))
@model("Barrel", 62)
def _(s): s.raw(kit("City", "Gen_Prop_Barrel_Wood_01", {"#60543c": "Timber", "#48483c": "ClayDeep", "#3c4848": "Steel"}, 1, flat=6))
@model("PowerPole", 63)
def _(s): s.raw(kit("War", "Prop_PowerPole_01", {"#786054": "TimberDeep", "#3c4848": "Hull"}, 1, flat=6))
@model("PicketFence", 64)
def _(s):
    for i in range(6): s.box(-2.35 + i * .8, .12, -.05, -2 + i * .8, 1.15, .05, "White", 0); s.loft([[(-2.35 + i * .8, 1.15, -.05), (-2 + i * .8, 1.15, -.05), (-2 + i * .8, 1.15, .05), (-2.35 + i * .8, 1.15, .05)], [(-2.18 + i * .8, 1.36, -.05), (-2.17 + i * .8, 1.36, -.05), (-2.17 + i * .8, 1.36, .05), (-2.18 + i * .8, 1.36, .05)]], "White", cap=(False, False))
    for y in (.38, .84): s.box(-2.4, y, -.11, 2.4, y + .12, -.05, "Paper", 0)
@model("FenceRail", 65)
def _(s):
    s.raw(kit("War", "Prop_Fence_01", {"#786054": ("Timber", "TimberDeep", "Clay")}, 1.25, turn=90, stretch=(1, 1, 1.52), flat=0))
@model("RadioMast", 66)
def _(s):
    s.raw(kit("War", "Prop_Radio_Tower_01", {"#3c4848": ("Barn", "Ceramic")}, .02, flat=0))
S.export()
for f in S.flags:
    if f.startswith("--sheet="): S.sheet(f[8:], 10)
