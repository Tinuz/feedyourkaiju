# Builds the low-poly set of the research island: assets/upload/facility-lowpoly.glb + .json.
# blender --background --factory-startup --python build_lowpoly.py -- <kits folder> <palette.csv> <output folder>
# <kits folder> holds City (cliffs, clouds) and NatureBiomes_TropicalJungle (rock arch).
# All shapes are written in studs (x east, y up, z south) with their foot at y = 0, and share one
# palette texture made from ArtTokens. Kit meshes are repainted per facet; the rest is modelled here.
import bpy, bmesh, sys, os, json, math, random
from mathutils import Vector, geometry
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lowpoly as lp
from lowpoly import Shape, COLORS, mix, to_blender, to_roblox

KITS, CSV, OUT = sys.argv[sys.argv.index("--") + 1:][:3]
ONLY = sys.argv[sys.argv.index("--") + 4:]
bpy.ops.wm.read_factory_settings(use_empty=True)
lp.load_palette(CSV)
C = COLORS
for name, value in {
    "Stone": mix(C["Shelf"], C["Sand"], .38), "StoneDeep": mix(C["Shelf"], C["Clay"], .22), "StoneLight": mix(C["Rim"], C["Sand"], .5),
    "OceanLight": mix(C["Ocean"], C["River"], .4),
    # Rock: the Basalt and Shelf tokens with the warm reflection of the sand mixed in. Large basalt
    # planes turn navy under a blue sky without it.
    "RockBody": mix(C["Basalt"], C["Clay"], .19), "RockLight": mix(C["Steel"], C["Clay"], .2), "RockDeep": mix(C["BasaltDeep"], C["Clay"], .14), "RockSun": mix(C["Shelf"], C["Sand"], .16),
}.items():
    lp.INDEX[name] = len(C)
    C[name] = value
# The dark blue tokens lean further to blue once Studio lights them. A touch of Clay in the texture
# brings the rendered colour back to the token (ART_DIRECTION, note under the palette).
for name, k in {"Hull": .13, "HullLight": .13, "Basalt": .15, "BasaltLight": .12, "BasaltDeep": .12, "Steel": .1, "Shadow": .06}.items(): C[name] = mix(C[name], C["Clay"], k)
os.makedirs(OUT, exist_ok=True)
MAT = lp.palette_material(lp.palette_image(os.path.join(OUT, "facility-palette.png")))
MANIFEST, OBJECTS = {}, []
pi, tau = math.pi, math.tau

def make(name, seed=1):
    def run(fn):
        if ONLY and name not in ONLY:
            return fn
        s = Shape(name, seed)
        fn(s)
        OBJECTS.append(s.finish(MAT, MANIFEST))
        return fn
    return run

def noise(x, z, k=.07):
    return math.sin(x * k + 1.7) * math.cos(z * k * 1.3 - .6) * .6 + math.sin((x + z) * k * 2.3) * .4

def pick(rng, *names):
    return names[rng.randrange(len(names))]

# --- Nature ------------------------------------------------------------------
def chisel(s, x, y, z, rx, ry, rz, cuts, paint, seed, flat=.15, lean=0):
    """Boulder with large planes: a block cut by random tangent planes of an ellipsoid."""
    rng = random.Random(seed)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=2.4)
    dirs = [Vector((0, 0, 1))]
    for i in range(cuts):
        a = i * 2.39996 + rng.uniform(-.35, .35)
        h = rng.uniform(-.12, .82)
        dirs.append(Vector((math.cos(a) * math.sqrt(1 - h * h), math.sin(a) * math.sqrt(1 - h * h), h)))
    for i, d in enumerate(dirs):
        r = (1 - flat if i == 0 else rng.uniform(.84, 1))
        cut = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=d * r, plane_no=d, clear_outer=True)
        edges = [e for e in cut["geom_cut"] if isinstance(e, bmesh.types.BMEdge)]
        if edges:
            bmesh.ops.holes_fill(bm, edges=edges)
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, -.35), plane_no=(0, 0, -1), clear_outer=True)
    for v in bm.verts:
        k = (v.co.z + .35)
        v.co = to_blender((x + v.co.x * rx + lean * k * ry, y + k * ry / 1.2, z - v.co.y * rz))
    s.add(bm, paint)

def stone(rng, top=("RockSun", "RockSun", "Stone"), side=("RockBody", "RockLight", "RockLight", "RockBody")):
    def paint(n, c):
        if n.y > .62: return pick(rng, *top)
        if n.y > .25: return pick(rng, "RockLight", "RockLight", "RockSun")
        return pick(rng, *side)
    return paint

@make("RockA", 3)
def _(s): chisel(s, 0, 0, 0, 3, 4.2, 2.6, 11, stone(s.rng), 12)
@make("RockB", 4)
def _(s): chisel(s, 0, 0, 0, 3.4, 2.7, 2.7, 10, stone(s.rng), 31)
@make("RockC", 5)
def _(s):
    chisel(s, -1, 0, 0, 2.2, 3, 2, 9, stone(s.rng), 7)
    chisel(s, 1.6, 0, .9, 1.5, 1.6, 1.5, 8, stone(s.rng), 8)
    chisel(s, 1.2, 0, -1.3, 1, 1, 1.1, 8, stone(s.rng), 9)
@make("SeaStack", 6)
def _(s):
    paint = stone(s.rng, ("LeafSoft", "Leaf", "RockSun"))
    chisel(s, 0, 0, 0, 5, 14, 4.4, 13, paint, 21, lean=.04)
    chisel(s, 4.6, 0, 2.2, 3.4, 7.5, 3.2, 10, stone(s.rng), 22)
    chisel(s, -4.4, 0, 2.6, 2.8, 4.4, 2.8, 9, stone(s.rng), 23)
    for i in range(9):
        a = i * tau / 9 + .2
        if i % 4 == 3: continue
        r1, r2 = 7.4, 9 + s.rng.random()
        s.sheet([[(math.cos(a) * r1, .12, math.sin(a) * r1 * .8), (math.cos(a) * r2, .1, math.sin(a) * r2 * .8), (math.cos(a + .5) * r2, .1, math.sin(a + .5) * r2 * .8), (math.cos(a + .5) * r1, .12, math.sin(a + .5) * r1 * .8)]], "Foam")

def kit(name, scale=1, turn=0, at=(0, 0, 0), stretch=(1, 1, 1)):
    """One kit model as a bmesh in our axes, foot at y = 0."""
    path = next(os.path.join(b, f) for k in ("City", "NatureBiomes_TropicalJungle") for b, _, fs in os.walk(os.path.join(KITS, k)) for f in fs if f.lower() == name.lower() + ".fbx" and not f.startswith("._"))
    before = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=path)
    new = [o for o in bpy.data.objects if o not in before]
    bpy.context.view_layer.update()
    meshes = [o for o in new if o.type == "MESH"]
    first = [o for o in meshes if "LOD0" in o.name] or [o for o in meshes if "LOD" not in o.name] or meshes
    bm = bmesh.new()
    for o in first:
        me = o.data.copy()
        me.transform(o.matrix_world)
        bm.from_mesh(me)
        bpy.data.meshes.remove(me)
    for o in new: bpy.data.objects.remove(o)
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=.01)
    for layers in (bm.loops.layers.uv, bm.loops.layers.color, bm.loops.layers.float_color):
        while len(layers): layers.remove(layers[0])
    low = min(v.co.z for v in bm.verts)
    c, n = math.cos(turn), math.sin(turn)
    for v in bm.verts:
        x, y, z = v.co.x * scale * stretch[0], (v.co.z - low) * scale * stretch[1], -v.co.y * scale * stretch[2]
        v.co = to_blender((at[0] + x * c + z * n, at[1] + y, at[2] - x * n + z * c))
    return bm

def decimate(bm, faces):
    me = bpy.data.meshes.new("tmp")
    bm.to_mesh(me)
    o = bpy.data.objects.new("tmp", me)
    bpy.context.collection.objects.link(o)
    mod = o.modifiers.new("d", "DECIMATE")
    mod.ratio = faces / len(bm.faces)
    bm.free()
    out = bmesh.new()
    out.from_object(o, bpy.context.evaluated_depsgraph_get())
    bpy.data.objects.remove(o)
    return out

def crag(rng, height):
    def paint(n, c):
        if n.y > .58: return pick(rng, "Leaf", "LeafSoft", "LeafLight", "LeafSoft")
        if n.y > .34: return pick(rng, "LeafDeep", "RockSun", "RockLight")
        if c.y < height * .1: return pick(rng, "RockDeep", "RockBody")
        return pick(rng, "RockBody", "RockBody", "RockLight", "RockLight", "RockDeep")
    return paint

for name, source in {"CragA": "SM_Gen_Env_Cliff_01", "CragB": "SM_Gen_Env_Cliff_02", "CragC": "SM_Gen_Env_Cliff_03", "CragD": "SM_Gen_Env_Cliff_04", "Pinnacle": "SM_Gen_Env_Cliff_Pillar_01", "ArchA": "SM_Gen_Env_Cliff_Arch_01", "Arch": "SM_Env_Rock_Arch_01"}.items():
    @make(name, 11)
    def _(s, source=source):
        bm = kit(source)
        if len(bm.faces) > 900: bm = decimate(bm, 620)
        s.add(bm, crag(s.rng, 12), fix=False)
for name, source in {"CloudA": "SM_Gen_Env_Cloud_01", "CloudB": "SM_Gen_Env_Cloud_02", "CloudC": "SM_Gen_Env_Cloud_03"}.items():
    @make(name, 5)
    def _(s, source=source):
        s.add(kit(source), lambda n, c: "Paper" if n.y > -.1 else ("Mist" if n.y < -.55 else "Haze"), fix=False)

