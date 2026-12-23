# Builds the archipelago set: assets/upload/facility-archipelago.glb + .json.
# blender --background --factory-startup --python build_archipelago.py -- <kits folder> <palette.csv> <output folder> [mesh names]
# Volcano, far islands, city, reef, small life. Shares shapes, coast and palette with build_lowpoly.py.
# Studs, x east, y up, z south. Landscape meshes are drawn in plot coordinates, the rest with its foot at y = 0.
import sys, os, json, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
_cut = sys.argv.index("--")
_args, ONLY = sys.argv[_cut + 1:_cut + 4], sys.argv[_cut + 4:]
sys.argv = sys.argv[:_cut + 1] + _args + ["-"]  # "-" matches no mesh: import the helpers, build nothing
import bpy, bmesh
from mathutils import Vector, geometry
import build_lowpoly as base
import lowpoly as lp
from lowpoly import Shape, COLORS as C, mix, to_blender, to_roblox
from build_lowpoly import pick, chisel, stone, kit, decimate, blob, smooth, outward, coast_distance, inside, EDGE, noise, pi, tau
OUT = _args[2]

for name, value in {
    # ArtTokens Lava and LavaCore (RESEARCH_ISLAND.md, chapter 3).
    "Lava": (0xB7, 0x41, 0x28), "LavaCore": (0xFF, 0xB0, 0x4D),
}.items():
    lp.INDEX[name] = len(C); C[name] = value
for name, value in {
    "Scorch": mix(C["RockDeep"], C["Lava"], .16), "LavaWall": mix(C["RockDeep"], C["Lava"], .62),
    "Smoke": mix(C["Steel"], C["Clay"], .22), "SmokeLight": mix(C["Mist"], C["Clay"], .12),
    "ReefSand": mix(C["Sand"], C["Lagoon"], .34), "ReefShade": mix(C["Sage"], C["Lagoon"], .5), "ReefRock": mix(C["RockLight"], C["Lagoon"], .3), "ReefMoss": mix(C["Mint"], C["Leaf"], .3), "ReefDeep": mix(C["Lagoon"], C["Ocean"], .62),
    "OceanSoft": mix(C["Ocean"], C["River"], .18), "OceanDark": mix(C["Ocean"], C["Dusk"], .16),
    # The city: contrast and saturation lowered by hand, because it is drawn too near for the air to do it.
    "CityShade": mix(C["Steel"], C["Haze"], .42), "City": mix(C["Shelf"], C["Haze"], .56), "CityLight": mix(C["Mist"], C["Haze"], .5), "CityLand": mix(C["Canopy"], C["Haze"], .64), "CitySand": mix(C["Sand"], C["Haze"], .6),
    "FarRock": mix(C["RockBody"], C["Haze"], .22), "FarRockLight": mix(C["RockLight"], C["Haze"], .22), "FarLeaf": mix(C["Leaf"], C["Haze"], .16), "FarLeafDeep": mix(C["Canopy"], C["Haze"], .18), "FarSand": mix(C["Sand"], C["Haze"], .16),
    "Skin": (0xD9, 0xA0, 0x78), "SkinDeep": (0x8A, 0x5A, 0x3E), "Hair": mix(C["Ink"], C["Clay"], .12), "Coat": mix(C["Paper"], C["Ceramic"], .4), "CoatShade": mix(C["Mist"], C["Ceramic"], .3),
}.items():
    lp.INDEX[name] = len(C); C[name] = value
MAT = lp.palette_material(lp.palette_image(os.path.join(OUT, "archipelago-palette.png")))
MANIFEST, OBJECTS, INFO = {}, [], {}

# Far things are drawn nearer and smaller (World.luau), in front of the sea they stand in. So nothing of them
# may reach below the water, or their feet show under the waterline.
AFLOAT = {"LightIsle", "TwinIsle", "SpireA", "SpireB", "SpireC", "BayRidge", "CityCoast"}
def waterline(s):
    bmesh.ops.bisect_plane(s.bm, geom=s.bm.verts[:] + s.bm.edges[:] + s.bm.faces[:], plane_co=to_blender((0, -.15, 0)), plane_no=to_blender((0, 1, 0)), clear_inner=True)

def make(name, seed=1):
    def run(fn):
        if not ONLY or name in ONLY:
            s = Shape(name, seed)
            fn(s)
            if name in AFLOAT: waterline(s)
            OBJECTS.append(s.finish(MAT, MANIFEST))
        return fn
    return run

def surface(s, points, edges, height, tone, keep=lambda x, z: True):
    """Faceted height field over loose points (x, z); edges are index pairs that must stay edges."""
    verts, _, faces, *_ = geometry.delaunay_2d_cdt([Vector(p) for p in points], edges, [], 0, .001)
    tris = []
    for f in faces:
        x, z = sum(verts[i].x for i in f) / 3, sum(verts[i].y for i in f) / 3
        if keep(x, z): tris.append([(verts[i].x, height(verts[i].x, verts[i].y), verts[i].y) for i in f])
    s.sheet(tris, tone)
    return tris

def both(s, faces, color):
    """Thin faces visible from either side."""
    for flip in (False, True):
        bm = bmesh.new()
        for f in faces: bm.faces.new([bm.verts.new(to_blender(p)) for p in (f[::-1] if flip else f)])
        s.add(bm, color, fix=False)

def lerp(a, b, t): return a + (b - a) * t
def around(table, degrees):
    """Closed curve through (angle, value) pairs."""
    degrees %= 360
    for (a, v), (b, w) in zip(table, table[1:] + [(table[0][0] + 360, table[0][1])]):
        if a <= degrees < b:
            t = (degrees - a) / (b - a)
            return lerp(v, w, t * t * (3 - 2 * t))
    return table[-1][1]
def ring_points(cx, cz, r, n, turn=0): return [(cx + r * math.cos(turn + i * tau / n), cz + r * math.sin(turn + i * tau / n)) for i in range(n)]

