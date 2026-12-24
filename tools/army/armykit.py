# Toolkit for the army: takes shapes out of the licensed kits, repaints them per facet in the colours of ArtTokens,
# drops what nobody sees, and mixes them with shapes of our own. Rig, poses and clips come from kaijukit.
#
# Axes as in kaijukit: x = side (L is -x), y = up, z = nose, one unit = one stud, feet on y = 0.
# A shape is first painted in a CLASS (armor, metal, frame ...). finish() turns that into a ROLE with a light, a middle
# and a dark tone by the way the facet points, so flat colours still show the form.
#
# The kits are licensed and this repository is public: nothing made from them may leave assets/upload (see .gitignore).
import colorsys, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [p for p in (os.path.join(HERE, "..", "kaiju-base"), os.path.join(HERE, "..", "kaiju-species")) if p not in sys.path]
from kaijukit import *
import kaijukit
from mathutils.bvhtree import BVHTree

KITS = os.environ.get("KITS", "")
OUT = os.path.join(ROOT, "assets", "upload", "army")

# --- colours -------------------------------------------------------------------
SHADED = ("armor", "trim", "metal", "frame", "cloth", "strap", "face", "glass")
LIT = {"glow": "Energy", "core": "Spark"}
FLAT = {"stripe": "Stripe", "lab": "Lab"}
kaijukit.ROLES += [r for c in SHADED for r in (c, c + "+", c + "-")] + list(LIT) + list(FLAT) + list(FLAT.values())


def palette(T, side):
    """side: Village, City or Metropolis. One army, three depots; amber light is the same everywhere.
    Cyan belongs to Voltide and red to danger, so neither is used."""
    armor = {"Village": mix(T["Canopy"], T["Clay"], .47), "City": mix(mix(T["Basalt"], T["Clay"], .2), T["Steel"], .3), "Metropolis": mix(T["Ceramic"], T["Shelf"], .3)}[side]
    trim = {"Village": mix(T["Canopy"], T["Ink"], .45), "City": mix(T["Hull"], T["Clay"], .1), "Metropolis": mix(T["Basalt"], T["Clay"], .12)}[side]
    base = {"armor": armor, "trim": trim, "metal": mix(T["Steel"], T["Clay"], .14), "frame": mix(T["Ink"], T["Clay"], .1),
            "cloth": mix(armor, T["Clay"], .12) if side != "Metropolis" else mix(T["Basalt"], T["Clay"], .2), "strap": mix(T["Clay"], T["Ink"], .5), "face": mix(T["Clay"], T["Sand"], .3), "glass": mix(T["Hull"], T["Ocean"], .3)}
    out = {}
    for c, rgb in base.items():
        up = .3 if c in ("frame", "strap") else .26
        out[c], out[c + "+"], out[c + "-"] = rgb, mix(rgb, T["Ceramic"], up if c != "frame" else .16), mix(rgb, T["Ink"], .42)
    out.update(Energy=T["Build"], Spark=T["LavaCore"], Stripe=T["Build"], Lab=T["Lab"])
    return out


def tone(cls, n):
    if cls in LIT: return LIT[cls]
    if cls in FLAT: return FLAT[cls]
    return cls + ("+" if n.y > .5 else "-" if n.y < -.35 else "")


# --- reading the kits ------------------------------------------------------------
def hsv(c):
    h, s, v = colorsys.rgb_to_hsv(*c)
    return h * 360, s, v


def of_mech(c):
    h, s, v = hsv(c)
    if s > .4 and 140 < h < 200: return "glow"
    if s > .4 and (h < 14 or h > 340): return "stripe"
    if s > .35 and h < 60: return "armor" if v > .5 else "trim"
    return "frame" if v < .3 else "metal"


def of_army(c):
    h, s, v = hsv(c)
    if s > .55 and v > .55 and h < 60: return "glow"
    if 60 <= h < 170 and s > .12: return "armor"
    if s > .25 and h < 60: return "trim"
    return "frame" if v < .3 else "metal"


def of_space(c):
    h, s, v = hsv(c)
    if s > .5 and v > .55 and 150 < h < 195: return "glow"
    if s > .4 and h < 60: return "stripe"
    if s > .3 and 190 <= h < 240: return "armor" if v > .3 else "trim"
    return "frame" if v < .22 else "trim" if v < .36 else "metal"


def of_man(c):
    h, s, v = hsv(c)
    if h < 40 and s > .2 and v > .62: return "face"
    if h < 40 and s > .2: return "strap"
    if v < .2: return "frame"
    return "cloth"


