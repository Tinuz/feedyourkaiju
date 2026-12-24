# Saves one redesigned base model (three stages, own clips) for a review and for Roblox. Run from the project root:
#   blender --background --factory-startup --python-exit-code 1 --python tools/kaiju-species/redesign_build.py -- Alien
# All eight at once, with every picture: tools/kaiju-species/redesign_all.sh
# Reads <name>kaiju.py. Never touches the base models, src/ or Voltide. Writes to design/Kaiju-Redesign/<Name>:
#   <Name>.blend   three stages side by side on their rig, Idle, Walk and Attack after each other on the timeline
#   <Name>.glb     all stages at the origin, one mesh per joint and colour role: the file for Roblox
#   <Name>.json    rig, roles, colours and places, sizes, and the clips as the game reads them
import importlib, json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "kaiju-base"), os.path.join(HERE, "..", "kaiju-base", "bodies")]
from kaijukit import *
import checks
from sculpt import no_home

KNOWN = sorted(f[:-8] for f in os.listdir(HERE) if f.endswith("kaiju.py"))
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) != 1 or args[0].lower() not in KNOWN:
    raise SystemExit("Error: redesign_build.py -- <Name>, one of: " + " ".join(n.capitalize() for n in KNOWN))
mod = importlib.import_module(args[0].lower() + "kaiju")
name = mod.NAME
OUT = os.path.join(ROOT, "design", "Kaiju-Redesign", name)
GENES = (.82, 1.03)     # what genetics may do to an Evolved, see SizeProfile and Traits
WIDEST = 80             # the room for a wing beat, KAIJU_SCALE.md
os.makedirs(OUT, exist_ok=True)


def place(tris):
    lo, hi = ([f(p[i] for t in tris for p in t) for i in range(3)] for f in (min, max))
    return {"Center": [round((a + b) / 2, 4) for a, b in zip(lo, hi)], "Size": [round(max(b - a, .05), 4) for a, b in zip(lo, hi)]}


built, moves_, manifest, bad = {}, {}, {}, []
for stage, make in mod.STAGES.items():
    b = built[stage] = make(None)
    clips = moves_[stage] = mod.clips(b, stage)
    first, full = mod.SCALE[stage]
    g = GENES if stage == "Evolved" else (1, 1)
    r = checks.run(b, clips, (first * g[0], full * g[1]), free=stage == "Hatchling")
    checks.show(stage, r)
    bad += [stage + ": " + p for p in r["Problems"]]
    wide = max(c["Width"] for c in r["Clips"].values()) * full * g[1]
    if wide > WIDEST:
        bad.append("%s moves %.1f wide, more than %d" % (stage, wide, WIDEST))
    bad += ["%s: %s_%s has %d triangles" % (stage, j, role, len(t)) for (j, role, _), t in b.tris.items() if len(t) > 9000]
    manifest[stage] = {
        "Joints": [{"Name": j, "Parent": i["parent"], "At": [round(c, 4) for c in i["at"]]} for j, i in b.joints.items()],
        "Meshes": [{"Name": "%s%02d_%s" % (mod.PREFIX[stage], n, j), "Joint": j, "Role": role, "Color": hexed(b.colors[role]), **place(t)} for n, ((j, role, _), t) in enumerate(b.tris.items())],
        "Scale": mod.SCALE[stage], "Measures": r, "Clips": {c.name: tracks(b, c) for c in clips}}
with open(os.path.join(OUT, name + ".json"), "w", encoding="utf-8", newline="\n") as f:
    f.write(json.dumps(manifest, separators=(",", ":")))

bpy.ops.wm.read_factory_settings(use_empty=True)
for stage, b in built.items():
    meshes(b, mod.PREFIX[stage], bpy.context.scene.collection)
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), export_format="GLB", export_yup=True, export_apply=False, export_animations=False, export_skins=False, export_extras=False, export_materials="EXPORT")

# --- the file to look at and work in ---
bpy.ops.wm.read_factory_settings(use_empty=False)
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
scene = bpy.context.scene
scene.render.fps = RATE
starts, at = {}, 1
for c in moves_["Adult"]:       # rest twice, walk three times, so that there is something to watch
    n = {"Idle": 1, "Walk": 3}.get(c.name, 2)
    starts[c.name] = (at, n)
    scene.timeline_markers.new(c.name, frame=at)
    if c.hit:
        scene.timeline_markers.new("Hit", frame=at + round(c.hit * RATE))
    at += c.frames * n + 6
