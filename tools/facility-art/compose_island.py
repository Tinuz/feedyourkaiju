# Composes the four islands and the world around them. Run from the project root:
#   python tools/facility-art/compose_island.py [folder for a trial run]
# Lists hold [mesh, x, y, z, turn in degrees, scale or [x,y,z]].
# src/server/Facility/Scenery.json, plot coordinates, built by the server:
#   Island  the coast every slot shares      Peaks, Bay, Falls, Arch  the landmark of one slot (Layout.Coasts)
#   Wild    planting of a slot without an owner      Garden  planting outside the habitat of an owner
#   Meadow  opening view, until the habitat gets its walls      First  bay with dock and first path, until the quay
# src/shared/Archipelago.json, drawn once by each client:
#   Far     volcano, islands and city, world coordinates around the middle of the lagoon
#   Stream, Crater  marks for the lava and the smoke, world coordinates
#   Reef, Beach, Rocks, Hole  rocks and corals under water and marks for the waves, plot coordinates
# src/shared/Shapes.json: size and centre of every mesh in all sets, the charging station included.
# Heights come from rays on the real meshes, so palms and vines always sit on the rock.
import json, math, os, random, struct, sys

SETS = ("assets/upload/facility-lowpoly.glb", "assets/upload/facility-archipelago.glb")
OUT = "src/server/Facility/Scenery.json"
FAR = "src/shared/Archipelago.json"
SHAPES = "src/shared/Shapes.json"


def load(path):
    data = open(path, "rb").read()
    size = struct.unpack_from("<I", data, 12)[0]
    doc, blob = json.loads(data[20:20 + size]), data[28 + size:]

    def read(index):
        a = doc["accessors"][index]
        view = doc["bufferViews"][a["bufferView"]]
        kind = {5123: "H", 5125: "I", 5126: "f", 5121: "B"}[a["componentType"]]
        width = {"SCALAR": 1, "VEC3": 3}[a["type"]]
        start = view.get("byteOffset", 0) + a.get("byteOffset", 0)
        stride = view.get("byteStride") or struct.calcsize(kind) * width
        return [struct.unpack_from("<%d%s" % (width, kind), blob, start + i * stride) for i in range(a["count"])]

    meshes = {}
    for node in doc["nodes"]:
        if "mesh" not in node: continue
        assert not any(k in node for k in ("translation", "rotation", "scale", "matrix")), node
        triangles = []
        for part in doc["meshes"][node["mesh"]]["primitives"]:
            points = read(part["attributes"]["POSITION"])
            index = [i[0] for i in read(part["indices"])]
            triangles += [(points[index[i]], points[index[i + 1]], points[index[i + 2]]) for i in range(0, len(index), 3)]
        meshes[node["name"]] = triangles
    return meshes


MESH, shapes = {}, {}
for path in SETS:
    MESH |= load(path)
    # The exporter centres every mesh; the manifest knows where the foot was.
    for name, info in json.load(open(path.replace(".glb", ".json"))).items():
        cx, cy, cz = info["center"]
        MESH[name] = [[(x + cx, y + cy, z + cz) for x, y, z in triangle] for triangle in MESH[name]]
        shapes[name] = {"Size": info["size"], "Center": info["center"]}
for name, info in json.load(open("assets/upload/station/facility-station.json")).items():
    shapes[name] = {"Size": info["size"], "Center": info["center"]}
MESH["Dune"], shapes["Dune"] = MESH["RockC"], shapes["RockC"]  # a sandbank is that rock, flat and in the colour of sand
INFO = json.load(open(SETS[1].replace(".glb", "-info.json")))
solid = []  # world triangles of everything that can carry a plant


def put(group, name, x, y, z, turn=0, scale=1, carry=False):
    group.append([name, round(x, 2), round(y, 2), round(z, 2), turn, scale])
    if carry:
        sx, sy, sz = scale if isinstance(scale, list) else (scale,) * 3
        c, s = math.cos(math.radians(turn)), math.sin(math.radians(turn))
        for triangle in MESH[name]:
            solid.append([(x + px * sx * c + pz * sz * s, y + py * sy, z - px * sx * s + pz * sz * c) for px, py, pz in triangle])