# --- Volcano -----------------------------------------------------------------
# Drawn in plot coordinates. Two uneven horns (west and east), a low lip towards the base and
# one stream that leaves the lip and turns west to the outer coast, away from the processor.
VX, VZ = -113, -170
RIM = [(0, 97), (28, 93), (52, 84), (76, 69), (104, 63), (130, 67), (152, 80), (180, 89), (215, 84), (262, 79), (300, 86), (334, 98)]
REACH = [(0, 104), (45, 100), (75, 98), (100, 116), (130, 140), (160, 148), (200, 130), (250, 112), (300, 108)]
LAKE = 62.5
STREAM = [(-4, 15), (-8, 29), (-15, 38), (-20, 48), (-33, 55), (-46, 58), (-58, 67), (-73, 65), (-88, 72), (-101, 69), (-112, 74), (-122, 72)]
STREAM = [(x + VX, z + VZ) for x, z in STREAM]
def crater(a): return 27 + 2.4 * math.sin(math.radians(a * 2 + 40)) + 1.4 * math.sin(math.radians(a * 5))
def flank(x, z):
    dx, dz = x - VX, z - VZ
    r, a = math.hypot(dx, dz), math.degrees(math.atan2(dz, dx))
    top, rc, reach = around(RIM, a), crater(a), around(REACH, a)
    if r <= rc: return lerp(LAKE - 3, top, max(0, (r / rc - .6) / .4) ** .55)
    # The rim keeps its height for a few studs, so the horns stay blunt.
    t = max(0, min(1.15, (r - rc * 1.13) / (reach - rc * 1.13)))
    h = (top + 9) * max(0, 1 - t) ** 1.42 - 9 if t < 1 else -9 - (t - 1) * 20
    # Broad ribs that run down from the rim, and broken ledges on the lower half.
    h += 5.5 * math.sin(math.radians(a * 7 + 30)) * 4 * t * max(0, 1 - t) * (.6 + .4 * math.sin(math.radians(a * 3)))
    if 5 < h < 46: h = lerp(h, round(h / 9) * 9 + 1, .5)
    return h
BED = []  # centre of the stream: x, y, z, outward normal x, z, half width, rise of the bed on that side
def lay_stream():
    high = LAKE
    for i, (x, z) in enumerate(STREAM):
        a, b = STREAM[max(0, i - 1)], STREAM[min(len(STREAM) - 1, i + 1)]
        d = math.hypot(b[0] - a[0], b[1] - a[1])
        nx, nz = -(b[1] - a[1]) / d, (b[0] - a[0]) / d
        w = 6.5 if i == 0 else 4.6 - .7 * math.sin(i * 1.3) if i < len(STREAM) - 2 else 6
        high = LAKE if i < 2 else min(high - 2, flank(x, z) - 2)
        # The bed leans with the slope, so the stream stays in sight from below.
        lean = 0 if i < 2 else max(-w, min(w, (flank(x + nx * w * 1.4, z + nz * w * 1.4) - flank(x - nx * w * 1.4, z - nz * w * 1.4)) / 2.8))
        BED.append((x, max(high, -5.4), z, nx, nz, w, lean if high > -3 else 0))
lay_stream()
_end = next(i for i, p in enumerate(BED) if p[1] < -3.5)  # the last station lies in the surf
BED[_end] = BED[_end][:1] + (-5,) + BED[_end][2:6] + (0,)
del BED[_end + 1:]
def along_stream(x, z):
    """Distance to the stream, height of its bed beside that point, half width there."""
    best = (1e9, 0, 1)
    for a, b in zip(BED, BED[1:]):
        dx, dz = b[0] - a[0], b[2] - a[2]
        t = max(0, min(1, ((x - a[0]) * dx + (z - a[2]) * dz) / (dx * dx + dz * dz)))
        ox, oz = x - a[0] - dx * t, z - a[2] - dz * t
        d = math.hypot(ox, oz)
        if d < best[0]:
            w = lerp(a[5], b[5], t)
            side = max(-1, min(1, (ox * lerp(a[3], b[3], t) + oz * lerp(a[4], b[4], t)) / w))
            best = (d, lerp(a[1], b[1], t) + side * lerp(a[6], b[6], t), w)
    return best
def banks(k):
    """Both sides of the stream at k half-widths."""
    return tuple([(x + nx * w * k * s, y + lean * min(1, k) * s, z + nz * w * k * s) for x, y, z, nx, nz, w, lean in BED] for s in (1, -1))
def volcano_height(x, z):
    d, bed, w = along_stream(x, z)
    h = flank(x, z)
    if d > w * 2.4: return h
    if d < w * 1.05: return bed - .5
    return lerp(bed + .6, h, min(1, (d - w) / (w * 1.2)))
INFO["Volcano"] = {"Crater": [VX, LAKE, VZ], "Stream": [[round(c, 2) for c in p[:3]] for p in BED]}

def volcano_points(rng):
    pts, edges = [], []
    for k in (1, 1.7):
        for side in banks(k):
            start = len(pts)
            pts += [(p[0], p[2]) for p in side[1:]]
            edges += [(start + i, start + i + 1) for i in range(len(side) - 2)]
    fixed = list(pts)
    def add(x, z, room):
        if along_stream(x, z)[0] < 8.6 or any(math.hypot(x - p[0], z - p[1]) < room for p in pts): return
        pts.append((x, z))
    for frac, n in ((1, 32), (.93, 32), (.72, 18), (.55, 12)):
        for i in range(n):
            a = i * tau / n + (.1 if frac < 1 else 0)
            r = crater(math.degrees(a)) * frac
            add(VX + r * math.cos(a), VZ + r * math.sin(a), 1.2)
    pts.append((VX, VZ))
    for t, n in ((.03, 32), (.12, 32), (.21, 30), (.31, 32), (.42, 34), (.53, 36), (.64, 38), (.75, 40), (.86, 42), (.95, 44), (1.04, 44)):
        for i in range(n):
            a = (i + (.5 if int(t * 100) % 2 else 0)) * tau / n + rng.uniform(-.06, .06)
            d = math.degrees(a)
            r = crater(d) + (around(REACH, d) - crater(d)) * (t + rng.uniform(-.022, .022))
            add(VX + r * math.cos(a), VZ + r * math.sin(a), 2.6)
    return pts, edges

