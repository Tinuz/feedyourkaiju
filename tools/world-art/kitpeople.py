# People from the City kit (POLYGON Generic characters), cut into limbs that code can move.
# The kit stands with the arms out. Here the arms are lowered on the kit's own skeleton first, so the shoulders keep their
# shape; then every face goes to the limb whose bones hold it, and every cut is closed. All people share one skeleton.
import bpy, bmesh, math, os
from mathutils import Matrix, Vector
import numpy as np
from worldkit import INDEX, KITS, kit_path, atlas, rgb
from lowpoly import to_blender

TALL = 1.7                      # of a grown person, in studs
K = TALL / 1.79                 # the kit is in metres
LIMBS = {
    "Head": ("Neck", "Head", "Eyes", "Eyebrows", "Jaw"), "Torso": ("Hips", "Spine", "Clavicle", "Root"),
    "Arm": ("Shoulder",), "Fore": ("Elbow", "Hand", "Thumb", "IndexFinger", "Finger"), "Thigh": ("UpperLeg",), "Shin": ("LowerLeg", "Ankle", "Ball", "Toes"),
}
PIVOT = {"Head": "Neck", "Torso": "UpperLeg_L", "Arm": "Shoulder_L", "Fore": "Elbow_L", "Thigh": "UpperLeg_L", "Shin": "LowerLeg_L"}
_cast, JOINT = {}, {}

def limb_of(bone):
    side = bone[-2:] if bone[-2:] in ("_L", "_R") else ""
    for limb, starts in LIMBS.items():
        if any(bone.startswith(s) for s in starts): return limb + (side if limb in ("Arm", "Fore", "Thigh", "Shin") else "")
    return "Torso"

def load():
    if _cast: return
    before = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=kit_path("City", "Generic_Characters"))
    new = [o for o in bpy.data.objects if o not in before]
    rig = next(o for o in new if o.type == "ARMATURE")
    for p in rig.pose.bones: p.rotation_mode = "QUATERNION"
    # Arms down, a little away from the body: turned about the front axis in world space.
    for side, turn in (("L", 1), ("R", -1)):
        p = rig.pose.bones["Shoulder_" + side]
        head = rig.matrix_world @ p.head
        m = Matrix.Translation(head) @ Matrix.Rotation(math.radians(88 * turn), 4, "Y") @ Matrix.Translation(-head)
        p.matrix = rig.matrix_world.inverted() @ m @ rig.matrix_world @ p.matrix
        bpy.context.view_layer.update()
    for name in {*PIVOT.values(), "Root"}: JOINT[name] = (rig.matrix_world @ rig.pose.bones[name].head) * K
    px, w, h = atlas("City")
    deps = bpy.context.evaluated_depsgraph_get()
    for o in new:
        if o.type != "MESH": continue
        groups = [limb_of(g.name) for g in o.vertex_groups]
        hold = []
        for v in o.data.vertices:
            d = {}
            for g in v.groups: d[groups[g.group]] = d.get(groups[g.group], 0) + g.weight
            hold.append(d or {"Head": 1})
        me = o.evaluated_get(deps).to_mesh()
        at = [(o.matrix_world @ v.co) * K for v in me.vertices]
        uv = o.data.uv_layers.active.data
        faces = []
        for p in o.data.polygons:
            u = sum(uv[l].uv[0] for l in p.loop_indices) / p.loop_total % 1; v = sum(uv[l].uv[1] for l in p.loop_indices) / p.loop_total % 1
            c = px[min(h - 1, int(v * h)), min(w - 1, int(u * w))][:3] * 255
            faces.append((list(p.vertices), tuple(int(x) for x in c)))
        _cast[o.name.replace("SM_Gen_Chr_", "")] = (at, hold, faces)
    for o in new: bpy.data.objects.remove(o)

