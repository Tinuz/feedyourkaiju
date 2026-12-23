# Botanical: root legs and vine arms. A walking tree with a flytrap for a head that lashes out with its vines.
from kaijukit import *

ROOTS = (("1", (1.7, 5.8, 1.3), (4.4, 6.6, 3.6), (5.7, 0, 6.4), 0), ("2", (1.7, 5.8, -1.4), (4.3, 6.8, -4.0), (5.4, 0, -7.0), .5))


def build(T):
    black = (0, 0, 0)
    bark = mix(T["Clay"], black, .45)
    b = Body("Botanical", {
        "Deep": mix(bark, black, .45), "Skin": bark, "Limb": T["Leaf"], "Back": mix(T["Canopy"], black, .1),
        "Plate": mix(T["Leaf"], T["Canopy"], .5), "Light": T["Sunleaf"], "Pale": mix(T["Sunleaf"], T["Paper"], .4), "Energy": T["Bloom"], "Bone": T["Ceramic"],
        "Accent": mix(T["Bloom"], T["Lilac"], .25), "Spark": T["Iris"], "Mouth": mix(T["Bloom"], T["Danger"], .35)}, 17)
    b.joint("Hips", "Base", (0, 6.0, 0))
    b.joint("Chest", "Hips", (0, 9.2, 0))
    b.joint("Neck", "Chest", (0, 14.0, .4))
    b.joint("Head", "Neck", (0, 17.4, 1.2))
    b.joint("Jaw", "Head", (0, 17.0, 1.8))
    for s, k in SIDES:
        b.joint("Petal" + k, "Neck", (.9 * s, 16.2, .8))
        b.joint("Arm" + k, "Chest", (2.9 * s, 13.0, .5))
        b.joint("Claw" + k, "Arm" + k, (6.0 * s, 11.6, 1.6))
        b.joint("Hand" + k, "Claw" + k, (7.0 * s, 7.8, 3.2))
        for n, hip, knee, tip, phase in ROOTS:
            m = lambda p: (p[0] * s, p[1], p[2])
            b.joint("Leg" + n + k, "Hips", m(hip))
            b.joint("Shin" + n + k, "Leg" + n + k, m(knee))
            b.joint("Foot" + n + k, "Shin" + n + k, (tip[0] * s, 1.1, tip[2]))
            b.leg(n + k, ("Leg" + n + k, "Shin" + n + k, "Foot" + n + k), (tip[0] * s, 1.1, tip[2]), phase if s < 0 else phase + .5)

    def moss(n, c):
        return "Back" if n.y > .45 else "Skin"
    # Trunk
    b.tube("Hips", moss, [((0, 4.0, 0), 1.5, 1.6), ((0, 6.0, 0), 2.6, 2.6), ((0, 8.2, 0), 2.2, 2.1), ((0, 9.8, .1), 2.0, 1.9)], n=8, rough=.22)
    b.tube("Chest", moss, [((0, 8.8, 0), 2.1, 2.0), ((0, 11.2, .3), 2.9, 2.5), ((0, 13.4, .4), 3.0, 2.4), ((0, 15.0, .4), 1.7, 1.6)], n=9, rough=.22)
    # A heart of sap behind split bark
    b.gem("Chest", "Energy", (0, 11.9, 2.35), (1.15, 1.7, .75), (6, 0, 0))
    b.hull("Chest", "Deep", [(1.0, 14.2, 2.2), (2.1, 12.2, 2.3), (1.0, 9.8, 2.2), (.55, 13.8, 2.9), (1.25, 12.0, 3.1), (.55, 10.1, 2.8), (2.4, 12.2, 1.4)], mirror=False)
    b.hull("Chest", "Deep", [(-1.0, 14.2, 2.2), (-2.1, 12.2, 2.3), (-1.0, 9.8, 2.2), (-.55, 13.8, 2.9), (-1.25, 12.0, 3.1), (-.55, 10.1, 2.8), (-2.4, 12.2, 1.4)], mirror=False)
    for y, x, z in ((7.6, 1.3, 1.9), (6.4, -1.2, 2.3)):
        b.gem("Hips", "Energy", (x, y, z), (.24, .95, .22), (0, 0, 14 if x > 0 else -12))
    # Neck: a green stem in a collar of petals
    b.tube("Neck", "Limb", [((0, 13.6, .2), 1.4, 1.35), ((0, 15.8, .3), 1.05, 1.0), ((0, 17.6, 1.2), 1.2, 1.1)], n=7)
    for s, k in SIDES:
        for a, l, w in ((14, 5.0, 1.35), (58, 5.2, 1.4), (102, 4.8, 1.35), (150, 3.8, 1.2)):
            t = math.radians(a)
            way = V((math.sin(t) * s, math.cos(t) * .95, -.42)).normalized()
            root = V((0, 16.3, .7)) + V((way.x, way.y, 0)) * .8
            b.spike("Petal" + k, "Accent", root, root + way * l, w, n=4, flat=.3, bulge=.45, ref=(0, .3, 1))
            b.spike("Petal" + k, "Pale", root + V((0, 0, .22)), root + way * l * .55 + V((0, 0, .26)), w * .5, n=4, flat=.3, bulge=.3, ref=(0, .3, 1))
    # Head: a flytrap
    b.hull("Head", lambda n, c: "Plate" if n.y > .1 else "Limb", [(1.3, 18.6, .6), (2.6, 18.2, 2.2), (3.1, 17.6, 4.6), (2.4, 17.4, 7.0), (1.0, 17.4, 8.4), (1.2, 20.0, 2.0), (1.7, 20.0, 4.4), (1.1, 19.1, 7.0), (1.4, 17.4, .8), (.5, 20.6, 3.2)])
    b.hull("Head", "Mouth", [(1.2, 17.5, 1.6), (2.5, 17.35, 4.6), (1.9, 17.3, 6.8), (.8, 17.3, 7.9), (1.6, 17.0, 3.0), (1.4, 16.95, 5.8)])
    b.hull("Jaw", lambda n, c: "Limb" if n.y < .1 else "Plate", [(1.3, 16.9, .9), (2.7, 16.9, 2.6), (2.9, 16.6, 4.8), (2.2, 16.5, 6.8), (.9, 16.5, 8.0), (1.4, 15.0, 1.8), (1.7, 14.8, 4.4), (1.0, 15.2, 6.8)])
    b.hull("Jaw", "Mouth", [(1.2, 16.95, 1.8), (2.3, 16.75, 4.6), (1.7, 16.65, 6.5), (.7, 16.65, 7.5), (1.4, 17.05, 3.2)])
    b.teeth("Head", [(x * s, 17.45, z) for s in (-1, 1) for x, z in ((2.85, 3.6), (2.95, 5.0), (2.5, 6.5), (1.6, 7.8), (.5, 8.4))], (0, -1.15, .25), .32)
    b.teeth("Jaw", [(x * s, 16.6, z) for s in (-1, 1) for x, z in ((2.75, 4.2), (2.6, 5.6), (2.0, 6.95), (1.0, 7.9))], (0, 1.1, .25), .3)
    for s, k in SIDES:
        b.gem("Head", "Spark", (2.15 * s, 18.75, 5.0), (.42, .42, .9), (10, -16 * s, 0))
        b.extra, b.stem = True, (1.0 * s, 19.8, 2.0)
        b.horn("Head", "Skin", [(1.0 * s, 19.8, 2.0), (2.4 * s, 21.6, 1.0), (2.9 * s, 23.6, 1.6), (4.2 * s, 25.4, 1.0)], .62, n=5)
        b.horn("Head", "Skin", [(2.35 * s, 21.4, 1.0), (4.0 * s, 22.2, .2), (5.0 * s, 23.8, -.2)], .42, n=4)
        b.horn("Head", "Skin", [(2.75 * s, 23.0, 1.4), (2.0 * s, 24.4, 2.2), (2.1 * s, 25.8, 2.4)], .36, n=4)
        for c, d in (((4.2, 25.2, 1.0), (1.4, .6, -.8)), ((5.0, 23.6, -.2), (1.3, -.1, -.9)), ((2.1, 25.6, 2.4), (-.5, 1.1, .8))):
            a = V((c[0] * s, c[1], c[2]))
            b.spike("Head", "Light", a, a + V((d[0] * s, d[1], d[2])) * 1.3, .5, n=4, flat=.4, bulge=.4)
        b.stem = None
        # Shoulders full of leaves
        for x, y, z, tx, ty, tz, w in ((2.2, 14.0, .6, 5.8, 16.0, .2, 1.3), (2.4, 13.8, -.8, 5.2, 14.8, -4.0, 1.3), (1.2, 14.4, -1.4, 1.6, 16.0, -5.2, 1.3), (2.4, 13.6, 1.8, 5.2, 14.2, 4.0, 1.1)):
            b.spike("Chest", "Plate", (x * s, y, z), (tx * s, ty, tz), w, n=4, flat=.32, bulge=.4)
        b.extra = False
        # Vine arms: three parts, a thorny club at the end
        a, q, h, e = (V((x * s, y, z)) for x, y, z in ((2.7, 13.0, .4), (6.0, 11.6, 1.6), (7.0, 7.8, 3.2), (6.6, 4.4, 5.6)))
        b.tube("Arm" + k, "Limb", [(a, 1.25, 1.3), (a.lerp(q, .5) + V((0, .5, 0)), 1.1, 1.1), (q, .9, .9)], n=6)
        b.tube("Claw" + k, "Limb", [(q + V((0, .2, -.1)), .92, .92), (q.lerp(h, .5) + V((.3 * s, 0, 0)), .85, .85), (h, .75, .75)], n=6)
        b.tube("Hand" + k, "Limb", [(h + V((0, .3, -.1)), .75, .75), (h.lerp(e, .5) + V((.1 * s, -.1, .1)), .8, .8), (e, .9, .9)], n=6)
        b.hull("Hand" + k, "Back", [e + V(d) for d in ((-1.2, .4, -.4), (1.2, .4, -.4), (-1.1, -1.0, .2), (1.1, -1.0, .2), (0, 1.2, .4), (0, -1.4, 1.0), (-.9, .4, 1.6), (.9, .4, 1.6), (0, -.6, 2.2))], mirror=False)
        for d in ((-1, .3, .1), (1, .3, .1), (0, 1, .3), (0, -.9, .8), (-.55, .3, 1), (.55, .3, 1)):
            way = V(d).normalized()
            b.spike("Hand" + k, "Bone", e + V((0, 0, .5)) + way * .9, e + V((0, 0, .5)) + way * 2.5, .42, n=4)
        for i, (p, r) in enumerate(((a.lerp(q, .45), "Arm"), (q.lerp(h, .35), "Claw"), (q.lerp(h, .8), "Claw"))):
            b.spike(r + k, "Plate", p + V((.5 * s, .5, 0)), p + V((2.2 * s, 1.5 - i * .6, -.9)), .7, n=4, flat=.34, bulge=.4)
        # Roots
        for n, hip, knee, tip, _ in ROOTS:
            m = lambda p: V((p[0] * s, p[1], p[2]))
            h, q, f = m(hip), m(knee), m(tip)
            b.tube("Leg" + n + k, "Skin", [(h.lerp(q, -.1), 1.35, 1.4), (h.lerp(q, .5) + V((0, .3, 0)), 1.25, 1.35), (q, 1.05, 1.1)], n=6, ref=(0, 1, 0), rough=.12)
            b.tube("Shin" + n + k, "Skin", [(q + V((0, .5, 0)), 1.0, 1.05), (q.lerp(f, .35), 1.15, 1.2), (q.lerp(f, .72), .85, .9), (V((f.x, 1.1, f.z)), .7, .75)], n=6, ref=(0, 0, 1))
            b.hull("Foot" + n + k, "Skin", [f + V((x * r, y, z * r)) for x, z in ((1, .4), (.4, 1), (-.4, 1), (-1, .4), (-1, -.4), (-.4, -1), (.4, -1), (1, -.4)) for y, r in ((0, 1.0), (1.5, .72))], mirror=False)
            d = 1 if tip[2] > 0 else -1
            for dx, dz in ((1.7, .7), (.2, 2.0), (-1.2, 1.2)):
                b.horn("Foot" + n + k, "Deep", [f + V((0, 1.3, 0)), f + V((dx * .65 * s, .95, dz * .65 * d)), f + V((dx * 1.15 * s, .02, dz * 1.15 * d))], .62, n=4)
            b.spike("Shin" + n + k, "Plate", q.lerp(f, .12) + V((.6 * s, .2, 0)), q + V((2.0 * s, 1.5, .6 * d)), .75, n=4, flat=.34, bulge=.4)
    return b


