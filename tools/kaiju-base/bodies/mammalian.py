# Mammalian: knuckle walker with broad shoulders. A horned brute with a mane that beats the ground with both fists.
from kaijukit import *


def build(T):
    black = (0, 0, 0)
    fur = mix(T["Brick"], T["Clay"], .35)
    b = Body("Mammalian", {
        "Deep": mix(fur, black, .66), "Skin": mix(fur, black, .28), "Limb": mix(fur, black, .1), "Back": mix(fur, black, .48),
        "Plate": T["Basalt"], "Light": T["Sand"], "Pale": mix(T["Sand"], T["Ceramic"], .7), "Energy": T["Feed"], "Bone": T["Ceramic"],
        "Accent": T["Peach"], "Spark": T["LavaCore"], "Mouth": mix(T["Barn"], black, .5)}, 7)
    b.joint("Hips", "Base", (0, 7.6, -4.0))
    b.joint("Chest", "Hips", (0, 9.0, -1.6))
    b.joint("Neck", "Chest", (0, 12.4, 3.2))
    b.joint("Head", "Neck", (0, 12.8, 5.0))
    b.joint("Jaw", "Head", (0, 11.7, 5.8))
    for s, k in SIDES:
        b.joint("Arm" + k, "Chest", (4.4 * s, 12.2, 2.0))
        b.joint("Claw" + k, "Arm" + k, (6.0 * s, 7.6, .9))
        b.joint("Hand" + k, "Claw" + k, (5.6 * s, 2.5, 3.4))
        b.joint("Leg" + k, "Hips", (2.3 * s, 7.4, -4.2))
        b.joint("Shin" + k, "Leg" + k, (3.3 * s, 4.7, -2.7))
        b.joint("Foot" + k, "Shin" + k, (3.2 * s, 1.8, -5.0))
        b.leg("H" + k, ("Arm" + k, "Claw" + k, "Hand" + k), (5.6 * s, 2.5, 3.4), .25 if s < 0 else .75)
        b.leg("F" + k, ("Leg" + k, "Shin" + k, "Foot" + k), (3.2 * s, 1.8, -5.0), 0 if s < 0 else .5)

    def fur(n, c):
        return "Back" if n.y > .6 or n.z < -.85 else "Skin"
    # Trunk: a small seat below an enormous chest
    b.hull("Hips", fur, [(2.4, 9.8, -3.0), (2.9, 7.6, -3.4), (2.0, 5.4, -3.0), (2.2, 9.6, -5.6), (2.6, 7.4, -6.2), (1.7, 5.4, -5.6), (1.0, 10.2, -4.6), (.9, 7.6, -7.0)])
    b.hull("Chest", fur, [(3.6, 14.4, 1.4), (5.0, 12.6, 1.8), (4.0, 9.4, 1.8), (2.6, 14.6, 3.4), (3.4, 12.4, 4.6), (2.4, 9.0, 3.6), (3.2, 13.4, -1.4), (3.6, 10.4, -2.6), (2.4, 7.8, -2.4), (1.4, 15.6, .8), (1.2, 12.2, -3.4), (1.2, 7.6, 1.6)])
    b.hull("Chest", "Light", [(2.6, 12.0, 4.4), (1.2, 12.2, 5.25), (2.2, 9.6, 3.5), (1.0, 9.4, 4.2), (1.4, 8.0, 1.8), (.6, 7.7, 2.3), (.5, 10.8, 5.0)])
    b.tube("Neck", "Skin", [((0, 12.0, 1.6), 2.9, 2.6), ((0, 12.6, 4.6), 2.1, 2.1)], n=8)
    # Head
    b.hull("Head", fur, [(1.9, 14.9, 4.8), (2.4, 13.2, 4.8), (2.0, 11.6, 5.2), (1.5, 15.2, 6.4), (2.2, 13.4, 6.8), (1.8, 11.9, 7.0), (1.2, 14.6, 4.0), (.8, 14.9, 7.2)])
    b.hull("Head", "Light", [(1.55, 13.2, 7.0), (1.65, 12.0, 6.6), (1.1, 13.0, 8.7), (1.35, 11.9, 8.9), (.6, 13.6, 7.6), (.55, 11.85, 9.1), (.5, 13.0, 8.95)])
    b.hull("Head", "Deep", [(.75, 13.2, 8.5), (.8, 12.7, 9.1), (.3, 13.35, 8.6), (.35, 12.55, 9.25)])
    b.hull("Head", "Mouth", [(1.4, 12.05, 6.4), (1.1, 12.0, 8.6), (1.4, 11.7, 6.4), (1.1, 11.75, 8.5)])
    b.hull("Jaw", "Skin", [(1.9, 11.8, 5.6), (1.7, 11.5, 8.0), (1.0, 11.45, 9.0), (1.5, 10.4, 6.0), (1.1, 10.3, 8.2), (.5, 10.7, 8.9)])
    for s, k in SIDES:
        b.hull("Head", "Back", [(.2 * s, 14.9, 7.5), (2.3 * s, 14.75, 6.6), (2.55 * s, 14.0, 6.3), (.3 * s, 14.0, 7.85), (2.0 * s, 15.3, 5.8), (.3 * s, 15.4, 6.5), (1.9 * s, 14.0, 7.3)], mirror=False)
        b.gem("Head", "Spark", (1.35 * s, 13.72, 7.2), (.52, .3, .34), (0, 26 * s, -12 * s))
        b.horn("Jaw", "Bone", [(1.45 * s, 11.3, 8.1), (1.75 * s, 12.2, 8.9), (1.8 * s, 13.4, 9.0)], .4, n=5)
        b.teeth("Head", [(x * s, 11.95, z) for x, z in ((1.25, 8.0), (.75, 8.8), (.25, 8.95))], (0, -.55, 0), .22)
        b.extra = True
        b.horn("Head", "Bone", [(1.7 * s, 14.6, 5.2), (3.4 * s, 15.4, 4.8), (4.7 * s, 15.0, 5.6), (5.2 * s, 14.6, 7.2), (4.9 * s, 15.2, 8.6)], .95, n=6)
        b.extra = False
        # Mane: flat locks that lie over the shoulders
        for y, z, x, ty, tz, tx, w in ((15.0, 4.2, .7, 17.6, .4, 1.3, 1.1), (14.6, 4.4, 1.7, 16.6, .8, 3.4, 1.1), (13.6, 4.6, 2.3, 14.8, 1.6, 5.0, 1.1), (12.2, 4.9, 2.3, 12.0, 2.6, 5.0, 1.05), (10.9, 5.1, 1.9, 9.4, 4.0, 3.7, 1.0), (10.3, 5.6, .8, 7.7, 5.2, 1.3, .95)):
            b.spike("Neck", "Light", (x * s, y, z), (tx * s, ty, tz), w, n=4, flat=.55, bulge=.25)
        # Arms: thicker below than above, with a stone cuff
        b.hull("Arm" + k, fur, [(3.2 * s, 14.4, 1.6), (5.8 * s, 14.0, 1.8), (6.9 * s, 12.2, 1.8), (6.4 * s, 9.8, 1.6), (3.9 * s, 10.0, 2.2), (4.6 * s, 13.6, 4.0), (5.6 * s, 11.4, 4.0), (4.6 * s, 13.6, -.2), (5.8 * s, 11.2, -.6)], mirror=False)
        b.tube("Arm" + k, "Skin", [((5.0 * s, 11.4, 1.7), 1.75, 1.9), ((6.0 * s, 7.4, .9), 1.35, 1.45)], n=7)
        b.tube("Claw" + k, "Limb", [((6.0 * s, 8.6, .7), 1.35, 1.4), ((6.1 * s, 6.2, 1.6), 2.0, 2.15), ((5.7 * s, 3.4, 3.0), 1.6, 1.65), ((5.6 * s, 2.3, 3.4), 1.3, 1.3)], n=7)
        b.extra, b.stem = True, (6.2 * s, 5.6, 1.6)
        b.hull("Claw" + k, "Plate", [(7.0 * s, 7.8, .2), (8.3 * s, 6.6, 1.2), (8.0 * s, 4.0, 2.6), (6.4 * s, 7.6, -1.0), (7.2 * s, 5.2, -.5), (6.6 * s, 3.4, 1.2), (6.9 * s, 6.6, 3.2), (6.9 * s, 4.2, 4.2)], mirror=False)
        b.spike("Claw" + k, "Plate", (7.2 * s, 7.0, -.4), (8.4 * s, 9.6, -1.8), .9, n=4, flat=.7)
        b.gem("Claw" + k, "Energy", (8.12 * s, 5.4, 1.8), (.26, 1.35, .26), (-26, 0, 6 * s))
        b.gem("Claw" + k, "Energy", (7.72 * s, 5.8, .4), (.26, .95, .24), (-26, 0, 4 * s))
        b.extra, b.stem = False, None
        b.hull("Hand" + k, "Deep", [(4.2 * s, 3.2, 2.6), (7.0 * s, 3.2, 2.6), (4.1 * s, 0, 2.2), (7.1 * s, 0, 2.2), (4.2 * s, 0, 5.0), (7.0 * s, 0, 5.0), (4.3 * s, 2.7, 5.0), (6.9 * s, 2.7, 5.0), (5.6 * s, 3.4, 4.0)], mirror=False)
        for x in (4.55, 5.25, 5.95, 6.65):
            b.hull("Hand" + k, "Limb", [((x - .32) * s, 1.0, 4.6), ((x + .32) * s, 1.0, 4.6), ((x - .32) * s, 2.7, 4.5), ((x + .32) * s, 2.7, 4.5), ((x - .28) * s, 1.1, 5.7), ((x + .28) * s, 1.1, 5.7), ((x - .28) * s, 2.4, 5.6), ((x + .28) * s, 2.4, 5.6)], mirror=False)
        # Legs
        b.tube("Leg" + k, "Skin", [((2.3 * s, 8.4, -4.4), 1.6, 1.9), ((3.0 * s, 6.2, -3.4), 1.75, 2.1), ((3.3 * s, 4.4, -2.6), 1.3, 1.35)], n=7)
        b.tube("Shin" + k, "Limb", [((3.3 * s, 5.2, -2.7), 1.3, 1.25), ((3.25 * s, 3.4, -3.8), 1.3, 1.4), ((3.2 * s, 1.6, -5.0), 1.0, 1.0)], n=6)
        paw(b, "Foot" + k, 3.2 * s, 1.6, -4.8, 3.0, -1.2, role="Deep", long=.9, high=1.3)
    b.hull("Hips", "Back", [(.7, 8.6, -6.4), (.5, 7.6, -6.6), (.4, 8.4, -8.2), (0, 9.3, -7.4), (.2, 7.8, -8.4)])
    return b


