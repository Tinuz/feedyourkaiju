# Finds items that stand where they should not: plants and rocks on a road, on a bridge or pier, or inside a building,
# and street furniture inside a building. A plan calls tidy() as its last step; what is left is listed here to look at.
# --lanes lists what a Kaiju walks over on each route: everything taller than 2 studs in the lane of the widest body.
# python check_items.py [plan ...] [--lanes]
import importlib, json, math, os, sys
import world_routes as wr
from plankit import along, length, near
DECK = dict(StoneBridge=(-15, -19.5, 15, 19.5), Boardwalk=(-1.6, -2.4, 1.6, 2.4), PierDeck=(-7.5, -6, 7.5, 6), Dock=(-2.86, -2.77, 2.86, 2.77))
GREEN = ("Bush", "Flowers", "Tuft", "Boulder", "Rock", "Tree", "Pine", "Fern", "Reed", "Hedge", "Hay", "Corn", "Wheat")
LOOSE = GREEN + ("Table", "Parasol", "Chair")
def within(i, x, z, r, pad=0):
    a = math.radians(i["t"]); dx, dz = x - i["x"], z - i["z"]; k = i["s"]
    lx, lz = (dx * math.cos(a) - dz * math.sin(a)) / k, (dx * math.sin(a) + dz * math.cos(a)) / k
    return r[0] - pad < lx < r[2] + pad and r[1] - pad < lz < r[3] + pad
def misplaced(P):
    hard = [o for o in wr.fixed(P, True) if o[10] < 8 and o[11] > 2.5]; decks = [i for i in P.items if i["m"] in DECK]; found = []
    roads = [(l["line"], l["width"] / 2) for l in P.layers if l["kind"] == "road" and l["width"] >= 8 and not l.get("rise") and not l.get("off")]
    for i in P.items:
        if i.get("far") or i.get("roof") or i.get("solid") or i["m"] in DECK: continue
        x, z, why = i["x"], i["z"], None
        if i["m"].startswith(GREEN):
            if any(near((x, z), ln) < half - .6 for ln, half in roads): why = "on a road"
            elif any(within(d, x, z, DECK[d["m"]], .4) for d in decks): why = "on a deck"
        for m, ox, oz, c, s, k, x1, z1, x2, z2, lo, hi, _ in hard if not why else ():
            dx, dz = x - ox, z - oz; lx, lz = (dx * c - dz * s) / k, (dx * s + dz * c) / k
            if m != i["m"] and i["y"] < 2 and x1 + .8 < lx < x2 - .8 and z1 + .8 < lz < z2 - .8: why = "inside " + m; break
        if why: found.append((why, i))
    for m, ox, oz, c, s, k, x1, z1, x2, z2, lo, hi, _ in hard:
        a = [((x1 + .6 + (x2 - x1 - 1.2) * u / 6) * k, (z1 + .6 + (z2 - z1 - 1.2) * v / 6) * k) for u in range(7) for v in range(7)]; pts = [(ox + p * c + q * s, oz - p * s + q * c) for p, q in a]
        deep = max(half - near(p, ln) for ln, half in roads for p in pts) if roads else 0
        if deep > .5: found.append(("%.1f onto a road" % deep, dict(m=m, x=ox, z=oz, house=True)))
    return found
def through(P):
    """Cars and people whose path runs through something solid."""
    hard = [o for o in wr.fixed(P, True) if o[10] < 3 and o[11] > 1]; found = []
    for v in P.movers:
        if v["kind"] != "path" or v.get("y", 0) > 3 or v.get("y", 0) < -.5: continue
        L = length(v["pts"]); hit = {}
        for k in range(int(L / 2) + 1):
            q = along(v["pts"], k * 2)[0]
            for o in hard:
                if wr.gap(o, q) < .6: hit.setdefault((o[0], round(o[1]), round(o[2])), q)
        for o, q in hit.items(): found.append(("path through " + o[0], dict(m=v["m"], x=q[0], z=q[1])))
    return found
def tidy(P):
    """Drops loose plants, rocks and terrace furniture that stand in the way, and buildings that stand on a road."""
    bad = misplaced(P); drop = {id(i) for why, i in bad if i["m"].startswith(LOOSE)}; block = {(i["m"], i["x"], i["z"]) for why, i in bad if why.endswith("onto a road") and i.get("house")}
    P.items = [i for i in P.items if id(i) not in drop and (i["m"], i["x"], i["z"]) not in block]
