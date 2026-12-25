# Saves the redesigned Voltide. Run from the project root:
#   blender --background --factory-startup --python tools/kaiju-species/voltide_build.py
# Writes the walk of every stage and the places of its limbs (Body.json) to src/shared/Kaiju/Motion/Voltide, and to design/Voltide, next to the first models and never over them:
#   Voltide-Kaiju.blend   three stages on their rig, side by side, with the moves of the game on the timeline and the walk as a track of its own
#   Voltide-Kaiju.glb     all stages at the origin, one mesh per joint and colour role: the file for Roblox
#   Voltide-Kaiju.json    rig, roles, colours and places, for the installer
import json, os, sys
if "--" in sys.argv:        # it would build Voltide anyway and write over the files in design/Voltide
    raise SystemExit("Error: this builds Voltide only and takes no arguments. Base models: tools/kaiju-base/build.py")
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "kaiju-base")]
from kaijukit import *
import checks
import voltide as mod
from sculpt import no_home

T = tokens(os.path.join(ROOT, "src", "shared", "ArtTokens.luau"))
OUT = os.path.join(ROOT, "design", "Voltide")
GAME = os.path.join(ROOT, "src", "shared", "Kaiju", "Motion", "Voltide")
MOVES = (("rest", 1), ("rest", 20), ("roar", 40), ("roar", 70), ("rest", 95), ("claw", 112), ("claw", 124), ("rest", 150), ("slam up", 176), ("slam", 188), ("slam", 206), ("rest", 236), ("storm", 256), ("storm", 290), ("rest", 320))
LIMITS = {"H": 42, "W": 30, "L": 60}


def place(tris):
    lo, hi = ([f(p[i] for t in tris for p in t) for i in range(3)] for f in (min, max))
    return {"Center": [round((a + b) / 2, 4) for a, b in zip(lo, hi)], "Size": [round(max(b - a, .05), 4) for a, b in zip(lo, hi)]}


