# Pictures of one Kaiju for a review: a species from this folder or one of the nine base models.
#   blender --background --factory-startup --python tools/kaiju-species/shots.py -- <Name> <mode> <out.jpg> [stages]
# modes: turn face shape poses walk looks raid city, and beside (old next to new: Voltide and the redesigns, AlienKaiju etc.)
# All at once: render_all.sh. Several Kaiju in one picture: lineup.py
# A base model counts as the Adult; its Hatchling and Evolved are the drafts from its STAGES.
import importlib, os, sys
HERE = SPECIES = os.path.dirname(os.path.abspath(__file__))     # render.py takes over HERE
own = sys.argv[sys.argv.index("--") + 1:]
if len(own) < 3:
    raise SystemExit("Error: shots.py -- <Name> <mode> <out.jpg> [stages]")
name, mode, target, stages = own[0], own[1], os.path.abspath(own[2]), own[3:]
sys.path[:0] = [HERE, os.path.join(HERE, "..", "kaiju-base", "bodies")]
sys.argv = sys.argv[:sys.argv.index("--")] + ["--", "none", target, "Insectoid"]
studio = os.path.join(HERE, "..", "kaiju-base", "render.py")
__file__ = studio
exec(compile(open(studio, encoding="utf-8").read(), studio, "exec"))
name, mode = own[0], own[1]
base = name in NAMES
if not base and not os.path.exists(os.path.join(SPECIES, name.lower() + ".py")):
    raise SystemExit("Error: no species and no base model called %s. Base models: %s" % (name, " ".join(NAMES)))
mod = importlib.import_module(name.lower())
GAME, COLORS = getattr(mod, "GAME", None), getattr(mod, "COLORS", {})
known = ["Hatchling", "Adult", "Evolved"] if base else [s for s in mod.STAGES if s != "Egg"]
if set(stages) - set(known):
    raise SystemExit("Error: %s has the stages %s" % (name, " ".join(known)))
stages = stages or known
bg.inputs[1].default_value = .62
bpy.data.objects["Key"].data.energy, bpy.data.objects["Rim"].data.energy = 4.3, 2.0


def make(stage):
    if not base:
        return mod.STAGES[stage](T)
    body = mod.build(T)
    return body if stage == "Adult" else body.grow(**mod.STAGES[stage])


def moves(stage, body):
    """Name -> joint matrices. A body on Voltide's rig takes the poses of the game, any other its own clips."""
    if GAME:
        return {k: body.turned(a) for k, a in {**GAME, **mod.OWN.get(stage, {})}.items()}
    out = {}
    for clip in mod.clips(body) if base else mod.clips(body, stage):
        if clip.hit:
            times = clip.hit * .75, clip.hit, min(clip.hit + .3, clip.length)
        else:
            times = (clip.length * .25, clip.length * .75) if clip.speed else (clip.length * .5,)
        for t in times:
            out["%s %.2f" % (clip.name, t)] = clip.at(body, t).solve()
    return out


def big(lo, hi):
    """How far away the camera stands: by height, unless the body is much longer or wider than it is high."""
    return max(hi.y, .6 * (hi.z - lo.z), .6 * (hi.x - lo.x))


def face(stage, body):
    """Where the face is and how far the camera stands from it."""
    at, u = {j: i["at"] for j, i in body.joints.items()}, body.bounds()[1].y
    if name == "Voltide" and stage == "Hatchling":
        return at["Head"] + V((0, .12 * u, .06 * u)), u * 1.25
    if "Head" in at and not GAME:       # a low, long body has a head as large as itself: measure the head
        pts = [p for (j, _, _), tris in body.tris.items() if j in ("Head", "Jaw") for t in tris for p in t]
        a, b = (V([f(p[i] for p in pts) for i in range(3)]) for f in (min, max))
        return (a + b) / 2, (b - a).length * 1.6
    if "Head" in at:
        return at["Head"] + V((0, -.01 * u, .1 * u)), u * .66
    # No loose head: the face lies on the trunk, and the arms in front of it stay out of the picture.
    clear([o for o in scene.objects if o.type == "MESH" and o.get("Joint", "").startswith(("Arm", "Claw", "Pinch"))])
    eyes = [p for j, p in at.items() if j.startswith("Eye")] or [at[j] for j in ("Jaw", "Chest", "Base") if j in at][:1]
    return sum(eyes, V((0, 0, 0))) / len(eyes) + V((0, .08 * u, 0)), u * 1.7


glow = material("Iris", COLORS["Iris"], 1.1) if "Iris" in COLORS else None
old_put = put
def put(body, *a, **k):
    obs = old_put(body, *a, **k)
    for o in obs:
        if glow and o["Role"] == "Iris" and not k.get("flat"):
            o.data.materials.clear()
            o.data.materials.append(glow)
    return obs
