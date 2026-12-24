# The ground that carries the player: boxes under everything that is flat enough, walls where hills begin or the map ends.
# `python floors.py` looks for places where a floor ends on dry ground, in the exported plans.
import importlib, math, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from plankit import inside, near


def dry(P):
    """A test for ground that no water covers: a sea has an area, a river a line and a width."""
    h = next(l for l in P.layers if l["kind"] == "land").get("height") or (lambda x, z: 0)
    seas = [l for l in P.layers if l["kind"] == "sea"]; rivers = [l for l in P.layers if l.get("mesh") == "Water" and l.get("width", 0) > 4]
    def test(x, z):
        y = h(x, z)
        return not any(y < l["y"] and inside((x, z), l["area"]) for l in seas) and not any(y < l["y"] and near((x, z), l["line"]) < l["width"] / 2 for l in rivers)
    return test


def floor(P, cell=10, n=4):
    """The land mesh itself is only for the eye: its collision shape is studs off. Water carries nobody: a swimmer drops
    and starts again."""
    land = next(l for l in P.layers if l["kind"] == "land"); a = land["area"]; h = land.get("height") or (lambda x, z: 0); on = dry(P)
    xs, zs = [p[0] for p in a], [p[1] for p in a]; nx, nz = math.ceil((max(xs) - min(xs)) / cell), math.ceil((max(zs) - min(zs)) / cell)
    X, Z = lambda i: min(xs) + i * cell, lambda j: min(zs) + j * cell; hs = {}; grid = {}
    def at(i, j):                                  # half cells
        if (i, j) not in hs: p = (min(xs) + i * cell / 2, min(zs) + j * cell / 2); hs[i, j] = h(*p) if inside(p, a) else None
        return hs[i, j]
    fine = {}                                      # slopes, dips and shores in quarter cells, half a stud per step
    for i in range(nx):
        for j in range(nz):
            v = [at(2 * i + p, 2 * j + q) for p in (0, 1, 2) for q in (0, 1, 2)]; known = [q for q in v if q is not None]
            if not known: grid[i, j] = None; continue
            if None not in v and min(v) > -.35 and max(v) < .6: grid[i, j] = 0; continue
            if max(known) > .6: grid[i, j] = "hill"; continue
            here = {}
            for p in range(n):
                for q in range(n):
                    c = (X(i) + (p + .5) * cell / n, Z(j) + (q + .5) * cell / n); y = h(*c)
                    if inside(c, a) and on(*c): here[i * n + p, j * n + q] = min(0, round(y * 2) / 2)
            fine.update(here); grid[i, j] = "slope" if here else "water"
    def merged(cells):                             # cells to as few rectangles as a greedy pass gives
        out, left = [], set(cells)
        for i, j in sorted(cells, key=lambda c: (c[1], c[0])):
            if (i, j) not in left: continue
            w = d = 1
            while (i + w, j) in left: w += 1
            while all((i + k, j + d) in left for k in range(w)): d += 1
            left -= {(i + k, j + m) for k in range(w) for m in range(d)}; out.append((i, j, i + w, j + d))
        return out
    flat = {c for c, v in grid.items() if v == 0 or v == "slope"}
    floors = [[X(q[0]), Z(q[1]), X(q[2]), Z(q[3]), 0] for q in merged([c for c, v in grid.items() if v == 0])]
    for lv in sorted(set(fine.values())):
        floors += [[X(q[0] / n), Z(q[1] / n), X(q[2] / n), Z(q[3] / n), lv] for q in merged([c for c, v in fine.items() if v == lv])]
    walls = []
    for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        side = sorted(((i, j) for i, j in flat if grid.get((i + di, j + dj)) == "hill"), key=lambda c: (c[0], c[1]) if di else (c[1], c[0])); run = []
        for c in side + [None]:
            if run and (c is None or (c[0], c[1] - 1) != run[-1] and di or c is not None and dj and (c[0] - 1, c[1]) != run[-1]):
                p, q = run[0], run[-1]
                walls.append([X(p[0] + (di > 0)), Z(p[1]), X(p[0] + (di > 0)), Z(q[1] + 1)] if di else [X(p[0]), Z(p[1] + (dj > 0)), X(q[0] + 1), Z(p[1] + (dj > 0))]); run = []
            if c: run.append(c)
    # Where the map is cut off the land seems to go on: a wall there. A coast stays open.
    coast = [c for l in P.layers if l["kind"] == "sea" for c in l.get("coast") or []]
    for p, q in zip(a, a[1:] + a[:1]):
        if math.dist(p, q) < 100 or any(math.dist(p, c[0]) < 2 and math.dist(q, c[-1]) < 2 or math.dist(q, c[0]) < 2 and math.dist(p, c[-1]) < 2 for c in coast): continue
        for k, lo, hi in ((0, min(xs), max(xs)), (1, min(zs), max(zs))):
            if abs(p[k] - q[k]) > .15 * math.dist(p, q): continue
            low = abs(p[k] - lo) < abs(p[k] - hi); v = max(p[k], q[k]) + cell + 2 if low else min(p[k], q[k]) - cell - 2
            s, e = sorted((p[1 - k], q[1 - k])); walls.append([v, s, v, e] if k == 0 else [s, v, e, v])
    return floors, walls


