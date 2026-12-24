# What an attack needs on top of the worlds: people with loose limbs, rubble, flying pieces, pigeons, and trees whose
# crown is separate from the trunk, so the wind can move it.
# blender -b --factory-startup --python set_panic.py -- [names] [--sheet=file.png]
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from worldkit import *
S = Set("panic"); model = S.model

# --- people: 1.7 high. Every limb has its origin in its own joint ----------------------------------------------------
# Joints on the body: hip (.12, .74), knee .38 below, neck 1.27, shoulder (.31, 1.2), elbow .3 below.
def head(s, skin, hair, hat=None, helmet=None, long=False):
    s.box(-.19, 0, -.17, .19, .35, .18, skin, .05)
    if hat or helmet: s.box(-.205, .12, -.2, .205, .33, .02, hair, .03) # the hat covers the rest
    else: s.box(-.21, .17, -.21, .21, .41, .1, hair, .05); s.box(-.21, .31, -.2, .21, .43, .2, hair, .04)
    if long: s.box(-.2, -.12, -.24, .2, .3, -.08, hair, .05)
    for k in (-1, 1): s.faces([[(k * .09 - .032, .14, .186), (k * .09 + .032, .14, .186), (k * .09 + .032, .235, .186), (k * .09 - .032, .235, .186)]], "Ink")
    if hat: s.cyl(0, 0, .32, .36, .43, .41, 8, hat); s.cyl(0, 0, .35, .56, .27, .21, 8, hat)
    if helmet: s.cyl(0, 0, .29, .35, .33, .32, 8, helmet); s.cyl(0, 0, .34, .47, .29, .25, 8, helmet); s.cyl(0, 0, .47, .56, .25, .12, 8, helmet)
def torso(s, top, legs, dress=False, pack=None, vest=None):
    s.box(-.25, -.06, -.14, .25, .1, .15, legs if not dress else top, .03)
    s.box(-.26, .04, -.15, .26, .55, .16, top, .04, taper=(.95, .9))
    if dress: s.loft([[(-.34, -.3, -.25), (.34, -.3, -.25), (.34, -.3, .25), (-.34, -.3, .25)], [(-.25, .14, -.16), (.25, .14, -.16), (.25, .14, .17), (-.25, .14, .17)]], top)
    if pack: s.box(-.2, .08, -.36, .2, .52, -.14, pack, .05)
    if vest: s.box(-.275, .12, -.17, .275, .5, .18, vest, .03); s.box(-.28, .24, -.175, .28, .31, .185, "White", 0)
def arm(s, top, skin, bare=False): s.box(-.075, -.31, -.08, .075, .06, .08, skin if bare else top, .02, taper=(1.12, 1.12))
def fore(s, top, skin, bare=False):
    s.box(-.065, -.2, -.07, .065, .03, .07, skin if bare else top, .015); s.box(-.07, -.33, -.075, .07, -.19, .075, skin, .02)
def thigh(s, legs): s.box(-.1, -.4, -.11, .1, .05, .12, legs, .02)
def shin(s, legs, shoe="Ink"): s.box(-.09, -.28, -.1, .09, .04, .1, legs, .015); s.box(-.1, -.36, -.11, .1, -.25, .2, shoe, .02)
PEOPLE = [
    dict(top="River", legs="Hull"), dict(top="Barn", legs="Slate", hair="ClayDeep", dress=True, long=True), dict(top="White", legs="Hull", pack="Rail"),
    dict(top="Rail", legs="ClayDeep", skin="SkinDeep", bare=True), dict(top="Hull", legs="Hull", hair="Slate"), dict(top="Peach", legs="River", skin="SkinDeep", dress=True, long=True, bare=True),
    dict(top="Sage", legs="ClayDeep", hat="WheatLight"), dict(top="Mint", legs="Slate"), dict(top="Coral" if "Coral" in C else "BridgeLight", legs="SkinDeep", skin="SkinDeep", bare=True, shoe="White"),
    dict(top="SlateLight", legs="Hull", helmet="Rail", vest="Bridge"),
]
for i, a in enumerate(PEOPLE):
    skin, hair, bare = a.get("skin", "Skin"), a.get("hair", "Hair"), a.get("bare", False); legs = skin if a.get("dress") else a["legs"]; n = "P%d_" % (i + 1)
    model(n + "Head", 1)(lambda s, a=a: head(s, skin, hair, a.get("hat"), a.get("helmet"), a.get("long", False)))
    model(n + "Torso", 1)(lambda s, a=a: torso(s, a["top"], a["legs"], a.get("dress", False), a.get("pack"), a.get("vest")))
    model(n + "Arm", 1)(lambda s, a=a: arm(s, a["top"], skin, bare)); model(n + "Fore", 1)(lambda s, a=a: fore(s, a["top"], skin, bare))
    model(n + "Thigh", 1)(lambda s, a=a: thigh(s, legs)); model(n + "Shin", 1)(lambda s, a=a: shin(s, legs, a.get("shoe", "Ink")))
