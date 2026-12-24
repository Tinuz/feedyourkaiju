# Anatomy for bodies that walk on their own rig: the eight redesigned archetypes. On top of sculpt.py.
# A body is written in its real size with the soles on y = 0. Everything on one side is written for the right one
# (x > 0, joints that end in R) inside `with b.sides():` and comes back mirrored on the left.
import importlib
from contextlib import contextmanager
from sculpt import *
from voltide import slab, digit, foot, block, HIDE, DARK, ARMOR

SMALL, GROWN, LAST = (.8, 1.65), (.72, 1.22), (.81, 1.13)      # what the game does with the size of a stage
SHIELD = ((0, -.6), (-.04, 0), (0, .6), (.34, 1), (.74, .72), (1, 0), (.74, -.72), (.34, -1))
SCALEY = ((0, -.95), (0, 0), (0, .95), (.62, .9), (1, 0), (.62, -.9))
SLATE = ((0, -.9), (0, .9), (.8, 1), (1, .45), (.94, -.5), (.8, -1))


def palette(**hexes):
    return {k: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) for k, h in hexes.items()}


def back(y, z):
    return (0, y, z)


class Beast(Sculpt):
    # --- rig ---------------------------------------------------------------------
    def pair(self, name, parent, at):
        """A joint on both sides. parent without L or R when it is a pair itself."""
        for s, k in SIDES:
            self.joint(name + k, parent + k if parent + k in self.joints else parent, (at[0] * s, at[1], at[2]))

    def legs2(self, name, chain, tip, phase, foot=True):
        """A pair of legs. phase: of the left one, the right one follows half a step later."""
        for s, k in SIDES:
            self.leg(name + k, tuple(c + k for c in chain), (tip[0] * s, tip[1], tip[2]), phase if s < 0 else (phase + .5) % 1, foot)

    @contextmanager
    def sides(self):
        was = {k: len(t) for k, t in self.tris.items()}
        yield self
        for key, tris in list(self.tris.items()):
            j = key[0]
            to = (j[:-1] + "L" if j[-1] == "R" and j[:-1] + "L" in self.joints else j, *key[1:])
            new = [[V((-p.x, p.y, p.z)) for p in reversed(t)] for t in tris[was.get(key, 0):]]
            if new:
                self.tris.setdefault(to, []).extend(new)
                self.roots.setdefault(to, []).extend(V() for _ in new)
        self.points, self.tree = None, {}

    def part(self, m, *joints):
        """A piece with axes of its own, such as a claw or a wing. m: where it goes."""
        p = Beast("Part", self.colors)
        p.m, p.lit = m, m.to_3x3()
        for j in joints:
            p.joint(j, "Base", (0, 0, 0))
        return p

    def graft(self, part, names=None):
        flip = part.m.to_3x3().determinant() < 0
        for (j, r, e), tris in part.tris.items():
            key = ((names or {}).get(j, j), r, e)
            assert key[0] in self.joints and key[0] != "Base", key
            new = [[part.m @ p for p in t] for t in tris]
            self.tris.setdefault(key, []).extend([t[::-1] for t in new] if flip else new)
            self.roots.setdefault(key, []).extend(V() for _ in new)
        self.points, self.tree = None, {}
        return self

    # --- shapes --------------------------------------------------------------------
    def loft(self, joint, W, stations, cols, ends=(None, None)):
        """A skull or a jaw: half profiles [(x, y), ...] from the top middle to the bottom middle at a depth z.
        W: (x, y, z) -> point. cols: per band the roles from top to bottom, or one row for all of them."""
        rows = [[V(W(x, y, z)) for x, y in h] + [V(W(-x, y, z)) for x, y in h[1:-1]][::-1] for z, h in stations]
        cols = cols if isinstance(cols[0], list) else [cols] * (len(stations) - 1)
        self.rings(joint, rows, [c + c[::-1] for c in cols], ends=ends)

    def limb(self, joint, a, c, r, roles=HIDE, belly=1.18, at=.34, n=8, front=(0, 0, 1), thews=(.72, .66), over=.07, deep=1.08, bow=0):
        """One part of a limb: skin with a belly, and a muscle in front and one behind that end in a tendon."""
        a, c, (r0, r1) = V(a), V(c), r
        t = (c - a).normalized()
        f = V(front) - t * V(front).dot(t)
        f = f.normalized() if f.length > .2 else V((0, 1, 0))
        long = (c - a).length
        P = lambda u, o=0: a + t * long * u + f * (o + bow * math.sin(math.pi * max(0, min(1, u))))
        mid = max(r0, r1) * belly
        self.skin(joint, roles, [(P(-over), r0 * .86, r0 * .9), (P(at * .45), lerp(r0, mid, .7), lerp(r0, mid, .7) * deep), (P(at), mid, mid * deep), (P(.72), lerp(mid, r1, .62), lerp(mid, r1, .62) * deep), (P(1 + over), r1, r1)], n=n, ref=f)
        if thews and thews[0]:
            self.muscle(joint, roles, P(.02, r0 * .5), P(.86, r1 * .55), mid * thews[0], .95, .38, (.55, .35), ref=f)
        if thews and thews[1]:
            self.muscle(joint, DARK if roles is HIDE else roles, P(.06, -r0 * .5), P(.8, -r1 * .45), mid * thews[1], .95, .4, (.55, .35), ref=f)

    def guard(self, joint, a, c, out, r, wrap=62, thick=.25, roles=ARMOR, rim="Plate", crown=.1, lift=(0, 0), form=SHIELD, on=None, inset=.24):
        """Armour over a stretch a..c of the body, on the side `out`. r: about how thick the body is there (one or two
        numbers). wrap: how far it reaches around, in degrees. lift: how far it stands off at a and at c."""
        a, c, out = V(a), V(c), V(out)
        t = (c - a).normalized()
        out = (out - t * out.dot(t)).normalized()
        across = t.cross(out)
        r = r if isinstance(r, (tuple, list)) else (r, r)
        pts, flare = [], []
        for u, k in form:
            w, d = math.radians(wrap * k), lerp(r[0], r[1], u) * 1.15
            pts.append(a.lerp(c, u) + out * d * math.cos(w) + across * d * math.sin(w))
            flare.append(max(0, lerp(lift[0], lift[1], u)))
        self.plate(joint, pts, thick, roles, rim, crown=crown, inset=inset, on=on or (joint,), flare=flare, away=out)

    def shingles(self, joint, path, count, out, wrap=60, thick=.22, lift=.3, long=1.3, roles=ARMOR, rim="Plate", form=SCALEY, crown=.05, u=(0, 1), on=None):
        """Plates that lie over each other along a path [(point, r), ...]. joint: one name, or per point of the path."""
        n = len(path) - 1

        def along(w):
            w = max(0, min(1, w)) * n
            i = min(n - 1, int(w))
            f = w - i
            return V(path[i][0]).lerp(V(path[i + 1][0]), f), lerp(path[i][1], path[i + 1][1], f), i
        step_ = (u[1] - u[0]) / count
        # Every plate is laid on the skin itself and not on the plate before it, or they climb up on each other.
        names = tuple(on or ({joint} if isinstance(joint, str) else set(joint)))
        self.near((0, 0, 0), names)
        skin = {names: self.tree[names]}
        for i in reversed(range(count)):
            self.tree = dict(skin)
            w = u[0] + i * step_
            (a, r0, k), (c, r1, _) = along(w), along(w + step_ * long)
            if (c - a).length < 1e-3:
                continue
            o = out(w) if callable(out) else out
            self.guard(joint if isinstance(joint, str) else joint[k], a, c, o, (r0, r1), wrap, thick * (r0 + r1) / (path[0][1] + path[1][1]) if n else thick, roles, rim, crown, (0, lift * (r0 + r1) / 2), form, names)
        self.tree = {}

    def lens(self, joint, role, c, n, size, up=(0, 1, 0), push=0):
        """An eight-sided gem that looks along n. size: half width, half height, half depth."""
        c, n = V(c), V(n).normalized()
        r = V(up).cross(n).normalized()
        u = n.cross(r)
        verts = [c + n * push + d * k for d, k in ((r, size[0]), (r, -size[0]), (u, size[1]), (u, -size[1]), (n, size[2]), (n, -size[2]))]
        self.solid(joint, verts, [[a, b, d] for a in (0, 1) for b in (2, 3) for d in (4, 5)], role)

    def slit(self, joint, c, n, r, up=(0, 1, 0), iris="Iris", pupil=True):
        """The eye of a hunter: small, deep in its socket, a slit of dark in the light."""
        n = V(n).normalized()
        self.lens(joint, "Deep", c, n, (r * 1.35, r * .85, r * .6), up)
        self.lens(joint, iris, c, n, (r, r * .56, r * .5), up, r * .28)
        if pupil:
            self.lens(joint, "Deep", c, n, (r * .15, r * .5, r * .3), up, r * .56)

    def pupeye(self, joint, c, n, r, tall=1.18, up=(0, 1, 0), iris="Iris", lid=("Plate", "Back"), look=0, slitted=.56):
        """The eye of a pup: warm, wide open, a big pupil and two sparks. Call it for the right side, inside sides()."""
        c, n = V(c), V(n).normalized()
        q = V(up).cross(n).normalized()
        u = n.cross(q)

        def disc(x, y, rx, ry, o, dome, role, m=8):
            rim = [c + (q * (x + rx * math.cos(a)) + u * (y + ry * math.sin(a)) + n * o) * r for a in [2 * math.pi * (i + .5) / m for i in range(m)]]
            self.solid(joint, rim + [c + (q * x + u * y + n * (o + dome)) * r, c + (q * x + u * y - n * .5) * r], [[i, (i + 1) % m, m] for i in range(m)] + [[i, (i + 1) % m, m + 1] for i in range(m)], role)
        disc(0, 0, 1, tall, .05, .18, "Deep")
        disc(0, -.03, .82, tall * .85, .21, .18, iris)
        disc(look, .03, slitted, tall * .62, .36, .11, "Deep")
        disc(look - .2, .42, .24, .27, .48, .08, "Spark", 6)
        disc(look + .2, -.36, .13, .15, .47, .06, "Spark", 6)
        if lid:
            P = lambda x, y: c + (q * x + u * y) * r
            self.solid(joint, *slab([P(-1.08, tall * .76), P(-.54, tall * 1.18), P(.54, tall * 1.18), P(1.08, tall * .76), P(.5, tall * .95), P(-.5, tall * .95)], (n * .18 + u * .11) * r, *lid))

    def tuft(self, joint, base, way, long, w, roles=("Limb", "Skin", "Back"), lay=(0, 1, 0), flat=.4, bend=.12):
        """A lock of fur or a feather: flat, thick at the root third, ends in a point that bends away from lay."""
        base, way, lay = V(base), V(way).normalized(), V(lay)
        lay = (lay - way * lay.dot(way)).normalized()
        self.skin(joint, roles, [(base - way * long * .08, w * .6, w * .6 * flat), (base + way * long * .3 + lay * long * bend * .5, w, w * flat), (base + way * long * .68 + lay * long * bend * .5, w * .62, w * .62 * flat), (base + way * long, .004)], n=5, ref=lay, turn=90)

    def core(self, joint, c, n, w, h, up=(0, 1, 0), roles=("Energy", "Accent"), deep=.4, dome=.5):
        """The source of its power, deep in the body: a faceted heart. The armour around it is the work of the body."""
        c, n = V(c), V(n).normalized()
        q = V(up).cross(n).normalized()
        u = n.cross(q)
        rim = [c + q * x * w + u * y * h - n * deep * w for x, y in ((0, 1), (.8, .45), (.7, -.5), (0, -1), (-.7, -.5), (-.8, .45))]
        self.solid(joint, rim + [c + u * h * .1 + n * dome * w], [[i, (i + 1) % 6, 6] for i in range(6)] + [list(range(6))], [roles[0], roles[1], roles[0], roles[0], roles[1], roles[0], "Deep"])

    def pupskull(self, W, skin=HIDE, face="Limb", chin="Light", snout=1.0, wide=1.0, brow=1.0, jaw=True, nose=True):
        """The round head of a pup, about 3.6 wide and 2.8 high around W(0, 0, 0): cheeks and a short soft snout."""
        k = lambda z: z if z < .75 else .75 + (z - .75) * snout
        rows = [(-1.45, [(0, .55), (.45, .5), (.85, .2), (.9, -.2), (.6, -.55), (0, -.65)]), (-.85, [(0, 1.15), (.8, 1.02), (1.42, .45), (1.5, -.25), (1.0, -.8), (0, -.9)]),
                (0, [(0, 1.42 * brow), (.95, 1.28 * brow), (1.68, .6), (1.78, -.25), (1.25, -.85), (0, -.85)]), (.75, [(0, 1.25 * brow), (.85, 1.1 * brow), (1.45, .5), (1.62, -.2), (1.25, -.36), (0, -.6)]),
                (1.3, [(0, .66), (.56, .55), (.92, .15), (1.06, -.3), (.88, -.5), (0, -.66)]), (1.85, [(0, .28), (.4, .22), (.66, -.02), (.76, -.32), (.6, -.58), (0, -.68)]), (2.12, [(0, .02), (.24, -.02), (.4, -.18), (.46, -.38), (.34, -.6), (0, -.66)])]
        self.loft("Head", W, [(k(z), [(x * wide, y) for x, y in h]) for z, h in rows], [[skin] * 5, [skin] * 5, [skin, skin, skin, skin, "Mouth"], [skin, skin, skin, face, "Mouth"], [face] * 4 + ["Mouth"], [face] * 4 + ["Mouth"]], ends=("Skin", face))
        if jaw:
            rows = [(-.1, [(0, -.72), (.95, -.74), (1.1, -.9), (.6, -1.2), (0, -1.25)]), (.8, [(0, -.66), (1.12, -.36), (1.24, -.62), (.7, -1.12), (0, -1.2)]), (1.5, [(0, -.7), (.78, -.48), (.86, -.78), (.48, -1.02), (0, -1.08)]), (1.9, [(0, -.72), (.38, -.62), (.42, -.76), (.25, -.9), (0, -.94)])]
            self.loft("Jaw", W, [(k(z), [(x * wide, y) for x, y in h]) for z, h in rows], ["Mouth", chin, chin, chin], ends=("Skin", chin))

    def spear(self, leg, shin, hip, knee, tip, r, roles=HIDE, mail=ARMOR, out=.5, thick=.2, spur=True, toe=("Plate", "Back"), collar="Back"):
        """A leg of an animal with its skeleton outside: a thigh in mail, a knee you can see, a shank, a wrist and one
        long claw that takes the ground. r: thigh, knee, wrist. out: how far the wrist stands off the straight line."""
        h, q, f = V(hip), V(knee), V(tip)
        flat = V((q.x - h.x, 0, q.z - h.z)).normalized()
        m = q.lerp(f, .56) + flat * out
        self.limb(leg, h, q, (r[0], r[1]), roles, belly=1.2, at=.4, front=(0, 1, 0), thews=(.62, .5), over=.03)
        self.guard(leg, h.lerp(q, .12), q + (q - h).normalized() * r[1] * .7, V((0, 1, 0)) + flat * .2, (r[0] * 1.25, r[1] * 1.15), 74, thick, mail, crown=thick * .8, lift=(0, thick * 2.2))
        # The knee: a ball in a cup.
        self.skin(shin, collar, [(q - (m - q).normalized() * r[1] * .9, r[1] * .6), (q, r[1] * 1.08), (q + (m - q).normalized() * r[1] * .9, r[1] * .8)], n=8, ref=flat)
        self.limb(shin, q.lerp(m, .08), m, (r[1] * 1.0, r[2]), roles, belly=1.22, at=.36, front=flat, thews=(.5, .5), over=.04)
        self.guard(shin, q.lerp(m, .02), m, flat, (r[1] * 1.2, r[2] * 1.15), 70, thick, mail, crown=thick * .8, lift=(thick * 1.6, thick * .6))
        self.skin(shin, collar, [(m.lerp(q, .1), r[2] * .8), (m, r[2] * 1.2), (m.lerp(f, .1), r[2] * .85)], n=8, ref=flat)
        self.horn(shin, [m, m.lerp(f, .42) + flat * out * .55, f], [r[2] * 1.02, r[2] * .74, 0], [toe[0], toe[1]], n=6, flat=1.3)
        if spur:
            self.horn(shin, [m + flat * r[2] * .4, m + flat * r[2] * 1.9 + V((0, r[2] * .5, 0)), m + flat * r[2] * 2.6 + V((0, r[2] * 1.6, 0))], [r[2] * .6, r[2] * .4, 0], [toe[0], toe[0]], n=4)
        return m

    def carapace(self, joint, stations, bands, cols=4, lift=.5, thick=.3, top=("Limb", "Limb", "Skin"), rim="Plate", glow="Energy", crown=.12, peak=0, lap=.35):
        """A shell of hoops that slide over each other. stations: those of the trunk under it. bands: how many hoops, or
        their borders counted in stations. lift: how far the free edge behind stands off; the light sits under it.
        cols: how many points of the half profile it covers. peak: how much higher the middle of that edge is."""
        def at(w, i, o):
            w = max(0, min(len(stations) - 1.0001, w))
            n = int(w)
            (c0, u0, h0), (c1, u1, h1) = stations[n], stations[n + 1]
            f = w - n
            c, up = V(c0).lerp(V(c1), f), V(u0).lerp(V(u1), f).normalized()
            x, u = (lerp(h0[abs(i)][a], h1[abs(i)][a], f) for a in (0, 1))
            d = V((x * (-1 if i < 0 else 1), 0, 0)) + up * u
            return c + d + (d.normalized() if d.length > .01 else up) * o
        last = len(stations) - 1
        edges = bands if isinstance(bands, (list, tuple)) else [last * i / bands for i in range(bands + 1)]
        for a, z in zip(edges, edges[1:]):
            rows = []
            z = min(last, z + lap * (z - a))
            for i in range(-(cols - 1), cols):
                e = lift * (1 - .45 * (abs(i) / (cols - 1)) ** 2) + (peak if i == 0 else 0)
                m = lerp(a, z, .5)
                rows.append([at(a, i, -.1), at(a, i, thick * .8), at(m, i, thick + crown + e * .35), at(z - .06 * (z - a), i, thick + e), at(z, i, thick * .6 + e), at(z - .02, i, e * .8), at(z - .05 * (z - a), i, e * .35), at(lerp(a, z, .8), i, -.1)])
            roles = [rim, top, top, rim, "Back", glow or "Back", "Back", "Back"]
            self.rings(joint, rows, [roles] * (len(rows) - 1), ends=(rim, rim))

    def sail(self, joint, roots, tips, r, web=("Accent", "Accent", "Skin"), ray=("Plate", "Limb"), light="Energy", dip=.28, t=.08, bow=0, out=(1, 0, 0)):
        """A fin: rays with skin between them, the edge hollow from ray to ray, a light on every tip."""
        roots, tips, out = [V(p) for p in roots], [V(p) for p in tips], V(out)
        mid = [a.lerp(c, .5) + out * bow * (c - a).length for a, c in zip(roots, tips)]
        for i in range(len(roots) - 1):
            (a, m, c), (a2, m2, c2) = (roots[i], mid[i], tips[i]), (roots[i + 1], mid[i + 1], tips[i + 1])
            edge = c.lerp(c2, .5).lerp(m.lerp(m2, .5), dip)
            ring = [a, m, a.lerp(c, .94) if not bow else m.lerp(c, .88), edge, a2.lerp(c2, .94) if not bow else m2.lerp(c2, .88), m2, a2]
            n = (a2 - a).cross(c - a)
            n = n.normalized() * t * r if n.length > 1e-6 else out * t * r
            k = len(ring)
            faces = [[0, 1, 5, 6], [1, 2, 3], [1, 3, 5], [3, 4, 5]]
            faces = faces + [[k + q for q in f] for f in faces] + [[q, (q + 1) % k, k + (q + 1) % k, k + q] for q in range(k)]
            self.solid(joint, [p + n for p in ring] + [p - n for p in ring], faces, web)
        for a, m, c in zip(roots, mid, tips):
            self.horn(joint, [a, m, c], [r, r * .66, r * .12], [ray[0], ray[1]], n=5)
            if light:
                self.lens(joint, light, c, c - m, (r * .62, r * .62, r * 1.5), out if abs((c - m).normalized().dot(out.normalized())) < .9 else (0, 1, 0))

    def lights(self, joint, path, count, r, role="Energy", on=None):
        """A row of small lamps in the skin, the way fish of the deep sea carry them."""
        path = [V(p) for p in path]
        for i in range(count):
            w = i / max(1, count - 1) * (len(path) - 1)
            k = min(len(path) - 2, int(w))
            at, n = self.near(path[k].lerp(path[k + 1], w - k), on or (joint,))
            way = (path[k + 1] - path[k]).normalized()
            self.lens(joint, role, at, n, (r * .62, r * (1 - .3 * i / count), r * .5), way)

    # --- the finish --------------------------------------------------------------------
    def stance(self, angles):
        for leg in self.legs.values():
            j = leg["chain"][0]
            while j:
                assert j not in angles, j + " carries a leg"
                j = self.joints[j]["parent"]
        return super().stance(angles)

    def warp(self, f):
        """Bends the whole body, rig and legs along: f(point) -> point. For a posture, or for growth that went its own way."""
        for tris in self.tris.values():
            for t in tris:
                t[:] = [V(f(p.copy())) for p in t]
        for j, i in self.joints.items():
            if j != "Base":
                i["at"] = V(f(i["at"].copy()))
        for leg in self.legs.values():
            leg["tip"] = V(f(leg["tip"].copy()))
            leg.pop("points", None)
        self.points, self.tree = None, {}
        return self

    def swivel(self, joint, pitch):
        """Turns what one joint carries around that joint, for a rest pose of its own: a raised cannon."""
        at = V(self.joints[joint]["at"])
        m = shift(at) @ rot(pitch, 0, 0) @ shift(-at)
        for key, tris in self.tris.items():
            if key[0] == joint:
                for t in tris:
                    t[:] = [m @ V(p) for p in t]
        self.points, self.tree = None, {}

    def posture(self, make):
        """Another way of standing with the feet where they are: make(pose) turns joints, the legs follow by themselves."""
        self.size = 1
        p = Pose(self)
        make(p)
        D = p.solve()
        for key, tris in self.tris.items():
            for t in tris:
                t[:] = [D[key[0]] @ q for q in t]
        for leg in self.legs.values():
            leg["tip"] = D[leg["chain"][-1]] @ leg["tip"]
            leg.pop("points", None)
        for j, i in self.joints.items():
            i["at"] = D[j] @ i["at"]
        self.points, self.tree = None, {}
        return self

    def fit(self, height):
        """Exactly this high. The ground is y = 0 as written: a claw that dips below it is cut off there."""
        ends = {leg["chain"][-1] for leg in self.legs.values()}
        for (j, _, _), tris in self.tris.items():
            if j in ends:
                for t in tris:
                    t[:] = [V((p.x, max(0, p.y), p.z)) for p in t]
        self.points = None
        k = height / self.bounds()[1].y
        go = lambda p: V(p) * k
        for tris in self.tris.values():
            for t in tris:
                t[:] = [go(p) for p in t]
        for j, i in self.joints.items():
            if j != "Base":
                i["at"] = go(i["at"])
        for leg in self.legs.values():
            leg["tip"] = go(leg["tip"])
            leg.pop("points", None)
            if not leg["foot"]:
                leg["tip"].y = max(0, leg["tip"].y)
        self.points, self.tree = None, {}
        return self

    def thrift(self, most="Skin Limb Plate", **parts):
        """Every joint times colour is one mesh to draw. Per joint (without L or R) the colours that stay, or how many;
        the light, the eye and the mouth always stay. What goes takes the nearest colour that is left."""
        fixed, area = ("Energy", "Iris", "Mouth", "Spark"), {}
        stem = lambda j: j[:-1] if j[-1] in "LR" and j[:-1] + "L" in self.joints and j[:-1] + "R" in self.joints else j
        for (j, r, _), tris in self.tris.items():
            size = sum((b - a).cross(c - a).length / 2 for a, b, c in tris)
            area.setdefault(stem(j), {}).setdefault(r, 0)
            area[stem(j)][r] += size
        for key in list(self.tris):
            s, r = stem(key[0]), key[1]
            here, rule = area[s], parts.get(s, parts.get(s.rstrip("0123456789"), most))
            free = sorted((k for k in here if k not in fixed), key=lambda k: -here[k])
            keep = free[:rule] if isinstance(rule, int) else [k for k in rule.split() if k in here] or free[:1]
            if r not in keep and r not in fixed:
                to = min(keep, key=lambda k: sum((x - y) ** 2 for x, y in zip(self.colors[k], self.colors[r])))
                self.tris.setdefault((key[0], to, key[2]), []).extend(self.tris.pop(key))
                self.roots.setdefault((key[0], to, key[2]), []).extend(self.roots.pop(key))
        self.points, self.tree = None, {}
        return self


# --- motion -----------------------------------------------------------------------------
def moves(base, b, size, tweak=None):
    """The clips of a base model on a new body. size: how much longer its strides are than those of the base.
    tweak: clip name -> function(pose, time) that changes a pose after the base has made it."""
    b.size = size
    out = []
    for c in importlib.import_module(base).clips(b):
        if tweak and c.name in tweak:
            old, add = c.pose, tweak[c.name]
            c.pose = lambda p, t, old=old, add=add: (old(p, t), add(p, t))
        out.append(c)
    return out


def flatfoot(p, t):
    """For the short feet of a pup: it lifts them instead of rolling over its toes."""
    for k, (move, pitch, yaw) in list(p.feet.items()):
        p.feet[k] = (move, pitch * .3, yaw)


def less(p, **parts):
    """Takes part of a turn away: less(p, Hips=.5) keeps half of it."""
    for j, k in parts.items():
        for j in ((j,) if j in p.body.joints else (j + "L", j + "R")):
            if j in p.local:
                m = p.local[j]
                q = Quaternion().slerp(m.to_quaternion(), k)
                p.local[j] = Matrix.Translation(m.to_translation()) @ q.to_matrix().to_4x4()
