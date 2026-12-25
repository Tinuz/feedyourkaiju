# Simple scenes behind the screen sketches of the core loop: feed, train, smash, upgrade, and the three training mechs. Props are our own.
#   blender --background --factory-startup --python-exit-code 1 --python tools/loop-sketch/scenes.py -- <feed|train|smash|upgrade|mechs> <folder> [scale] [samples]
# scale 1 is 1800 x 832, a phone on its side. A quick look: 0.4 12.
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "kaiju-cards"))
import stage as studio
studio.W, studio.H = 1800, 832
from stage import *
import voltide

own = sys.argv[sys.argv.index("--") + 1:]
name, folder = own[0], os.path.abspath(own[1])
scale, samples = float(own[2]) if len(own) > 2 else 1, int(own[3]) if len(own) > 3 else 96
os.makedirs(folder, exist_ok=True)
scene = start(samples, scale)
rng = random.Random({"feed": 4, "train": 9, "smash": 12, "upgrade": 6, "mechs": 3}[name])


def coat(body, bevel, lift=1.35):
    m = {r: paint(r, tuple(min(255, round(v * lift)) for v in c), rough=.45, edge=.45, bevel=bevel) for r, c in body.colors.items()}
    m["Bone"] = paint("Bone", "FFF3DC", rough=.3, edge=0)
    m["Mouth"] = paint("Mouth", "8A2A4C", rough=.4, edge=0)
    m["Energy"] = paint("Energy", "00D9FF", glow=3, edge=0)
    m["Accent"] = paint("Accent", "12A6E0", rough=.2, glow=.5, edge=.6, bevel=bevel, glowrgb="0A8CF0")
    m["Spark"] = paint("Spark", "FFFFFF", glow=1.2, edge=0)
    m["Iris"] = paint("Iris", "FFB21E", glow=.8, edge=0)
    return m


def voltide_at(form, pose, at, turn, bevel=.03):
    body = voltide.STAGES[form](T)
    return kaiju(body, body.turned(pose), coat(body, bevel), at, turn)[1]


def P(key, edge=.35, **k):
    return paint(key, T[key], edge=edge, bevel=.05, **k)


def moved(before, at, turn=0, tilt=0, size=1):
    for o in [o for o in scene.objects if o not in before]:
        o.matrix_world = AXES @ shift(at) @ rot(tilt, turn, 0) @ Matrix.Scale(size, 4) @ BACK @ o.matrix_world


def person(at, turn, reach=70):
    """The player: blocky, with the yellow pack of the thumbnails."""
    b = set(scene.objects)
    skin, shirt, legs, pack = paint("Skin1", "F0B98A", edge=0), P("Ocean"), P("Hull"), P("Build")
    for s in (-1, 1):
        block((s * .5, 1, 0), (.92, 2, .95), legs, chamfer=.06)
    block((0, 3, 0), (2, 2, 1), shirt, chamfer=.08)
    block((0, 4.6, 0), (1.2, 1.2, 1.2), skin, chamfer=.22)
    block((0, 5.2, .05), (1.36, .42, 1.36), shirt, chamfer=.1)
    block((0, 5.08, .8), (1.2, .14, .6), shirt, chamfer=.03)
    block((0, 3.05, -.85), (1.5, 1.7, .75), pack, chamfer=.14)
    for s, a in ((-1, reach), (1, reach * .35)):
        o = block((0, -.85, 0), (.88, 2, .9), skin, chamfer=.07)
        o.matrix_world = AXES @ shift((s * 1.46, 3.85, 0)) @ rot(-a, 0, 0) @ BACK
    moved(b, at, turn)


