# Builds the charging station: assets/upload/station/facility-station.glb + .json.
# blender --background --factory-startup --python build_station.py -- <kits folder> <palette.csv> <output folder> [mesh names]
# <kits folder> holds SciFi_Space, Dungeons_Realms and Mech_Pack. Their shapes are bought: the result stays out of Git.
# The training mech (Mech*) is modelled here from nothing, see design/Core-Loop/HATCHLING-MECH.md.
# Shapes are in studs (x east, y up, z south), foot at y = 0, on the palette of ArtTokens like build_lowpoly.py.
# Names in PLAIN carry no texture: the game gives them a colour, because it changes with what the station charges.
import bpy, bmesh, sys, os, json, math, colorsys
from mathutils import Vector, Matrix
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lowpoly as lp
from lowpoly import Shape, COLORS as C, mix, to_blender, to_roblox

KITS, CSV, OUT = sys.argv[sys.argv.index("--") + 1:][:3]
ONLY = sys.argv[sys.argv.index("--") + 4:]
bpy.ops.wm.read_factory_settings(use_empty=True)
lp.load_palette(CSV)
for name, value in {"Stone": mix(C["Shelf"], C["Sand"], .38), "StoneDeep": mix(C["Shelf"], C["Clay"], .22), "BuildDeep": mix(C["Build"], C["Clay"], .5)}.items():
    lp.INDEX[name] = len(C)
    C[name] = value
# The same correction as build_lowpoly.py: dark blue leans further to blue in Studio.
for name, k in {"Hull": .13, "HullLight": .13, "Steel": .1, "Shadow": .06}.items(): C[name] = mix(C[name], C["Clay"], k)
os.makedirs(OUT, exist_ok=True)
MAT = lp.palette_material(lp.palette_image(os.path.join(OUT, "station-palette.png")))
FLAT = bpy.data.materials.new("Plain")
FLAT.use_nodes = True
MANIFEST, OBJECTS, PLAIN = {}, [], []
pi, tau = math.pi, math.tau

def make(name, plain=False):
    def run(fn):
        if ONLY and name not in ONLY: return fn
        s = Shape(name, 1)
        fn(s)
        OBJECTS.append(s.finish(FLAT if plain else MAT, MANIFEST))
        if plain: PLAIN.append(name)
        return fn
    return run

# --- Kits ------------------------------------------------------------------------
FILES = {}
for pack in ("SciFi_Space", "Dungeons_Realms", "Mech_Pack"):
    for b, _, fs in os.walk(os.path.join(KITS, pack)):
        for f in fs:
            if f.lower().endswith(".fbx") and not f.startswith("._"): FILES.setdefault(f[:-4], (os.path.join(b, f), pack))
ATLAS = {}
def atlas(pack):
    """The picture with all colours of a kit, as rows of floats."""
    if pack not in ATLAS:
        found = [os.path.join(b, f) for b, _, fs in os.walk(os.path.join(KITS, pack)) for f in fs
                 if f.lower().endswith(".png") and "_01_a" in f.lower() and "emis" not in f.lower() and not f.startswith("._")]
        image = bpy.data.images.load(sorted(found, key=len)[0])
        ATLAS[pack] = (list(image.pixels), image.size[0], image.size[1])
    return ATLAS[pack]
def tone(rgb):
    """What a colour of a kit is with us: metal by its lightness, everything warm is amber."""
    h, s, v = colorsys.rgb_to_hsv(*rgb)
    if s > .45 and v > .45 and (h < .17 or h > .95): return "Build"
    if s > .5 and v > .5: return "Steel"
    return "Shadow" if v < .16 else "Hull" if v < .36 else "HullLight" if v < .5 else "Steel" if v < .68 else "Ceramic"