@make("Volcano", 31)
def _(s):
    rng = s.rng
    pts, edges = volcano_points(rng)
    memo = {}
    def height(x, z):
        key = (round(x, 2), round(z, 2))
        if key not in memo:
            y, near = volcano_height(x, z), along_stream(x, z)[0]
            memo[key] = y + (rng.uniform(-1.2, 1.2) if near > 9 and y > -3 else 0)
        return memo[key]
    def tone(n, c):
        r = math.hypot(c.x - VX, c.z - VZ)
        a = math.degrees(math.atan2(c.z - VZ, c.x - VX))
        d, _, _ = along_stream(c.x, c.z)
        if r < crater(a) * .99: return "Lava" if c.y < LAKE + 5 else "LavaWall" if c.y < LAKE + 15 else "Scorch"
        if d < 4: return "LavaWall"
        if d < 8: return pick(rng, "Scorch", "RockDeep")
        # Green foot, bare rock above it.
        line = 34 + 12 * noise(c.x, c.z, .05) + rng.uniform(-5, 5)
        if c.y < line and n.y > .6 and c.y > -2: return pick(rng, "Leaf", "LeafSoft", "LeafSoft", "LeafDeep")
        if c.y < line * .8 and n.y > .42 and c.y > 0: return pick(rng, "LeafDeep", "Canopy", "RockLight")
        if c.y > 74: return pick(rng, "Scorch", "RockDeep", "RockBody")
        if n.y > .72: return pick(rng, "RockLight", "RockBody")
        return pick(rng, "RockBody", "RockBody", "RockDeep", "RockLight")
    surface(s, pts, edges, height, tone)
    # Shallow water and a broken line of foam where the flank meets the sea outside the lagoon.
    n = 72
    def shore(a):
        lo, hi = 40, 190
        for _ in range(24):
            m = (lo + hi) / 2
            if volcano_height(VX + m * math.cos(a), VZ + m * math.sin(a)) > -4.6: lo = m
            else: hi = m
        return lo
    edge = [shore(i * tau / n) for i in range(n)]
    edge = [(edge[i - 1] + edge[i] * 2 + edge[(i + 1) % n]) / 4 for i in range(n)]
    land = [(x, z) for x, z, _ in EDGE]
    INFO["Volcano"]["Shore"] = []
    def at(i, out, y): a = (i % n) * tau / n; r = edge[i % n] + out; return (VX + r * math.cos(a), y, VZ + r * math.sin(a))
    wide = [9 + 5 * math.sin(i * 1.1) + 3 * math.sin(i * 2.7) for i in range(n)]
    for i in range(n):
        p = at(i, 4, 0)
        if inside(p[0], p[2], land) or coast_distance(p[0], p[2]) < 12: continue
        j = (i + 1) % n
        s.sheet([[at(i, -4, -4.34), at(j, -4, -4.34), at(j, wide[j], -4.4), at(i, wide[i], -4.4)]], pick(rng, "LagoonDeep", "LagoonDeep", "OceanLight"))
        if i % 3 == 0: INFO["Volcano"]["Shore"].append([round(p[0], 1), round(p[2], 1), round(math.degrees(i * tau / n), 1)])
        if rng.random() < .72:
            w1, w2 = rng.uniform(.5, 1.8), rng.uniform(.5, 1.8)
            s.sheet([[at(i, .6, -4.2), at(j, .6, -4.2), at(j, .6 + w2, -4.2), at(i, .6 + w1, -4.2)]], "Foam")

def stream_mesh(s, k, lift, tone, lake):
    left, right = banks(k)
    rows = list(zip(left, right))
    quads = [[(a[0][0], a[0][1] + lift, a[0][2]), (a[1][0], a[1][1] + lift, a[1][2]), (b[1][0], b[1][1] + lift, b[1][2]), (b[0][0], b[0][1] + lift, b[0][2])] for a, b in zip(rows, rows[1:])]
    s.sheet(quads, tone)
    pts = [(VX + crater(math.degrees(i * tau / 16)) * lake * math.cos(i * tau / 16), LAKE + lift - .1, VZ + crater(math.degrees(i * tau / 16)) * lake * math.sin(i * tau / 16)) for i in range(16)]
    s.sheet([[(VX, LAKE + lift - .1, VZ), pts[i], pts[(i + 1) % 16]] for i in range(16)], tone)
@make("LavaBed")
def _(s): stream_mesh(s, .92, .15, "Lava", .74)
@make("LavaCore")
def _(s): stream_mesh(s, .34, .4, "LavaCore", .42)
@make("LavaGlow")
def _(s):
    # One patch of glow that rides down the stream, 4 long along z.
    s.sheet([[(0, .12, -2), (.9, 0, -.6), (0, .25, 0), (-.9, 0, -.6)], [(-.9, 0, -.6), (0, .25, 0), (0, .1, 2), (-.6, 0, .9)], [(.9, 0, -.6), (.6, 0, .9), (0, .1, 2), (0, .25, 0)]], "LavaCore")
@make("Puff", 3)
def _(s): chisel(s, 0, -.6, 0, 1, 1.5, 1, 15, lambda n, c: pick(s.rng, "Smoke", "SmokeLight"), 14, .05)

# --- Sea and reef --------------------------------------------------------------
# Water that can be looked into, south of the island around the front jetty. The shallows have a hole here.
HOLE = [(-56, 48), (-64, 62), (-62, 78), (-48, 90), (-30, 96), (-12, 103), (8, 105), (28, 101), (44, 93), (55, 79), (52, 62), (39, 47)]
BAY = [(-190, -70), (-176, 10), (-160, 70), (-124, 112), (-72, 128), (-8, 134), (56, 126), (112, 98), (156, 60), (182, 14), (190, -40), (168, -92), (120, -126), (50, -146), (-30, -146), (-100, -136), (-160, -112)]
REEF = (-72, 63, 38, 112)  # x1, x2, z1, z2: neither sea nor ocean lies under this box
INFO["Reef"] = {"Box": REEF, "Hole": HOLE}
def rim_distance(x, z, poly):
    best = 1e9
    for a, b in zip(poly, poly[1:] + poly[:1]):
        dx, dz = b[0] - a[0], b[1] - a[1]
        t = max(0, min(1, ((x - a[0]) * dx + (z - a[1]) * dz) / (dx * dx + dz * dz)))
        best = min(best, math.hypot(x - a[0] - dx * t, z - a[1] - dz * t))
    return best
def scatter(poly, step, rng, room, clear=None, extra=()):
    pts = list(poly) + list(extra)
    xs, zs = [p[0] for p in poly], [p[1] for p in poly]
    x = min(xs)
    while x < max(xs):
        z = min(zs)
        while z < max(zs):
            q = (x + rng.uniform(-.36, .36) * step, z + rng.uniform(-.36, .36) * step)
            if inside(q[0], q[1], poly) and min(math.hypot(q[0] - p[0], q[1] - p[1]) for p in pts) > step * room and not (clear and clear(*q)): pts.append(q)
            z += step
        x += step
    return pts
def loop(start, n): return [(start + i, start + (i + 1) % n) for i in range(n)]