@model("Mouth", 1)
def _(s): s.box(-.06, -.05, -.01, .06, .06, .02, "Ink", .02)

# --- pigeon ------------------------------------------------------------------------------------------------------------
@model("PigeonBody", 1)
def _(s):
    s.loft([[(math.cos(k * tau / 6) * r, y + math.sin(k * tau / 6) * r * .9, z) for k in range(6)] for r, y, z in ((.03, .02, -.42), (.13, 0, -.2), (.17, 0, .05), (.1, .08, .26), (.09, .16, .36), (.02, .14, .47))], lambda n, c: "Paper" if c.y < -.05 else ("Slate" if c.z > .2 else "Rim"))
@model("PigeonWing", 1)
def _(s): s.loft([[(0, -.015, -.16), (0, -.015, .16), (0, .015, .16), (0, .015, -.16)], [(.42, -.01, -.2), (.42, -.01, .12), (.42, .01, .12), (.42, .01, -.2)], [(.74, 0, -.26), (.74, 0, -.12), (.74, .008, -.12), (.74, .008, -.26)]], lambda n, c: "Slate" if c.x > .4 else "Rim")

# --- pieces that fly and pieces that stay ----------------------------------------------------------------------------
STONE = {"#9c9c90": ("Pavement", "PavementDeep", "StoneLight"), "#6c6c60": ("PavementDeep", "StoneDeep", "Rim"), "#483c30": ("SlateMid", "StoneDeep"), "#784830": ("Brick", "BrickLight", "BrickBrown"), "#786054": ("ClayLight", "BrickBrown"), "#3c4848": "SlateLight"}
WOOD = {"*": "Timber", "#786054": ("Timber", "TimberDeep", "ClayLight"), "#3c3024": "TimberDeep", "#b4a890": "Timber"}
def fit(bm, size, high=None):
    """Scales a kit model to a width; high sets the height by itself."""
    lo = [min(v.co[i] for v in bm.verts) for i in range(3)]; hi = [max(v.co[i] for v in bm.verts) for i in range(3)]
    k = size / max(hi[0] - lo[0], hi[1] - lo[1]); q = high / (hi[2] - lo[2]) if high else k
    for v in bm.verts: v.co.x *= k; v.co.y *= k; v.co.z = (v.co.z - lo[2]) * q
    return bm
for name, src, w, h in (("RubbleBig", "Env_Rubble_Pile_Big", 12, 3.4), ("RubbleA", "Env_Rubble_Pile_01", 8, 2.4), ("RubbleB", "Env_Rubble_Pile_02", 7, 2), ("RubbleLow", "Env_Rubble_Pile", 9, 1.6)):
    model(name, 3)(lambda s, src=src, w=w, h=h: s.raw(fit(kit("War", src, STONE, 1, flat=6), w, h)))
def chunk(s, w, h, d, color, edge, n=0):
    """A broken block: a box with torn corners."""
    j = lambda a: a * s.rng.uniform(.72, 1.08)
    ring = lambda y, k: [(-j(w) * k, y + s.rng.uniform(-.1, .1) * h, -j(d) * k), (j(w) * k, y + s.rng.uniform(-.1, .1) * h, -j(d) * k), (j(w) * k, y + s.rng.uniform(-.1, .1) * h, j(d) * k), (-j(w) * k, y + s.rng.uniform(-.1, .1) * h, j(d) * k)]
    s.loft([ring(-h, .9), ring(h, 1)], lambda n, c: edge if abs(n.y) > .7 else color)