def clips(b):
    stride, duty, length = 6.4, .64, 1.2

    def idle(p, u):
        w = 2 * math.pi * u
        breath, look = math.sin(2 * w), math.sin(w)
        p.move("Hips", .12 * look, -.12 - .12 * breath, 0).turn("Chest", -1.4 * breath, 2 * look, 1.2 * look).turn("Neck", 1.6 * breath, 8 * look, 0)
        p.turn("Head", 2 * breath + 3, 7 * look, -3 * look).turn("Jaw", 3 + 2.5 * breath + 8 * max(0, math.sin(w + 2.2)) ** 10)

    def walk(p, u):
        w = 2 * math.pi * u
        sway, dip = math.cos(w), math.cos(2 * w)
        p.move("Hips", -.3 * sway, -.85 - .18 * dip, 0).turn("Hips", 1.5 * math.sin(2 * w), -4 * sway, 2 * sway)
        p.turn("Chest", 2 - 2 * math.sin(2 * w + .6), 7 * math.sin(w), -4 * math.sin(w + .4)).turn("Neck", -1, -4 * math.sin(w), 2 * math.sin(w)).turn("Head", 2 + 3 * math.sin(2 * w), -2 * math.sin(w), 0).turn("Jaw", 4 + 2 * dip)
        walk_legs(p, u, stride, duty, 1.4, 16)

    def attack(p, t):
        # Up on the hind legs, both fists over the head, and down with everything it weighs.
        up, slam = curve(t, (0, 0), (.5, 1), (.62, 1), (.76, 0)), snap(t, .5, .76) * curve(t, (.76, 1), (1.05, 1), (1.6, 0))
        jolt = math.sin((t - .76) * 40) * curve(t, (.76, 0), (.78, 1), (1.0, 0))
        p.move("Hips", 0, 1.1 * up - .9 * slam, -.4 * up + .7 * slam + .1 * jolt).turn("Hips", -30 * up + 6 * slam)
        p.turn("Chest", -16 * up + 7 * slam + 1.2 * jolt).turn("Neck", 14 * up - 6 * slam).turn("Head", 6 * up - 8 * slam + 2 * jolt)
        p.turn("Jaw", 26 * curve(t, (.1, 0), (.45, 1), (.8, 1), (1.4, 0)))
        for s, k in SIDES:
            lift = curve(t, (0, 0), (.46, 1), (.62, 1)) * (1 - snap(t, .5, .76))
            home = curve(t, (1.05, 0), (1.5, 1))
            hop = math.sin(math.pi * home) * .9
            y = 15.2 * lift + hop
            z = -1.2 * lift + 3.4 * curve(t, (.3, 0), (.76, 1)) * (1 - home)
            p.foot("H" + k, (-2.6 * s * lift, y, z), -118 * lift, 0)

    return [Clip("Idle", 4, idle, every=4), Clip("Walk", length, walk, speed=stride / duty / length, every=1), Clip("Attack", 1.6, attack, loop=False, hit=.76, every=1)]


SCALE = (1.0, 1.7)     # one factor for a first deployment and for a full-grown Kaiju
# Drafts for other growth stages: a start for a designer, not a finished form.
STAGES = {
    "Hatchling": dict(size=.45, extra=.45, Head=1.35, Claw=.88, Hand=.9),
    "Evolved": dict(size=1.35, extra=1.4, Head=.96, Claw=1.12, Hand=1.1),
}
