# Pictures of the base models. Run from the project root:
#   blender --background --factory-startup --python tools/kaiju-base/render.py -- <hero|turn|clips|shape|line> <out.png> [names]
import importlib, os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [HERE, os.path.join(HERE, "bodies")]
from kaijukit import *

NAMES = ["Reptilian", "Mammalian", "Insectoid", "Aquatic", "Avian", "Crustacean", "Botanical", "Alien", "Biomechanical"]
mode, target, names = sys.argv[sys.argv.index("--") + 1], os.path.abspath(sys.argv[sys.argv.index("--") + 2]), sys.argv[sys.argv.index("--") + 3:] or NAMES
T = tokens(os.path.join(ROOT, "src", "shared", "ArtTokens.luau"))
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
for engine in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
    try:
        scene.render.engine = engine
        break
    except TypeError:
        pass
scene.view_settings.view_transform = "Standard"
world = bpy.data.worlds.new("Sky")
scene.world = world
world.use_nodes = True
bg = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
bg.inputs[0].default_value = (.40, .62, .82, 1)
bg.inputs[1].default_value = .95


def light(kind, energy, angle, color=(1, 1, 1)):
    d = bpy.data.lights.new(kind, "SUN")
    d.energy, d.color, d.angle = energy, color, .05
    o = bpy.data.objects.new(kind, d)
    o.rotation_euler = [math.radians(a) for a in angle]
    scene.collection.objects.link(o)


light("Key", 3.4, (48, 0, 38), (1, .95, .86))
light("Rim", 1.1, (62, 0, 205), (.8, .9, 1))
floor = bpy.data.meshes.new("Floor")
floor.from_pydata([(-400, -400, 0), (400, -400, 0), (400, 400, 0), (-400, 400, 0)], [], [(0, 1, 2, 3)])
floor.materials.append(material("Floor", mix(T["Sand"], T["Shelf"], .45)))
ground = bpy.data.objects.new("Floor", floor)
scene.collection.objects.link(ground)
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
scene.collection.objects.link(cam)
scene.camera = cam
cam.data.clip_end = 2000


def person(at):
    b = Body("Person", {r: T["Build"] for r in ROLES})
    b.box("Base", "Skin", (0, .85, 0), (.7, 1.0, .45), chamfer=.1)
    b.box("Base", "Skin", (0, 1.55, 0), (.45, .45, .45), chamfer=.1)
    b.box("Base", "Skin", (0, .3, 0), (.6, .6, .4), chamfer=.08)
    for ob, *_ in meshes(b, "P", scene.collection):
        ob.matrix_world = AXES @ shift(at) @ BACK


def load(name):
    mod = importlib.import_module(name.lower())
    body = mod.build(T)
    return body, {c.name: c for c in mod.clips(body)}, mod.SCALE


def put(body, D=None, at=(0, 0, 0), turn=0, flat=None, scale=1):
    base = AXES @ shift(at) @ rot(0, turn, 0) @ Matrix.Scale(scale, 4)
    out = meshes(body, "X", scene.collection)
    for ob, joint, role, extra in out:
        ob.matrix_world = base @ (D[joint] if D else Matrix.Identity(4)) @ BACK
        if flat:
            ob.data.materials.clear()
            ob.data.materials.append(flat)
    return [o[0] for o in out]


def look(center, way, dist, lens=50):
    cam.data.type, cam.data.lens = "PERSP", lens
    way = V(way).normalized()
    p, c = AXES @ (V(center) + way * dist), AXES @ V(center)
    cam.location = p
    cam.rotation_euler = (c - p).to_track_quat("-Z", "Y").to_euler()


def shoot(w, h):
    path = os.path.join(os.path.dirname(os.path.abspath(target)), "_tile%d.png" % os.getpid())
    scene.render.resolution_x, scene.render.resolution_y = w, h
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    im = bpy.data.images.load(path)
    px = np.empty(w * h * 4, dtype=np.float32)
    im.pixels.foreach_get(px)
    bpy.data.images.remove(im)
    os.remove(path)
    return px.reshape(h, w, 4)[::-1]


def sheet(rows):
    a = np.concatenate([np.concatenate(r, 1) for r in rows], 0)
    h, w = a.shape[:2]
    im = bpy.data.images.new("Sheet", w, h, alpha=False)
    im.pixels.foreach_set(a[::-1].astype(np.float32).ravel())
    im.filepath_raw, im.file_format = target, "PNG" if target.endswith(".png") else "JPEG"
    im.save()
    print("SAVED", target, w, h)