def palm(s, lean, height, fronds, length, seed):
    rng = random.Random(seed)
    rows, steps = [], 6
    for i in range(steps + 1):
        t = i / steps
        r = (.95 - .4 * t) * (1.14 if i % 2 else 1)
        cx = lean * t * t
        rows.append([(cx + r * math.cos(k * tau / 6), height * t, r * math.sin(k * tau / 6)) for k in range(6)])
    s.loft(rows, lambda n, c: pick(rng, "Clay", "Bark", "Clay"))
    top = (lean, height - .1, 0)
    for i in range(fronds):
        a = i * tau / fronds + rng.uniform(-.2, .2)
        k = rng.uniform(.88, 1.12)
        light = i % 3 != 0
        s.blade(top, a, length * k, length * .2, length * .26, length * (.72 if i % 2 else .5), ("Leaf", "LeafLight") if light else ("LeafDeep", "Leaf"), 4, .3)
    for i in range(3):
        a = i * 2.1 + .5
        s.box(lean + math.cos(a) * .7 - .4, height - 1, math.sin(a) * .7 - .4, lean + math.cos(a) * .7 + .4, height - .2, math.sin(a) * .7 + .4, "BarkDeep", .2)
@make("Palm", 1)
def _(s): palm(s, 1.4, 12, 8, 7.2, 3)
@make("PalmLean", 2)
def _(s): palm(s, 5, 13, 9, 8.2, 8)
@make("PalmFar", 2)
def _(s):
    s.cyl(0, 0, 0, 6, .5, .32, 4, "Bark")
    for i in range(6): s.blade((0, 6, 0), i * tau / 6 + .3, 3.8, .95, 1, 2.4, ("Leaf", "LeafLight") if i % 2 else ("LeafDeep", "Leaf"), 2)

@make("Fern", 1)
def _(s):
    for i in range(9): s.blade((0, .1, 0), i * 2.4, 2.4 + (i % 3) * .5, .62, 2 + (i % 2) * .7, 1.9, ("Leaf", "Sunleaf") if i % 2 else ("LeafSoft", "LeafLight"), 3)
@make("BigLeaf", 1)
def _(s):
    for i in range(7): s.blade((0, 0, 0), i * tau / 7 + (i % 2) * .3, 4.6 + (i % 3) * .7, 1.35, 3.6 + (i % 2) * 1.4, 3.4, ("LeafSoft", "Sunleaf") if i % 2 else ("Leaf", "LeafLight"), 4)
@make("Bush", 1)
def _(s):
    for i in range(8): s.blade((0, .1, 0), i * tau / 8, 2.8, .95, 1.3, 1.5, ("Canopy", "LeafDeep"), 2)
    for i in range(6): s.blade((0, .5, 0), i * tau / 6 + .4, 2, .8, 2.4, 1.2, ("LeafDeep", "Leaf"), 2)
@make("Agave", 1)
def _(s):
    for i in range(8): s.blade((0, .1, 0), i * tau / 8, 2.4, .46, 1.3, .7, ("AgaveDeep", "Lab"), 2)
    for i in range(7): s.blade((0, .3, 0), i * tau / 7 + .4, 1.5, .42, 2.5, .4, ("Agave", "Lab"), 2)
@make("Tuft", 9)
def _(s):
    faces = []
    for i in range(34):
        a, r = s.rng.random() * tau, math.sqrt(s.rng.random()) * 3
        x, z, h, t = math.cos(a) * r, math.sin(a) * r, s.rng.uniform(.45, 1.05), s.rng.random() * pi
        dx, dz = math.cos(t) * .17, math.sin(t) * .17
        faces.append(((x - dx, 0, z - dz), (x + dx, 0, z + dz), (x + s.rng.uniform(-.25, .25), h, z + s.rng.uniform(-.25, .25))))
    for side in (0, 1):
        bm = bmesh.new()
        for f in faces: bm.faces.new([bm.verts.new(to_blender(p)) for p in (f if side else f[::-1])])
        s.add(bm, lambda n, c: pick(s.rng, "LeafLight", "Sunleaf", "LeafSoft"), fix=False)
@make("Vines", 4)
def _(s):
    chisel(s, 0, -.6, .2, 5, 1.1, 1.3, 9, lambda n, c: pick(s.rng, "Leaf", "LeafLight", "LeafSoft"), 3)
    for i in range(9):
        x, drop, fat = -4.2 + i * 1.05 + s.rng.uniform(-.4, .4), s.rng.uniform(1.8, 9), s.rng.uniform(.75, 1.25)
        y, k = 0, 0
        while y > -drop:
            w = .85 * fat * (1 + y / drop * .5) * s.rng.uniform(.8, 1.2)
            dx = .22 if k % 2 else -.22
            quad = [(x + dx, y, .9 + .1 * (i % 3)), (x + dx + w, y - .55, 1.05), (x + dx, y - 1.25, .85), (x + dx - w, y - .55, 1.05)]
            for order in (quad, quad[::-1]):
                bm = bmesh.new()
                bm.faces.new([bm.verts.new(to_blender(p)) for p in order])
                s.add(bm, pick(s.rng, "Leaf", "LeafLight", "LeafDeep"), fix=False)
            y, k = y - .8, k + 1
@make("Tree", 7)
def _(s):
    s.tube([(0, 0, 0), (.3, 3, 0), (-.2, 6, .3)], .8, 6, lambda n, c: pick(s.rng, "Bark", "BarkDeep"))
    s.tube([(.2, 4, 0), (2.6, 6.4, .6)], .4, 5, "Bark")
    for i, (x, y, z, r) in enumerate(((0, 6, 0, 4.4), (3.6, 6.2, 1, 3), (-3.4, 6.4, -.6, 2.9), (.4, 8.4, -1.4, 3.1))):
        chisel(s, x, y, z, r, r * .9, r, 13, lambda n, c: pick(s.rng, "LeafLight", "LeafSoft", "Sunleaf") if n.y > .35 else pick(s.rng, "Leaf", "LeafDeep"), 40 + i, .06)

def slab(s, points, y2, seed, tones=("Stone", "Stone", "StoneLight", "StoneDeep")):
    tone = pick(random.Random(seed), *tones)
    s.prism(points, -.3, y2, lambda n, c: tone if n.y > .8 else "StoneDeep" if n.y > .2 else "Steel", .16)
def blob(rng, x, z, rx, rz, n=7):
    return [(x + rx * rng.uniform(.82, 1.06) * math.cos(i * tau / n), z + rz * rng.uniform(.82, 1.06) * math.sin(i * tau / n)) for i in range(n)]
@make("FlagA", 2)
def _(s): slab(s, blob(s.rng, 0, 0, 3.4, 2.4), .13, 1)
@make("FlagB", 3)
def _(s): slab(s, blob(s.rng, 0, 0, 2.5, 2), .12, 3)
@make("Paving", 5)
def _(s):
    # Irregular paving, 12 x 8: neighbouring stones share jittered corners, so joints stay narrow.
    gx, gz = [-6, -2.1, 1.8, 6], [-4, 0, 4]
    pt = {(i, j): (x + (s.rng.uniform(-.8, .8) if 0 < i < 3 else 0), z + (s.rng.uniform(-.7, .7) if 0 < j < 2 else 0)) for i, x in enumerate(gx) for j, z in enumerate(gz)}
    for i in range(3):
        for j in range(2):
            q = [pt[i, j], pt[i + 1, j], pt[i + 1, j + 1], pt[i, j + 1]]
            cx, cz = sum(p[0] for p in q) / 4, sum(p[1] for p in q) / 4
            slab(s, [(cx + (p[0] - cx) * .955, cz + (p[1] - cz) * .945) for p in q], .12, i * 2 + j + 9)
@make("Dais", 6)
def _(s):
    s.prism(blob(s.rng, 0, 0, 10.8, 10.4, 13), -.4, .16, lambda n, c: "StoneDeep" if n.y > .8 else "Steel", .25)
    for ring, (r1, r2, n) in enumerate(((5.4, 7.6, 9), (7.8, 10.2, 12))):
        for i in range(n):
            a, b = i * tau / n + ring * .2 + .02, (i + 1) * tau / n + ring * .2 - .02
            slab(s, [(math.cos(a) * r1, math.sin(a) * r1), (math.cos(a) * r2, math.sin(a) * r2), (math.cos(b) * r2, math.sin(b) * r2), (math.cos(b) * r1, math.sin(b) * r1)], .26, i * 3 + ring, ("Stone", "StoneLight", "Stone"))

# --- Island ------------------------------------------------------------------
# (x, z, kind): c = cliff edge, b = beach. Clockwise seen from above, starting in the west.
COAST = [(-126, -46, "c"), (-122, -12, "c"), (-117, 22, "c"), (-110, 46, "b"), (-96, 57, "b"), (-72, 60, "b"), (-48, 57, "c"), (-20, 54, "c"), (4, 55, "b"), (22, 53, "b"),
         (37, 50, "c"), (45, 42, "c"), (47, 30, "c"), (46, 18, "c"), (48, 6, "c"), (56, -1, "b"), (70, -5, "b"), (88, -5, "b"), (104, -1, "b"), (120, -6, "c"), (134, -20, "c"),
         (130, -44, "c"), (112, -62, "c"), (98, -80, "c"), (62, -98, "c"), (28, -106, "c"), (-6, -104, "c"), (-38, -96, "c"), (-70, -92, "c"), (-102, -78, "c")]
def smooth(points, step, seed):
    rng, out = random.Random(seed), []
    for (x1, z1, k1), (x2, z2, k2) in zip(points, points[1:] + points[:1]):
        n = max(1, round(math.hypot(x2 - x1, z2 - z1) / step))
        for i in range(n):
            t = i / n
            out.append((x1 + (x2 - x1) * t + (rng.uniform(-1.6, 1.6) if i else 0), z1 + (z2 - z1) * t + (rng.uniform(-1.6, 1.6) if i else 0), k1 if t < .5 else k2))
    return out