_files, _images = {}, {}


def find(kit, name):
    """kit: a piece of the folder name, such as Mech or BattleRoyale."""
    if not os.path.isdir(KITS): raise SystemExit("Error: set KITS to the folder that holds the POLYGON kits")
    for d in sorted(os.listdir(KITS)):
        if d.startswith("POLYGON_" + kit):
            for b, _, fs in sorted(os.walk(os.path.join(KITS, d))):
                for f in fs:
                    if f.lower() == name.lower() and not f.startswith("._"): return os.path.join(b, f)
    raise SystemExit("Error: %s is not in the %s kit" % (name, kit))


def image(path):
    if path not in _images:
        im = bpy.data.images.load(path)
        w, h = im.size
        px = np.empty(w * h * 4, dtype=np.float32)
        im.pixels.foreach_get(px)
        _images[path] = px.reshape(h, w, 4)[..., :3]
        bpy.data.images.remove(im)
    return _images[path]


def source(kit, name, texture):
    """Object name -> (points in our axes, faces, colour per face, bone weights) of one kit file; read once."""
    key = kit + "/" + name
    if key in _files: return _files[key]
    before = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=find(kit, name + ".fbx"))
    new = [o for o in bpy.data.objects if o not in before]
    bpy.context.view_layer.update()
    px, out = image(find(kit, texture)), {"bones": {}}
    H, W = px.shape[:2]
    for o in new:
        if o.type == "ARMATURE":
            for b in o.data.bones: out["bones"][b.name] = BACK @ (o.matrix_world @ b.head_local)
        if o.type != "MESH": continue
        me = o.data
        pts = [BACK @ (o.matrix_world @ v.co) for v in me.vertices]
        flip = o.matrix_world.determinant() < 0
        uv = me.uv_layers[0].data if me.uv_layers else None
        faces, cols = [], []
        for p in me.polygons:
            vs = list(p.vertices)
            faces.append(vs[::-1] if flip else vs)
            if uv is None: cols.append((.5, .5, .5)); continue
            corners = np.array([uv[i].uv[:] for i in p.loop_indices])
            c = corners.mean(0)
            spots = np.vstack([c, corners * .4 + c * .6])       # five spots, so one bolt or number does not decide
            s = px[(np.clip(spots[:, 1] % 1 * H, 0, H - 1)).astype(int), (np.clip(spots[:, 0] % 1 * W, 0, W - 1)).astype(int)]
            cols.append(tuple(np.median(s, 0)))
        bone = [max(v.groups, key=lambda g: g.weight).group if v.groups else -1 for v in me.vertices]
        names = [g.name for g in o.vertex_groups]
        out[o.name] = (pts, faces, cols, [names[b] if b >= 0 else None for b in bone])
    for o in new: bpy.data.objects.remove(o)
    _files[key] = out
    return out


def islands(bm):
    seen, out = set(), []
    for f in bm.faces:
        if f in seen: continue
        stack, part = [f], []
        seen.add(f)
        while stack:
            g = stack.pop()
            part.append(g)
            for e in g.edges:
                for h in e.link_faces:
                    if h not in seen: seen.add(h); stack.append(h)
        out.append(part)
    return out


RAYS = [V((math.cos(i * 2.39996) * math.sqrt(1 - y * y), y, math.sin(i * 2.39996) * math.sqrt(1 - y * y))) for i in range(60) for y in [1 - 2 * (i + .5) / 60]]


def outside(bm, block=()):
    """Drops the facets that no ray from outside reaches: seats, engine, the back of a plate."""
    bm.normal_update()
    tree = BVHTree.FromBMesh(bm)
    hidden = []
    for f in bm.faces:
        c = f.calc_center_median()
        spots = [c] + [c.lerp(v.co, .8) for v in f.verts]
        if not any(tree.ray_cast(p + f.normal * 1e-3, r)[0] is None for r in RAYS if r.dot(f.normal) > .08 for p in spots): hidden.append(f)
    bmesh.ops.delete(bm, geom=hidden, context="FACES")