WIDEST = 14.15                                       # half the width of an Evolved, KAIJU_SCALE.md
def foot(q, line):
    """Distance from q to a line, the distance along it, the nearest point and which side q is on (+1 = right)."""
    best, d = None, 0
    for a, b in zip(line, line[1:]):
        L = math.dist(a, b)
        if not L: continue
        t = max(0, min(1, ((q[0] - a[0]) * (b[0] - a[0]) + (q[1] - a[1]) * (b[1] - a[1])) / L / L)); p = (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t); e = math.dist(q, p)
        if not best or e < best[0]: best = (e, d + t * L, p, 1 if (b[0] - a[0]) * (q[1] - a[1]) - (b[1] - a[1]) * (q[0] - a[0]) >= 0 else -1, ((b[0] - a[0]) / L, (b[1] - a[1]) / L))
        d += L
    return best
def route(P, name): return next(r["line"] for r in P.routes if r["name"] == name)
def aside(P, name, models, keep):
    """Moves things that stand in the middle of a route to its edge."""
    line = route(P, name)
    for i in P.items:
        if not i["m"].startswith(models): continue
        e, d, p, side, (u, v) = foot((i["x"], i["z"]), line)
        if e < keep and 1 < d < length(line) - 1: i["x"], i["z"] = p[0] - v * side * keep, p[1] + u * side * keep
def clear(P, name, models, keep):
    """Drops things whose middle stands closer than keep to the middle of a route."""
    line = route(P, name); P.items = [i for i in P.items if not (i["m"].startswith(models) and foot((i["x"], i["z"]), line)[0] < keep)]
def lanes(P):
    """Per route: what stands in the lane of the widest body, as {model: [distance from the middle, ...]}."""
    M = {}; out = {}
    for n in ["common"] + P.sets: M.update(json.load(open(os.path.join(wr.UP, n + ".json")))["models"])
    for r in P.routes:
        c = out[r["name"]] = {}
        for i in P.items + [m for m in P.movers if "x" in m]:
            if i["m"] not in M: continue
            ps, s, y = M[i["m"]]["parts"], i.get("s", 1), i.get("y", 0); lo = [min(p["center"][k] - p["size"][k] / 2 for p in ps) * s for k in range(3)]; hi = [max(p["center"][k] + p["size"][k] / 2 for p in ps) * s for k in range(3)]
            if y + hi[1] < 2 or y + lo[1] > 50 or foot((i["x"], i["z"]), r["line"])[0] > WIDEST + math.hypot(hi[0] - lo[0], hi[2] - lo[2]): continue
            a = math.radians(i.get("t", 0)); n, m = max(2, int((hi[0] - lo[0]) / 3)), max(2, int((hi[2] - lo[2]) / 3)); e = 99
            for p in range(n + 1):
                for q in range(m + 1):
                    x, z = lo[0] + (hi[0] - lo[0]) * p / n, lo[2] + (hi[2] - lo[2]) * q / m; e = min(e, foot((i["x"] + x * math.cos(a) + z * math.sin(a), i["z"] - x * math.sin(a) + z * math.cos(a)), r["line"])[0])
            if e < WIDEST: c.setdefault(i["m"], []).append(round(e, 1))
    return out
if __name__ == "__main__":
    total = 0
    for which in [a for a in sys.argv[1:] if a[0] != "-"] or ["harborfields", "willow", "palmshore", "ironhaven", "novaprime"]:
        P = importlib.import_module("plan_" + which).PLAN; found = misplaced(P) + through(P); total += len(found); print("==", P.id, len(found))
        for why, i in found: print("   %-22s %-14s at %7.1f %7.1f" % (why, i["m"], i["x"], i["z"]))
        if "--lanes" in sys.argv:
            for name, c in lanes(P).items(): print("   lane of", name + ":", ", ".join("%d %s from %.1f" % (len(v), m, min(v)) for m, v in sorted(c.items(), key=lambda k: min(k[1]))) or "empty")
    print("TO LOOK AT", total)
