# Pictures of facility-station.glb, put together like Modules.Station does it.
# blender --background --factory-startup --python preview_station.py -- <station folder> <out folder> [sheet] [tier1] [tier2] [tier3] [mech] [converter]
# The grey column stands for the Kaiju: 12, 20 and 32 studs high.
import bpy, sys, os, math, json
from mathutils import Matrix, Vector
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lowpoly import to_blender
SRC, OUT = sys.argv[sys.argv.index("--") + 1:][:2]
WANT = sys.argv[sys.argv.index("--") + 3:] or ["sheet", "tier1", "tier2", "tier3", "mech", "converter"]
bpy.ops.wm.read_factory_settings(use_empty=True)
os.makedirs(OUT, exist_ok=True)
INFO = json.load(open(os.path.join(SRC, "facility-station.json"), encoding="utf-8"))
bpy.ops.import_scene.gltf(filepath=os.path.join(SRC, "facility-station.glb"))
SOURCE = {o.name.split(".")[0]: o for o in bpy.data.objects if o.type == "MESH"}
for o in SOURCE.values(): o.hide_render = True
for m in bpy.data.materials:
    if m.use_nodes:
        for n in m.node_tree.nodes:
            if n.type == "BSDF_PRINCIPLED": n.inputs["Roughness"].default_value = .9
AXES = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # roblox -> blender
def hexa(h): return tuple(((int(h[i:i + 2], 16) / 255) ** 2.2) for i in (0, 2, 4)) + (1,)
MATS = {}
def color(h, glow=0, alpha=1):
    if (h, glow, alpha) not in MATS:
        m = bpy.data.materials.new(h)
        m.use_nodes = True
        b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        b.inputs["Base Color"].default_value = hexa(h)
        b.inputs["Roughness"].default_value = .9
        b.inputs["Alpha"].default_value = alpha
        if glow:
            b.inputs["Emission Color"].default_value = hexa(h)
            b.inputs["Emission Strength"].default_value = glow
        MATS[(h, glow, alpha)] = m
    return MATS[(h, glow, alpha)]
MADE = []
def put(name, x=0, y=0, z=0, turn=0, scale=1, paint=None, tip=None):
    o = SOURCE[name].copy()
    o.data = o.data.copy()
    o.hide_render = False
    bpy.context.scene.collection.objects.link(o)
    way = Matrix.Translation(Vector((x, y, z))) @ Matrix.Rotation(math.radians(turn), 4, "Y") @ (tip or Matrix.Identity(4)) @ Matrix.Scale(scale, 4) @ Matrix.Translation(Vector(INFO[name]["center"]))
    o.matrix_world = AXES @ way @ AXES.inverted()
    if paint:
        o.data.materials.clear()
        o.data.materials.append(paint)
    MADE.append(o)
    return o
def solid(kind, size, at, mat, turn=0):
    if kind == "box": bpy.ops.mesh.primitive_cube_add(size=1)
    else: bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=.5, depth=1)
    o = bpy.context.object
    o.scale = (size[0], size[2], size[1])
    o.location = to_blender(Vector(at))
    o.rotation_euler = (0, 0, math.radians(turn))
    o.data.materials.append(mat)
    MADE.append(o)
    return o
def tube(a, b, mat, r=.55):
    a, b = Vector(a), Vector(b)
    bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=r, depth=(b - a).length)
    o = bpy.context.object
    o.location = to_blender((a + b) / 2)
    o.rotation_euler = (to_blender(b) - to_blender(a)).to_track_quat("Z", "Y").to_euler()
    o.data.materials.append(mat)
    MADE.append(o)
def clear():
    while MADE: bpy.data.objects.remove(MADE.pop())

scene = bpy.context.scene
for e in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
    try: scene.render.engine = e; break
    except TypeError: pass
