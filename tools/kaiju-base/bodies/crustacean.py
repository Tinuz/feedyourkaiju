# Crustacean: a wide shell and two claws. The right claw is a crusher and a size larger than the left one.
from kaijukit import *

LEGS = (("1", (4.4, 5.6, 1.8), (7.4, 8.6, 3.0), (9.4, 0, 4.4)), ("2", (4.8, 5.5, -.9), (8.0, 9.0, -1.3), (10.0, 0, -1.8)), ("3", (4.2, 5.6, -3.4), (7.0, 8.6, -5.4), (8.8, 0, -7.8)))
CLAW = {-1: .96, 1: 1.24}


def build(T):
    black = (0, 0, 0)
    shell_c = mix(T["Bridge"], T["Danger"], .12)
    b = Body("Crustacean", {
        "Deep": mix(shell_c, black, .68), "Skin": mix(shell_c, black, .3), "Limb": mix(shell_c, black, .12), "Back": shell_c,
        "Plate": mix(shell_c, T["Peach"], .3), "Light": T["Sand"], "Pale": mix(T["Peach"], T["Sand"], .5), "Energy": T["Lagoon"], "Bone": T["Ceramic"],
        "Accent": T["Rail"], "Spark": T["Ice"], "Mouth": mix(T["Barn"], black, .55)}, 13)
    b.joint("Hips", "Base", (0, 6.0, -.6))
    b.joint("Chest", "Hips", (0, 6.6, -2.0))
    b.joint("Jaw", "Chest", (0, 6.6, 4.8))
    b.joint("Tail", "Hips", (0, 6.2, -4.8))
    b.joint("Tail2", "Tail", (0, 5.6, -8.4))
    for s, k in SIDES:
        b.joint("Eye" + k, "Chest", (1.5 * s, 8.2, 4.6))
        b.joint("Arm" + k, "Chest", (4.0 * s, 6.6, 3.8))
        b.joint("Claw" + k, "Arm" + k, (7.4 * s, 7.6, 6.4))
        b.joint("Pinch" + k, "Claw" + k, tuple(claw(s) @ V((0, 1.0, 4.2))))
        for i, (n, hip, knee, tip) in enumerate(LEGS):
            m = lambda p: (p[0] * s, p[1], p[2])
            b.joint("Leg" + n + k, "Hips", m(hip))
            b.joint("Shin" + n + k, "Leg" + n + k, m(knee))
            b.leg(n + k, ("Leg" + n + k, "Shin" + n + k), m(tip), .5 * ((i + (s > 0)) % 2), foot=False)

    def shell(n, c):
        return "Back" if n.y > .42 else "Skin"
    # Belly and shell
    b.hull("Hips", "Light", [(4.6, 6.6, 2.8), (4.8, 6.4, -2.8), (3.0, 4.0, 2.0), (3.0, 4.0, -2.8), (1.6, 4.4, 3.6), (2.6, 6.6, 4.2), (2.4, 5.6, -5.0)])
    b.hull("Chest", shell, [(1.8, 11.2, -1.2), (1.6, 10.6, 2.0), (4.4, 10.0, .4), (6.4, 7.9, 1.4), (6.6, 7.7, -1.8), (4.8, 9.4, -3.4), (2.0, 10.4, -4.2), (4.6, 7.3, 4.2), (2.0, 8.2, 5.2), (5.0, 7.0, -4.8), (2.0, 7.8, -6.0),
                             (6.2, 6.5, 1.2), (6.2, 6.3, -1.8), (4.4, 6.0, 3.9), (2.0, 6.8, 5.0), (4.8, 6.1, -4.4), (2.0, 6.6, -5.6)])
    # Two raised plates, with light in the seam between them
    b.hull("Chest", "Plate", [(.35, 11.7, 1.6), (2.9, 11.0, 1.4), (4.2, 10.2, 1.8), (.35, 11.0, 4.0), (2.2, 10.0, 4.2), (3.9, 9.0, 3.4), (1.5, 9.6, 3.2)], mirror=False)
    b.hull("Chest", "Plate", [(-.35, 11.7, 1.6), (-2.9, 11.0, 1.4), (-4.2, 10.2, 1.8), (-.35, 11.0, 4.0), (-2.2, 10.0, 4.2), (-3.9, 9.0, 3.4), (-1.5, 9.6, 3.2)], mirror=False)
    b.hull("Chest", "Plate", [(3.4, 11.4, .6), (1.4, 12.2, .4), (4.6, 10.2, -.4), (3.0, 11.2, -2.6), (1.0, 11.8, -2.8), (3.6, 9.6, -2.6)])
    b.gem("Chest", "Energy", (0, 11.1, 2.6), (.42, .5, 1.9), (18, 0, 0))
    for s in (-1, 1):
        b.gem("Chest", "Energy", (2.2 * s, 11.35, 1.0), (1.7, .42, .36), (0, 0, -16 * s))
        for x, y, z in ((5.6, 7.6, 2.9), (6.4, 7.5, .3), (6.3, 7.3, -2.4)):
            b.gem("Chest", "Energy", (x * s, y - .5, z), (.36, .3, .9), (0, (12 if z > 1 else -6) * s, 0))
    b.extra = True
    for x, y, z, tx, ty, tz, r in ((1.3, 11.6, -1.4, 1.9, 15.2, -3.0, 1.0), (3.2, 10.8, -.8, 5.0, 13.6, -2.2, .9), (4.9, 9.4, .2, 7.9, 11.2, -.6, .85), (2.2, 10.6, -3.4, 3.4, 12.8, -6.0, .85), (5.6, 8.0, 1.8, 8.0, 8.8, 2.4, .7), (5.6, 7.9, -2.6, 8.0, 8.8, -4.0, .7)):
        for s in (-1, 1):
            b.spike("Chest", "Bone", (x * s, y, z), (tx * s, ty, tz), r, n=5)
    b.extra = False
    # Face
    b.hull("Chest", "Deep", [(1.9, 7.4, 4.4), (1.7, 5.6, 4.4), (1.2, 7.2, 5.3), (1.1, 5.8, 5.2), (1.6, 6.4, 3.0)])
    for s, k in SIDES:
        b.tube("Eye" + k, "Limb", [((1.5 * s, 7.6, 4.3), .7), ((2.0 * s, 9.8, 6.0), .55)], n=6)
        b.gem("Eye" + k, "Spark", (2.05 * s, 10.5, 6.3), (1.0, 1.05, 1.0))
        b.gem("Eye" + k, "Deep", (2.12 * s, 10.5, 7.0), (.3, .7, .42))
        b.horn("Jaw", "Limb", [(1.4 * s, 6.9, 5.0), (1.6 * s, 6.2, 6.3), (.95 * s, 5.0, 6.7), (.2 * s, 4.5, 6.3)], .55, n=5)
        b.horn("Jaw", "Bone", [(.55 * s, 6.9, 5.2), (.7 * s, 6.3, 6.2), (.15 * s, 5.5, 6.4)], .32, n=4)
        # Arms and claws
        b.tube("Arm" + k, "Skin", [((3.4 * s, 6.5, 3.2), 1.25, 1.3), ((5.6 * s, 7.6, 4.8), 1.5, 1.6), ((7.4 * s, 7.6, 6.6), 1.05, 1.1)], n=7)
        b.spike("Arm" + k, "Plate", (5.6 * s, 8.6, 4.8), (6.4 * s, 11.0, 4.2), .8, n=4)
        b.xf = claw(s)
        b.hull("Claw" + k, shell, [(-1.0, 1.0, -.6), (1.0, 1.0, -.6), (-1.0, -1.0, -.4), (1.0, -1.0, -.4), (-1.5, 2.3, 2.4), (1.6, 2.3, 2.4), (-1.5, -1.9, 2.4), (1.7, -1.7, 2.4), (-1.3, 1.7, 4.8), (1.4, 1.7, 4.8), (-1.2, -1.9, 5.0), (1.3, -1.8, 5.0), (0, 2.9, 3.0), (0, -2.5, 3.6)], mirror=False)
        b.hull("Claw" + k, "Limb", [(-1.05, .1, 4.4), (1.15, .1, 4.4), (-1.05, -1.8, 4.6), (1.15, -1.7, 4.6), (-.7, -.5, 7.6), (.8, -.5, 7.6), (-.6, -1.6, 7.4), (.7, -1.6, 7.4), (0, .2, 9.8), (0, -.5, 9.6)], mirror=False)
        for z, r in ((5.6, .62), (7.0, .5), (8.2, .36)):
            b.gem("Claw" + k, "Bone", (0, .1, z), (r, r * .9, r * 1.1))
        b.hull("Pinch" + k, "Plate", [(-1.0, 2.2, 3.8), (1.0, 2.2, 3.8), (-1.0, .8, 4.0), (1.0, .8, 4.0), (-.8, 2.9, 6.6), (.8, 2.9, 6.6), (-.7, 1.5, 6.8), (.7, 1.5, 6.8), (0, 1.9, 9.3), (0, .5, 9.9), (0, 3.3, 6.0)], mirror=False)
        for z, r in ((6.4, .55), (7.7, .42)):
            b.gem("Pinch" + k, "Bone", (0, 1.35, z), (r, r * .9, r * 1.1))
        b.extra = True
        for z, h in ((1.0, 1.5), (2.6, 1.9)):
            b.spike("Claw" + k, "Bone", (1.1, .4, z), (1.6 + h, .7, z - .9), .6, n=4)
        b.extra = False
        b.xf = Matrix.Identity(4)
        # Legs
        for n, hip, knee, tip in LEGS:
            m = lambda p: V((p[0] * s, p[1], p[2]))
            h, q, f = m(hip), m(knee), m(tip)
            b.tube("Leg" + n + k, "Skin", [(h.lerp(q, -.12), .95, 1.05), (h.lerp(q, .5), .95, 1.2), (q.lerp(h, -.04), .7, .75)], n=6, ref=(0, 1, 0))
            b.tube("Shin" + n + k, "Limb", [(q.lerp(f, -.05), .7, .75), (q.lerp(f, .28), .8, .9), (q.lerp(f, .7), .45, .5), (f, 0)], n=5, ref=(0, 0, 1))
            b.spike("Shin" + n + k, "Bone", f.lerp(q, .34), f, .5, n=5)
    # Tail with a fan
    for joint, (y, z), w, h in (("Tail", (6.4, -5.4), 3.0, 1.9), ("Tail", (6.1, -7.2), 2.6, 1.7), ("Tail2", (5.7, -9.0), 2.1, 1.4), ("Tail2", (5.2, -10.6), 1.7, 1.2)):
        b.hull(joint, shell, [(w * .5, y + h, z + 1.0), (w, y + h * .2, z + 1.0), (w * .9, y - h * .8, z + .8), (w * .55, y + h * 1.1, z - .9), (w * 1.02, y + h * .25, z - 1.1), (w * .9, y - h * .75, z - .9), (0, y + h * 1.3, z - 1.1)])
    for x, tx, tz in ((0, 0, -15.0), (.9, 2.4, -14.5), (1.5, 4.4, -13.2)):
        for s in ((-1, 1) if x else (1,)):
            b.spike("Tail2", "Plate", (x * s, 4.9, -10.6), (tx * s, 3.7, tz), 1.1, n=4, flat=.35, bulge=.35)
    return b