def piece(name, size=None, scale=1, at=(0, 0, 0), turn=0, lean=0, roll=0, swap=None, paint=None, stretch=(1, 1, 1)):
    """A kit model as a bmesh with a colour per facet, foot at `at`. size: its height in studs.
    turn goes around y, lean tips it towards +x, roll towards +z. paint(tone, normal, centre) may choose again."""
    path, pack = FILES["SM_" + name]
    before = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=path)
    new = [o for o in bpy.data.objects if o not in before]
    bpy.context.view_layer.update()
    meshes = [o for o in new if o.type == "MESH"]
    first = [o for o in meshes if "LOD0" in o.name] or [o for o in meshes if "LOD" not in o.name and "col" not in o.name.lower()] or meshes
    bm = bmesh.new()
    for o in first:
        me = o.data.copy()
        me.transform(o.matrix_world)
        bm.from_mesh(me)
        bpy.data.meshes.remove(me)
    for o in new: bpy.data.objects.remove(o)
    pixels, w, h = atlas(pack)
    uv = bm.loops.layers.uv.active
    tones = {}
    for f in bm.faces:
        u = sum(l[uv].uv.x for l in f.loops) / len(f.loops) % 1
        t = sum(l[uv].uv.y for l in f.loops) / len(f.loops) % 1
        i = (min(h - 1, int(t * h)) * w + min(w - 1, int(u * w))) * 4
        tones[f.index] = tone(pixels[i:i + 3])
    key = bm.faces.layers.string.new("kit")
    for f in bm.faces: f[key] = (swap or {}).get(tones[f.index], tones[f.index]).encode()
    lo = [min(v.co[i] for v in bm.verts) for i in range(3)]
    hi = [max(v.co[i] for v in bm.verts) for i in range(3)]
    k = size / (hi[2] - lo[2]) if size else scale
    mid = [(lo[i] + hi[i]) / 2 for i in range(3)]
    way = Matrix.Rotation(-roll, 4, "X") @ Matrix.Rotation(-lean, 4, "Z") @ Matrix.Rotation(turn, 4, "Y")
    for v in bm.verts:
        p = Vector(((v.co.x - mid[0]) * k * stretch[0], (v.co.z - lo[2]) * k * stretch[1], -(v.co.y - mid[1]) * k * stretch[2]))
        v.co = to_blender(way @ p + Vector(at))
    bm.normal_update()
    return bm
def put(s, bm, paint=None):
    """Adds a kit piece with its own colours. paint(tone, normal, centre) may change them."""
    key = bm.faces.layers.string.get("kit")
    layer = bm.faces.layers.int.new("tone")
    for f in bm.faces:
        t = f[key].decode()
        n, c = to_roblox(f.normal), to_roblox(f.calc_center_median())
        f[layer] = lp.INDEX[paint(t, n, c) if paint else t]
    for layers in (bm.loops.layers.uv, bm.loops.layers.color, bm.loops.layers.float_color):
        while len(layers): layers.remove(layers[0])
    me = bpy.data.meshes.new("tmp")
    bm.to_mesh(me)
    bm.free()
    s.bm.from_mesh(me)
    bpy.data.meshes.remove(me)
    return s

def blob(s, x, y, z, rx, ry, rz, sides, rows, color, turn=0, low=0, high=1):
    """Faceted round shape. low and high cut it off, as shares of its height."""
    ring = []
    for i in range(rows + 1):
        t = low + (high - low) * i / rows
        a = pi * (t - .5)
        r = max(.02, math.cos(a))
        ring.append([(x + rx * r * math.cos(turn + k * tau / sides), y + ry * math.sin(a), z + rz * r * math.sin(turn + k * tau / sides)) for k in range(sides)])
    return s.loft(ring, color)
def facet(top, side, under):
    return lambda n, c: top if n.y > .55 else under if n.y < -.35 else side

