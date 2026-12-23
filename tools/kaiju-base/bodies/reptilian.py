# Reptilian: upright, heavy tail. A thick-necked saurian that bites first and sweeps its tail after.
from kaijukit import *


def build(T):
    black = (0, 0, 0)
    b = Body("Reptilian", {
        "Deep": mix(T["ScaleDeep"], black, .3), "Skin": mix(T["Scale"], T["ScaleDeep"], .25), "Limb": mix(T["Scale"], T["ScaleLight"], .45), "Back": T["ScaleDeep"],
        "Plate": T["Canopy"], "Light": T["Belly"], "Pale": mix(T["Belly"], T["Ceramic"], .6), "Energy": T["Build"], "Bone": T["Ceramic"],
        "Accent": T["ScaleLight"], "Spark": T["Iris"], "Mouth": mix(T["Barn"], black, .45)}, 3)
    b.joint("Hips", "Base", (0, 9.6, -.6))
    b.joint("Chest", "Hips", (0, 11.4, 0))
    b.joint("Neck", "Chest", (0, 16.2, 2.4))
    b.joint("Head", "Neck", (0, 18.8, 4.2))
    b.joint("Jaw", "Head", (0, 18.5, 4.9))
    b.joint("Tail", "Hips", (0, 9.4, -2.8))
    b.joint("Tail2", "Tail", (0, 7.0, -7.4))
    b.joint("Tail3", "Tail2", (0, 5.0, -11.6))
    for s, k in SIDES:
        b.joint("Arm" + k, "Chest", (3.6 * s, 15.0, 2.2))
        b.joint("Claw" + k, "Arm" + k, (5.0 * s, 12.0, 2.3))
        b.joint("Leg" + k, "Hips", (2.5 * s, 9.6, -.3))
        b.joint("Shin" + k, "Leg" + k, (3.4 * s, 5.7, 1.9))
        b.joint("Foot" + k, "Shin" + k, (3.4 * s, 2.0, -1.2))
        b.leg(k, ("Leg" + k, "Shin" + k, "Foot" + k), (3.4 * s, 2.0, -1.2), 0 if s < 0 else .5)

    def hide(n, c):
        return "Back" if n.y > .62 or n.z < -.8 and n.y > .1 else "Skin"
    # Trunk
    b.hull("Hips", hide, [(2.7, 12.2, 1.2), (3.1, 9.8, 1.4), (2.3, 7.3, 1.0), (1.2, 6.8, 1.4), (2.5, 12.2, -2.2), (2.9, 9.4, -3.0), (1.7, 7.0, -2.2), (1.2, 12.6, -2.8), (1.2, 8.2, -3.7), (1.4, 10.4, 2.6)])
    b.hull("Chest", hide, [(3.7, 16.4, 1.4), (4.1, 14.2, 1.9), (3.1, 11.2, 1.5), (2.2, 16.6, 4.0), (2.7, 14.2, 5.0), (1.9, 11.0, 3.5), (3.0, 16.6, -.9), (3.2, 13.4, -2.2), (2.3, 10.8, -2.3), (1.3, 17.6, -.4), (1.2, 14.0, -3.0)])
    for i, (y, z, w, h) in enumerate(((15.2, 4.75, 2.2, 1.7), (13.4, 4.75, 2.35, 1.7), (11.7, 3.95, 2.1, 1.6))):
        b.hull("Chest", "Light", [(w * .95, y + h * .5, z - 1.1), (w * .5, y + h * .55, z + .28), (w, y - h * .5, z - 1.0), (w * .55, y - h * .5, z + .55), (0, y - h * .62, z + .62)])
    b.hull("Hips", "Light", [(1.9, 11.0, 2.0), (1.0, 11.1, 3.15), (1.7, 9.4, 1.7), (.9, 9.2, 3.0), (0, 9.0, 3.1)])
    b.hull("Hips", "Light", [(1.6, 9.2, 1.3), (.9, 9.2, 2.7), (1.1, 7.3, .9), (.5, 7.1, 1.9)])
    # Neck and head
    b.tube("Neck", hide, [((0, 15.0, .9), 2.7, 2.6), ((0, 17.2, 2.3), 2.3, 2.4), ((0, 19.2, 3.9), 1.9, 1.9)], n=8, ref=(0, .6, -1))
    for y, z, w in ((18.2, 5.3, 1.35), (16.9, 4.75, 1.6)):
        b.hull("Neck", "Light", [(w, y + .55, z - 1.1), (w * .55, y + .6, z + .1), (w * 1.05, y - .7, z - 1.3), (w * .6, y - .75, z + .2)])
    b.hull("Head", hide, [(1.5, 21.0, 3.4), (2.1, 19.6, 3.6), (1.9, 18.4, 3.6), (1.8, 21.2, 5.4), (2.35, 19.8, 5.8), (2.1, 18.5, 6.0), (1.35, 20.7, 7.0), (1.6, 19.0, 7.2)])
    b.hull("Head", hide, [(1.4, 20.6, 6.4), (1.75, 18.75, 6.0), (1.05, 20.3, 9.4), (1.45, 19.6, 9.7), (1.5, 18.7, 9.7), (.8, 19.9, 10.7), (.9, 18.8, 10.9), (1.0, 20.85, 7.4)])
    for s, k in SIDES:
        b.hull("Head", "Plate", [(1.3 * s, 21.5, 4.6), (2.5 * s, 21.0, 4.7), (2.6 * s, 20.3, 5.2), (.75 * s, 20.8, 8.0), (1.45 * s, 20.35, 7.9), (1.2 * s, 21.1, 6.6), (2.3 * s, 20.6, 6.7)], mirror=False)
        b.gem("Head", "Spark", (2.12 * s, 19.98, 6.35), (.34, .4, .85), (16, -14 * s, 0))
        b.gem("Head", "Back", (.72 * s, 19.95, 10.35), (.22, .2, .34))
        b.extra = True
        b.horn("Head", "Bone", [(1.5 * s, 20.9, 4.2), (2.2 * s, 21.9, 2.7), (2.6 * s, 23.4, 1.9), (2.6 * s, 25.0, 2.0)], .72)
        b.spike("Head", "Plate", (1.9 * s, 19.2, 3.6), (3.5 * s, 19.2, 1.5), .75, n=4, flat=.45)
        b.extra = False
    b.extra = True
    b.horn("Head", "Bone", [(0, 20.2, 9.3), (0, 21.3, 9.8), (0, 22.3, 9.6)], .5)
    b.extra = False
    b.teeth("Head", [(x * s, 18.85, z) for s in (-1, 1) for x, z in ((1.72, 6.7), (1.68, 7.7), (1.62, 8.7), (1.5, 9.6), (.8, 10.6))], (0, -.72, .05), .3, big=(3, 8))
    b.hull("Head", "Mouth", [(1.5, 18.95, 5.0), (1.2, 18.95, 10.2), (1.5, 18.55, 5.0), (1.1, 18.62, 10.1)])
    b.hull("Jaw", hide, [(2.0, 18.3, 4.6), (1.75, 17.9, 7.6), (1.35, 17.75, 9.8), (.7, 17.75, 10.6), (1.7, 16.9, 5.0), (1.2, 16.6, 8.2), (.6, 16.9, 10.1), (1.7, 18.6, 4.4)])
    b.hull("Jaw", "Mouth", [(1.5, 18.25, 5.0), (1.1, 17.95, 9.7), (1.5, 17.6, 5.0), (1.1, 17.5, 9.7)])
    b.teeth("Jaw", [(x * s, 17.85, z) for s in (-1, 1) for x, z in ((1.42, 7.2), (1.34, 8.2), (1.2, 9.1), (.42, 10.05))], (0, .62, .05), .25)
    # Tail
    b.tube("Tail", hide, [((0, 9.6, -1.8), 2.6, 2.6), ((0, 8.4, -4.8), 2.2, 2.1), ((0, 6.8, -7.9), 1.8, 1.7)], n=8)
    b.tube("Tail2", hide, [((0, 7.2, -6.9), 1.7, 1.6), ((0, 6.0, -9.4), 1.5, 1.4), ((0, 4.85, -12.1), 1.25, 1.2)], n=8)
    b.tube("Tail3", "Skin", [((0, 5.15, -11.2), 1.2, 1.15), ((0, 4.6, -14.2), .85, .85), ((0, 4.9, -17.4), 0)], n=8)
    # Dorsal plates: broad leaves with a glowing tip
    b.extra = True
    for joint, base, up, h, w in (("Neck", (0, 19.6, 1.9), (0, 1, -.75), 2.6, 2.0), ("Chest", (0, 17.2, -.6), (0, 1, -.95), 4.4, 3.3), ("Chest", (0, 14.0, -2.6), (0, .8, -1), 5.0, 3.7),
                                  ("Hips", (0, 11.3, -3.1), (0, .95, -1), 3.9, 3.2), ("Tail", (0, 9.6, -6.0), (0, 1, -.5), 3.0, 2.7), ("Tail2", (0, 7.6, -9.4), (0, 1, -.5), 2.2, 2.2), ("Tail3", (0, 5.7, -13.2), (0, 1, -.5), 1.6, 1.7)):
        up = V(up).normalized()
        b.leaf(joint, "Plate", base, up, V((1, 0, 0)).cross(up), h, w, .42, tip="Energy")
    for s in (-1, 1):
        b.spike("Tail3", "Bone", (.5 * s, 4.75, -15.4), (2.5 * s, 5.7, -17.2), .45, n=4)
        b.spike("Tail3", "Bone", (.6 * s, 4.7, -14.0), (2.5 * s, 5.5, -15.2), .45, n=4)
    b.extra = False
    for s, k in SIDES:
        # Arms
        b.hull("Arm" + k, "Skin", [(2.9 * s, 16.6, 2.0), (4.9 * s, 16.3, 1.9), (5.3 * s, 14.7, 2.3), (3.4 * s, 13.4, 3.4), (4.2 * s, 15.6, 3.8), (4.4 * s, 15.4, .4), (3.4 * s, 13.6, .9), (4.9 * s, 13.6, 2.4)], mirror=False)
        b.tube("Arm" + k, "Limb", [((4.0 * s, 14.4, 2.2), 1.25, 1.35), ((5.0 * s, 11.8, 2.3), 1.0, 1.05)], n=6)
        b.tube("Claw" + k, "Limb", [((5.0 * s, 12.3, 2.0), 1.05), ((5.0 * s, 11.2, 3.4), 1.2, 1.15), ((4.7 * s, 10.3, 5.0), .8)], n=6)
        b.hull("Claw" + k, "Deep", [(4.0 * s, 10.8, 4.6), (5.4 * s, 10.8, 4.7), (4.0 * s, 9.8, 4.6), (5.4 * s, 9.7, 4.7), (4.1 * s, 10.4, 5.9), (5.3 * s, 10.3, 5.9), (4.2 * s, 9.5, 5.7), (5.2 * s, 9.5, 5.7)], mirror=False)
        for x, r in ((-.55, .28), (0, .32), (.55, .28)):
            b.horn("Claw" + k, "Bone", [((4.7 + x) * s, 10.0, 5.6), ((4.7 + x * 1.3) * s, 9.7, 6.8), ((4.7 + x * 1.3) * s, 8.5, 7.5)], r, n=4)
        b.gem("Arm" + k, "Energy", (5.12 * s, 15.2, 2.6), (.3, .22, 1.0), (-30, 0, 20 * s))
        # Legs
        b.tube("Leg" + k, "Skin", [((2.6 * s, 10.6, -.8), 1.7, 2.1), ((3.2 * s, 8.4, .4), 2.0, 2.5), ((3.4 * s, 5.5, 1.9), 1.35, 1.45)], n=7)
        b.tube("Shin" + k, "Limb", [((3.4 * s, 6.3, 2.0), 1.35, 1.3), ((3.4 * s, 4.2, .2), 1.35, 1.55), ((3.4 * s, 1.8, -1.2), .95, 1.0)], n=6)
        b.spike("Shin" + k, "Plate", (3.5 * s, 5.6, 2.6), (3.7 * s, 7.4, 4.3), .85, n=4, flat=.6)
        paw(b, "Foot" + k, 3.4 * s, 1.7, -1.0, 3.3, 3.2)
    return b


