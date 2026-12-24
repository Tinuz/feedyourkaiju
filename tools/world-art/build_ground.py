# Builds the ground of one world from its plan: land with hills, water, roads, pavements, markings.
# blender -b --factory-startup --python build_ground.py -- <plan>
import os, sys, math, random, importlib
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from worldkit import *
import plankit as pk
from mathutils import geometry
which = sys.argv[sys.argv.index("--") + 1]; sys.argv = sys.argv[:sys.argv.index("--") + 1]
P = importlib.import_module("plan_" + which).PLAN
S = Set("ground_" + which)

def triangles(points, outline):
    v = [Vector(p) for p in outline] + [Vector(p) for p in points]; n = len(outline)
    r = geometry.delaunay_2d_cdt(v, [], [list(range(n))], 1, .01)
    return r[0], r[2]
def grid(outline, step, rng, jitter=.34, dense=None):
    xs, zs = [p[0] for p in outline], [p[1] for p in outline]; pts = []
    x = min(xs)
    while x < max(xs):
        z = min(zs)
        while z < max(zs):
            d = step
            p = (x + rng.uniform(-jitter, jitter) * d, z + rng.uniform(-jitter, jitter) * d)
            if pk.inside(p, outline) and pk.near(p, outline + outline[:1]) > step * .35 and (dense is None or dense(*p)): pts.append(p)
            z += d
        x += step
    return pts