# --- Pylons: foot at the origin, leaning towards +x, where the Kaiju stands. tall is where the light jumps off ------
def coil(s, name, size, at, lean):
    """The coil of the dungeon kit. Its windings are amber, like everything the player builds."""
    bm = piece(name, size=size, at=at, lean=lean)
    base = Vector(at)
    axis = Vector((math.sin(lean), math.cos(lean), 0))
    width = max((to_roblox(v.co) - base - axis * (to_roblox(v.co) - base).dot(axis)).length for v in bm.verts)
    def paint(t, n, c):
        d = c - base
        h = d.dot(axis) / size
        r = (d - axis * d.dot(axis)).length / width
        if h > .42 and r > .52: return "Build" if n.dot(axis) > -.2 else "BuildDeep"
        return "Hull" if h > .42 else {"Build": "Ceramic", "Ceramic": "Ceramic", "Shadow": "Hull"}.get(t, "HullLight")
    return put(s, bm, paint)
SHELL = {"Shadow": "Hull", "Build": "Build"}
def pylon(s, tier):
    tall = (7.4, 12.5, 19)[tier - 1]
    k = (1, 1.3, 1.75)[tier - 1]
    put(s, piece("Prop_EnergyPort_01", size=1.15 * k, at=(0, 0, 0), stretch=(1.02, 1, 1.02), swap=SHELL), lambda t, n, c: "Ceramic" if n.y > .8 else "Build" if t == "Build" else "Hull" if n.y < .2 else "Steel")
    lean = math.atan(.13) * 1.5
    if tier == 1:
        put(s, piece("Bld_Wall_Corner_Pillar_Wide_01", size=4.1, at=(-.15, .8, 0), turn=pi, stretch=(1.05, 1, 1)), lambda t, n, c: "Ceramic" if abs(n.z) < .5 and n.y > -.3 else "Steel")
        coil(s, "Prop_Tech_Coil_Short_01", 3.1, (.42, 4.3, 0), lean)
    elif tier == 2:
        put(s, piece("Prop_Pillar_Detail_01", size=6.8, at=(-.1, 1, 0), turn=pi / 2, stretch=(1.15, 1, 1.15), swap=SHELL))
        for z in (-1, 1): put(s, piece("Prop_Battery_02", scale=1.25, at=(-.1, .95, z * 1.55), turn=pi / 2, swap=SHELL), lambda t, n, c: "Build" if n.y > .8 else "Hull")
        coil(s, "Prop_Tech_Coil_Tall_01", 5.9, (.55, 6.7, 0), lean)
    else:
        put(s, piece("Bld_Wall_Corner_Pillar_Wide_01", size=10.4, at=(-.5, 1.4, 0), turn=pi, stretch=(.74, 1, .74)), lambda t, n, c: "Ceramic" if abs(n.z) < .5 and n.y > -.3 else "Steel")
        put(s, piece("Prop_Pillar_Detail_01", size=8.6, at=(-.2, 1.6, 0), turn=pi / 2, stretch=(1.15, 1, 1.25), swap=SHELL))
        for z in (-1, 1): put(s, piece("Prop_Battery_03", scale=1.2, at=(-.2, 1.2, z * 2.1), turn=pi / 2, swap=SHELL))
        coil(s, "Prop_Tech_Coil_Tall_01", 9.2, (.9, 9.9, 0), lean)
for t in (1, 2, 3): make("StationPylon%d" % t)(lambda s, t=t: pylon(s, t))
@make("StationTip", plain=True)
def _(s): blob(s, 0, .5, 0, .5, .5, .5, 7, 5, "Paper")

