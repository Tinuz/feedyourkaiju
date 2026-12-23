# Insectoid: six legs and two scythes. A praying hunter that stands high on thin legs.
from kaijukit import *

LEGS = (("1", (1.7, 7.4, 2.4), (5.6, 10.6, 5.0), (7.6, 0, 7.6)), ("2", (2.1, 7.2, .2), (6.6, 11.2, -.2), (9.0, 0, -.4)), ("3", (1.8, 7.3, -2.0), (5.7, 10.8, -5.0), (7.8, 0, -8.6)))


def build(T):
    black = (0, 0, 0)
    dusk = T["Dusk"]
    b = Body("Insectoid", {
        "Deep": mix(dusk, black, .35), "Skin": mix(dusk, T["Lab"], .3), "Limb": mix(T["Twilight"], dusk, .25), "Back": mix(dusk, T["Lab"], .1),
        "Plate": mix(T["Lab"], dusk, .35), "Light": mix(T["Lilac"], T["Twilight"], .25), "Pale": mix(T["Lilac"], T["Paper"], .5), "Energy": T["Bio"], "Bone": T["Ceramic"],
        "Accent": T["Bloom"], "Spark": T["Sunleaf"], "Mouth": mix(T["Barn"], black, .5)}, 5)
    b.joint("Hips", "Base", (0, 7.4, 0))
    b.joint("Chest", "Hips", (0, 8.2, 2.8))
    b.joint("Neck", "Chest", (0, 13.4, 5.0))
    b.joint("Head", "Neck", (0, 14.6, 5.8))
    b.joint("JawL", "Head", (-.8, 13.7, 7.2))
    b.joint("JawR", "Head", (.8, 13.7, 7.2))
    b.joint("Tail", "Hips", (0, 7.8, -2.8))
    b.joint("Tail2", "Tail", (0, 9.4, -7.6))
    for s, k in SIDES:
        b.joint("Arm" + k, "Chest", (1.9 * s, 12.6, 5.0))
        b.joint("Claw" + k, "Arm" + k, (4.9 * s, 14.6, 8.4))
        for i, (n, hip, knee, tip) in enumerate(LEGS):
            m = lambda p: (p[0] * s, p[1], p[2])
            b.joint("Leg" + n + k, "Hips", m(hip))
            b.joint("Shin" + n + k, "Leg" + n + k, m(knee))
            b.leg(n + k, ("Leg" + n + k, "Shin" + n + k), m(tip), .5 * ((i + (s > 0)) % 2), foot=False)

    def shell(n, c):
        return "Plate" if n.y > .45 else "Skin"
    # Thorax and the upright front
    b.hull("Hips", shell, [(1.9, 9.2, 2.6), (2.5, 7.6, 2.4), (1.4, 6.0, 2.6), (2.3, 9.4, -1.2), (2.7, 7.6, -1.6), (1.5, 6.1, -2.2), (.9, 10.1, .6), (1.0, 9.0, -3.4), (1.0, 6.8, -3.4), (.8, 8.6, 3.8)])
    b.tube("Chest", "Skin", [((0, 7.6, 2.2), 1.7, 1.7), ((0, 9.8, 3.6), 1.35, 1.35), ((0, 12.2, 4.7), 2.0, 1.7), ((0, 13.8, 5.2), 1.2, 1.1)], n=8, ref=(0, .4, 1))
    b.hull("Chest", "Plate", [(1.5, 13.9, 4.4), (2.5, 12.8, 4.2), (2.1, 11.0, 3.2), (.9, 14.3, 4.8), (.8, 13.2, 2.6), (.6, 10.0, 2.0), (1.2, 10.0, 2.7)])
    for y, z, w in ((12.4, 6.35, 1.2), (11.0, 5.75, 1.0), (9.7, 5.05, .85)):
        b.gem("Chest", "Energy", (0, y, z), (w, .34, .34), (-22, 0, 0))
    b.tube("Neck", "Deep", [((0, 13.0, 4.8), .85), ((0, 14.8, 5.8), .75)], n=6)
    # Head: a triangle with two huge eyes
    b.hull("Head", shell, [(1.0, 16.3, 5.0), (2.0, 15.6, 5.4), (1.5, 14.4, 5.2), (.7, 16.2, 6.9), (1.3, 14.6, 7.5), (.6, 13.6, 7.9), (.7, 13.7, 5.6)])
    b.hull("Head", "Deep", [(.7, 14.2, 7.6), (.45, 13.2, 8.3), (.6, 13.2, 6.6), (.35, 14.5, 8.0)])
    for s, k in SIDES:
        b.gem("Head", "Spark", (1.85 * s, 15.2, 6.4), (.75, 1.15, .95), (-20, 26 * s, 18 * s))
        b.extra = True
        b.horn("Head", "Plate", [(.8 * s, 16.0, 5.6), (1.5 * s, 17.6, 4.6), (1.9 * s, 19.0, 4.8), (1.7 * s, 20.0, 5.8)], .55, n=4)
        b.extra = False
        b.horn("Jaw" + k, "Bone", [(.8 * s, 13.8, 7.0), (1.5 * s, 13.0, 8.2), (1.1 * s, 12.3, 9.2), (.25 * s, 12.1, 9.7)], .42, n=4)
        # Scythes
        b.tube("Arm" + k, "Limb", [((1.5 * s, 12.6, 4.8), .95), ((3.0 * s, 13.4, 6.4), 1.15, 1.1), ((4.9 * s, 14.8, 8.4), .7)], n=6)
        b.spike("Arm" + k, "Plate", (4.6 * s, 14.4, 7.9), (5.9 * s, 16.9, 7.2), .7, n=4, flat=.6)
        b.hull("Claw" + k, "Deep", [(4.4 * s, 15.3, 8.2), (5.5 * s, 15.3, 8.3), (4.4 * s, 13.8, 8.0), (5.5 * s, 13.8, 8.1), (4.6 * s, 14.7, 9.6), (5.3 * s, 14.7, 9.6), (4.7 * s, 13.4, 9.2), (5.2 * s, 13.4, 9.2)], mirror=False)
        x = 4.95 * s
        b.blade("Claw" + k, "Pale", [(x, 14.9, 8.6), (x, 15.3, 10.2), (x * .97, 14.2, 12.0), (x * .92, 11.8, 13.0), (x * .86, 8.4, 12.9), (x * .9, 10.8, 11.7), (x * .95, 12.4, 10.4), (x, 13.4, 9.0)], .42, .42)
        b.blade("Claw" + k, "Energy", [(x * .99, 13.5, 9.2), (x * .945, 12.5, 10.4), (x * .895, 10.9, 11.65), (x * .85, 7.9, 12.95), (x * .885, 10.3, 11.1), (x * .94, 12.0, 9.8)], .2, .4)
        # Legs
        for n, hip, knee, tip in LEGS:
            m = lambda p, t=0, up=0: V((p[0] * s, p[1] + up, p[2]))
            h, q, f = m(hip), m(knee), m(tip)
            b.tube("Leg" + n + k, "Limb", [(h.lerp(q, -.06), .85, .95), (h.lerp(q, .45), .75, 1.0), (q.lerp(h, -.05), .55, .6)], n=6, ref=(0, 1, 0))
            b.spike("Leg" + n + k, "Plate", h.lerp(q, .82), q + V((.7 * s, 2.0, 0)), .55, n=4, flat=.7)
            b.tube("Shin" + n + k, "Skin", [(q.lerp(f, -.04), .55, .6), (q.lerp(f, .3), .62, .7), (q.lerp(f, .72), .34, .4), (f, 0)], n=5, ref=(0, 0, 1))
            b.gem("Shin" + n + k, "Energy", q.lerp(f, .32) + V((.55 * s, .1, 0)), (.22, .95, .22), (0, 0, 12 * s))
    # Abdomen: plates that overlap, light between them
    b.tube("Tail", "Deep", [((0, 7.7, -2.2), 1.1, 1.1), ((0, 8.4, -4.6), 1.9, 1.7), ((0, 9.3, -7.8), 2.2, 2.0)], n=8)
    b.tube("Tail2", "Deep", [((0, 9.2, -7.2), 2.0, 1.9), ((0, 9.9, -9.8), 1.7, 1.6), ((0, 9.9, -12.2), .7, .7)], n=8)
    for joint, (y, z), w, h in (("Tail", (8.0, -3.3), 2.1, 2.0), ("Tail", (8.9, -5.7), 2.7, 2.5), ("Tail2", (9.6, -8.2), 2.6, 2.4), ("Tail2", (9.9, -10.5), 1.9, 1.8)):
        b.hull(joint, shell, [(w * .55, y + h, z + 1.0), (w, y + h * .35, z + 1.1), (w * .95, y - h * .45, z + .9), (w * .6, y + h * 1.05, z - 1.2), (w * 1.02, y + h * .4, z - 1.4), (w * .9, y - h * .4, z - 1.2), (0, y + h * 1.25, z - 1.5)])
        b.gem(joint, "Energy", (0, y - h * .3, z - 1.45), (w * .98, h * .5, .3))
    b.extra = True
    b.horn("Tail2", "Bone", [(0, 10.0, -11.8), (0, 10.9, -13.4), (0, 12.6, -14.2)], .6, n=5)
    for joint, y, z, h in (("Tail", 10.0, -4.4, 1.7), ("Tail", 11.6, -6.6, 2.2), ("Tail2", 12.4, -9.2, 2.0)):
        b.spike(joint, "Plate", (0, y - .2, z + .6), (0, y + h, z - 1.5), .6, n=4)
    b.extra = False
    return b


