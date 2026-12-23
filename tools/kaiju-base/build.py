# Builds the Kaiju base models. Run from the project root:
#   blender --background --factory-startup --python tools/kaiju-base/build.py -- [names] [--fast]
# Writes to design/Kaiju-Base: <Name>.blend and <Name>.glb with a rig and the actions Idle, Walk and Attack,
# measures.json and KaijuBases.glb (all bodies, one mesh per joint and colour role, the file for Roblox). Writes to
# src/server/Kaiju/Bases: Manifest.json (rig, roles and places of those meshes) and the clips as <Name>.json. --fast: only measures and clips, no models.
# --stages: also checks the drafts for other growth stages.
import importlib, os, subprocess, sys, time
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [HERE, os.path.join(HERE, "bodies")]
from kaijukit import *
import checks

NAMES = ["Reptilian", "Mammalian", "Insectoid", "Aquatic", "Avian", "Crustacean", "Botanical", "Alien", "Biomechanical"]
PREFIX = dict(zip(NAMES, ["RE", "MA", "IN", "AQ", "AV", "CR", "BO", "AL", "BM"]))
OUT = os.path.join(ROOT, "design", "Kaiju-Base")
GAME = os.path.join(ROOT, "src", "server", "Kaiju", "Bases")


def load(name):
    mod = importlib.import_module(name.lower())
    body = mod.build(tokens(os.path.join(ROOT, "src", "shared", "ArtTokens.luau")))
    return body, mod.clips(body), mod.SCALE


def write_json(path, data):
    text = json.dumps(data, separators=(",", ":"))
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    return len(text)


def place(tris):
    """Middle and size of a mesh: Roblox keeps a mesh around its own centre."""
    lo, hi = ([f(p[i] for t in tris for p in t) for i in range(3)] for f in (min, max))
    return {"Center": [round((a + b) / 2, 4) for a, b in zip(lo, hi)], "Size": [round(max(b - a, .05), 4) for a, b in zip(lo, hi)]}


def export(path, animated):
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_yup=True, export_apply=False, export_animations=animated,
                              export_animation_mode="ACTIONS" if animated else "ACTIONS", export_skins=animated, export_extras=False, export_materials="EXPORT")


def one(name, body, clips):
    """Its own file with a rig and three actions."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.fps = RATE
    main = scene.collection
    parts, extras = bpy.data.collections.new("Body"), bpy.data.collections.new("Swappable")
    main.children.link(parts)
    main.children.link(extras)
    arm = armature(body, main)
    for ob, joint, role, extra in meshes(body, PREFIX[name], main):
        main.objects.unlink(ob)
        (extras if extra else parts).objects.link(ob)
        ob.vertex_groups.new(name=joint).add(range(len(ob.data.vertices)), 1, "REPLACE")
        ob.modifiers.new("Rig", "ARMATURE").object = arm
        ob.parent = arm
    for clip in clips:
        bake(body, arm, clip)
    apply_pose(body, arm, Pose(body).solve())
    scene.frame_end = max(c.frames for c in clips)
    export(os.path.join(OUT, name + ".glb"), True)
    # In Blender the walk is what you see first.
    arm.animation_data.action = bpy.data.actions["Walk"]
    scene.frame_end = clips[1].frames
    bpy.context.preferences.filepaths.save_version = 0      # no .blend1 next to it
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, name + ".blend"), compress=True)


def main():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    fast = "--fast" in args
    names = [a for a in args if not a.startswith("--")] or NAMES
    os.makedirs(GAME, exist_ok=True)
    built, report, manifest = {}, {}, {}
    whole = names == NAMES
    if whole:       # the slow part, three bodies at a time next to each other; this process only joins the results
        parts = [NAMES[i::3] for i in range(3)]
        jobs = [subprocess.Popen([bpy.app.binary_path, "--background", "--factory-startup", "--python", os.path.abspath(__file__), "--", *part, "--part", *[a for a in args if a.startswith("--")]],
                                 stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace") for part in parts]
        for job in jobs:
            print(job.communicate()[0])
        for part in parts:
            path = os.path.join(OUT, "_%s.json" % part[0])
            report.update(json.load(open(path, encoding="utf-8")))
            os.remove(path)
        report = {n: report[n] for n in NAMES}
    for name in names:
        t0 = time.time()
        body, clips, scale = load(name)
        built[name] = body
        if not whole:
            report[name] = checks.run(body, clips, scale)
            checks.show(name, report[name])
        size = write_json(os.path.join(GAME, name + ".json"), {c.name: tracks(body, c) for c in clips})
        if not fast and not whole:
            one(name, body, clips)
        manifest[name] = {
            "Joints": [{"Name": j, "Parent": i["parent"], "At": [round(c, 4) for c in i["at"]]} for j, i in body.joints.items()],
            "Meshes": [{"Name": "%s%02d_%s" % (PREFIX[name], n, j), "Joint": j, "Role": r, "Extra": e, "Color": hexed(body.colors[r]), **place(body.tris[j, r, e])} for n, (j, r, e) in enumerate(body.tris)],
            "Scale": scale}
        print("   %s: %.1f s, clips %d KB" % (name, time.time() - t0, size // 1024))
    # The drafts for other growth stages must hold as well: feet on the ground, clips that close.
    for name in names if "--stages" in args and not whole else []:
        mod = importlib.import_module(name.lower())
        for stage, spec in mod.STAGES.items():
            body = mod.build(tokens(os.path.join(ROOT, "src", "shared", "ArtTokens.luau"))).grow(**spec)
            result = checks.run(body, mod.clips(body), (1, 1), free=stage == "Hatchling")
            print("STAGE %-14s %-10s H %.1f W %.1f L %.1f %s" % (name, stage, *result["Rest"], "; ".join(result["Problems"]) or "ok"))
    if "--part" in args:
        write_json(os.path.join(OUT, "_%s.json" % names[0]), report)
    if whole:
        write_json(os.path.join(OUT, "measures.json"), report)
        write_json(os.path.join(GAME, "Manifest.json"), manifest)
        if not fast:
            bpy.ops.wm.read_factory_settings(use_empty=True)
            for name in NAMES:
                meshes(built[name], PREFIX[name], bpy.context.scene.collection)
            export(os.path.join(OUT, "KaijuBases.glb"), False)
    bad = [n for n in names if report[n]["Problems"]]
    print("PART" if "--part" in args else "RESULT", "FAILED " + ", ".join(bad) if bad else "ALL PASS (%d)" % len(names))


main()
