# Headless export of selected kit models to one GLB. Source kits stay untouched. Made for the earlier
# style: the game now only uses Coral01 from it. New art comes from build_lowpoly.py.
# blender --background --factory-startup --python export_kit.py -- <kit root> <out.glb> <scifi|jungle> [atlas.png]
import bpy, json, os, sys
from mathutils import Matrix, Vector

root, out, which = sys.argv[sys.argv.index("--") + 1:][:3]
atlas = (sys.argv[sys.argv.index("--") + 1:] + [None])[3]
SETS = {
    "scifi": """Prop_Crate_01 Prop_Crate_02 Prop_Crate_Wide_01 Prop_Barrel_01 Prop_Battery_01 Prop_Battery_03
        Prop_ControlPanel_04 Prop_Medical_Isolator_01 Prop_Medical_Machine_01 Prop_Detail_Machine_01
        Prop_Engine_Construction_01 Prop_EnergyPort_01 Prop_MapTable_01 Prop_Detail_Tank_01 Prop_Detail_Pipes_01
        Prop_Detail_Pipe_Pillar_01 Prop_AirVent_Large_01 Prop_Cart_Filled_01 Prop_Satellite_Stand_01
        Prop_Desk_Small_01 Prop_TestTubes_01""",
    "jungle": """Env_Bush_Palm_02 Env_Bush_Palm_03 Env_Fern_01 Env_Fern_02 Env_Fern_03 Env_Flower_01 Env_Flowers_01
        Env_Flower_Pitcher_02 Env_Rock_01 Env_Rock_02 Env_Rock_03 Env_Rock_04 Env_Rock_Pile_03 Env_Rock_Round_01
        Env_Rock_Cliff_01 Env_Tree_Banana_01 Prop_Coral_01 Prop_Coral_04""",
}
# Billboard cards for distant LODs, and stems that need their own colour.
DROP = {"CardSHD"}
SPLIT = {"Env_Tree_Banana_01": {"lambert21": "Trunk"}}

bpy.ops.wm.read_factory_settings(use_empty=True)
index = {}
for base, _, files in os.walk(root):
    for f in files:
        if f.lower().endswith(".fbx") and not f.startswith("._"):
            index.setdefault(f[:-4], os.path.join(base, f))

shared = bpy.data.materials.new("Atlas" if atlas else "Plain")
shared.use_nodes = True
bsdf = next(n for n in shared.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
if atlas:
    tex = shared.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(atlas)
    shared.node_tree.links.new(tex.outputs[0], bsdf.inputs["Base Color"])

manifest = {}
def finish(obj, name):
    me = obj.data
    while me.color_attributes:
        me.color_attributes.remove(me.color_attributes[0])
    me.materials.clear()
    me.materials.append(shared)
    for p in me.polygons:
        p.material_index = 0
    lo = Vector([min(v.co[i] for v in me.vertices) for i in range(3)])
    hi = Vector([max(v.co[i] for v in me.vertices) for i in range(3)])
    c = (lo + hi) / 2
    me.transform(Matrix.Translation(-c))
    me.calc_loop_triangles()
    obj.name = me.name = name
    s = hi - lo
    manifest[name] = {"size": [round(s.x, 3), round(s.z, 3), round(s.y, 3)], "tris": len(me.loop_triangles)}

for short in SETS[which].split():
    before = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=index["SM_" + short])
    new = [o for o in bpy.data.objects if o not in before]
    parts = {}
    for o in [o for o in new if o.type == "MESH"]:
        world = o.matrix_world.copy()
        names = [s.material.name.split(".")[0] if s.material else "" for s in o.material_slots] or [""]
        groups = {}
        for p in o.data.polygons:
            mat = names[min(p.material_index, len(names) - 1)]
            if mat in DROP:
                continue
            groups.setdefault(SPLIT.get(short, {}).get(mat, ""), []).append(p.index)
        for key, faces in groups.items():
            copy = o.copy()
            copy.data = o.data.copy()
            copy.parent = None
            copy.matrix_world = Matrix.Identity(4)
            bpy.context.collection.objects.link(copy)
            keep = set(faces)
            import bmesh
            bm = bmesh.new()
            bm.from_mesh(copy.data)
            bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.index not in keep], context="FACES")
            bm.transform(world)
            if world.determinant() < 0:
                bmesh.ops.reverse_faces(bm, faces=bm.faces)
            bm.to_mesh(copy.data)
            bm.free()
            parts.setdefault(key, []).append(copy)
    for o in new:
        bpy.data.objects.remove(o, do_unlink=True)
    clean = short.replace("Prop_", "").replace("Env_", "").replace("_", "")
    for key, objs in parts.items():
        bpy.ops.object.select_all(action="DESELECT")
        for o in objs:
            o.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        if len(objs) > 1:
            bpy.ops.object.join()
        finish(bpy.context.view_layer.objects.active, clean + key)

for o in list(bpy.data.objects):
    if o.type != "MESH":
        bpy.data.objects.remove(o, do_unlink=True)
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_yup=True, export_apply=True,
    export_animations=False, export_vertex_color="NONE", export_normals=True)
json.dump(manifest, open(out[:-4] + ".json", "w"), indent=1)
print("EXPORTED", out, len(manifest), "meshes", sum(m["tris"] for m in manifest.values()), "tris")
