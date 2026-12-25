# Toolkit for the Kaiju base models: faceted shapes, a rig of straight joints, poses with foot-locking legs, and
# the way from there to Blender and to Roblox.
#
# Everything is written in Roblox axes, one unit = one stud: x = side (L is -x, as in the Voltide rig), y = up,
# z = nose. The feet stand on y = 0 and the pivot is the Base joint in (0, 0, 0). Every joint keeps world-straight
# axes in the rest pose, so a pose is exactly what Motor6D.Transform wants.
import bpy, bmesh, json, math, random, re
import numpy as np
from collections import OrderedDict
from mathutils import Euler, Matrix, Quaternion, Vector

V = Vector
AXES = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # Roblox -> Blender
BACK = AXES.inverted()
ROLES = ["Deep", "Skin", "Limb", "Back", "Plate", "Light", "Pale", "Energy", "Bone", "Accent", "Spark", "Mouth"]
SIDES = ((-1, "L"), (1, "R"))
RATE = 30


def tokens(path):
    """The colours of ArtTokens.luau, the one place where the game keeps its palette."""
    out = {}
    for name, r, g, b in re.findall(r"(\w+) = Color3\.fromRGB\((\d+), (\d+), (\d+)\)", open(path, encoding="utf-8").read()):
        out[name] = (int(r), int(g), int(b))
    return out


