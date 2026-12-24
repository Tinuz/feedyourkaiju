# Vehicles from the Synty kits, without armour, dirt or lettering. The kits paint grime into their textures, so a face gets
# its tone from what it is (glass, wheel, lamp, sill, roof) and only for the rest from how light the kit paints it.
import bpy, bmesh, math, os, random
from mathutils import Matrix, Vector
import numpy as np
from worldkit import INDEX, ROOT, cull
from lowpoly import to_blender, to_roblox

STUDIO = os.path.abspath(os.path.join(ROOT, "..", ".."))
APO = os.environ.get("APOCALYPSE", os.path.join(STUDIO, "games", "Unity", "StarFighter", "My project", "Assets", "PolygonApocalypse"))
ARCHIVE = os.path.join(STUDIO, "archive", "Barkour", "village")
LEAVE = ("Armour", "Amour", "Ram_", "Roof_Props", "WireMesh", "Interior", "SteeringW", "Cage", "Payload", "Chair", "Block", "Intake", "BullBars", "TowHook", "Suspention", "Lights_01", "Dish", "Antenna", "Aerial")
_px = {}

def pixels(path):
    if path not in _px:
        im = bpy.data.images.load(path); w, h = im.size
        _px[path] = np.array(im.pixels[:], dtype=np.float32).reshape(h, w, -1), w, h
    return _px[path]