@make("Shallows", 12)
def _(s):
    rng = s.rng
    poly = [(x, z) for x, z, _ in smooth([(x, z, "c") for x, z in BAY], 24, 2)]
    land = [(x, z) for x, z, _ in EDGE]
    pts = scatter(poly, 13, rng, .6, lambda x, z: inside(x, z, HOLE) or (inside(x, z, land) and coast_distance(x, z) > 9), HOLE)
    # The outline fades into the open sea; around the hole the tone equals the water inside it.
    def tone(n, c):
        d = coast_distance(c.x, c.z) + rng.uniform(-3, 3)
        if inside(c.x, c.z, land): return "Lagoon"
        reach = 1.35 if c.x > 30 and c.z > -20 else 1
        if rim_distance(c.x, c.z, poly) < 7: return pick(rng, "OceanLight", "OceanSoft")
        if rim_distance(c.x, c.z, HOLE) < 7 and c.z > 58: return "LagoonDeep"
        return "LagoonLight" if d < 7 * reach else "Lagoon" if d < 28 * reach else "LagoonDeep" if d < 47 * reach else "OceanLight"
    n = len(poly)
    surface(s, pts, loop(0, n) + loop(n, len(HOLE)), lambda x, z: 0, tone, lambda x, z: inside(x, z, poly) and not inside(x, z, HOLE) and not (inside(x, z, land) and coast_distance(x, z) > 10))
    # A thin foam line stays along the rocks; on the beaches the waves themselves draw it.
    out = outward(EDGE)
    for i in range(len(EDGE)):
        j = (i + 1) % len(EDGE)
        a, b, oa, ob = EDGE[i], EDGE[j], out[i], out[j]
        if a[2] != "c" or b[2] != "c" or rng.random() < .25 or (a[0] - VX) ** 2 + (a[1] - VZ) ** 2 < 104 ** 2: continue
        w = rng.uniform(.6, 1.5)
        s.sheet([[(a[0] + oa[0] * 4.4, .1, a[1] + oa[1] * 4.4), (b[0] + ob[0] * 4.4, .1, b[1] + ob[1] * 4.4), (b[0] + ob[0] * (4.4 + w * .5), .1, b[1] + ob[1] * (4.4 + w * .5)), (a[0] + oa[0] * (4.4 + w), .1, a[1] + oa[1] * (4.4 + w))]], "Foam")

@make("ReefWater", 5)
def _(s):
    rng = s.rng
    pts = scatter(HOLE, 11, rng, .55)
    def tone(n, c):
        d, r = coast_distance(c.x, c.z), rim_distance(c.x, c.z, HOLE)
        return "LagoonDeep" if r < 5 and c.z > 58 else "LagoonLight" if d < 9 else "Lagoon"
    surface(s, pts, loop(0, len(HOLE)), lambda x, z: 0 if rim_distance(x, z, HOLE) < .5 else .07 * math.sin(x * 1.7 + z), tone, lambda x, z: inside(x, z, HOLE))

@make("ReefFloor", 6)
def _(s):
    # A closed bowl a little wider than the hole. y = 0 is the water surface.
    rng = s.rng
    cx, cz = -4, 74
    def grow(k, d): return [(cx + (x - cx) * k + (d if x > cx else -d) * .4, cz + (z - cz) * k + (d if z > cz else -d) * .4) for x, z in HOLE]
    rim, foot = grow(1.07, 3), grow(1.02, 0)
    pts = scatter(rim, 7.5, rng, .62, lambda x, z: not inside(x, z, foot), foot)
    memo = {}
    def height(x, z):
        key = (round(x, 2), round(z, 2))
        if key not in memo:
            if any(math.hypot(x - p[0], z - p[1]) < .01 for p in rim): memo[key] = -.12
            else:
                out = max(0, min(1, (z - 58) / 30))
                memo[key] = -2.3 - 2.4 * out + .8 * noise(x, z, .16) + rng.uniform(-.35, .35) - (.9 if rim_distance(x, z, foot) < .5 else 0)
        return memo[key]
    def tone(n, c):
        if rim_distance(c.x, c.z, rim) < 4.4 or rim_distance(c.x, c.z, foot) < 3: return "ReefDeep"
        k = noise(c.x, c.z, .16) + rng.uniform(-.3, .3)
        return "ReefSand" if k > .1 else "ReefShade" if k > -.4 else "ReefDeep"
    surface(s, pts, loop(0, len(rim)) + loop(len(rim), len(foot)), height, tone, lambda x, z: inside(x, z, rim))
    INFO["Reef"]["Floor"] = [[round(k[0], 1), round(v, 2), round(k[1], 1)] for k, v in memo.items() if inside(k[0], k[1], HOLE) and v < -1]

@make("SeaField", 13)
def _(s):
    # The open water around one island, 704 x 640. The border is flat and lies just above the plain ocean,
    # in the ocean's own colour, so there is no visible edge. The box under the reef stays open.
    rng = s.rng
    x1, x2, z1, z2 = REEF
    def lines(lo, hi, a, b, step):
        out = []
        for p, q in ((lo, a), (a, b), (b, hi)):
            n = max(1, round((q - p) / step))
            out += [p + (q - p) * i / n for i in range(n)]
        return out + [hi]
    xs, zs = lines(-352, 352, x1, x2, 30), lines(-320, 320, z1, z2, 30)
    pts = {}
    for i, x in enumerate(xs):
        for j, z in enumerate(zs):
            rim = i in (0, len(xs) - 1) or j in (0, len(zs) - 1)
            hard = x1 - .1 <= x <= x2 + .1 and z1 - .1 <= z <= z2 + .1
            pts[i, j] = (x, -.6, z) if rim else (x, -.3, z) if hard else (x + rng.uniform(-10, 10), rng.uniform(-.45, .4), z + rng.uniform(-10, 10))
    tris = []
    for i in range(len(xs) - 1):
        for j in range(len(zs) - 1):
            if x1 - .1 <= xs[i] and xs[i + 1] <= x2 + .1 and z1 - .1 <= zs[j] and zs[j + 1] <= z2 + .1: continue
            a, b, c, d = pts[i, j], pts[i + 1, j], pts[i + 1, j + 1], pts[i, j + 1]
            tris += [(a, b, c), (a, c, d)] if (i + j) % 2 else [(a, b, d), (b, c, d)]
    def tone(n, c):
        edge = max(abs(c.x) / 352, abs(c.z) / 320)
        if edge > .9: return "Ocean"
        return pick(rng, "Ocean", "Ocean", "Ocean", "OceanSoft", "OceanSoft", "OceanLight") if edge < .7 else pick(rng, "Ocean", "Ocean", "Ocean", "OceanSoft")
    s.sheet(tris, tone)

def beach():
    """Points on the waterline of the sand, with the outward direction in degrees around y."""
    kinds, out, marks = [k for _, _, k in EDGE], outward(EDGE), []
    n = len(EDGE)
    for i, ((x, z, kind), (ox, oz)) in enumerate(zip(EDGE, out)):
        if kind != "b": continue
        run = min((k for k in range(1, 9) if "c" in (kinds[i - k], kinds[(i + k) % n])), default=9)
        d = 12.9 * min(1, .3 + run * .24)
        marks.append([round(x + ox * d, 1), round(z + oz * d, 1), round(math.degrees(math.atan2(ox, oz)), 1), run])
    return marks
INFO["Beach"] = beach()