# --- The plate in the lawn and its ring of light ---------------------------------------------------------------
def plate(s, r, sides):
    """A round floor of stone panels with a dark well in the middle, thin enough to walk over."""
    def ring(radius, y, off=0): return [(radius * math.cos((k + off) * tau / sides), y, radius * math.sin((k + off) * tau / sides)) for k in range(sides)]
    s.loft([ring(r, 0), ring(r, .1), ring(r - .22, .2)], lambda n, c: "Hull" if n.y < .5 else "Steel", cap=(False, False))
    faces, colors = [], {}
    bands = [(r - .22, r * .86, "Ceramic", "CeramicShade"), (r * .86, r * .8, "Hull", "Hull"), (r * .8, r * .46, "Stone", "StoneDeep"), (r * .46, r * .4, "Hull", "Hull"), (r * .4, 0, "Steel", "HullLight")]
    part = bmesh.new()
    layer = part.faces.layers.int.new("tone")
    for outer, inner, one, two in bands:
        for k in range(sides):
            a, b = k * tau / sides, (k + 1) * tau / sides
            quad = [(outer * math.cos(a), .2, outer * math.sin(a)), (outer * math.cos(b), .2, outer * math.sin(b)), (inner * math.cos(b), .2, inner * math.sin(b)), (inner * math.cos(a), .2, inner * math.sin(a))]
            if inner == 0: quad = quad[:3]
            f = part.faces.new([part.verts.new(to_blender(p)) for p in quad])
            f.normal_update()
            if f.normal.z < 0: f.normal_flip()
            f[layer] = lp.INDEX[one if k % 2 else two]
    me = bpy.data.meshes.new("tmp")
    part.to_mesh(me)
    part.free()
    s.bm.from_mesh(me)
    bpy.data.meshes.remove(me)
    # Four clamps hold it down: amber, like every handle in the base.
    for k in range(4):
        a = k * tau / 4 + tau / 8
        s.box((r - .55) * math.cos(a) - .62, .1, (r - .55) * math.sin(a) - .42, (r - .55) * math.cos(a) + .62, .38, (r - .55) * math.sin(a) + .42, "Build", .1, None, None, -a + pi / 2)
for t, (r, n) in enumerate(((5.7, 16), (9.3, 20), (13.7, 24)), 1):
    make("StationPlate%d" % t)(lambda s, r=r, n=n: plate(s, r, n))
    def halo(s, r=r * .83, n=n * 2, w=.2 + .06 * t):
        def ring(radius, y): return [(radius * math.cos(k * tau / n), y, radius * math.sin(k * tau / n)) for k in range(n)]
        rows = [ring(r - w, 0), ring(r - w, .1), ring(r + w, .1), ring(r + w, 0)]
        s.loft(rows, "Paper", cap=(False, False))
    make("StationHalo%d" % t, plain=True)(halo)

# --- The pipe ------------------------------------------------------------------------------------------------
@make("PipeBand")
def _(s):
    # Around the x axis: a collar with four bolts.
    def ring(r, x): return [(x, r * math.cos(k * tau / 10), r * math.sin(k * tau / 10)) for k in range(10)]
    s.loft([ring(.62, -.34), ring(.84, -.24), ring(.84, .24), ring(.62, .34)], lambda n, c: "Hull" if abs(n.x) < .4 else "Steel")
    for k in range(4):
        a = k * tau / 4 + tau / 8
        s.box(-.16, .8 * math.cos(a) - .16, .8 * math.sin(a) - .16, .16, .8 * math.cos(a) + .16, .8 * math.sin(a) + .16, "Build", .05)
@make("PipeJoint")
def _(s):
    blob(s, 0, 1, 0, 1, 1, 1, 8, 6, facet("Steel", "Hull", "Hull"), tau / 16)
    s.cyl(0, 0, .8, 1.2, 1.1, 1.1, 8, lambda n, c: "Build" if abs(n.y) < .5 else "Steel", tau / 16)
@make("PipeMouth")
def _(s):
    # Sucks the energy off the rack: a funnel upside down.
    s.lathe(0, 0, [(1.7, 0), (1.7, .3), (1.05, 1.1), (.8, 1.5)], 10, lambda n, c: "Build" if c.y < .32 and abs(n.y) < .5 else "Hull" if n.y < -.3 else "Ceramic")
