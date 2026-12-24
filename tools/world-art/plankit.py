# Layout tools for the attack worlds. Plain Python: the ground builder, the Blender preview and the Studio
# data all read the same plan, so what is judged in the preview is what gets built.
# World axes as in Studio: x east, z south, the flat play floor is y = 0.
import math, random
from bisect import bisect

def lerp(a, b, t): return a + (b - a) * t
def smooth(points, step=6):
    """Catmull-Rom through the points, sampled about every step studs."""
    out = []
    P = [points[0]] + list(points) + [points[-1]]
    for i in range(1, len(P) - 2):
        p0, p1, p2, p3 = P[i - 1:i + 3]
        n = max(1, round(math.dist(p1, p2) / step))
        for k in range(n):
            t = k / n
            out.append(tuple(.5 * ((2 * p1[a]) + (-p0[a] + p2[a]) * t + (2 * p0[a] - 5 * p1[a] + 4 * p2[a] - p3[a]) * t * t + (-p0[a] + 3 * p1[a] - 3 * p2[a] + p3[a]) * t ** 3) for a in range(len(p1))))
    return out + [tuple(points[-1])]
def normals(pts):
    out = []
    for i in range(len(pts)):
        a, b = pts[max(0, i - 1)], pts[min(len(pts) - 1, i + 1)]
        d = math.hypot(b[0] - a[0], b[1] - a[1]) or 1
        out.append((-(b[1] - a[1]) / d, (b[0] - a[0]) / d))
    return out
def offset(pts, d):
    """Moves a line sideways. Positive is to the right when walking along it with z pointing south."""
    return [(p[0] + n[0] * d, p[1] + n[1] * d) for p, n in zip(pts, normals(pts))]
def inside(p, poly):
    r = False; j = len(poly) - 1
    for i in range(len(poly)):
        a, b = poly[i], poly[j]
        if (a[1] > p[1]) != (b[1] > p[1]) and p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]: r = not r
        j = i
    return r
def near(p, line):
    """Distance from a point to a polyline."""
    best = 1e9
    for a, b in zip(line, line[1:]):
        dx, dz = b[0] - a[0], b[1] - a[1]; L = dx * dx + dz * dz
        t = max(0, min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / L)) if L else 0
        best = min(best, math.hypot(p[0] - a[0] - dx * t, p[1] - a[1] - dz * t))
    return best
def rect(x1, z1, x2, z2): return [(x1, z1), (x2, z1), (x2, z2), (x1, z2)]
def box(x, z, w, d, turn=0):
    c, s = math.cos(math.radians(turn)), math.sin(math.radians(turn))
    return [(x + a * c + b * s, z - a * s + b * c) for a, b in ((-w / 2, -d / 2), (w / 2, -d / 2), (w / 2, d / 2), (-w / 2, d / 2))]
def heading(a, b):
    """Turn in degrees that points the front (+z) of a model from a to b."""
    return math.degrees(math.atan2(b[0] - a[0], b[1] - a[1]))
def length(line): return sum(math.dist(a, b) for a, b in zip(line, line[1:]))
def along(line, d):
    """Point and heading at distance d along a polyline."""
    for a, b in zip(line, line[1:]):
        L = math.dist(a, b)
        if d <= L and L > 0: return (lerp(a[0], b[0], d / L), lerp(a[1], b[1], d / L)), heading(a, b)
        d -= L
    return line[-1], heading(line[-2], line[-1])

class Plan:
    def __init__(self, id, name, sets):
        self.id, self.name, self.sets = id, name, sets
        self.items, self.movers, self.clear, self.used, self.rng = [], [], [], [], random.Random(7)
        self.layers, self.key, self.views, self.light, self.lamps = [], None, [], {}, []
    # placing
    def put(self, m, x, z, t=0, y=0, s=1, **kw):
        d = dict(m=m, x=round(x, 2), y=round(y, 2), z=round(z, 2), t=round(t % 360, 1), s=round(s, 3)); d.update(kw); self.items.append(d)
        return d
    def row(self, m, a, b, step, t=None, face=None, **kw):
        """Copies between two points. By default the model's x axis follows the line (fences, hedges)."""
        L = math.dist(a, b); n = max(1, round(L / step))
        for i in range(n):
            q = (i + .5) / n
            self.put(m if isinstance(m, str) else m[i % len(m)], lerp(a[0], b[0], q), lerp(a[1], b[1], q), (heading(a, b) - 90 + (face or 0)) if t is None else t, **kw)
    def fence(self, m, pts, step, **kw):
        """Panels end to end along a line, also through bends."""
        L = length(pts); n = max(1, round(L / step)); at = [along(pts, L * i / n)[0] for i in range(n + 1)]
        for p, q in zip(at, at[1:]): self.put(m if isinstance(m, str) else m[len(self.items) % len(m)], (p[0] + q[0]) / 2, (p[1] + q[1]) / 2, heading(p, q) - 90, **kw)
    def side(self, m, line, off, step, start=0, face=0, jitter=0, end=0, **kw):
        """Copies along a road at a fixed distance from its middle. face 0 looks along the road, 90 across it."""
        L = length(line); d = start; i = 0
        while d <= L - end:
            p, h = along(line, d); a = math.radians(h); r = off + self.rng.uniform(-jitter, jitter)
            self.put(m if isinstance(m, str) else m[i % len(m)], p[0] - math.cos(a) * r, p[1] + math.sin(a) * r, h + face, **kw); d += step; i += 1
    def scatter(self, models, area, count, avoid=4, gap=4, s=(.85, 1.2), test=None, seed=1, y=None, **kw):
        """Spreads copies over an area, clear of routes and of each other."""
        rng = random.Random(seed); xs, zs = [p[0] for p in area], [p[1] for p in area]; done = 0
        for _ in range(count * 30):
            if done >= count: break
            p = (rng.uniform(min(xs), max(xs)), rng.uniform(min(zs), max(zs)))
            if not inside(p, area) or (test and not test(*p)) or self.blocked(p, avoid): continue
            if any(math.hypot(p[0] - q[0], p[1] - q[1]) < gap for q in self.used): continue
            self.used.append(p); self.put(models[rng.randrange(len(models))], p[0], p[1], rng.uniform(0, 360), y=y(*p) if y else 0, s=rng.uniform(*s), **kw); done += 1
        return done
    def keep(self, shape, half=0):
        """Space that scatter leaves open: a line with half its width, or a polygon."""
        self.clear.append((shape, half))
    def blocked(self, p, pad=0):
        return any((near(p, sh) < half + pad) if half else (inside(p, sh) or near(p, sh + sh[:1]) < pad) for sh, half in self.clear)
    def move(self, m, kind, **kw):
        """kind: path (pts, speed, loop), spin (axis, speed), bob, sway, sequence."""
        d = dict(m=m, kind=kind); d.update(kw); self.movers.append(d); return d
    # ground
    def layer(self, kind, **kw): self.layers.append(dict(kind=kind, **kw))

