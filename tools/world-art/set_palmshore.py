# Palmshore City: rounded deco fronts, hotels, a shopping street of kit town houses, beach, pier and Ferris wheel.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from worldkit import *
from deco import *
S = Set("palmshore"); model = S.model

# --- palms: kit trunks and crowns in three greens ----------------------------------------------------------------
def palm(name, src, h, seed, wide=1.15):
    @model(name, seed)
    def _(s):
        p = leaves(s.rng, "LeafSun", "LeafLight", "Leaf", "LeafDeep", "Canopy"); q = lambda n, c, r: p(n, c); bark = ("Bark", "TimberDeep", "BarkDeep"); light = ("ClayLight", "Timber")
        bm = kit("Pirates", src, {"#54783c": q, "#60843c": q, "#546c30": q, "#546030": q, "#60603c": q, "#545430": bark, "#60543c": bark, "#786048": light, "#907854": light, "#908478": light, "#543c30": bark, "#483c24": bark}, 1, flat=0)
        top = max(v.co.z for v in bm.verts); k = h / top
        for v in bm.verts: v.co.x *= k * wide; v.co.y *= k * wide; v.co.z *= k
        s.raw(bm)
palm("PalmA", "Env_PalmTree_02", 11.5, 1, 1.25); palm("PalmB", "Env_PalmTree_01", 10, 2, 1.2); palm("PalmC", "Env_PalmTree_03", 9.5, 3); palm("PalmTall", "Env_PalmTree_Tall_01", 14, 4, 1.5)
@model("Fern", 5)
def _(s):
    p = leaves(s.rng, "LeafSun", "LeafLight", "Leaf"); s.raw(kit("NatureBiomes_TropicalJungle", "Env_Fern_01", {"*": lambda n, c, r: p(n, c)}, 1.1, flat=0))
@model("Bougain", 6)
def _(s): bougain(s, [(math.cos(i * 1.3) * .8, .7 + (i % 3) * .5, math.sin(i * 1.3) * .7) for i in range(7)], .8)
@model("MedianBed", 7)
def _(s):
    # flower bed for the middle of the boulevard, 7 long
    s.box(-2, 0, -3.5, 2, .5, 3.5, "Ceramic", .1, "White"); s.box(-1.75, .45, -3.25, 1.75, .56, 3.25, "Soil", 0)
    p = leaves(s.rng, "LeafSun", "LeafLight", "Leaf")
    for i in range(8): s.blob((-1, 1)[i % 2] * .8, .9, -2.8 + i * .8, .85, .7, .8, p)
    s.flowers(0, 1.05, -1.6, 1.5, 9, ("Bloom", "Rose", "Lab"), size=.3); s.flowers(0, 1.05, 1.6, 1.5, 9, ("Bloom", "Peach", "Lab"), size=.3)

# --- deco fronts ---------------------------------------------------------------------------------------------------
def ground(s, w, d, r, which, h=3.9, frame="Rail", glass=None, cx=0, cz=0):
    glass = glass or lights(s.rng, .5); k = dict(which=which, cx=cx, cz=cz)
    s.prism(R(w, d, r, .1, **k), 0, .5, "StoneDeep"); g = R(w, d, r, -.3, bay=2.2, **k)
    s.loft([[(x, .5, z) for x, z in g], [(x, h, z) for x, z in g]], glass, cap=(False, False))
    for x, z in g:
        if z > cz - d / 2 + 1: s.box(x - .16, .5, z - .16, x + .16, h, z + .16, frame, 0)
@model("DecoMint", 11, kind="hotel")
def _(s):
    w, d, r, k = 17, 15, 5, (1, 0, 0, 0); mint = tones("Mint", "Mint", "MintLight", seed=8)
    ground(s, w, d, r, k); s.prism(R(w, d, r, 1.7, which=k), 3.9, 4.35, "White"); s.prism(R(w, d, r, 1.5, which=k), 4.35, 4.8, "Mint"); s.prism(R(w, d, r, 1.15, which=k), 4.8, 5.05, "White")
    ribbon(s, w, d, r, 5.05, 4.3, "MintLight", lights(s.rng, .3), k, sill=.9, head=.8, mull="White")
    for y in (9.35, 10.05): s.prism(R(w, d, r, .4, which=k), y, y + .35, "White"); s.prism(R(w, d, r, .1, which=k), y + .35, y + .7, "Mint")
    s.prism(R(w, d, r, -.4, which=k), 10.7, 10.85, "PavementLight")
    for i, (hw, h, c) in enumerate(((3.7, 17, "MintDeep"), (2.8, 18.8, "Mint"), (1.9, 20.4, "MintLight"), (1, 21.8, "White"))): fin(s, hw, h, -1 + i, d / 2 + .3 + i * .55, c, x=-w / 2 + 4)
    for x in (-2.8, -1.9, 1.9, 2.8): s.box(-w / 2 + 4 + x - .12, 5.2, d / 2 + .8, -w / 2 + 4 + x + .12, 14.6, d / 2 + 1.35, "White", 0)
    s.box(-w / 2 + 2.6, .4, d / 2 + 1.9, -w / 2 + 5.4, 3.6, d / 2 + 2.05, "Window", 0); s.box(-w / 2 + 2.3, .3, d / 2 + 1.7, -w / 2 + 5.7, 3.85, d / 2 + 1.98, "Rail", 0)
    bougain(s, [(w / 2 - 1.5 - i * .7, 10.8 + (i % 2) * .3, d / 2 - 4 + (i % 3) * .7) for i in range(6)], .7); aircon(s, 3, 10.8, -3)
