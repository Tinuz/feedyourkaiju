# Helpers for flat-shaded low-poly meshes that share one palette texture.
# Geometry is written in Roblox axes: x east, y up, z south, one unit = one stud.
import bpy, bmesh, csv, math, random
from mathutils import Matrix, Vector

CELL, GRID = 16, 16
COLORS, INDEX = {}, {}

def mix(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))

def load_palette(path):
    """The colours of ArtTokens plus a few in-between shades, so facets differ without leaving the palette."""
    with open(path, encoding="utf-8-sig") as f:
        for row in csv.reader(f):
            hexes = [c for c in row if c.strip().startswith("#")]
            if hexes:
                h = hexes[0].strip()[1:]
                COLORS[row[0].strip()] = tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
    c = COLORS
    black = (0, 0, 0)
    c.update({
        "LeafDeep": mix(c["Leaf"], c["Canopy"], .28), "LeafSoft": mix(c["Leaf"], c["Sunleaf"], .22), "LeafLight": mix(c["Leaf"], c["Sunleaf"], .5),
        "BasaltDeep": mix(c["Basalt"], black, .24), "BasaltLight": mix(c["Basalt"], c["Shelf"], .4),
        "HullLight": mix(c["Hull"], c["Steel"], .4), "Bark": mix(c["Clay"], black, .3), "BarkDeep": mix(c["Clay"], black, .48),
        "SandWet": mix(c["Sand"], c["Clay"], .35), "LagoonLight": mix(c["Lagoon"], c["Foam"], .4), "LagoonDeep": mix(c["Lagoon"], c["Ocean"], .5),
        "CeramicShade": mix(c["Ceramic"], c["Steel"], .3), "Agave": mix(c["Bloom"], c["Lab"], .55), "AgaveDeep": mix(c["Lab"], c["Dusk"], .45),
        "Soil": mix(c["Clay"], black, .58),
    })
    for i, name in enumerate(c):
        INDEX[name] = i
    assert len(c) <= GRID * GRID, len(c)