@model("ChunkWall", 4)
def _(s): chunk(s, 1.5, 1.1, .3, "WallCream", "StoneDeep"); s.window(0, -.7, 1, 1.2, "Glass", "Porch", None, None, 1, z=.3, d=.08)
@model("ChunkBrick", 5)
def _(s): chunk(s, .9, .6, .6, "Brick", "BrickLight")
@model("ChunkStone", 6)
def _(s): chunk(s, .7, .55, .8, "Pavement", "PavementDeep")
@model("ChunkSlab", 7)
def _(s): chunk(s, 1.7, .2, 1.2, "PavementDeep", "Pavement")
@model("ChunkNova", 8)
def _(s): chunk(s, 1.3, .24, 1, "NovaLight", "NovaBody"); s.box(-1, .26, -.08, 1, .3, .08, "@Charge", 0)
@model("ChunkPlank", 9)
def _(s): s.raw(fit(kit("War", "Prop_Rubble_House_Plank_01", WOOD, 1, flat=2), 2.6))
@model("ChunkRoof", 10)
def _(s): chunk(s, 1.2, .14, .9, "Slate", "SlateLight"); s.box(-1, .16, -.3, 1, .24, -.1, "SlateDeep", 0); s.box(-1, .16, .3, 1, .24, .5, "SlateDeep", 0)
@model("ChunkGlass", 11)
def _(s): s.loft([[(-.4, -.02, -.3), (.35, -.02, -.4), (.1, -.02, .5), (-.3, -.02, .3)], [(-.4, .02, -.3), (.35, .02, -.4), (.1, .02, .5), (-.3, .02, .3)]], "GlassPale")
@model("Wheel", 12)
def _(s):
    for rad, col, a in ((.43, "Tire", .16), (.25, "Chrome", .19)): s.loft([[(e * a, math.cos(i * tau / 10) * rad, math.sin(i * tau / 10) * rad) for i in range(10)] for e in (-1, 1)], col)
@model("Hood", 13)
def _(s): s.box(-.85, -.05, -.6, .85, .05, .6, "Rim", .03)
@model("FlagPole", 14)
def _(s): s.cyl(0, 0, 0, 7, .09, .06, 6, "Chrome"); s.blob(0, 7.1, 0, .16, .16, .16, "Rail", jitter=0)

# A puff of dust or smoke. The game takes the texture off and gives it the colour of the ground.
@model("Puff", 15)
def _(s): s.blob(0, 0, 0, .5, .46, .5, "Paper", jitter=.16)
# A length of cloth for flags and bunting is a plain part; a leaf is one folded blade.
@model("Leaf", 16)
def _(s): s.faces([[(0, 0, -.5), (.2, .06, 0), (0, 0, .5)], [(0, 0, -.5), (0, 0, .5), (-.2, .06, 0)]], "LeafLight")

# --- trees in two pieces: the same trees as in the other sets, cut at the crown --------------------------------------
BARK = {"Bark", "BarkDeep", "TimberDeep", "ClayLight", "Timber"}
def split(name, seed, build):
    for piece, keep in (("Trunk", True), ("Crown", False)):
        def run(s, keep=keep):
            build(s); names = {INDEX[k]: k for k in C}
            bmesh.ops.delete(s.bm, geom=[f for f in s.bm.faces if (names[f[s.layer]] in BARK) != keep], context="FACES")
        model("%s_%s" % (name, piece), seed)(run)
split("TreeOak", 1, lambda s: tree(s, "Tree_Round_01", 10.5, wide=1.12)); split("TreeRound", 2, lambda s: tree(s, "Tree_Round_04", 9)); split("TreeWide", 3, lambda s: tree(s, "Tree_Round_02", 9.5, wide=1.05))
split("TreeBig", 4, lambda s: tree(s, "Tree_Round_05", 14, wide=1.15)); split("TreeTall", 5, lambda s: tree(s, "Tree_Round_03", 11))
def palm(src, h, wide=1.15):
    def build(s):
        p = leaves(s.rng, "LeafSun", "LeafLight", "Leaf", "LeafDeep", "Canopy"); q = lambda n, c, r: p(n, c); bark = ("Bark", "TimberDeep", "BarkDeep"); light = ("ClayLight", "Timber")
        bm = kit("Pirates", src, {"#54783c": q, "#60843c": q, "#546c30": q, "#546030": q, "#60603c": q, "#545430": bark, "#60543c": bark, "#786048": light, "#907854": light, "#908478": light, "#543c30": bark, "#483c24": bark}, 1, flat=0)
        top = max(v.co.z for v in bm.verts); k = h / top
        for v in bm.verts: v.co.x *= k * wide; v.co.y *= k * wide; v.co.z *= k
        s.raw(bm)
    return build
split("PalmA", 1, palm("Env_PalmTree_02", 11.5, 1.25)); split("PalmB", 2, palm("Env_PalmTree_01", 10, 1.2)); split("PalmC", 3, palm("Env_PalmTree_03", 9.5)); split("PalmTall", 4, palm("Env_PalmTree_Tall_01", 14, 1.5))
S.export()
for f in S.flags:
    if f.startswith("--sheet="): S.sheet(f[8:], 14)