EDGE = smooth(COAST, 8, 4)
def outward(points):
    out = []
    n = len(points)
    for i in range(n):
        a, b = points[i - 1], points[(i + 1) % n]
        d = Vector((b[0] - a[0], b[1] - a[1])).normalized()
        out.append((-(-d.y), -d.x))
    # Clockwise from above in x east / z south means the outside is to the left of travel.
    cx, cz = sum(p[0] for p in points) / n, sum(p[1] for p in points) / n
    test = sum((p[0] - cx) * o[0] + (p[1] - cz) * o[1] for p, o in zip(points, out))
    return out if test > 0 else [(-x, -z) for x, z in out]
def coast_distance(x, z):
    best = 1e9
    for a, b in zip(EDGE, EDGE[1:] + EDGE[:1]):
        dx, dz = b[0] - a[0], b[1] - a[1]
        t = max(0, min(1, ((x - a[0]) * dx + (z - a[1]) * dz) / (dx * dx + dz * dz or 1)))
        best = min(best, math.hypot(x - a[0] - dx * t, z - a[1] - dz * t))
    return best
def inside(x, z, poly):
    hit, j = False, len(poly) - 1
    for i in range(len(poly)):
        a, b = poly[i], poly[j]
        if (a[1] > z) != (b[1] > z) and x < (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) + a[0]: hit = not hit
        j = i
    return hit
def fill(poly, step, rng, margin=.6):
    """Delaunay triangles of a polygon with a jittered grid inside."""
    pts = [Vector((p[0], p[1])) for p in poly]
    xs, zs = [p.x for p in pts], [p.y for p in pts]
    x = min(xs)
    while x < max(xs):
        z = min(zs)
        while z < max(zs):
            q = (x + rng.uniform(-.36, .36) * step, z + rng.uniform(-.36, .36) * step)
            if inside(q[0], q[1], poly) and min(math.hypot(q[0] - p.x, q[1] - p.y) for p in pts[:len(poly)]) > step * margin: pts.append(Vector(q))
            z += step
        x += step
    n = len(poly)
    verts, _, faces, *_ = geometry.delaunay_2d_cdt(pts, [(i, (i + 1) % n) for i in range(n)], [], 0, .001)
    keep = []
    for f in faces:
        c = [sum(verts[i][k] for i in f) / 3 for k in (0, 1)]
        if inside(c[0], c[1], poly): keep.append([(verts[i].x, verts[i].y) for i in f])
    return keep

@make("Island", 8)
def _(s):
    rng = s.rng
    height = {}
    beach = [(x, z) for x, z, k in EDGE if k == "b"]
    def y(p):
        key = (round(p[0], 2), round(p[1], 2))
        if key not in height: height[key] = -rng.uniform(.02, .3)
        return height[key]
    def tone(n, c):
        near = min(math.hypot(c.x - x, c.z - z) for x, z in beach)
        if near < 7: return pick(rng, "Sand", "Sand", "SandWet")
        k = noise(c.x, c.z) + rng.uniform(-.35, .35)
        return "LeafLight" if k > .5 else "LeafSoft" if k > -.15 else "Leaf" if k > -.7 else "LeafDeep"
    s.sheet([[(p[0], y(p), p[1]) for p in f] for f in fill([(x, z) for x, z, _ in EDGE], 9, rng)], tone)
    out = outward(EDGE)
    rows = [[], [], [], []]
    kinds = [k for _, _, k in EDGE]
    for i, ((x, z, kind), (ox, oz)) in enumerate(zip(EDGE, out)):
        run = min((k for k in range(1, 9) if "c" in (kinds[i - k], kinds[(i + k) % len(kinds)])), default=9)
        w = min(1, .3 + run * .24)
        if kind == "b": steps = ((0, None), (5 * w, -1.6), (11 * w, -3.8), (18 * w, -6.4))
        else: steps = ((0, None), (1.6, -1.1), (rng.uniform(1.4, 3.4), -4), (rng.uniform(3, 5), -8))
        for row, (d, h) in zip(rows, steps):
            row.append((x + ox * d, y((x, z)) if h is None else h + rng.uniform(-.35, .35), z + oz * d))
    n = len(EDGE)
    for r in range(3):
        quads = []
        for i in range(n):
            j = (i + 1) % n
            a, b, c, d = rows[r][i], rows[r][j], rows[r + 1][j], rows[r + 1][i]
            sand = EDGE[i][2] == "b" and EDGE[j][2] == "b"
            for tri in ((a, b, c), (a, c, d)):
                bm = bmesh.new()
                f = bm.faces.new([bm.verts.new(to_blender(p)) for p in tri])
                f.normal_update()
                facing = to_roblox(f.normal)
                m = out[i]
                if facing.x * m[0] + facing.z * m[1] + facing.y * .8 < 0: f.normal_flip()
                color = pick(rng, "Sand", "Sand", "SandWet") if sand and r < 2 else "SandWet" if sand else pick(rng, "Leaf", "LeafDeep", "LeafSoft") if r == 0 else pick(rng, "RockBody", "RockLight", "RockLight", "RockBody") if r == 1 else pick(rng, "RockDeep", "RockBody")
                s.add(bm, color, fix=False)

BAY = [(-190, -70), (-176, 10), (-160, 70), (-120, 104), (-60, 112), (0, 106), (50, 100), (110, 88), (156, 60), (182, 14), (190, -40), (168, -92), (120, -126), (50, -146), (-30, -146), (-100, -136), (-160, -112)]
@make("Lagoon", 12)
def _(s):
    rng = s.rng
    poly = [(x, z) for x, z, _ in smooth([(x, z, "c") for x, z in BAY], 26, 2)]
    land = [(x, z) for x, z, _ in EDGE]
    def tone(n, c):
        d = coast_distance(c.x, c.z) + rng.uniform(-3, 3)
        if inside(c.x, c.z, land): return "Lagoon"
        reach = 1.35 if c.x > 30 and c.z > -20 else 1
        return "LagoonLight" if d < 9 * reach else "Lagoon" if d < 30 * reach else "LagoonDeep" if d < 47 * reach else "OceanLight"
    faces = [f for f in fill(poly, 13, rng) if coast_distance(sum(p[0] for p in f) / 3, sum(p[1] for p in f) / 3) < 9 or not inside(sum(p[0] for p in f) / 3, sum(p[1] for p in f) / 3, land)]
    s.sheet([[(p[0], 0, p[1]) for p in f] for f in faces], tone)
    # Broken foam line and shallow reefs.
    out = outward(EDGE)
    for i in range(len(EDGE)):
        j = (i + 1) % len(EDGE)
        if rng.random() < .3: continue
        kind = EDGE[i][2]
        d1, w = (13.6 if kind == "b" else 4.6), rng.uniform(.7, 1.7)
        a, b, oa, ob = EDGE[i], EDGE[j], out[i], out[j]
        if EDGE[j][2] != kind: continue
        s.sheet([[(a[0] + oa[0] * d1, .1, a[1] + oa[1] * d1), (b[0] + ob[0] * d1, .1, b[1] + ob[1] * d1), (b[0] + ob[0] * (d1 + w * .5), .1, b[1] + ob[1] * (d1 + w * .5)), (a[0] + oa[0] * (d1 + w), .1, a[1] + oa[1] * (d1 + w))]], "Foam")
    for x, z, r in ((72, 26, 9), (90, 44, 7), (66, 52, 6), (112, 22, 8), (-20, 84, 8), (24, 80, 6), (-84, 84, 9), (-146, 20, 7), (150, -8, 6), (84, 12, 5)):
        ring = blob(rng, x, z, r, r * .66, 9)
        inner = [(x + (p[0] - x) * .6, z + (p[1] - z) * .6) for p in ring]
        for k in range(9):
            m = (k + 1) % 9
            s.sheet([[(ring[k][0], .08, ring[k][1]), (ring[m][0], .08, ring[m][1]), (inner[m][0], .22, inner[m][1]), (inner[k][0], .22, inner[k][1])]], pick(rng, "Sage", "Mint", "Sage"))
        s.sheet([[(p[0], .22, p[1]) for p in inner]], "Sage")

@make("SeaTile", 13)
def _(s):
    # 512 x 448, the size of one plot. The border is flat so tiles meet without a seam.
    nx, nz, rng = 20, 18, s.rng
    pts = {}
    for i in range(nx + 1):
        for j in range(nz + 1):
            rim = i in (0, nx) or j in (0, nz)
            x, z = -256 + i * 512 / nx, -224 + j * 448 / nz
            pts[i, j] = (x, 0, z) if rim else (x + rng.uniform(-7, 7), rng.uniform(-.45, .45), z + rng.uniform(-7, 7))
    tris = []
    for i in range(nx):
        for j in range(nz):
            a, b, c, d = pts[i, j], pts[i + 1, j], pts[i + 1, j + 1], pts[i, j + 1]
            tris += [(a, b, c), (a, c, d)] if (i + j) % 2 else [(a, b, d), (b, c, d)]
    s.sheet(tris, lambda n, c: pick(rng, "Ocean", "Ocean", "Ocean", "OceanLight"))
    for i in range(46):
        x, z, w = rng.uniform(-240, 240), rng.uniform(-210, 210), rng.uniform(3, 8)
        s.sheet([[(x - w, .5, z), (x, .5, z - .35), (x + w, .5, z + .1), (x, .5, z + .4)]], "Mist" if i % 2 else "Haze")