def claw(s):
    """The frame of a claw: origin in the elbow, z towards the tip."""
    return shift((7.4 * s, 7.4, 6.4)) @ rot(9, -16 * s, 72 * s) @ Matrix.Diagonal((s * CLAW[s], CLAW[s], CLAW[s], 1))


def clips(b):
    stride, duty, length = 6.4, .6, 1.2

    def pinch(p, k, open_):
        # The finger turns around the axis across the claw, which lies in the frame of the claw.
        s = -1 if k == "L" else 1
        axis = (claw(s).to_3x3() @ V((1, 0, 0))).normalized() * s
        p.set("Pinch" + k, Matrix.Rotation(math.radians(-open_), 4, axis))

    def idle(p, u):
        w = 2 * math.pi * u
        breath, look = math.sin(2 * w), math.sin(w)
        p.move("Hips", .12 * look, -.25 + .2 * breath, 0).turn("Chest", 1.2 * breath, 1.5 * look, 1 * look).turn("Jaw", 8 + 8 * math.sin(5 * w))
        p.turn("EyeL", 8 * math.sin(2 * w), 0, 10 * look).turn("EyeR", 8 * math.sin(2 * w + 1.4), 0, 10 * math.sin(w + .8))
        p.turn("ArmL", 3 * math.sin(2 * w - .5), 3 * look).turn("ArmR", 3 * math.sin(2 * w - 1.1), 3 * look).turn("ClawL", 4 * math.sin(2 * w - 1)).turn("ClawR", 4 * math.sin(2 * w - 1.7))
        pinch(p, "L", 6 + 16 * max(0, math.sin(w)) ** 6)
        pinch(p, "R", 6 + 20 * max(0, math.sin(w + 2.6)) ** 6)
        p.turn("Tail", 3 * math.sin(2 * w - .7), 2 * look).turn("Tail2", 6 * math.sin(2 * w - 1.4), 3 * look)

    def walk(p, u):
        w = 2 * math.pi * u
        p.move("Hips", .22 * math.sin(w), -.35 + .16 * math.cos(2 * w), 0).turn("Hips", 0, 2 * math.sin(w), 2.4 * math.cos(w)).turn("Chest", 1.5 * math.sin(2 * w), 0, -1.2 * math.cos(w)).turn("Jaw", 8 + 7 * math.sin(3 * w))
        p.turn("EyeL", 7 * math.sin(2 * w), 0, 5 * math.sin(w)).turn("EyeR", 7 * math.sin(2 * w + .6), 0, 5 * math.sin(w))
        p.turn("ArmL", 5 * math.sin(w), 4 * math.cos(w)).turn("ArmR", -5 * math.sin(w), 4 * math.cos(w)).turn("ClawL", 4 * math.sin(w - .8)).turn("ClawR", -4 * math.sin(w - .8))
        pinch(p, "L", 8 + 5 * math.sin(2 * w))
        pinch(p, "R", 8 - 5 * math.sin(2 * w))
        p.turn("Tail", 3 * math.sin(2 * w - 1), 3 * math.sin(w - .8)).turn("Tail2", 5 * math.sin(2 * w - 1.7), 4 * math.sin(w - 1.4))
        walk_legs(p, u, stride, duty, 1.7)

    def attack(p, t):
        # The crusher goes up open, comes down like a hammer and snaps shut.
        up, slam = curve(t, (0, 0), (.48, 1), (.62, 1), (.76, 0)), snap(t, .6, .76) * curve(t, (.76, 1), (1.12, 1), (1.6, 0))
        jolt = math.sin((t - .76) * 42) * curve(t, (.76, 0), (.78, 1), (1.0, 0))
        p.move("Hips", 0, .7 * up - 1.1 * slam + .12 * jolt, -.9 * up + 1.3 * slam).turn("Hips", -7 * up + 6 * slam, 9 * up - 12 * slam, 4 * up - 3 * slam)
        p.turn("Chest", -4 * up + 3 * slam + jolt, 5 * up - 6 * slam)
        p.turn("ArmR", -46 * up - 4 * slam, -14 * up + 4 * slam, 14 * up).turn("ClawR", -38 * up + 9 * slam, 6 * up)
        p.turn("ArmL", 8 * up - 10 * slam, 14 * up - 8 * slam).turn("ClawL", 6 * up - 4 * slam, 10 * up)
        pinch(p, "R", 40 * curve(t, (0, .1), (.45, 1), (.8, 1), (.9, -.1), (1.5, .1)))
        pinch(p, "L", 22 * up + 4)
        p.turn("Jaw", 22 * up + 6).both("Eye", -16 * up + 14 * slam)
        p.turn("Tail", -10 * up + 8 * slam).turn("Tail2", -14 * up + 14 * slam)

    return [Clip("Idle", 4, idle, every=4), Clip("Walk", length, walk, speed=stride / duty / length), Clip("Attack", 1.6, attack, loop=False, hit=.76, every=1)]


SCALE = (1.0, 1.4)     # one factor for a first deployment and for a full-grown Kaiju
# Drafts for other growth stages: a start for a designer, not a finished form.
STAGES = {
    "Hatchling": dict(size=.5, extra=.4, Claw=.72, Pinch=.72, Eye=1.35),
    "Evolved": dict(size=1.25, extra=1.4, Eye=1.1),
}
