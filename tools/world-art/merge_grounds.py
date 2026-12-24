# Puts the ground of all five worlds in one upload file, grounds.glb.
import bpy, json, os
UP = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "upload", "worlds"))
bpy.ops.wm.read_factory_settings(use_empty=True); out, pal = {}, set()
for w in ("harborfields", "willow", "palmshore", "ironhaven", "novaprime"):
    j = json.load(open(os.path.join(UP, "ground_%s.json" % w))); pal.add(j["palette"]); names = [p["mesh"] for m in j["models"].values() for p in m["parts"]]
    for m in j["models"].values(): m["ground"] = w
    out.update(j["models"])
    with bpy.data.libraries.load(os.path.join(UP, "ground_%s.blend" % w)) as (a, b): b.objects = names
    for o in b.objects: bpy.context.collection.objects.link(o); o.select_set(True)
mats = {}
for o in bpy.context.collection.objects:         # one palette material for all
    for s in o.material_slots: k = s.material.name.split(".")[0]; s.material = mats.setdefault(k, s.material)
bpy.ops.export_scene.gltf(filepath=os.path.join(UP, "grounds.glb"), export_format="GLB", use_selection=True, export_apply=False, export_yup=True, export_animations=False, export_normals=True)
json.dump({"palette": pal.pop(), "models": out, "kit": {}}, open(os.path.join(UP, "grounds.json"), "w"), indent=1); print("@@ grounds", len(out), "models, palettes left", len(pal), "materials", list(mats))