def slim(bm, budget, flat=9):
    """Flat areas of one colour become one facet; only then edges collapse until the budget is met."""
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(flat), verts=bm.verts[:], edges=bm.edges[:], delimit={"MATERIAL"})
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    if budget and len(bm.faces) > budget:
        me = bpy.data.meshes.new("tmp")
        bm.to_mesh(me)
        for _ in range(16): me.materials.append(None)
        o = bpy.data.objects.new("tmp", me)
        bpy.context.scene.collection.objects.link(o)
        mod = o.modifiers.new("d", "DECIMATE")
        mod.ratio, mod.use_collapse_triangulate = budget / len(bm.faces), True
        bm.clear()
        bm.from_object(o, bpy.context.evaluated_depsgraph_get())
        bpy.data.objects.remove(o)
        bpy.data.meshes.remove(me)


class Hold(Pose):
    """A pose in which hands follow what they hold: unit.holds has leg name -> (joint, point on that joint)."""
    def solve(self):
        D = super().solve()
        for name, (joint, grip) in self.body.holds.items():
            leg = self.body.legs[name]
            old = self.feet.get(name)
            self.feet[name] = (D[joint] @ V(grip) - leg["tip"], 0, 0)
            self.reach(name, D[self.body.joints[leg["chain"][0]]["parent"]], D)
            self.feet.pop(name)
            if old: self.feet[name] = old
        return D


class Move(Clip):
    """Remembers its poses: a check, a picture and an export ask for the same moments again and again."""
    def at(self, body, seconds):
        key = (id(body), round(seconds, 5))
        if not hasattr(self, "seen"): self.seen = {}
        if key not in self.seen:
            p = Hold(body)
            self.pose(p, seconds / self.length if self.loop else seconds)
            done = p.solve()
            p.solve = lambda: done
            self.seen[key] = p
        return self.seen[key]


# --- one unit --------------------------------------------------------------------
CLASSES = list(SHADED) + list(LIT) + list(FLAT)


class Unit(Body):
    def __init__(self, id, T, side, seed=1):
        super().__init__(id, palette(T, side), seed)
        self.side, self.marks, self.holds, self.clips = side, {}, {}, []

    def kit(self, joint, src, names, paint, M=None, budget=None, small=.05, cull=True, keep=None, swap=None, cut=None, flat=9, bones=None):
        """Puts kit objects on a joint. M: our axes to our axes. small: loose bits under this size (in kit metres) are
        left out. keep(point): only that part. swap: class -> class. cut: planes (point, normal), drops what lies beyond.
        bones: only the facets that hang mostly on these bones."""
        M = M or Matrix.Identity(4)
        bm = bmesh.new()
        for n in [names] if isinstance(names, str) else names:
            if n not in src: raise SystemExit("Error: no part %s, there is %s" % (n, " ".join(k for k in src if n.split("_")[-1] in k)[:400]))
            pts, faces, cols, bone = src[n]
            vs = [bm.verts.new(p) for p in pts]
            for f, c in zip(faces, cols):
                if bones and 2 * sum(bone[i] in bones for i in f) < len(f): continue
                if keep and not keep(sum((pts[i] for i in f), V()) / len(f)): continue
                try: g = bm.faces.new([vs[i] for i in f])
                except ValueError: continue
                cls = paint(c)
                g.material_index = CLASSES.index((swap or {}).get(cls, cls))
        bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
        bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-3)
        for at, way in cut or (): bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=at, plane_no=way, clear_outer=True)
        for part in islands(bm):
            ps = [v.co for f in part for v in f.verts]
            if (V([max(p[i] for p in ps) for i in range(3)]) - V([min(p[i] for p in ps) for i in range(3)])).length < small:
                bmesh.ops.delete(bm, geom=part, context="FACES")
        if cull: outside(bm)
        slim(bm, budget, flat)
        flip = M.determinant() < 0
        for f in bm.faces:
            if f.calc_area() < 1e-7: continue
            t = [self.xf @ (M @ v.co) for v in f.verts]
            self.tris.setdefault((joint, CLASSES[f.material_index], False), []).append(t[::-1] if flip else t)
        bm.free()
        self.points = None
        return self

    def mirror(self, a, b):
        """The part on joint a, once more on joint b on the other side."""
        flip = Matrix.Scale(-1, 4, (1, 0, 0))
        for (j, r, e), tris in list(self.tris.items()):
            if j == a: self.tris.setdefault((b, r, e), []).extend([flip @ p for p in t][::-1] for t in tris)

    def settle(self, make):
        """Takes a pose as the new rest pose: make(pose)."""
        p = Hold(self)
        make(p)
        D = p.solve()
        for (j, _, _), tris in self.tris.items():
            for t in tris: t[:] = [D[j] @ q for q in t]
        for j, i in self.joints.items(): i["at"] = D[j] @ i["at"]
        for k, (j, q) in self.marks.items(): self.marks[k] = (j, D[j] @ q)
        for leg in self.legs.values(): leg["tip"] = D[leg["chain"][-1]] @ leg["tip"]
        self.holds = {k: (j, D[j] @ q) for k, (j, q) in self.holds.items()}
        self.points = None
        return self

    def mark(self, name, joint, at):
        """A place the game needs: a muzzle, an exhaust."""
        self.marks[name] = (joint, self.xf @ V(at))

    def resize(self, k, floor=True):
        """One scale on every axis, feet on the ground."""
        lo = self.bounds()[0].y if floor else 0
        f = lambda p: V((p.x * k, (p.y - lo) * k, p.z * k))
        for tris in self.tris.values():
            for t in tris: t[:] = [f(q) for q in t]
        for j, i in self.joints.items():
            if j != "Base": i["at"] = f(i["at"])
        for leg in self.legs.values(): leg["tip"] = f(leg["tip"])
        self.marks = {n: (j, f(q)) for n, (j, q) in self.marks.items()}
        self.holds = {n: (j, f(q)) for n, (j, q) in self.holds.items()}
        self.size, self.points = self.size * k, None         # clips are written in kit metres, so also for a mech
        return self

    def finish(self):
        old, self.tris = self.tris, OrderedDict()
        for (j, cls, _), tris in old.items():
            for t in tris:
                n = (t[1] - t[0]).cross(t[2] - t[0])
                if n.length < 1e-9: continue
                self.tris.setdefault((j, tone(cls, n.normalized()), False), []).append(t)
        self.roots, self.points = {}, None
        return self

    def meshparts(self):
        """What Roblox will draw: per joint one painted mesh, one more for its lights, and the core."""
        return len({(j, r in ("Energy", "Spark", "Lab")) for (j, r, _) in self.tris})