def foam_arc(s, length, depth, seed):
    """One wave front on the sand: x along the shore, the beach on -z. A bright line with loose flecks behind it."""
    rng = random.Random(seed)
    n = 9
    front, back = [], []
    for i in range(n + 1):
        t = i / n
        bend = -depth * math.sin(pi * t) + rng.uniform(-.25, .25)
        w = 1.35 * math.sin(pi * min(1, max(0, t * .94 + .03))) * rng.uniform(.6, 1.15)
        x = (t - .5) * length
        front.append((x, 0, bend)); back.append((x + rng.uniform(-.3, .3), .08, bend + .08 + w))
    s.sheet([[front[i], front[i + 1], back[i + 1], back[i]] for i in range(n)], "Foam")
    for i in range(5):
        t = rng.uniform(.18, .82)
        x, z, w = (t - .5) * length, -depth * math.sin(pi * t) + rng.uniform(2, 3.6), rng.uniform(.7, 1.7)
        s.sheet([[(x - w, 0, z), (x, 0, z - .24), (x + w, 0, z + .1), (x, 0, z + .26)]], "Foam")
@make("FoamA")
def _(s): foam_arc(s, 15, 1.7, 3)
@make("FoamB")
def _(s): foam_arc(s, 20, 2.3, 8)
@make("FoamC")
def _(s): foam_arc(s, 11, 1.2, 12)
@make("Crest", 4)
def _(s):
    # Broken white crest on open water, 12 long.
    pts = [(-6, .5), (-3.6, -.35), (-1.2, .3), (1.4, -.5), (3.8, .2), (6, -.3)]
    s.sheet([[(a[0], 0, a[1] - .02), (b[0], 0, b[1] - .02), (b[0], .08, b[1] + (.42 if i < 4 else .05)), (a[0], .08, a[1] + (.42 if i else .05))] for i, (a, b) in enumerate(zip(pts, pts[1:]))], "Foam")
@make("Ripple")
def _(s):
    # Ring with radius 1 to 1.16, broken in three places.
    n = 18
    s.sheet([[(math.cos(a) * r, .08 if r > 1 else 0, math.sin(a) * r) for a, r in ((i * tau / n, 1), ((i + 1) * tau / n, 1), ((i + 1) * tau / n, 1.16), (i * tau / n, 1.16))] for i in range(n) if i % 6], "Foam")
@make("Splash", 5)
def _(s):
    # Spray at the foot of a fall or a breaking wave, radius about 1.
    for i in range(7):
        a, r = i * tau / 7 + s.rng.uniform(-.2, .2), s.rng.uniform(.35, .85)
        chisel(s, math.cos(a) * r, -.1, math.sin(a) * r, s.rng.uniform(.22, .4), s.rng.uniform(.35, .8), s.rng.uniform(.22, .4), 6, lambda n, c: pick(s.rng, "Foam", "Paper", "Ice"), 60 + i, .1)
@make("Pool", 9)
def _(s):
    # Basin under the falls, radius 6: a rim of stones around bright water.
    rng = s.rng
    s.sheet([[(p[0], .3, p[1]) for p in ring_points(0, 0, 5.4, 11, .2)]], "Lagoon")
    s.sheet([[(p[0], .36, p[1]) for p in blob(rng, .3, -1.4, 3, 2.2, 9)]], "LagoonLight")
    for i in range(11):
        a = i * tau / 11 + .2
        chisel(s, math.cos(a) * 5.8, -.35, math.sin(a) * 5.8, rng.uniform(1.1, 1.7), rng.uniform(.9, 1.7), rng.uniform(.9, 1.3), 7, stone(rng), 80 + i)

@make("ReefSlab", 19)
def _(s):
    # Flat overgrown rock on the bottom, 10 wide.
    for x, z, rx, ry, rz, seed in ((0, 0, 5, 2.7, 3.4, 3), (4.2, 2, 2.8, 1.8, 2.2, 4), (-4.4, 1.4, 2.4, 1.4, 2, 5)):
        chisel(s, x, 0, z, rx, ry, rz, 11, lambda n, c: pick(s.rng, "ReefMoss", "Mint", "ReefMoss") if n.y > .6 else pick(s.rng, "ReefRock", "RockBody", "ReefRock"), seed, .3)
for name, source, size, tones in (("CoralA", "SM_Prop_Coral_01", 3.4, ("Peach", "Bridge", "Peach")), ("CoralB", "SM_Prop_Coral_02", 3, ("Leaf", "Sunleaf", "LeafLight")), ("CoralC", "SM_Prop_Coral_04", 3.2, ("Bloom", "Agave", "Lilac"))):
    @make(name, 17)
    def _(s, source=source, size=size, tones=tones):
        bm = kit(source)
        tall = max(v.co.z for v in bm.verts)
        for v in bm.verts: v.co *= size / tall
        if len(bm.faces) > 260: bm = decimate(bm, 230)
        s.add(bm, lambda n, c: pick(s.rng, *tones), fix=False)
@make("Fish")
def _(s):
    # 1.6 long, nose towards -z.
    body = [(0, 0, -.8), (.16, 0, -.25), (0, .3, -.1), (-.16, 0, -.25), (0, -.26, -.1), (0, 0, .45)]
    nose, r, up, l, low, tail = body
    faces = [(nose, up, r), (nose, l, up), (nose, r, low), (nose, low, l), (tail, r, up), (tail, up, l), (tail, low, r), (tail, l, low)]
    bm = bmesh.new()
    for f in faces: bm.faces.new([bm.verts.new(to_blender(p)) for p in f])
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=.001)
    s.add(bm, lambda n, c: "Mist" if n.y > 0 else "Paper")
    both(s, [[(0, 0, .4), (0, .32, .82), (0, -.3, .82)]], "Mist")

# --- Far islands ---------------------------------------------------------------
def isle_paint(rng, sand=2.6, far=True):
    def paint(n, c):
        if n.y > .55: return pick(rng, "FarLeaf", "FarLeaf", "FarLeafDeep") if c.y > sand else "FarSand"
        if n.y > .3: return pick(rng, "FarLeafDeep", "FarRockLight")
        return pick(rng, "FarRock", "FarRock", "FarRockLight")
    return paint
def skirt(s, x, z, rx, rz, seed, foam=.7):
    """Shallow ring and foam around a rock. Lies just above the ocean, which is at y = 0 here."""
    rng = random.Random(seed)
    n = 16
    def ring(k): return [(x + rx * k * (1 + .07 * math.sin(i * 2.3 + seed)) * math.cos(i * tau / n), z + rz * k * (1 + .07 * math.sin(i * 2.3 + seed)) * math.sin(i * tau / n)) for i in range(n)]
    a, b, c, d = ring(.8), ring(1.03), ring(1.1), ring(1.34)
    for i in range(n):
        j = (i + 1) % n
        s.sheet([[(a[i][0], .16, a[i][1]), (a[j][0], .16, a[j][1]), (d[j][0], .1, d[j][1]), (d[i][0], .1, d[i][1])]], pick(rng, "LagoonDeep", "OceanLight"))
        if rng.random() < foam: s.sheet([[(b[i][0], .3, b[i][1]), (b[j][0], .3, b[j][1]), (c[j][0], .3, c[j][1]), (c[i][0], .3, c[i][1])]], "Foam")
