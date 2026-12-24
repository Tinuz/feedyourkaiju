# Pictures of the army, from the units that build.py saved in assets/upload/army.
#   blender --background --factory-startup --python tools/army/shots.py -- <mode> <out.jpg> <unit> [unit ...]
# modes: turn, clips (first unit only), shape (in black), parade (a depot at its real size next to a person and a car),
#   throw (design/Leger/tests/worpen.json, or THROW=<newer json of throw.luau>: a ragdoll as Roblox threw it, unit names are ignored),
#   raid (the camera of the attack in the game) and battle (a street in the depot of the first unit). Borrows light, camera, houses and Voltide from tools/kaiju-species/shots.py
import os, sys
ARGS = sys.argv[sys.argv.index("--") + 1:]
if len(ARGS) < 3: raise SystemExit("Error: shots.py -- <mode> <out.jpg> <unit> [unit ...]")
ARMY = os.path.dirname(os.path.abspath(__file__))
other = os.path.join(ARMY, "..", "kaiju-species", "shots.py")
sys.argv = sys.argv[:sys.argv.index("--")] + ["--", "Voltide", "none", ARGS[1]]
__file__ = other
exec(compile(open(other, encoding="utf-8").read(), other, "exec"))
sys.path.insert(0, ARMY)
import armykit
from armykit import Move, Hold
job, who = ARGS[0], ARGS[2:]          # the other script has names of its own


get = armykit.fetch

if job == "turn":
    rows = []
    for n in who:
        u = get(n)
        put(u)
        lo, hi, r = u.bounds()
        print("SHOT", n, "H %.2f W %.2f L %.2f" % (hi.y - lo.y, hi.x - lo.x, hi.z - lo.z), "parts", u.meshparts(), "tris", u.count()[1])
        c, size, row = (lo + hi) / 2, (hi - lo).length, []
        for way in ((-.72, .22, 1), (0, .06, 1), (-1, .05, 0), (.75, .4, -1)):
            look(c, way, size * 1.5)
            row.append(shoot(TILE, TILE))
        rows.append(row)
        wipe()
    sheet(rows)

elif job == "clips":                 # every clip in eight moments, seen from the side it moves to
    import moves
    u, rows = get(who[0]), []
    for c in moves.clips(who[0]):
        lo, hi, _ = u.bounds()
        size, row = (hi - lo).length, []
        for i in range(8):
            t = c.length * i / (8 if c.loop else 7)
            if c.hit and i in (3, 4): t = c.hit + (.0 if i == 3 else .1)
            elif c.hit and i < 3: t = c.hit * i / 3
            elif c.hit: t = c.hit + .1 + (c.length - c.hit - .1) * (i - 4) / 3
            obs = put(u, c.at(u, t).solve())
            look(((lo.x + hi.x) / 2, hi.y * .52, 0), (-.95, .16, .62), size * 1.45)
            row.append(shoot(TILE, TILE))
            clear(obs)
        rows.append(row)
        print("SHOT", who[0], c.name)
    sheet(rows)

elif job == "shape":
    black, rows = material("Black", (6, 7, 9)), []
    for o in scene.objects:
        if o.type == "LIGHT": o.hide_render = True
    bg.inputs[0].default_value, bg.inputs[1].default_value = (.8, .82, .84, 1), 1
    for i in range(0, len(who), 5):
        row = []
        for n in who[i:i + 5]:
            u = get(n)
            D = next((c.at(u, c.length * .1).solve() for c in __import__("moves").clips(n) if c.name == "Walk"), None)
            old_put(u, D, flat=black)
            lo, hi, _ = u.bounds(D)
            look((lo + hi) / 2, (-.85, .12, .8), (hi - lo).length * 1.5)
            row.append(shoot(TILE, TILE))
            wipe()
        while len(row) < min(5, len(who)): row.append(np.ones_like(row[0]))
        rows.append(row)
    sheet(rows)

elif job == "parade":
    x, tall, first = 0, 0, True
    for n in who:
        u = get(n)
        lo, hi, _ = u.bounds()
        wide = max(hi.x - lo.x, (hi.z - lo.z) * .75)
        x += wide / 2 + (0 if first else 2.2)
        high = {"Jet": 15, "Helicopter": 8, "Gunship": 14, "Drone": 6}.get(n, 0)
        old_put(u, at=(x, high, 0), turn=-32)
        x, first, tall = x + wide / 2, False, max(tall, hi.y + high)
    person((-3, 0, 2))
    car(-7, 0, T["Feed"])
    x0 = -9
    look(((x + x0) / 2, tall * .47, 0), (-.06, .1, 1), max((x - x0) * 1.62, tall * 4.4), 50)
    sheet([[shoot(1900, 760)]])


