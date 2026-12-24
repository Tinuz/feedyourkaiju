# The clips of the redesigned Kaiju for the game. Run from the project root:
#   blender --background --factory-startup --python-exit-code 1 --python tools/kaiju-species/game_build.py -- Alien [out.jpg]
# Reads <name>kaiju.py and strikes.py; the models themselves (<Name>.glb and .json) are only compared, never written.
# Writes src/shared/Kaiju/Motion/<Name>: the clips of every stage and Body.json with what the game asks about the body.
# With out.jpg: no files, but a picture of the raised and the struck moment of every attack, from the side and the front.
import importlib, json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "kaiju-base"), os.path.join(HERE, "..", "kaiju-base", "bodies")]
from kaijukit import *
import checks, strikes

args = sys.argv[sys.argv.index("--") + 1:]
NAME, picture = args[0], args[1] if len(args) > 1 else None
mod = importlib.import_module(NAME.lower() + "kaiju")
GAME = os.path.join(ROOT, "src", "shared", "Kaiju", "Motion", NAME)
GENES = (.82, 1.03)     # what genetics may do to an Evolved
WIDEST = 80             # room for a wing beat, KAIJU_SCALE.md
with open(os.path.join(ROOT, "design", "Kaiju-Redesign", NAME, NAME + ".json"), encoding="utf-8") as f:
    model = json.load(f)
spot = lambda p: [round(c, 3) for c in p]