def clips(b):
    stride, duty, length = 7.0, .58, 1.0

    def idle(p, u):
        w = 2 * math.pi * u
        a, c = math.sin(w), math.sin(2 * w)
        p.move("Hips", .15 * a, -.3 + .22 * c, 0).turn("Chest", 2 * c, 4 * a, 0).turn("Neck", 0, 5 * a, 0)
        tick = curve(u % .5, (.0, 0), (.06, 1), (.2, 1), (.27, 0)) * (1 if u < .5 else -1)
        p.turn("Head", 3 * c, 8 * tick, 16 * tick).both("Jaw", 0, -9 - 8 * math.sin(6 * w))
        p.turn("ArmL", 4 * c, 0, 4 * a).turn("ArmR", 4 * c, 0, 4 * a).turn("ClawL", 7 * math.sin(2 * w - .6)).turn("ClawR", 7 * math.sin(2 * w - 1.4))
        p.turn("Tail", 3 * math.sin(2 * w - .8), 3 * a).turn("Tail2", 5 * math.sin(2 * w - 1.4), 4 * a)

    def walk(p, u):
        w = 2 * math.pi * u
        a, c = math.sin(w), math.cos(2 * w)
        p.move("Hips", 0, -.35 + .16 * c, 0).turn("Hips", 1.2 * math.sin(2 * w), 2 * a, 1.6 * math.cos(w))
        p.turn("Chest", 7 + 2 * math.sin(2 * w - .5), -3 * a).turn("Neck", -3).turn("Head", -4 - 2 * math.sin(2 * w - .5), 2 * a, 3 * a).both("Jaw", 0, -6 - 5 * math.sin(4 * w))
        p.turn("ArmL", 7 * a).turn("ArmR", -7 * a).turn("ClawL", 6 * math.sin(w - .7)).turn("ClawR", -6 * math.sin(w - .7))
        p.turn("Tail", 2.5 * math.sin(2 * w - 1), 3 * math.sin(w - .8)).turn("Tail2", 4 * math.sin(2 * w - 1.6), 4 * math.sin(w - 1.3))
        walk_legs(p, u, stride, duty, 2.4)

    def attack(p, t):
        # Folds back like a spring, then cuts crosswise: left first, right a beat later.
        wind = curve(t, (0, 0), (.36, 1), (.5, 0))
        cutL, cutR = snap(t, .36, .47) * curve(t, (.47, 1), (.75, .9), (1.2, 0)), snap(t, .46, .57) * curve(t, (.57, 1), (.8, .9), (1.2, 0))
        cut = max(cutL, cutR)
        p.move("Hips", 0, .9 * wind - 1.7 * cut, -1.8 * wind + 2.4 * cut).turn("Hips", -9 * wind + 9 * cut)
        p.turn("Chest", -20 * wind + 24 * cut, -16 * cutL + 24 * cutR).turn("Neck", 6 * wind - 6 * cut).turn("Head", 10 * wind - 16 * cut).both("Jaw", 0, -26 * wind + 8 * cut)
        for k, s, c in (("L", -1, cutL), ("R", 1, cutR)):
            p.turn("Arm" + k, -34 * wind + 20 * c, -20 * s * c, (24 * wind - 12 * c) * s)
            p.turn("Claw" + k, -58 * wind + 4 * c, -34 * s * c)
        p.turn("Tail", 16 * wind - 10 * cut).turn("Tail2", 18 * wind - 12 * cut)

    return [Clip("Idle", 4, idle, every=2), Clip("Walk", length, walk, speed=stride / duty / length), Clip("Attack", 1.2, attack, loop=False, hit=.47, every=1)]


SCALE = (.95, 1.45)     # one factor for a first deployment and for a full-grown Kaiju
# Drafts for other growth stages: a start for a designer, not a finished form.
STAGES = {
    "Hatchling": dict(size=.45, extra=.4, Head=1.4, Claw=.75, Tail2=.8),
    "Evolved": dict(size=1.3, extra=1.4, Head=1.1, Tail2=1.1),
}