@make("PipePost")
def _(s):
    put(s, piece("Prop_Detail_Pipe_Pillar_01", size=4.2, stretch=(1, 1, 1), swap=SHELL))
    s.box(-.3, 4, -.3, .3, 8.4, .3, lambda n, c: "HullLight" if abs(n.x) > .5 else "Hull", .08)
    s.box(-.75, 8.2, -.9, .75, 8.7, .9, "Build", .1)
    s.box(-.6, 8.6, -1, .6, 9, -.62, "Hull", .08).box(-.6, 8.6, .62, .6, 9, 1, "Hull", .08)

# --- The converter: three flasks go in, the tower mixes them, one colour comes out --------------------------------
@make("StationConverter")
def _(s):
    s.lathe(0, 0, [(2.35, 0), (2.35, .22), (2.1, .42)], 12, lambda n, c: "Ceramic" if n.y > .8 else "Hull", tau / 24)
    put(s, piece("Prop_Tech_Tower_01", size=5.9, at=(0, .4, 0), turn=pi / 4), lambda t, n, c: "Build" if t == "Build" else "Ceramic" if n.y > .45 and t != "Shadow" else {"Ceramic": "Ceramic", "Steel": "Steel"}.get(t, "Hull"))
FLASKS = [(1.86 * math.cos(a), 1.86 * math.sin(a)) for a in (-.95, 0, .95)]
@make("StationRack")
def _(s):
    # What holds the flasks, on the side of the player.
    for x, z in FLASKS:
        s.cyl(x, z, .4, .72, .5, .42, 8, "Hull")
        put(s, piece("Prop_Hose_01", scale=.52, at=(x * .72, 1.55, z * .72), turn=math.atan2(-z, x) + pi / 2), lambda t, n, c: "Hull")
@make("StationFlask", plain=True)
def _(s):
    s.lathe(0, 0, [(.2, 0), (.5, .28), (.6, .7), (.46, 1.1), (.2, 1.3)], 8, "Paper")
@make("StationCork")
def _(s):
    s.cyl(0, 0, 0, .28, .27, .27, 8, "Build").cyl(0, 0, .28, .44, .19, .15, 8, "Hull")

# --- The training mech: small, round, brave. Origin between its feet, looking at +z ----------------------------------
@make("MechChest")
def _(s):
    # Barrel body in two halves, with a dark waist and a dark rim around the core.
    blob(s, 0, 4.95, 0, 2.35, 2.05, 1.72, 10, 6, lambda n, c: "Build" if c.y > 4.2 else "Ceramic", tau / 20, .1, .93)
    s.lathe(0, 0, [(1.1, 2.3), (1.35, 2.5), (1.35, 3.05), (1.0, 3.3)], 10, "Hull", tau / 20)
    s.lathe(0, 0, [(1.0, 6.5), (1.25, 6.62), (1.1, 6.95)], 10, "Hull", tau / 20)
    def disc(r, z, n=10): return [(r * math.cos(k * tau / n), 5.05 + r * math.sin(k * tau / n), z) for k in range(n)]
    s.loft([disc(1.34, .9), disc(1.34, 1.72), disc(1.12, 1.98), disc(.92, 1.98), disc(.86, 1.62)], lambda n, c: "Hull" if n.z < .7 else "HullLight", cap=(False, True))
    # Shoulder plates, bolts and a wind-up key on its back: it is a toy, not a soldier.
    for x in (-1, 1):
        s.box(x * 1.55 - .55, 6.05, -.8, x * 1.55 + .55, 6.5, .8, "Ceramic", .16)
        s.box(x * 1.5 - .16, 3.62, 1.12, x * 1.5 + .16, 3.94, 1.46, "Hull", .06)
    s.box(-.18, 4.92, -2.5, .18, 5.28, -1.5, "Hull", .06)
    for x in (-1, 1):
        ring = [(x * .62 + .52 * math.cos(k * tau / 8), 5.1 + .62 * math.sin(k * tau / 8)) for k in range(8)]
        hole = [(x * .62 + .22 * math.cos(k * tau / 8), 5.1 + .28 * math.sin(k * tau / 8)) for k in range(8)]
        s.loft([[(a, b, -2.62) for a, b in hole], [(a, b, -2.82) for a, b in ring], [(a, b, -2.42) for a, b in ring], [(a, b, -2.42) for a, b in hole], [(a, b, -2.62) for a, b in hole]], lambda n, c: "Ocean", cap=(False, False))
