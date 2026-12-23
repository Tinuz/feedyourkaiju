# Measures how close the fixed routes in src/client/Island/Routes.luau come to the four islands and the far rocks.
# Every plot-local route is checked from all four slots, the drone's way to the city from each slot separately.
#   python tools/facility-art/check_routes.py
# Boats need 6 studs of open water on both sides, flyers 3 studs of air. Buildings of a module are not in here:
# their free space is noted in design/P-D04/FACILITY.md.
import json, math, re, struct, sys
from pathlib import Path
sys.argv = sys.argv[:1]
text = Path("src/client/Island/Routes.luau").read_text(encoding="utf-8")
routes = {}
for name, body in re.findall(r"(\w+) = \{(\{-?\d.*?\})\},?\n", text, re.S):
    routes[name] = [tuple(map(float, p)) for p in re.findall(r"\{(-?[\d.]+), (-?[\d.]+), (-?[\d.]+)\}", body)]
source = Path("tools/facility-art/compose_island.py").read_text(encoding="utf-8")
scope = {}
exec(source[:source.index("Island, ")], scope)
MESH = scope["MESH"]
places = json.load(open("src/shared/Archipelago.json"))
scenery = json.load(open("src/server/Facility/Scenery.json"))
RING, COASTS = places["Ring"], ["Peaks", "Bay", "Falls", "Arch"]
D = RING / math.sqrt(2)
# x, z and turn of every slot, as in Layout.slot: the jetty side looks at the middle of the lagoon.
SLOTS = [(-D, -D, 45), (D, -D, -45), (-D, D, 135), (D, D, -135)]
def world(slot, p):
    x, z, turn = slot
    c, n = math.cos(math.radians(turn)), math.sin(math.radians(turn))
    return (x + p[0] * c + p[2] * n, p[1], z - p[0] * n + p[2] * c)
points = []
def add(e, slot=None):
    name, x, y, z, turn, s = e
    if name in ("Shallows", "LavaCore") or name.startswith("City"): return
    s = s if isinstance(s, list) else [s] * 3
    c, n = math.cos(math.radians(turn)), math.sin(math.radians(turn))
    for part in ([name + "Trunk", name + "Crown"] if name in ("Palm", "PalmLean") else ["RockC" if name == "Dune" else name]):
        for tri in MESH[part]:
            w = [(x + p[0] * s[0] * c + p[2] * s[2] * n, y + p[1] * s[1], z - p[0] * s[0] * n + p[2] * s[2] * c) for p in tri]
            if slot: w = [world(slot, p) for p in w]
            size = max(math.dist(w[0], w[1]), math.dist(w[1], w[2]), math.dist(w[2], w[0]))
            k = max(1, min(12, int(size / 2.5)))
            for i in range(k + 1):
                for j in range(k + 1 - i):
                    a, b = i / k, j / k
                    points.append((name, *(w[0][m] + (w[1][m] - w[0][m]) * a + (w[2][m] - w[0][m]) * b for m in range(3))))
for e in places["Far"]: add(e)
for slot, coast in zip(SLOTS, COASTS):
    for e in scenery["Island"] + scenery[coast] + [["DronePad", 38, 6.9, -48, 0, .62], ["Dock", 7, -1.2, 52.5, -90, 1], ["Quay", 0, 0, 0, 0, 1]]: add(e, slot)
# The Titan on guard at full size, as boxes around its body parts in every pose: x, y, z from and to, measured in
# Studio from the spot in Layout.Guard with its turn of 32 degrees. Measure again when the pose or the turn changes.
GUARD = {
    "ArmL": (-14, 6.1, -1.5, 3.7, 28.5, 25.6),
    "Head": (-8.1, 26.6, -8.3, 16.4, 47.2, 19.1),
    "Tail": (-23.9, -0.2, -34.5, 13.7, 17.6, 3),
    "Chest": (-15.4, 9.7, -16.6, 12.8, 35.4, 12.4),
    "ArmR": (0, 5.8, -9.5, 23.8, 28.3, 8.4),
    "Base": (-9.4, 0.3, -8.4, 11, 15.7, 9.8),
    "Neck": (-9.3, 22.2, -12.1, 8.8, 37.4, 10.9),
}
at = re.search(r"Guard = CFrame\.new\((.*?)\) \* CFrame\.Angles\(0, math\.rad\(32\)", Path("src/shared/Layout.luau").read_text(encoding="utf-8"))
at = [float(k) for k in at.group(1).split(",")]
def span(a, b):
    n = max(1, math.ceil((b - a) / 2.5))
    return [a + (b - a) * i / n for i in range(n + 1)]
for slot in SLOTS:
    for part, b in GUARD.items():
        xs, ys, zs = (span(at[i] + b[i], at[i] + b[i + 3]) for i in range(3))
        for x in xs:
            for y in ys:
                for z in zs: points.append(("Guard" + part, *world(slot, (x, y, z))))
grid = {}
for p in points: grid.setdefault((int(p[1] // 20), int(p[3] // 20)), []).append(p)
def spline(a, b, c, d, u): return .5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u ** 3)
def measure(route, boat):
    n, worst = len(route), []
    for i in range(n - 1):
        q = [route[max(0, min(n - 1, i + k))] for k in (-1, 0, 1, 2)]
        length = max(8, int(math.dist(q[1], q[2]) / 2))
        for step in range(length):
            x, y, z = (spline(*(p[m] for p in q), step / length) for m in range(3))
            near = [p for gx in range(-1, 2) for gz in range(-1, 2) for p in grid.get((int(x // 20) + gx, int(z // 20) + gz), [])]
            if boat: near = [(p, math.hypot(p[1] - x, p[3] - z)) for p in near if p[2] > -8]
            else: near = [(p, math.dist(p[1:], (x, y, z))) for p in near]
            near = [e for e in near if e[0][0] != "DronePad"]  # every round starts on it
            if near:
                p, d = min(near, key=lambda e: e[1])
                worst.append((round(d, 1), p[0], (round(x), round(y, 1), round(z))))
    return sorted(worst, key=lambda e: e[0])[:3]
def city(slot):
    """The same way as Routes.toCity."""
    x, z, turn = slot
    c, n = math.cos(math.radians(turn)), math.sin(math.radians(turn))
    dx, dz = places["City"][0] - x, places["City"][1] - z
    to = (dx * c - dz * n - 60, dx * n + dz * c + 24)
    size = math.hypot(*to)
    return [(38, 8.2, -48), (38, 16, -43), (52, 27, -38)] + [(60 + to[0] / size * d, up, -24 + to[1] / size * d) for d, up in ((0, 40), (60, 62), (150, 82), (320, 96))]
print("Skiff", measure(routes.pop("Skiff"), True))
for name, route in routes.items():
    if name in ("Fish", "rise"): continue
    for slot, coast in zip(SLOTS, COASTS): print(name, coast, measure([world(slot, p) for p in route], False))
for slot, coast in zip(SLOTS, COASTS): print("City", coast, measure([world(slot, p) for p in city(slot)], False))
