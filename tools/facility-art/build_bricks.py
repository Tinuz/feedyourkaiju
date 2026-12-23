# Earlier brick set, no longer the style of the game (see design/ART_DIRECTION.md). Only its plain shapes
# Ring, TankGlass, Gear, Sign and SignRim are still used. One Blender unit is one stud.
# blender --background --factory-startup --python build_bricks.py -- <out.glb>
import bpy, bmesh, json, math, sys
from mathutils import Matrix, Vector

out = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
plain = bpy.data.materials.new("Plain")
manifest = {}

def save(name, bm):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    lo = Vector([min(v.co[i] for v in me.vertices) for i in range(3)])
    hi = Vector([max(v.co[i] for v in me.vertices) for i in range(3)])
    me.transform(Matrix.Translation(-(lo + hi) / 2))
    me.materials.append(plain)
    me.calc_loop_triangles()
    obj = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(obj)
    s = hi - lo
    manifest[name] = {"size": [round(s.x, 3), round(s.z, 3), round(s.y, 3)], "tris": len(me.loop_triangles)}

def box(bm, size, pos=(0, 0, 0), bevel=0.16, segments=1):
    part = bmesh.new()
    bmesh.ops.create_cube(part, size=1)
    bmesh.ops.scale(part, vec=size, verts=part.verts)
    if bevel:
        bmesh.ops.bevel(part, geom=part.edges[:], offset=bevel, segments=segments, profile=0.5, affect="EDGES")
    bmesh.ops.translate(part, vec=pos, verts=part.verts)
    merge(bm, part)

def merge(bm, part):
    me = bpy.data.meshes.new("tmp")
    part.to_mesh(me)
    part.free()
    bm.from_mesh(me)
    bpy.data.meshes.remove(me)

def prism(bm, r1, r2, height, z, sides=8, cap_top=True, cap_bottom=True, turn=None):
    turn = math.pi / sides if turn is None else turn
    ring = lambda r, h: [bm.verts.new((r * math.cos(turn + i * 2 * math.pi / sides), r * math.sin(turn + i * 2 * math.pi / sides), h)) for i in range(sides)]
    a, b = ring(r1, z), ring(r2, z + height)
    for i in range(sides):
        j = (i + 1) % sides
        bm.faces.new((a[i], a[j], b[j], b[i]))
    if cap_bottom:
        bm.faces.new(a[::-1])
    if cap_top:
        bm.faces.new(b)

def studs(bm, nx, ny, top, spacing=2.0, r=0.56, h=0.26):
    for x in range(nx):
        for y in range(ny):
            part = bmesh.new()
            prism(part, r, r * 0.92, h, 0, sides=10, cap_bottom=False)
            bmesh.ops.translate(part, vec=((x - (nx - 1) / 2) * spacing, (y - (ny - 1) / 2) * spacing, top), verts=part.verts)
            merge(bm, part)

def outline(points, depth, bevel=0.0):
    bm = bmesh.new()
    face = bm.faces.new([bm.verts.new((x, 0, z)) for x, z in points])
    got = bmesh.ops.extrude_face_region(bm, geom=[face])
    bmesh.ops.translate(bm, vec=(0, depth, 0), verts=[g for g in got["geom"] if isinstance(g, bmesh.types.BMVert)])
    if bevel:
        bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bevel, segments=1, affect="EDGES")
    return bm

# Walls. Two repeating lengths, a corner post and separate caps for colour.
for name, length in (("Wall6", 6), ("Wall3", 3)):
    bm = bmesh.new()
    box(bm, (length - 0.06, 2, 3), bevel=0.2)
    studs(bm, 3 if length == 6 else 1, 1, 1.5)
    save(name, bm)