@make("Falls", 14)
def _(s):
    # Two drops of water, 7 wide and 40 high in total, with a ledge in between.
    rng = s.rng
    def drop(x, y1, y2, z, w, lean):
        n, rows = 5, []
        for k in range(5):
            t = k / 4
            rows.append([(x - w / 2 + w * i / n, y1 + (y2 - y1) * t, z + lean * math.sin(t * pi / 2) + (.35 if (i + k) % 2 else 0)) for i in range(n + 1)])
        for a, b in zip(rows, rows[1:]):
            for i in range(n):
                bm = bmesh.new()
                f = bm.faces.new([bm.verts.new(to_blender(p)) for p in (a[i], b[i], b[i + 1], a[i + 1])])
                f.normal_update()
                if to_roblox(f.normal).z < 0: f.normal_flip()
                s.add(bm, ("Ice", "LagoonLight", "Foam", "LagoonLight", "Ice")[(i + rng.randrange(2)) % 5], fix=False)
        s.sheet([[(x - w * .7, y2 + .3, z + lean + 2.4), (x - w * .5, y2 + .3, z + lean - .6), (x + w * .5, y2 + .3, z + lean - .6), (x + w * .7, y2 + .3, z + lean + 2.4), (x, y2 + .3, z + lean + 3.6)]], "Foam")
    drop(0, 40, 20, 0, 6, 1.6)
    drop(1.5, 20, 0, 4, 8, 2)

# --- Research station ----------------------------------------------------------
def slot(s, x1, y1, z1, x2, y2, z2, color="Charge"):
    s.box(x1, y1, z1, x2, y2, z2, color, 0)
def hoop(s, x1, x2, z1, z2, y1, y2, t=.5, color="Build"):
    """Yellow clamp: two legs with chamfered shoulders over a body, seen along z."""
    c = min(1.1, (y2 - y1) * .3, (x2 - x1) * .3)
    outer = [(x1, y1), (x1, y2 - c), (x1 + c, y2), (x2 - c, y2), (x2, y2 - c), (x2, y1)]
    inner = [(x2 - t, y1), (x2 - t, y2 - c - t * .4), (x2 - c - t * .4, y2 - t), (x1 + c + t * .4, y2 - t), (x1 + t, y2 - c - t * .4), (x1 + t, y1)]
    s.profile_z(outer + inner, z1, z2, color)

@make("Wall12")
def _(s):
    s.box(-6, 0, -1.1, 6, .95, 1.1, "Basalt", .22, "Steel")
    s.box(-6, .8, -.72, 6, 3.7, .72, "Hull", .1)
    s.box(-5.5, 1.15, -.98, 5.5, 3.3, .98, "Ceramic", .3, "Paper")
    s.box(-2.2, 1.5, -1.08, 2.2, 2.2, 1.08, "Hull", .16, "HullLight")
    s.box(-6, 3.5, -1.05, 6, 4.35, 1.05, "HullLight", .26, "Rim")
    for x in (-4.6, 4.6): s.box(x - .5, 3.3, -1.16, x + .5, 4.5, 1.16, "Build", .2)
@make("Wall6")
def _(s):
    s.box(-3, 0, -1.1, 3, .95, 1.1, "Basalt", .22, "Steel")
    s.box(-3, .8, -.72, 3, 3.7, .72, "Hull", .1)
    s.box(-2.5, 1.15, -.98, 2.5, 3.3, .98, "Ceramic", .3, "Paper")
    s.box(-1.3, 1.5, -1.08, 1.3, 2.2, 1.08, "Hull", .16, "HullLight")
    s.box(-3, 3.5, -1.05, 3, 4.35, 1.05, "HullLight", .26, "Rim")
@make("Pillar")
def _(s):
    s.box(-1.7, 0, -1.7, 1.7, 1, 1.7, "Basalt", .3, "Steel")
    s.box(-1.3, .9, -1.3, 1.3, 4.6, 1.3, "Hull", .3, "HullLight", (.9, .9))
    s.box(-1.55, 4.3, -1.55, 1.55, 5.3, 1.55, "Ceramic", .34, "Paper")
    for a in range(4):
        c, n = math.cos(a * pi / 2), math.sin(a * pi / 2)
        s.box(c * 1.35 - .3 - abs(n) * .3, 3.7, n * 1.35 - .3 - abs(c) * .3, c * 1.35 + .3 + abs(n) * .3, 4.7, n * 1.35 + .3 + abs(c) * .3, "Build", .12)
@make("Rail12")
def _(s):
    for y in (1.35, 2.7): s.tube([(-6, y, 0), (6, y, 0)], .17, 5, "Build")
    for x in (-5.4, -1.8, 1.8, 5.4):
        s.tube([(x, 0, 0), (x, 2.75, 0)], .19, 5, "Rail")
        s.box(x - .4, 0, -.4, x + .4, .35, .4, "Hull", .1)
@make("Bollard")
def _(s):
    s.box(-.8, 0, -.8, .8, .6, .8, "Basalt", .16, "Steel")
    s.box(-.52, .5, -.52, .52, 2.4, .52, "Hull", .14, None, (.85, .85))
    s.box(-.7, 3, -.7, .7, 3.5, .7, "Build", .18)
    for x in (-.45, .45):
        for z in (-.45, .45): s.box(x - .1, 2.3, z - .1, x + .1, 3.1, z + .1, "Hull", 0)
@make("Pedestal")
def _(s):
    # The front with the console looks towards +z. The egg stands at y = 1.3.
    s.lathe(0, 0, [(6.1, 0), (6.1, .55), (5.5, 1), (4.4, 1.02), (4.3, 1.32), (3.7, 1.32), (3.4, 1.1)], 8, lambda n, c: "HullLight" if n.y > .3 else "Hull", pi / 8)
    def around(a, r, w, prof, color):
        """Side profile [(distance outwards, height)] swept over width w at angle a."""
        c, n = math.cos(a), math.sin(a)
        s.loft([[((r + d) * c - k * n, y, (r + d) * n + k * c) for d, y in prof] for k in (-w / 2, w / 2)], color)
    for i in range(8):
        a = i * pi / 4
        if i % 2:
            # Yellow clamp: broad foot, shoulder leaning over the ring.
            around(a, 5, 2.9, [(1.9, 0), (1.9, 1.3), (1.1, 2.7), (.1, 3.3), (-1, 3.3), (-1.2, 2.7), (-.4, 2.3), (-.2, 1)], lambda n, c: "Rail" if n.y > .5 else "Build")
            around(a, 5, 1.5, [(2.1, .3), (2.1, 1.25), (1.5, 2.2), (1.1, 2.2), (1.1, .3)], lambda n, c: "HullLight" if n.y > .3 else "Hull")
        elif i == 2:
            around(a, 5.2, 3.4, [(1.6, 0), (1.6, 1.5), (.9, 2.1), (-.3, 2.1), (-.3, .5)], lambda n, c: "Rail" if n.y > .5 else "Build")
            around(a, 5.2, 2.2, [(1.75, .35), (1.75, 1.35), (1.5, 1.5), (1.5, .3)], "Shadow")
        else:
            around(a, 5.2, 3.4, [(1.2, 0), (1.2, 1.1), (.6, 1.6), (-.4, 1.6), (-.4, .5)], lambda n, c: "Paper" if n.y > .5 else "Ceramic")
            around(a, 5.2, 2, [(1.32, .35), (1.32, .85), (1.1, .95), (1.1, .3)], "Hull")
@make("Hopper")
def _(s):
    s.box(-3.3, 0, -3.3, 3.3, .8, 3.3, "Basalt", .25, "Steel")
    s.box(-2.8, .6, -2.8, 2.8, 2.9, 2.8, "Hull", .35, "HullLight", (.9, .9))
    def sq(r, y): return [(-r, y, -r), (r, y, -r), (r, y, r), (-r, y, r)]
    s.loft([sq(2.3, 2.7), sq(4.2, 6), sq(4.4, 6.1), sq(4.4, 6.7), sq(4, 6.7), sq(3.7, 6), sq(2.1, 4.1)], lambda n, c: "Rim" if c.y > 5.95 else "Shadow" if n.y > .2 else "Steel")
    for x in (-3.1, 3.1): s.box(x - .5, .3, -1.1, x + .5, 3.6, 1.1, "Build", .25, "Rail")
    s.box(-1.7, 1.1, -3.05, 1.7, 2.2, -2.55, "Shadow", .12)
    s.box(3, 2.2, -1.5, 5.6, 4.2, 1.5, "Hull", .3, "HullLight")
@make("Press")
def _(s):
    # x -4.6 .. 4.6, output on +x. Outlet y 0.3 - 4.7 stays open for the moving stamp.
    s.box(-4.6, 0, -4, 4.6, 1, 4, "Basalt", .28, "Steel")
    s.box(-4.3, .8, -3.6, 3.4, 6.4, 3.6, "Hull", .4, "HullLight")
    for z in (-3.5, 3.5):
        s.box(-3.6, 1.5, z - .35, .6, 5.4, z + .35, "Ceramic", .3, "Paper")
        s.box(-2.8, 3.6, z - .45, -.4, 4.5, z + .45, "Shadow", .12)
        s.box(1.1, 1.4, z - .3, 2.9, 4.4, z + .3, "Steel", .2, "Rim")
        s.box(3, .6, z - .5, 4.7, 6.2, z + .5, "HullLight", .24, "Rim")
    s.profile_z([(-3.9, 6.1), (-3.2, 7.4), (1.6, 7.4), (4.3, 5.9), (4.3, 5.2), (-3.9, 5.2)], -3.1, 3.1, lambda n, c: "Rim" if n.y > .8 else "Steel")
    for z in (-2.6, 2.2): hoop(s, -4.5, 3.7, z, z + .8, 2.6, 7.9, .55)
    s.box(3.3, 1, -3, 3.9, 4.8, 3, "Shadow", .05)