built, walks, limbs, manifest, bad = {}, {}, {}, {}, []
for stage, make in mod.STAGES.items():
    b = built[stage] = make(T)
    lo, hi, _ = b.bounds()
    size = {"H": hi.y - lo.y, "W": hi.x - lo.x, "L": hi.z - lo.z}
    # Genetics make a full-grown Evolved another 3 percent larger.
    top = mod.SCALE[stage][1] * (1.03 if stage == "Evolved" else 1)
    for k, v in size.items():
        if v * top > LIMITS[k]:
            bad.append("%s %s %.1f > %d" % (stage, k, v * top, LIMITS[k]))
    # What the limits do not judge but a street does: the room every move takes at the largest size.
    for name, angles in {**mod.GAME, **mod.OWN.get(stage, {})}.items():
        D = b.turned(angles)
        pts = [D[j] @ V(p) for j, ps in b.cloud().items() for p in ps]
        spread = [(max(p[i] for p in pts) - min(p[i] for p in pts)) * top for i in (1, 0, 2)]
        if name == "rest":
            bad += ["%s rest pose %s %.1f > %d" % (stage, k, v, LIMITS[k]) for k, v in zip("HWL", spread) if v > LIMITS[k]]
        print("   %-8s H %.1f W %.1f L %.1f  turning radius %.1f" % (name, *spread, max(math.hypot(p.x, p.z) for p in pts) * top))
    joints = [j for j in b.joints if j not in ("Mouth", "Crown")]
    if joints != ["Base", "Hips", "LegL", "ShinL", "FootL", "LegR", "ShinR", "FootR", "Chest", "Neck", "Head", "Jaw", "Tail", "ArmL", "ClawL", "ArmR", "ClawR"]:
        bad.append(stage + " joints " + " ".join(joints))
    big = [(k, len(t)) for k, t in b.tris.items() if len(t) > 9000]
    bad += ["%s too many triangles %s" % (stage, big)] if big else []
    mirror = {}
    for (j, r, e), t in b.tris.items():
        if j[-1] in "LR" and j[:-1] in mod.LIMBS:
            mirror.setdefault((j[:-1], r), {})[j[-1]] = len(t)
    bad += ["%s left and right differ %s" % (stage, k) for k, v in mirror.items() if len(set(v.values())) > 1 or len(v) < 2]
    print("%-9s H %.2f W %.2f L %.2f  largest H %.1f W %.1f L %.1f  meshes %d tris %d" % (stage, *size.values(), *[v * top for v in size.values()], *b.count()))
    # The walk: no foot may slide, and every foot and fist has to come where the clip sends it.
    walks[stage] = mod.clips(b, stage)
    r = checks.run(b, walks[stage], (mod.SCALE[stage][0], top), free=True)
    bad += ["%s: %s" % (stage, p) for p in r["Problems"] if not p.startswith("leg H")]       # its fists hang just above the ground at rest
    c, w = walks[stage][0], r["Clips"]["Walk"]
    miss = max(((D := (p := c.at(b, c.length * i / 48)).solve())[leg["chain"][-1]] @ leg["tip"] - leg["tip"] - p.feet[n][0]).length for i in range(48) for n, leg in b.legs.items())
    if miss > .02 * b.joints["Hips"]["at"].y or w["Slide"] > .3:
        bad.append("%s walk: a foot is %.2f from its place, slides %.2f" % (stage, miss, w["Slide"]))
    print("   walk     H %.1f W %.1f L %.1f  slide %.2f studs/s, off its place %.3f, %.1f studs a stride" % (w["Height"] * top, w["Width"] * top, (w["Front"] + w["Rear"]) * top, w["Slide"], miss, c.speed * c.length))
    manifest[stage] = {
        "Joints": [{"Name": j, "Parent": i["parent"], "At": [round(c, 4) for c in i["at"]]} for j, i in b.joints.items()],
        "Meshes": [{"Name": "%s%02d_%s" % (mod.PREFIX[stage], n, j), "Joint": j, "Role": r, "Color": hexed(b.colors[r]), **place(t)} for n, ((j, r, e), t) in enumerate(b.tris.items())],
        "Scale": mod.SCALE[stage], "Moves": {**{k: v for k, v in mod.GAME.items()}, **mod.OWN.get(stage, {})}}
    spot = lambda p: [round(c, 4) for c in p]
    limbs[stage] = {"Joints": {j: spot(b.joints[j]["at"]) for j in ("Hips", "Chest")},
                    "Limbs": [{"Chain": list(leg["chain"]), "At": [spot(b.joints[j]["at"]) for j in leg["chain"]], "Tip": spot(leg["tip"]), "Mid": 0 if leg["foot"] else mod.FIST, "Up": b.joints[leg["chain"][0]]["parent"]} for leg in b.legs.values()]}
with open(os.path.join(OUT, "Voltide-Kaiju.json"), "w", encoding="utf-8", newline="\n") as f:
    f.write(json.dumps(manifest, separators=(",", ":")))
os.makedirs(GAME, exist_ok=True)
for stage, b in built.items():
    with open(os.path.join(GAME, stage + ".json"), "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps({c.name: tracks(b, c, 4) for c in walks[stage]}, separators=(",", ":")))

with open(os.path.join(GAME, "Body.json"), "w", encoding="utf-8", newline="\n") as f:
    f.write(json.dumps(limbs, separators=(",", ":")))

bpy.ops.wm.read_factory_settings(use_empty=True)
for stage, b in built.items():
    meshes(b, mod.PREFIX[stage], bpy.context.scene.collection)
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "Voltide-Kaiju.glb"), export_format="GLB", export_yup=True, export_apply=False, export_animations=False, export_skins=False, export_extras=False, export_materials="EXPORT")