def mix(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def hexed(c):
    return "%02X%02X%02X" % tuple(c)


def lerp(a, b, t):
    return a + (b - a) * t


def smooth(x):
    x = max(0, min(1, x))
    return x * x * (3 - 2 * x)


def rot(x=0, y=0, z=0):
    """Degrees, applied as CFrame.Angles does."""
    return Matrix.Rotation(math.radians(x), 4, "X") @ Matrix.Rotation(math.radians(y), 4, "Y") @ Matrix.Rotation(math.radians(z), 4, "Z")


def shift(p):
    return Matrix.Translation(V(p))


class Body:
    def __init__(self, id, colors, seed=1):
        self.id, self.colors = id, colors
        self.size = 1           # moves in a clip are written for size 1
        self.joints = OrderedDict()
        self.tris = OrderedDict()
        self.roots = OrderedDict()      # where the piece of a triangle is attached: it grows from there
        self.rng = random.Random(seed)
        self.extra = False      # True while adding horns, plates and spikes: parts a growth stage may swap
        self.stem = None        # one root for several pieces that belong together, such as an antler with its leaves
        self.xf = Matrix.Identity(4)
        self.points = None
        self.legs = OrderedDict()
        self.joint("Base", None, (0, 0, 0))

    # --- rig ---------------------------------------------------------------
    def joint(self, name, parent, at):
        assert name not in self.joints, name
        assert parent is None or parent in self.joints, parent
        self.joints[name] = {"parent": parent, "at": self.xf @ V(at)}
        return name

    def leg(self, name, chain, tip, phase, foot=True):
        """chain: hip, knee and (with foot) ankle joints. tip: where the lower segment ends."""
        self.legs[name] = {"chain": chain, "tip": V(tip), "phase": phase, "foot": foot}

    # --- shapes ------------------------------------------------------------
    def piece(self, joint, role, verts, faces, fix=True, root=None):
        assert joint in self.joints, joint
        self.points = None
        root = self.stem if self.stem is not None else root
        root = self.xf @ (V(root) if root is not None else sum((V(p) for p in verts), V()) / len(verts))
        bm = bmesh.new()
        vs = [bm.verts.new(self.xf @ V(p)) for p in verts]
        for f in faces:
            if len(set(f)) > 2:
                bm.faces.new([vs[i] for i in dict.fromkeys(f)])
        bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-4)
        if fix:
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        bmesh.ops.triangulate(bm, faces=bm.faces[:])
        for f in bm.faces:
            if f.calc_area() < 1e-5:
                continue
            f.normal_update()
            name = role(f.normal.copy(), f.calc_center_median()) if callable(role) else role
            assert name in ROLES, name
            self.tris.setdefault((joint, name, self.extra), []).append([v.co.copy() for v in f.verts])
            self.roots.setdefault((joint, name, self.extra), []).append(root)
        bm.free()

    def hull(self, joint, role, points, mirror=True):
        """The convex shape around a handful of points: the workhorse for big faceted volumes."""
        pts = [V(p) for p in points]
        if mirror:
            pts += [V((-p.x, p.y, p.z)) for p in pts if abs(p.x) > 1e-4]
        bm = bmesh.new()
        for p in pts:
            bm.verts.new(p)
        res = bmesh.ops.convex_hull(bm, input=bm.verts[:])
        for v in {v for v in res["geom_interior"] + res["geom_unused"] if isinstance(v, bmesh.types.BMVert)}:
            bm.verts.remove(v)
        # Triangles that lie in one plane become one facet, so that the split between roles is clean.
        bm.verts.index_update()
        verts = [v.co.copy() for v in bm.verts]
        faces = [[v.index for v in f.verts] for f in bm.faces]
        bm.free()
        self.piece(joint, role, verts, faces)

    def tube(self, joint, role, sections, n=6, turn=None, ref=None, rough=0):
        """Skin around a path. A section is (point, r), (point, rx, ry) or (point, rx, ry up, ry down); r 0 is a tip."""
        pts = [V(s[0]) for s in sections]
        way = (pts[-1] - pts[0]).normalized()
        ref = V(ref) if ref else (V((0, 0, 1)) if abs(way.y) > .75 else V((0, 1, 0)))
        turn = math.pi / n if turn is None else math.radians(turn)
        grow = 1 / math.cos(math.pi / n)
        verts, rings, faces = [], [], []
        for i, s in enumerate(sections):
            a, b = pts[max(0, i - 1)], pts[min(len(pts) - 1, i + 1)]
            t = (b - a).normalized()
            side = ref.cross(t)
            side = side.normalized() if side.length > 1e-3 else V((1, 0, 0))
            up = t.cross(side)
            rx = s[1]
            top = s[2] if len(s) > 2 else rx
            low = s[3] if len(s) > 3 else top
            if rx == 0:
                rings.append([len(verts)] * n)
                verts.append(pts[i])
                continue
            ring = []
            for k in range(n):
                w = turn + 2 * math.pi * k / n
                c, q = math.cos(w) * grow, math.sin(w) * grow
                p = pts[i] + side * c * rx + up * q * (top if q > 0 else low)
                if rough:
                    p += V([self.rng.uniform(-rough, rough) for _ in range(3)])
                ring.append(len(verts))
                verts.append(p)
            rings.append(ring)
        for a, b in zip(rings, rings[1:]):
            for k in range(n):
                j = (k + 1) % n
                faces.append([a[k], a[j], b[j], b[k]])
        for ring, tip in ((rings[0], sections[0][1] == 0), (rings[-1], sections[-1][1] == 0)):
            if not tip:
                faces.append(ring)
        self.piece(joint, role, verts, faces, root=pts[0] if sections[-1][1] == 0 else None)

    def spike(self, joint, role, base, tip, r, n=4, flat=1, bulge=0, ref=None):
        base, tip = V(base), V(tip)
        rows = [(base, r, r * flat)]
        if bulge:
            rows.append((base.lerp(tip, .3), r * (1 + bulge), r * flat * (1 + bulge)))
        self.tube(joint, role, rows + [(tip, 0)], n=n, turn=0, ref=ref)

    def horn(self, joint, role, points, r, n=5):
        """A curved spike through the points."""
        last = len(points) - 1
        self.tube(joint, role, [(p, r * (1 - i / last) ** .8 if i < last else 0) for i, p in enumerate(points)], n=n)

    def blade(self, joint, role, points, thick, inner=.45, root=None):
        """A flat shape with a sharp rim: fins, wings, dorsal plates and scythes."""
        pts = [V(p) for p in points]
        mid = sum(pts, V()) / len(pts)
        normal = V()
        for a, b in zip(pts, pts[1:] + pts[:1]):
            normal += (a - mid).cross(b - mid)
        normal.normalize()
        n = len(pts)
        core = [p.lerp(mid, inner) for p in pts]
        verts = pts + [p + normal * thick for p in core] + [p - normal * thick for p in core]
        faces = [[n + i for i in range(n)], [2 * n + i for i in range(n)]]
        for i in range(n):
            j = (i + 1) % n
            faces += [[i, j, n + j, n + i], [i, j, 2 * n + j, 2 * n + i]]
        self.piece(joint, role, verts, faces, root=root)

    def leaf(self, joint, role, base, up, along, h, w, thick, tip=None, lean=0):
        """Dorsal plate: a leaf that stands on base. tip: role of its upper third."""
        base, up, along = V(base), V(up).normalized(), V(along).normalized()

        def at(a, u):
            return base + along * (a * w - lean * u * h) + up * u * h
        self.blade(joint, role, [at(-.34, -.12), at(-.5, .4), at(0, 1), at(.5, .4), at(.34, -.12)], thick, root=base)
        if tip:
            self.blade(joint, tip, [at(-.27, .69), at(0, 1.05), at(.27, .69), at(0, .5)], thick * .82, .3, root=base)

    def box(self, joint, role, center, size, turn=(0, 0, 0), taper=(1, 1), chamfer=.18, slide=(0, 0)):
        """Chamfered block. taper and slide change its top."""
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1)
        for v in bm.verts:
            x, y, z = v.co.x, v.co.y, v.co.z
            if y > 0:
                x, z = x * taper[0] + slide[0] / size[0], z * taper[1] + slide[1] / size[2]
            v.co = V((x * size[0], y * size[1], z * size[2]))
        if chamfer:
            bmesh.ops.bevel(bm, geom=bm.edges[:], offset=min(chamfer, min(size) * .3), segments=1, affect="EDGES")
        m = shift(center) @ rot(*turn)
        bm.verts.index_update()
        verts, faces = [m @ v.co for v in bm.verts], [[v.index for v in f.verts] for f in bm.faces]
        bm.free()
        self.piece(joint, role, verts, faces)

    def gem(self, joint, role, center, size, turn=(0, 0, 0)):
        """Eight-sided gem, for eyes and glowing slits. size: half sizes."""
        m = shift(center) @ rot(*turn)
        verts = [m @ V((x * size[0], y * size[1], z * size[2])) for x, y, z in
                 ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1))]
        self.piece(joint, role, verts, [[a, b, c] for a in (0, 1) for b in (2, 3) for c in (4, 5)])

    def teeth(self, joint, points, way, r, role="Bone", big=()):
        """One tooth on every point. big: which ones are fangs."""
        for i, p in enumerate(points):
            k = 1.7 if i in big else 1
            p = V(p)
            self.spike(joint, role, p - V(way) * .25, p + V(way) * k, r * (1.25 if i in big else 1), n=4)

    # --- growth stages --------------------------------------------------------
    def grow(self, size=1, extra=1, **parts):
        """Another stage of the same body. size: all of it. extra: horns, plates and spikes, each from its own root.
        parts: a factor per joint without L or R, for example Head=1.4, Shin=.8. A joint takes the ones behind it
        along. The feet end up on the ground again and the clips can be made for the new body right away."""
        def factor(j):
            stem = j[:-1] if j[-1] in "LR" and j[:-1] + "L" in self.joints and j[:-1] + "R" in self.joints else j
            return parts.get(j, parts.get(stem, 1))
        for name in parts:
            assert name in self.joints or name + "L" in self.joints, name
        old = {j: i["at"].copy() for j, i in self.joints.items()}
        for j, i in self.joints.items():
            if i["parent"]:
                i["at"] = self.joints[i["parent"]]["at"] + (old[j] - old[i["parent"]]) * factor(i["parent"])
        for key, tris in self.tris.items():
            j, _, spare = key
            k, at, was = factor(j), self.joints[j]["at"], old[j]
            for t, root in zip(tris, self.roots[key]):
                for n, p in enumerate(t):
                    q = root + (p - root) * extra if spare else p
                    t[n] = at + (q - was) * k
            self.roots[key] = [at + (r - was) * k for r in self.roots[key]]
        for leg in self.legs.values():
            last = leg["chain"][-1]
            leg["tip"] = self.joints[last]["at"] + (leg["tip"] - old[last]) * factor(last)
            leg.pop("points", None)
        # Lower or lift the trunk until the legs reach the ground, then set every foot flat on it.
        def soles():
            return {n: min(p.y for (j, _, _), tris in self.tris.items() if j == leg["chain"][-1] for t in tris for p in t) for n, leg in self.legs.items()}
        gap = soles()
        shift_y = -sum(gap.values()) / len(gap)
        self.size = 1
        pose = Pose(self).move("Hips", 0, shift_y, 0)
        for n in self.legs:
            pose.foot(n, (0, -gap[n], 0))
        D = pose.solve()
        for key, tris in self.tris.items():
            for t in tris:
                for n, p in enumerate(t):
                    t[n] = (D[key[0]] @ p) * size
            self.roots[key] = [(D[key[0]] @ r) * size for r in self.roots[key]]
        for leg in self.legs.values():
            leg["tip"] = (D[leg["chain"][-1]] @ leg["tip"]) * size
        for j, i in self.joints.items():
            i["at"] = (D[j] @ i["at"]) * size
        self.size, self.points = size, None
        return self

    # --- measuring -----------------------------------------------------------
    def cloud(self):
        """Joint -> its corner points as one array. Fixed as soon as the shape is finished."""
        if self.points is None:
            all = {}
            for (j, _, _), tris in self.tris.items():
                all.setdefault(j, []).extend(tuple(p) for t in tris for p in t)
            self.points = {j: np.unique(np.array(p), axis=0) for j, p in all.items()}
        return self.points

    def bounds(self, pose=None):
        lows, highs, reach = {}, [], 0
        for j, p in self.cloud().items():
            if pose:
                m = np.array(pose[j])
                p = p @ m[:3, :3].T + m[:3, 3]
            lows[j] = p.min(0)
            highs.append(p.max(0))
            reach = max(reach, float(np.hypot(p[:, 0], p[:, 2]).max()))
        self.lowest = min(lows, key=lambda j: lows[j][1])       # the joint that comes closest to the ground
        return V(np.min(list(lows.values()), 0)), V(np.max(highs, 0)), reach

    def dip(self, leg, pitch):
        """How far a foot tilted around its ankle would sink into the ground."""
        joint = leg["chain"][-1]
        if "points" not in leg:
            leg["points"] = {(round(p.y - leg["tip"].y, 3), round(p.z - leg["tip"].z, 3)) for (j, _, _), tris in self.tris.items() if j == joint for t in tris for p in t}
        s, c = math.sin(math.radians(pitch)), math.cos(math.radians(pitch))
        return max(0, -(leg["tip"].y + min(y * c - z * s for y, z in leg["points"])))

    def count(self):
        return len(self.tris), sum(len(t) for t in self.tris.values())


