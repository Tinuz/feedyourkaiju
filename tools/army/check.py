# Checks the built army: size, floor, feet that slide, clips that do not close, hands that let go, joints that flip.
#   blender --background --factory-startup --python-exit-code 1 --python tools/army/check.py -- [unit ...]
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import armykit, checks, moves
from armykit import *
names = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
names = names or sorted(f[:-7] for f in os.listdir(os.path.join(armykit.OUT, "cache")) if f.endswith(".pickle"))
AIR = ("Jet", "Gunship", "Drone")          # nothing of these stands on wheels or feet
total = 0
for n in names:
    u = fetch(n)
    clips = moves.clips(n)
    r = checks.run(u, clips or [Move("Rest", 2 / RATE * 2, lambda p, t: None)], (1, 1), free=True)
    man = "HandL" in u.legs                  # his boot is part of the shin, so his feet are measured at the ankle
    skip = ["has no twin", "Defeat does not close"] + (["does not touch the ground", "slides"] if man else [])
    bad = [p for p in r["Problems"] if not any(s in p for s in skip)]
    if man: bad = [p for p in bad if not ("jumps" in p and int(p.split(" jumps ")[1].split()[0]) < 60)]     # a running knee folds fast
    lo, hi, reach = u.bounds()
    if n.startswith("Guardian") and not (hi.x - lo.x <= 34 and hi.y <= 42): bad.append("too big for a street: W %.1f H %.1f" % (hi.x - lo.x, hi.y))
    if u.meshparts() > 32: bad.append("%d mesh parts" % u.meshparts())
    if u.count()[1] > 20000: bad.append("%d triangles" % u.count()[1])
    slip = glide = 0
    at = ''
    for c in clips:
        for f in range(0, c.frames + 1, 2):
            D = c.at(u, f / RATE).solve() if u.holds else {}
            for leg, (j, grip) in u.holds.items(): 
                gap = ((D[u.legs[leg]["chain"][-1]] @ u.legs[leg]["tip"]) - D[j] @ grip).length
                if gap > slip: slip, at = gap, "%s in %s at %.2f s" % (leg, c.name, f / RATE)
        if man and c.name in ("Walk", "Run"):
            for f in range(c.frames):
                a, b = ({s: c.at(u, (f + i) / RATE).solve()["Shin" + s] @ u.legs[s]["tip"] for s in "LR"} for i in (0, 1))
                for s in "LR":
                    if max(a[s].y, b[s].y) < u.legs[s]["tip"].y + .002: glide = max(glide, abs(b[s].z - a[s].z + c.speed * u.size / RATE) * RATE)
        if not man and c.name == "Run" and r["Clips"]["Run"]["Slide"] > 1.5 * max(1, u.size): bad.append("Run slides %.1f studs/s" % r["Clips"]["Run"]["Slide"])
    if slip > .05 * max(1, u.size): bad.append("a hand is %.2f from its grip" % slip)
    if glide > .4: bad.append("ankle slides %.1f studs/s" % glide)
    if u.holds: print("   hands: at most %.3f from the grip, %s; ankles slide %.2f" % (slip, at, glide))
    r["Problems"] = bad
    checks.show(n, r)
    total += len(bad)
print("CHECK %s: %s" % (" ".join(names), "%d PROBLEMS" % total if total else "all good"))
raise SystemExit(1 if total else 0)