@make("MechCore", plain=True)
def _(s): blob(s, 0, 5.05, 1.66, .88, .88, .62, 10, 5, "Paper", 0, .02, .98)
@make("MechHead")
def _(s):
    s.box(-1.12, 6.98, -.82, 1.12, 8.42, .95, lambda n, c: "Ceramic", .34)
    s.box(-.86, 7.42, .78, .86, 8.0, 1.1, "Shadow", .1)
    # Two friendly eyes, dull on purpose: only the core glows.
    for x in (-.4, .4): s.box(x - .15, 7.53, 1.02, x + .15, 7.89, 1.16, "Ice", .04)
    for x in (-1, 1): s.box(x * 1.2 - .2, 7.35, -.32, x * 1.2 + .2, 8.05, .42, "Build", .08)
    s.cyl(.62, -.2, 8.38, 9.25, .08, .06, 5, "Hull")
    blob(s, .62, 9.4, -.2, .24, .24, .24, 6, 4, "Build")
@make("MechLegs")
def _(s):
    for x in (-1, 1):
        s.cyl(x * .98, 0, .75, 2.75, .5, .58, 8, lambda n, c: "Hull")
        s.cyl(x * .98, 0, 1.35, 2.05, .74, .7, 8, "Ceramic")
        s.box(x * 1.05 - .82, 0, -.95, x * 1.05 + .82, .85, 1.5, facet("Steel", "Hull", "Hull"), .22, None, (.86, .8))
        s.box(x * 1.05 - .6, .1, 1.3, x * 1.05 + .6, .62, 1.72, "Build", .12)
def arm(s, x):
    blob(s, x * 2.75, 6.0, 0, .78, .78, .78, 8, 5, "Ceramic")
    s.tube([(x * 2.8, 5.9, .1), (x * 3.0, 4.9, .75), (x * 2.35, 5.0, 1.9)], .36, 7, "Hull")
    # A glove: round, a thumb on the inside and a cuff.
    s.tube([(x * 2.62, 4.95, 1.35), (x * 2.3, 5.02, 2.0)], .72, 8, "Paper")
    blob(s, x * 2.05, 5.15, 2.95, 1.16, 1.12, 1.18, 9, 6, lambda n, c: "Ocean" if n.y < .55 else "River")
    blob(s, x * 1.2, 5.45, 2.55, .46, .56, .62, 7, 4, "Ocean")
@make("MechArmL")
def _(s): arm(s, -1)
@make("MechArmR")
def _(s): arm(s, 1)

# --- Export ------------------------------------------------------------------
for name, m in MANIFEST.items(): print("MESH %-18s %5d %s %s" % (name, m["tris"], m["size"], m["center"]))
print("MESH total", len(MANIFEST), "meshes", sum(m["tris"] for m in MANIFEST.values()), "triangles, mech", sum(m["tris"] for n, m in MANIFEST.items() if n.startswith("Mech")))
for name in PLAIN: MANIFEST[name]["plain"] = True
if not ONLY:
    for o in bpy.data.objects: o.select_set(o in OBJECTS)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "facility-station.glb"), export_format="GLB", use_selection=True, export_apply=True, export_animations=False)
    with open(os.path.join(OUT, "facility-station.json"), "w", encoding="utf-8") as f: json.dump(MANIFEST, f, indent=1)