if job == "throw":
    rows = []
    for take in json.load(open(os.environ.get("THROW") or os.path.join(ROOT, "design/Leger/tests/worpen.json"))):
        u, row = get(take["Name"]), []
        for at in take["Takes"]:
            D = {j: Matrix(((c[3], c[4], c[5], c[0]), (c[6], c[7], c[8], c[1]), (c[9], c[10], c[11], c[2]), (0, 0, 0, 1))) for j, c in at.items()}
            D["Base"] = Matrix.Identity(4)
            obs = old_put(u, D)
            c = D["Hips"] @ u.joints["Hips"]["at"]
            look((c.x, max(1, c.y), c.z), (-.95, .2, .5), 6.4)
            row.append(shoot(TILE, TILE))
            clear(obs)
        rows.append(row)
    sheet(rows)


def town(z0=-46, n=9, tall=1.0):
    colors = [T[c] for c in ("Porch", "Barn", "Sage", "Peach", "River", "Clay", "Mist", "Brick")]
    for i in range(n):
        for s in (1, -1):
            w, d, h, f = ((14, 13, 16, 4), (11, 9, 7, 2), (10, 10, 20, 5), (16, 14, 16, 4))[(i * 2 + (s > 0)) % 4]
            house(s * (22.5 + w / 2), z0 + i * 17, w, d, h * tall, colors[(i * 3 + (s > 0)) % 8], T["Hull"], max(2, round(f * tall)))


def pose(n, clip, t):
    import moves
    u = get(n)
    c = next(c for c in moves.clips(n) if c.name == clip)
    return u, c.at(u, t if not c.loop else t * c.length).solve()


def stand(n, clip, t, x, z, y=0, turn=180, pitch=0):
    u, D = pose(n, clip, t) if clip else (get(n), None)
    if pitch: D = {j: rot(pitch) @ (D[j] if D else Matrix.Identity(4)) for j in u.joints}
    old_put(u, D, at=(x, y, z), turn=turn)


ARMIES = {
    "Village": lambda: ([stand("Soldier", "Run", i * .23, -13 + i * 2.6, 27 + (i * 7) % 5) for i in range(4)] + [stand("Rocketeer", "Attack", 1.45, 9 + i * 3, 27 + i * 2) for i in range(2)]
                        + [stand("Tank", "Attack", 1.85, -8, 42, turn=172), stand("Car", None, 0, 11, 38, turn=200), stand("Guardian1", "Shot", 1.9, 1, 60)]),
    "City": lambda: ([stand("Soldier", "Attack", .8, -14 + i * 2.8, 30 + (i * 5) % 4) for i in range(4)]
                     + [stand("Relay", None, 0, 14, 48, turn=196), stand("Launcher", "Attack", 1.85, -15, 42, turn=172), stand("Helicopter", None, 0, 13, 40, 24, 196, 10), stand("Jet", None, 0, -16, 60, 38, 200), stand("Guardian2", "Shot", 1.9, 0, 65)]),
    "Metropolis": lambda: ([stand("Elite", "Attack", 1.0, 5 + i * 2.8, 32 + (i * 5) % 4) for i in range(4)]
                           + [stand("SiegeTank", "Attack", 1.85, -12, 46, turn=170), stand("Gunship", None, 0, 17, 58, 30, 200, 6), stand("Drone", None, 0, -14, 34, 17, 186), stand("Drone", None, 0, -8, 40, 21, 170), stand("Guardian3", "Punch", .4, 2, 57)])}

if job in ("raid", "battle"):
    stage = {"Village": "Adult", "City": "Evolved", "Metropolis": "Evolved"}
    rows = []
    for depot in who:
        beast = make(stage[depot])
        blow = beast.turned(GAME["claw"]) if hasattr(beast, "turned") else None
        old_put(beast, blow)
        road(-9, 9, -60, 130)
        town(tall={"Village": .6, "City": 1.1, "Metropolis": 1.7}[depot])
        ARMIES[depot]()
        h = mod.HEIGHT[stage[depot]]
        if job == "raid":                # as in the game: behind and above the Kaiju
            right, focus = V((-1, 0, 0)), V((0, h * .42, h * .33))
            eye = focus + (V((0, math.sin(.76), 0)) - V((0, 0, math.cos(.76)))) * h * 2.42 + right * h * .66
            at = focus + right * h * .29
            look(at, eye - at, (eye - at).length)
            cam.data.sensor_fit = "VERTICAL"
            cam.data.angle = math.radians(62)
        else:                            # low in the street, both sides in the picture
            cam.data.sensor_fit = "AUTO"
            look((0, {"Village": 9, "City": 14, "Metropolis": 19}[depot], 31), (-.8, .1, .2), {"Village": 66, "City": 82, "Metropolis": 100}[depot], 30)
            for o in [o for o in scene.objects if o.type == "MESH" and o.name.startswith("X")]:
                c = sum((o.matrix_world @ V(v) for v in o.bound_box), V()) / 8
                if (BACK @ c).x < -21: o.hide_render = True          # the row of houses in front of the camera
        rows.append([shoot(1400, 650)])
        wipe()
    sheet(rows)