def clips(b):
    stride, duty, length = 9.0, .62, 1.6
    tail = lambda p, a, u, lag=.13: [p.turn(j, 0, a * k * math.sin(2 * math.pi * (u - lag * i)), 0) for i, (j, k) in enumerate((("Tail", 1), ("Tail2", 1.1), ("Tail3", 1.3)))]

    def idle(p, u):
        w = 2 * math.pi * u
        breath, look = math.sin(2 * w), math.sin(w)
        p.move("Hips", 0, -.14 - .12 * breath, 0).turn("Chest", 1.6 * breath, 3 * look, 0).turn("Neck", -2 * breath, 7 * look, 0)
        p.turn("Head", 1.5 * math.cos(w), 5 * look, 3 * look).turn("Jaw", 4 + 3 * breath + 9 * max(0, math.cos(w)) ** 8)
        p.both("Arm", -4 + 3 * breath, 0, 3 + 2 * breath).both("Claw", -5 * breath)
        tail(p, 9, u)

    def walk(p, u):
        w = 2 * math.pi * u
        swing, dip = math.sin(w), math.cos(2 * w)
        p.move("Hips", -.38 * math.cos(w - .5), -.5 - .28 * dip, 0).turn("Hips", 3, -6 * math.cos(w), 2.5 * math.cos(w - .5))
        p.turn("Chest", 5 + 1.5 * dip, 9 * math.cos(w), -3 * math.cos(w - .5)).turn("Neck", -5 - 2 * dip, -3 * math.cos(w), 0).turn("Head", -3 + 2 * dip, 0, 1.5 * swing).turn("Jaw", 6 + 2 * dip)
        p.turn("ArmL", 20 * math.cos(w), 0, -5).turn("ArmR", -20 * math.cos(w), 0, 5).turn("ClawL", -12 + 8 * math.cos(w)).turn("ClawR", -12 - 8 * math.cos(w))
        tail(p, 13, u + .22)
        walk_legs(p, u, stride, duty, 2.0)

    def attack(p, t):
        # Rears up with an open mouth, drops into a bite, and shakes the prey on the way back.
        back, bite, hold = curve(t, (0, 0), (.45, 1), (.62, 0)), snap(t, .45, .62) * curve(t, (.62, 1), (.85, 1), (1.4, 0)), curve(t, (.62, 0), (.7, 1), (.95, 1), (1.15, 0))
        shake = math.sin((t - .62) * 26) * hold
        p.move("Hips", 0, -.5 * back - 1.7 * bite, -1.0 * back + 2.2 * bite).turn("Hips", -9 * back + 16 * bite)
        p.turn("Chest", -13 * back + 18 * bite, 5 * shake).turn("Neck", -20 * back + 22 * bite, 9 * shake).turn("Head", -12 * back - 14 * bite, 6 * shake, 9 * shake)
        p.turn("Jaw", 38 * curve(t, (0, 0), (.4, 1), (.56, 1), (.63, .06), (.95, .06), (1.4, 0)) + 3)
        p.both("Arm", -34 * back + 26 * bite, 0, 26 * back + 8 * bite).both("Claw", -24 * back + 16 * bite)
        p.turn("Tail", 8 * back - 12 * bite, 14 * back - 8 * shake).turn("Tail2", -5 * back + 9 * bite, 18 * back).turn("Tail3", 0, 20 * back - 12 * bite)

    return [Clip("Idle", 4, idle, every=4), Clip("Walk", length, walk, speed=stride / duty / length), Clip("Attack", 1.4, attack, loop=False, hit=.62, every=1)]


SCALE = (1.0, 1.65)     # one factor for a first deployment and for a full-grown Kaiju
# Drafts for other growth stages: a start for a designer, not a finished form.
STAGES = {
    "Hatchling": dict(size=.42, extra=.4, Head=1.42, Arm=.86, Tail2=.85, Tail3=.8),
    "Evolved": dict(size=1.35, extra=1.45, Head=.94, Arm=1.12, Claw=1.2, Tail3=1.15),
}