def ray(origin, direction):
    best = None
    ox, oy, oz = origin
    dx, dy, dz = direction
    for a, b, c in solid:
        e1, e2 = [b[i] - a[i] for i in range(3)], [c[i] - a[i] for i in range(3)]
        px, py, pz = dy * e2[2] - dz * e2[1], dz * e2[0] - dx * e2[2], dx * e2[1] - dy * e2[0]
        det = e1[0] * px + e1[1] * py + e1[2] * pz
        if abs(det) < 1e-9: continue
        tx, ty, tz = ox - a[0], oy - a[1], oz - a[2]
        u = (tx * px + ty * py + tz * pz) / det
        if u < 0 or u > 1: continue
        qx, qy, qz = ty * e1[2] - tz * e1[1], tz * e1[0] - tx * e1[2], tx * e1[1] - ty * e1[0]
        w = (dx * qx + dy * qy + dz * qz) / det
        if w < 0 or u + w > 1: continue
        t = (e2[0] * qx + e2[1] * qy + e2[2] * qz) / det
        if t > 0 and (best is None or t < best): best = t
    return best


def top(x, z):
    hit = ray((x, 200, z), (0, -1, 0))
    return None if hit is None else 200 - hit


Island, Garden, Meadow, First, Wild = [], [], [], [], []
Coasts = {"Peaks": [], "Bay": [], "Falls": [], "Arch": []}

# --- Coast that all four slots share: ground, shallow water, reef and the rock wall behind the gate.
for name, y in {"Island": 0, "Shallows": -4.5, "ReefFloor": -4.5}.items(): put(Island, name, 0, y, 0)
# A third of a stud wider than its hole and a hair lower, so no line shows between the two waters.
put(Island, "ReefWater", .027, -4.54, -.456, 0, [1.006, 1, 1.006])
for r in [
    # Three broken masses with terraces in front, then lower shoulders towards the field.
    ("CragD", 2, -4, -76, 0, [3.6, 3.3, 2.2]), ("CragC", -30, -4, -74, 150, [2.2, 2.3, 2]), ("CragB", -48, -4, -84, 70, [3, 2.4, 3]),
    ("CragB", -5, -4, -68, 12, [2.3, 1.9, 1.2]), ("CragD", -26, -4, -61, 12, [1.1, .9, 1.2]), ("CragD", 27, -4, -62, -14, [1, .95, 1.2]),
    ("CragC", -66, -4, -80, 30, [2.8, 1.9, 2.8]), ("CragD", -94, -4, -70, 30, [2.4, 1.5, 2.6]), ("CragB", -114, -4, -46, 10, [2.4, 1.5, 2.6]),
]: put(Island, *r, carry=True)
for r in [("SeaStack", -150, -5.2, 40, 90, 1.1), ("SeaStack", -128, -5.2, 86, 10, .8), ("RockC", 98, -5, 24, 0, 1.6),
          ("RockA", 56, -.3, -44, 30, 1.6), ("RockB", 30, -.3, -44, 80, 1.6), ("RockC", 59.5, -.3, -47, 200, 1.3)]:
    put(Island, *r)
for x, z, s, t, k in [(97, -12, .9, 140, "Palm"), (26, -50, .9, 20, "Palm"), (64, -44, .95, 160, "Palm"),
                      (-104, 36, 1.1, 40, "PalmLean"), (-112, 0, 1.1, 300, "Palm"), (-100, -40, 1, 20, "Palm"), (-40, -56, 1.05, 0, "Palm"),
                      (-70, 54, .9, 180, "PalmLean"), (-34, 52, .8, 90, "Palm")]:
    put(Island, k, x, -.2, z, t, s)

# --- Green on the rock: palms on the tops, vines over the edges that face the base.
r = random.Random(11)
missing = []
def crown(group, places):
    for x, z, s in places:
        y = top(x, z)
        if y is None: missing.append((x, z)); continue
        put(group, "PalmFar", x, y - .5, z, r.randrange(360), s)
def drape(group, places):
    for x, y, s in places:
        hit = ray((x, y, 0), (0, 0, -1))
        if hit is None: missing.append((x, y, "vine")); continue
        put(group, "Vines", x, y, -hit + .5 * s, r.randrange(-12, 13), s)
crown(Island, [(0, -77, 1.3), (12, -76, 1), (-9, -75, 1.1), (-30, -76, 1.2), (-9, -68, 1), (1, -69, .8), (-26, -62, .8), (28, -63, .8),
               (-48, -84, 1.2), (-66, -80, 1.2), (-94, -70, 1)])