def palm(at, h, lean=.2):
    trunk, leaf = P("Clay"), P("Leaf")
    top = None
    for i in range(6):
        u = i / 6
        top = (at[0] + lean * h * u * u, at[1] + h * (u + 1 / 12), at[2])
        block(top, (.9 - .35 * u, h / 6 + .1, .9 - .35 * u), trunk, i * 30, chamfer=.08)
    x, y, z = top[0], top[1] + h / 12, top[2]
    for i in range(8):
        a = i * .785 + .2
        c, s, r = math.cos(a), math.sin(a), h * .5
        mesh("Palm", [(x, y, z), (x + c * r * .5 - s * .9, y + .9, z + s * r * .5 + c * .9), (x + c * r, y - h * .16, z + s * r), (x + c * r * .5 + s * .9, y + .9, z + s * r * .5 - c * .9), (x + c * r * .5, y + 1.5, z + s * r * .5)],
             [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)], leaf)


def island(eye):
    sky(T["Haze"], "2F8FDC", 1.0, (.25, T["Sky"]))
    block((0, -1, -4), (70, 2, 56), P("Leaf", 0), chamfer=0)
    for _ in range(60):
        x, z = rng.uniform(-34, 34), rng.uniform(-30, 12)
        rock((x, -.1, z), (rng.uniform(1.4, 3.4), .16, rng.uniform(1.4, 3.4)), rng, P("Sunleaf", 0) if rng.random() < .5 else P("Leaf", 0), detail=1)
    block((0, -1.7, -200), (900, 2, 420), P("Lagoon", 0, rough=.25), chamfer=0)
    for x, z, s in ((-33, -30, 9), (-24, -36, 12), (-40, -20, 8), (32, -34, 11), (42, -28, 9), (6, -80, 14), (70, -90, 20), (-80, -90, 22)):
        rock((x, s * .3, z), (s, s * rng.uniform(1.1, 1.8), s), rng, P("Basalt"), detail=2)
        rock((x, s * 1.35, z), (s * .8, s * .3, s * .8), rng, P("Leaf"), detail=1)
    for x, z, h in ((-22, -16, 13), (24, -18, 14), (33, -12, 11), (-31, -9, 12)):
        palm((x, 0, z), h, rng.choice((-.18, .2)))
    white = paint("Cloud", "FFFFFF", .9, glow=.25, edge=0)
    for x, y, z, s in ((-60, 46, -170, 12), (30, 56, -180, 14), (90, 40, -170, 11), (-120, 36, -170, 13)):
        cloud((x, y, z), s, rng, white)
    for _ in range(12):
        x, z = rng.choice((-1, 1)) * rng.uniform(13, 26), rng.uniform(-10, 4)
        for i in range(6):
            a = i * 1.05
            block((x + math.cos(a) * .5, .7, z + math.sin(a) * .5), (.3, 1.6, .3), P("Bloom"), i * 60, (.1, .1), .02)


def sun(eye, power=1):
    d = bpy.data.lights.new("Sun", "SUN")
    d.energy, d.angle, d.color = 3.4 * power, .02, linear("FFF1D6")
    o = bpy.data.objects.new("Sun", d)
    scene.collection.objects.link(o)
    o.rotation_euler = (AXES @ V((14, -26, -17))).to_track_quat("-Z", "Y").to_euler()


def bills(points, size):
    """Dollars: bent green notes, so nobody takes them for food or for coins."""
    note, rim, mark = (paint("Bill" + k, T[k], .5, glow=g, edge=0) for k, g in (("Leaf", .35), ("Canopy", 0), ("Sunleaf", .5)))
    for p in points:
        b = set(scene.objects)
        bend, n = rng.uniform(.12, .3), 5
        for wide, high, thick, mat in ((3.1, 1.62, .1, rim), (2.8, 1.32, .16, note)):
            v = [(wide * (i / n - .5), s * high / 2, t * thick / 2 + bend * math.cos((i / n - .5) * 3.1)) for t in (1, -1) for s in (1, -1) for i in range(n + 1)]
            k = n + 1
            f = [(i, i + k, i + k + 1, i + 1) for i in range(n)] + [(i + 2 * k, i + 2 * k + 1, i + 3 * k + 1, i + 3 * k) for i in range(n)]
            f += [(i, i + 1, i + 2 * k + 1, i + 2 * k) for i in range(n)] + [(i + k, i + 3 * k, i + 3 * k + 1, i + k + 1) for i in range(n)]
            mesh("Bill", v, f + [(0, 2 * k, 3 * k, k), (n, n + k, n + 3 * k, n + 2 * k)], mat)
        block((0, 0, bend), (.8, .8, .3), mark, 0, chamfer=.18)
        moved(b, p, rng.uniform(-50, 50), rng.uniform(-35, 35), size)


