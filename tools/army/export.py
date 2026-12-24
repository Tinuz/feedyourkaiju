# Writes the army from the cache of build.py:
#   assets/upload/army/<Unit>.blend   rig, clips and shapes to go on with in Blender   \  made from licensed kits:
#   assets/upload/army/<Unit>.glb     one mesh per joint, one more for its lights      /  never in git
#   design/Leger/rig/<Unit>.json      joints, boxes, muzzles, ragdoll and clips: numbers only, no shapes
#   blender --background --factory-startup --python-exit-code 1 --python tools/army/export.py -- [unit ...]
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import armykit, moves
from armykit import *
from ragdoll import RAGDOLL
sys.path.insert(0, os.path.join(ROOT, "tools", "kaiju-species"))
from sculpt import no_home
RIG = os.path.join(ROOT, "design", "Leger", "rig")
LIGHT = ("Energy", "Spark", "Lab")
SWATCH = 8


def painting(u):
    """All colours of one depot in one small picture: every part of the army shares it."""
    roles = [r for c in armykit.SHADED for r in (c, c + "+", c + "-")] + ["Energy", "Spark", "Stripe", "Lab"]
    n = 8
    px = np.ones((n * SWATCH, n * SWATCH, 4), dtype=np.float32)
    spots = {}
    for i, r in enumerate(roles):
        x, y = i % n, i // n
        px[y * SWATCH:(y + 1) * SWATCH, x * SWATCH:(x + 1) * SWATCH, :3] = [c / 255 for c in u.colors[r]]
        spots[r] = ((x + .5) / n, (y + .5) / n)
    im = bpy.data.images.new("Palette-" + u.side, n * SWATCH, n * SWATCH)
    im.pixels.foreach_set(px.ravel())
    im.filepath_raw, im.file_format = os.path.join(armykit.OUT, "Palette-%s.png" % u.side), "PNG"
    im.save()
    im.pack()
    return im, spots


def coat(name, im, glow):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    q = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    t = m.node_tree.nodes.new("ShaderNodeTexImage")
    t.image, t.interpolation = im, "Closest"
    m.node_tree.links.new(t.outputs["Color"], q.inputs["Base Color"])
    q.inputs["Roughness"].default_value = .62
    if glow:
        m.node_tree.links.new(t.outputs["Color"], q.inputs["Emission Color"])
        q.inputs["Emission Strength"].default_value = 1.6
    return m


def shapes(u):
    """[(object, joint, light)], corners shared only inside one colour so that the facets stay flat."""
    im, spots = painting(u)
    mats = [coat(u.id + " paint", im, False), coat(u.id + " light", im, True)]
    groups = OrderedDict()
    for (j, r, _), tris in u.tris.items(): groups.setdefault((j, r in LIGHT), []).append((r, tris))
    out = []
    for (j, light), sets in groups.items():
        name = "%s_%s%s" % (u.id, j, "_Light" if light else "")
        bm = bmesh.new()
        layer = bm.loops.layers.uv.new("Palette")
        for r, tris in sets:
            seen = {}
            for t in tris:
                vs = [seen.setdefault(tuple(round(c, 5) for c in p), None) or seen.__setitem__(tuple(round(c, 5) for c in p), bm.verts.new(AXES @ p)) or seen[tuple(round(c, 5) for c in p)] for p in t]
                if len(set(vs)) < 3: continue
                try: f = bm.faces.new(vs)
                except ValueError: continue
                for l in f.loops: l[layer].uv = spots[r]
        me = bpy.data.meshes.new(name)
        bm.to_mesh(me)
        bm.free()
        me.materials.append(mats[light])
        ob = bpy.data.objects.new(name, me)
        ob["Joint"] = j
        bpy.context.scene.collection.objects.link(ob)
        out.append((ob, j, light))
    return out


def r4(v): return [round(c, 4) for c in v]


def box(pts):
    lo, hi = pts.min(0), pts.max(0)
    return {"Center": r4((lo + hi) / 2), "Size": r4(np.maximum(hi - lo, .05))}


def solid(pts):
    """The box that bumps into things: without what sticks out thinly, such as an antenna."""
    lo, hi = np.percentile(pts, 5, 0), np.percentile(pts, 95, 0)
    return {"Center": r4((lo + hi) / 2), "Size": r4(np.maximum(hi - lo, .1))}