drape(Island, [(6, 34, 1.7), (-10, 31, 1.5), (-6, 13, 1.4), (17, 24, 1.4), (-29, 22, 1.4), (-24, 7.5, 1.1), (27, 8, 1.1), (-48, 16, 1.5), (-68, 17, 1.4)])

# --- One landmark per slot. It only fills the coast east of the gate, so every base keeps the same ground.
shared = len(solid)
def coast(name, rocks, palms=(), vines=(), loose=()):
    del solid[shared:]
    for r in rocks: put(Coasts[name], *r, carry=True)
    crown(Coasts[name], palms)
    drape(Coasts[name], vines)
    for r in loose: put(Coasts[name], *r)
    return Coasts[name]

# Two peaks with a waterfall between them.
coast("Falls", [
    ("CragA", 54, -4, -100, 20, [4.4, 4.6, 4.4]), ("CragD", 32, -4, -88, 8, [2.2, 2.1, 2.6]), ("CragB", 71, -4, -88, 60, [3, 3.9, 2.6]),
    ("CragC", 94, -4, -88, 200, [2.8, 4.1, 3]), ("CragD", 86, -4, -72, -20, [1.7, 1.9, 2]), ("CragC", 106, -4, -70, 120, [2.2, 1.7, 2.2]),
    # Lower shoulders either side of the falls carry the hanging green.
    ("CragB", 58, -4, -69, 30, [1.6, 1.5, 1.6]), ("CragB", 83, -4, -62, 100, [1.4, 1.3, 1.6]), ("CragB", 124, -4, -34, 40, [1.5, 1, 1.5])],
    [(50, -101, 1.3), (57, -97, 1), (72, -90, 1.2), (66, -86, .9), (92, -90, 1.2), (98, -85, .9), (86, -73, 1.1), (30, -88, 1.2), (37, -86, 1),
     (57, -70, .9), (84, -64, .9), (124, -34, 1)],
    [(83, 11, 1.3), (57, 9, 1.2), (33, 22, 1.5), (68, 27, 1.4), (90, 32, 1.5), (52, 38, 1.6), (47, 26, 1.3)],
    [("Falls", 70, .4, -68, 10, [1.25, .86, 1.1]), ("SeaStack", 158, -5.2, 22, 30, 1.2), ("SeaStack", 128, -5.2, 40, 200, .7)])

# Basalt columns that climb to one high crown.
def columns(places): return [("Pinnacle", x, -4, z, turn, [w, round(h / 9.6, 2), w]) for x, z, turn, w, h in places]
coast("Peaks", [("CragA", 60, -4, -96, 20, [4.4, 5.2, 4.2]), ("CragD", 34, -4, -88, 8, [2.2, 2.4, 2.6]), ("CragC", 94, -4, -84, 200, [2.8, 3.2, 3]),
                ("CragB", 80, -4, -66, 100, [1.6, 1.4, 1.6]), ("CragB", 52, -4, -70, 30, [1.6, 1.5, 1.6]), ("CragC", 112, -4, -52, 120, [2, 1.4, 2])]
      + columns([(42, -84, 0, 3.8, 62), (51, -80, 50, 3.6, 49), (60, -79, 20, 4, 58), (69, -79, 75, 3.6, 73), (78, -80, 10, 3.8, 56), (86, -77, 35, 3.4, 41),
                 (95, -70, 60, 3.4, 32), (103, -65, 15, 3.2, 23), (38, -94, 25, 4.2, 74), (74, -92, 40, 4.6, 88), (84, -90, 65, 4, 68), (126, -28, 0, 3, 20), (133, -21, 45, 2.8, 14), (127, -17, 80, 2.6, 9)]),
      [(34, -88, 1.1), (92, -86, 1.2), (99, -80, .9), (80, -67, 1), (52, -71, .9), (112, -52, 1)],
      [(80, 9, 1.2), (52, 9, 1.2), (32, 20, 1.4)],
      [("SeaStack", 158, -5.2, 6, 30, 1.1), ("SeaStack", 138, -5.2, 30, 200, .7)])

