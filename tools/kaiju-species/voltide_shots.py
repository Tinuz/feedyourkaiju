# Pictures of Voltide for the artist. blender --background --factory-startup --python tools/kaiju-species/voltide_shots.py -- <mode> <out> [stages]
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
own = sys.argv[sys.argv.index("--") + 1:]
mode, target, stages = own[0], os.path.abspath(own[1]), own[2:]
sys.path[:0] = [HERE, os.path.join(HERE, "..", "kaiju-base", "bodies")]
sys.argv = sys.argv[:sys.argv.index("--")] + ["--", "none", target, "Insectoid"]
studio = os.path.join(HERE, "..", "kaiju-base", "render.py")
__file__ = studio
exec(compile(open(studio, encoding="utf-8").read(), studio, "exec"))
import voltide as mod
bg.inputs[1].default_value = .62
bpy.data.objects["Key"].data.energy, bpy.data.objects["Rim"].data.energy = 4.3, 2.0
mode = own[0]
stages = stages or list(mod.STAGES)
import sculpt
glow = material("Iris", mod.COLORS["Iris"], 1.1)
old_put = put
def put(body, *a, **k):
    obs = old_put(body, *a, **k)
    for o in obs:
        if o["Role"] == "Iris" and not k.get("flat"):
            o.data.materials.clear()
            o.data.materials.append(glow)
    return obs
TILE = int(os.environ.get("TILE", 620))
if mode == "turn":
    rows = []
    for stage in stages:
        body = mod.STAGES[stage](T)
        put(body)
        lo, hi, r = body.bounds()
        print(stage, "H %.2f W %.2f L %.2f z %.1f..%.1f x %.1f..%.1f floor %.2f meshes %d tris %d" % (hi.y, hi.x - lo.x, hi.z - lo.z, lo.z, hi.z, lo.x, hi.x, lo.y, *body.count()))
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
        body = mod.STAGES[stage](T)
        put(body)
        h = body.joints["Head"]["at"]
        u = body.bounds()[1].y
        rows.append([])
        for way in ((-.8, .05, 1), (-1, 0, .12), (0, 0, 1)):
            look(h + (V((0, .12 * u, .06 * u)) if stage == 'Hatchling' else V((0, -.01 * u, .1 * u))), way, u * (1.25 if stage == 'Hatchling' else .66), 50)
            rows[-1].append(shoot(TILE, TILE))
        clear([o for o in scene.objects if o.type == "MESH" and o.name != "Floor"])
    sheet(rows)
elif mode == "shape":       # black, all at the same height: is each its own being?
    dark = material("Ink", (8, 10, 14))
    ground.hide_render = True
    rows = []
    for stage in stages:
        body = mod.STAGES[stage](T)
        obs = put(body, flat=dark)
        lo, hi, _ = body.bounds()
        c, row = (lo + hi) / 2, []
        for way in ((-1, .04, 0), (0, .04, 1), (-.7, .2, 1)):
            look(c, way, hi.y * 2.9)
            row.append(shoot(TILE, int(TILE * .8)))
        rows.append(row)
        clear(obs)
    sheet(rows)
elif mode == "poses":       # the moves of the game on this body
    rows = []
    for stage in stages:
        body = mod.STAGES[stage](T)
        row = []
        lo, hi, _ = body.bounds()
        for name, angles in {**mod.GAME, **mod.OWN.get(stage, {})}.items():
            D = body.turned(angles)
            low = {j: min((D[j] @ V(p)).y for p in pts) for j, pts in body.cloud().items()}
            print(stage, name, " ".join("%s %.1f" % (j, y) for j, y in low.items() if j in ("ClawL", "ClawR", "Jaw", "Tail", "Head", "Base")))
            obs = put(body, D)
            look((0, hi.y * .46, (lo.z + hi.z) * .5 + hi.y * .06), (-.85, .12, .7), hi.y * 2.5)
            row.append(shoot(TILE, int(TILE * .86)))
            clear(obs)
        rows += [row[:3], row[3:]]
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


if mode == "beside":        # old next to new, same light, same camera
    rows = []
    for stage in stages:
        h, row = mod.HEIGHT[stage], []
        for way in ((-.72, .16, 1), (-1, .05, 0)):
            for who in (0, 1):
                if who:
                    body = mod.STAGES[stage](T)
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
    for stage in ("Adult", "Evolved"):
        body = mod.STAGES[stage](T)
        row = []
        for pose in ("rest", "slam" if stage == "Evolved" else "claw"):
            angles = {**mod.GAME, **mod.OWN.get(stage, {})}[pose]
            put(body, body.turned(angles))
            road(-9, 9, -60, 130)
            colors = [T[c] for c in ("Porch", "Barn", "Sage", "Peach", "River", "Clay", "Mist", "Brick")]
            for i in range(9):
                z = -46 + i * 17
                for s in (1, -1):
                    w, d, h, f = ((14, 13, 16, 4), (11, 9, 7, 2), (10, 10, 20, 5), (16, 14, 16, 4))[(i * 2 + (s > 0)) % 4]
                    house(s * (22.5 + w / 2), z, w, d, h, colors[(i * 3 + (s > 0)) % 8], T["Hull"], f)
            for x, z, c in ((5, 24, "Feed"), (-5, 38, "Paper"), (4.5, 60, "Danger"), (-4.5, -14, "River")):
                car(x, z, T[c])
            h = mod.HEIGHT[stage]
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
    x = 0
    for stage in stages:
        body = mod.STAGES[stage](T)
        lo, hi, _ = body.bounds()
        w = hi.x - lo.x
        x += w / 2 + (2 if stage == "Hatchling" else 4)
        put(body, at=(x, 0, 0 if stage == "Evolved" else 5), turn=-26)
        x += w / 2 + (3 if stage != "Evolved" else 0)
    person((-1.5, 0, 9))
    car(12.5, 14, T["Feed"])
    colors = [T[c] for c in ("Porch", "Barn", "Sage", "Peach", "River", "Clay", "Mist", "Brick")]
    for i in range(9):
        w, d, h, f = ((10, 9, 6, 2), (13, 11, 11, 3), (10, 10, 20, 5), (16, 14, 16, 4), (16, 16, 27, 7))[(i * 3 + 1) % 5]
        house(-22 + i * 17, -46 - (i % 2) * 8, w, d, h, colors[i % 8], T["Hull"], f)
    look((x * .5, 17, 0), (-.1, .1, 1), x * 2.0, 50)
    sheet([[shoot(1900, 900)]])
elif mode == "looks":       # the colours that the game itself paints on a body, read from Looks.luau
    import re
    text = open(os.path.join(ROOT, "src", "client", "Looks.luau"), encoding="utf-8").read()
    row = []
    for strain in ("Tide", "Rift", "Magma", "Aurora"):
        found = re.search(r"\n    %s = \{(.*?)\}" % strain, text, re.S).group(1)
        rows, kept = [], dict(mod.COLORS)
        mod.COLORS.update({k: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) for k, h in re.findall(r'(\w+) = "(\w{6})"', found)})
        for stage in stages:
            body = mod.STAGES[stage](T)
            put(body)
            h = body.bounds()[1].y
            look((0, h * .46, 0), (-.72, .16, 1), h * 2.5)
            rows.append(shoot(TILE, int(TILE * .8)))
            wipe()
        mod.COLORS.update(kept)
        row.append(rows)
    sheet([list(r) for r in zip(*row)])