# --- Poses -------------------------------------------------------------------
class Pose:
    """One moment of a clip: local turns and moves per joint, plus a target for every leg."""
    def __init__(self, body):
        self.body, self.local, self.feet = body, {}, {}

    def turn(self, joint, x=0, y=0, z=0):
        self.local[joint] = self.local.get(joint, Matrix.Identity(4)) @ rot(x, y, z)
        return self

    def both(self, name, x=0, y=0, z=0):
        """The same turn for left and right, mirrored."""
        self.turn(name + "L", x, -y, -z)
        return self.turn(name + "R", x, y, z)

    def move(self, joint, x=0, y=0, z=0):
        self.local[joint] = shift(V((x, y, z)) * self.body.size) @ self.local.get(joint, Matrix.Identity(4))
        return self

    def set(self, joint, m):
        self.local[joint] = m
        return self

    def foot(self, leg, move=(0, 0, 0), pitch=0, yaw=0):
        self.feet[leg] = (V(move) * self.body.size, pitch, yaw)
        return self

    def solve(self):
        """Joint -> matrix that carries a point of the rest pose to its place in this pose."""
        body, D = self.body, {}
        chains = {}
        for name, leg in body.legs.items():
            for j in leg["chain"]:
                chains[j] = name
        for j, info in body.joints.items():
            if j in D:
                continue
            up = D[info["parent"]] if info["parent"] else Matrix.Identity(4)
            if j in chains:
                self.reach(chains[j], up, D)
            else:
                D[j] = up @ shift(info["at"]) @ self.local.get(j, Matrix.Identity(4)) @ shift(-info["at"])
        return D

    def reach(self, name, up, D):
        """Two-bone leg: hip and knee follow from where the foot is."""
        body, leg = self.body, self.body.legs[name]
        chain = leg["chain"]
        h0, k0, a0 = body.joints[chain[0]]["at"], body.joints[chain[1]]["at"], leg["tip"]
        move, pitch, yaw = self.feet.get(name, (V(), 0, 0))
        h, a = up @ h0, a0 + move
        l1, l2 = (k0 - h0).length, (a0 - k0).length
        e0 = (a0 - h0).normalized()
        p0 = (k0 - h0) - e0 * (k0 - h0).dot(e0)
        p0.normalize()
        e = (a - h)
        d = max(abs(l1 - l2) * 1.02 + 1e-3, min(e.length, (l1 + l2) * .9995))
        e.normalize()
        p = up.to_3x3() @ p0
        p = p - e * p.dot(e)
        p.normalize()
        x = (l1 * l1 - l2 * l2 + d * d) / (2 * d)
        k = h + e * x + p * math.sqrt(max(0, l1 * l1 - x * x))
        a = h + e * d

        # Both parts turn around the axis of the leg's own plane. That axis stays the same when the knee passes the foot,
        # so the shin never flips over.
        n0, n = e0.cross(p0), e.cross(p)

        def frame(way, n):
            way = way.normalized()
            return Matrix((way, n, way.cross(n))).transposed()
        r1 = frame(k - h, n) @ frame(k0 - h0, n0).inverted()
        r2 = frame(a - k, n) @ frame(a0 - k0, n0).inverted()
        D[chain[0]] = shift(h) @ r1.to_4x4() @ shift(-h0)
        D[chain[1]] = shift(k) @ r2.to_4x4() @ shift(-k0)
        if leg["foot"]:
            D[chain[2]] = shift(a) @ rot(pitch, yaw, 0) @ shift(-a0)

    def locals(self, D=None):
        """Joint -> what Motor6D.Transform must be."""
        D = D or self.solve()
        out = OrderedDict()
        for j, info in self.body.joints.items():
            if info["parent"]:
                at = shift(info["at"])
                out[j] = at.inverted() @ D[info["parent"]].inverted() @ D[j] @ at
        return out