# --- the file to look at and work in ---
bpy.ops.wm.read_factory_settings(use_empty=False)
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
scene = bpy.context.scene
x = 0
for stage, b in built.items():
    col = bpy.data.collections.new("Voltide " + stage)
    scene.collection.children.link(col)
    lo, hi, _ = b.bounds()
    x += (hi.x - lo.x) / 2 + 3
    arm = armature(b, col)
    for ob, joint, role, _ in meshes(b, mod.PREFIX[stage], col):
        ob.vertex_groups.new(name=joint).add(range(len(ob.data.vertices)), 1, "REPLACE")
        ob.modifiers.new("Rig", "ARMATURE").object = arm
        ob.parent = arm
        if role == "Iris":
            q = next(n for n in ob.data.materials[0].node_tree.nodes if n.type == "BSDF_PRINCIPLED")
            q.inputs["Emission Color"].default_value = q.inputs["Base Color"].default_value
            q.inputs["Emission Strength"].default_value = 1.1
    for c in walks[stage]:
        bake(b, arm, c).name = "Voltide %s %s" % (stage, c.name)
    act = arm.animation_data.action = bpy.data.actions.new("Voltide %s moves" % stage)
    act.use_fake_user = True
    poses = {**mod.GAME, **mod.OWN.get(stage, {})}
    for name, frame in MOVES:
        apply_pose(b, arm, b.turned(poses[name]), frame, ())
    arm.location = AXES @ V((x, 0, 0))
    x += (hi.x - lo.x) / 2 + 3
for (name, frame), before in zip(MOVES, (("", 0),) + MOVES):
    if name != before[0]:
        scene.timeline_markers.new(name, frame=frame)
scene.frame_start, scene.frame_end, scene.render.fps = 1, 320, 30
scene.frame_set(1)
me = bpy.data.meshes.new("Ground")
me.from_pydata([(-60, -60, 0), (140, -60, 0), (140, 60, 0), (-60, 60, 0)], [], [(0, 1, 2, 3)])
me.materials.append(material("Ground", (201, 198, 180)))
scene.collection.objects.link(bpy.data.objects.new("Ground", me))
for name, power, turn, tint in (("Key", 4.3, (48, 0, 38), (1, .95, .86)), ("Rim", 2.0, (62, 0, 205), (.62, .8, 1))):
    sun = bpy.data.lights.new(name, "SUN")
    sun.energy, sun.color = power, tint
    ob = bpy.data.objects.new(name, sun)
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
eye, aim = AXES @ V((x * .5 - 12, 24, x * 1.95)), AXES @ V((x * .55, 17.5, 0))
cam.location, cam.rotation_euler, cam.data.lens, cam.data.clip_end = eye, (aim - eye).to_track_quat("-Z", "Y").to_euler(), 50, 2000
scene.view_settings.view_transform = "Standard"
for o in bpy.data.objects:
    if o.type == "ARMATURE":
        o.show_in_front = False
        o.hide_set(False)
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
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "Voltide-Kaiju.blend"), compress=True)

# --- read back what was written ---
bpy.ops.wm.open_mainfile(filepath=os.path.join(OUT, "Voltide-Kaiju.blend"))
for stage, b in built.items():
    arm = bpy.data.objects[stage + "Rig"]
    for name, frame in MOVES[2:]:
        bpy.context.scene.frame_set(frame)
        deps = bpy.context.evaluated_depsgraph_get()
        D, worst = b.turned({**mod.GAME, **mod.OWN.get(stage, {})}[name]), 0
        for ob in [o for o in arm.children if o.type == "MESH"]:
            j = ob["Joint"]
            a, r = ob.evaluated_get(deps), ob.data.vertices[0].co
            want = arm.matrix_world @ (AXES @ (D[j] @ (BACK @ r)))
            worst = max(worst, (a.matrix_world @ a.data.vertices[0].co - want).length)
        if worst > .02:
            bad.append("%s %s rig is %.2f off" % (stage, name, worst))
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(OUT, "Voltide-Kaiju.glb"))
want, got = {m["Name"] for s in manifest.values() for m in s["Meshes"]}, {o.name for o in bpy.data.objects if o.type == "MESH"}
if want != got:
    bad.append("glb and manifest differ: %s" % sorted(want ^ got)[:6])
print("RESULT", "FAILED\n  " + "\n  ".join(bad) if bad else "ALL PASS")