def check(P, plan):
    """Where a floor ends and nothing stops the player, although the ground beside it is dry."""
    t = open(plan, encoding="utf-8").read()
    read = lambda k: [tuple(map(float, q.split(","))) for q in re.findall(r"\{([-\d.,]+)\}", re.search(r"%s = \{(.*)\},\n" % k, t).group(1))]
    F, E = read("Floor"), read("Edge"); on = dry(P); land = next(l for l in P.layers if l["kind"] == "land")["area"]; bad = []; ends = 0
    cells = {}
    for f in F:
        for i in range(int(f[0] // 40), int(f[2] // 40) + 1):
            for j in range(int(f[1] // 40), int(f[3] // 40) + 1): cells.setdefault((i, j), []).append(f)
    carried = lambda x, z: any(f[0] <= x <= f[2] and f[1] <= z <= f[3] for f in cells.get((x // 40, z // 40), ()))
    fine = lambda a, b: [a + .6 + k * 2.4 for k in range(int((b - a - .6) / 2.4) + 1)]
    for x1, z1, x2, z2, lv in F:
        for x, z in [(x, z) for x in fine(x1, x2) for z in (z1 - 1.2, z2 + 1.2)] + [(x, z) for z in fine(z1, z2) for x in (x1 - 1.2, x2 + 1.2)]:
            if carried(x, z) or any(e[0] - 1.8 <= x <= e[2] + 1.8 and e[1] - 1.8 <= z <= e[3] + 1.8 for e in E): continue
            ends += 1
            if inside((x, z), land) and on(x, z): bad.append((round(x), round(z)))
    return len(F), ends, bad


def lanes(P, plan, half=14.15):
    """Per route: invisible walls inside the lane of the widest body, and stretches without a floor (a bridge has its own)."""
    t = open(plan, encoding="utf-8").read()
    read = lambda k: [tuple(map(float, q.split(","))) for q in re.findall(r"\{([-\d.,]+)\}", re.search(r"%s = \{(.*)\},\n" % k, t).group(1))]
    F, E = read("Floor"), read("Edge"); out = []
    for r in P.routes:
        pts = r["line"]; walls = {}; bare = []
        for a, b in zip(pts, pts[1:]):
            m = max(1, int(math.dist(a, b) / 2))
            for k in range(m + 1):
                x, z = a[0] + (b[0] - a[0]) * k / m, a[1] + (b[1] - a[1]) * k / m
                for e in E:
                    d = math.hypot(max(e[0] - x, 0, x - e[2]), max(e[1] - z, 0, z - e[3]))
                    if d < half and d < walls.get(e, 99): walls[e] = d
                if not any(f[0] <= x <= f[2] and f[1] <= z <= f[3] for f in F): bare.append((round(x), round(z)))
        out.append((r["name"], sorted((round(d, 1), e) for e, d in walls.items()), bare))
    return out


if __name__ == "__main__":
    for name, which in (("Village", "harborfields"), ("Town", "willow"), ("Palmshore", "palmshore"), ("Ironhaven", "ironhaven"), ("NovaPrime", "novaprime")):
        P = importlib.import_module("plan_" + which).PLAN; land = next(l for l in P.layers if l["kind"] == "land")["area"]
        count, ends, bad = check(P, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "worlds", "src", "build", "Plans", name + ".luau"))
        on = dry(P); shore = lambda x, z: any(not on(x + p, z + q) or not inside((x + p, z + q), land) for p in (-2, 0, 2) for q in (-2, 0, 2))
        far = [b for b in bad if not shore(*b)]
        print("%-10s %4d floors, %4d places where one ends, %3d of them beside a strip of dry shore, %d holes %s" % (name, count, ends, len(bad), len(far), far[:12]))
        for route, walls, bare in lanes(P, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "worlds", "src", "build", "Plans", name + ".luau")):
            print("   %-18s walls in the lane %s, no floor at %s" % (route, walls[:5] or "none", ("%d points %s to %s" % (len(bare), bare[0], bare[-1])) if bare else "none"))