def piece(s, who, limbs, table, scale=1, hair=None, hairtone="Hair", skirt=(), flare=.5, slim=None, beard=False, pivot=None, side="_L"):
    """Adds limbs of one character to a shape, with the joint of the first limb at the origin.
    table: {"#rrggbb": token}; skirt: source colours that belong to the body, however the legs move; slim: share of the triangles to keep."""
    load()
    keys = [(rgb(h), t) for h, t in table.items() if h.startswith("#")]
    first = limbs[0].split("_")[0]
    zero = Vector(JOINT[pivot or PIVOT[first]])
    if first in ("Head", "Torso") and not pivot: zero.x = 0
    want = {l if l in ("Head", "Torso") or l[-2:] in ("_L", "_R") else l + side for l in limbs}
    for name, whole in [(who, False)] + ([("Attach_" + hair, True)] if hair and "Head" in limbs else []):
        at, hold, faces = _cast[name]
        bm = bmesh.new(); tone = bm.faces.layers.int.new("tone"); vs = {}
        hem = min((at[i].z for f, c in faces for i in f if near(c, skirt)), default=0); top = JOINT["UpperLeg_L"].z
        for idx, c in faces:
            cloth = near(c, skirt)
            if whole: mine = True
            elif cloth: mine = "Torso" in want
            else:
                mass = {}
                for i in idx:
                    for l, w in hold[i].items(): mass[l] = mass.get(l, 0) + w / len(idx)
                most = max(mass, key=mass.get)
                # Faces across a joint go to both limbs, so a bent knee shows no gap.
                mine = most in want or (any(mass.get(l, 0) > .4 for l in want) and not (skirt and "Torso" in want))
            if not mine: continue
            for i in idx:
                if i not in vs:
                    p = at[i].copy()
                    if cloth and p.z < top: q = 1 + flare * (top - p.z) / max(.01, top - hem); p.x *= q; p.y *= q
                    vs[i] = bm.verts.new((p - zero) * scale)
            try: f = bm.faces.new([vs[i] for i in idx])
            except ValueError: continue
            t = hairtone if whole else min(keys, key=lambda e: sum((e[0][i] - c[i]) ** 2 for i in range(3)))[1]
            # The kit paints scalp and stubble in one colour: below the brows it is only hair on somebody with a beard.
            if near(c, ("#cdb3a1",)) and not beard and sum(at[i].z for i in idx) / len(idx) < 1.625 * K and sum(at[i].y for i in idx) / len(idx) < .03: t = table["#ffccae"]
            f.material_index = INDEX[t]
        bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=.002 * scale)
        if not whole:
            for f in bmesh.ops.holes_fill(bm, edges=[e for e in bm.edges if e.is_boundary], sides=60)["faces"]:
                near_by = [g.material_index for e in f.edges for g in e.link_faces if g is not f]
                f.material_index = max(set(near_by), key=near_by.count) if near_by else INDEX["Hull"]
        bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(4), verts=bm.verts[:], edges=bm.edges[:], delimit={"MATERIAL"})
        if slim: bm = thin(bm, slim)
        tone = bm.faces.layers.int.get("tone") or bm.faces.layers.int.new("tone")
        for f in bm.faces: f[tone] = f.material_index; f.material_index = 0
        s.raw(bm)

def near(c, colors): return any(sum((a - b) ** 2 for a, b in zip(rgb(h), c)) < 60 for h in colors)

def thin(bm, share):
    """Fewer triangles, for people who are only seen from a Kaiju's height."""
    me = bpy.data.meshes.new("thin"); bm.to_mesh(me); bm.free()
    for i in range(max((p.material_index for p in me.polygons), default=0) + 1): me.materials.append(bpy.data.materials.get("slot") or bpy.data.materials.new("slot"))
    o = bpy.data.objects.new("thin", me); bpy.context.collection.objects.link(o)
    m = o.modifiers.new("d", "DECIMATE"); m.ratio = share; m.use_collapse_triangulate = True
    out = bmesh.new(); out.from_object(o, bpy.context.evaluated_depsgraph_get())
    bpy.data.objects.remove(o); bpy.data.meshes.remove(me)
    return out

