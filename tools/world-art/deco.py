# City building parts that Palmshore, Ironhaven and Nova Prime share: rounded plans, window ribbons, letters.
from worldkit import *

def R(w, d, r=0, g=0, which=(1, 1, 1, 1), n=4, bay=0, cx=0, cz=0):
    """Rounded floor plan [(x, z)], grown by g. which = round corners (+x+z, -x+z, -x-z, +x-z). bay splits the straight sides."""
    w, d = w + 2 * g, d + 2 * g; out = []
    for k, (sx, sz, a0) in enumerate(((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270))):
        q = max(0, r + g) if which[k] and r else 0
        if q:
            for i in range(n + 1):
                a = math.radians(a0 + 90 * i / n); out.append((cx + sx * (w / 2 - q) + math.cos(a) * q, cz + sz * (d / 2 - q) + math.sin(a) * q))
        else: out.append((cx + sx * w / 2, cz + sz * d / 2))
    if bay:
        res = []
        for a, b in zip(out, out[1:] + out[:1]):
            L = math.dist(a, b); m = max(1, round(L / bay)) if L > bay * 1.4 else 1
            res += [(a[0] + (b[0] - a[0]) * i / m, a[1] + (b[1] - a[1]) * i / m) for i in range(m)]
        out = res
    return out
def lights(rng, share, lit="Window", dark="Glass", also=()):
    """Paints glass per pane: a share of the rooms has the lamp on, the rest reflects."""
    def f(n, c):
        q = rng.random()
        return lit if q < share else pick(rng, dark, dark, *(also or (dark,)))
    return f
def band(s, plan, y1, y2, color): return s.prism(plan(0) if callable(plan) else plan, y1, y2, color)
def ribbon(s, w, d, r, y, h, wall, glass, which=(1, 1, 1, 1), bay=2.6, sill=1, head=.6, out=0, mull=None, n=4, cx=0, cz=0, back=.22):
    """One storey: parapet, a recessed row of panes, header. out > 0 makes the parapet a balcony front."""
    k = dict(which=which, n=n, cx=cx, cz=cz)
    s.prism(R(w, d, r, out, **k), y - (.25 if out else 0), y + sill, wall); g = R(w, d, r, -back, bay=bay, **k)
    s.loft([[(x, y + sill, z) for x, z in g], [(x, y + h - head, z) for x, z in g]], glass, cap=(False, False)); s.prism(R(w, d, r, 0, **k), y + h - head, y + h, wall)
    if mull:
        for x, z in g:
            if z > cz - d / 2 + .5: s.box(x - .13, y + sill, z - .13, x + .13, y + h - head, z + .13 + back, mull, 0)
def fin(s, hw, h, z1, z2, color, x=0, y=0, n=8):
    """Upright slab with a round top, the sign of a deco front."""
    return s.profile_z([(x - hw, y), (x + hw, y), (x + hw, y + h - hw)] + [(x + math.cos(i * pi / n) * hw, y + h - hw + math.sin(i * pi / n) * hw) for i in range(1, n)] + [(x - hw, y + h - hw)], z1, z2, color)
GLYPH = {"H": "101101111101101", "O": "111101101101111", "T": "111010010010010", "E": "111100110100111", "L": "100100100100111", "P": "111101111100100", "I": "111010010010111", "R": "111101110101101", "B": "110101110101110", "A": "111101111101101", "C": "111100100100111", "S": "111100111001111", "N": "111101101101101", "V": "101101101101010", "Y": "101101010010010", "F": "111100110100100", "D": "110101101101110", "K": "101110100110101", "M": "101111111101101", "U": "101101101101111", "G": "111100101101111"}
def text(s, word, x, y, size, color, z=0, down=False, d=.06):
    """Block letters on the plane z. size = height of a letter; down stacks them."""
    q = size / 5
    for i, ch in enumerate(word):
        g = GLYPH[ch]; X, Y = (x - 1.5 * q, y - i * size * 1.22) if down else (x + (i - len(word) / 2) * q * 4 + q * .5, y)
        for r in range(5):
            row = g[r * 3:r * 3 + 3]; c = 0
            while c < 3:
                if row[c] == "1":
                    e = c
                    while e < 3 and row[e] == "1": e += 1
                    s.faces([[(X + c * q, Y - (r + 1) * q, z + d), (X + e * q, Y - (r + 1) * q, z + d), (X + e * q, Y - r * q, z + d), (X + c * q, Y - r * q, z + d)]], color); c = e
                else: c += 1