def fall(u):
    """Per joint what the constraint needs, measured in the rest pose: the game never has to know how a man folds."""
    out, at = {}, {j: i["at"] for j, i in u.joints.items()}
    for j in u.joints:
        stem = j[:-1] if j[:-1] in RAGDOLL else j
        if stem not in RAGDOLL: continue
        kind, mass, *lim = RAGDOLL[stem]
        d = {"Kind": kind, "Mass": mass, "Box": solid(u.cloud()[j])}
        end = next((leg["tip"] for leg in u.legs.values() if leg["chain"][-1] == j), None)
        kid = {"Arm": "Fore", "Leg": "Shin"}.get(stem)
        way = ((end if end is not None else at[kid + j[-1]]) - at[j]).normalized() if end is not None or kid else V((0, 1, 0))
        if kind == "Ball": d.update(Axis=r4(way), Swing=lim[0], Twist=lim[1])
        if kind == "Hinge":
            before = (at[j] - at[u.joints[j]["parent"]]).normalized()
            axis = V((1, 0, 0)) if stem == "Shin" else before.cross(way).normalized()          # knees fold back, elbows as they are bent
            now = math.degrees(math.atan2(before.cross(way).dot(axis), before.dot(way)))
            d.update(Axis=r4(axis), Low=round(lim[0] - now, 1), High=round(lim[1] - now, 1))
        out[j] = d
    return out


names = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
names = names or sorted(f[:-7] for f in os.listdir(os.path.join(armykit.OUT, "cache")) if f.endswith(".pickle"))
os.makedirs(RIG, exist_ok=True)
for n in names:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    u = fetch(n)
    clips = moves.clips(n)
    obs = shapes(u)
    lo, hi, reach = u.bounds()
    cloud = u.cloud()
    data = {"Name": n, "Depot": u.side, "Size": r4(hi - lo), "Reach": round(reach, 2), "Label": round(hi.y + max(1, (hi.y - lo.y) * .08), 2),
            "Joints": [{"Name": j, "Parent": i["parent"], "At": r4(i["at"])} for j, i in u.joints.items()],
            "Parts": {j: box(p) for j, p in cloud.items()},
            "Meshes": [{"Name": o.name, "Joint": j, "Light": light, **box(np.array([(BACK @ v.co)[:] for v in o.data.vertices]))} for o, j, light in obs],
            "Marks": {m: {"Joint": j, "At": r4(p)} for m, (j, p) in u.marks.items()},
            "Triangles": sum(len(o.data.polygons) for o, _, _ in obs)}
    if "Core" in u.joints: data["Core"] = r4(u.joints["Core"]["at"])
    if "HandL" in u.legs: data["Ragdoll"] = {**fall(u), "Gun": {"Kind": "Loose", "Mass": 1, "Box": solid(cloud["Gun"])}}
    data["Clips"] = {c.name: tracks(u, c) for c in clips}
    with open(os.path.join(RIG, n + ".json"), "w", encoding="utf-8", newline="\n") as f: f.write(json.dumps(data, separators=(",", ":")))
    bpy.ops.export_scene.gltf(filepath=os.path.join(armykit.OUT, n + ".glb"), export_format="GLB", export_yup=True, export_apply=False, export_animations=False, export_skins=False, export_extras=False, export_materials="EXPORT")
    # The Blender file: the same parts on a skeleton, every clip as an action of its own.
    arm = armature(u, bpy.context.scene.collection)
    for o, j, _ in obs:
        m = o.modifiers.new("Rig", "ARMATURE")
        m.object = arm
        o.vertex_groups.new(name=j).add(range(len(o.data.vertices)), 1, "REPLACE")
        o.parent = arm
    for c in clips: bake(u, arm, c)
    bpy.context.scene.render.fps = RATE
    no_home()
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(armykit.OUT, n + ".blend"), compress=True)
    b1 = os.path.join(armykit.OUT, n + ".blend1")
    if os.path.exists(b1): os.remove(b1)
    # Read back what the game will get.
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(armykit.OUT, n + ".glb"))
    got = {o.name: o for o in bpy.data.objects if o.type == "MESH"}
    want = {m["Name"]: m for m in data["Meshes"]}
    assert set(got) == set(want), set(got) ^ set(want)
    for k, m in want.items():
        b = box(np.array([(BACK @ (got[k].matrix_world @ v.co))[:] for v in got[k].data.vertices]))
        assert max(abs(x - y) for x, y in zip(b["Center"] + b["Size"], m["Center"] + m["Size"])) < .002, (n, k, b, m)
    print("EXPORT %-11s meshes %2d tris %5d clips %d  glb %d KB blend %d KB json %d KB" % (n, len(want), data["Triangles"], len(clips), *(os.path.getsize(p) // 1024 for p in (os.path.join(armykit.OUT, n + ".glb"), os.path.join(armykit.OUT, n + ".blend"), os.path.join(RIG, n + ".json")))))