TILE = int(os.environ.get("TILE", 620))
if mode == "turn":
    rows = []
    for stage in stages:
        body = make(stage)
        put(body)
        lo, hi, r = body.bounds()
        print("SHOT", name, stage, "H %.2f W %.2f L %.2f z %.1f..%.1f x %.1f..%.1f floor %.2f meshes %d tris %d" % (hi.y, hi.x - lo.x, hi.z - lo.z, lo.z, hi.z, lo.x, hi.x, lo.y, *body.count()))
        c, size = (lo + hi) / 2, max((hi - lo).length * .8, 1)
        row = []
        for way in ((-.72, .16, 1), (-1, .04, 0), (0, .06, 1), (.75, .4, -1)):
            look(c, way, size * 1.62)
            row.append(shoot(TILE, int(TILE * .86)))
        rows.append(row[:2])
        rows.append(row[2:])
        clear([o for o in scene.objects if o.type == "MESH" and o.name != "Floor"])
    sheet(rows)
elif mode == "face":
    rows = []
    for stage in stages:
        body = make(stage)
        put(body)
        at, far = face(stage, body)
        rows.append([])
        for way in ((-.8, .05, 1), (-1, 0, .12), (0, 0, 1)):
            look(at, way, far, 50)
            rows[-1].append(shoot(TILE, TILE))
        clear([o for o in scene.objects if o.type == "MESH" and o.name != "Floor"])
    sheet(rows)
elif mode == "shape":       # black, all at the same height: is each its own being?
    dark = material("Ink", (8, 10, 14))
    ground.hide_render = True
    rows = []
    for stage in stages:
        body = make(stage)
        obs = put(body, flat=dark)
        lo, hi, _ = body.bounds()
        c, row = (lo + hi) / 2, []
        for way in ((-1, .04, 0), (0, .04, 1), (-.7, .2, 1)):
            look(c, way, big(lo, hi) * 2.9)
            row.append(shoot(TILE, int(TILE * .8)))
        rows.append(row)
        clear(obs)
    sheet(rows)
elif mode == "poses":       # the moves of the game on this body
    rows = []
    for stage in stages:
        body = make(stage)
        row = []
        lo, hi, _ = body.bounds()
        all = moves(stage, body)
        if not GAME:        # room for the widest swing
            boxes = [body.bounds(D) for D in all.values()]
            lo, hi = (V([f(b[n][i] for b in boxes) for i in range(3)]) for n, f in ((0, min), (1, max)))
        far = hi.y if GAME else big(lo, hi)
        for move, D in all.items():
            low = sorted((min((D[j] @ V(p)).y for p in pts), j) for j, pts in body.cloud().items())
            print("SHOT", name, stage, move, "lowest", ", ".join("%s %.1f" % (j, y) for y, j in low[:3]))
            obs = put(body, D)
            look((0, far * .46, (lo.z + hi.z) * .5 + (hi.y * .06 if GAME else 0)), (-.85, .12, .7), far * 2.5)
            row.append(shoot(TILE, int(TILE * .86)))
            clear(obs)
        while len(row) % 3:
            row.append(np.ones_like(row[0]))
        rows += [row[i:i + 3] for i in range(0, len(row), 3)]
    sheet(rows)


if mode == "walk":          # one stride in eight pictures from the side, and four from the front
    rows = []
    for stage in stages:
        body = make(stage)
        clip = next(c for c in (mod.clips(body) if base else mod.clips(body, stage)) if c.name == "Walk")
        lo, hi, _ = body.bounds()
        far, shots_ = big(lo, hi), []
        for way, times in (((-1, .05, 0), 8), ((-.12, .1, 1), 4)):
            for i in range(times):
                obs = put(body, clip.at(body, clip.length * i / times).solve())
                look((0, hi.y * .44, (lo.z + hi.z) * .5), way, far * 2.5)
                shots_.append(shoot(TILE, int(TILE * .86)))
                clear(obs)
        rows += [shots_[i:i + 4] for i in range(0, 12, 4)]
    sheet(rows)