@make("PressTwo")
def _(s):
    # Second stage: two small vats and pipes on the roof (foot at the roof, y = 0).
    s.box(-3.6, -.4, -2.6, 1.4, .5, 2.6, "HullLight", .2, "Rim")
    for x in (-2.4, .2):
        s.cyl(x, 0, .4, 1, 1.25, 1.25, 8, "Hull")
        s.cyl(x, 0, 1, 2.9, 1, 1, 8, lambda n, c: "LagoonLight" if n.x + n.z > 0 else "Charge")
        s.cyl(x, 0, 2.9, 3.5, 1.3, .9, 8, "Ceramic")
    s.tube([(-2.4, 3.3, 0), (-2.4, 4.2, 0), (-1.8, 4.7, 0), (-.4, 4.7, 0), (.2, 4.2, 0), (.2, 3.3, 0)], .3, 6, "Rim")
    s.tube([(.6, 1.4, 2), (2.6, 1.4, 2), (3.1, .8, 2), (3.1, -1.5, 2)], .34, 6, "Build")
@make("PressThree")
def _(s):
    # Third stage: thermal core with glowing vents and a tapered chimney.
    s.box(-3.8, -.4, -2.9, 2, .6, 2.9, "HullLight", .2, "Rim")
    s.lathe(-1, 0, [(2.7, .4), (2.9, 1.4), (2.9, 3.6), (2.1, 5), (1.5, 5.6), (1.5, 7), (1.9, 7.4)], 8, lambda n, c: "Ceramic" if c.y < 3.6 and c.y > 1.4 else "Hull" if n.y < .5 else "HullLight", pi / 8)
    for i in range(8):
        a = i * pi / 4
        s.box(-1 + math.cos(a) * 2.72 - .5, 1.7, math.sin(a) * 2.72 - .16, -1 + math.cos(a) * 2.72 + .5, 3.3, math.sin(a) * 2.72 + .16, "Feed", .06, None, None, -a + pi / 2)
    for a in (pi / 8, pi / 8 + pi): s.box(-1 + math.cos(a) * 2.9 - .4, .2, math.sin(a) * 2.9 - .4, -1 + math.cos(a) * 2.9 + .4, 5.2, math.sin(a) * 2.9 + .4, "Build", .16)
    s.tube([(1.4, 1.6, -2), (3, 1.6, -2), (3.4, 1.1, -2), (3.4, -1.6, -2)], .36, 6, "Danger")
@make("Belt")
def _(s):
    # x -2.9 .. 2.9 at the press side, surface at y 1.35.
    s.box(-2.9, .75, -2.2, 2.9, 1.3, 2.2, "Hull", .14)
    s.box(-2.9, 1.15, -1.75, 2.9, 1.38, 1.75, "Shadow", .04)
    for i in range(5): s.box(-2.5 + i * 1.2, 1.3, -1.7, -2.2 + i * 1.2, 1.44, 1.7, "HullLight", 0)
    for z in (-2.05, 2.05):
        s.box(-2.9, .5, z - .25, 2.9, 1.75, z + .25, "Steel", .16, "Rim")
        for x in (-1.6, 1.2): s.box(x - .6, .85, z - .3, x + .6, 1.25, z + .3, "Charge", .05)
        for x in (-2.2, 2.1): s.box(x - .35, 0, z - .35, x + .35, .8, z + .35, "Basalt", .1)
@make("Tray")
def _(s):
    s.box(-2.2, 0, -4.2, 2.2, .55, 4.2, "Basalt", .18, "Steel")
    s.box(-2.1, .45, -4.1, 2.1, .86, 4.1, "HullLight", .12, "Rim")
    for z in (-4.05, 4.05): s.box(-2.3, .2, z - .3, 2.3, 1.75, z + .3, "Build", .22, "Rail")
    s.box(1.95, .3, -3.9, 2.3, 1.05, 3.9, "Steel", .1, "Rim")
@make("Vat")
def _(s):
    s.lathe(0, 0, [(2.6, 0), (2.6, .7), (2.2, 1.1), (2.2, 1.5)], 8, lambda n, c: "HullLight" if n.y > .3 else "Hull", pi / 8)
    s.lathe(0, 0, [(2.2, 6.9), (2.45, 7.2), (2.45, 7.9), (1.6, 8.5)], 8, lambda n, c: "Rim" if n.y > .4 else "HullLight", pi / 8)
    for i in range(4):
        a = i * pi / 2 + pi / 8
        s.box(math.cos(a) * 2.1 - .16, 1.3, math.sin(a) * 2.1 - .16, math.cos(a) * 2.1 + .16, 7.1, math.sin(a) * 2.1 + .16, "Steel", 0)
        s.box(math.cos(a) * 2.45 - .42, 0, math.sin(a) * 2.45 - .42, math.cos(a) * 2.45 + .42, 1.35, math.sin(a) * 2.45 + .42, "Build", .14)
    s.cyl(0, 0, 8.4, 9, .7, .7, 8, "Steel")
@make("PipeArch")
def _(s):
    # From (0,0,0) up and over to x = 6.
    s.tube([(0, 0, 0), (0, 2, 0), (.8, 2.9, 0), (5.2, 2.9, 0), (6, 2, 0), (6, 0, 0)], .5, 7, "Rim")
    for p in ((0, .9), (6, .9)): s.cyl(p[0], 0, p[1] - .3, p[1] + .3, .72, .72, 8, "Build")
    s.box(2.4, 2.3, -.7, 3.2, 3.5, .7, "Build", .12)
@make("Bed")
def _(s):
    s.box(-3.6, 0, -3.4, 3.6, .55, 3.4, "Hull", .16, "HullLight")
    s.box(-3.1, .3, -2.9, 3.1, .62, 2.9, "Soil", .1, "BarkDeep")
    for i in range(3): s.box(-2.8, .5, -2.2 + i * 1.8, 2.8, .78, -1.4 + i * 1.8, "BarkDeep", .2)
    for x in (-3.4, 3.4): s.box(x - .3, .05, -.8, x + .3, .7, .8, "Build", .1)

def gate(s, w, h, p, d, big):
    """Portal around an opening of w x h. p = pylon width, d = depth. The front looks towards +z."""
    c = w * .2
    x2 = w / 2 + p
    outer = [(-x2, 0), (-x2 + p * .12, h * .72), (-x2 + p * .75, h + p * .78), (x2 - p * .75, h + p * .78), (x2 - p * .12, h * .72), (x2, 0)]
    inner = [(w / 2, 0), (w / 2, h - c), (w / 2 - c, h), (-w / 2 + c, h), (-w / 2, h - c), (-w / 2, 0)]
    def ring(o, i, z1, z2, color):
        n = len(o)
        for k in range(n - 1):
            a, b = o[k], o[k + 1]
            e, f = i[n - 1 - k], i[n - 2 - k]
            s.profile_z([a, b, f, e], z1, z2, color)
    ring(outer, inner, -d / 2, d / 2, lambda n, c: "HullLight" if n.y > .4 else "Basalt" if c.y < h * .12 else "Hull")
    def scale(points, k, lift): return [(x * k, y * k + lift if y else 0) for x, y in points]
    mid = [((a[0] + b[0]) / 2, (a[1] + b[1]) / 2) for a, b in zip(outer, inner[::-1])]
    face = [(a[0] * .55 + m[0] * .45, a[1] * .55 + m[1] * .45) for a, m in zip(outer, mid)]
    edge = [(a[0] * .4 + b[0] * .6, a[1] * .4 + b[1] * .6) for a, b in zip(outer, inner[::-1])]
    ring(face, edge[::-1], d / 2 - .2, d / 2 + .7, lambda n, c: "Paper" if n.y > .5 else "Ceramic")
    # Yellow clamps on both pylons and a block over the arch.
    for side in (-1, 1):
        x = side * (w / 2 + p * .5)
        for y in (h * .14, h * .56): s.box(x - p * .56, y, -d / 2 - .4, x + p * .56, y + p * .34, d / 2 + 1.1, "Build", .5, "Rail")
        s.box(x - p * .7, 0, -d / 2 - .8, x + p * .7, h * .09, d / 2 + 1.4, "Basalt", .5, "Steel")
        if big:
            s.box(side * (w / 2 + p) - 1.6, h * .3, -d * .35, side * (w / 2 + p) + 1.6, h * .86, d * .35, "HullLight", .6, "Rim", (.7, .8))
            s.box(side * (w / 2 + p * .55) - 1.1, h * .24, d / 2 + .4, side * (w / 2 + p * .55) + 1.1, h * .5, d / 2 + 1, "Shadow", .2)
    s.box(-w * .16, h + p * .1, -d / 2 - .5, w * .16, h + p * .95, d / 2 + 1.2, "Build", .6, "Rail")
    s.box(-w * .11, h + p * .3, d / 2 + 1, w * .11, h + p * .72, d / 2 + 1.5, "Shadow", .15)
@make("GateOne")
def _(s): gate(s, 26, 28, 7, 6, False)
@make("GateTwo")
def _(s): gate(s, 38, 43, 9, 8, True)