def step(phase, stride, duty, lift, curl=30):
    """Foot in a walk cycle. On the ground it goes back in a straight line at an even speed, so it never slides."""
    phase %= 1
    if phase < duty:
        return (0, 0, stride * (.5 - phase / duty)), 0
    q = (phase - duty) / (1 - duty)
    # The foot leaves and lands at the speed of the ground, so there is no kick at either end.
    v = -stride / duty * (1 - duty)
    z = (2 * q ** 3 - 3 * q ** 2 + 1) * -.5 * stride + (q ** 3 - 2 * q ** 2 + q) * v + (-2 * q ** 3 + 3 * q ** 2) * .5 * stride + (q ** 3 - q ** 2) * v
    return (0, lift * math.sin(math.pi * q) ** 1.2, z), curl * math.sin(2 * math.pi * q) * (1 - q * .4)


class Clip:
    def __init__(self, name, length, pose, loop=True, speed=0, hit=None, every=2):
        self.name, self.length, self.pose, self.loop, self.speed, self.hit, self.every = name, length, pose, loop, speed, hit, every
        self.frames = round(length * RATE)
        assert abs(self.frames - length * RATE) < 1e-6 and self.frames % every == 0, (name, length)

    def at(self, body, seconds):
        p = Pose(body)
        self.pose(p, seconds / self.length if self.loop else seconds)
        return p