def house(x, z, w, d, h, wall, roof, floors=2, turn=0):
    b = Body("House", {r: T["Paper"] for r in ROLES})
    b.colors = {**b.colors, "Skin": wall, "Back": roof, "Energy": T["Window"], "Deep": T["Hull"]}
    b.box("Base", "Skin", (0, h / 2, 0), (w, h, d), chamfer=.12)
    b.box("Base", "Back", (0, h + .35, 0), (w + .8, .8, d + .8), chamfer=.15, taper=(.8, .8))
    step_y = h / floors
    for f in range(floors):
        for i in range(max(2, int(w / 3))):
            px = (i + .5) / max(2, int(w / 3)) * w - w / 2
            for side in (1, -1):
                b.box("Base", "Deep" if (i + f) % 3 else "Energy", (px, (f + .55) * step_y, side * d / 2), (1.3, step_y * .5, .15), chamfer=0)
        for i in range(max(2, int(d / 3))):
            pz = (i + .5) / max(2, int(d / 3)) * d - d / 2
            for side in (1, -1):
                b.box("Base", "Deep" if (i + f) % 2 else "Energy", (side * w / 2, (f + .55) * step_y, pz), (.15, step_y * .5, 1.3), chamfer=0)
    old_put(b, at=(x, 0, z), turn=turn)


def car(x, z, color):
    b = Body("Car", {r: color for r in ROLES})
    b.colors = {**b.colors, "Deep": T["Ink"]}
    b.box("Base", "Skin", (0, .8, 0), (2.6, 1, 5.6), chamfer=.2)
    b.box("Base", "Deep", (0, 1.6, -.3), (2.2, .9, 2.8), chamfer=.2, taper=(.85, .75))
    old_put(b, at=(x, 0, z))


def road(x0, x1, z0, z1):
    b = Body("Road", {r: T["Basalt"] for r in ROLES})
    b.colors = {**b.colors, "Pale": T["Ceramic"]}
    b.box("Base", "Skin", ((x0 + x1) / 2, .02, (z0 + z1) / 2), (x1 - x0, .08, z1 - z0), chamfer=0)
    for i in range(int((z1 - z0) / 9)):
        b.box("Base", "Pale", ((x0 + x1) / 2, .08, z0 + 5 + i * 9), (.5, .06, 4), chamfer=0)
    old_put(b)


def wipe():
    clear([o for o in scene.objects if o.type == "MESH" and o.name != "Floor"])