def round_storey(s, r, y1, y2, sides=12):
    s.lathe(0, 0, [(r, y1), (r, y1 + (y2 - y1) * .22)], sides, "Hull", pi / sides)
    s.lathe(0, 0, [(r * .94, y1 + (y2 - y1) * .2), (r * .94, y1 + (y2 - y1) * .74)], sides, lambda n, c: "Lagoon" if (int(math.atan2(c.z, c.x) * 3) % 2) else "ScaleLight", pi / sides)
    s.lathe(0, 0, [(r, y1 + (y2 - y1) * .72), (r * 1.09, y1 + (y2 - y1) * .8), (r * 1.09, y2 - .4), (r * .98, y2)], sides, lambda n, c: "Paper" if n.y > .4 else "Ceramic" if c.y > y1 + (y2 - y1) * .8 else "CeramicShade", pi / sides)
    for i in range(sides):
        a = i * tau / sides + pi / sides
        s.box(math.cos(a) * r * .95 - .24, y1 + .4, math.sin(a) * r * .95 - .24, math.cos(a) * r * .95 + .24, y2 - 1, math.sin(a) * r * .95 + .24, "Hull", 0)
@make("LabBase")
def _(s):
    s.lathe(0, 0, [(11.4, 0), (11.4, .8), (10.8, 1.2)], 12, lambda n, c: "Steel" if n.y > .3 else "Basalt", pi / 12)
    round_storey(s, 10, .9, 8.4)
    # Entrance on -x.
    s.box(-12, 0, -2.8, -8.6, 6.4, 2.8, "Hull", .4, "HullLight")
    hoop_points = [(-3.2, 0), (-3.2, 5.6), (-2.2, 6.9), (2.2, 6.9), (3.2, 5.6), (3.2, 0), (2.3, 0), (2.3, 5.2), (1.8, 6), (-1.8, 6), (-2.3, 5.2), (-2.3, 0)]
    s.loft([[(-12.6, y, z) for z, y in hoop_points], [(-11.4, y, z) for z, y in hoop_points]], "Build")
    s.box(-12.2, .2, -1.9, -11.8, 5.2, 1.9, "Shadow", .1)
    for i in range(3):
        a = [pi / 2, 0, -pi / 2][i]
        s.box(math.cos(a) * 10.8 - 1.6, 6.9, math.sin(a) * 10.8 - .5, math.cos(a) * 10.8 + 1.6, 7.9, math.sin(a) * 10.8 + .5, "Lab", .16, None, None, -a + pi / 2)
@make("LabTop")
def _(s):
    round_storey(s, 7.6, 0, 6.4)
    s.lathe(0, 0, [(5, 6.2), (5, 7.4), (4.2, 8)], 8, lambda n, c: "Rim" if n.y > .3 else "HullLight", pi / 8)
    for i in range(4):
        a = i * pi / 2 + pi / 4
        s.box(math.cos(a) * 8.2 - 1.2, 4.9, math.sin(a) * 8.2 - .5, math.cos(a) * 8.2 + 1.2, 6, math.sin(a) * 8.2 + .5, "Build", .16, None, None, -a + pi / 2)
@make("Dish")
def _(s):
    s.lathe(0, 0, [(1.6, 0), (1.6, .6), (.9, 1), (.7, 3)], 8, lambda n, c: "HullLight" if n.y > .3 else "Hull")
    s.box(-.9, 2.6, -.6, .9, 4, .6, "Build", .2)
    # Bowl facing up and +x.
    tilt = .75
    axis, side, up = Vector((math.sin(tilt), math.cos(tilt), 0)), Vector((0, 0, 1)), Vector((math.cos(tilt), -math.sin(tilt), 0))
    base = Vector((.2, 4.2, 0))
    def ring(r, h): return [tuple(base + axis * h + (up * math.cos(i * tau / 10) + side * math.sin(i * tau / 10)) * r) for i in range(10)]
    s.loft([ring(.7, -.5), ring(3.2, .5), ring(5, 2.1), ring(5.1, 2.3), ring(4.8, 2.3), ring(3, .9), ring(.6, .2)], lambda n, c: "Paper" if n.dot(axis) > .2 else "CeramicShade")
    tip = base + axis * 4.6
    for i in range(3):
        a = i * tau / 3
        s.tube([tuple(base + axis * 1.6 + (up * math.cos(a) + side * math.sin(a)) * 3.9), tuple(tip)], .12, 4, "Steel")
    s.box(tip.x - .35, tip.y - .35, tip.z - .35, tip.x + .35, tip.y + .35, tip.z + .35, "Build", .1)
@make("Shed")
def _(s):
    # Workshop hall, 18 deep (x) and 18 wide (z), doors on -x.
    s.box(-9.4, 0, -9.4, 9.4, .7, 9.4, "Basalt", .25, "Steel")
    prof = [(-9, .5), (-9, 5.2), (-6.6, 8.6), (6.6, 8.6), (9, 5.2), (9, .5)]
    s.profile_x(prof, -8.4, 8.8, lambda n, c: "CeramicShade" if n.y > .9 else "Ceramic" if n.y > .2 else "HullLight" if abs(n.x) > .5 else "Hull")
    wide = [(-9.5, .4), (-9.5, 5.5), (-6.9, 9.2), (6.9, 9.2), (9.5, 5.5), (9.5, .4)]
    for x in (-9, -.4, 7.8): s.profile_x(wide, x, x + 1.4, lambda n, c: "Rim" if n.y > .8 else "HullLight" if n.y > .2 else "Hull")
    s.box(-9.4, .6, -5.6, -8.9, 6.6, 5.6, "Shadow", .1)
    for i in range(4): s.box(-9.65, .7 + i * 1.5, -5, -9.1, 2 + i * 1.5, 5, "Build", .12, "Rail")
    for z in (-5.6, 5.6): s.box(-9.9, .4, z - .5, -8.8, 7.2, z + .5, "Steel", .2, "Rim")
    s.box(-9.9, 6.6, -6.1, -8.8, 7.7, 6.1, "Steel", .2, "Rim")
    for x in (-5, 3.6): s.box(x - 1.6, 9, -2, x + 1.6, 9.9, 2, "HullLight", .24, "Rim")
    for z in (-9.15, 9.15):
        for x in (-4, 4): s.box(x - 2, 2.4, z - .16, x + 2, 4.2, z + .16, "Lagoon", .06)
@make("Crane")
def _(s):
    s.box(-3, 0, -3, 3, 1.6, 3, "Basalt", .35, "Steel")
    s.box(-2.2, 1.4, -2.2, 2.2, 3.4, 2.2, "Hull", .35, "HullLight")
    for x in (-1.3, 1.3):
        for z in (-1.3, 1.3): s.box(x - .3, 3, z - .3, x + .3, 19, z + .3, "Build", .08)
    for i in range(4):
        y = 4 + i * 4
        for z in (-1.3, 1.3):
            s.tube([(-1.3, y, z), (1.3, y + 3.4, z)], .16, 4, "Rail")
        for x in (-1.3, 1.3):
            s.tube([(x, y, 1.3), (x, y + 3.4, -1.3)], .16, 4, "Rail")
        s.box(-1.7, y + 3.4, -1.7, 1.7, y + 3.8, 1.7, "Hull", .1)
    s.box(-2.1, 18.8, -1.9, 2.1, 21.8, 1.9, "Build", .35, "Rail")
    s.box(1.9, 19.4, -1.3, 2.4, 21, 1.3, "Lagoon", .06)
    s.box(-2, 21.6, -.7, 15, 22.7, .7, "Build", .2, "Rail")
    s.box(-7.4, 21.4, -.9, -1.6, 22.9, .9, "Build", .2, "Rail")
    s.box(-8.4, 19.4, -1.6, -5.4, 22, 1.6, "Hull", .3, "HullLight")
    s.tube([(-6.6, 22.8, 0), (0, 26, 0), (13.6, 22.7, 0)], .15, 4, "Steel")
    s.box(-.4, 21.6, -.4, .4, 26.2, .4, "Build", .08)
    s.box(11.4, 20.9, -.9, 13.4, 21.8, .9, "Hull", .16)
    for z in (-.3, .3): s.tube([(12.4, 21, z), (12.4, 12, z)], .09, 4, "Shadow")
    s.box(11.7, 11, -.6, 13.1, 12.2, .6, "Build", .2)
