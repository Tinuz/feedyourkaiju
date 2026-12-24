# Double-sided leaves count once here: Blender drops the second face on import, the file keeps both.
# Reads an upload file back and compares it with its manifest: names, triangles, sizes, limits.
import bpy, json, os, sys
UP = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "upload", "worlds")); n = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True); f = os.path.join(UP, n + ".glb"); bpy.ops.import_scene.gltf(filepath=f); J = json.load(open(os.path.join(UP, n + ".json"))); err = []; tot = top = 0
objs = {o.name: o for o in bpy.data.objects if o.type == "MESH"}
for m in J["models"].values():
    for p in m["parts"]:
        o = objs.pop(p["mesh"], None)
        if not o: err.append("missing " + p["mesh"]); continue
        t = sum(len(q.vertices) - 2 for q in o.data.polygons); tot += t; top = max(top, t); d = o.dimensions
        if not .5 * p["tris"] <= t <= p["tris"]: err.append("%s tris %d/%d" % (p["mesh"], t, p["tris"]))
        if max(abs(a - b) for a, b in zip((d.x, d.z, d.y), p["size"])) > .02: err.append("%s size %s/%s" % (p["mesh"], tuple(round(v, 2) for v in d), p["size"]))
        if t > 20000: err.append("%s too heavy" % p["mesh"])
        if max(d) > 2048: err.append("%s longer than 2048: %s" % (p["mesh"], round(max(d))))
if objs: err.append("extra %s" % list(objs)[:4])
print("@@ %-13s %5.1f MB, %d meshes, %d tris, heaviest %d, palette %s, %s" % (n, os.path.getsize(f) / 1e6, sum(len(m["parts"]) for m in J["models"].values()), tot, top, J["palette"][:6], err or "ok"))