# Low green hills that open to a sandy bay. Dune is flat rock in the colour of sand.
def dunes(places): return [("Dune", x, y, z, turn, [round(w / 7, 2), round(h / 3, 2), round(d / 5, 2)]) for x, y, z, turn, w, h, d in places]
bay = [(math.radians(a), 48 + 2 * math.sin(a)) for a in range(-124, 77, 15)]
coast("Bay", [("CragD", 48, -4, -84, 8, [2.6, 1.7, 2.6]), ("CragC", 74, -4, -84, 200, [2.6, 1.3, 2.6]), ("CragB", 56, -4, -68, 30, [1.6, 1.2, 1.6]), ("CragB", 94, -4, -76, 100, [1.8, 1.1, 1.8])],
      [(42, -84, 1.3), (52, -84, 1.2), (60, -82, 1), (74, -86, 1.2), (80, -80, 1), (56, -69, 1), (94, -76, 1.1)],
      [(48, 13, 1.3), (56, 7, 1.1)],
      dunes([(126 + d * math.cos(a), -5.2, -34 + d * math.sin(a), round(-math.degrees(a)) + 90, 34, 3.4, 26) for a, d in bay]
            + [(112, -4.6, -62, 30, 34, 4.4, 22), (116, -5, 10, 100, 24, 3.6, 18), (118, -5.6, -4, 80, 30, 4, 20)])
      + [("PalmLean", 158, -3.2, -62, 210, 1), ("Palm", 172, -3.2, -38, 60, 1.05), ("PalmLean", 168, -3.2, -14, 330, .95), ("Palm", 114, -.8, -64, 100, 1.1), ("PalmLean", 104, -.6, -58, 160, 1),
         ("RockA", 182, -5.2, -52, 20, 1.5), ("RockB", 180, -5.2, -18, 80, 1.3), ("RockC", 150, -5.2, -84, 140, 1.5), ("RockA", 152, -5.2, 16, 200, 1.2), ("Agave", 164, -3.2, -50, 0, .9), ("Tuft", 170, -3.1, -26, 0, 1.2)])

# The arch stands off the quay and frames the horizon behind it.
arch = coast("Arch", [
    ("CragA", 58, -4, -98, 20, [3.8, 3.1, 3.8]), ("CragD", 34, -4, -88, 8, [2.2, 1.9, 2.6]), ("CragC", 88, -4, -86, 200, [2.8, 2.5, 3]), ("CragC", 106, -4, -70, 120, [2.2, 1.7, 2.2]),
    ("CragB", 58, -4, -69, 30, [1.6, 1.5, 1.6]), ("CragB", 80, -4, -66, 100, [1.6, 1.3, 1.6]), ("Arch", 128, -6, -18, -58, [2.6, 2.7, 2.3])],
    [(54, -98, 1.3), (62, -95, 1), (86, -88, 1.2), (92, -83, .9), (32, -88, 1.2), (39, -86, 1), (58, -70, .9), (80, -67, .9),
     (120, -30, 1), (127, -20, 1.2), (134, -9, 1), (113, -40, .9)],
    [(80, 11, 1.3), (57, 9, 1.2), (33, 18, 1.5)],
    [("SeaStack", 158, -5.2, 22, 30, 1.2), ("SeaStack", 128, -5.2, 40, 200, .7)])
look = (math.sin(math.radians(-58)), math.cos(math.radians(-58)))
for along, y, s in [(-26, 22, 1.2), (14, 27, 1.3)]:
    # The arch stands turned; look for its near face from the base side.
    x, z = 128 + along * math.cos(math.radians(-58)), -18 - along * math.sin(math.radians(-58))
    start = (x + look[0] * 60, y, z + look[1] * 60)
    hit = ray(start, (-look[0], 0, -look[1]))
    if hit is None: missing.append((along, y, "arch vine")); continue
    put(arch, "Vines", start[0] - look[0] * (hit - .6), y, start[2] - look[1] * (hit - .6), -58, s)
r = random.Random(31)
for x, z in [(-98, -47), (-84, -55), (-62, -58), (-40, -53), (33, -45.5), (62, -53), (84, -50), (97, -47), (112, -34), (-108, -22), (-107, 12)]:
    # Ferns and broad leaves around one flower, close to the rock.
    for k, (name, dx, dz, size) in enumerate((("BigLeaf", -2.6, -1.6, .8), ("Fern", 2.4, -.6, 1.15), ("Bromelia", .2, 1.2, 1.05), ("Fern", -1.4, 1.8, .85), ("Bush", 2.2, -3, 1))):
        put(Island, name, x + dx + r.uniform(-.6, .6), -.1, z + dz + r.uniform(-.6, .6), r.randrange(360), round(size * r.uniform(.9, 1.15), 2))
