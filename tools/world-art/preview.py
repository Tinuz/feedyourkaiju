# Renders a plan in Blender from its key view and from the game camera, before anything goes to Studio.
# blender -b --factory-startup --python preview.py -- <plan> <output folder> [view names]
import bpy, os, sys, json, math, importlib
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mathutils import Matrix, Vector
import plankit as pk
a = sys.argv[sys.argv.index("--") + 1:]; which, out, only = a[0], a[1], a[2:]
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")); UP = os.path.join(ROOT, "assets", "upload", "worlds")
P = importlib.import_module("plan_" + which).PLAN
bpy.ops.wm.read_factory_settings(use_empty=True)
B = lambda p: Vector((p[0], -p[2], p[1]))
MODELS, OBJ, PAL = {}, {}, set()
for n in ["common"] + P.sets + ["ground_" + which]:
    j = json.load(open(os.path.join(UP, n + ".json"))); m = j["models"]; PAL.add(j["palette"]); MODELS.update(m); names = [p["mesh"] for v in m.values() for p in v["parts"]]
    with bpy.data.libraries.load(os.path.join(UP, n + ".blend"), link=False) as (src, dst): dst.objects = list(names)
    for o, k in zip(dst.objects, names): OBJ[k] = o
if len(PAL) > 1: print("@@ PALETTE DIFFERS, rebuild all sets")
sc = bpy.context.scene; tris = 0; miss = set()
def place(m, x, y, z, t, s):
    global tris
    if m not in MODELS: miss.add(m); return
    M = Matrix.Translation(B((x, y, z))) @ Matrix.Rotation(math.radians(t), 4, "Z") @ Matrix.Scale(s, 4)
    for p in MODELS[m]["parts"]:
        o = OBJ[p["mesh"]].copy(); o.matrix_world = M @ Matrix.Translation(B(p["center"])); sc.collection.objects.link(o); tris += p["tris"]
for g in json.load(open(os.path.join(UP, "ground_" + which + ".json")))["models"]: place(g, 0, 0, 0, 0, 1)
for i in P.items: place(i["m"], i["x"], i["y"], i["z"], i["t"], i["s"])
for i in P.movers:
    if "x" in i: place(i["m"], i["x"], i.get("y", 0), i["z"], i.get("t", 0), i.get("s", 1))
    elif i.get("pts"):
        L_ = pk.length([p[:2] for p in i["pts"]]); d = i.get("start", 0) * L_
        for k, m in enumerate(i.get("cars", [i["m"]])):
            q, h = pk.along([p[:2] for p in i["pts"]], max(0, d - k * i.get("gap", 0))); place(m, q[0], i.get("y", 0), q[1], h, i.get("s", 1))
print("@@", P.id, "items", len(P.items), "movers", len(P.movers), "tris", tris, "MISSING", miss)
L = P.light
def lin(c): return tuple((v / 255) ** 2.2 for v in c)
sun = bpy.data.lights.new("sun", "SUN"); sun.energy = L["sun"]; sun.angle = .02; sun.color = lin(L["suncolor"])
o = bpy.data.objects.new("sun", sun); o.rotation_euler = B(L["toward"]).to_track_quat("Z", "Y").to_euler(); sc.collection.objects.link(o)
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; nt = w.node_tree
bg = next(n for n in nt.nodes if n.type == "BACKGROUND"); wo = next(n for n in nt.nodes if n.type == "OUTPUT_WORLD")
# camera sees the sky gradient, the scene is lit by a plain ambient colour
bg.inputs[0].default_value = (*lin(L["ambient"]), 1); bg.inputs[1].default_value = L["fill"]
bg2 = nt.nodes.new("ShaderNodeBackground"); mixs = nt.nodes.new("ShaderNodeMixShader"); lp_ = nt.nodes.new("ShaderNodeLightPath"); co = nt.nodes.new("ShaderNodeTexCoord"); sep = nt.nodes.new("ShaderNodeSeparateXYZ"); ramp = nt.nodes.new("ShaderNodeValToRGB")
nt.links.new(co.outputs["Generated"], sep.inputs[0]); nt.links.new(sep.outputs[2], ramp.inputs[0]); nt.links.new(ramp.outputs[0], bg2.inputs[0])
ramp.color_ramp.elements[0].color = (*lin(L["horizon"]), 1); ramp.color_ramp.elements[0].position = 0.0; ramp.color_ramp.elements[1].color = (*lin(L["zenith"]), 1); ramp.color_ramp.elements[1].position = .55
nt.links.new(lp_.outputs["Is Camera Ray"], mixs.inputs[0]); nt.links.new(bg.outputs[0], mixs.inputs[1]); nt.links.new(bg2.outputs[0], mixs.inputs[2]); nt.links.new(mixs.outputs[0], wo.inputs[0])
for e in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):
    try: sc.render.engine = e; break
    except TypeError: pass
sc.view_settings.view_transform = "Standard"
# distance haze: mixed into every material by camera distance
haze = lin(L["haze"]); h0, h1, hm = L["fog"]
for m in bpy.data.materials:
    if not m.use_nodes: continue
    t = m.node_tree; mo = next((n for n in t.nodes if n.type == "OUTPUT_MATERIAL"), None)
    if not mo or not mo.inputs[0].links: continue
    src = mo.inputs[0].links[0].from_socket; cd = t.nodes.new("ShaderNodeCameraData"); mr = t.nodes.new("ShaderNodeMapRange"); em = t.nodes.new("ShaderNodeEmission"); mx = t.nodes.new("ShaderNodeMixShader")
    mr.inputs[1].default_value, mr.inputs[2].default_value, mr.inputs[3].default_value, mr.inputs[4].default_value = h0, h1, 0, hm
    em.inputs[0].default_value = (*haze, 1); t.links.new(cd.outputs["View Distance"], mr.inputs[0]); t.links.new(mr.outputs[0], mx.inputs[0]); t.links.new(src, mx.inputs[1]); t.links.new(em.outputs[0], mx.inputs[2]); t.links.new(mx.outputs[0], mo.inputs[0])
cam = bpy.data.cameras.new("c"); cam.clip_end = 6000; cam.sensor_fit = "VERTICAL"; co_ = bpy.data.objects.new("c", cam); sc.collection.objects.link(co_); sc.camera = co_
sc.render.resolution_x, sc.render.resolution_y = 1600, 900
for name, v in P.views:
    if only and name not in only: continue
    if name == "map":
        cam.type = "ORTHO"; cam.ortho_scale = v["size"] * 9 / 16 if False else v["size"]; co_.location = B((v["x"], 900, v["z"])); co_.rotation_euler = (0, 0, 0); cam.clip_end = 3000; mm = 1
        sc.render.resolution_x = sc.render.resolution_y = 1300
    else:
        cam.type = "PERSP"; sc.render.resolution_x, sc.render.resolution_y = 1600, 900
        co_.location = B(v["pos"]); co_.rotation_euler = (B(v["look"]) - B(v["pos"])).to_track_quat("-Z", "Y").to_euler(); cam.angle = math.radians(v.get("fov", 62))
    sc.render.filepath = os.path.join(out, "%s_%s.png" % (which, name)); bpy.ops.render.render(write_still=True)