@make("Observatory")
def observatory(s, dish=True):
    # Terrace, L-shaped building, stairs, mast. 26 wide, front towards +z.
    s.box(-14, -4, -8, 13, 2.4, 8, "Basalt", .5, "Steel")
    s.box(-13.6, 2.2, -7.6, 12.6, 2.9, 7.6, "Stone", .2, "StoneLight")
    s.box(-9, 2.8, -6.6, 9.4, 9.2, 3.4, "Hull", .4, "HullLight")
    s.box(-12.4, 2.8, -5.4, -8, 11.4, 2.4, "HullLight", .4, "Rim")
    s.box(-7.6, 4.6, 2.9, 2.8, 7.8, 3.75, "ScaleLight", .1)
    for i in range(5): s.box(-7.8 + i * 2.65, 4.3, 3.2, -7.4 + i * 2.65, 8.1, 3.95, "Hull", 0)
    s.box(-7, 5, 3.6, -5.6, 6.2, 3.85, "Charge", 0)
    s.box(4.4, 2.8, 3.1, 7.4, 7.6, 3.8, "Build", .14, "Rail")
    s.box(5.7, 3, 3.5, 6.1, 7.2, 3.95, "Hull", 0)
    s.box(-10, 8.8, -7.4, 10.6, 10.5, 4.6, "Ceramic", .45, "Paper")
    s.box(-13.2, 11, -6.2, -7.2, 12.3, 3.2, "Ceramic", .4, "Paper")
    s.box(3.6, 9.2, 4.3, 8.2, 10.1, 4.95, "Build", .14)
    s.box(-5.4, 10.4, -5.6, 7.6, 11.8, 1.8, "HullLight", .4, "Rim")
    # Mast.
    for dx in (-1.5, 1.5):
        for dz in (-1.5, 1.5): s.tube([(2.4 + dx, 11.6, -2 + dz), (2.4 + dx * .45, 23, -2 + dz * .45)], .24, 4, "Steel")
    for y, k in ((14.6, .86), (18.2, .66)): s.box(2.4 - 1.7 * k, y, -2 - 1.7 * k, 2.4 + 1.7 * k, y + .4, -2 + 1.7 * k, "Rim", .1)
    s.box(.4, 22.8, -4, 4.4, 23.9, 0, "Ceramic", .3, "Paper")
    for x in (1.2, 2.4, 3.6): s.box(x - .22, 23.6, -2.2, x + .22, 28.6 - abs(x - 2.4) * 1.4, -1.8, "Build", .06)
    # Dish on the roof. build_archipelago.py leaves it out, because there it turns by itself.
    if dish:
        s.cyl(-4.6, -1.6, 11.6, 13.6, .5, .4, 6, "Steel")
        axis, side, up = Vector((-.45, .7, .55)).normalized(), Vector((.77, 0, .63)).normalized(), None
        up = axis.cross(side).normalized()
        base = Vector((-4.6, 13.8, -1.6))
        def ring(r, h): return [tuple(base + axis * h + (up * math.cos(i * tau / 10) + side * math.sin(i * tau / 10)) * r) for i in range(10)]
        s.loft([ring(.5, -.3), ring(2.3, .5), ring(3.6, 1.7), ring(3.4, 1.8), ring(2.1, .8), ring(.4, .1)], lambda n, c: "Paper" if n.dot(axis) > .2 else "CeramicShade")
        s.tube([tuple(base), tuple(base + axis * 3.6)], .12, 4, "Steel")
    # Stairs and handrails.
    for i in range(6): s.box(4, -4, 7.6 + i * 1.1, 8, 1.9 - i * 1, 9 + i * 1.1, "Stone", .1, "StoneLight")
    for x in (3.7, 8.3):
        s.tube([(x, 5.2, 7.6), (x, .2, 13.6)], .17, 5, "Build")
        for t in (0, .5, 1): s.tube([(x, 5.2 - 5 * t, 7.6 + 6 * t), (x, 2.4 - 5.2 * t, 7.6 + 6 * t)], .17, 5, "Build")
    s.tube([(-13.2, 5.2, 7.2), (3.7, 5.2, 7.2)], .17, 5, "Build")
    for i in range(5): s.tube([(-13.2 + i * 4.2, 5.2, 7.2), (-13.2 + i * 4.2, 2.6, 7.2)], .17, 5, "Build")
@make("Dock")
def _(s):
    # 28 long along x from 0, 6 wide, deck at y = 0.
    s.box(0, -.9, -3, 28, -.25, 3, "Hull", .14)
    for i in range(14): s.box(i * 2 + .06, -.4, -3.2, i * 2 + 1.94, .05, 3.2, pick(s.rng, "Stone", "StoneLight", "StoneDeep"), .08)
    for i in range(5):
        for z in (-2.9, 2.9):
            x = 1.5 + i * 6.25
            s.box(x - .5, -7, z - .5, x + .5, 1.4, z + .5, "Basalt", .12)
            s.box(x - .62, 1.2, z - .62, x + .62, 1.9, z + .62, "Build", .18)
    for y in (1.3, 2.3): s.tube([(1.5, y, -2.9), (26.5, y, -2.9)], .14, 5, "Build")
    for i in range(5): s.tube([(1.5 + i * 6.25, 1.6, -2.9), (1.5 + i * 6.25, 2.5, -2.9)], .16, 5, "Rail")
@make("Boat")
def _(s):
    # 20 long, bow towards +x, waterline at y = 0.
    def hull(y, k, nose): return [(-9 * k, y, -3 * k), (4, y, -3.2 * k), (8 * k, y, -1.8 * k), (nose, y, 0), (8 * k, y, 1.8 * k), (4, y, 3.2 * k), (-9 * k, y, 3 * k)]
    s.loft([hull(-1.2, .86, 9), hull(1.1, .98, 10.6)], "Canopy")
    s.loft([hull(1.1, 1, 10.8), hull(1.5, 1.02, 11.1)], "Ceramic")
    s.loft([hull(1.5, .98, 10.8), hull(2.6, 1.02, 11.7)], lambda n, c: "Stone" if n.y > .8 else "Paper")
    s.box(-6, 2.5, -2.2, 4.4, 5.2, 2.2, "Paper", .3, None, (.9, .92))
    s.box(-4.9, 3.5, -2.28, 3.4, 4.6, 2.28, "Shell", .06, None, (.96, .97))
    s.box(3.6, 3.4, -1.7, 4.45, 4.6, 1.7, "Shell", .06, None, (.8, 1))
    s.box(-4.4, 5.1, -1.7, 1.8, 7.2, 1.7, "Paper", .3, None, (.84, .9))
    s.box(-3.4, 5.8, -1.72, 1.2, 6.8, 1.72, "Shell", .06, None, (.92, .94))
    s.box(-4.8, 7.1, -2, 1.6, 7.5, 2, "Ceramic", .12, "Paper")
    s.tube([(-2.6, 7.4, 0), (-2.6, 11, 0)], .16, 5, "Steel")
    s.box(-3.6, 9.4, -.2, -1.6, 9.8, .2, "Steel", .05)
    s.box(-2.85, 10.8, -.25, -2.35, 11.4, .25, "Build", .08)
    s.lathe(-7.4, 0, [(.9, 2.5), (.9, 3.2)], 6, "Build")
    for z in (-2.5, 2.5):
        for i in range(8):
            a, b = i * tau / 8, (i + 1) * tau / 8
            s.tube([(-1 + math.cos(a) * .7, 2.9 + math.sin(a) * .7, z), (-1 + math.cos(b) * .7, 2.9 + math.sin(b) * .7, z)], .2, 4, "Feed" if i % 2 else "Paper")
@make("Kiosk")
def _(s):
    # Upgrade terminal, screen side on -x.
    s.box(-2.3, 0, -3.4, 2.3, .7, 3.4, "Basalt", .22, "Steel")
    s.box(-1.5, .6, -2.8, 1.7, 3.4, 2.8, "Hull", .35, "HullLight")
    s.box(-2.1, 2.8, -2.9, 1.2, 3.5, 2.9, "Steel", .2, "Rim")
    for z in (-3.1, 3.1): s.box(-1.7, .4, z - .4, 1.9, 6.6, z + .4, "Build", .3, "Rail", (.5, 1))
    s.box(-.2, 3.2, -2.8, .8, 6.4, 2.8, "Hull", .2)
@make("IntakeHouse")
def _(s):
    # Arrival tunnel of the loot belt, 12 wide, belt towards +z.
    s.box(-6, 0, -2.4, 6, 1, 2.4, "Basalt", .25, "Steel")
    prof = [(-5.4, .6), (-5.4, 5), (-3.6, 7), (3.6, 7), (5.4, 5), (5.4, .6)]
    s.profile_z(prof, -2, 2, lambda n, c: "Ceramic" if n.y > .25 else "Hull")
    s.profile_z([(-3.4, .8), (-3.4, 4.2), (-2.4, 5.2), (2.4, 5.2), (3.4, 4.2), (3.4, .8)], 1.8, 2.2, "Shadow")
    hoop(s, -4.2, 4.2, 1.7, 2.9, .4, 6, .8)
    s.box(-3.2, 0, 2, 3.2, 1.05, 9.6, "Hull", .16)
    s.box(-2.7, .95, 2, 2.7, 1.25, 9.5, "Shadow", .04)
    for i in range(6): s.box(-2.6, 1.1, 2.7 + i * 1.2, 2.6, 1.36, 3 + i * 1.2, "HullLight", 0)
    for x in (-3, 3): s.box(x - .3, .4, 2, x + .3, 1.6, 9.7, "Steel", .14, "Rim")
@make("Quay", 21)
def _(s):
    # Paved platform over the lagoon (from the Operations Centre on). Coordinates are plot-local.
    rng = s.rng
    poly = [(40, -8), (74, -9), (107, -6), (108, 40), (99, 50), (40, 50)]
    s.prism(poly, -5.5, -1.1, lambda n, c: "BasaltDeep" if c.y < -4 else "Basalt")
    s.prism(poly, -1.3, -.12, lambda n, c: "StoneDeep" if n.y > .8 else "Steel", .3)
    xs, zs = [40 + i * 8.4 for i in range(9)], [-8 + i * 7.2 for i in range(9)]
    pt = {(i, j): (x + rng.uniform(-1.3, 1.3), z + rng.uniform(-1.1, 1.1)) for i, x in enumerate(xs) for j, z in enumerate(zs)}
    for i in range(8):
        for j in range(8):
            q = [pt[i, j], pt[i + 1, j], pt[i + 1, j + 1], pt[i, j + 1]]
            cx, cz = sum(p[0] for p in q) / 4, sum(p[1] for p in q) / 4
            q = [(cx + (p[0] - cx) * .965, cz + (p[1] - cz) * .96) for p in q]
            if not all(inside(p[0], p[1], poly) for p in q):
                q = [(min(max(p[0], 40.4), 107), min(max(p[1], -7.6), 49.2)) for p in q]
                if not all(inside(p[0], p[1], poly) for p in q): continue
            tone = pick(rng, "Stone", "Stone", "StoneLight", "StoneDeep")
            s.sheet([[(p[0], -.02, p[1]) for p in q]], tone)
    for i in range(7): s.box(46 + i * 9, -4.4, 49.6, 50 + i * 9, -2.2, 50.7, "HullLight", .2, "Rim")
    for i in range(5): s.box(107.4, -4.4, -2 + i * 9, 108.7, -2.2, 2 + i * 9, "HullLight", .2, "Rim")

