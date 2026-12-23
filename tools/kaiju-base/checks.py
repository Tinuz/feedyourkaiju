# Measures a base model the way KAIJU_SCALE.md chapter 5 asks: rest sizes, the room it takes while it moves, and
# whether its feet stay where they stand. Sizes in studs of the model itself; Scale turns them into game sizes.
from kaijukit import *

LIMITS = {"Height": (12, 42), "Width": (8, 30), "Length": (16, 60)}


def outside(h, w, l):
    out = ["%s %.1f outside %d-%d" % (n, v, *LIMITS[n]) for n, v in (("Height", h), ("Width", w), ("Length", l)) if not LIMITS[n][0] <= v <= LIMITS[n][1]]
    if h < 15 and l < 32:
        out.append("Presence: H %.1f and L %.1f" % (h, l))
    return out


def feet(body):
    """Points of every foot that touch the ground in the rest pose."""
    out = {}
    for name, leg in body.legs.items():
        joint = leg["chain"][-1]
        pts = [p for (j, _, _), tris in body.tris.items() if j == joint for t in tris for p in t]
        out[name] = (joint, [p for p in pts if p.y < .12])
    return out


def run(body, clips, scale, free=False):
    """free: a hatchling never leaves the island, so the limits for a deployed Kaiju do not count."""
    lo, hi, reach = body.bounds()
    rest = (hi.y, hi.x - lo.x, hi.z - lo.z)
    parts, tris = body.count()
    out = {"Rest": [round(v, 2) for v in rest], "Floor": round(lo.y, 3), "Parts": parts, "Triangles": tris, "Joints": len(body.joints), "Turn": 0, "Clips": {}, "Problems": []}
    bad = out["Problems"]
    for label, f in zip(("first", "full"), scale):
        out[label] = [round(v * f, 1) for v in rest]
        bad += [] if free else ["%s: %s" % (label, m) for m in outside(*[v * f for v in rest])]
    if abs(lo.y) > .03:
        bad.append("floor at %.3f" % lo.y)
    for side in ("L", "R"):
        for (j, r, e) in body.tris:
            twin = j[:-1] + ("R" if side == "L" else "L")
            if j.endswith(side) and twin in body.joints and (twin, r, e) not in body.tris:
                bad.append("%s %s has no twin" % (j, r))
    ground = feet(body)
    for name, (joint, pts) in ground.items():
        if not pts:
            bad.append("leg %s does not touch the ground" % name)
    for clip in clips:
        lo, hi = V((1e9,) * 3), V((-1e9,) * 3)
        turn = 0
        slide, low, where, before, jump, jumps, old = 0, 0, "", {}, 0, "", None
        for f in range(clip.frames + 1):
            D = clip.at(body, f / RATE).solve()
            a, b, r = body.bounds(D)
            for i in range(3):
                lo[i], hi[i] = min(lo[i], a[i]), max(hi[i], b[i])
            turn = max(turn, r)
            now = {j: m.to_quaternion() for j, m in clip.at(body, f / RATE).locals(D).items()}
            for j in now if old else ():
                # A blow is fast, but a joint that turns this far between two pictures has flipped over.
                angle = math.degrees(2 * math.acos(min(1, abs(now[j].dot(old[j])))))
                if angle > jump:
                    jump, jumps = angle, "%s at %.2f s" % (j, f / RATE)
            old = now
            if a.y < low:
                low, where = a.y, "%s at %.2f s" % (body.lowest, f / RATE)
            for name, (joint, pts) in ground.items():
                now = [D[joint] @ p for p in pts]
                was = before.get(name)
                if was:
                    for p, q in zip(was, now):
                        if p.y < .04 and q.y < .04:     # on the ground in both moments
                            slide = max(slide, math.hypot(q.x - p.x, q.z - p.z + clip.speed * body.size / RATE) * RATE)
                before[name] = now
        gap = 0
        first, last = clip.at(body, 0).solve(), clip.at(body, clip.length).solve()
        for j in first:
            gap = max(gap, max(abs(first[j][i][k] - last[j][i][k]) for i in range(3) for k in range(4)))
        rest_gap = max(abs(last[j][i][k] - (i == k)) for j in last for i in range(3) for k in range(4)) if not clip.loop else 0
        out["Clips"][clip.name] = {"Width": round(hi.x - lo.x, 1), "Height": round(hi.y, 1), "Front": round(hi.z, 1), "Rear": round(-lo.z, 1), "Turn": round(turn, 1),
                                   "Floor": round(low, 2), "Slide": round(slide, 2), "Gap": round(gap, 4), "Jump": round(jump, 1), "Length": clip.length, "Speed": round(clip.speed, 1), "Hit": clip.hit}
        if gap > .01:
            bad.append("%s does not close: %.3f" % (clip.name, gap))
        if jump > 45:
            bad.append("%s jumps %.0f degrees: %s" % (clip.name, jump, jumps))
        if low < -.35:
            bad.append("%s goes %.2f through the ground: %s" % (clip.name, low, where))
        if clip.name == "Walk" and slide > 1.5 * max(1, body.size):
            bad.append("Walk slides %.1f studs/s" % slide)
        if clip.name == "Idle" and slide > .8:
            bad.append("Idle slides %.1f studs/s" % slide)
    out["Turn"] = max(c["Turn"] for c in out["Clips"].values())
    return out


def show(name, r):
    print("%-14s H %.1f W %.1f L %.1f | first %s full %s | parts %d tris %d joints %d" % (name, *r["Rest"], r["first"], r["full"], r["Parts"], r["Triangles"], r["Joints"]))
    for n, c in r["Clips"].items():
        print("   %-7s W %.1f H %.1f front %.1f rear %.1f turn %.1f floor %.2f slide %.2f gap %.4f jump %.0f speed %.1f" % (n, c["Width"], c["Height"], c["Front"], c["Rear"], c["Turn"], c["Floor"], c["Slide"], c["Gap"], c["Jump"], c["Speed"]))
    for p in r["Problems"]:
        print("   PROBLEM", p)