def small_palm(s, x, y, z, h, seed):
    s.cyl(x, z, y - 1, y + h, h * .07, h * .045, 4, "Bark")
    for i in range(6): s.blade((x, y + h, z), i * tau / 6 + seed, h * .6, h * .16, h * .16, h * .36, ("FarLeaf", "LeafLight") if i % 2 else ("FarLeafDeep", "FarLeaf"), 2)

@make("LightIsle", 41)
def _(s):
    # Low rock island with the red and white lighthouse, 120 wide.
    rng = s.rng
    paint = isle_paint(rng, 2.2)
    skirt(s, 0, 0, 58, 34, 3)
    s.loft([[(p[0], y, p[1]) for p in blob(random.Random(5), 0, 0, 56 * k, 32 * k, 14)] for k, y in ((1.04, -3), (.98, 1.2), (.8, 2.2))], lambda n, c: "FarSand")
    chisel(s, -6, .5, -2, 40, 11, 21, 15, paint, 6, .3)
    chisel(s, 26, .5, 6, 20, 7, 13, 11, paint, 7, .3)
    chisel(s, -40, 0, 8, 10, 6, 8, 9, paint, 8, .3)
    x, z, y = 6, -3, 8.6
    s.cyl(x, z, y - 2, y + 1, 5.4, 5, 10, "FarRockLight")
    for i in range(5):
        r1, r2 = 3.9 - i * .34, 3.9 - (i + 1) * .34
        s.cyl(x, z, y + 1 + i * 5, y + 6 + i * 5, r1, r2, 10, "Barn" if i % 2 == 0 else "Paper")
    s.cyl(x, z, y + 26, y + 26.9, 3.2, 3.2, 10, "Hull")
    s.cyl(x, z, y + 26.9, y + 30, 1.7, 1.7, 8, "Window")
    s.cyl(x, z, y + 30, y + 32.6, 2.4, .3, 10, "Barn")
    s.box(x + 7, y - 1, z - 4, x + 17, y + 4, z + 4, "Paper", .3)
    s.profile_x([(z - 5, y + 4), (z, y + 7.4), (z + 5, y + 4)], x + 6.4, x + 17.6, "Barn")
    for i, (px, pz, h) in enumerate(((-24, 3, 11), (-31, -3, 9), (27, 5, 9))): small_palm(s, px, 7.4 if px < 0 else 5, pz, h, i)
    INFO["Lamp"] = [x, y + 28.4, z]

@make("TwinIsle", 42)
def _(s):
    # Two overgrown humps joined by a low neck, 230 wide.
    rng = s.rng
    paint = isle_paint(rng, 3)
    skirt(s, 4, 4, 116, 50, 6)
    s.loft([[(p[0], y, p[1]) for p in blob(random.Random(9), 4, 4, 112 * k, 48 * k, 16)] for k, y in ((1.02, -3), (.97, 1.6), (.86, 3))], lambda n, c: "FarSand")
    chisel(s, 46, 0, -4, 50, 58, 34, 17, paint, 10, .32, lean=.05)
    chisel(s, 6, 0, 8, 32, 24, 24, 13, paint, 11, .3)
    chisel(s, -56, 0, 0, 44, 36, 30, 15, paint, 12, .3, lean=-.06)
    chisel(s, 88, 0, 10, 18, 16, 16, 11, paint, 13, .3)
    for i, (px, py, pz, h) in enumerate(((40, 38, -4, 17), (54, 39, -6, 15), (47, 38, 6, 13), (-58, 24, 0, 15), (-46, 23, 6, 13), (8, 15, 14, 14))): small_palm(s, px, py, pz, h, i)

def pillar(s, h, r, seed, side):
    rng = s.rng
    paint = isle_paint(rng, h * .5)
    skirt(s, 0, 0, r * 1.35, r * 1.25, seed, .8)
    chisel(s, 0, -2, 0, r, h, r * .86, 15, paint, seed, .2, lean=.05)
    if side: chisel(s, r * 1.05, -2, r * .5, r * .6, h * .46, r * .55, 11, paint, seed + 1, .2)
    chisel(s, -r * .95, -2, r * .55, r * .42, h * .2, r * .4, 9, paint, seed + 2, .2)
@make("SpireA", 43)
def _(s):
    pillar(s, 58, 15, 14, True)
    for i, (x, z) in enumerate(((0, 0), (6, -4))): small_palm(s, x + 2, 36.5, z, 11, i)
@make("SpireB", 44)
def _(s): pillar(s, 40, 10, 18, False)
@make("SpireC", 45)
def _(s): pillar(s, 24, 12, 22, True)

@make("BayRidge", 46)
def _(s):
    # Quiet bay behind the player: a bow of ridges with a strip of sand and bright water inside. Opens towards -z.
    rng = s.rng
    paint = isle_paint(rng, 4)
    skirt(s, 4, -10, 300, 130, 9, .5)
    s.sheet([[(p[0], .5, p[1]) for p in blob(random.Random(3), 0, -14, 120, 44, 12)]], "Lagoon")
    for x, z, rx, h, rz, seed in ((-206, 0, 52, 42, 40, 30), (-150, 34, 62, 74, 44, 31), (-72, 54, 70, 104, 44, 32), (10, 60, 66, 78, 42, 33), (84, 52, 64, 122, 46, 34), (160, 30, 58, 66, 42, 35), (214, -6, 42, 34, 34, 36), (-262, -58, 44, 22, 26, 37), (270, -70, 48, 27, 28, 38), (300, -112, 22, 12, 16, 39)):
        chisel(s, x, 0, z, rx, h, rz, 16, paint, seed, .12, lean=.03 if x < 0 else -.03)
    s.sheet([[(x1, 7, z1 + 12), (x2, 7, z2 + 12), (x2, .6, z2 - 18), (x1, .6, z1 - 18)] for (x1, z1), (x2, z2) in zip([(-130, 14), (-80, 26), (-20, 32), (40, 30), (96, 22)], [(-80, 26), (-20, 32), (40, 30), (96, 22), (134, 10)])], "FarSand")

# --- City ----------------------------------------------------------------------
# Three groups of towers on their own strip of coast; the middle group carries the spire. Width along x.
def tower(s, x, z, w, d, h, rng, crown=0):
    def paint(n, c):
        if n.y > .5: return "CityLight"
        return "CityLight" if n.x < -.5 else "City" if n.z > .5 else "CityShade"
    s.box(x - w / 2, 1, z - d / 2, x + w / 2, h, z + d / 2, paint, 0)
    if crown == 1: s.box(x - w * .3, h - .5, z - d * .3, x + w * .3, h * 1.12, z + d * .3, paint, 0)
    if crown == 2: s.loft([[(x - w / 2, h, z - d / 2), (x + w / 2, h, z - d / 2), (x + w / 2, h, z + d / 2), (x - w / 2, h, z + d / 2)], [(x - w / 2, h * 1.16, z - d / 2), (x + w / 2, h * 1.02, z - d / 2), (x + w / 2, h * 1.02, z + d / 2), (x - w / 2, h * 1.16, z + d / 2)]], paint)