def clear(obs):
    for o in obs:
        me = o.data
        bpy.data.objects.remove(o)
        bpy.data.meshes.remove(me)


def frame(body, D=None, wide=1.0):
    lo, hi, _ = body.bounds(D)
    return (lo + hi) / 2, (hi - lo).length * wide


if mode == "hero":          # three-quarter view of each
    tiles = []
    for name in names:
        body, _, _ = load(name)
        obs = put(body)
        c, size = frame(body)
        look(c, (-.62, .26, 1), size * 1.42)
        tiles.append(shoot(860, 760))
        clear(obs)
    n = 3 if len(tiles) > 4 else len(tiles)
    while len(tiles) % n:
        tiles.append(np.ones_like(tiles[0]))
    sheet([tiles[i:i + n] for i in range(0, len(tiles), n)])
elif mode == "turn":        # one body from four sides
    rows = []
    for name in names:
        body, _, _ = load(name)
        obs = put(body)
        c, size = frame(body)
        row = []
        for way in ((-.62, .26, 1), (-1, .06, 0), (0, .1, 1), (.7, .45, -1)):
            look(c, way, size * 1.42)
            row.append(shoot(640, 600))
        rows.append(row)
        clear(obs)
    sheet(rows)
elif mode == "clips":       # moments of every clip, side view and three-quarter
    rows = []
    for name in names:
        body, clips, _ = load(name)
        for clip in clips.values():
            row = []
            c, size = frame(body)
            for i in range(8):
                t = clip.length * i / (8 if clip.loop else 7)
                if clip.name == "Attack":       # more pictures around the blow
                    t = [0, clip.hit * .4, clip.hit * .75, clip.hit * .92, clip.hit, clip.hit + .1, clip.hit + .3, clip.length * .92][i]
                obs = put(body, clip.at(body, t).solve())
                look(c + V((0, 0, 1)), (-1, .18, .42), size * 1.55)
                row.append(shoot(330, 300))
                clear(obs)
            rows.append(row)
    sheet(rows)
elif mode == "shape":       # the same silhouettes in one colour, side and front
    dark = material("Ink", T["Ink"])
    dark.node_tree.nodes  # flat colour is enough: the light barely matters
    ground.hide_render = True
    tiles = []
    for name in names:
        body, _, _ = load(name)
        obs = put(body, flat=dark)
        c, size = frame(body)
        for way in ((-1, .05, .0), (0, .05, 1)):
            look(c, way, 82, 50)
            tiles.append(shoot(420, 360))
        clear(obs)
    sheet([tiles[i:i + 6] for i in range(0, len(tiles), 6)])
elif mode == "stages":      # the drafts for a young and an old one on both sides of the base model
    rows, row = [], []
    for name in names:
        mod = importlib.import_module(name.lower())
        clear_later, x = [], 0
        bodies = [mod.build(T).grow(**mod.STAGES["Hatchling"]), mod.build(T), mod.build(T).grow(**mod.STAGES["Evolved"])]
        for i, body in enumerate(bodies):
            lo, hi, _ = body.bounds()
            x += -lo.x if i else 0
            clear_later += put(body, at=(x, 0, 0), turn=-24)
            x += hi.x + 5
        top = bodies[2].bounds()[1].y
        look((x * .46, top * .46, 0), (-.12, .2, 1), max(x, top * 1.5) * 1.62, 50)
        row.append(shoot(860, 560))
        clear(clear_later)
        if len(row) == 3:
            rows.append(row)
            row = []
    sheet(rows or [row])
elif mode == "line":        # all together at first deployment, with a person for scale
    x, row = 0, []
    for name in names:
        body, _, scale = load(name)
        lo, hi, _ = body.bounds()
        w = (hi.x - lo.x) * scale[0]
        x += w / 2
        put(body, at=(x, 0, -(hi.z) * scale[0]), scale=scale[0])
        person((x + w / 2 + 1.2, 0, 1))
        x += w / 2 + 3.2
    look((x / 2, 9, -8), (-.0, .16, 1), x * 1.22, 40)
    sheet([[shoot(2600, 760)]])
