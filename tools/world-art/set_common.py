# Parts that every attack world shares, so the same lamp, car and person set the scale everywhere.
# blender -b --factory-startup --python set_common.py -- [names] [--sheet=file.png]
import os, sys, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from worldkit import *
import kitpeople as kp, kitcars as kc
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

# --- vehicles from the Synty kits: about 4.7 long, the same car in every world ---------------------------------------
CARS = {
    "CarWhite": dict(file="Car_Medium_01", length=4.7, body="White", deep="Rim"), "CarBlue": dict(file="Car_Medium_01", length=4.7, body="River", deep="Hull"),
    "CarRed": dict(file="Muscle_01", length=4.8, body="Barn", deep="BarnDark", wheels=.84, slim=.5, cut=1.62), "CarGreen": dict(file="Van_01", length=4.6, body="Sage", roof="Porch", deep="SageDeep"),
    "Taxi": dict(file="Car_Medium_01", length=4.7, body="Rail", deep="Hull"), "Pickup": dict(file="Pickup_Small_01", length=4.9, body="Rail", deep="Hull"),
    "Van": dict(file="IceCream_01", length=5.6, body="White", deep="Peach", leave=("Top_",), fill=((-1, .8, -2.4, 1, 2.6, 1.6),)),
    "Truck": dict(file="BigRig_01", length=9.6, body="River", slim=.6, more=(("BigRig_DumpTray_01", (-8.3, 0, 0), "Ceramic"),)),
    "Bus": dict(file="Prison_Bus_01", length=9.6, body="Rail", deep="Hull", roof="Ceramic", slim=.7, fill=((-1.36, 1, -3.7, 1.36, 3.3, 2.3),)),
}
for i, (name, a) in enumerate(CARS.items()):
    def build(s, name=name, a=a):
        kc.vehicle(s, **a)
        if name == "Taxi": s.box(-.42, 1.84, -.62, .42, 2.12, -.3, "White", .05)
    model(name, 31 + i)(build)

# --- people from the City kit: 1.7 high, arms at their sides. In an attack the loose-limbed ones take over -----------
for i, a in enumerate((*kp.STREET[:7], kp.STREET[7])):
    def build(s, a=a, small=.72 if i == 7 else 1):
        kp.piece(s, a["who"], ["Torso", "Head", "Arm_L", "Arm_R", "Fore_L", "Fore_R", "Thigh_L", "Thigh_R", "Shin_L", "Shin_R"], pivot="Root", scale=small, **kp.args(a, "table", "hair", "hairtone", "skirt", "beard"))
        with s.at(0, 1.376 * small, -.023 * small, scale=small): kp.headwear(s, a, .34)
    model("Person%d" % (i + 1), 40 + i)(build)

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
@model("ShieldCore", 67)
def _(s):
    # The generator that keeps a landmark under a shield: a lit coil between four masts, on a slab. A target of the raids.
    s.box(-5, 0, -5, 5, .5, 5, "Stone", .12, "StoneLight"); s.box(-4.3, .5, -4.3, 4.3, .72, 4.3, "Hull", .06, "HullLight")
    s.cyl(0, 0, .7, 2.2, 2.9, 2.5, 8, tones("Steel", "HullLight"), turn=22.5); s.cyl(0, 0, 2.2, 2.6, 2.7, 2.7, 8, "Rail", turn=22.5)
    s.cyl(0, 0, 2.6, 9.4, 1.05, 1.05, 8, "@Charge", turn=22.5)
    for y in (3.5, 5.1, 6.7, 8.3): s.cyl(0, 0, y, y + .6, 1.75, 1.75, 8, "HullLight", turn=22.5)
    s.cyl(0, 0, 9.4, 10.2, 2.1, 1.7, 8, "Steel", turn=22.5); s.cyl(0, 0, 10.2, 12.9, .3, .12, 6, "Rim"); s.blob(0, 12.7, 0, .5, .5, .5, "@Charge", jitter=0)
    for a in range(4):
        with s.at(turn=45 + a * 90):
            s.box(-.7, .6, 4.1, .7, 1.7, 5.5, "Slate", .08, "SlateLight"); s.box(-.38, 1.7, 4.45, .38, 8.2, 5.15, "Hull", .05, "HullLight", taper=(.8, .8)); s.box(-.62, 8.2, 4.2, .62, 9.1, 5.4, "Rail", .06)
            s.tube([(0, 8.7, 4.4), (0, 9.6, 3), (0, 9.8, 1.7)], .14, 5, "Tire"); s.tube([(.3, .75, 4.2), (.5, .82, 3.4), (.2, .95, 2.7)], .16, 5, "Tire")
    for x, z, t in ((-2.6, 4.3, 0), (4.3, 2.4, 90)):
        with s.at(x, .7, z, t): s.box(-.9, 0, -.45, .9, 1.7, .45, "Rail", .06, "RailDeep"); s.box(-.6, .5, .45, .6, 1.3, .52, "Ink", 0)
S.export()
for f in S.flags:
    if f.startswith("--sheet="): S.sheet(f[8:], 10)