def group(s, x1, x2, low, high, count, seed, peak):
    rng = random.Random(seed)
    for i in range(count):
        t = (i + .5) / count
        x = lerp(x1, x2, t) + rng.uniform(-4, 4)
        swell = math.exp(-((x - peak) / ((x2 - x1) * .42)) ** 2)
        h = lerp(low, high, swell) * rng.uniform(.72, 1.05)
        w = rng.uniform(12, 20)
        tower(s, x, rng.uniform(-30, 30), w, w * rng.uniform(.8, 1.2), h, rng, rng.randrange(3))
@make("CityWest", 1)
def _(s): group(s, -196, -108, 24, 82, 9, 5, -140)
@make("CityMid", 1)
def _(s): group(s, -66, 82, 40, 128, 14, 9, 14)
@make("CityEast", 1)
def _(s): group(s, 118, 204, 22, 74, 9, 14, 150)
@make("CitySpire", 1)
def _(s):
    # The landmark: a stepped, eight-sided tower with a needle, readable from every side.
    def paint(n, c): return "CityLight" if n.y > .4 or n.x < -.35 else "City" if n.z > 0 else "CityShade"
    s.lathe(0, 0, [(17, 1), (17, 34), (14, 40), (14, 92), (10.5, 98), (10.5, 142), (7, 149), (7, 172), (3, 184)], 8, paint, pi / 8)
    s.cyl(0, 0, 184, 226, 1.8, .4, 6, "CityLight")
    for i in range(4):
        a = i * pi / 2
        s.box(math.cos(a) * 16 - 2.4, 1, math.sin(a) * 16 - 2.4, math.cos(a) * 16 + 2.4, 66, math.sin(a) * 16 + 2.4, paint, 0)
@make("CityCoast", 47)
def _(s):
    rng = s.rng
    s.loft([[(p[0], y, p[1]) for p in blob(random.Random(2), 4, 0, 250 * k, 58 * k, 18)] for k, y in ((1, -3), (.985, 1), (.93, 3.4))], lambda n, c: "CitySand" if n.y < .8 else "CityLand")
    for x, h, r, seed in ((-226, 20, 26, 50), (-88, 15, 24, 51), (100, 18, 22, 52), (222, 26, 28, 53)): chisel(s, x, 1, -6, r, h, 22, 11, lambda n, c: "CityLand" if n.y > .4 else "City", seed, .3)
    # A long low bridge ties the groups together.
    s.box(-200, 9, 40, 206, 11.5, 45, "CityLight", 0)
    for i in range(15): s.box(-196 + i * 28.4, -2, 41, -192.4 + i * 28.4, 9.4, 44, "City", 0)

# --- Palms in two parts ----------------------------------------------------------
def palm_trunk(s, lean, height, seed):
    rng = random.Random(seed)
    rows = []
    for i in range(7):
        t = i / 6
        r = (.95 - .4 * t) * (1.14 if i % 2 else 1)
        rows.append([(lean * t * t + r * math.cos(k * tau / 6), height * t, r * math.sin(k * tau / 6)) for k in range(6)])
    s.loft(rows, lambda n, c: pick(rng, "Clay", "Bark", "Clay"))
def palm_crown(s, fronds, length, seed):
    """Foot at the top of the trunk, so the crown turns around that point."""
    rng = random.Random(seed)
    for i in range(fronds):
        a = i * tau / fronds + rng.uniform(-.2, .2)
        k = rng.uniform(.88, 1.12)
        s.blade((0, 0, 0), a, length * k, length * .2, length * .26, length * (.72 if i % 2 else .5), ("Leaf", "LeafLight") if i % 3 else ("LeafDeep", "Leaf"), 4, .3)
    for i in range(3):
        a = i * 2.1 + .5
        s.box(math.cos(a) * .7 - .4, -.9, math.sin(a) * .7 - .4, math.cos(a) * .7 + .4, -.1, math.sin(a) * .7 + .4, "BarkDeep", .2)
@make("PalmTrunk")
def _(s): palm_trunk(s, 1.4, 12, 3)
@make("PalmCrown")
def _(s): palm_crown(s, 8, 7.2, 3)
@make("PalmLeanTrunk")
def _(s): palm_trunk(s, 5, 13, 8)
@make("PalmLeanCrown")
def _(s): palm_crown(s, 9, 8.2, 8)
INFO["Crown"] = {"Palm": [1.4, 11.9, 0], "PalmLean": [5, 12.9, 0]}
@make("Bromelia", 2)
def _(s):
    for i in range(8): s.blade((0, .1, 0), i * tau / 8, 2.3, .44, 1.2, .9, ("LeafDeep", "Leaf"), 2)
    for i in range(6): s.blade((0, .4, 0), i * tau / 6 + .3, 1.3, .4, 2.6, .5, ("Brick", "Bridge"), 2)

@make("ObservatoryBase")
def _(s): base.observatory(s, dish=False)

# --- People and machines ---------------------------------------------------------
@make("Skiff")
def _(s):
    # Small research boat, 15 long, bow towards -z, waterline at y = 0.
    def hull(y, k, nose): return [(-2.3 * k, y, 6.6 * k), (-2.5 * k, y, -1.5), (-1.3 * k, y, -5.6 * k), (0, y, nose), (1.3 * k, y, -5.6 * k), (2.5 * k, y, -1.5), (2.3 * k, y, 6.6 * k)]
    s.loft([hull(-.9, .8, -6.6), hull(.7, .98, -8)], "Hull")
    s.loft([hull(.7, 1, -8.1), hull(1.9, 1.04, -9)], lambda n, c: "Stone" if n.y > .8 else "Build")
    s.box(-1.7, 1.8, -2.6, 1.7, 4.6, 2.6, "Paper", .3, None, (.84, .82))
    s.box(-1.66, 2.8, -2.72, 1.66, 4, 2.2, "Shell", .06, None, (.9, .9))
    s.box(-1.9, 4.4, -2.4, 1.9, 4.8, 2.8, "Build", .14, "Rail")
    s.tube([(0, 4.7, 1.4), (0, 7.4, 1.4)], .12, 4, "Steel")
    s.box(-.9, 6.2, 1.2, .9, 6.5, 1.6, "Steel", .06)
    s.box(-1.2, 1.8, 3.8, 1.2, 2.9, 5.8, "Ceramic", .16, "Paper")
