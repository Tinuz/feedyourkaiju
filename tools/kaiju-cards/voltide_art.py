# The three card pictures of Voltide: the picture that fills the card, and the Kaiju alone so it can break out of the frame.
#   blender --background --factory-startup --python-exit-code 1 --python tools/kaiju-cards/voltide_art.py -- <Hatchling|Adult|Evolved> <folder> [scale] [samples]
# scale 1 is 1500 x 2100. A quick look: 0.25 16.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from stage import *
import voltide

own = sys.argv[sys.argv.index("--") + 1:]
stage, folder = own[0], os.path.abspath(own[1])
scale, samples = float(own[2]) if len(own) > 2 else 1, int(own[3]) if len(own) > 3 else 160
os.makedirs(folder, exist_ok=True)
scene = start(samples, scale)
rng = random.Random({"Hatchling": 3, "Adult": 11, "Evolved": 21}[stage])
body = voltide.STAGES[stage](T)


def coat(bevel, energy, accent, iris, lift=1.25):
    """The colours of the model, a little brighter than in the game: a card is looked at in the hand."""
    m = {}
    for r, c in body.colors.items():
        up = tuple(min(255, round(v * lift)) for v in c)
        m[r] = paint(r, up, rough=.42, edge=.5, bevel=bevel, clear=.25)
    m["Pale"] = paint("Pale", body.colors["Pale"], rough=.28, edge=.6, bevel=bevel, clear=.5)
    m["Bone"] = paint("Bone", "FFF3DC", rough=.3, edge=0, clear=.5)
    m["Mouth"] = paint("Mouth", "8A2A4C", rough=.35, edge=.2, bevel=bevel, clear=.6)
    m["Energy"] = paint("Energy", "00D9FF", glow=energy, edge=0)
    m["Accent"] = paint("Accent", "12A6E0", rough=.12, glow=accent, edge=.9, bevel=bevel * 1.4, glowrgb="0A8CF0", clear=1)
    m["Spark"] = paint("Spark", "FFFFFF", glow=1.3, edge=0)
    m["Iris"] = paint("Iris", "FFB21E", glow=iris, edge=0)
    return m


def middle(role, D, at, turn=0, side=-1, joint=None):
    """Where the pieces of one colour are in this pose: an eye, the core."""
    p = [shift(at) @ rot(0, turn, 0) @ D[j] @ q for (j, r, _), tris in body.tris.items() if r == role and (joint is None or j == joint) for t in tris for q in t if side * q.x > 0 or side == 0]
    return sum(p, V((0, 0, 0))) / len(p)


def front(*obs):
    for o in obs:
        o["Front"] = 1


def fresh(before):
    return [o for o in scene.objects if o not in before]