def curve(t, *keys):
    """Eased value through (time, value) keys."""
    if t <= keys[0][0]:
        return keys[0][1]
    for (a, x), (b, y) in zip(keys, keys[1:]):
        if t <= b:
            return x + (y - x) * smooth((t - a) / (b - a))
    return keys[-1][1]


def snap(t, a, b):
    """0 to 1 that starts slowly and ends at full speed: a blow."""
    x = max(0, min(1, (t - a) / (b - a)))
    return x ** 3


# --- To Blender ----------------------------------------------------------------
def material(name, rgb, glow=0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    lin = [((c / 255 + .055) / 1.055) ** 2.4 if c > 10 else c / 255 / 12.92 for c in rgb]
    q = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    q.inputs["Base Color"].default_value = (*lin, 1)
    q.inputs["Roughness"].default_value = .62
    if glow:
        q.inputs["Emission Color"].default_value = (*lin, 1)
        q.inputs["Emission Strength"].default_value = glow
    m.diffuse_color = (*lin, 1)
    return m


def meshes(body, prefix, collection):
    """One object per joint and role. Returns [(object, joint, role, extra)]."""
    mats, out = {}, []
    for i, ((joint, role, extra), tris) in enumerate(body.tris.items()):
        if role not in mats:
            mats[role] = material(body.id + " " + role, body.colors[role], 1.6 if role in ("Energy", "Spark") else 0)
        name = "%s%02d_%s" % (prefix, i, joint)
        bm = bmesh.new()
        for t in tris:
            bm.faces.new([bm.verts.new(AXES @ p) for p in t])
        bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-4)
        me = bpy.data.meshes.new(name)
        bm.to_mesh(me)
        bm.free()
        me.materials.append(mats[role])
        ob = bpy.data.objects.new(name, me)
        ob["Joint"], ob["Role"], ob["Extra"] = joint, role, extra
        collection.objects.link(ob)
        out.append((ob, joint, role, extra))
    return out