@make("Drone")
def _(s):
    # Inspection drone, eye towards -z. Rotors are separate and sit on the four arm ends.
    s.box(-1, -.45, -1.1, 1, .55, 1.1, "Build", .3, "Rail")
    s.box(-.7, .45, -.7, .7, .85, .8, "Ceramic", .18, "Paper")
    s.box(-.62, -.95, -1.25, .62, .1, -.1, "Hull", .26, "HullLight")
    s.box(-.32, -.72, -1.42, .32, -.12, -1.2, "Charge", .1)
    for x in (-1, 1):
        for z in (-1, 1):
            s.tube([(x * .7, .2, z * .6), (x * 1.9, .35, z * 1.5)], .15, 5, "Steel")
            s.cyl(x * 1.95, z * 1.55, .1, .55, .34, .3, 7, "Hull")
        s.tube([(x * .7, -.4, -.8), (x * .95, -1.15, -.9), (x * .95, -1.15, .9), (x * .7, -.4, .8)], .1, 4, "Steel")
INFO["Drone"] = {"Rotors": [[x * 1.95, .62, z * 1.55] for x in (-1, 1) for z in (-1, 1)]}
@make("Rotor")
def _(s):
    s.cyl(0, 0, 0, .16, .16, .16, 6, "Steel")
    both(s, [[(-1.1, .1, -.12), (1.1, .1, -.12), (1.1, .1, .12), (-1.1, .1, .12)]], "Mist")
@make("DronePad")
def _(s):
    s.lathe(0, 0, [(2.7, 0), (2.7, .4), (2.3, .66)], 8, lambda n, c: "HullLight" if n.y > .3 else "Hull", pi / 8)
    for i in range(4):
        a = i * pi / 2
        s.box(math.cos(a) * 2.3 - .4, .1, math.sin(a) * 2.3 - .4, math.cos(a) * 2.3 + .4, .85, math.sin(a) * 2.3 + .4, "Build", .12, "Rail")
    s.lathe(0, 0, [(1.3, .6), (1.3, .72)], 8, "Charge", pi / 8)
    s.lathe(0, 0, [(.95, .66), (.95, .76)], 8, "Shadow", pi / 8)

def legs(s, tone):
    for x in (-.42, .42):
        s.box(x - .34, 0, -.62, x + .34, .42, .4, "Shadow", .1)
        s.box(x - .31, .36, -.34, x + .31, 2.1, .34, tone, .08)
@make("Researcher")
def _(s):
    # Standing body without head and right arm, 5.2 tall with a head on it, facing -z.
    legs(s, "Hull")
    s.box(-.86, 1.5, -.52, .86, 3.9, .52, lambda n, c: "Coat" if n.z < .4 else "CoatShade", .16, None, (.92, .92))
    s.box(-.2, 2, -.56, .2, 3.8, -.44, "Charge", 0)
    s.box(-.9, 1.42, -.56, .9, 1.7, .56, "Build", .06)
    s.tube([(-.94, 3.6, 0), (-1.16, 2.9, -.1), (-1.02, 2.3, -.7), (-.5, 2.35, -1.25)], .27, 6, "Coat")
    s.box(-.66, 2.12, -1.52, -.26, 2.5, -1.12, "Skin", .1)
    s.cyl(0, 0, 3.8, 4.1, .24, .24, 6, "Skin")
@make("ResearcherArm")
def _(s):
    # Right arm, hinged at the shoulder (0, 0, 0), hand forwards.
    s.tube([(0, 0, 0), (.2, -.7, -.1), (.1, -1.3, -.7), (-.3, -1.25, -1.25)], .27, 6, "Coat")
    s.box(-.56, -1.48, -1.52, -.16, -1.1, -1.12, "Skin", .1)
def head(s, skin):
    s.box(-.5, .1, -.5, .5, 1.12, .48, skin, .2)
    for x in (-.22, .22): s.box(x - .08, .5, -.54, x + .08, .72, -.46, "Ink", 0)
@make("HeadCap")
def _(s):
    head(s, "Skin")
    s.box(-.56, .8, -.54, .56, 1.34, .54, "Build", .2, "Rail")
    s.box(-.5, .84, -1, .5, .98, -.4, "Build", .05)
@make("HeadHair")
def _(s):
    head(s, "SkinDeep")
    s.box(-.58, .72, -.56, .58, 1.36, .58, "Hair", .2)
    s.box(-.58, .1, .1, .58, 1, .6, "Hair", .16)
    s.box(-.3, .7, .5, .3, 1.3, .98, "Hair", .16)
    s.box(-.48, .46, -.6, .48, .78, -.48, "Shell", .04)
@make("Tablet")
def _(s):
    s.box(-.7, -.05, -.5, .7, .06, .5, "Hull", .04)
    s.box(-.58, .05, -.4, .58, .09, .4, "Charge", 0)
@make("Scanner")
def _(s):
    s.box(-.16, -.2, -.9, .16, .16, .3, "HullLight", .08, "Rim")
    s.box(-.26, -.26, -1.2, .26, .22, -.86, "Build", .08)
    s.box(-.17, -.17, -1.26, .17, .13, -1.18, "Charge", 0)
@make("Gull")
def _(s):
    # Body 2 long, beak towards -z. Wings are separate.
    s.loft([[(-.05, .02, -1), (.05, .02, -1), (0, .08, -1)], [(-.26, -.1, -.45), (.26, -.1, -.45), (0, .3, -.45)], [(-.24, -.08, .3), (.24, -.08, .3), (0, .26, .3)], [(-.3, .06, 1), (.3, .06, 1), (0, .1, 1)]], lambda n, c: "Build" if c.z < -.8 else "Paper")
@make("GullWing")
def _(s):
    # Right wing, hinged at x = 0, 2.2 wide.
    both(s, [[(0, 0, -.35), (1.1, .12, -.5), (1.1, .1, .1), (0, 0, .3)]], "Paper")
    both(s, [[(1.1, .12, -.5), (2.3, -.02, .1), (1.1, .1, .1)]], "Rim")

# --- Export ------------------------------------------------------------------
for name, m in MANIFEST.items(): print("MESH", name, m["tris"], m["size"], m["center"])
print("MESH total", len(MANIFEST), "meshes", sum(m["tris"] for m in MANIFEST.values()), "triangles")
if not ONLY:
    for o in bpy.data.objects: o.select_set(o in OBJECTS)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "facility-archipelago.glb"), export_format="GLB", use_selection=True, export_apply=True, export_animations=False)
    with open(os.path.join(OUT, "facility-archipelago.json"), "w", encoding="utf-8") as f: json.dump(MANIFEST, f, indent=1)
    with open(os.path.join(OUT, "facility-archipelago-info.json"), "w", encoding="utf-8") as f: json.dump(INFO, f, indent=1)