def build(s, layers):
    rng = s.rng
    for L in layers:
        k, y = L["kind"], L.get("y", 0)
        col = L.get("color")
        if k == "land":                              # terrain sheet with a skirt
            out = L["area"]; h = L.get("height") or (lambda x, z: y)
            pts = grid(out, L.get("step", 12), rng, dense=L.get("dense"))
            if L.get("fine"): pts += [p for p in grid(L["fine"], L.get("fstep", 7), rng) if pk.inside(p, out)]
            pts += [p for p in L.get("extra", ()) if pk.inside(p, out)]
            vs, fs = triangles(pts, out)
            faces = [[(vs[i].x, h(vs[i].x, vs[i].y), vs[i].y) for i in f] for f in fs]
            tone = L["tone"]
            s.sheet(faces, lambda n, c: tone(n, c, rng))
            if L.get("skirt"):
                lo, sc = L["skirt"]
                for a, b in zip(out, out[1:] + out[:1]):
                    ya, yb = h(*a), h(*b)
                    if ya - lo < .2 and yb - lo < .2: continue
                    m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2); n = (b[1] - a[1], -(b[0] - a[0])); L2 = math.hypot(*n) or 1
                    if pk.inside((m[0] + n[0] / L2, m[1] + n[1] / L2), out): n = (-n[0], -n[1])
                    s.faces([[(a[0], ya, a[1]), (b[0], yb, b[1]), (b[0] + n[0] / L2 * L.get("lean", 0), lo, b[1] + n[1] / L2 * L.get("lean", 0)), (a[0] + n[0] / L2 * L.get("lean", 0), lo, a[1] + n[1] / L2 * L.get("lean", 0))]], pick(rng, *sc), (n[0], .1, n[1]))
        elif k == "area":                            # flat patch, optionally raised with a rim
            out, h = L["area"], L.get("rise", 0)
            if L.get("step"):
                vs, fs = triangles(grid(out, L["step"], rng), out); tr = [[(vs[i].x, y + h, vs[i].y) for i in f] for f in fs]
            else:
                tr = [[(out[i][0], y + h, out[i][1]) for i in t] for t in geometry.tessellate_polygon([[Vector((p[0], p[1], 0)) for p in out]])]
            s.sheet(tr, (lambda n, c: pick(rng, *col)) if isinstance(col, tuple) else col)
            if h: rim(s, out, y, y + h, L.get("edge", col[0] if isinstance(col, tuple) else col))
        elif k == "tiles":                            # paving in slabs inside a polygon
            out, st = L["area"], L["size"]; xs, zs = [p[0] for p in out], [p[1] for p in out]; h = y + L.get("rise", 0); q = []
            for i in range(math.ceil((max(xs) - min(xs)) / st)):
                for j in range(math.ceil((max(zs) - min(zs)) / st)):
                    x, z = min(xs) + i * st, min(zs) + j * st
                    if pk.inside((x + st / 2, z + st / 2), out): q.append([(x, h, z), (x + st, h, z), (x + st, h, z + st), (x, h, z + st)])
            s.faces(q, lambda n, c: pick(rng, *col), (0, 1, 0))
        elif k == "road":                            # ribbon along a line
            line, w = L["line"], L["width"] / 2; j = L.get("rough", 0); off = L.get("off", 0); h = y + L.get("rise", 0)
            c = pk.offset(line, off) if off else line
            a = pk.offset(c, -w); b = pk.offset(c, w)
            if j:
                a = [(p[0] + rng.uniform(-j, j), p[1] + rng.uniform(-j, j)) for p in a]; b = [(p[0] + rng.uniform(-j, j), p[1] + rng.uniform(-j, j)) for p in b]
            q, n = [], L.get("lanes", 1)
            for i in range(len(c) - 1):
                for m in range(n):
                    f = lambda p, r, t: (pk.lerp(p[0], r[0], t), h, pk.lerp(p[1], r[1], t))
                    q.append([f(a[i], b[i], m / n), f(a[i], b[i], (m + 1) / n), f(a[i + 1], b[i + 1], (m + 1) / n), f(a[i + 1], b[i + 1], m / n)])
            s.faces(q, (lambda n, c: pick(rng, *col)) if isinstance(col, tuple) else col, (0, 1, 0))
            if L.get("rise"):
                e = L.get("edge", "Curb")
                for ln, sg in ((a, -1), (b, 1)):
                    for i in range(len(c) - 1):
                        p, r = ln[i], ln[i + 1]; o = b[i] if sg < 0 else a[i]
                        s.faces([[(p[0], y - .1, p[1]), (r[0], y - .1, r[1]), (r[0], h, r[1]), (p[0], h, p[1])]], e, (p[0] - o[0], 0, p[1] - o[1]))
        elif k == "dashes":
            line, d, on, gap = pk.offset(L["line"], L.get("off", 0)) if L.get("off") else L["line"], L.get("start", 2), L.get("on", 3), L.get("gap", 4); T = pk.length(line); w = L.get("width", .3) / 2; q = []
            while d + on < T - L.get("end", 0):
                p, t = pk.along(line, d); r, u = pk.along(line, d + on); a = math.radians(t); x, z = math.cos(a) * w, -math.sin(a) * w
                q.append([(p[0] - x, y, p[1] - z), (p[0] + x, y, p[1] + z), (r[0] + x, y, r[1] + z), (r[0] - x, y, r[1] - z)]); d += on + gap
            s.faces(q, col, (0, 1, 0))
        elif k == "zebra":
            x, z, t, w, n = L["x"], L["z"], L["turn"], L["width"], L.get("bars", 8)
            with s.at(x, y, z, t): s.faces([[(-w / 2 + w * (i + .22) / n, 0, -1.7), (-w / 2 + w * (i + .78) / n, 0, -1.7), (-w / 2 + w * (i + .78) / n, 0, 1.7), (-w / 2 + w * (i + .22) / n, 0, 1.7)] for i in range(n)], col or "White", (0, 1, 0))
        elif k == "sea":                             # large facets, lighter near the coast
            out = L["area"]; coast = L["coast"]; vs, fs = triangles(grid(out, L.get("step", 40), rng) + [p for p in grid(L["near"], L.get("nstep", 14), rng) if pk.inside(p, out)], out)
            def shade(n, c):
                d = min(pk.near((c.x, c.z), ln) for ln in coast)
                sh = L["shades"]
                for lim, names in sh:
                    if d < lim * rng.uniform(.8, 1.2): return pick(rng, *names)
                return pick(rng, *sh[-1][1])
            s.sheet([[(vs[i].x, y, vs[i].y) for i in f] for f in fs], shade)
        elif k == "foam":
            for ln in L["lines"]:
                a, b = pk.offset(ln, L.get("off", 1.2)), pk.offset(ln, L.get("off", 1.2) + L.get("width", 1.4))
                for i in range(len(ln) - 1):
                    if rng.random() < L.get("skip", .16): continue
                    j = lambda p: (p[0] + rng.uniform(-.5, .5), y, p[1] + rng.uniform(-.5, .5))
                    s.faces([[j(a[i]), j(a[i + 1]), j(b[i + 1]), j(b[i])]], "Foam", (0, 1, 0))

def rim(s, out, lo, hi, color):
    for a, b in zip(out, out[1:] + out[:1]):
        m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2); n = (b[1] - a[1], -(b[0] - a[0])); q = math.hypot(*n) or 1
        if pk.inside((m[0] + n[0] / q * .05, m[1] + n[1] / q * .05), out): n = (-n[0], -n[1])
        s.faces([[(a[0], lo, a[1]), (b[0], lo, b[1]), (b[0], hi, b[1]), (a[0], hi, a[1])]], color, (n[0], 0, n[1]))

groups = {}
for l in P.layers: groups.setdefault(l.get("mesh", "Ground"), []).append(l)
for i, (g, ls) in enumerate(groups.items()):
    S.model(P.id + g, 100 + i)(lambda s, ls=ls: build(s, ls))
S.export()