def armature(body, collection):
    data = bpy.data.armatures.new(body.id + "Rig")
    arm = bpy.data.objects.new(body.id + "Rig", data)
    collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    for j, info in body.joints.items():
        b = data.edit_bones.new(j)
        kids = [k["at"] for k in body.joints.values() if k["parent"] == j]
        b.head = AXES @ info["at"]
        tip = None
        for leg in body.legs.values():
            last = leg["chain"][-1]
            if j == last:
                tip = leg["tip"] if not leg["foot"] else leg["tip"] + V((0, -leg["tip"].y * .5, 2))
            elif j in leg["chain"]:
                tip = body.joints[leg["chain"][leg["chain"].index(j) + 1]]["at"]
        if tip is None:
            tip = kids[0] if len(kids) == 1 and (kids[0] - info["at"]).length > .3 else None
        if tip is None:
            pts = [p for key, tris in body.tris.items() if key[0] == j for t in tris for p in t]
            tip = max(pts, key=lambda p: (p - info["at"]).length) if pts and j != "Base" else info["at"] + V((0, 0, 3))
        b.tail = AXES @ tip
        if info["parent"]:
            b.parent = data.edit_bones[info["parent"]]
    bpy.ops.object.mode_set(mode="OBJECT")
    data.display_type = "STICK"
    arm.show_in_front = True
    return arm


def apply_pose(body, arm, D, frame=None, movers=("Hips",)):
    rest = {b.name: b.matrix_local.copy() for b in arm.data.bones}
    for j, info in body.joints.items():
        up = D[info["parent"]] if info["parent"] else Matrix.Identity(4)
        delta = AXES @ up.inverted() @ D[j] @ BACK
        basis = rest[j].inverted() @ delta @ rest[j]
        pb = arm.pose.bones[j]
        pb.rotation_mode = "QUATERNION"
        q = basis.to_quaternion()
        if frame is not None and frame > 0 and q.dot(pb.rotation_quaternion) < 0:
            q.negate()
        pb.rotation_quaternion = q
        pb.location = basis.to_translation()
        if frame is not None:
            pb.keyframe_insert("rotation_quaternion", frame=frame)
            if j in movers:
                pb.keyframe_insert("location", frame=frame)


