# What an attack needs on top of the worlds: people with loose limbs, rubble, flying pieces, pigeons, and trees whose
# crown is separate from the trunk, so the wind can move it.
# blender -b --factory-startup --python set_panic.py -- [names] [--sheet=file.png]
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from worldkit import *
import kitpeople as kp
S = Set("panic"); model = S.model

# --- people: 1.7 high, from the City kit. Every limb has its origin in its own joint -----------------------------------
# Joints on the body are those of the kit's skeleton (see kitpeople): Figure.luau and Dolls.luau hold the same numbers.
for i, a in enumerate(kp.STREET):
    n = "P%d_" % (i + 1)
    for limb, slim in (("Head", None), ("Torso", None), ("Arm", None), ("Fore", .45), ("Thigh", None), ("Shin", .8)):
        def build(s, a=a, limb=limb, slim=slim):
            kp.piece(s, a["who"], [limb], slim=slim, **kp.args(a, "table", "hair", "hairtone", "skirt", "beard"))
            if limb == "Head": kp.headwear(s, a, .34)
        model(n + limb, 1)(build)
# The researchers of the island stand next to the player, so they keep every detail and the size of an avatar.
for n, a in kp.LAB.items():
    for part, limbs in (("Body", ["Torso", "Thigh_L", "Thigh_R", "Shin_L", "Shin_R"]), ("Head", ["Head"]), ("Arm", ["Arm", "Fore"])):
        model(n + "_" + part, 1)(lambda s, a=a, limbs=limbs: kp.piece(s, a["who"], limbs, scale=3.1, **kp.args(a, "table", "hair", "hairtone", "beard")))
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
    if f.startswith("--people="): kp.parade(S, f[9:])