if missing: print("no rock under", missing)

# --- Stepping stones of the first path (paved over later) and planting south of the habitat.
for k, x, z, t, s in [("FlagA", 9.4, 37.4, 10, 1.1), ("FlagB", 3.4, 38, 0, 1.1), ("FlagA", -3, 37.4, 30, 1), ("FlagB", -9, 37.8, 80, 1), ("FlagA", -15, 37, 0, 1),
                      ("FlagB", -21, 37.6, 40, 1.1), ("FlagA", -27, 36.6, 20, 1), ("FlagB", -33, 36, 70, 1.1), ("FlagA", -39, 34, -30, 1)]:
    put(First, k, x, .02, z, t, s)
for i, (k, x, z, s) in enumerate([("BigLeaf", 0, 42.4, .9), ("Agave", -4, 44, 1), ("RockA", -8, 42.8, 1), ("Tuft", 7.4, 42, 1), ("Tuft", -4, 34.4, 1),
                                  ("BigLeaf", 24.5, 43.6, .75), ("RockB", 30, 41, 1.2), ("Agave", 27.4, 38.6, .8), ("RockA", 35, 39, .95),
                                  ("Agave", 36.6, 35, .9), ("Fern", 31.6, 36.4, .9), ("PalmLean", -12, 43.6, 1)]):
    put(Garden, k, x, -.1, z, (i * 67) % 360, s)

# --- A slot without an owner: groves and boulders where the base will stand, with open grass between them.
r = random.Random(52)
for x, z, size in [(-86, -14, 1.2), (-70, 22, 1.1), (-48, -22, 1.1), (-24, 8, 1.3), (-6, -26, 1), (8, 26, 1.1), (30, -6, 1.3), (42, 30, 1), (62, -26, 1.1), (90, -30, 1), (-96, 24, 1), (-40, 38, 1)]:
    put(Wild, r.choice(("Palm", "Palm", "PalmLean")), x, -.2, z, r.randrange(360), round(size * r.uniform(.9, 1.1), 2))
    put(Wild, r.choice(("Palm", "PalmLean")), x + r.uniform(5, 8), -.2, z + r.uniform(-7, 7), r.randrange(360), round(size * r.uniform(.7, .85), 2))
    for name, reach, s in (("BigLeaf", 6, .8), ("Fern", 7, 1.1), ("Bush", 8, 1.2), ("Agave", 9, 1), ("Tuft", 11, 1.4), (r.choice(("RockA", "RockB", "RockC")), 8, 1.3)):
        a = r.uniform(0, math.tau)
        put(Wild, name, x + reach * math.cos(a), -.1, z + reach * math.sin(a), r.randrange(360), round(size * s * r.uniform(.85, 1.1), 2))

# --- Opening view, laid out in the camera's own terms: metres to the right, metres ahead.
EYE, AHEAD = (9.1, 35.0), (.64, -.768)
def frame(right, ahead):
    return EYE[0] + AHEAD[0] * ahead - AHEAD[1] * right, EYE[1] + AHEAD[1] * ahead + AHEAD[0] * right
for k, right, ahead, t, s in [("FlagA", -4.4, 11.4, 30, 1.15), ("FlagB", -1.5, 13.4, 70, .9),
                              ("PalmLean", -15.5, 14.5, 75, 1.05), ("BigLeaf", -13.6, 13.2, 20, .75), ("Agave", -9.2, 10.6, 0, .95), ("RockA", -16.4, 18, 60, 1), ("Fern", -10.6, 14.6, 40, .8),
                              ("BigLeaf", 10.4, 10.4, 200, .72), ("RockA", 8.8, 13.6, 20, .85), ("RockB", 12.6, 15.6, 110, 1), ("Agave", 3.6, 12, 15, .75), ("Fern", 5, 13.4, 80, .7), ("Agave", 13.6, 19.4, 50, .8)]:
    x, z = frame(right, ahead)
    put(Meadow, k, x, .02 if k.startswith("Flag") else -.1, z, t, s)
r = random.Random(4)
for _ in range(34):
    x, z = r.uniform(-8, 36), r.uniform(1, 33)
    if math.hypot(x - 24, z - 19.5) < 11.4 or math.hypot(x - 14, z - 21) < 3.4: continue
    put(Meadow, "Tuft", x, -.1, z, r.randrange(360), round(r.uniform(.8, 1.2), 2))