if stage == "Evolved":      # It rises from the sea and the storm rises with it.
    pose = {"Chest": (6, 9, 0), "Neck": (-15, -15, 0), "Head": (-6, -10, 8), "Jaw": (34, 0, 0), "ArmL": (-6, -6, -50), "ClawL": (-34, 0, 0),
            "ArmR": (38, 0, 14), "ClawR": (-20, 0, 0), "Tail": (-30, 30, 0)}
    at = V((-2.6, -4.5, 0))
    kai, where = kaiju(body, body.turned(pose), coat(.09, 7, .34, 12), at, -3)
    camera((-20, 8, 41), (-1.7, 19.3, 5), 27.0, roll=-6).data.shift_y = -.325
    sky("3A2A78", "080B28", .8, (.3, "2A2468"))
    # The eye of the storm right behind its back: the brightest place in the picture, so the dark body stands out.
    halo("Eye", "2FB4F0", (-4, 14, -74), 62, 1.5, (-19, 8, 43), 2.0)
    halo("Core", "B8F6FF", (-6, 12, -70), 22, 2.2, (-19, 8, 43), 2.4)
    halo("Violet", "8A4DFF", (-34, 22, -80), 70, 1.5, (-19, 8, 43), 1.8)
    halo("Rose", "FF5FA8", (70, 8, -80), 52, 1.1, (-19, 8, 43), 1.8)
    dark, mid = paint("CloudDark", "2A2E6B", .9, edge=.12, bevel=.5), paint("CloudMid", "4B55A6", .9, edge=.12, bevel=.5)
    for i in range(26):
        a = -2.9 + 5.0 * i / 25
        r = rng.uniform(46, 60)
        cloud((14 + math.sin(a) * r * 1.0, 40 + math.cos(a) * r * .8, -72 + rng.uniform(-9, 14)), rng.uniform(12, 19), rng, dark if i % 3 else mid, 6)
    for i in range(9):
        cloud((-62 + i * 17, 74 + rng.uniform(-3, 8), -34 + rng.uniform(-8, 8)), rng.uniform(13, 18), rng, dark, 7)
    for i in range(11):     # low banks at the horizon
        cloud((-95 + i * 21, rng.uniform(1, 6), -120), rng.uniform(12, 18), rng, mid if i % 2 else dark, 6)
    thunder = light_only("Bolt", "BFF6FF", 26)
    for a, b, r in (((-36, 72, -52), (-46, 0, -62), .42), ((46, 74, -50), (58, 0, -66), .5), ((8, 78, -50), (0, 44, -8), .34), ((-14, 76, -40), (-7, 41, -6), .26)):
        bolt(a, b, r, rng, thunder, .15, 4)
    small = light_only("Arc", "9BF4FF", 16)
    tips = [where("Crown") + V((0, 5, -6)), where("Crown") + V((0, 13, -14)), where("Crown") + V((-2, 9, -18)), where("Crown") + V((0, 2, 0))]
    for a, b in zip(tips, tips[1:]):
        bolt(a, b, .09, rng, small, .22, 2)
    bolt(where("Mouth") + V((-1.0, 1.4, 1)), where("Mouth") + V((.6, -2.2, .4)), .06, rng, small, .25, 2)
    # Sea: hard facets, white where it breaks against the legs.
    sea, foam = paint("Sea", "0B4A78", .2, edge=.9, bevel=.16, clear=1), paint("Foam", "D9FAF1", .6, edge=0, glow=.12)
    n, step, verts, faces = 118, 2.3, [], []
    for i in range(n):
        for j in range(n):
            x, z = (i - n / 2) * step + rng.uniform(-.7, .7), (j - n / 2) * step - 40 + rng.uniform(-.7, .7)
            d = math.hypot(x - at.x, z)
            y = 1.5 * math.sin(x * .13 + z * .09) + 1.0 * math.sin(z * .21 - x * .05) + rng.uniform(-.75, .75) + 1.6 * math.exp(-((d - 15) / 5) ** 2) - 1.6 * smooth((z - 12) / 14)
            verts.append((x, y, z))
    faces = [t for i in range(n - 1) for j in range(n - 1) for q in [(i * n + j, i * n + j + 1, (i + 1) * n + j + 1, (i + 1) * n + j)] for t in ((q[0], q[1], q[2]), (q[0], q[2], q[3]))]
    front(mesh("Sea", verts, faces, sea))
    before = set(scene.objects)
    for i in range(46):
        a = i / 46 * 6.28
        r = 14.5 + rng.uniform(-1.6, 2.2)
        rock((at.x + math.sin(a) * r, 2.7 + rng.uniform(-.4, .8), math.cos(a) * r), rng.uniform(.8, 2.0), rng, foam, .6, detail=1)
    for x, z, h in ((-8.5, 9, 8), (9.5, 8, 9), (-13, 2, 7), (14, -2, 7)):
        shards((at.x + x, 4.5, z), 90, (3.2, h, 3.2), .42, rng, foam, 1.1)
    front(*fresh(before))
    # A boat for the scale: lamp on, headed the wrong way.
    before = set(scene.objects)
    hull, wood, lamp = paint("Hull", T["Barn"], .5, bevel=.05), paint("Cabin", T["Ceramic"], .5, bevel=.05), paint("Lamp", "FFC860", glow=30, edge=0)
    bx, by, bz = 11.2, 3.3, 9
    deck = [(-1.1, .7, -2.6), (1.1, .7, -2.6), (1.35, .8, .6), (.75, 1.05, 2.4), (0, 1.35, 3.6), (-.75, 1.05, 2.4), (-1.35, .8, .6)]
    keel = [(x * .62, -.7, z * .86) for x, _, z in deck]
    o = [mesh("Boat", deck + keel, [tuple(range(7)), tuple(range(13, 6, -1))] + [(i, i + 7, (i + 1) % 7 + 7, (i + 1) % 7) for i in range(7)], hull), block((0, 1.35, -.7), (1.3, 1.5, 1.8), wood), block((0, 2.2, -.7), (1.6, .22, 2.2), hull), block((0, 3.4, .5), (.12, 2.6, .12), wood), block((0, 4.8, .5), (.42, .42, .42), lamp),
         block((0, 1.5, .22), (.9, .5, .1), lamp)]
    for x in o:
        x.matrix_world = AXES @ shift((bx, by, bz)) @ rot(-9, 52, 6) @ BACK
    front(*o)
    see = V((-20, 8, 41))
    e = middle("Iris", body.turned(pose), at, -3)
    halo("EyeGlow", "FFB020", e + (see - e).normalized() * 1.2, 1.7, .62, see, 3.0)
    heart = [shift(at) @ rot(0, -3, 0) @ body.turned(pose)["Chest"] @ q for (j, r, _), tris in body.tris.items() if (j, r) == ("Chest", "Energy") for t in tris for q in t]
    heart = [q for q in heart if q.z > 5 and q.y < 12]      # the open core, not the lines on the shoulders
    c = sum(heart, V((0, 0, 0))) / len(heart) + V((2.9, -.4, .8))      # the arm hides the left half
    halo("CoreGlow", "3FD8FF", c + (see - c).normalized() * 6, 4.0, 1.9, see, 3.0)
    halo("Throat", "39D8FF", where("Mouth") + V((0, .2, -2.4)), 3.4, .9, (-20, 8, 41), 2.0)
    shine = shift((bx, by, bz)) @ rot(-9, 52, 6) @ V((0, 4.8, .5))
    halo("BoatGlow", "FF9A30", shine + (see - shine).normalized() * .6, 1.5, 1.6, see, 2.4)
    area("Boat", (bx, by + 5, bz + 1), (2, 18, 8), 1.5, 2600, "FFA03A")
    # Light.
    area("Key", (-34, 40, 46), (0, 22, 6), 14, 46000, "BFD8FF")
    area("RimL", (-40, 44, -30), (0, 26, 0), 12, 60000, "48D8FF")
    area("RimR", (42, 34, -26), (0, 24, 0), 12, 95000, "B07CFF")
    area("Warm", (34, 3, 30), (2, 16, 6), 10, 26000, "FF8A4A")
    area("Clouds", (10, 28, -46), (10, 60, -80), 40, 70000, "6FE0FF")
    look = dict(bloom=.42, gain=1.1, sat=1.2)