# The people of the streets. Each has its own clothes from the kit, in the colours of the game.
SKIN = {"#ffccae": "Skin", "#d3a98e": "Skin", "#edaf97": "Skin", "#4f412d": "Hair", "#000000": "Ink"}
DARK = {"#ffccae": "SkinDeep", "#d3a98e": "SkinDeep", "#edaf97": "SkinDeep", "#4f412d": "Ink", "#000000": "Ink"}
def look(skin, hair, **c): return {**skin, "#cdb3a1": hair, **{"#" + k[1:]: v for k, v in c.items()}}
STREET = [
    dict(who="Street_Male_02", table=look(SKIN, "Hair", ca14c40="River", c49667e="Hull", c9da2a8="White", c2a2c2f="Ink")),
    dict(who="Street_Female_04", hair="Hair_01", hairtone="ClayDeep", skirt=("#35383c",), table=look(SKIN, "ClayDeep", ca14c40="Barn", c35383c="Slate", c25272a="Ink")),
    dict(who="Street_Male_01", beard=True, table=look(SKIN, "ClayDeep", ca14c40="Rail", c35383c="Hull", cadb2b9="White", c5f686e="Slate", c477bb0="River", c6f4f3a="ClayDeep", c25272a="Ink", c762d24="RailDeep")),
    dict(who="Street_Male_04", table=look(DARK, "Ink", ca14c40="Rail", c7c8558="ClayDeep", c535151="Hull", c762d24="RailDeep", ce0e0e0="White")),
    dict(who="Business_Male_01", table=look(SKIN, "Slate", c35383c="Hull", c2b2d31="Hull", c151515="Ink", c9da2a8="White", c553123="Barn")),
    dict(who="Street_Female_03", hair="Hair_02", hairtone="Ink", table=look(DARK, "Ink", c33669d="River", c8e3a2e="Peach", cb49770="Timber", c363b3f="Hull")),
    dict(who="Street_Male_03", hat="WheatLight", table=look(SKIN, "Hair", c254f68="ClayDeep", cabb2ac="Sage", c151515="Ink", cf4b652="Rail", c929993="SageDeep")),
    dict(who="Street_Female_01", hair="Hair_03", hairtone="Timber", table=look(SKIN, "Timber", ca14c40="Mint", c2a2c2f="Slate", c25272a="Hull", c414549="SlateLight", cb3afac="White", c95908b="Rim", c477bb0="River")),
    dict(who="Street_Female_02", hair="Hair_01_alt", hairtone="Ink", table=look(DARK, "Ink", c49667e="WallBlue", ca14c40="BridgeLight", c574633="ClayDeep", c9da2a8="White", cccd1ce="White")),
    dict(who="Jumpsuit_Male_01", helmet="Rail", table=look(SKIN, "Hair", cb06f24="Bridge", cbd8436="White", c2a2c2f="Ink", c955b1a="BridgeDeep", cc1af97="White", cb4b1af="White", c9da7b0="Chrome")),
]
# The two researchers of the island: a white coat over a suit, and the blue overall of the keeper.
LAB = {
    "LabScientist": dict(who="Business_Male_01", beard=True, table=look(SKIN, "ClayDeep", c35383c="White", c2b2d31="Slate", c151515="Ink", c9da2a8="Mint", c553123="River")),
    "LabKeeper": dict(who="Jumpsuit_Female_01", hair="Hair_02", hairtone="Hair", table=look(SKIN, "Hair", cb06f24="River", cbd8436="White", c2a2c2f="Hull", c955b1a="Hull", cc1af97="White", cb4b1af="White", c9da7b0="Rail", c8c8987="Rim")),
}
def headwear(s, person, top):
    """A hat or a helmet on a kit head. top: height of the crown above the neck."""
    hat, helmet = person.get("hat"), person.get("helmet")
    if hat: s.cyl(0, -.01, top - .1, top - .06, .27, .26, 10, hat); s.cyl(0, -.01, top - .08, top + .05, .15, .12, 10, hat)
    if helmet: s.cyl(0, -.01, top - .11, top - .06, .2, .19, 10, helmet); s.cyl(0, -.01, top - .07, top + .02, .165, .14, 10, helmet); s.cyl(0, -.01, top + .02, top + .06, .14, .06, 10, helmet)