# --- Loose props ---------------------------------------------------------------
@make("Crate")
def _(s):
    s.box(-2.2, 0, -1.2, 2.2, .3, 1.2, "Basalt", .1)
    s.box(-2.1, .2, -1.1, 2.1, 1.7, 1.1, "HullLight", .14, "Rim")
    s.box(-2.2, 1.6, -1.2, 2.2, 2.2, 1.2, "Ceramic", .2, "Paper")
    for x in (-1.35, 1.35): s.box(x - .24, .1, -1.28, x + .24, 2.3, 1.28, "Build", .1, "Rail")
    for z in (-1.14, 1.14): s.box(-.6, .75, z - .06, .6, 1.25, z + .06, "Shadow", 0)
@make("Drum")
def _(s):
    s.lathe(0, 0, [(.8, 0), (.8, .35), (.7, .45), (.7, 1.3)], 8, "HullLight", pi / 8)
    s.lathe(0, 0, [(.82, 1.3), (.82, 1.7)], 8, "Build", pi / 8)
    s.lathe(0, 0, [(.7, 1.7), (.7, 2.5), (.8, 2.6), (.8, 2.8), (.55, 2.95)], 8, lambda n, c: "Rim" if n.y > .4 else "HullLight", pi / 8)
@make("PowerBank")
def _(s):
    # Three upright cells on one plinth, terminals towards +z.
    s.box(-1.8, 0, -1.4, 1.8, .4, 1.4, "Basalt", .12, "Steel")
    for x in (-1.12, 0, 1.12):
        s.box(x - .48, .3, -1.1, x + .48, 2.3, 1, "Hull", .16, "HullLight", (.94, .8))
        s.box(x - .2, .8, .72, x + .2, 1.8, .98, "Charge", 0)
    s.box(-1.75, 2.1, -.7, 1.75, 2.55, .5, "Ceramic", .16, "Paper")
    for x in (-1.55, 1.55): s.box(x - .16, .3, -1.2, x + .16, 2.7, 1.1, "Build", .1, "Rail")
@make("Desk")
def _(s):
    # Control desk, operator side on +z.
    s.box(-3, 0, -1.2, 3, .4, 1.2, "Basalt", .12, "Steel")
    s.box(-2.7, .3, -1, 2.7, 1.7, .5, "Hull", .2, "HullLight")
    s.profile_x([(-1.1, 1.6), (-1.1, 2.7), (-.6, 2.7), (1.3, 1.9), (1.3, 1.6)], -3, 3, lambda n, c: "Steel" if n.y > .3 else "HullLight")
    for x, w in ((-1.9, .7), (0, .8), (1.9, .7)): s.box(x - w, 2.12, -.35, x + w, 2.2, .85, "Charge" if x else "Lagoon", 0, None, None, 0)
    for x in (-3, 3): s.box(x - .2, .2, -1.2, x + .2, 2.95, 1.2, "Build", .12, "Rail", (1, .7))
@make("Cart")
def _(s):
    s.box(-1.2, .7, -2.6, 1.2, 1.1, 2.6, "Steel", .12, "Rim")
    for x in (-1, 1):
        for z in (-1.8, 1.8): s.box(x - .18, 0, z - .42, x + .18, .84, z + .42, "Shadow", .2)
        s.tube([(x, 1, 2.5), (x, 2.7, 3)], .1, 4, "Build")
    s.tube([(-1, 2.7, 3), (1, 2.7, 3)], .1, 4, "Build")
    s.box(-1, 1.1, -2.3, 1, 2.2, -.3, "Ceramic", .16, "Paper")
    s.box(-.95, 1.1, 0, .95, 2, 1.9, "HullLight", .16, "Rim")
    s.box(-.8, 2.1, -2, .7, 3, -.7, "HullLight", .16, "Rim", None, .2)
    for z in (-1.3, .9): s.box(-1.06, 1.1, z - .2, 1.06, 2.28, z + .2, "Build", .08)
@make("Vent")
def _(s):
    # Round intake towards +z.
    def ring(r, z, turn=0): return [(r * math.cos(turn + i * tau / 10), 2.2 + r * math.sin(turn + i * tau / 10), z) for i in range(10)]
    s.loft([ring(1.9, -1.1), ring(2.2, -.6), ring(2.2, .7), ring(1.8, 1.1), ring(1.4, .6), ring(.5, .5)], lambda n, c: "Shadow" if c.z > .4 and math.hypot(c.x, c.y - 2.2) < 1.5 else "Build" if c.z > .7 else "HullLight")
    for i in range(5):
        a = i * tau / 5
        s.box(math.cos(a) * .9 - .5, 2.2 + math.sin(a) * .9 - .16, .55, math.cos(a) * .9 + .5, 2.2 + math.sin(a) * .9 + .16, .72, "Steel", 0)
    s.box(-.4, 1.8, .4, .4, 2.6, 1, "Rim", .12)
@make("BlastDoor")
def _(s):
    # Two leaves for a 26 x 28 opening; the narrow gap in the middle gets its light in the game.
    s.box(-13.4, 0, -.5, 13.4, 28.4, 0, "Shadow", 0)
    for side in (-1, 1):
        def x(a, b): return (a, b) if side > 0 else (-b, -a)
        a, b = x(.35, 13.4)
        s.box(a, 0, -.2, b, 28.2, .6, "Hull", .2)
        for i, (y1, y2) in enumerate(((1.8, 8.6), (9.8, 17.8), (19, 25.6))):
            a, b = x(1.5, 12)
            s.box(a, y1, .4, b, y2, 1.1, "Build", .5, "Rail")
            a, b = x(3, 10.6)
            s.box(a, y1 + 1.5, .9, b, y2 - 1.5, 1.35, "Wheat" if i % 2 else "Rail", .4, "Rail")
        a, b = x(.35, 1.3)
        s.box(a, 0, .4, b, 28, 1.3, "Ceramic", .2, "Paper")
        for k in range(4):
            a, b = x(1.6 + k * 3, 3.1 + k * 3)
            s.box(a, .3, .55, b, 1.4, .85, "Build" if k % 2 == 0 else "Shadow", 0)

# --- Raw material and food: small, faceted, full shapes that read at arm's length --------------
@make("PlantOrganic", 3)
def _(s):
    chisel(s, 0, 0, 0, .42, .62, .42, 9, lambda n, c: pick(s.rng, "Bio", "Sunleaf", "Leaf"), 5, .1)
    for i in range(6): s.blade((0, .1, 0), i * tau / 6, .95, .3, .95, .5, ("Bio", "Sunleaf") if i % 2 else ("Leaf", "Bio"), 2)
@make("PlantMutated", 4)
def _(s):
    chisel(s, 0, .1, 0, .46, .78, .46, 10, lambda n, c: pick(s.rng, "Bloom", "Agave", "Lab"), 8, .1)
    for i in range(7): s.blade((0, .05, 0), i * tau / 7 + .2, .9, .2, 1.05, .35, ("AgaveDeep", "Lab"), 2)
@make("PlantThermal", 5)
def _(s):
    chisel(s, 0, 0, 0, .72, .6, .68, 9, lambda n, c: pick(s.rng, "BasaltDeep", "Basalt"), 4)
    for i, (x, z, h, lean) in enumerate(((0, 0, 1.5, 0), (.34, .1, 1.05, .28), (-.34, .12, 1.15, -.26), (.05, -.36, .95, .05))):
        s.loft([[(x + .2 * math.cos(k * tau / 5), .3, z + .2 * math.sin(k * tau / 5)) for k in range(5)], [(x + lean * .6 + .16 * math.cos(k * tau / 5), h * .75, z + .16 * math.sin(k * tau / 5)) for k in range(5)],
                [(x + lean + .02 * math.cos(k * tau / 5), h, z + .02 * math.sin(k * tau / 5)) for k in range(5)]], lambda n, c: pick(s.rng, "Feed", "Iris", "Feed"))
def meal(s, tones, seed, r=.66):
    chisel(s, 0, -r * .78, 0, r, r * 1.62, r * .96, 16, lambda n, c: tones[0] if n.y > .5 else pick(s.rng, *tones[1:]), seed, .06)
@make("MealBasic", 6)
def _(s): meal(s, ("Peach", "Feed", "Feed", "Bridge"), 21)
@make("MealEnhanced", 7)
def _(s):
    meal(s, ("Iris", "Build", "Build", "Feed"), 22, .72)
    for i in range(3):
        a = i * tau / 3 + .4
        s.loft([[(math.cos(a) * .42 + .15 * math.cos(k * tau / 4), .2, math.sin(a) * .42 + .15 * math.sin(k * tau / 4)) for k in range(4)], [(math.cos(a) * .7 + .02 * math.cos(k * tau / 4), .95, math.sin(a) * .7 + .02 * math.sin(k * tau / 4)) for k in range(4)]], "Lab" if i else "Bloom")
@make("MealThermal", 8)
def _(s):
    meal(s, ("Iris", "Bridge", "Feed", "Barn"), 23, .76)
    for i in range(3):
        a = i * tau / 3
        s.box(math.cos(a) * .62 - .12, -.3, math.sin(a) * .62 - .12, math.cos(a) * .62 + .12, .5, math.sin(a) * .62 + .12, "BasaltDeep", .05, None, None, -a)

# --- Export ------------------------------------------------------------------
total = sum(m["tris"] for m in MANIFEST.values())
for name, m in MANIFEST.items(): print("MESH", name, m["tris"], m["size"], m["center"])
print("MESH total", len(MANIFEST), "meshes", total, "triangles")
if not ONLY:
    for o in bpy.data.objects: o.select_set(o in OBJECTS)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "facility-lowpoly.glb"), export_format="GLB", use_selection=True, export_apply=True, export_animations=False)
    with open(os.path.join(OUT, "facility-lowpoly.json"), "w", encoding="utf-8") as f: json.dump(MANIFEST, f, indent=1)