scene.render.resolution_x, scene.render.resolution_y = 1280, 720
scene.view_settings.view_transform = "Standard"
world = bpy.data.worlds.new("w")
scene.world = world
world.use_nodes = True
bg = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
bg.inputs[0].default_value, bg.inputs[1].default_value = hexa("B1D9E5"), .75
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
sun.data.energy, sun.data.angle = 3.1, .05
sun.rotation_euler = (math.radians(42), math.radians(-28), math.radians(20))
scene.collection.objects.link(sun)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
scene.collection.objects.link(cam)
scene.camera = cam
def shot(name, eye, look, fov=60):
    cam.location = to_blender(Vector(eye))
    cam.rotation_euler = (to_blender(Vector(look)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    cam.data.sensor_fit = "VERTICAL"
    cam.data.angle = math.radians(fov)
    scene.render.filepath = os.path.join(OUT, name + ".png")
    bpy.ops.render.render(write_still=True)
    print("SHOT", name)

GLOW = {1: "A5DF45", 2: "FF7A2A", 3: "3EC7FF"}
PLATES = {1: (-30.4, 5, 14), 2: (-27, 8.6, 11.6), 3: (-22, 13, 6.4)}
PYLON = {1: 7.4, 2: 12.5, 3: 19}
PIPE = [(-54.6, 4.6, 14), (-54.6, 9.6, 14), (-54.6, 9.6, 6), (-37.4, 9.6, 6), (-37.4, 7.4, 6)]
def station(t):
    glow = color(GLOW[t], 2.2)
    solid("box", (60, .4, 60), (-22, -.2, 6), color("65AC3F"))
    solid("box", (48, .5, 40), (-61.4, -.1, 14), color("F4EAD4"))
    x, r, z = PLATES[t]
    put("StationPlate%d" % t, x, .02, z)
    put("StationHalo%d" % t, x, .24, z, paint=glow)
    for zz, turn in ((6, -34), (22, 34)):
        put("StationPylon%d" % t, -37.4, 0, zz, turn)
        a = math.radians(turn)
        tall = PYLON[t]
        top = (-37.4 + tall * .13 * math.cos(a), tall - .4, zz - tall * .13 * math.sin(a))
        put("StationTip", *top, scale=(1, 1.35, 1.9)[t - 1], paint=glow)
    for a, b in zip(PIPE, PIPE[1:]):
        tube(a, b, color("9BF8FF", 0, .45))
        tube(a, b, glow, .2)
    for p in PIPE[1:-1]: put("PipeJoint", p[0], p[1] - 1, p[2])
    for k in range(1, 4): put("PipeBand", PIPE[2][0] + 17.2 * k / 4, 9.6, 6)
    put("PipeMouth", PIPE[0][0], PIPE[0][1] - .4, PIPE[0][2])
    put("PipePost", -45.6, 0, 6)
    solid("box", (.6, 1.5, 14), (-37, .75, 14), color("20364C"))
    if t > 1: converter(-45.2, .1, 19.6, 180)
    h = (12, 20, 32)[t - 1]
    solid("cyl", (h * .42, h * .8, h * .42), (x, h * .4, z), color("218F99"))
    solid("cyl", (2, 5, 1.4), (-41, 2.5, 13), color("F39974"))
def converter(x, y, z, turn=0):
    put("StationConverter", x, y, z, turn)
    put("StationRack", x, y, z, turn)
    a = math.radians(turn)
    for w, h in zip((-.95, 0, .95), ("3EC7FF", "FF7A2A", "DC91FF")):
        fx, fz = 1.86 * math.cos(w), 1.86 * math.sin(w)
        px, pz = fx * math.cos(a) + fz * math.sin(a), -fx * math.sin(a) + fz * math.cos(a)
        put("StationFlask", x + px, y + .72, z + pz, paint=color(h, 1.2))
        put("StationCork", x + px, y + 2, z + pz)
def mech(x=0, z=0, turn=0):
    for n in ("MechChest", "MechHead", "MechLegs", "MechArmL", "MechArmR"): put(n, x, 0, z, turn)
    put("MechCore", x, 0, z, turn, paint=color("28E4F2", 2.2))

if "sheet" in WANT:
    solid("box", (120, .4, 80), (0, -.2, 0), color("65AC3F"))
    x = -30
    for n in ("StationPylon1", "StationPylon2", "StationPylon3"): put(n, x, 0, 0, 0); x += 9
    converter(1, 0, 0, -90)
    mech(9, 0)
    put("PipePost", 15, 0, 0); put("PipeJoint", 18.5, 0, 0); put("PipeBand", 21.5, 1, 0); put("PipeMouth", 25, 0, 0)
    solid("cyl", (2, 5, 1.4), (5, 2.5, 3), color("F39974"))
    shot("sheet", (-3, 14, 46), (-3, 7, 0), 32)
    clear()
for t in (1, 2, 3):
    if "tier%d" % t not in WANT: continue
    station(t)
    shot("tier%d-player" % t, (-59, 13, 27), (-33, 6 + 2 * t, 11), 70)
    shot("tier%d-front" % t, (2 + 8 * t, 12 + 5 * t, 34 + 6 * t), (-34, 5 + 2 * t, 12), 55)
    clear()
if "mech" in WANT:
    solid("box", (120, .4, 80), (0, -.2, 0), color("65AC3F"))
    mech(-7, 0, 0); mech(0, 0, 60); mech(8, 0, 180)
    shot("mech", (0, 7, 21), (0, 4.6, 0), 45)
    clear()
if "converter" in WANT:
    solid("box", (120, .4, 80), (0, -.2, 0), color("F4EAD4"))
    converter(-4, 0, 0, -90); converter(4, 0, 0, -40)
    solid("cyl", (2, 5, 1.4), (0, 2.5, 1), color("F39974"))
    shot("converter", (0, 7, 15), (0, 3, 0), 45)