for e in [("Dock", 47, -1.2, 13, 0, 1), ("Boat", 84, -4.7, 7, -14, 1), ("Palm", 43, -.2, 37, 30, .8), ("Palm", 44, -.2, 3, 80, .8),
          ("PalmLean", 54, -.2, -9, 10, .95), ("Palm", 76, -.2, -14, 60, .8)]:
    put(First, *e)

# --- The world, once for everybody -------------------------------------------
# World coordinates around the middle of the lagoon: north is -z. One volcano in the north-west, one city in the
# north-east. The opening view looks north from slot A, east from B, west from C and south from D.
Far, Reef = [], []
SEA = -5.7  # just above the plain ocean
# The volcano was modelled beside the island: move it away and enlarge it around its own foot.
PEAK, FOOT, GROWN = (-1050, -1030), INFO["Volcano"]["Crater"], 3.1
def away(p): return [round(PEAK[0] + (p[0] - FOOT[0]) * GROWN, 1), round(SEA + (p[1] - SEA) * GROWN, 1), round(PEAK[1] + (p[2] - FOOT[2]) * GROWN, 1)]
del solid[:]
put([], "Volcano", 0, 0, 0, carry=True)
for name in ("Volcano", "LavaBed", "LavaCore"): put(Far, name, *away((0, 0, 0)), 0, GROWN)
for x, z, name, turn, s in [(-62, -118, "CragD", 20, [2.6, 2, 2.4]), (-92, -106, "CragB", 80, [2.6, 2, 2.4]), (-40, -140, "CragC", 200, [2.6, 2.2, 2.4])]:
    y = top(x, z)
    if y is None: missing.append((x, z, "terrace")); continue
    put(Far, name, *away((x, y - 12, z)), turn, [round(k * GROWN, 2) for k in s])
TERRACES = len(Far)  # everything so far belongs to the volcano
CITY, FACING = (1030, -1304), -34.4
for name in ("CityCoast", "CityWest", "CityMid", "CityEast", "CitySpire"): put(Far, name, CITY[0], SEA, CITY[1], FACING, .86)
for e in [
    # South: a lighthouse in the arch of slot D, a green coast behind it.
    ("LightIsle", 330, SEA, 930, 200, 1), ("BayRidge", 120, SEA, 1560, 0, 1),
    # West: the twin island for slot C. East: sea pillars for slot B.
    ("TwinIsle", -1080, SEA, 330, 70, 1), ("SpireA", 830, SEA, -90, 20, 1.2), ("SpireB", 760, SEA, -170, 80, 1.1), ("SpireC", 900, SEA, -250, 140, 1.2),
    # Low green rocks all around.
    ("CragD", -150, SEA, -790, 40, [3.4, 1.6, 3]), ("CragC", -110, SEA, -810, 170, [2.4, 1.6, 2.4]), ("CragB", 330, SEA, -860, 20, [4, 2, 3.6]), ("CragD", 640, SEA, -640, 300, [2.6, 1.4, 2.6]),
    ("CragC", 720, SEA, 420, 80, [3, 1.9, 3]), ("CragB", 752, SEA, 400, 10, [2.4, 1.3, 2.4]), ("CragD", -470, SEA, 690, 120, [3.2, 1.8, 3]), ("CragB", -640, SEA, -190, 60, [3, 1.8, 2.8]),
    ("CragC", -668, SEA, -166, 200, [2, 1.2, 2]), ("CragD", 40, SEA, 760, 200, [2.6, 1.3, 2.4])]: put(Far, *e)

# Open water with facets: one tile in the lagoon and a ring around the islands. Its frame is the world turned by 45
# degrees, where the four reefs lie along the axes. The tiles end flat, just above the plain ocean.
RING = 240  # distance from the middle of the lagoon to the middle of an island, as in Layout.Ring
near, far = RING - INFO["Reef"]["Box"][3], RING - INFO["Reef"]["Box"][2]
Sea = []
def tile(x1, z1, x2, z2, turn=0):
    w, d = (x2 - x1, z2 - z1) if turn % 180 == 0 else (z2 - z1, x2 - x1)
    put(Sea, "SeaTile", (x1 + x2) / 2, -5.3, (z1 + z2) / 2, turn, [round(w / 512, 4), 1, round(d / 448, 4)])
