# Builds the growth stages of one species. Run from the project root:
#   blender --background --factory-startup --python tools/kaiju-species/build.py -- Mantyx [--fast]
# Reads tools/kaiju-species/<name>.py and never touches the base models or their files. Writes to
#   design/Kaiju-Species/<Name>   <Name>.glb (all stages, one mesh per joint and colour role, the file for Roblox),
#                                 Manifest.json (rig, roles and places, for the installer) and measures.json
#   src/shared/Kaiju/Motion/<Name> the clips of every stage and Body.json with what the game asks about the body
# --fast: only measures, no files at all.
import importlib, os, sys, time
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "kaiju-base"), os.path.join(HERE, "..", "kaiju-base", "bodies")]
from kaijukit import *
import checks

args = sys.argv[sys.argv.index("--") + 1:]
name, fast = args[0], "--fast" in args
mod = importlib.import_module(name.lower())
T = tokens(os.path.join(ROOT, "src", "shared", "ArtTokens.luau"))
OUT, GAME = os.path.join(ROOT, "design", "Kaiju-Species", name), os.path.join(ROOT, "src", "shared", "Kaiju", "Motion", name)
# What genetics may do to a full-grown body, see SizeProfile and Traits.
GENES = (.82, 1.03)


def write(path, data):
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps(data, separators=(",", ":")))
    return os.path.getsize(path) // 1024


def place(tris):
    lo, hi = ([f(p[i] for t in tris for p in t) for i in range(3)] for f in (min, max))
    return {"Center": [round((a + b) / 2, 4) for a, b in zip(lo, hi)], "Size": [round(max(b - a, .05), 4) for a, b in zip(lo, hi)]}


def spot(v):
    return [round(c, 3) for c in v]


bad, report, manifest, body_data, built = [], {}, {}, {}, {}
for stage, make in mod.STAGES.items():
    t0 = time.time()
    b = make(T)
    built[stage] = b
    prefix = mod.PREFIX[stage]
    if stage == "Egg":
        lo, hi, _ = b.bounds()
        report[stage] = {"Rest": [round(v, 2) for v in (hi.y - lo.y, hi.x - lo.x, hi.z - lo.z)], "Floor": round(lo.y, 3)}
        print("Egg H %.2f W %.2f L %.2f parts %d tris %d" % (hi.y, hi.x - lo.x, hi.z - lo.z, *b.count()))
    else:
        clips, first, full = mod.clips(b, stage), *mod.SCALE[stage]
        # Genetics count for an Evolved: nothing at its first moment that matters, everything at full growth.
        scale = (first * (GENES[0] if stage == "Evolved" else 1), full * (GENES[1] if stage == "Evolved" else 1))
        r = checks.run(b, clips, scale, free=stage == "Hatchling")
        checks.show(stage, r)
        report[stage] = r
        bad += [stage + ": " + p for p in r["Problems"]]
        if not fast:
            os.makedirs(GAME, exist_ok=True)
            print("   clips %d KB" % write(os.path.join(GAME, stage + ".json"), {c.name: tracks(b, c) for c in clips}))
        # What the water, the camera and the films ask: where the legs pass a height, and how the rig compares.
        body_data[stage] = {"Height": report[stage]["Rest"][0], "Legs": [[spot(b.joints[leg["chain"][-1]]["at"]), spot(leg["tip"])] for leg in b.legs.values()],
                            "Hips": round(b.joints["Hips"]["at"].y, 3)}
    manifest[stage] = {
        "Joints": [{"Name": j, "Parent": i["parent"], "At": [round(c, 4) for c in i["at"]]} for j, i in b.joints.items()],
        "Meshes": [{"Name": "%s%02d_%s" % (prefix, n, j), "Joint": j, "Role": r, "Extra": e, "Color": hexed(b.colors[r]), **place(tris)} for n, ((j, r, e), tris) in enumerate(b.tris.items())],
        "Scale": mod.SCALE.get(stage, (1, 1))}
if not fast:
    os.makedirs(OUT, exist_ok=True)
    write(os.path.join(OUT, "Manifest.json"), manifest)
    write(os.path.join(OUT, "measures.json"), report)
    write(os.path.join(GAME, "Body.json"), body_data)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for stage, b in built.items():
        meshes(b, mod.PREFIX[stage], bpy.context.scene.collection)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), export_format="GLB", export_yup=True, export_apply=False,
                              export_animations=False, export_skins=False, export_extras=False, export_materials="EXPORT")
print("RESULT", "FAILED\n  " + "\n  ".join(bad) if bad else "ALL PASS")