def vehicle(s, file, length, body, deep="Hull", roof=None, stripe=None, leave=(), keep=(), more=(), width=1, height=1, wheels=1, lamps=True, fill=(), bed=None, slim=None, cut=None):
    """One vehicle, foot at y = 0, front at +z. body, deep (sills) and roof are tones; more: other files as (name, shift, tone);
    fill: dark boxes inside (x1, y1, z1, x2, y2, z2); stripe: (tone, half width, y1, y2, z1, z2); cut: nothing above this height."""
    roof = roof or body
    bm = bmesh.new(); bm.faces.layers.int.new("tone"); info = []
    for name, shift, own in ((file, (0, 0, 0), None),) + tuple(more):
        path = os.path.join(APO, "Models", "SM_Veh_%s.fbx" % name)
        apo = os.path.exists(path)
        if not apo: path = os.path.join(ARCHIVE, "SM_Veh_%s.fbx" % name)
        px = pixels(os.path.join(APO, "Textures", "Veh", "PolygonApocalypse_Vehicle_Texture_01.png")) if apo else None
        before = set(bpy.data.objects); bpy.ops.import_scene.fbx(filepath=path); new = [o for o in bpy.data.objects if o not in before]
        bpy.context.view_layer.update()
        mesh = [o for o in new if o.type == "MESH" and (any(k in o.name for k in keep) or not any(k in o.name for k in LEAVE + tuple(leave)))]
        for o in mesh:
            # Some parts of some files are in centimetres with their own up axis.
            fix = Matrix.Rotation(math.pi / 2, 4, "X") @ Matrix.Scale(.01, 4) if apo and o.matrix_world.to_scale().x > .5 else Matrix()
            m = Matrix.Translation(shift) @ fix @ o.matrix_world; flip = m.determinant() < 0
            kind = "glass" if "Glass" in o.name else "wheel" if "Wheel" in o.name and "Cover" not in o.name else "body"
            vs = [bm.verts.new(m @ v.co) for v in o.data.vertices]
            mid = sum((v.co for v in vs), Vector()) / max(1, len(vs))
            big = 0
            if kind == "wheel":
                for v in vs: v.co = mid + (v.co - mid) * wheels
                big = max(math.hypot(v.co.y - mid.y, v.co.z - mid.z) for v in vs)
            uv = o.data.uv_layers.active.data
            for p in o.data.polygons:
                idx = list(p.vertices)
                if flip: idx.reverse()
                try: f = bm.faces.new([vs[i] for i in idx])
                except ValueError: continue
                c = None
                if px:
                    a, w, h = px; u = sum(uv[l].uv[0] for l in p.loop_indices) / p.loop_total % 1; v = sum(uv[l].uv[1] for l in p.loop_indices) / p.loop_total % 1
                    c = a[min(h - 1, int(v * h)), min(w - 1, int(u * w))][:3] * 255
                far = 0
                if kind == "wheel":
                    q = f.calc_center_median() - mid; far = math.hypot(q.y, q.z)
                info.append((f, kind, c, far, big, own))
        for o in new: bpy.data.objects.remove(o)
    lo = [min(v.co[i] for v in bm.verts) for i in range(3)]; hi = [max(v.co[i] for v in bm.verts) for i in range(3)]
    q = length / (hi[1] - lo[1])
    if cut:   # aerials
        gone = [f for f, *_ in info if max(v.co.z for v in f.verts) > lo[2] + cut / q]
        dead = set(gone); info = [e for e in info if e[0] not in dead]
        bmesh.ops.delete(bm, geom=gone, context="FACES")
    for v in bm.verts: v.co = Vector(((v.co.x - (lo[0] + hi[0]) / 2) * q * width, (v.co.y - (lo[1] + hi[1]) / 2) * q, (v.co.z - lo[2]) * q * height))
    bm.normal_update(); H = (hi[2] - lo[2]) * q * height; L = length / 2
    for f, kind, c, far, big, own in info:
        n, m = to_roblox(f.normal), to_roblox(f.calc_center_median())
        if kind == "glass": t = "Glass"
        elif own: t = own
        elif kind == "wheel": t = "Chrome" if far < big * .58 and abs(n.x) > .3 else "Tire"
        else:
            r, g, b = c if c is not None else (128, 128, 128); lum = (r + g + b) / 3; sat = max(r, g, b) - min(r, g, b)
            y = m.y / H
            end = abs(m.z) > L * .8; small = f.calc_area() < .09
            if lamps and small and end and .16 < y < .62 and r > b + 45 and r > 85: t = "Danger" if m.z < 0 or r > g + 60 else "WheatLight"
            elif lamps and small and m.z > L * .8 and .16 < y < .5 and lum > 125 and sat < 40 and n.z > .3: t = "WheatLight"
            elif m.y < .1 * H + .12 or n.y < -.6: t = "Hull"
            elif bed and n.y > .6 and bed(m, L, H): t = "Shadow"
            elif end and y < .3: t = "Chrome"
            elif y < .26: t = deep
            elif lum < 40 and abs(n.z) > .5 and end: t = "Hull"
            elif n.y > .55 and y > .72: t = roof
            else: t = body
        f.material_index = INDEX[t]
    W = (hi[0] - lo[0]) * q * width / 2
    def slab(x1, y1, z1, x2, y2, z2, name):
        got = bmesh.ops.create_cube(bm, size=1)["verts"]
        for v in got: v.co = to_blender((x1 + (v.co.x + .5) * (x2 - x1), y1 + (v.co.z + .5) * (y2 - y1), z1 + (.5 - v.co.y) * (z2 - z1)))
        for f in {f for v in got for f in v.link_faces}: f.material_index = INDEX[name]
    # A dark inside, so nobody looks through the windows at seats; and a stripe along the sides.
    for b in fill: slab(b[0], b[1], b[2], b[3], b[4], b[5], "GlassDeep")
    if stripe: slab(-stripe[1], stripe[2], stripe[4], stripe[1], stripe[3], stripe[5], stripe[0])
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=.003)
    cull(bm, 24, 30)
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(5), verts=bm.verts[:], edges=bm.edges[:], delimit={"MATERIAL"})
    if slim:
        from kitpeople import thin
        bm = thin(bm, slim)
    tone = bm.faces.layers.int.get("tone") or bm.faces.layers.int.new("tone")
    for f in bm.faces: f[tone] = f.material_index; f.material_index = 0
    s.raw(bm)
    return H