tile(-near, -near, near, near)
for k in range(4):
    c, s = (1, 0, -1, 0)[k], (0, 1, 0, -1)[k]
    for x1, z1, x2, z2 in ((-far, -far - 448, far, -far), (far, -far - 448, far + 448, -far)):
        p, q = (x1 * c + z1 * s, -x1 * s + z1 * c), (x2 * c + z2 * s, -x2 * s + z2 * c)
        tile(min(p[0], q[0]), min(p[1], q[1]), max(p[0], q[0]), max(p[1], q[1]), k * 90)

# Reef: groups of overgrown slabs with corals on and beside them. The water around the jetty and the boat stays clear.
r = random.Random(7)
floor = [p for p in INFO["Reef"]["Floor"] if p[2] > 62]
def bottom(x, z): return min(floor, key=lambda p: math.hypot(p[0] - x, p[2] - z))[1] - 4.5
for x, z, turn, s in [(-46, 76, 20, 1.5), (-30, 87, 150, 1.1), (-22, 72, 70, .9), (-9, 92, 200, 1.2), (30, 90, 30, 1.3), (44, 78, 110, 1.2), (36, 68, 260, .8)]:
    y = bottom(x, z)
    put(Reef, "ReefSlab", x, y - .3, z, turn, s)
    for k in range(3):
        a, d = r.uniform(0, 360), r.uniform(1, 6.5) * s
        name = ("CoralA", "CoralB", "CoralC")[(k + len(Reef)) % 3]
        cx, cz = x + d * math.cos(math.radians(a)), z + d * math.sin(math.radians(a))
        foot = max(bottom(cx, cz), y + 1.5 * s if d < 3 * s else -99)
        put(Reef, name, cx, foot, cz, r.randrange(360), round(min(r.uniform(1.1, 1.6), (-5.1 - foot) / 3.4), 2))
# Where the sea meets the two legs of the arch: marks on the waterline with the outward direction.
arch, level = next(e for e in Coasts["Arch"] if e[0] == "Arch"), -4.5
c, s = math.cos(math.radians(arch[4])), math.sin(math.radians(arch[4]))
rim = []
for triangle in MESH["Arch"]:
    points = [(px * arch[5][0], arch[2] + py * arch[5][1], pz * arch[5][2]) for px, py, pz in triangle]
    for a, b in ((0, 1), (1, 2), (2, 0)):
        p, q = points[a], points[b]
        if (p[1] - level) * (q[1] - level) < 0:
            k = (level - p[1]) / (q[1] - p[1])
            rim.append((p[0] + (q[0] - p[0]) * k, p[2] + (q[2] - p[2]) * k))
Rocks = []
for leg in (-1, 1):
    side = [p for p in rim if p[0] * leg > 0]
    cx, cz = sum(p[0] for p in side) / len(side), sum(p[1] for p in side) / len(side)
    for k in range(6):
        a = math.radians(k * 60 + 15)
        far = max(((p[0] - cx) * math.cos(a) + (p[1] - cz) * math.sin(a)) for p in side)
        x, z = cx + far * math.cos(a), cz + far * math.sin(a)
        wx, wz = arch[1] + x * c + z * s, arch[3] - x * s + z * c
        ox, oz = math.cos(a) * c + math.sin(a) * s, -math.cos(a) * s + math.sin(a) * c
        Rocks.append([round(wx, 1), round(wz, 1), round(math.degrees(math.atan2(ox, oz)), 1)])

if missing: print("no rock under", missing)

out = sys.argv[1] if len(sys.argv) > 1 else ""
def save(path, data):
    path = os.path.join(out, os.path.basename(path)) if out else path
    json.dump(data, open(path, "w", newline="\n"), separators=(",", ":"))
groups = {"Island": Island, **Coasts, "Wild": Wild, "Garden": Garden, "Meadow": Meadow, "First": First}
save(OUT, groups)
save(FAR, {"Ring": RING, "Far": Far, "Sea": Sea, "Reef": Reef, "Beach": INFO["Beach"], "Rocks": Rocks, "Stream": [away(p) for p in INFO["Volcano"]["Stream"]], "Crater": away(INFO["Volcano"]["Crater"]), "Grown": GROWN, "Terraces": TERRACES, "City": [*CITY], "Hole": INFO["Reef"]["Box"], "Crown": INFO["Crown"], "Rotors": INFO["Drone"]["Rotors"]})
save(SHAPES, shapes)
print({k: len(g) for k, g in (groups | {"Far": Far, "Sea": Sea, "Reef": Reef}).items()})