def write(name, data):
    with open(os.path.join(GAME, name), "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps(data, separators=(",", ":")))


def points_of(b):
    """Places the game asks for by the joint names of Voltide, and that this body does not have: where food goes in, the top
    of the head, where the storm comes out, and a stand-in for every joint that is missing. Each sits still on a real joint."""
    at = lambda j: b.joints[j]["at"].copy()
    verts = lambda j: [p for key, tris in b.tris.items() if key[0] == j for t in tris for p in t]
    out, J = [], b.joints

    def add(name, joint, p):
        if name not in J:
            out.append({"Name": name, "Joint": joint, "At": spot(p)})
    head = "Head" if "Head" in J else "Chest"
    jaw = "Jaw" if "Jaw" in J else "Head"
    lip = [p for p in verts(jaw) + (verts("JawL") if "JawL" in J else [])]
    far = max(p.z for p in lip)
    hinge = at("Jaw") if "Jaw" in J else at("JawL")
    front = [p.y for p in lip if p.z > (hinge.z + far) / 2]
    mouth = V((0, (min(front) + max(front)) / 2, hinge.z + .7 * (far - hinge.z)))
    add("Mouth", jaw, mouth)
    top = max((p for p in verts(head) if abs(p.x) < .6 * max(abs(q.x) for q in verts(head))), key=lambda p: p.y)
    add("Crown", head, V((0, top.y, top.z)))
    if "Neck" not in J and "Head" in J:
        add("Chest", "Hips", at("Hips") + V((0, .5 * (at("Head").y - at("Hips").y), 0)))
        add("Neck", "Chest" if "Chest" in J else "Head", at("Head"))
    if "Head" not in J:         # the head is the front of the shell, between the eyes
        eyes = at("EyeL")
        for n in ("Neck", "Head"):
            add(n, "Chest", V((0, eyes.y, eyes.z)))
    if "Jaw" not in J:
        add("Jaw", "Head", V((0, hinge.y, hinge.z)))
    if "Tail" not in J:
        add("Tail", "Hips", V((0, at("Hips").y, min(p.z for p in verts("Hips")) * .8)))
    for s, k in SIDES:
        if "Arm" + k not in J:
            add("Arm" + k, "Wing" + k, at("Wing" + k))
            add("Claw" + k, "Wing2" + k, at("Wing3" + k))
        if "Cannon" + k in J:   # the muzzle: the middle of what sticks out furthest
            tube = verts("Cannon" + k)
            far = max(p.z for p in tube)
            mouth_ = [p for p in tube if p.z > far - .6]
            add("Beam" + k, "Cannon" + k, sum(mouth_, V((0, 0, 0))) / len(mouth_))
    if "Eye" in J:
        eye = verts("Eye")
        add("Beam", "Eye", V((0, at("Eye").y, max(p.z for p in eye))))
    return out


bodies, bad, info = {}, [], {}
for stage, make in mod.STAGES.items():
    b = make(None)
    clips = strikes.game_clips(NAME, mod, b, stage)
    bodies[stage] = b, clips
    for j in model[stage]["Joints"]:        # the clips must be for the model that was uploaded
        if (V(j["At"]) - b.joints[j["Name"]]["at"]).length > .001:
            bad.append("%s %s sits elsewhere in the model" % (stage, j["Name"]))
    first, full = mod.SCALE[stage]
    g = GENES if stage == "Evolved" else (1, 1)
    r = checks.run(b, clips, (first * g[0], full * g[1]), free=stage == "Hatchling")
    checks.show(stage, r)
    bad += [stage + ": " + p for p in r["Problems"]]
    wide = max(c["Width"] for c in r["Clips"].values()) * full * g[1]
    if wide > WIDEST:
        bad.append("%s moves %.1f wide" % (stage, wide))
    ground = checks.feet(b)
    points = [p for _, pts in ground.values() for p in pts]
    info[stage] = {"Height": r["Rest"][0], "Rest": r["Rest"], "Hips": round(b.joints["Hips"]["at"].y, 3),
                   # How far from its middle it stands on the ground, and how high its back is, for the raid and the films.
                   "Feet": [round(max(abs(p.x) for p in points), 2), round(max(abs(p.z) for p in points), 2)],
                   "Legs": [[spot(b.joints[leg["chain"][-1]]["at"]), spot(leg["tip"])] for leg in b.legs.values()],
                   "Front": round(b.bounds()[1].z, 2), "Side": round(b.bounds()[1].x, 2), "Points": points_of(b)}
if not picture:
    os.makedirs(GAME, exist_ok=True)
    for stage, (b, clips) in bodies.items():
        write(stage + ".json", {c.name: tracks(b, c) for c in clips})
    write("Body.json", info)
else:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    x, tall = 0, 0
    names = ["Attack", "Slam", "Storm"]
    for row, view in enumerate((-65, 0)):
        for stage in ("Adult", "Evolved"):
            b, clips = bodies[stage]
            b.id = NAME + stage + str(row)
            f = 1 / model[stage]["Measures"]["Rest"][0] * 20
            for c in [c for c in clips if c.hit]:
                for t in (c.hit * .72, c.hit + .03):
                    D = c.at(b, round(t * RATE) / RATE).solve()
                    col = bpy.data.collections.new("c")
                    scene.collection.children.link(col)
                    i = names.index(c.name) * 2 + (t > c.hit) + (6 if stage == "Evolved" else 0)
                    at = Matrix.Translation(AXES @ V(((i % 12) * 44, 0, 0))) @ Matrix.Translation((0, 0, -row * 42)) @ Matrix.Rotation(math.radians(view), 4, "Z") @ Matrix.Scale(f, 4)
                    for ob, joint, _, _ in meshes(b, "%d%d" % (row, i), col):
                        ob.matrix_world = at @ (AXES.to_4x4() @ D[joint] @ BACK.to_4x4())
    for power, turn in ((4.0, (48, 0, 30)), (1.6, (60, 0, 205))):
        sun = bpy.data.lights.new("s", "SUN")
        sun.energy = power
        ob = bpy.data.objects.new("s", sun)
        ob.rotation_euler = [math.radians(a) for a in turn]
        scene.collection.objects.link(ob)
    w = bpy.data.worlds.new("w")
    scene.world = w
    w.use_nodes = True
    q = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    q.inputs[0].default_value, q.inputs[1].default_value = (.55, .62, .7, 1), .8
    cam = bpy.data.objects.new("c", bpy.data.cameras.new("c"))
    cam.data.type, cam.data.ortho_scale, cam.data.clip_end = "ORTHO", 12 * 44, 3000
    cam.location, cam.rotation_euler = (11 * 22, -600, -8), (math.radians(90), 0, 0)
    scene.collection.objects.link(cam)
    scene.camera = cam
    scene.render.engine = "BLENDER_WORKBENCH" if "WB" in os.environ else scene.render.engine
    scene.render.resolution_x, scene.render.resolution_y = 2400, 420
    scene.view_settings.view_transform = "Standard"
    scene.render.image_settings.file_format = "JPEG"
    scene.render.filepath = os.path.abspath(picture)
    bpy.ops.render.render(write_still=True)
print("RESULT", NAME, "FAILED\n  " + "\n  ".join(bad) if bad else "ALL PASS")
if bad:
    raise SystemExit("Error: %s failed" % NAME)
