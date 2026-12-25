# Checks every route and square against the test bodies S2, S3 and S4 of KAIJU_SCALE.md.
# Only fixed parts count: buildings, piers, tracks, walls. Trees, lamps, kiosks, cars and people may be pushed over.
# Main routes: at least 1.5 x the widest body (45) everywhere. Side routes (small=True): wide enough for every body.
# Nothing may hang lower than 50 above a route, the height of the entry gate.
# python world_routes.py [plan ...] [--profile]
import json, math, sys, importlib, os
from plankit import length, along
UP = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "upload", "worlds")
BODY = dict(tall=(18, 42, 30), long=(22, 20, 56), broad=(30, 28, 40))      # width, height, length
# Models that only stand on their feet: boxes (x1, z1, x2, z2) up to the given height. The rest hangs overhead.
FOOT = dict(RingHigh=[(-6.4, -6.4, 6.4, 6.4)], RingMid=[(-6.4, -6.4, 6.4, 6.4)], RingLow=[(-6.4, -6.4, 6.4, 6.4)], MonoPierHigh=[(-5.4, -4.4, 5.4, 4.4)], MonoPierLow=[(-5.4, -4.4, 5.4, 4.4)], Crane=[(-11.6, -21.8, 11.6, 1.8)])
FIXED = ("pier", "viaduct", "track", "tower", "bridge", "wall")
def fixed(P, kiosks=False):
    """[(name, x, z, cos, sin, scale, x1, z1, x2, z2, bottom, top, item)] for every fixed item."""
    M = {}
    for n in ["common"] + P.sets: M.update(json.load(open(os.path.join(UP, n + ".json")))["models"])
    out = []
    for i in P.items:
        m = M[i["m"]]; kind = i.get("kind") or m.get("kind")
        if i.get("roof") or i.get("far") or (kind == "kiosk" and not kiosks) or not (i.get("solid") or kind in FIXED): continue
        lo = [min(p["center"][k] - p["size"][k] / 2 for p in m["parts"]) for k in range(3)]; hi = [max(p["center"][k] + p["size"][k] / 2 for p in m["parts"]) for k in range(3)]
        if i["m"] == "ViaSpan": lo[1] = 52.4
        a = math.radians(i["t"])
        for b in FOOT.get(i["m"], [(lo[0], lo[2], hi[0], hi[2])]): out.append((i["m"], i["x"], i["z"], math.cos(a), math.sin(a), i["s"], *b, i["y"] + lo[1] * i["s"], i["y"] + hi[1] * i["s"], i))
    return out
def gap(o, q):
    m, x, z, c, s, k, x1, z1, x2, z2 = o[:10]; dx, dz = q[0] - x, q[1] - z; lx, lz = (dx * c - dz * s) / k, (dx * s + dz * c) / k
    return math.hypot(max(x1 - lx, 0, lx - x2), max(z1 - lz, 0, lz - z2)) * k
if __name__ == "__main__":
    bad = 0; names = [a for a in sys.argv[1:] if a[0] != "-"]
    for which in names or ["harborfields", "willow", "palmshore", "ironhaven", "novaprime"]:
        P = importlib.import_module("plan_" + which).PLAN; hard = fixed(P); print("==", P.id, len(hard), "fixed objects")
        for r in P.routes:
            ln = r["line"]; pts = [along(ln, d)[0] for d in range(0, int(length(ln)) + 1, 4)]; low = [o for o in hard if o[10] < 50]; res = []
            for q in pts: o = min(low, key=lambda o: gap(o, q)); res.append((round(gap(o, q), 1), o[0], (round(q[0]), round(q[1]))))
            w = min(res); fit = [b for b, v in BODY.items() if w[0] >= v[0] / 2 + .5]; small = r.get("small"); ok = len(fit) == 3 and (small or w[0] >= 22.5); bad += not ok
            over = [o[10] for o in hard if o[10] >= 50 and min(gap(o, q) for q in pts) < r["width"] / 2]
            print("  %-20s free %5.1f each side at %s near %s  fits %s %s%s" % (r["name"], w[0], w[2], w[1], fit, "ok" if ok else "TOO NARROW", "  overhead from %.1f" % min(over) if over else ""))
            if "--profile" in sys.argv: print("     ", " ".join("%s:%.0f%s" % (str(q).replace(" ", ""), g, m[:8]) for g, m, q in res[::2] if g < 24))
        x, z, R = P.square; hit = sorted((round(gap(o, (x, z)), 1), o[0]) for o in hard if o[10] < 50)[:2]; ok = hit[0][0] >= min(50, R); bad += not ok
        print("  square               radius %d, first fixed object at %s %s" % (R, hit, "ok" if ok else "BLOCKED"))
    print("PROBLEMS", bad); sys.exit(bad > 0)