def clips(b):
    stride, duty, length = 5.6, .66, 1.8

    def vines(p, k, x, y, z, bend=0):
        s = -1 if k == "L" else 1
        p.turn("Arm" + k, x, y * s, z * s).turn("Claw" + k, x * .8 + bend, y * .8 * s, z * .6 * s).turn("Hand" + k, x * .7 + bend, y * .7 * s, z * .5 * s)

    def idle(p, u):
        w = 2 * math.pi * u
        a, c = math.sin(w), math.sin(2 * w)
        p.move("Hips", 0, -.15 - .12 * c, 0).turn("Hips", 0, 0, 1.5 * a).turn("Chest", 1.2 * c, 2 * a, 2 * math.sin(w - .5)).turn("Neck", 0, 5 * a, 3 * math.sin(w - 1)).turn("Head", 2 * c, 6 * math.sin(w - .3), 3 * a)
        p.turn("Jaw", 8 + 5 * c).both("Petal", 0, 4 * math.sin(2 * w - .6), 4 * math.sin(2 * w - .6))
        for k, f in (("L", 0), ("R", 1.9)):
            p.turn("Arm" + k, 4 * math.sin(w + f), 0, 3 * math.sin(2 * w + f)).turn("Claw" + k, 7 * math.sin(w + f - .8), 0, 4 * math.sin(2 * w + f - .8)).turn("Hand" + k, 11 * math.sin(w + f - 1.6), 0, 6 * math.sin(2 * w + f - 1.6))

    def walk(p, u):
        w = 2 * math.pi * u
        s, c = math.sin(w), math.cos(2 * w)
        p.move("Hips", -.25 * math.cos(w), -.45 + .16 * c, 0).turn("Hips", 2, -4 * s, 3 * math.cos(w)).turn("Chest", 3 + 1.5 * math.sin(2 * w), 6 * s, -4 * math.cos(w - .4)).turn("Neck", 0, -2 * s, 3 * math.cos(w - .8))
        p.turn("Head", -4 + 2 * math.sin(2 * w - .6), -1 * s, 3 * math.cos(w - 1)).turn("Jaw", 8 + 4 * c).both("Petal", 0, 3 * math.sin(2 * w - 1), 3 * math.sin(2 * w - 1))
        for k, f in (("L", 1), ("R", -1)):
            p.turn("Arm" + k, 11 * s * f).turn("Claw" + k, 13 * math.sin(w - .7) * f - 5).turn("Hand" + k, 16 * math.sin(w - 1.4) * f - 5)
        walk_legs(p, u, stride, duty, 1.5, curl=16)

    def attack(p, t):
        # Both vines swing back like whips and crack forward, part after part.
        back = curve(t, (0, 0), (.5, 1), (.64, 0))
        lash = [snap(t, .5 + .05 * i, .66 + .05 * i) * curve(t, (.66 + .05 * i, 1), (.98 + .05 * i, .9), (1.6, 0)) for i in range(3)]
        hold = [curve(t, (0, 0), (.44 + .04 * i, 1), (.54 + .05 * i, 1), (.66 + .05 * i, 0)) for i in range(3)]
        p.move("Hips", 0, .5 * back - .9 * lash[0], -1.0 * back + 1.3 * lash[0]).turn("Hips", -7 * back + 6 * lash[0]).turn("Chest", -13 * back + 17 * lash[0]).turn("Neck", -8 * back + 10 * lash[1]).turn("Head", 4 * back - 12 * lash[1])
        p.turn("Jaw", 44 * curve(t, (.1, 0), (.5, 1), (.66, 1), (.78, .05), (1.5, 0)) + 6)
        spread = 26 * back - 14 * lash[0]
        p.turn("PetalL", 0, -spread * .6, -spread * .3).turn("PetalR", 0, spread * .6, spread * .3)
        for s, k in SIDES:
            p.turn("Arm" + k, -50 * lash[0], (62 * hold[0] - 34 * lash[0]) * s, (30 * hold[0] + 4 * lash[0]) * s)
            p.turn("Claw" + k, 10 * hold[1] - 30 * lash[1], (30 * hold[1] + 6 * lash[1]) * s, 20 * hold[1] * s)
            p.turn("Hand" + k, 12 * hold[2] - 14 * lash[2], 24 * hold[2] * s)

    return [Clip("Idle", 5, idle, every=3), Clip("Walk", length, walk, speed=stride / duty / length), Clip("Attack", 1.6, attack, loop=False, hit=.72, every=1)]


SCALE = (.95, 1.55)     # one factor for a first deployment and for a full-grown Kaiju
# Drafts for other growth stages: a start for a designer, not a finished form.
STAGES = {
    "Hatchling": dict(size=.42, extra=.4, Head=1.3, Jaw=1.3, Hand=.8, Petal=.7),
    "Evolved": dict(size=1.35, extra=1.3, Petal=1.35, Chest=1.08, Arm=.94),
}