def sign(s, word, x, y, size, board, ink, z=0, edge="White", back=True):
    """Upright sign that sticks out from a front, readable from both sides. x, y = top, on the plane x."""
    h = len(word) * size * 1.22 + size * .5; w = size * 1.15
    s.box(x - .2, y - h, z, x + .2, y, z + w, board, .04); s.box(x - .26, y, z - .06, x + .26, y + .25, z + w + .06, edge, 0); s.box(x - .26, y - h - .2, z - .06, x + .26, y - h, z + w + .06, edge, 0)
    for t in (90, -90):
        with s.at(x, 0, z + w / 2, t): text(s, word, 0, y - size * .35, size, ink, z=.2, down=True, d=.04)
    for k in (.2, .8): s.box(x - .08, y - h * k - .08, z - .7, x + .08, y - h * k + .08, z, "Hull", 0)
def facade(s, L, y, floors, fh, wall, glass, frame="White", bays=5, z=0, ww=None, wh=1.7, course=None, sill="White", bars=1, turn=0, skip=()):
    """Plain wall with rows of windows on one side of a block; z = distance of that side from the middle."""
    with s.at(turn=turn):
        s.wall(L, floors * fh, wall, 0, fh, y=y, z=z); b = L / bays; ww = ww or min(1.7, b * .5)
        for f in range(floors):
            for i in range(bays):
                if (f, i) in skip: continue
                s.window(-L / 2 + b * (i + .5), y + f * fh + (fh - wh) * .5, ww, wh, glass(None, None), frame, sill, bars=bars, z=z)
            if course: s.panel(-L / 2, y + f * fh - .12, L / 2, y + f * fh + .12, .18, course, z=z)
def aircon(s, x, y, z, turn=0, k=1.6):
    with s.at(x, y, z, turn): s.raw(kit("City", "Gen_Prop_Aircon_Roof_01", {"#9c9ca8": "PavementDeep", "#84909c": "PavementDeep", "#6c7878": "Shelf", "#242424": "Hull", "#c0c0c0": "Pavement"}, k, flat=6))
def garden(s, x1, z1, x2, z2, y, n, flowers=("Lab", "Bloom"), size=1):
    p = leaves(s.rng)
    for i in range(n): x, z = s.rng.uniform(x1, x2), s.rng.uniform(z1, z2); r = s.rng.uniform(.7, 1.2) * size; s.blob(x, y + r * .4, z, r, r * .8, r, p)
    if flowers:
        for i in range(n): x, z = s.rng.uniform(x1, x2), s.rng.uniform(z1, z2); s.flowers(x, y + .9 * size, z, .8 * size, 5, flowers, size=.26 * size)
def bougain(s, pts, r=.7, tones_=("Bloom", "Rose", "Bloom", "Lab")):
    for x, y, z in pts: s.blob(x, y, z, r * s.rng.uniform(.8, 1.3), r * s.rng.uniform(.7, 1.1), r * s.rng.uniform(.5, .8), lambda n, c: pick(s.rng, "Leaf", "LeafLight", *tones_, *tones_), jitter=.2)
BACK = {"#84909c": 0, "#849090": 0, "#6c7878": 1, "#54606c": 1, "#546060": 1, "#242424": 2}
def tower(s, name, wall, deep, glass, scale=1, stretch=(1, 1, 1), **k):
    """City kit background building in our paint. glass is a function(n, c, rng) or a tone."""
    p = (wall, deep, glass); s.raw(kit("City", "Gen_Bld_Background_" + name, {c: p[i] for c, i in BACK.items()}, scale, stretch=stretch, flat=3, outside=True, **k))
def rooms(share, lit="Window", dark=("Glass", "Glass", "GlassDeep"), w=2.2, h=3):
    """Light per room instead of per pane: the panes of one room share the lamp."""
    def f(n, c, r):
        q = math.sin(round(c.x / w) * 12.9898 + round(c.y / h) * 78.233 + round(c.z / w) * 37.719) * 43758.5453; q -= math.floor(q)
        return lit if q < share else dark[int(q * 97) % len(dark)]
    return f
def far(model, name, src, h, seed, wall="FarBlueLight", deep="FarBlue", glass=("FarBlue", "FarBlue", "Haze"), w=1.6, top=None):
    @model(name, seed, far=True)
    def _(s):
        bm = kit("City", "Gen_Bld_Background_" + src, {c: (wall, deep, glass)[i] for c, i in BACK.items()}, 1, flat=3, outside=True); k = h / max(v.co.z for v in bm.verts)
        for v in bm.verts: v.co.x *= w; v.co.y *= w; v.co.z *= k
        s.raw(bm)
        if top: s.box(-top, h, -top, top, h + top * 1.6, top, wall, 0); s.cyl(0, 0, h + top * 1.6, h + top * 4, .5, .15, 5, deep)