def args(p, *names): return {k: v for k, v in p.items() if k in names}

def parade(S, path):
    """Everybody put together: standing, running and with the arms up, on the joints the game uses."""
    from worldkit import light
    from lowpoly import to_roblox
    J = {k: to_roblox(v) for k, v in JOINT.items()}
    print("JOINTS", {k: [round(x, 3) for x in v] for k, v in J.items()})
    R = lambda a, axis="X": Matrix.Rotation(a, 4, axis)
    T = lambda v: Matrix.Translation(Vector(v))
    hip, neck, sh, el, kn = J["UpperLeg_L"], J["Neck"], J["Shoulder_L"], J["Elbow_L"], J["LowerLeg_L"]
    # Roblox axes: x right, y up, z ahead; a swing forward is a negative turn about x.
    def pose(lean, al, ar, el_, er_, tl, tr, kl, kr):
        body = T((0, hip.y, 0)) @ R(lean)
        b = {"Torso": [body], "Head": [body @ T((0, neck.y - hip.y, neck.z - hip.z))]}
        arm = [body @ T((k * sh.x, sh.y - hip.y, sh.z - hip.z)) @ R(a) for k, a in ((-1, al), (1, ar))]
        b["Arm"] = arm; b["Fore"] = [m @ T((0, el.y - sh.y, el.z - sh.z)) @ R(a) for m, a in zip(arm, (el_, er_))]
        leg = [T((k * hip.x, hip.y, 0)) @ R(a + lean * .25) for k, a in ((-1, tl), (1, tr))]
        b["Thigh"] = leg; b["Shin"] = [m @ T((0, kn.y - hip.y, kn.z - hip.z)) @ R(a) for m, a in zip(leg, (kl, kr))]
        return b
    poses = [pose(.02, 0, 0, -.18, -.18, -.04, -.04, .06, .06), pose(.3, 1.0, -1.0, -1.5, -1.5, -1.2, .7, .5, 1.2), pose(.16, -2.7, -2.5, -.4, -.6, .6, -1.1, 1.3, .4)]
    B = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # to Blender axes
    for i in range(len(STREET)):
        for j, b in enumerate(poses):
            for limb, frames in b.items():
                p = S.manifest["P%d_%s" % (i + 1, limb)]["parts"][0]
                for f in frames:
                    o = bpy.data.objects[p["mesh"]].copy(); bpy.context.collection.objects.link(o)
                    o.matrix_world = Matrix.Translation((i * 1.25, j * 2.4, 0)) @ R(.45, "Z") @ B @ f @ T(p["center"]) @ B.inverted()
    for o in S.models: o.hide_render = True
    sc = bpy.context.scene; cam = bpy.data.cameras.new("c"); cam.type = "ORTHO"; cam.ortho_scale = 13.2
    o = bpy.data.objects.new("c", cam); bpy.context.collection.objects.link(o); sc.camera = o
    o.rotation_euler = (math.radians(68), 0, 0); o.location = Vector((5.6, 2.4, .9)) + o.rotation_euler.to_matrix() @ Vector((0, 0, 60))
    sc.render.resolution_x, sc.render.resolution_y = 1900, 800
    light(sc, (-.45, -.5, .74), 3.2, (.62, .74, .9), .8)
    sc.render.filepath = path; bpy.ops.render.render(write_still=True)