def over(line, d, off):
    """Point at distance d along a line and off beside it (positive = right)."""
    q, h = along(line, d); a = math.radians(h); return q[0] - math.cos(a) * off, q[1] + math.sin(a) * off
def parts(line, ok, gap=20):
    """The pieces of a line whose points pass the test."""
    out, cur = [], []
    for p in line:
        if ok(p) and (not cur or math.dist(p, cur[-1]) < gap): cur.append(p)
        else:
            if len(cur) > 1: out.append(cur)
            cur = [p] if ok(p) else []
    return out + ([cur] if len(cur) > 1 else [])
def clip(line, other, d):
    """The pieces of a line that stay further than d from another line, cut exactly at that distance."""
    out, cur = [], []; far = lambda p: near(p, other) > d
    for a, b in zip(line, line[1:]):
        A, B = far(a), far(b)
        if A and not cur: cur = [a]
        if A != B:
            lo, hi = 0, 1
            for _ in range(18):
                t = (lo + hi) / 2
                if far((lerp(a[0], b[0], t), lerp(a[1], b[1], t))) == A: lo = t
                else: hi = t
            p = (lerp(a[0], b[0], lo if A else hi), lerp(a[1], b[1], lo if A else hi))
            if A: out.append(cur + [p]); cur = []
            else: cur = [p]
        if B: cur.append(b)
    return [q for q in out + [cur] if len(q) > 1]
def dale(p, lines, a=13, b=75):
    """0 on a road, 1 away from it: lets a road leave the map through the hills instead of under them."""
    k = max(0, min(1, (min(near(p, ln) for ln in lines) - a) / (b - a))); return k * k * (3 - 2 * k)
class Fronts:
    """Buildings shoulder to shoulder along a street. W = {model: (width, front, kind, roof height or None)}."""
    def __init__(self, P, W, roofs=(), y=.05): self.P, self.W, self.roofs, self.y, self.i = P, W, roofs, y, 0
    def row(self, line, off, start, names, gap=.4, test=None, end=1e9):
        d = start; s = 1 if off > 0 else -1; L = length(line)
        for m in names:
            if isinstance(m, (int, float)): d += m; continue
            w, f, kind, roof = self.W[m]; d += w / 2
            if d + w / 2 > min(L, end): break
            q, h = along(line, d); x, z = over(line, d, off + s * f)
            if not test or test(x, z): self.put(m, x, z, h + (90 if s > 0 else -90))
            d += w / 2 + gap
        return d
    def put(self, m, x, z, t, s=1):
        w, f, kind, roof = self.W[m]; self.P.put(m, x, z, t, self.y, s, kind=kind, solid=True)
        if roof and self.roofs:
            for r, dx, dz, dt in self.roofs[self.i % len(self.roofs)]:
                a = math.radians(t); self.P.put(r, x + (dx * math.cos(a) + dz * math.sin(a)) * s, z + (-dx * math.sin(a) + dz * math.cos(a)) * s, t + dt, self.y + roof * s, roof=True)
            self.i += 1
    def free(self, x, z, r): return not any(i.get("solid") and math.hypot(i["x"] - x, i["z"] - z) < r for i in self.P.items)
def push(P, line, need, apart=12, kinds=("house", "kiosk", "shop", "barn")):
    """Moves fixed houses and kiosks away from a route until a Kaiju fits; drops one that finds no free spot."""
    import world_routes as cr
    keep = []
    for i in P.items:
        if not i.get("solid") or i.get("kind") not in kinds: keep.append(i); continue
        one = type("One", (), dict(items=[i], sets=P.sets)); start = (i["x"], i["z"])
        for _ in range(40):
            o = cr.fixed(one)[0]; d, q = min((cr.gap(o, along(line, s)[0]), along(line, s)[0]) for s in range(0, int(length(line)) + 1, 3))
            if d >= need: break
            v = (i["x"] - q[0], i["z"] - q[1]); L = math.hypot(*v) or 1; i["x"] = round(i["x"] + v[0] / L, 2); i["z"] = round(i["z"] + v[1] / L, 2)
        moved = math.dist(start, (i["x"], i["z"])) > .5
        if moved and (d < need or any(j is not i and j.get("solid") and math.hypot(j["x"] - i["x"], j["z"] - i["z"]) < apart for j in P.items)): P.items = [j for j in P.items if j is not i]; print("dropped", i["m"], start)
        else: keep.append(i)
    P.items = keep