elif stage == "Adult":      # The first roar puts out every light in town.
    pose = {"Chest": (3, -8, 0), "Neck": (-14, -8, 0), "Head": (1, -10, 8), "Jaw": (35, 0, 0), "ArmL": (-80, 18, -26), "ClawL": (-6, 0, 0),
            "ArmR": (-22, 0, 48), "ClawR": (-34, 0, 0), "Tail": (-14, 30, 0)}
    at = V((0, 0, 0))
    kai, where = kaiju(body, body.turned(pose), coat(.055, 5, .5, 5, 1.3), at)
    eye = (-13, 3.6, 25)
    camera(eye, (.7, 13.2, 2), 27.2, roll=5).data.shift_y = -.122
    sky("FF7A3C", "3B2A80", 1.0, (.22, "E8467C"))
    halo("Sun", "FFB45A", (6, 16, -110), 62, 2.0, eye, 2.2)
    halo("Core", "FFE9B0", (6, 18, -108), 22, 2.8, eye, 2.6)
    halo("Pink", "FF4F9A", (-40, 34, -120), 80, 1.0, eye, 1.8)
    band, band2 = paint("Dusk1", "8A3F86", .9, edge=.15, bevel=.4), paint("Dusk2", "C7557F", .9, edge=.15, bevel=.4)
    for i in range(12):
        cloud((-90 + i * 17, 44 + rng.uniform(-8, 26), -112 + rng.uniform(-6, 6)), rng.uniform(8, 14), rng, band if i % 2 else band2, 6, .4)
    road, line, walk = paint("Road", "3A3560", .7, edge=.2), paint("Line", "E9C98A", .7, edge=0), paint("Walk", "6E5F92", .8, bevel=.08)
    front(block((0, -.5, -30), (18, 1, 160), road, chamfer=0))
    front(block((0, -.62, -30), (260, 1, 220), paint("Field", "3E4A6E", .9, edge=0), chamfer=0))
    for i in range(12):
        block((0, .02, 28 - i * 11), (.6, .06, 5), line, chamfer=0)
    for sx in (-1, 1):
        block((sx * 11, 0, -30), (4, .6, 160), walk, chamfer=.05)
    lit, out = paint("Lit", "FFC65C", glow=5, edge=0), paint("Out", "1B2140", .15, edge=.2, clear=1)
    walls = [paint("Wall%d" % i, c, .7, edge=.4, bevel=.08) for i, c in enumerate(("C98A8A", "B7A07E", "8F8CC0", "D0A06A", "9A7FA8"))]
    roofs = [paint("Roof%d" % i, c, .7, edge=.45, bevel=.08) for i, c in enumerate(("7A3350", "4C3A72", "8A4530"))]
    trim = paint("Trim", "EAD9D0", .6, bevel=.05)

    def house(x, z, w, d, h, turn, on, k):
        b4 = set(scene.objects)
        block((0, h / 2, 0), (w, h, d), walls[k % 5], chamfer=.12)
        rise = w * .42
        verts = [(-w / 2 - .5, h, d / 2 + .5), (w / 2 + .5, h, d / 2 + .5), (0, h + rise, d / 2 + .5), (-w / 2 - .5, h, -d / 2 - .5), (w / 2 + .5, h, -d / 2 - .5), (0, h + rise, -d / 2 - .5)]
        mesh("Gable", [(x0 * .92, y0, z0 * .93) for x0, y0, z0 in verts], [(0, 1, 2), (4, 3, 5)], walls[k % 5])
        for s in (-1, 1):
            tilt = math.degrees(math.atan2(rise, w / 2 + .5))
            r = block((0, 0, 0), (math.hypot(rise, w / 2 + .5) + .5, .45, d + 1.4), roofs[k % 3], chamfer=.08)
            r.matrix_world = AXES @ shift((s * (w / 4 + .25), h + rise / 2 + .1, 0)) @ rot(0, 0, -s * tilt) @ BACK
        block((w * .28, h + rise * .8, -d * .2), (.9, 2.4, .9), roofs[(k + 1) % 3])
        for f in range(max(1, int(h // 3))):
            for i in range(max(2, int(d // 2.6))):
                pz = (i + .5) / max(2, int(d // 2.6)) * d - d / 2
                for s in (-1, 1):
                    block((s * w / 2, 1.9 + f * 3, pz), (.12, 1.5, 1.2), lit if rng.random() < on else out, chamfer=0)
                    block((s * w / 2, 1.05 + f * 3, pz), (.34, .16, 1.5), trim, chamfer=0)
            for i in range(max(2, int(w // 2.4))):
                px = (i + .5) / max(2, int(w // 2.4)) * w - w / 2
                block((px, 1.9 + f * 3, d / 2), (1.1, 1.5, .12), lit if rng.random() < on else out, chamfer=0)
                block((px, 1.05 + f * 3, d / 2), (1.4, .16, .34), trim, chamfer=0)
        obs = [o for o in scene.objects if o not in b4]
        for o in obs:
            o.matrix_world = AXES @ shift((x, 0, z)) @ rot(0, turn, 0) @ BACK @ o.matrix_world
        return obs
    # Dark close by, still lit further away: the roar travels down the street.
    for i, (x, z, w, d, h, turn, on) in enumerate(((-19, -9, 8, 9, 7, 6, 0), (18.5, -4, 8, 10, 8, -5, 0), (-20, -24, 8, 10, 8, 0, .12), (20, -20, 9, 10, 7, 0, .15), (-20, -41, 9, 11, 8, 0, .5), (20, -38, 8, 10, 9, 0, .55),
                                                  (-20, -58, 9, 11, 9, 0, .9), (20, -56, 9, 11, 8, 0, .9), (-20, -76, 9, 11, 9, 0, .95), (20, -75, 9, 11, 10, 0, .95), (-34, -48, 9, 10, 9, 0, .7), (35, -46, 9, 10, 9, 0, .7), (-36, -72, 9, 10, 10, 0, .9), (36, -70, 9, 10, 11, 0, .9))):
        house(x, z, w, d, h, turn, on, i)
    steel = paint("Pole", "3B2E55", .5, bevel=.04)
    for z in (4, -14, -32, -50):        # lamps along the street: the near ones are out and spark
        for sx in (-1, 1):
            block((sx * 9.6, 3.6, z), (.3, 7.2, .3), steel, chamfer=.02)
            block((sx * 8.9, 7.1, z), (1.7, .22, .3), steel, chamfer=.02)
            block((sx * 8.3, 6.9, z), (.7, .3, .5), lit if z < -30 else out, chamfer=.02)
    tower = paint("Tower", "5E3D78", .8, bevel=.1)
    for a in (45, 135, 225, 315):
        block((31 + 2.6 * math.cos(math.radians(a)), 9, -60 + 2.6 * math.sin(math.radians(a))), (.5, 18, .5), tower)
    block((31, 21, -60), (8, 7, 8), tower, 22)
    block((31, 26, -60), (8.6, 3, 8.6), roofs[0], 22, (.2, .2))
    small, thunder = light_only("Arc", "9BF4FF", 18), light_only("Bolt", "C9F8FF", 26)
    c, m = where("Crown"), where("Mouth")
    for a, b in ((c + V((-2.0, 1.6, -3)), c + V((2.6, 2.4, -2.4))), (c + V((2.4, 2.2, -2.6)), c + V((6.4, 5.4, -4))), (c + V((-2.0, 2.0, -3)), c + V((-5.6, 7, -5))), (m + V((-.7, 1.6, 0)), m + V((.5, -.6, .3)))):
        bolt(a, b, .055, rng, small, .24, 3)
    for a, b in ((c + V((1.6, 1.8, -3)), (17.5, 13.2, -4)), (where("Tail") + V((-3, 4, -5)), (-18, 12.6, -9))):
        bolt(a, b, .09, rng, thunder, .16, 3)
    before = set(scene.objects)
    spark = paint("Sparks", "FFC25A", glow=9, edge=0)
    for x, y, z in ((8.3, 6.6, 4), (-8.3, 6.6, 4), (17, 12, -3), (-17.5, 11.6, -8)):
        shards((x, y, z), 34, (2.2, 2.4, 2.2), .13, rng, spark, .2)
    rubble = paint("Rubble", "6B5A86", .8, bevel=.06)
    for i in range(46):
        a = rng.uniform(0, 6.28)
        rock((math.sin(a) * rng.uniform(6, 13), rng.uniform(.1, .5), 3 + math.cos(a) * rng.uniform(5, 12)), rng.uniform(.25, .95), rng, rubble, .7, detail=1)
    shards((0, 7, 3), 60, (13, 8, 9), .24, rng, rubble)
    front(*[o for o in fresh(before) if o.name.startswith("Rock")])
    area("Key", (-22, 24, 30), (0, 13, 3), 9, 15000, "CFC4FF")
    area("RimR", (26, 22, -20), (0, 14, 0), 9, 36000, "FF9A4A")
    area("RimL", (-24, 26, -18), (0, 14, 0), 9, 26000, "FF5FA0").data.energy *= .6
    area("Low", (12, 1.5, 20), (0, 12, 3), 7, 5200, "3FE0FF")
    look = dict(bloom=.5, gain=1.06, sat=1.14)

else:                       # It follows anything that glows.
    pose = {"Head": (-5, -13, 7), "Neck": (-4, -3, 0), "Jaw": (3, 0, 0), "ArmR": (-128, 0, 52), "ArmL": (-44, 6, -20), "ClawR": (8, 0, 0), "ClawL": (-18, 0, 0), "Chest": (-5, 3, 0), "Tail": (-8, 26, 0)}
    at = V((0, 0, 0))
    kai, where = kaiju(body, body.turned(pose), coat(.03, 3.4, .55, .8, 1.45), at)
    eye = (-2.0, 6.2, 13.2)
    lamp_at = V((2.75, 7.35, 1.2))
    camera(eye, (.45, 5.1, .6), 37, roll=-4, blur=where("Head") + V((-.5, .6, 1.6)), stop=.2).data.shift_y = -.215
    sky("1C6E86", "0B1240", .9, (.3, "173A78"))
    halo("Moon", "8FE9E0", (-10, 21, -60), 24, 1.1, eye, 2.0)
    disc = halo("Disc", "F2FFF0", (-10, 22, -58), 6.4, 1.3, eye, .16)
    far, near = paint("Far", "1B4C78", .9, edge=.1, bevel=.3), paint("Near", T["Basalt"], .8, edge=.35, bevel=.08)
    for x, y, z, s in ((-22, 0, -46, 12), (-12, -3, -50, 11), (19, 1, -46, 14), (30, 3, -50, 17), (8, -5, -54, 11)):
        rock((x, y, z), (s, s * 1.25, s), rng, far, detail=2)
    star = light_only("Star", "DFFBFF", 5)
    for _ in range(46):
        shards((rng.uniform(-34, 34), rng.uniform(12, 42), -70), 1, (0, 0, 0), .32, rng, star)
    grass = [paint("Moss%d" % i, c, .85, edge=.25, bevel=.03) for i, c in enumerate(("1F7A5A", "2F9A5A", "157060"))]
    ground = rock((0, -7.86, -1), (12, 8, 11), rng, grass[0], chips=.05, detail=4, name="Hill")
    # Flat top under the feet: the hill is cut where it would swallow them.
    for v in ground.data.vertices:
        v.co.z = min(v.co.z, 0) - (0 if v.co.z > -.6 else 0)
    front(ground)
    tuft = lambda p, h, m, n=5: [mesh("Blade", [(p[0] + dx - .09, p[1], p[2] + dz), (p[0] + dx + .09, p[1], p[2] + dz), (p[0] + dx * 2.2, p[1] + h * k, p[2] + dz * 2)], [(0, 1, 2)], m)
                                 for dx, dz, k in [(rng.uniform(-.3, .3), rng.uniform(-.25, .25), rng.uniform(.6, 1.1)) for _ in range(n)]]
    before = set(scene.objects)
    for _ in range(170):
        a, r = rng.uniform(0, 6.28), rng.uniform(2.0, 8.5)
        x, z = math.sin(a) * r, math.cos(a) * r
        if z > 7.6:
            continue
        tuft((x, -.12, z), rng.uniform(.5, 1.15), rng.choice(grass))
    petals = [paint("Bloom%d" % i, c, .5, glow=g, edge=.2, bevel=.02) for i, (c, g) in enumerate((("D362CF", .5), ("B981FF", .7), ("28E4F2", 1.6)))]
    for x, z, k in ((-2.9, 2.0, 0), (-3.7, 1.2, 1), (3.2, 1.4, 1), (4.0, .4, 0), (-2.5, 3.1, 2), (2.7, 2.9, 2), (-4.6, -.6, 0), (5, -1.4, 1)):
        h = rng.uniform(.7, 1.3)
        block((x, h / 2, z), (.07, h, .07), grass[1], chamfer=0)
        for i in range(6):
            a = i / 6 * 6.28
            c0, s0 = math.cos(a), math.sin(a)
            mesh("Petal", [(x, h, z), (x + c0 * .3 - s0 * .13, h + .16, z + s0 * .3 + c0 * .13), (x + c0 * .52, h + .1, z + s0 * .52), (x + c0 * .3 + s0 * .13, h + .16, z + s0 * .3 - c0 * .13)], [(0, 1, 2, 3)], petals[k])
        block((x, h + .06, z), (.16, .14, .16), paint("Heart", "FFD14B", glow=1.5, edge=0), chamfer=.02)
    for x, y, z, s in ((-5.2, .1, -2.4, 1.5), (5.4, .2, -3.4, 2.1), (-3.4, -.1, 4.4, .7), (3.6, -.1, 4.6, .6)):
        rock((x, y, z), s, rng, near, .7, detail=2)
    front(*fresh(before))
    # Big leaves at the back and, out of focus, along the edges.
    def fern(p, lean, long, m, count=7, wide=.34):
        for i in range(count):
            a = (i / (count - 1) - .5) * 2.2 + lean
            pts, w = [], long * wide
            for u in (0, .3, .62, 1):
                pts.append(V((p[0] + math.sin(a) * long * u, p[1] + math.cos(a * .7) * long * (u - .42 * u * u) * 1.25, p[2] + .25 * long * u * math.cos(i * 1.7))))
            side = V((math.cos(a), -math.sin(a) * .6, .25)).normalized()
            v = [pts[0], pts[1] + side * w * .5, pts[2] + side * w * .42, pts[3], pts[2] - side * w * .42, pts[1] - side * w * .5, pts[1] - V((0, w * .22, 0)), pts[2] - V((0, w * .2, 0))]
            mesh("Leaf", v, [(0, 1, 6), (1, 2, 7, 6), (2, 3, 7), (3, 4, 7), (4, 5, 6, 7), (5, 0, 6)], m)
    leaf = [paint("Leaf%d" % i, c, .6, edge=.3, bevel=.03, clear=.3) for i, c in enumerate(("167062", "2B9A66", "1B5E7A"))]
    for x, z, l, s, k in ((-6.4, -4, .5, 4.6, 0), (6.8, -5, -.4, 5.2, 0), (-8.4, -7, .4, 6.4, 2), (9.4, -8, -.4, 7, 2), (0, -8, 0, 4.2, 2)):
        fern((x, -.4, z), l, s, leaf[k])
    before = set(scene.objects)
    fern((-6.3, 2.2, 7.4), .9, 3.6, leaf[2], 5)
    fern((3.9, .6, 8.2), -.8, 2.9, leaf[2], 5)
    front(*fresh(before))
    # The lantern: brass of the island, hanging from a hook just out of reach.
    brass, glass = paint("Brass", T["Build"], .3, .6, edge=.5, bevel=.03), paint("Flame", "FFA22E", glow=5, edge=0)
    x, y, z = lamp_at
    b4 = set(scene.objects)
    block((x, y, z), (.72, .92, .72), glass, 20, (.85, .85), .1)
    block((x, y + .62, z), (1.12, .3, 1.12), brass, 20, (.45, .45), .05)
    block((x, y - .56, z), (1.0, .2, 1.0), brass, 20, (1, 1), .05)
    for a in (65, 155, 245, 335):
        block((x + .55 * math.cos(math.radians(a - 45 + 25)), y, z + .55 * math.sin(math.radians(a - 45 + 25))), (.1, 1.0, .1), brass, 20, chamfer=0)
    block((x, y + 1.0, z), (.12, .6, .12), brass, chamfer=0)
    wood = paint("Post", "5B4668", .8, edge=.4, bevel=.03)
    block((x + .9, y + 1.45, z - .1), (3.0, .26, .26), wood)
    block((x + 2.2, y - 3.4, z - .1), (.36, 10.4, .36), wood)
    for o in fresh(b4):
        o.visible_shadow = False
        if not o.data.materials[0].name.startswith("Post"):
            o["Kaiju"] = 1      # the lantern hangs over the edge of the card as well
    halo("LampGlow", "FFA63C", (x, y, z + .5), 3.0, 1.5, eye, 2.4)
    area("Lamp", (x - .2, y - .1, z + .9), where("Head"), 1.0, 330, "FFA040")
    area("LampBack", (x, y, z - 1.5), (0, 3, -1), 1.6, 420, "FFA040")
    # Fireflies and dust of light.
    fly, blue = light_only("Fly", "FFD98A", 22), light_only("FlyBlue", "8FF6FF", 14)
    for i in range(44):
        p = (rng.uniform(-7, 7), rng.uniform(.6, 12), rng.uniform(-9, 6))
        shards(p, 1, (0, 0, 0), rng.uniform(.05, .11), rng, fly if i % 3 else blue)
    area("Key", (-5, 9, 13), (0, 5, 0), 4, 2300, "D6ECFF")
    area("RimL", (-7, 9, -7), (0, 5, 0), 4, 3400, "4FD8FF")
    area("RimR", (6, 10, -7), (0, 5, 0), 4, 1500, "9A7CFF")
    look = dict(bloom=.45, gain=1.12, sat=1.14)

tag = os.path.join(folder, stage.lower())
full = shot(tag + "-tmp.exr")
save(develop(full, **look), tag + "-beeld.png")
cut = alone(tag + "-tmp.exr")
a = np.clip(cut[..., 3:4], 0, 1)
# The cut-out is developed over the colours of the full picture, so both layers match where they overlap.
flat = cut[..., :3] / np.maximum(a, 1e-3)
save(develop(np.where(a > .02, flat, 0), **{**look, "bloom": 0}), tag + "-kaiju.png", a[..., 0])