x = tall = 0
for stage, b in built.items():
    col = bpy.data.collections.new(name + " " + stage)
    scene.collection.children.link(col)
    lo, hi, _ = b.bounds()
    x, tall = x + (hi.x - lo.x) / 2 + 3, max(tall, hi.y)
    b.id = name + stage
    arm = armature(b, col)
    for ob, joint, role, _ in meshes(b, mod.PREFIX[stage], col):
        ob.vertex_groups.new(name=joint).add(range(len(ob.data.vertices)), 1, "REPLACE")
        ob.modifiers.new("Rig", "ARMATURE").object = arm
        ob.parent = arm
        if role == "Iris":
            q = next(n for n in ob.data.materials[0].node_tree.nodes if n.type == "BSDF_PRINCIPLED")
            q.inputs["Emission Color"].default_value = q.inputs["Base Color"].default_value
            q.inputs["Emission Strength"].default_value = 1.1
    for c in moves_[stage]:
        bake(b, arm, c).name = "%s %s" % (stage, c.name)
    for track in arm.animation_data.nla_tracks:
        strip = track.strips[0]
        begin, n = starts[track.name]
        strip.frame_start = begin
        strip.scale, strip.repeat = 1, n        # moving the start alone stretches a strip
        strip.extrapolation, track.mute = "HOLD_FORWARD", False
    arm.location = AXES @ V((x, 0, 0))
    x += (hi.x - lo.x) / 2 + 3
scene.frame_start, scene.frame_end = 1, at
scene.frame_set(1)
me = bpy.data.meshes.new("Ground")
me.from_pydata([(-80, -80, 0), (160, -80, 0), (160, 80, 0), (-80, 80, 0)], [], [(0, 1, 2, 3)])
me.materials.append(material("Ground", (201, 198, 180)))
scene.collection.objects.link(bpy.data.objects.new("Ground", me))
for light, power, turn, tint in (("Key", 4.3, (48, 0, 38), (1, .95, .86)), ("Rim", 2.0, (62, 0, 205), (.62, .8, 1))):
    sun = bpy.data.lights.new(light, "SUN")
    sun.energy, sun.color = power, tint
    ob = bpy.data.objects.new(light, sun)
    ob.rotation_euler = [math.radians(a) for a in turn]
    scene.collection.objects.link(ob)
world = scene.world or bpy.data.worlds.new("Sky")
scene.world = world
world.use_nodes = True
sky = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
sky.inputs[0].default_value, sky.inputs[1].default_value = (.36, .52, .68, 1), .62
cam = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
scene.collection.objects.link(cam)
scene.camera = cam
eye, aim = AXES @ V((x * .5 - 12, tall * .7, max(x * 1.95, tall * 3))), AXES @ V((x * .52, tall * .46, 0))
cam.location, cam.rotation_euler, cam.data.lens, cam.data.clip_end = eye, (aim - eye).to_track_quat("-Z", "Y").to_euler(), 50, 2000
scene.view_settings.view_transform = "Standard"
for o in bpy.data.objects:
    if o.type == "ARMATURE":
        o.show_in_front = False
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type == "VIEW_3D":
            s = area.spaces[0]
            s.shading.type = "MATERIAL"
            s.shading.use_scene_lights = s.shading.use_scene_world = True
            s.region_3d.view_perspective = "CAMERA"
            s.clip_end = 2000
            s.overlay.show_bones = False
scene.render.resolution_x, scene.render.resolution_y = 1920, 1000
bpy.context.preferences.filepaths.save_version = 0      # no .blend1 next to it
no_home()
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, name + ".blend"), compress=True)

# --- read back what was written ---
bpy.ops.wm.open_mainfile(filepath=os.path.join(OUT, name + ".blend"))
scene = bpy.context.scene
for stage, b in built.items():
    arm = bpy.data.objects[name + stage + "Rig"]
    for c in moves_[stage]:
        f = round((c.hit or c.length * .4) * RATE / c.every) * c.every      # a moment that has a key
        scene.frame_set(starts[c.name][0] + f)
        deps = bpy.context.evaluated_depsgraph_get()
        D, worst = c.at(b, f / RATE).solve(), 0
        for ob in [o for o in arm.children if o.type == "MESH"]:
            a, p = ob.evaluated_get(deps), ob.data.vertices[0].co
            want = arm.matrix_world @ (AXES @ (D[ob["Joint"]] @ (BACK @ p)))
            worst = max(worst, (a.matrix_world @ a.data.vertices[0].co - want).length)
        if worst > .05:
            bad.append("%s %s: the rig in the .blend is %.2f off" % (stage, c.name, worst))
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(OUT, name + ".glb"))
want, got = {m["Name"] for s in manifest.values() for m in s["Meshes"]}, {o.name for o in bpy.data.objects if o.type == "MESH"}
if want != got:
    bad.append("glb and json differ: %s" % sorted(want ^ got)[:6])
print("RESULT", name, "FAILED\n  " + "\n  ".join(bad) if bad else "ALL PASS")
if bad:
    raise SystemExit("Error: %s failed" % name)