def old(stage, at=(0, 0, 0), turn=0, black=None):
    """The Voltide of the game until now, at the same height."""
    file, first = (("Riftbreaker.glb", "V") if stage == "Evolved" else ("VoltideStages.glb", stage[0]))
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(ROOT, "design", "Voltide", file))
    new = [o for o in bpy.data.objects if o not in before]
    keep = [o for o in new if o.type == "MESH" and o.name.startswith(first)]
    for o in new:
        if o not in keep:
            bpy.data.objects.remove(o)
    pts = [o.matrix_world @ v.co for o in keep for v in o.data.vertices]
    k = mod.HEIGHT[stage] / (max(p.z for p in pts) - min(p.z for p in pts))
    m = AXES @ shift(at) @ rot(0, turn, 0) @ BACK @ Matrix.Scale(k, 4)
    for o in keep:
        o.matrix_world = m @ o.matrix_world
        if black:
            o.data.materials.clear()
            o.data.materials.append(black)
        else:
            q = next((n for n in o.data.materials[0].node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
            if q and o.data.materials[0].name.startswith("Ion"):
                q.inputs["Emission Strength"].default_value = 1.6
    return keep


if mode == "beside" and hasattr(mod, "BASE"):       # the base model next to its redesign, at the same height
    first = importlib.import_module(mod.BASE)
    rows = []
    for stage in stages:
        new = make(stage)
        was = first.build(T)
        was = was if stage == "Adult" else was.grow(**first.STAGES[stage])
        (lo, hi, _), (lo0, hi0, _) = new.bounds(), was.bounds()
        k = hi.y / hi0.y
        far, row = max(big(lo, hi), big(lo0 * k, hi0 * k)), []
        for way in ((-.72, .16, 1), (-1, .05, 0)):
            for body, a, b, scale in ((was, lo0 * k, hi0 * k, k), (new, lo, hi, 1)):
                put(body, scale=scale)
                look((0, hi.y * .46, (a.z + b.z) / 2), way, far * 2.45)
                row.append(shoot(TILE, int(TILE * .8)))
                wipe()
        rows.append(row)
    sheet(rows)
elif mode == "beside" and name != "Voltide":
    print("SHOT", name, "has no older model to stand beside: no picture")
elif mode == "beside":      # old next to new, same light, same camera
    rows = []
    for stage in stages:
        h, row = mod.HEIGHT[stage], []
        for way in ((-.72, .16, 1), (-1, .05, 0)):
            for who in (0, 1):
                if who:
                    body = make(stage)
                    put(body)
                else:
                    old(stage)
                look((0, h * .46, h * (-.06 if stage != "Hatchling" else -.1)), way, h * 2.45)
                row.append(shoot(TILE, int(TILE * .8)))
                wipe()
        rows.append(row)
    sheet(rows)
elif mode == "raid":        # the camera of the attack in the game, in a street of 45
    rows = []
    # A base model at the smallest and largest size the game gives it, a species as Adult and Evolved.
    for stage, scale in [("Adult", k) for k in mod.SCALE] if base else [("Adult", 1), ("Evolved", 1)]:
        body = make(stage)
        row, all = [], moves(stage, body)
        if GAME:
            pair = "rest", "slam" if stage == "Evolved" else "claw"
        else:       # its first clip, and the blow of its first attack
            blows = [k for k in all if not k.startswith(("Idle", "Walk"))] or list(all)
            pair = list(all)[0], blows[min(1, len(blows) - 1)]
        for pose in pair:
            put(body, all[pose], scale=scale)
            road(-9, 9, -60, 130)
            colors = [T[c] for c in ("Porch", "Barn", "Sage", "Peach", "River", "Clay", "Mist", "Brick")]
            for i in range(9):
                z = -46 + i * 17
                for s in (1, -1):
                    w, d, h, f = ((14, 13, 16, 4), (11, 9, 7, 2), (10, 10, 20, 5), (16, 14, 16, 4))[(i * 2 + (s > 0)) % 4]
                    house(s * (22.5 + w / 2), z, w, d, h, colors[(i * 3 + (s > 0)) % 8], T["Hull"], f)
            for x, z, c in ((5, 24, "Feed"), (-5, 38, "Paper"), (4.5, 60, "Danger"), (-4.5, -14, "River")):
                car(x, z, T[c])
            h = mod.HEIGHT[stage] if GAME else body.bounds()[1].y * scale
            right, focus = V((-1, 0, 0)), V((0, h * .42, h * .33))
            eye = focus + (V((0, math.sin(.76), 0)) - V((0, 0, math.cos(.76)))) * h * 2.42
            look(focus + right * h * .29, (eye + right * h * .66) - (focus + right * h * .29), ((eye + right * h * .66) - (focus + right * h * .29)).length)
            cam.data.sensor_fit = "VERTICAL"
            cam.data.angle = math.radians(62)
            row.append(shoot(960, 446))
            cam.data.sensor_fit = "AUTO"
            wipe()
        rows.append(row)
    sheet(rows)
elif mode == "city":        # all stages at their real size, with a person, cars and houses
    road(-200, 200, -9, 9) if False else None
    x = tall = 0
    for stage in stages:
        body = make(stage)
        lo, hi, _ = body.bounds()
        w, tall = hi.x - lo.x, max(tall, hi.y)
        x += w / 2 + (2 if stage == "Hatchling" else 4)
        put(body, at=(x, 0, 0 if stage == "Evolved" else 5), turn=-26)
        x += w / 2 + (3 if stage != "Evolved" else 0)
    person((-1.5, 0, 9))
    car(12.5, 14, T["Feed"])
    colors = [T[c] for c in ("Porch", "Barn", "Sage", "Peach", "River", "Clay", "Mist", "Brick")]
    for i in range(9):
        w, d, h, f = ((10, 9, 6, 2), (13, 11, 11, 3), (10, 10, 20, 5), (16, 14, 16, 4), (16, 16, 27, 7))[(i * 3 + 1) % 5]
        house(-22 + i * 17, -46 - (i % 2) * 8, w, d, h, colors[i % 8], T["Hull"], f)
    look((x * .5, 17, 0), (-.1, .1, 1), x * 2.0 if GAME else max(x * 2.0, tall * 3.8), 50)
    sheet([[shoot(1900, 900)]])
elif mode == "looks":       # the colours that the game itself paints on a body, read from Looks.luau
    import re
    text = open(os.path.join(ROOT, "src", "client", "Looks.luau"), encoding="utf-8").read()
    row = []
    for strain in ("Tide", "Rift", "Magma", "Aurora"):
        found = re.search(r"\n    %s = \{(.*?)\}" % strain, text, re.S).group(1)
        rows, paint = [], {k: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) for k, h in re.findall(r'(\w+) = "(\w{6})"', found)}
        for stage in stages:
            body = make(stage)
            body.colors = {**body.colors, **paint}
            put(body)
            lo, hi, _ = body.bounds()
            look((0, hi.y * .46, 0 if GAME else (lo.z + hi.z) / 2), (-.72, .16, 1), big(lo, hi) * 2.5)
            rows.append(shoot(TILE, int(TILE * .8)))
            wipe()
        row.append(rows)
    sheet([list(r) for r in zip(*row)])
elif mode not in ("turn", "face", "shape", "poses", "walk", "none"):
    raise SystemExit("Error: unknown mode " + mode)
