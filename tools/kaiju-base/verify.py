# Reads the finished files back and compares them with the bodies they were made from. Run from the project root:
#   blender --background --factory-startup --python tools/kaiju-base/verify.py -- [names]
# For every model: the .glb and the .blend have the rig and three actions, and at five moments of every action each mesh
# has the same outline as in the kit. The clips for Roblox are worked out the way the game does it: turn and move per
# joint, down the rig, halfway two samples as well.
import importlib, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [HERE, os.path.join(HERE, "bodies")]
from kaijukit import *

OUT = os.path.join(ROOT, "design", "Kaiju-Base")
NAMES = ["Reptilian", "Mammalian", "Insectoid", "Aquatic", "Avian", "Crustacean", "Botanical", "Alien", "Biomechanical"]
names = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
ANSWERS = os.environ.get("ANSWERS")     # a folder: also write where the joints must be


def outline(points):
    return [f(p[i] for p in points) for f in (min, max) for i in range(3)]


def wanted(body, D):
    out = {}
    for n, ((j, _, _), tris) in enumerate(body.tris.items()):
        out[n] = outline([D[j] @ p for t in tris for p in t])
    return out


def seen():
    out, deps = {}, bpy.context.evaluated_depsgraph_get()
    for ob in bpy.data.objects:
        if ob.type == "MESH" and ob.name[2:4].isdigit():
            e = ob.evaluated_get(deps)
            out[int(ob.name[2:4])] = outline([BACK @ (e.matrix_world @ v.co) for v in e.data.vertices])
    return out


def gap(a, b):
    assert a.keys() == b.keys(), "%d meshes instead of %d" % (len(b), len(a))
    return max(abs(x - y) for n in a for x, y in zip(a[n], b[n]))


def play(body, data, t):
    """The same sums as in the game."""
    rate, count = data["Rate"], round(data["Length"] * data["Rate"])
    x = t * rate
    i, f = int(x), x - int(x)
    a, b = (i % count, (i + 1) % count) if data["Loop"] else (min(i, count), min(i + 1, count))
    D = {}
    for j, info in body.joints.items():
        up = D[info["parent"]] if info["parent"] else Matrix.Identity(4)

        def one(k):
            r = data["Turn"].get(j)
            v = V(r[k * 3:k * 3 + 3]) if r else V()
            return Quaternion(v.normalized(), v.length) if v.length > 1e-9 else Quaternion()
        m = data["Move"].get(j)
        move = V(m[a * 3:a * 3 + 3]).lerp(V(m[b * 3:b * 3 + 3]), f) if m else V()
        D[j] = up @ shift(info["at"] + move) @ one(a).slerp(one(b), f).to_matrix().to_4x4() @ shift(-info["at"])
    return D


bad, answers = 0, {}
for name in names or NAMES:
    mod = importlib.import_module(name.lower())
    body = mod.build(tokens(os.path.join(ROOT, "src", "shared", "ArtTokens.luau")))
    clips = {c.name: c for c in mod.clips(body)}
    data = json.load(open(os.path.join(ROOT, "src", "server", "Kaiju", "Bases", name + ".json"), encoding="utf-8"))
    worst = {}
    for kind in ("glb", "blend"):
        path = os.path.join(OUT, name + "." + kind)
        if kind == "glb":
            bpy.ops.wm.read_factory_settings(use_empty=True)
            bpy.context.scene.render.fps = RATE
            bpy.ops.import_scene.gltf(filepath=path)
        else:
            bpy.ops.wm.open_mainfile(filepath=path)
        arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
        actions = {a.name.split("_")[0]: a for a in bpy.data.actions}
        assert set(actions) == {"Idle", "Walk", "Attack"}, (name, kind, list(actions))
        for track in arm.animation_data.nla_tracks:
            track.mute = True
        for clip in clips.values():
            arm.animation_data.action = actions[clip.name]
            if arm.animation_data.action_slot is None:
                arm.animation_data.action_slot = actions[clip.name].slots[0]
            for i in range(5):
                f = round(clip.frames * i / 4 / clip.every) * clip.every
                bpy.context.scene.frame_set(f)
                g = gap(wanted(body, clip.at(body, f / RATE).solve()), seen())
                worst[kind] = max(worst.get(kind, 0), g)
    for clip in clips.values():
        for i in range(clip.frames):        # every frame of 60 a second, so also between the samples
            t = i / RATE
            g = gap(wanted(body, clip.at(body, t).solve()), wanted(body, play(body, data[clip.name], t))) if i % 5 == 0 else 0
            worst["game"] = max(worst.get("game", 0), g)
    # Where every joint must be at two moments of each clip, for the check in Studio (tests/Bases.luau).
    answers[name] = {}
    for clip in clips.values():
        for f in (round(clip.frames * .3 / clip.every) * clip.every, round(clip.frames * .47 / clip.every) * clip.every):
            D = clip.at(body, f / RATE).solve()
            spots = {j: D[j] @ shift(i["at"]) for j, i in body.joints.items()}
            answers[name].setdefault(clip.name, {})["%.4f" % (f / RATE)] = {j: [round(c, 3) for p in (V(), V((3, 0, 0)), V((0, 3, 0))) for c in m @ p] for j, m in spots.items()}
    ok = worst["glb"] < .02 and worst["blend"] < .02 and worst["game"] < .35
    bad += not ok
    print("VERIFY %-14s largest gap in studs: glb %.4f  blend %.4f  game clip %.3f  %s" % (name, worst["glb"], worst["blend"], worst["game"], "ok" if ok else "PROBLEM"))
if ANSWERS:
    with open(os.path.join(ANSWERS, "_Answers%s.json" % (names or NAMES)[0]), "w", encoding="utf-8", newline="\n") as f:
        json.dump(answers, f, separators=(",", ":"))
print("RESULT", "FAILED (%d)" % bad if bad else "ALL PASS (%d)" % len(names or NAMES))