def palette_image(path):
    size = CELL * GRID
    image = bpy.data.images.new("FacilityPalette", size, size, alpha=False)
    px = [0.0] * (size * size * 4)
    names = list(COLORS)
    for y in range(size):
        for x in range(size):
            i = (y // CELL) * GRID + x // CELL
            rgb = COLORS[names[i]] if i < len(names) else (255, 0, 255)
            o = (y * size + x) * 4
            px[o:o + 4] = [rgb[0] / 255, rgb[1] / 255, rgb[2] / 255, 1]
    image.pixels = px
    image.filepath_raw = path
    image.file_format = "PNG"
    image.save()
    return bpy.data.images.load(path)

def palette_material(image):
    m = bpy.data.materials.new("Palette")
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    tex = m.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = image
    tex.interpolation = "Closest"
    m.node_tree.links.new(tex.outputs[0], bsdf.inputs["Base Color"])
    m.node_tree.nodes.active = tex
    return m

def to_blender(p):
    return Vector((p[0], -p[2], p[1]))

def to_roblox(p):
    return Vector((p[0], p[2], -p[1]))

class Shape:
    """Collects coloured parts. A colour is a name or a function(normal, centre) in Roblox axes."""
    def __init__(self, name, seed=1):
        self.name = name
        self.bm = bmesh.new()
        self.layer = self.bm.faces.layers.int.new("tone")
        self.rng = random.Random(seed)

    def add(self, part, color, fix=True):
        if fix:
            bmesh.ops.recalc_face_normals(part, faces=part.faces)
        part.normal_update()
        layer = part.faces.layers.int.get("tone") or part.faces.layers.int.new("tone")
        for f in part.faces:
            name = color(to_roblox(f.normal), to_roblox(f.calc_center_median())) if callable(color) else color
            f[layer] = INDEX[name]
        me = bpy.data.meshes.new("tmp")
        part.to_mesh(me)
        part.free()
        self.bm.from_mesh(me)
        bpy.data.meshes.remove(me)
        return self

    # --- building blocks -------------------------------------------------
    def box(self, x1, y1, z1, x2, y2, z2, color, bevel=.14, edge=None, taper=None, turn=0, shear=(0, 0)):
        """Chamfered box. edge colours the bevel that faces up; taper scales the top in x and z."""
        part = bmesh.new()
        bmesh.ops.create_cube(part, size=1)
        cx, cy, cz = (x1 + x2) / 2, (y1 + y2) / 2, (z1 + z2) / 2
        w, h, d = x2 - x1, y2 - y1, z2 - z1
        t = taper or (1, 1)
        for v in part.verts:
            top = v.co.z > 0
            x, y, z = v.co.x * w, v.co.z * h, -v.co.y * d
            if top:
                x, z = x * t[0] + shear[0], z * t[1] + shear[1]
            c, s = math.cos(turn), math.sin(turn)
            v.co = to_blender((cx + x * c + z * s, cy + y, cz - x * s + z * c))
        if bevel:
            bmesh.ops.bevel(part, geom=part.edges[:], offset=min(bevel, min(w, h, d) * .3), segments=1, affect="EDGES")
        if edge:
            base = color
            def paint(n, c):
                if n.y > .3 and n.y < .95:
                    return edge
                return base(n, c) if callable(base) else base
            return self.add(part, paint)
        return self.add(part, color)

    def ring(self, points):
        return [to_blender(p) for p in points]

    def loft(self, rings, color, cap=(True, True), fix=True):
        """Connects closed rings of equal length."""
        part = bmesh.new()
        rows = [[part.verts.new(to_blender(p)) for p in ring] for ring in rings]
        n = len(rows[0])
        for a, b in zip(rows, rows[1:]):
            for i in range(n):
                j = (i + 1) % n
                part.faces.new((a[i], a[j], b[j], b[i]))
        if cap[0]:
            part.faces.new(rows[0][::-1])
        if cap[1]:
            part.faces.new(rows[-1])
        return self.add(part, color, fix)

    def cyl(self, x, z, y1, y2, r1, r2, sides, color, turn=0, cap=(True, True)):
        def ring(r, y):
            return [(x + r * math.cos(turn + i * 2 * math.pi / sides), y, z + r * math.sin(turn + i * 2 * math.pi / sides)) for i in range(sides)]
        return self.loft([ring(r1, y1), ring(r2, y2)], color, cap)

    def lathe(self, x, z, profile, sides, color, turn=0, cap=(True, True)):
        rings = [[(x + r * math.cos(turn + i * 2 * math.pi / sides), y, z + r * math.sin(turn + i * 2 * math.pi / sides)) for i in range(sides)] for r, y in profile]
        return self.loft(rings, color, cap)

    def prism(self, points, y1, y2, color, inset=0):
        """Vertical extrusion of a floor polygon [(x, z)]. inset pulls the top edge inwards."""
        cx, cz = sum(p[0] for p in points) / len(points), sum(p[1] for p in points) / len(points)
        def pull(p):
            d = math.hypot(p[0] - cx, p[1] - cz) or 1
            k = 1 - inset / d
            return (cx + (p[0] - cx) * k, y2, cz + (p[1] - cz) * k)
        return self.loft([[(p[0], y1, p[1]) for p in points], [pull(p) for p in points]], color)

    def profile_x(self, points, x1, x2, color):
        """Side profile [(z, y)] extruded along x."""
        return self.loft([[(x1, y, z) for z, y in points], [(x2, y, z) for z, y in points]], color)

    def profile_z(self, points, z1, z2, color):
        """Front profile [(x, y)] extruded along z."""
        return self.loft([[(x, y, z1) for x, y in points], [(x, y, z2) for x, y in points]], color)

    def tube(self, points, r, sides, color):
        """Round pipe through the points. The cross-section turns along with the path, so bends stay round."""
        pts = [Vector(p) for p in points]
        way = [(b - a).normalized() for a, b in zip(pts, pts[1:])]
        rings, a = [], None
        for i, p in enumerate(pts):
            ahead = way[0] if i == 0 else way[-1] if i == len(pts) - 1 else (way[i - 1] + way[i]).normalized()
            if a is None:
                a = ahead.cross(Vector((0, 1, 0)) if abs(ahead.y) < .9 else Vector((1, 0, 0)))
            a = (a - ahead * a.dot(ahead)).normalized()
            b = a.cross(ahead).normalized()
            rings.append([tuple(p + (a * math.cos(k * 2 * math.pi / sides) + b * math.sin(k * 2 * math.pi / sides)) * r) for k in range(sides)])
        return self.loft(rings, color)

    def sheet(self, triangles, color):
        """Loose triangles or quads seen from above; every face keeps the given winding upwards."""
        part = bmesh.new()
        cache = {}
        for face in triangles:
            verts = []
            for p in face:
                key = tuple(round(c, 4) for c in p)
                if key not in cache:
                    cache[key] = part.verts.new(to_blender(p))
                verts.append(cache[key])
            if len(set(verts)) < 3:
                continue
            try:
                f = part.faces.new(verts)
            except ValueError:
                continue
            f.normal_update()
            if f.normal.z < 0:
                f.normal_flip()
        return self.add(part, color, fix=False)

    def blade(self, base, direction, length, width, rise, droop, color, segments=3, fold=.35):
        """One folded leaf. direction is an angle around y; both sides are drawn."""
        dx, dz = math.cos(direction), math.sin(direction)
        px, pz = -dz, dx
        rows = []
        for i in range(segments + 1):
            t = i / segments
            w = width * (math.sin(math.pi * min(1, .18 + t * .82)) if t < 1 else 0)
            y = base[1] + rise * (2.6 * t - 1.6 * t * t) - droop * t ** 3
            c = (base[0] + dx * length * t, y, base[2] + dz * length * t)
            rows.append(((c[0] - px * w, c[1] + w * fold, c[2] - pz * w), c, (c[0] + px * w, c[1] + w * fold, c[2] + pz * w)))
        faces = []
        for a, b in zip(rows, rows[1:]):
            for s in (0, 1):
                quad = [a[s], a[s + 1], b[s + 1], b[s]]
                faces.append((quad, s))
        part = bmesh.new()
        layer = part.faces.layers.int.new("tone")
        for quad, s in faces:
            clean = []
            for p in quad:
                if not clean or (Vector(p) - Vector(clean[-1])).length > 1e-4:
                    clean.append(p)
            if len(clean) > 2 and (Vector(clean[0]) - Vector(clean[-1])).length < 1e-4:
                clean.pop()
            if len(clean) < 3:
                continue
            for flip in (False, True):
                order = clean[::-1] if flip else clean
                f = part.faces.new([part.verts.new(to_blender(p)) for p in order])
                f[layer] = INDEX[color[s] if isinstance(color, (tuple, list)) else color]
        me = bpy.data.meshes.new("tmp")
        part.to_mesh(me)
        part.free()
        self.bm.from_mesh(me)
        bpy.data.meshes.remove(me)
        return self

    # --- finish ----------------------------------------------------------
    def finish(self, material, manifest):
        bm = self.bm
        bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method="BEAUTY", ngon_method="BEAUTY")
        uv = bm.loops.layers.uv.new("UVMap")
        step = 1 / GRID
        for f in bm.faces:
            i = f[self.layer]
            u, v = (i % GRID + .5) * step, (i // GRID + .5) * step
            for loop, (a, b) in zip(f.loops, ((-.06, -.06), (.06, -.06), (0, .06))):
                loop[uv].uv = (u + a * step, v + b * step)
            f.smooth = False
        me = bpy.data.meshes.new(self.name)
        bm.to_mesh(me)
        bm.free()
        lo = Vector([min(v.co[i] for v in me.vertices) for i in range(3)])
        hi = Vector([max(v.co[i] for v in me.vertices) for i in range(3)])
        c = (lo + hi) / 2
        me.transform(Matrix.Translation(-c))
        me.materials.append(material)
        obj = bpy.data.objects.new(self.name, me)
        bpy.context.collection.objects.link(obj)
        s, m = hi - lo, to_roblox(c)
        manifest[self.name] = {"size": [round(s.x, 3), round(s.z, 3), round(s.y, 3)], "center": [round(m.x, 3), round(m.y, 3), round(m.z, 3)], "tris": len(me.polygons)}
        return obj