@model("DecoPeach", 12, kind="hotel")
def _(s):
    w, d, k = 16, 14, (0, 1, 0, 0); r = 3.5
    ground(s, w, d, r, k, 3.6, "White"); s.prism(R(w, d, r, 0, which=k), 3.6, 9.6, tones("PeachPale", "Ceramic", "PeachPale", seed=3))
    for y in (3.6, 9.2): s.prism(R(w, d, r, .3, which=k), y, y + .45, "White")
    # arched window over the awning
    q = 4.1; x0 = -1.5; n = 12; arc = [(x0 + math.cos(i * pi / n) * q, 4.7 + math.sin(i * pi / n) * q * .92) for i in range(n + 1)]
    fin(s, q + .5, 2 * q * .92 + .3 - q * .95, d / 2 - .1, d / 2 + .22, "White", x=x0, y=4.4) if False else None
    for i in range(n): a, b = arc[i], arc[i + 1]; s.faces([[(a[0], 4.7, d / 2 + .3), (b[0], 4.7, d / 2 + .3), (b[0], b[1], d / 2 + .3), (a[0], a[1], d / 2 + .3)]], pick(s.rng, "Glass", "GlassSky", "River", "Glass", "Window"))
    for i in range(n): a, b = arc[i], arc[i + 1]; o = lambda p: (x0 + (p[0] - x0) * 1.12, 4.7 + (p[1] - 4.7) * 1.12); s.loft([[(a[0], a[1], d / 2), (o(a)[0], o(a)[1], d / 2), (o(a)[0], o(a)[1], d / 2 + .5), (a[0], a[1], d / 2 + .5)], [(b[0], b[1], d / 2), (o(b)[0], o(b)[1], d / 2), (o(b)[0], o(b)[1], d / 2 + .5), (b[0], b[1], d / 2 + .5)]], "White", cap=(False, False))
    s.box(x0 - q - .5, 4.4, d / 2, x0 + q + .5, 4.75, d / 2 + .6, "White", 0)
    for i in (-2, -1, 0, 1, 2): x = x0 + i * 1.35; t = math.sqrt(max(0, 1 - (i * 1.35 / q) ** 2)) * q * .92; s.box(x - .07, 4.7, d / 2 + .3, x + .07, 4.7 + t, d / 2 + .42, "White", 0)
    s.box(x0 - q * .9, 6.3, d / 2 + .3, x0 + q * .9, 6.42, d / 2 + .42, "White", 0)
    s.awning(-1.6, 3.7, 11.6, 2.7, 1, "White", "Rose", 11, z=d / 2 + .3)
    for x in (5.4,): s.window(x, 5.4, 1.6, 2.4, "Glass", "White", "White", z=d / 2)
    facade(s, d - 2, 4.4, 1, 4.6, "PeachPale", lights(s.rng, .3), bays=4, z=w / 2, turn=90)
    s.prism(R(w, d, r, -.2, which=k), 9.65, 9.75, "PavementLight"); s.box(-w / 2 + .5, 9.7, -d / 2 + .4, 1, 13, 1, "MintLight", .1); s.box(-w / 2 + .2, 13, -d / 2 + .1, 1.3, 13.4, 1.3, "White", .05); s.window(-3, 10.7, 3.6, 1.6, "Window", "White", None, z=1)
    bougain(s, [(w / 2 - .6 - (i % 4) * .8, 9.6 - (i // 3) * .75, d / 2 + .1 - (i % 2) * .5) for i in range(17)], .85); garden(s, 2, -5, 7, 3, 9.7, 5)
def shop2(s, w, d, wall, trim, a, b, crown="fin", lit=.35, door=1, up=3):
    ground(s, w, d, 0, (0, 0, 0, 0), 3.3, trim); s.box(-w / 2, 3.3, -d / 2, w / 2, 8, d / 2, wall, 0)
    s.panel(-w / 2 - .15, 3.3, w / 2 + .15, 4, .35, trim, z=d / 2); s.panel(-w / 2 - .15, 7.6, w / 2 + .15, 8.2, .35, trim, z=d / 2)
    for i in range(up): s.window((i - (up - 1) / 2) * w / up, 5, 1.7, 1.9, "Window" if (i + up) % 3 == 0 else "Glass", "White", "White", z=d / 2)
    facade(s, d - 1, 4, 1, 3.8, wall, lights(s.rng, lit), bays=3, z=w / 2, turn=90); facade(s, d - 1, 4, 1, 3.8, wall, lights(s.rng, lit), bays=3, z=w / 2, turn=-90)
    s.awning(0, 3.45, w - .8, 2.3, .85, a, b, z=d / 2 + .1)
    if crown == "fin":
        for i, (hw, h) in enumerate(((2.4, 3), (1.6, 3.9), (.8, 4.7))): fin(s, hw, h, d / 2 - .8 + i * .3, d / 2 + .4 + i * .25, (trim, wall if isinstance(wall, str) else "White", "White")[i], y=7.6)
    elif crown == "step":
        for x, h in ((0, 1.9), (-2.2, 1.1), (2.2, 1.1)): s.box(x - 1.15, 8.1, d / 2 - .5, x + 1.15, 8.1 + h, d / 2 + .3, wall, 0); s.box(x - 1.3, 8.1 + h, d / 2 - .6, x + 1.3, 8.4 + h, d / 2 + .45, trim, 0)
    else: garden(s, -w / 2 + 1, -d / 2 + 1, w / 2 - 1, d / 2 - 1.2, 8, 7)
    s.box(-w / 2 + .3, 8, -d / 2 + .3, w / 2 - .3, 8.08, d / 2 - .5, "PavementLight", 0)
@model("ShopMint", 13, kind="shop")
def _(s): shop2(s, 11, 11, "MintLight", "White", "White", "Mint")
@model("ShopPeach", 14, kind="shop")
def _(s): shop2(s, 12, 11, "PeachLight", "White", "White", "PeachDeep", "step"); aircon(s, -2, 8.1, -2)
@model("ShopLilac", 15, kind="shop")
def _(s): shop2(s, 10, 11, "LilacLight", "White", "White", "Lilac", "garden")
@model("ShopCream", 16, kind="shop")
def _(s): shop2(s, 13, 12, "Ceramic", "Peach", "White", "Barn", "fin", up=4)

# --- hotels -----------------------------------------------------------------------------------------------------------
@model("HotelLilac", 21, kind="hotel")
def _(s):
    w, d, f, h = 20, 15, 6, 3.5; ground(s, w, d, 0, (0, 0, 0, 0), 4, "White"); s.box(-w / 2 - 1.2, 4, -d / 2, w / 2 + 1.2, 4.5, d / 2 + 2, "White", .08); s.box(-w / 2 - 1, 4.5, -d / 2, w / 2 + 1, 4.8, d / 2 + 1.8, "Lilac", 0)
    lil = tones("Lilac", "Lilac", "LilacLight", seed=5); g = lights(s.rng, .3)
    facade(s, w, 4.5, f, h, lil, g, bays=6, z=d / 2, course="LilacDeep"); facade(s, w, 4.5, f, h, lil, g, bays=5, z=d / 2, turn=180, bars=0)
    for t in (90, -90): facade(s, d, 4.5, f, h, lil, g, bays=4, z=w / 2, turn=t, course="LilacDeep")
    top = 4.5 + f * h; s.box(-w / 2 - .5, top, -d / 2 - .5, w / 2 + .5, top + .9, d / 2 + .5, "White", .1)
    for x in (-w / 2 - .1, w / 2 + .1, -3.4, 3.4): s.box(x - .5, 4.5, d / 2 - .2, x + .5, top + 1.6, d / 2 + .55, "White", 0)
    for y in range(1, f): s.box(-3, 4.5 + y * h - .2, d / 2, 3, 4.5 + y * h + .75, d / 2 + 1.5, "LilacDeep", .05, "White")
    garden(s, -w / 2 + 1.4, 1, w / 2 - 1.4, d / 2 - .8, top + .9, 10, ("Bloom", "Lab")); s.box(-5, top, -6, 5, top + 4.2, 0, lil, .1); s.box(-5.4, top + 4.2, -6.4, 5.4, top + 4.7, .4, "White", 0); sign(s, "HOTEL", -w / 2 + 1.8, 18.6, 1.9, "Bloom", "White", z=d / 2 + 1.1)
def round_hotel(s, w, d, r, floors, fh, a, b, glass, k=(1, 1, 0, 0), word=None, ink="White", board="PeachDeep", out=.9, base="White", core=True, bay=3):
    ground(s, w, d, r, k, 4.2, base); s.prism(R(w, d, r, 1.6, which=k), 4.2, 4.75, "White"); y = 4.75
    for i in range(floors): ribbon(s, w, d, r, y, fh, a if i % 2 == 0 else b, glass, k, bay=bay, sill=1.05, head=.35, out=out, n=5); y += fh
    s.prism(R(w, d, r, out + .2, which=k), y, y + .5, "White"); s.prism(R(w, d, r, out - .3, which=k), y + .5, y + 1.3, a)
    if core:
        for i, (hw, h, c) in enumerate(((2.6, 6.5, a), (1.8, 8, b), (.9, 9.4, "White"))): fin(s, hw, h + y, -1, d / 2 + 1.2 + i * .45, c, x=0)
        s.box(-1.4, .4, d / 2 + 2.05, 1.4, 3.4, d / 2 + 2.25, "Window", 0)
    s.prism(R(w * .55, d * .5, r * .6, 0, which=k, cz=-1.5), y + 1.2, y + 4.4, lights(s.rng, .45, "Window", b if isinstance(b, str) else "White")); s.prism(R(w * .55, d * .5, r * .6, .5, which=k, cz=-1.5), y + 4.4, y + 4.8, "White")
    if word: text(s, word, 0, y + 5.2 if core else y + 1.15, 1.6 if core else .9, ink, z=d / 2 + 2.12 if core else d / 2 + out, down=core)
    return y
@model("HotelPeach", 22, kind="hotel")
def _(s): round_hotel(s, 19, 15, 5.5, 8, 3.4, "Peach", "White", lights(s.rng, .25, also=("GlassSky",)), word="PALM", ink="PeachDeep")
@model("HotelAqua", 23, kind="hotel")
def _(s): round_hotel(s, 16, 16, 7, 10, 3.4, "White", "MintLight", lights(s.rng, .22, also=("GlassSky", "River")), (1, 1, 1, 1), core=False)
@model("HotelCream", 24, kind="hotel")
def _(s):
    w, d, h = 16, 14, 3.4; top = round_hotel(s, w, d, 0, 11, h, "WallCream", "Ceramic", lights(s.rng, .3), (0, 0, 0, 0), core=False, out=.35); sign(s, "HOTEL", w / 2 - 1.5, 26, 2.2, "River", "White", z=d / 2 + 1.1)
    for x in (-w / 2 + 1.2, w / 2 - 3.4): s.box(x - 1, 4.5, d / 2 - .3, x + 1, top + 2.4, d / 2 + .8, "PeachLight", .06)
# kit blocks for the second row
@model("BlockPeach", 25, kind="hotel")
def _(s): tower(s, "05", "PeachLight", "White", rooms(.25), 1.45, (1, 1.25, 1.15)); aircon(s, 2, 20.5, -1) if False else None
@model("BlockLilac", 26, kind="hotel")
def _(s): tower(s, "09", "LilacLight", "White", rooms(.25), 1.25, (1, 1.15, 1.2))
@model("BlockMint", 27, kind="hotel")
def _(s): tower(s, "11", "White", "MintLight", rooms(.25), 1.5, (1, 1.1, 1.3))
@model("BlockCream", 28, kind="hotel")
def _(s): tower(s, "03", "WallCream", "PeachPale", rooms(.3), 1.5, (1, 1.2, 1.2))

# --- shopping street: stacked kit town houses -----------------------------------------------------------------------------
def cuba(s, wall, trim, door, deep, stack, x=0, back=8, k=1.16, roof=None, z=0):
    glass = lambda n, c, r: pick(r, "Glass", "Window", "Glass")
    t = {"#cc9054": wall, "#cc9060": wall, "#cc9c78": wall, "#cca884": wall, "#ccb490": wall, "#ccb49c": wall, "#a89078": trim, "#b49c84": trim, "#909084": "White", "#84786c": trim, "#a8a8a8": "White", "#786c6c": "White", "#543018": "ClayDeep", "#603c24": "ClayDeep", "#181818": glass, "#303030": glass, "#6c4830": "Timber", "#84603c": "Timber", "#786c54": "Timber", "#54483c": "TimberDeep", "#484848": "Hull", "#3c6c3c": door, "#305430": deep, "#486048": door, "#9c4830": door, "#783c24": deep}
    y = 0; w = 0
    for name in stack:
        bm = kit("Pirates", "Bld_Cuba_" + name, t, k, flat=4, outside=True); q = max(v.co.y for v in bm.verts); h = max(v.co.z for v in bm.verts); w = max(w, max(v.co.x for v in bm.verts) - min(v.co.x for v in bm.verts))
        bmesh.ops.translate(bm, verts=bm.verts[:], vec=(x, -q - z, y)); s.raw(bm); y += h - .06
    s.box(x - w / 2 + .08, 0, z - back, x + w / 2 - .08, y - .1, z + .1, wall, 0)
    if roof:
        p = lambda n, c, r: pick(r, *roof)
        bm = kit("Pirates", "Bld_Cuba_Roof_01", {"#90786c": wall, "#9c6c48": p, "#b48460": p, "#84603c": p, "#6c4830": p}, 1, flat=3); hx = max(v.co.x for v in bm.verts); hy = max(v.co.y for v in bm.verts)
        for v in bm.verts: v.co.x *= (w / 2 + .3) / hx; v.co.y = v.co.y * (back / 2 + 2.6) / hy + (back / 2 - 2.4); v.co.z = v.co.z * 1.5 + y - .12
        s.raw(bm)
    else: s.box(x - w / 2 - .2, y - .1, z - back - .2, x + w / 2 + .2, y + .35, z + 5.4, trim, .05); s.box(x - w / 2 + .4, y + .3, z - back + .4, x + w / 2 - .4, y + .42, z + 4.8, "PavementLight", 0)
    return w, y
@model("CubaMint", 31, kind="shop")
def _(s):
    w, y = cuba(s, "Mint", "White", "Barn", "BarnDeep", ("Room_Long_04", "Room_Long_03", "Room_Long_02")); s.awning(0, 3.5, w - 1, 1.9, .7, "White", "Barn", 9, z=5.35)
@model("CubaPeach", 32, kind="shop")
def _(s):
    w, y = cuba(s, "Peach", "White", "MintDeep", "River", ("Room_Long_01", "Room_Long_02"), roof=("PeachDeep", "BrickLight", "PeachDeep"))
    for x in (-2.4, 0, 2.4): s.window(x, .7, 1.7, 2, "Window", "White", "White", bars=0, z=4.8)
    s.awning(0, 3.35, w - .8, 2, .75, "White", "MintDeep", 9, z=5)
@model("CubaLilac", 33, kind="shop")
def _(s):
    cuba(s, "Lilac", "White", "Rail", "RailDeep", ("Room_05", "Room_07", "Room_06"), -2.4); cuba(s, "LilacLight", "White", "Rail", "RailDeep", ("Room_04", "Room_02"), 2.45, z=.1, roof=("LilacDeep", "LilacDeep", "Slate")); s.awning(-2.4, 3.3, 4, 1.7, .6, "White", "Bloom", 5, z=5.4)
@model("CubaCream", 34, kind="shop")
def _(s):
    w, y = cuba(s, "WallCream", "White", "River", "Ocean", ("Room_Long_04", "Room_Long_05", "Room_Long_03"), roof=("PeachDeep", "BrickLight", "PeachDeep")); s.awning(0, 3.5, w - 1, 1.9, .7, "White", "River", 9, z=5.35)
@model("CubaTower", 35, kind="tower")
def _(s):
    t = {"#cc9054": "PeachPale", "#cc9c78": "PeachPale", "#ccb49c": "PeachPale", "#cc9c6c": "PeachPale", "#cc9060": "PeachPale", "#909084": "White", "#543018": ("PeachDeep", "Brick"), "#603c24": "Clay", "#181818": "GlassDeep"}
    s.raw(kit("Pirates", "Bld_Cuba_Hall_Tower_01", t, 1.35, stretch=(1.25, 1, 1.25), flat=4, outside=True))
@model("CubaHall", 36, kind="hall")
def _(s):
    t = {"#cc9054": "PeachPale", "#cc9c78": "PeachPale", "#ccb49c": "PeachPale", "#cc9c6c": "PeachPale", "#cc9060": "PeachPale", "#cca890": "PeachPale", "#909084": "White", "#543018": "Barn", "#603c24": "BarnDeep", "#181818": "GlassDeep"}
    bm = kit("Pirates", "Bld_Cuba_Hall_Front_01", t, 1.6, flat=4, outside=True); s.raw(bm); s.box(-6.5, 0, -14, 6.5, 6.6, -1.4, "PeachPale", 0); s.gable(12.9, 14, 6.5, 2.6, tones("ClayLight", "PeachDeep", "Clay", seed=4), .5, trim="White", rows=5, cols=5) if False else s.box(-6.8, 6.6, -14.3, 6.8, 7.2, -1.2, "White", .05)
@model("Pergola", 37)
def _(s): s.raw(kit("Pirates", "Bld_Cuba_Sunshade_01", {"#605448": "Porch", "#486c30": ("Bloom", "Leaf", "LeafLight"), "#549048": ("Rose", "Bloom", "LeafSun")}, 1.15, flat=3))

# --- beach, promenade, pier --------------------------------------------------------------------------------------------------
@model("Railing", 41)
def _(s):
    # 4 long, seen from the promenade
    for x in (-1.98,): s.box(x - .16, 0, -.16, x + .16, 1.3, .16, "Timber", .03, "WheatLight")
    for y in (.55, 1): s.box(-2, y, -.07, 2, y + .16, .07, "TimberGrey", 0)
@model("PierDeck", 42)
def _(s):
    # 12 long along z, 15 wide, deck at y = 0
    for i in range(12): s.box(-7.5, -.3, -6 + i, 7.5, 0, -5.06 + i, pick(s.rng, "TimberGrey", "Timber", "ClayLight"), 0)
    for x in (-6, 0, 6):
        s.box(x - .3, -1, -6, x + .3, -.3, 6, "TimberDeep", 0)
        for z in (-3, 3): s.box(x - .35, -11, z - .35, x + .35, -1, z + .35, "TimberDeep", 0, taper=(.8, .8))
    for k in (-1, 1):
        for z in (-5.9, -2, 2): s.box(k * 7.3 - .1, 0, z - .1, k * 7.3 + .1, 1.2, z + .1, "White", 0)
        for y in (.5, 1.1): s.box(k * 7.3 - .06, y, -6, k * 7.3 + .06, y + .12, 6, "White", 0)
@model("PierGate", 43)
def _(s):
    for k in (-1, 1): s.box(k * 8 - 1, 0, -1, k * 8 + 1, 9.6, 1, "MintLight", .1, "White"); s.box(k * 8 - 1.2, 9.6, -1.2, k * 8 + 1.2, 10.1, 1.2, "White", 0); s.cyl(k * 8, 0, 10.1, 12.6, .9, .1, 8, "PeachDeep")
    s.box(-7.2, 7, -.45, 7.2, 9.8, .45, "PeachDeep", .08, "White")
    for t in (0, 180):
        with s.at(turn=t): text(s, "PIER", 0, 9.4, 2, "White", z=.46)
    n = 10
    for i in range(n): a, b = -7.2 + 14.4 * i / n, -7.2 + 14.4 * (i + 1) / n; h = lambda x: 9.8 + 1.5 * (1 - (x / 7.2) ** 2); s.faces([[(a, 9.8, .3), (b, 9.8, .3), (b, h(b), .3), (a, h(a), .3)]], "MintLight"); s.faces([[(a, 9.8, -.3), (b, 9.8, -.3), (b, h(b), -.3), (a, h(a), -.3)]], "MintLight", (0, 0, -1)); s.box(a, h((a + b) / 2) - .12, -.35, b, h((a + b) / 2) + .12, .35, "White", 0)
@model("Pavilion", 44, kind="kiosk")
def _(s): s.box(-6, 0, -6, 6, .5, 6, "Ceramic", .1, "White"); s.raw(kit("Pirates", "Bld_Mansion_Tower_01", {"#cccccc": "White", "#543c3c": ("PeachDeep", "Peach")}, 2.1, at=(0, .4, 0), flat=8, outside=True))
@model("Kiosk", 45, kind="kiosk")
def _(s):
    s.box(-2, 0, -1.6, 2, 1.1, 1.6, "MintLight", .08, "White"); s.box(-2, 1.1, -1.6, 2, 2.9, -1.3, "White", 0); s.box(-1.7, 1.1, -1.2, 1.7, 1.9, -.9, "Window", 0)
    for x in (-1.9, 1.9):
        for z in (-1.5, 1.5): s.box(x - .09, 1.1, z - .09, x + .09, 3, z + .09, "White", 0)
    s.awning(0, 3.9, 5, 2.4, 1, "White", "Peach", 6, z=0); 
    with s.at(turn=180): s.awning(0, 3.9, 5, 2.4, 1, "White", "Peach", 6, z=0)
    s.cyl(0, 0, 4, 5, .3, .5, 7, "WheatLight"); s.blob(0, 5.3, 0, .62, .6, .62, "Bloom", jitter=.04)
@model("LifeTower", 46, kind="kiosk")
def _(s):
    for x in (-1.6, 1.6):
        for z in (-1.4, 1.4): s.box(x - .13, 0, z - .13, x + .13, 2.6, z + .13, "Porch", 0)
    s.box(-2.4, 2.5, -2, 2.4, 2.75, 3, "WheatLight", 0); s.box(-1.7, 2.75, -1.8, 1.7, 5, 1, "PeachDeep", .05); s.window(0, 3.5, 1.9, 1, "Glass", "White", None, z=1)
    for t in (90, -90):
        with s.at(turn=t): s.window(0, 3.5, 1.3, .9, "Glass", "White", None, z=1.7)
    s.box(-2.3, 5, -2.3, 2.3, 5.25, 2, "White", .05, "WheatLight"); s.box(-.06, 5.2, -1.6, .06, 7.6, -1.48, "White", 0); s.faces([[(.06, 6.6, -1.54), (1.3, 6.8, -1.54), (1.3, 7.5, -1.54), (.06, 7.5, -1.54)]], "Danger"); s.faces([[(.06, 6.6, -1.56), (1.3, 6.8, -1.56), (1.3, 7.5, -1.56), (.06, 7.5, -1.56)]], "Danger", (0, 0, -1))
    s.loft([[(-.7, 0, 5.4), (.7, 0, 5.4), (.7, .15, 5.4), (-.7, .15, 5.4)], [(-.7, 2.55, 3), (.7, 2.55, 3), (.7, 2.7, 3), (-.7, 2.7, 3)]], "Porch")
    for x in (-2.3, 2.3): s.box(x - .06, 2.75, 1.1, x + .06, 3.6, 3, "White", 0)
@model("Lounger", 47)
def _(s):
    s.box(-.38, .28, -.95, .38, .36, .45, "White", 0); s.loft([[(-.38, .28, -.95), (.38, .28, -.95), (.38, .38, -.95), (-.38, .38, -.95)], [(-.38, .85, -1.5), (.38, .85, -1.5), (.38, .93, -1.44), (-.38, .93, -1.44)]], "White"); s.box(-.34, .36, -.9, .34, .43, .4, pick(s.rng, "Lagoon", "Peach"), 0)
    for x in (-.32, .32):
        for z in (-.8, .3): s.box(x - .04, 0, z - .04, x + .04, .28, z + .04, "Rim", 0)
@model("BeachSpot", 48)
def _(s):
    for x, c in ((-1, "Peach"), (1, "Lagoon")): s.box(x - .4, 0, -.9, x + .4, .05, .9, c, 0); s.box(x - .4, .05, -.9, x + .4, .06, -.55, "White", 0)
    s.box(.1, 0, 1.2, .5, .34, 1.5, "River", .03, "White"); s.blob(-1.6, .24, 1.3, .24, .24, .24, lambda n, c: "White" if c.x > -1.6 else "Barn", jitter=0)
@model("SurfRack", 49)
def _(s):
    for i, c in enumerate(("Lagoon", "Rail", "Bloom", "White")):
        x = -1.2 + i * .8; s.loft([[(x - .05, .1, .2), (x + .05, .1, .2), (x + .05, .1, .28), (x - .05, .1, .28)], [(x - .3, .9, .12), (x + .3, .9, .12), (x + .3, .9, .2), (x - .3, .9, .2)], [(x - .3, 1.9, 0), (x + .3, 1.9, 0), (x + .3, 1.9, .08), (x - .3, 1.9, .08)], [(x - .04, 2.7, -.1), (x + .04, 2.7, -.1), (x + .04, 2.7, -.02), (x - .04, 2.7, -.02)]], c)
    s.box(-1.7, 1.2, -.2, 1.7, 1.34, -.06, "Timber", 0)
    for x in (-1.6, 1.6): s.box(x - .07, 0, -.2, x + .07, 1.5, -.06, "TimberDeep", 0)
@model("VolleyNet", 50)
def _(s):
    for x in (-4, 4): s.cyl(x, 0, 0, 2.7, .08, .07, 6, "Rail")
    s.box(-4, 2.5, -.03, 4, 2.62, .03, "White", 0)
    for i in range(1, 9): s.box(-4 + i * .89 - .02, 1.6, -.015, -4 + i * .89 + .02, 2.5, .015, "White", 0)
    for y in (1.6, 1.9, 2.2): s.box(-4, y, -.015, 4, y + .04, .015, "White", 0)
@model("Speedboat", 51)
def _(s):
    def ring(z, w, y0, y1): return [(-w * .55, y0, z), (w * .55, y0, z), (w, y1, z), (-w, y1, z)]
    s.loft([ring(-3.6, 1.15, -.35, .75), ring(-1, 1.25, -.35, .8), ring(1.4, 1.1, -.25, .92), ring(3, .6, .1, 1.05), ring(4, .06, .75, 1.15)], lambda n, c: "White" if n.y > .6 else ("River" if c.y > .25 else "Hull")); s.box(-.95, .8, -3, .95, .9, 0, "ClayLight", 0)
    s.loft([[(-1.05, .88, .1), (1.05, .88, .1), (1.02, .92, 1.4), (-1.02, .92, 1.4)], [(-.85, 1.5, -.1), (.85, 1.5, -.1), (.82, 1.5, .1), (-.82, 1.5, .1)]], "GlassSky"); s.box(-.8, .88, -2.6, .8, 1.35, -2, "Ceramic", .05); s.box(-.75, .88, -1, -.15, 1.5, -.5, "Ceramic", .05); s.box(-.4, .4, -4.1, .4, 1.4, -3.55, "Hull", .06, "Steel")
    for k in (-1, 1): s.faces([[(k * 1.27, .45, -3.2), (k * 1.3, .62, -3.2), (k * 1.16, .8, 1.5), (k * 1.13, .62, 1.5)]], "PeachDeep", (k, 0, 0))
@model("Wake", 52)
def _(s):
    for k in (-1, 1):
        for i in range(6): a, b = i * 2.4, i * 2.4 + 1.9; s.faces([[(k * (.7 + a * .32), .02, -a), (k * (1.5 + a * .4), .02, -a), (k * (1.6 + b * .42), .02, -b), (k * (.8 + b * .33), .02, -b)]], pick(s.rng, "Foam", "White"), (0, 1, 0))
@model("TaxiSign", 53)
def _(s): s.cyl(0, 0, 0, 3.4, .08, .07, 6, "Hull"); s.box(-.75, 2.5, -.08, .75, 3.4, .08, "Rail", .03); [text(s, "TAXI".replace("X", "K") if False else "CAB", 0, 3.22, .55, "Ink", z=.09)]
@model("BikeRack", 54)
def _(s):
    for i in range(4): s.tube([(-1.2 + i * .8, 0, -.3), (-1.2 + i * .8, .75, -.3), (-1.2 + i * .8, .85, 0), (-1.2 + i * .8, .75, .3), (-1.2 + i * .8, 0, .3)], .045, 5, "Lagoon")
    s.box(-1.5, 0, -.36, 1.5, .06, -.24, "Steel", 0); s.box(-1.5, 0, .24, 1.5, .06, .36, "Steel", 0)
@model("BigParasol", 55)
def _(s):
    n = 8; s.cyl(0, 0, 0, 3.2, .06, .06, 6, "White", cap=(False, False))
    for i in range(n):
        t, u = i * tau / n, (i + 1) * tau / n; r = 2.1; c = ("White", "Lagoon")[i % 2]; m = (t + u) / 2; o = (math.cos(m), 1.6, math.sin(m)); p = lambda a, y, q=r: (math.cos(a) * q, y, math.sin(a) * q)
        s.faces([[(0, 3.6, 0), p(t, 2.75), p(u, 2.75)]], c, o); s.faces([[(0, 3.52, 0), p(t, 2.67), p(u, 2.67)]], c, (0, -1, 0)); s.faces([[p(t, 2.5), p(u, 2.5), p(u, 2.75), p(t, 2.75)]], c, (o[0], 0, o[2]))

# --- Ferris wheel: base, rotor around the hub, cabin that hangs from its own pivot ------------------------------------------------
@model("FerrisBase", 61, kind="wheel")
def _(s):
    H = 23
    s.box(-13, 0, -7, 13, .9, 7, "Ceramic", .1, "White"); s.box(-5, .9, 3.6, 5, 3.6, 6.4, "PeachDeep", .08, "White"); s.box(-4.4, 1.6, 6.4, 4.4, 3, 6.5, "Window", 0)
    for z in (-3.4, 3.4):
        for k in (-1, 1): s.loft([[(k * 10 - .55, .9, z - .5), (k * 10 + .55, .9, z - .5), (k * 10 + .55, .9, z + .5), (k * 10 - .55, .9, z + .5)], [(k * .5 - .35, H, z * .72 - .35), (k * .5 + .35, H, z * .72 - .35), (k * .5 + .35, H, z * .72 + .35), (k * .5 - .35, H, z * .72 + .35)]], "White")
        s.box(-6, 8.6, z * .94 - .25, 6, 9.2, z * .94 + .25, "White", 0)
        with s.at(0, H, z * .72, 0 if z > 0 else 180): s.loft([[(math.cos(i * tau / 10) * r, math.sin(i * tau / 10) * r, q) for i in range(10)] for r, q in ((1.5, -.4), (1.5, .5), (.6, .8))], "PeachDeep")
@model("FerrisRotor", 62)
def _(s):
    n, r = 24, 18.5
    for z in (-1.5, 1.5):
        for q, c, t in ((r, "Peach", .26), (r * .82, "PeachDeep", .18), (r * .3, "Peach", .2)):
            for i in range(n):
                a, b = i * tau / n, (i + 1) * tau / n; sq = lambda g, u: [(math.cos(g) * (u + e), math.sin(g) * (u + e), z + f) for e, f in ((-t, -t), (t, -t), (t, t), (-t, t))]
                s.loft([sq(a, q), sq(b, q)], c, cap=(False, False))
        for i in range(12):
            a = i * tau / 12; p, o = (math.cos(a), math.sin(a)), (-math.sin(a), math.cos(a)); f = lambda u, e, g: (p[0] * u + o[0] * e, p[1] * u + o[1] * e, z + g); s.loft([[f(.8, e, g) for e, g in ((-.13, -.13), (.13, -.13), (.13, .13), (-.13, .13))], [f(r, e, g) for e, g in ((-.13, -.13), (.13, -.13), (.13, .13), (-.13, .13))]], "White", cap=(False, False))
            c = (a + tau / 24); g1, g2 = f(r * .82, 0, 0), (math.cos(c) * r, math.sin(c) * r, z); s.tube([g1, g2], .1, 4, "White")
    for i in range(12): a = i * tau / 12; s.tube([(math.cos(a) * r, math.sin(a) * r, -1.5), (math.cos(a) * r, math.sin(a) * r, 1.5)], .14, 5, "White"); s.blob(math.cos(a + tau / 24) * r, math.sin(a + tau / 24) * r, 1.9, .3, .3, .2, "@Window", sub=1, jitter=0)
    s.tube([(0, 0, -2.4), (0, 0, 2.4)], .7, 8, "PeachDeep")
def cabin(name, c, seed):
    @model(name, seed)
    def _(s):
        s.loft([[(math.cos(i * tau / 8) * r, y, math.sin(i * tau / 8) * r) for i in range(8)] for r, y in ((.8, -3.3), (1.25, -2.9), (1.25, -2.1))], c); s.loft([[(math.cos(i * tau / 8) * r, y, math.sin(i * tau / 8) * r) for i in range(8)] for r, y in ((1.15, -2.1), (1.15, -1.2))], "GlassSky", cap=(False, False)); s.cyl(0, 0, -1.2, -.7, 1.4, .3, 8, "White"); s.cyl(0, 0, -.7, .1, .1, .1, 5, "Rim")
cabin("CabinPeach", "PeachDeep", 63); cabin("CabinMint", "Mint", 64); cabin("CabinGold", "Rail", 65)

# --- the skyline behind the hotels: cooler and lighter with distance ----------------------------------------------------------------
far(model, "SkyA", "07", 78, 71, w=1.7, top=5); far(model, "SkyB", "09", 96, 72, "FarWarm", "FarBlueLight", w=1.6); far(model, "SkyC", "11", 66, 73, "FarBlueLight", "FarBlueLight", w=2, top=3); far(model, "SkyD", "03", 58, 74, "FarWarm", "FarBlueLight", w=2.4); far(model, "SkyE", "07", 118, 75, "FarBlue", "FarBlue", ("FarBlueLight", "Haze", "FarBlue"), 1.5, 4)
S.export()
for f in S.flags:
    if f.startswith("--sheet="): S.sheet(f[8:], 9)