def tower(x, z, w, d, h, wall, lit=.0, floor=3.4):
    b = set(scene.objects)
    block((0, h / 2, 0), (w, h, d), wall, chamfer=.15)
    block((0, h + .3, 0), (w + .7, .7, d + .7), P("Ceramic"), chamfer=.1)
    block((w * .2, h + 1.4, 0), (w * .3, 2, d * .3), P("Shelf"), chamfer=.1)
    glass = paint("Glass", "4AA6D8", .15, edge=0)
    for f in range(int(h // floor)):
        y = 2.2 + f * floor
        if y + 1.2 > h:
            break
        n = max(2, int(w // 2.6))
        for i in range(n):
            block(((i + .5) / n * w - w / 2, y, d / 2), (w / n * .62, floor * .55, .16), glass, chamfer=0)
        n = max(2, int(d // 2.6))
        for i in range(n):
            for s in (-1, 1):
                block((s * w / 2, y, (i + .5) / n * d - d / 2), (.16, floor * .55, d / n * .62), glass, chamfer=0)
    return b


def oven(at):
    b = set(scene.objects)
    block((0, 2.4, 0), (7, 4.8, 5), P("Ceramic"), chamfer=.3)
    block((0, 5.2, 0), (7.6, .9, 5.6), P("Build"), chamfer=.2)
    block((-.2, 2.2, 2.6), (3.4, 2.4, .5), paint("Oven", T["Feed"], glow=1.6, edge=0), chamfer=.1)
    block((2, 7.6, -.6), (1.4, 4.4, 1.4), P("Hull"), chamfer=.1)
    moved(b, at, -18)


def ball(at, size, mat, detail=2):
    return rock(at, size, random.Random(1), mat, chips=.04, detail=detail, name="Ball")


def mech(at, turn, high, gear, hit=0):
    """A training mech: yellow, a blue core and boxing gloves, so nobody takes it for the army. gear 1 to 3."""
    b = set(scene.objects)
    skin, dark, white, glove = P("Build", .5), P("Hull"), P("Ceramic"), P("Ocean", .6)      # not orange: a round orange thing is food
    core = paint("MechCore", T["Charge"], glow=3, edge=0)
    wide = (1.25, 1.1, 1)[gear - 1]
    for s in (-1, 1):
        block((s * 1.25 * wide, .45, .25), (1.7, .9, 2.5), dark, chamfer=.2)
        block((s * 1.2 * wide, 1.9, 0), (1, 2.4, 1.1), white, chamfer=.18)
        block((s * 1.2 * wide, 2.0, .5), (1.2, .9, .6), skin, chamfer=.15)
    block((0, 3.3, 0), (2.7 * wide, 1, 1.7), dark, chamfer=.2)
    block((0, 5.5, 0), (4.1 * wide, 3.7, 2.9), skin, chamfer=.6)
    ball((0, 5.5, 1.35), 1.0, dark)
    ball((0, 5.5, 1.75), .78, core)
    block((0, 8.2, .1), (2.1, 1.6, 1.9), white, chamfer=.35)
    block((0, 8.25, 1.05), (1.6, .55, .2), core, chamfer=.05)
    block((0, 9.3, 0), (.22, .9, .22), dark, chamfer=.02)
    ball((0, 9.85, 0), .3, glove, 1)
    arms = ((-1, 78 - hit * 30, -10), (1, 40 + hit * 20, 14))
    for s, lift, out in arms:
        q = AXES @ shift((s * 2.5 * wide, 6.7, .1)) @ rot(-lift, s * out, 0)
        ball((s * 2.45 * wide, 6.7, 0), 1.05, white)
        for at0, size, mat in (((0, -1.5, 0), (.95, 2.4, .95), dark), ((0, -3.1, 0), (1.35, 1.2, 1.35), white)):
            o = block((0, 0, 0), size, mat, chamfer=.16)
            o.matrix_world = q @ shift(at0) @ BACK
        o = ball((0, 0, 0), (1.2, 1.35, 1.2) if gear == 1 else (1.45, 1.6, 1.45), glove)
        o.matrix_world = q @ shift((0, -4.5, 0)) @ BACK
    if gear > 1:
        for s in (-1, 1):
            block((s * 2.9 * wide, 7.7, 0), (2.1, 1.5, 2.6), skin, chamfer=.35, taper=(.75, .75))
        block((0, 3.6, 1.0), (1.9, 1.6, .5), skin, chamfer=.15)
    if gear > 2:
        for s in (-1, 1):
            block((s * 1.75, 9.1, -1.7), (.9, 5.2, .9), white, chamfer=.15)
            block((s * 1.75, 11.8, -1.7), (1.1, .5, 1.1), core, chamfer=.08)
            block((s * 1.0, 9.5, .1), (.4, 1.5, .5), skin, chamfer=.05, taper=(.3, .3))
        block((0, 7.55, 1.2), (3.2, .5, .9), white, chamfer=.1)
    moved(b, at, turn, -12 * hit, high / 10)


if name == "feed":
    eye = (-9.5, 6.6, 17)
    island(eye)
    camera(eye, (-.6, 4.0, 0), 45)
    where = voltide_at("Hatchling", {"Head": (-7, -12, 5), "Neck": (-6, -4, 0), "Jaw": (30, 0, 0), "ArmR": (-62, 0, 24), "ArmL": (-66, 6, -22), "Chest": (6, 0, 0), "Tail": (-8, 26, 0)}, (3.2, 0, 0), -52)
    person((-6.6, 0, 3.6), 113, 105)
    food, wrap = paint("Food", T["Feed"], .4, glow=.35, edge=.5), P("Ceramic")
    a, m = V((-4.4, 5.0, 2.9)), where("Mouth") + V((-1.4, .5, .7))
    for i, u in enumerate((.12, .42, .72, 1)):
        p = a.lerp(m, u) + V((0, 6.4 * u * (1 - u), 0))
        block(p, (.95, .95, .95), food, 25 + i * 40, chamfer=.16)
        block(p, (1.02, .22, 1.02), wrap, 25 + i * 40, chamfer=.02)
    oven((13, 0, -9))

elif name == "train":       # The same lawn as in "feed": he trains where he waits for his food.
    eye = (-9.5, 7, 18)
    island(eye)
    camera(eye, (1.0, 4.3, 0), 42)
    oven((14.5, 0, -12))
    voltide_at("Hatchling", {"Head": (4, -18, 5), "Neck": (-2, -8, 0), "Jaw": (30, 0, 0), "ArmR": (-82, 0, 20), "ArmL": (-60, 6, -30), "ClawR": (-20, 0, 0), "Chest": (14, 0, 0), "Tail": (-8, -30, 0)}, (-2.6, 0, .8), 48)
    for i in range(12):                     # the hatch the mech comes out of
        a = i * 30
        block((5.4 + 3.5 * math.cos(math.radians(a)), .1, 1.6 + 3.5 * math.sin(math.radians(a))), (1.5, .5, 1), P("Build" if i % 2 else "Hull", 0), -a + 90, chamfer=.05)
    mech((5.4, 0, 1.6), -60, 9.2, 1, 1)
    burst = paint("Burst", "FFF3C4", glow=3, edge=0)
    shards((2.1, 5.4, 2.6), 26, (1.5, 1.5, 1.2), .3, rng, burst)
    for i in range(12):                     # plates that come off
        o = block((0, 0, 0), (rng.uniform(.4, .8), rng.uniform(.4, .9), .16), P("Build" if i % 3 else "Ceramic"), chamfer=.03)
        o.matrix_world = AXES @ shift((7.6 + rng.gauss(0, 1.8), rng.uniform(1.5, 8), 2.6 + rng.gauss(0, 1.2))) @ rot(rng.uniform(0, 180), rng.uniform(0, 180), rng.uniform(0, 180)) @ BACK
    bills([(-4.45, 9.3, 1.6), (-1.75, 9.45, 1.5), (-2.9, 8.15, 1.4)], .6)       # against the sky: green on palm leaves is lost
    person((-9.4, 0, -3.6), 78, 150)

elif name == "mechs":       # Each stage has its own, smaller than the Kaiju. True to scale, each pair on a lawn as long as the habitat (74).
    eye = (-15, 30, 178)
    island(eye)
    for o in [o for o in scene.objects if o.type == "MESH" and not o.name.startswith(("Block", "Cloud"))]:
        bpy.data.objects.remove(o)
    for o in [o for o in scene.objects if o.name.startswith("Block")]:
        bpy.data.objects.remove(o)
    camera(eye, (-15, 18, 0), 66)
    block((0, -1.2, -100), (900, 2, 420), P("Lagoon", 0), chamfer=0)
    for x, w in ((-94, 42), (-39, 60), (38, 84)):
        block((x, -.3, 0), (w, .8, 52), P("Leaf", 0), chamfer=.1)
    fight = {"Neck": (-8, 0, 0), "Head": (2, 0, 4), "Jaw": (28, 0, 0), "ArmR": (-66, 0, 24), "ArmL": (-44, 6, -26), "ClawR": (-20, 0, 0), "Chest": (8, 0, 0), "Tail": (-8, -20, 0)}
    for form, x, mx, high, gear, bevel in (("Hatchling", -100, -86, 9, 1, .03), ("Adult", -50, -23, 18, 2, .055), ("Evolved", 24, 64, 29, 3, .09)):
        voltide_at(form, fight, (x, 0, 0), 70, bevel)
        mech((mx, 0, 0), -60, high, gear)

elif name == "smash":
    eye = (-19, 7, 38)
    area("Front", (-14, 16, 40), (-2, 14, 0), 12, 26000, "FFF1D6")
    sky(T["Haze"], "2F8FDC", 1.0, (.25, T["Sky"]))
    camera(eye, (4.4, 13.6, 0), 36)
    block((0, -1, -90), (600, 2, 360), P("Shelf", 0), chamfer=0)
    block((0, .03, -60), (22, .1, 220), P("Hull", 0), chamfer=0)
    for i in range(18):
        block((0, .1, 36 - i * 9), (.6, .06, 4.4), P("Build", 0), chamfer=0)
    for s in (-1, 1):
        block((s * 13.4, .2, -60), (4.6, .6, 220), P("Ceramic", 0), chamfer=.05)
    voltide_at("Adult", {"Chest": (4, 14, 0), "Neck": (-12, 4, 0), "Head": (0, 4, 6), "Jaw": (34, 0, 0), "ArmL": (-96, 0, -46), "ClawL": (-18, 0, 0), "ArmR": (-38, 0, 34), "ClawR": (-30, 0, 0), "Tail": (-10, -34, 0)}, (-2, 0, 0), 8, .055)
    walls = [P(k) for k in ("Brick", "Peach", "Clay", "Twilight", "River", "Porch")]
    for i, (x, z, w, d, h) in enumerate(((-24, -14, 13, 13, 24), (-25, -34, 14, 14, 38), (-24, -58, 13, 16, 30), (25, -32, 14, 14, 34), (24, -56, 14, 16, 46), (-44, -40, 14, 14, 52), (46, -44, 15, 15, 56), (-26, -90, 16, 16, 58), (26, -92, 16, 16, 64), (-52, -90, 16, 16, 40), (56, -92, 18, 18, 44), (0, -150, 26, 18, 74), (-34, -140, 20, 18, 60), (36, -140, 20, 18, 52))):
        moved(tower(x, z, w, d, h, walls[i % 6]), (x, 0, z))
    b = tower(0, 0, 12, 12, 13, walls[1])
    moved(b, (24, 0, -6), 0)
    b = tower(0, 0, 11.5, 11.5, 13, walls[1])            # the upper half comes down
    for o in [o for o in scene.objects if o not in b]:
        o.matrix_world = AXES @ shift((22.6, 15, -5.4)) @ rot(6, 8, 21) @ BACK @ o.matrix_world
    dust = paint("Dust", "EADBC2", .95, glow=.1, edge=0)
    for x, y, z, s in ((20, 14.5, 0, 4.6), (26, 14, 2, 4), (17, 1, 4, 3.6), (24, 1, 4, 4.4), (30, 2, 2, 4)):
        cloud((x, y, z), s, rng, dust, 6)
    for i in range(50):
        rock((17 + rng.gauss(0, 5), max(.3, rng.uniform(-6, 24)), 4 + rng.gauss(0, 4)), rng.uniform(.3, 1.3), rng, walls[1] if i % 3 else P("Ceramic"), detail=1)
    bills([(8 + rng.uniform(-3, 9), 9 + i * 1.75, 9 + rng.uniform(-3, 5)) for i in range(9)], 1.05)
    for x, z, t, k in ((-10, 14, 28, 1), (8.6, 19, -30, .95)):              # tanks, built from our own blocks
        b = set(scene.objects)
        green, dark = P("Canopy"), P("Ink")
        block((0, 1.5, 0), (4.4, 1.5, 6.6), green, chamfer=.25)
        for s in (-1, 1):
            block((s * 2.3, 1, 0), (1.1, 1.8, 7.2), dark, chamfer=.3)
        block((0, 2.9, .3), (2.8, 1.4, 3.2), green, chamfer=.3)
        block((0, 3, -3.4), (.5, .5, 5), dark, chamfer=.05)
        moved(b, (x, 0, z), t, 0, k)

else:
    eye = (-11, 8.2, 20)
    island(eye)
    camera(eye, (.6, 4.7, 0), 38)
    block((5, .1, -3), (26, .4, 17), P("Shelf"), chamfer=.1)
    for x in (-6, 0, 6, 12, 17):
        block((x, .35, 5.1), (2.6, .12, .7), P("Build", 0), chamfer=0)
    hot = paint("Hot", T["Feed"], glow=2.4, edge=0)
    block((8.4, 3.2, -4), (9, 6, 6), P("Ceramic"), -12, chamfer=.35)             # the press, brand new
    block((8.4, 6.6, -4), (9.8, 1, 6.8), P("Build"), -12, chamfer=.25)
    block((7.2, 3, -.8), (4.6, 3, .6), hot, -12, chamfer=.15)
    for s in (-1, 1):
        block((8.4 + s * 3, 9.6, -4.4), (1.8, 5.4, 1.8), P("Hull"), -12, chamfer=.15)
        block((8.4 + s * 3, 12.4, -4.4), (2.3, .7, 2.3), paint("Pipe", T["Charge"], glow=2.2, edge=0), -12, chamfer=.1)
    block((-.2, 1.1, .6), (7.4, 1, 2.6), P("Hull"), -12, chamfer=.15)
    for i in range(4):
        block((-3 + i * 1.75, 2.15, 1.1 - i * .37), (1, 1, 1), paint("Food", T["Feed"], .4, glow=.35, edge=.5), i * 17, chamfer=.16)
    person((.2, 0, 6.6), 160, 120)
    voltide_at("Hatchling", {"Head": (-10, 20, 6), "Neck": (-4, 8, 0), "Jaw": (18, 0, 0), "ArmR": (-120, 0, 34), "ArmL": (-122, 6, -34), "Chest": (-4, 0, 0), "Tail": (-8, 26, 0)}, (-8.4, 0, .4), 24)
    shards((8.4, 8, 0), 30, (7, 4, 3), .2, rng, paint("Confetti", T["Build"], glow=1, edge=0))

sun(eye, 1)
tag = os.path.join(folder, name)
save(develop(shot(tag + "-tmp.exr"), bloom=.22, gain=1.05, sat=1.12), tag + ".png")
