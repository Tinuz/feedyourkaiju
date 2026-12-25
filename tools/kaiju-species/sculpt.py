# Anatomy on top of the kit of the base models: skin over cross-sections, muscles, armour that lies on the body,
# crystals, claws and channels of light. Same axes: x side, y up, z nose, one unit is one stud.
# A role may be a tuple (seen from above, from the side, from below): the facets then carry their own light and dark.
from kaijukit import *
from mathutils.bvhtree import BVHTree


def pick(role, n):
    if isinstance(role, str):
        return role
    return role[0] if n.y > .42 else role[2] if n.y < -.38 else role[1]


class Sculpt(Body):
    def __init__(self, id, colors, seed=1):
        super().__init__(id, colors, seed)
        self.tree = {}
        self.lit = None         # a part that is built on its side: how it will be turned, so that light falls right

    # --- the one way in: a closed shape with a role per face -----------------
    def solid(self, joint, verts, faces, roles):
        assert joint in self.joints, joint
        self.points, self.tree = None, {}
        if not isinstance(roles, list):
            roles = [roles] * len(faces)
        assert len(roles) == len(faces), (len(roles), len(faces))
        table = []
        bm = bmesh.new()
        vs = [bm.verts.new(V(p)) for p in verts]
        for f, r in zip(faces, roles):
            f = list(dict.fromkeys(f))
            if len(f) < 3:
                continue
            try:
                face = bm.faces.new([vs[i] for i in f])
            except ValueError:
                continue
            if r not in table:
                table.append(r)
            face.material_index = table.index(r)
        bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-4)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        bmesh.ops.triangulate(bm, faces=bm.faces[:])
        for f in bm.faces:
            if f.calc_area() < 1e-6:
                continue
            f.normal_update()
            key = (joint, pick(table[f.material_index], self.lit @ f.normal if self.lit else f.normal), self.extra)
            assert key[1] in self.colors, key
            self.tris.setdefault(key, []).append([v.co.copy() for v in f.verts])
            self.roots.setdefault(key, []).append(V())
        bm.free()

    def piece(self, joint, role, verts, faces, fix=True, root=None):
        self.solid(joint, verts, faces, role)

    # --- skin ------------------------------------------------------------------
    def rings(self, joint, rings, roles, caps=(True, True), ends=(None, None)):
        """Skin over rings of points. roles: one, one per band, or one per band and column."""
        n = len(rings[0])
        verts = [p for r in rings for p in r]
        faces, out = [], []
        for i in range(len(rings) - 1):
            for k in range(n):
                j = (k + 1) % n
                faces.append([i * n + k, i * n + j, (i + 1) * n + j, (i + 1) * n + k])
                r = roles[i] if isinstance(roles, list) else roles
                out.append(r[k] if isinstance(r, list) else r)
        for on, i in ((caps[0], 0), (caps[1], len(rings) - 1)):
            if on:
                faces.append([i * n + k for k in range(n)])
                out.append(ends[0 if i == 0 else 1] or (out[0] if i == 0 else out[-1]))
        self.solid(joint, verts, faces, out)

    def trunk(self, joint, stations, roles):
        """A body that is the same left and right. A station: (centre, up, [(x, u), ...]) from the top middle to the
        bottom middle; x is sideways, u along up. roles: per band a list with one role per column, or one for all."""
        rows, cols = [], len(stations[0][2]) - 1
        for c, up, half in stations:
            c, up = V(c), V(up).normalized()
            right = [c + V((x, 0, 0)) + up * u for x, u in half]
            left = [c + V((-x, 0, 0)) + up * u for x, u in half[1:-1]]
            rows.append(right + left[::-1])
        def wide(r):
            r = r if isinstance(r, list) else [r] * cols
            return r + r[::-1]
        roles = [wide(r) for r in roles] if isinstance(roles, list) and len(roles) == len(stations) - 1 and isinstance(roles[0], list) else [wide(roles)] * (len(stations) - 1)
        self.rings(joint, rows, roles)

    def skin(self, joint, role, sections, n=8, ref=(0, 0, 1), turn=None, prof=None):
        """Skin around a path. A section: (point, sideways, towards ref, away from ref); one number is round, 0 a tip."""
        pts = [V(s[0]) for s in sections]
        ref, rows = V(ref), []
        turn = math.pi / n if turn is None else math.radians(turn)
        for i, s in enumerate(sections):
            t = (pts[min(len(pts) - 1, i + 1)] - pts[max(0, i - 1)]).normalized()
            side = ref.cross(t)
            side = side.normalized() if side.length > 1e-3 else V((1, 0, 0))
            up = t.cross(side)
            rx = s[1]
            top = s[2] if len(s) > 2 else rx
            low = s[3] if len(s) > 3 else top
            row = []
            for k in range(n):
                w = turn + 2 * math.pi * k / n
                c, q, m = math.cos(w), math.sin(w), prof[k] if prof else 1
                row.append(pts[i] + (side * c * rx + up * q * (top if q > 0 else low)) * m)
            rows.append(row)
        self.rings(joint, rows, role)

    def muscle(self, joint, role, a, b, r, flat=1, at=.4, ends=(.55, .4), n=6, ref=(0, 0, 1), bow=(0, 0, 0)):
        """A belly between two attachments: thickest at `at`. flat: thickness towards ref."""
        a, b, bow = V(a), V(b), V(bow)
        rows = []
        for u, k in ((0, ends[0]), (at * .5, .88), (at, 1), (at + (1 - at) * .55, .8), (1, ends[1])):
            rows.append((a.lerp(b, u) + bow * math.sin(math.pi * u), r * k, r * k * flat))
        self.skin(joint, role, rows, n=n, ref=ref)

    # --- on the body -------------------------------------------------------------
    def near(self, p, on=None):
        """The nearest place on the skin, and which way it faces."""
        key = tuple(on) if on else None
        if key not in self.tree:
            verts, faces = [], []
            for (j, _, extra), tris in self.tris.items():
                if (on is None or j in on) and not extra:
                    for t in tris:
                        faces.append([len(verts) + i for i in range(3)])
                        verts += t
            self.tree[key] = BVHTree.FromPolygons(verts, faces)
        at, n, _, _ = self.tree[key].find_nearest(V(p))
        return at, n

    def plate(self, joint, outline, thick, top=("Plate", "Back", "Back"), rim="Plate", crown=.0, inset=.26, on=None, flare=None, away=None, float_=0):
        """Armour that follows the body: outline points near the skin, a bevelled rim, a raised middle.
        flare: extra height per point, for scales that stand off at one end. away: which way is outside."""
        n = len(outline)
        flare = flare or [0] * n
        hit = [self.near(p, on) for p in outline]
        q = [h[0] for h in hit]
        way = V(away).normalized() if away else sum((h[1] for h in hit), V()).normalized()
        c0 = sum(q, V()) / n
        c, cn = self.near(c0 + way * thick * 3, on)
        if (c - c0).dot(way) < 0:
            c = c0
        nor = [(way * 1.6 + (h[1] if h[1].dot(way) > 0 else V())).normalized() for h in hit]
        base = [p - m * thick * .8 for p, m in zip(q, nor)]
        out = [p + m * (thick * .5 + f + float_) for p, m, f in zip(q, nor, flare)]
        inn = [p.lerp(c + way * (float_), inset) + m * (thick + f * (1 - inset) + float_ * (1 - inset)) for p, m, f in zip(q, nor, flare)]
        mid = c + way * (thick * 1.05 + crown + float_ + sum(flare) / n * .5)
        verts = base + out + inn + [mid]
        faces, roles = [list(range(n))], [rim if isinstance(rim, str) else rim[2]]
        for i in range(n):
            j = (i + 1) % n
            faces += [[i, j, n + j, n + i], [n + i, n + j, 2 * n + j, 2 * n + i], [2 * n + i, 2 * n + j, 3 * n]]
            roles += ["Deep", rim, top]
        self.solid(joint, verts, faces, roles)

    def channel(self, joint, path, w, on=None, role="Energy", bed="Back", h=None, sharp=True):
        """Light that runs in a dark groove along points on the skin."""
        h = h or w * .5
        hit = [self.near(p, on) for p in path]
        m = len(path)
        for wide, high, r in ((1, .55, bed), (.5, 1, role)):
            if r is None:
                continue
            rows = []
            for i, (p, n) in enumerate(hit):
                t = (hit[min(m - 1, i + 1)][0] - hit[max(0, i - 1)][0]).normalized()
                side = t.cross(n).normalized()
                k = (.12 if sharp and i in (0, m - 1) else 1) * wide * w
                end = t * ((-.5 if i == 0 else .5 if i == m - 1 else 0) * w * (1 if wide == 1 else 0))
                rows.append([p + end + side * k - n * h, p + end + side * k * .8 + n * h * high, p + end - side * k * .8 + n * h * high, p + end - side * k - n * h])
            self.rings(joint, rows, r)

    # --- horn, claw, tooth, crystal ------------------------------------------------
    def horn(self, joint, points, r, roles, n=5, power=.75, turn=0, flat=1):
        """A curved horn through the points. roles: one, or one per part."""
        last = len(points) - 1
        r = r if isinstance(r, (list, tuple)) else [r * (1 - i / last) ** power if i < last else 0 for i in range(last + 1)]
        pts = [V(p) for p in points]
        way = (pts[-1] - pts[0]).normalized()
        self.skin(joint, roles, [(p, max(k, .004), max(k * flat, .004)) for p, k in zip(pts, r)], n=n, turn=turn, ref=(0, 0, 1) if abs(way.z) < .8 else (0, 1, 0))

    def claw(self, joint, base, way, down, long, r, roles=("Pale", "Pale"), n=5):
        """A hook: starts in the direction of the finger and bends down."""
        base, way, down = V(base), V(way).normalized(), V(down).normalized()
        self.horn(joint, [base - way * long * .12, base + way * long * .3 + down * long * -.03, base + way * long * .66 + down * long * .14, base + way * long * .92 + down * long * .46],
                  [r, r * .92, r * .55, 0], [roles[0], roles[0], roles[1]], n=n, flat=1.25)

    def fang(self, joint, base, way, long, r, role="Bone"):
        base, way = V(base), V(way).normalized()
        self.skin(joint, role, [(base - way * long * .1, r, r * 1.15), (base + way * long * .35, r * .8, r * .9), (base + way * long, .004)], n=4, ref=(0, 0, 1), turn=0)

    def crystal(self, joint, base, up, along, h, w, t, lean=.35, sheath=.2, roles=("Accent", "Accent", "Energy"), cover="Back", edge="Plate", side=(1, 0, 0), notch=True):
        """A blade of crystal that grows out of a split sheath of armour. along: the way the row runs (forward)."""
        base, up, along, side = V(base), V(up).normalized(), V(along).normalized(), V(side).normalized()
        P = lambda a, u, s=0: base + along * (a * w - lean * h * u * u) + up * (u * h) + side * (s * t)
        rim = [P(.42, -.12), P(.52, .3), P(.3, .68), P(0, 1), P(-.26, .6), P(-.5, .26), P(-.42, -.12)]
        mid = [P(.04, .05), P(.05, .34), P(.02, .66)]
        verts, faces, out = list(rim), [], []
        for s in (1, -1):
            i = len(verts)
            verts += [m + side * (s * t * k) for m, k in zip(mid, (1, .92, .5))]
            # The light is a vein along the thickest line, wide at the root and gone at the tip. The blade itself stays dark.
            verts += [verts[i + k].lerp(rim[r], f) for k, r, f in ((0, 6, .5), (1, 5, .4), (2, 4, .28))]
            faces += [[0, 1, i + 1, i], [1, 2, i + 2, i + 1], [2, 3, i + 2], [3, 4, i + 5], [4, 5, i + 4, i + 5], [5, 6, i + 3, i + 4], [6, 0, i, i + 3],
                      [i, i + 1, i + 4, i + 3], [i + 1, i + 2, i + 5, i + 4], [i + 2, 3, i + 5]]
            out += [roles[1], roles[1], roles[0], roles[0], roles[0], roles[0], roles[1], roles[2], roles[2], roles[2]]
        self.solid(joint, verts, faces, out)
        if sheath:
            k = sheath
            for s in (1, -1):
                a = [P(.62, -.2), P(.6, k * .75), P(.3, k * 1.25), P(.05, k * .8), P(-.22, k * 1.05), P(-.6, k * .6), P(-.6, -.2)]
                o = [p + side * (s * t * (1.45 - .55 * (i in (1, 2, 4, 5)))) for i, p in enumerate(a)]
                inner = [p + side * (s * t * .1) for p in a]
                m = P(0, k * .1) + side * (s * t * 1.9)
                n = len(a)
                f = [[i, (i + 1) % n, 2 * n] for i in range(n)] + [[n + i for i in range(n)]] + [[i, (i + 1) % n, n + (i + 1) % n, n + i] for i in range(n)]
                self.solid(joint, o + inner + [m], f, [cover if i not in (1, 3) else edge for i in range(n)] + [cover] + [edge] * n)

    # --- the finish ------------------------------------------------------------------
    def fit(self, height):
        """Soles on the ground, exactly this high. Base stays the point between the feet."""
        _, hi, _ = self.bounds()
        lo = V((0, min(p.y for (j, _, _), tris in self.tris.items() if j in ("Base", "FootL", "FootR") for t in tris for p in t), 0))
        k = height / (hi.y - lo.y)
        go = lambda p: V((p.x * k, (p.y - lo.y) * k, p.z * k))
        for tris in self.tris.values():
            for t in tris:
                for n, p in enumerate(t):
                    t[n] = go(p)
        for j, i in self.joints.items():
            if j != "Base":
                i["at"] = go(i["at"])
        self.points, self.tree = None, {}
        return self

    def thin(self, table):
        """Every joint times colour is one mesh to draw, so a colour that adds little on a joint gives way to another.
        table: joint without L or R, or "*" for all -> {colour: the one that takes its place}."""
        for key in list(self.tris):
            stem = key[0][:-1] if key[0][-1] in "LR" else key[0]
            swap = {**table.get("*", {}), **table.get(stem, {})}
            to = swap.get(key[1], key[1])
            if to != key[1]:
                new = (key[0], to, key[2])
                self.tris.setdefault(new, []).extend(self.tris.pop(key))
                self.roots.setdefault(new, []).extend(self.roots.pop(key))
        self.points, self.tree = None, {}
        return self

    def twin(self, limbs=("Arm", "Claw")):
        """The right side of these joints is the mirror of the left one, facet for facet."""
        for key in [k for k in self.tris if k[0][-1] == "R" and k[0][:-1] in limbs]:
            del self.tris[key], self.roots[key]
        for (j, r, e), tris in list(self.tris.items()):
            if j[-1] == "L" and j[:-1] in limbs:
                self.tris[(j[:-1] + "R", r, e)] = [[V((-p.x, p.y, p.z)) for p in reversed(t)] for t in tris]
                self.roots[(j[:-1] + "R", r, e)] = [r.copy() for r in self.roots[(j, r, e)]]
        self.points, self.tree = None, {}
        return self

    def turned(self, angles):
        """Joint -> matrix for turns in degrees around the joints: {"Chest": (12, 0, 0)}."""
        D = {}
        for j, i in self.joints.items():
            up = D[i["parent"]] if i["parent"] else Matrix.Identity(4)
            D[j] = up @ shift(i["at"]) @ rot(*angles.get(j, (0, 0, 0))) @ shift(-i["at"])
        return D

    def stance(self, angles):
        """Makes a pose the rest pose: how this one stands when it does nothing."""
        D = self.turned(angles)
        for key, tris in self.tris.items():
            for t in tris:
                for n, p in enumerate(t):
                    t[n] = D[key[0]] @ p
        for j, i in self.joints.items():
            i["at"] = D[j] @ i["at"]
        self.points, self.tree = None, {}
        return self


def no_home():
    """Call before saving a .blend: Blender keeps the home folder of whoever saves it in its file window."""
    for screen in bpy.data.screens:
        for area in screen.areas:
            for space in area.spaces:
                if space.type == "FILE_BROWSER" and space.params:
                    space.params.directory = b"-" * 1000  # overwrites the rest of the old path as well
                    space.params.directory = b"//"