def span(src, names):
    """Middle and size of kit objects, to place something whose origin is anywhere."""
    pts = [p for n in ([names] if isinstance(names, str) else names) for p in src[n][0]]
    lo, hi = (V([f(p[i] for p in pts) for i in range(3)]) for f in (min, max))
    return (lo + hi) / 2, hi - lo


def near(at, k=1, turn=(0, 0, 0), to=None):
    """Scale and turn around a kit point, then bring it to another place."""
    s = k if isinstance(k, (tuple, list)) else (k, k, k)
    return shift(to if to is not None else at) @ rot(*turn) @ Matrix.Diagonal((*s, 1)) @ shift(-V(at))


# --- between build.py and shots.py ---------------------------------------------------
def store(u):
    """A finished unit without Blender's own types."""
    import pickle
    p = lambda v: tuple(v)
    os.makedirs(os.path.join(OUT, "cache"), exist_ok=True)
    data = {"id": u.id, "side": u.side, "colors": u.colors, "joints": [(j, i["parent"], p(i["at"])) for j, i in u.joints.items()],
            "tris": [(k, [[p(q) for q in t] for t in tris]) for k, tris in u.tris.items()],
            "legs": [(n, {**l, "tip": p(l["tip"])}) for n, l in u.legs.items()],
            "marks": [(n, j, p(q)) for n, (j, q) in u.marks.items()], "holds": [(n, j, p(q)) for n, (j, q) in u.holds.items()], "size": u.size}
    for l in data["legs"]: l[1].pop("points", None)
    with open(os.path.join(OUT, "cache", u.id + ".pickle"), "wb") as f: pickle.dump(data, f)


def fetch(id):
    import pickle
    path = os.path.join(OUT, "cache", id + ".pickle")
    if not os.path.exists(path): raise SystemExit("Error: %s is not built yet, run tools/army/build.py first" % id)
    with open(path, "rb") as f: d = pickle.load(f)
    u = Unit(id, tokens(os.path.join(ROOT, "src", "shared", "ArtTokens.luau")), d["side"])
    u.colors, u.size = d["colors"], d["size"]
    u.joints = OrderedDict((j, {"parent": a, "at": V(at)}) for j, a, at in d["joints"])
    u.tris = OrderedDict((k, [[V(q) for q in t] for t in tris]) for k, tris in d["tris"])
    u.legs = OrderedDict((n, {**l, "tip": V(l["tip"])}) for n, l in d["legs"])
    u.marks = {n: (j, V(q)) for n, j, q in d["marks"]}
    u.holds = {n: (j, V(q)) for n, j, q in d["holds"]}
    return u