def bake(body, arm, clip):
    """A clip as a Blender action on its own NLA track, so that every action travels along in the file."""
    arm.animation_data_create()
    action = bpy.data.actions.new(clip.name)
    action.use_fake_user = True
    arm.animation_data.action = action
    poses = {f: clip.at(body, f / RATE).solve() for f in range(0, clip.frames + 1, clip.every)}
    movers = {j for D in poses.values() for j, m in Pose(body).locals(D).items() if m.to_translation().length > .01}    # hips, and cannons that recoil
    for f, D in poses.items():
        apply_pose(body, arm, D, f, movers)
    if clip.hit:
        action.pose_markers.new("Hit").frame = round(clip.hit * RATE)
    slot = arm.animation_data.action_slot
    arm.animation_data.action = None
    track = arm.animation_data.nla_tracks.new()
    track.name = clip.name
    strip = track.strips.new(clip.name, 0, action)
    try:
        strip.action_slot = slot
    except Exception:
        pass
    track.mute = True
    return action


# --- To Roblox -------------------------------------------------------------------
def tracks(body, clip, digits=3):
    """Joint -> flat list, three numbers of rotation vector per sample; Hips also moves. digits: 4 for long limbs that stand still."""
    count = clip.frames // clip.every
    out, moves = {}, {}
    for i in range(count + (0 if clip.loop else 1)):
        for j, m in clip.at(body, i * clip.every / RATE).locals().items():
            q = m.to_quaternion()
            if q.w < 0:
                q.negate()
            axis, angle = q.to_axis_angle()
            out.setdefault(j, []).extend(round(c * angle, digits) + 0 for c in axis)
            moves.setdefault(j, []).extend(round(c, 3) + 0 for c in m.to_translation())
    turn = {j: v for j, v in out.items() if any(abs(c) > .002 for c in v)}
    move = {j: v for j, v in moves.items() if any(abs(c) > .01 for c in v)}
    return {"Length": clip.length, "Loop": clip.loop, "Speed": round(clip.speed * body.size, 2), "Hit": clip.hit, "Rate": RATE / clip.every, "Turn": turn, "Move": move}


def walk_legs(p, u, stride, duty, lift, curl=30):
    for name, leg in p.body.legs.items():
        move, pitch = step(u + leg["phase"], stride, duty, lift, curl)
        if leg["foot"]:
            # A tilted foot is longer than a flat one: lift the ankle so that toes and heel stay above the ground.
            move = (move[0], move[1] + p.body.dip(leg, pitch) / p.body.size, move[2])
        p.foot(name, move, pitch if leg["foot"] else 0)


def paw(b, joint, x, y, z, w, front, role="Skin", claw="Bone", toes=3, back=1.2, high=1.5, long=1.3, r=.42):
    """Foot under an ankle in (x, y, z): a wedge, toes and claws. front: z of the toes, w: width."""
    b.hull(joint, role, [(x - w * .32, y + .5, z - .7), (x + w * .32, y + .5, z - .7), (x - w * .3, y + .4, z + .8), (x + w * .3, y + .4, z + .8),
                         (x - w * .42, 0, z - back), (x + w * .42, 0, z - back), (x - w * .4, high * .6, z - back), (x + w * .4, high * .6, z - back),
                         (x - w * .5, 0, front - 1.1), (x + w * .5, 0, front - 1.1), (x - w * .46, high * .62, front - 1.3), (x + w * .46, high * .62, front - 1.3)], mirror=False)
    for i in range(toes):
        t = (i / (toes - 1) - .5) if toes > 1 else 0
        cx, tw, z2 = x + t * w * .78, w / toes * .46, front - abs(t) * .7
        b.hull(joint, role, [(cx - tw, 0, z2 - 2), (cx + tw, 0, z2 - 2), (cx - tw, high * .8, z2 - 1.8), (cx + tw, high * .8, z2 - 1.8),
                                (cx - tw * .8, 0, z2), (cx + tw * .8, 0, z2), (cx - tw * .7, high * .5, z2 - .15), (cx + tw * .7, high * .5, z2 - .15)], mirror=False)
        b.hull(joint, claw, [(cx - r, 0, z2 - .4), (cx + r, 0, z2 - .4), (cx, high * .62, z2 - .5), (cx, .02, z2 + long)], mirror=False)