bm = bmesh.new(); box(bm, (12 - 0.06, 2, 1.1), bevel=0.2); studs(bm, 6, 1, 0.55); save("Rail12", bm)
bm = bmesh.new(); box(bm, (3, 3, 4), bevel=0.4); save("Post", bm)
bm = bmesh.new(); box(bm, (3.5, 3.5, 1.1), bevel=0.3); studs(bm, 2, 2, 0.55, spacing=1.6, r=0.5); save("Cap", bm)
bm = bmesh.new(); box(bm, (2.4, 2.4, 1.8), bevel=0.5, segments=2); save("Lamp", bm)
# General bevelled bodies. Kept near their natural proportions when scaled.
for name, size, bevel in (("Block", (4, 4, 4), 0.35), ("Slab", (8, 8, 1), 0.2), ("Beam", (8, 1, 1), 0.18), ("Tower", (3, 3, 9), 0.35)):
    bm = bmesh.new(); box(bm, size, bevel=bevel); save(name, bm)
bm = bmesh.new(); box(bm, (6, 4, 3), bevel=0.3); studs(bm, 3, 2, 1.5); save("StudBlock", bm)
# Hopper funnel with an open top.
bm = bmesh.new()
prism(bm, 1.7, 4.0, 3.2, 0, sides=4, cap_top=False)
prism(bm, 3.4, 1.4, -2.7, 3.2, sides=4, cap_top=True, cap_bottom=False)
save("Funnel", bm)
bm = bmesh.new()
for a in range(4):
    part = bmesh.new()
    box(part, (6.4, 0.8, 0.8), (0, 2.8, 0), bevel=0.15)
    bmesh.ops.rotate(part, cent=(0, 0, 0), matrix=Matrix.Rotation(a * math.pi / 2, 3, "Z"), verts=part.verts)
    merge(bm, part)
save("FunnelRim", bm)
# Incubator, tanks and rings.
bm = bmesh.new(); prism(bm, 5, 4.6, 0.9, 0, sides=12); prism(bm, 3.9, 3.5, 0.9, 0.9, sides=12); save("Pedestal", bm)
def ring(outer, inner, h, sides):
    bm = bmesh.new()
    pts = lambda r, z: [bm.verts.new((r * math.cos(i * 2 * math.pi / sides), r * math.sin(i * 2 * math.pi / sides), z)) for i in range(sides)]
    a, b, c, d = pts(outer, 0), pts(outer * 0.97, h), pts(inner, h), pts(inner, 0)
    for lower, upper in ((a, b), (b, c), (c, d), (d, a)):
        for i in range(sides):
            j = (i + 1) % sides
            bm.faces.new((lower[i], lower[j], upper[j], upper[i]))
    return bm
save("Ring", ring(4, 3.3, 0.5, 20))
bm = bmesh.new(); prism(bm, 2.6, 2.6, 0.8, 0); prism(bm, 2.6, 2.0, 0.7, 0.8); save("TankEnd", bm)
bm = bmesh.new(); prism(bm, 2, 2, 6, 0, sides=12); save("TankGlass", bm)
# Icons and signs.
save("Chevron", outline([(-2, 0), (0, 1.7), (2, 0), (2, -1.1), (0, 0.6), (-2, -1.1)], 0.4))
c = 0.9
plate = lambda w, h: [(-w + c, -h), (w - c, -h), (w, -h + c), (w, h - c), (w - c, h), (-w + c, h), (-w, h - c), (-w, -h + c)]
save("Sign", outline(plate(5, 1.8), 0.5))
save("SignRim", outline(plate(5.35, 2.15), 0.35))
teeth = []
for i in range(9):
    for f, r in ((0.0, 1.5), (0.2, 2.0), (0.5, 2.0), (0.7, 1.5)):
        t = (i + f) * 2 * math.pi / 9
        teeth.append((r * math.cos(t), r * math.sin(t)))
save("Gear", outline(teeth, 0.7))
# Broken shell that stays behind in the hatchery.
bm = bmesh.new()
bmesh.ops.create_uvsphere(bm, u_segments=12, v_segments=8, radius=2.2)
bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z > 0.3], context="VERTS")
for v in bm.verts:
    if v.co.z > -0.5:
        v.co.z += 0.55 * math.sin(math.atan2(v.co.y, v.co.x) * 6)
bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.22)
save("Shell", bm)

bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_yup=True, export_apply=True, export_animations=False)
json.dump(manifest, open(out[:-4] + ".json", "w"), indent=1)
print("EXPORTED", out, len(manifest), "meshes", sum(m["tris"] for m in manifest.values()), "tris")
