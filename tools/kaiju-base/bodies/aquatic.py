# Aquatic: long and low, with fins. A deep-sea hunter with a lantern that shoots forward and rolls its bite.
from kaijukit import *

LOW = shift((0, -1.75, 0)) @ Matrix.Diagonal((1.2, 1.12, 1, 1))      # the trunk hangs low between the legs

ARM, LEG = ("Arm", "Claw", "Hand"), ("Leg", "Shin", "Foot")
FRONT = ((3.1, 4.3, 3.0), (6.3, 5.0, 1.6), (6.5, 1.3, 3.2))         # shoulder, elbow and hand: elbows out, like a crocodile
REAR = ((2.7, 4.0, -5.0), (5.6, 4.7, -3.6), (5.8, 1.3, -5.6))


def build(T):
    black = (0, 0, 0)
    b = Body("Aquatic", {
        "Deep": mix(T["Ocean"], black, .62), "Skin": T["Ocean"], "Limb": mix(T["Ocean"], T["River"], .55), "Back": mix(T["Shell"], black, .2),
        "Plate": mix(T["Lagoon"], T["Ocean"], .35), "Light": mix(T["Foam"], T["Haze"], .3), "Pale": T["Foam"], "Energy": T["Peach"], "Bone": T["Paper"],
        "Accent": T["Lagoon"], "Spark": T["Window"], "Mouth": mix(T["Bloom"], black, .45)}, 9)
    b.xf = LOW
    b.joint("Hips", "Base", (0, 5.4, -4.6))
    b.joint("Chest", "Hips", (0, 5.8, -.6))
    b.joint("Neck", "Chest", (0, 6.0, 5.2))
    b.joint("Head", "Neck", (0, 6.2, 7.6))
    b.joint("Jaw", "Head", (0, 5.4, 8.0))
    b.joint("Lure", "Head", (0, 8.7, 9.4))
    b.joint("Tail", "Hips", (0, 5.4, -7.2))
    b.joint("Tail2", "Tail", (0, 5.0, -11.4))
    b.joint("Tail3", "Tail2", (0, 4.9, -15.2))
    for s, k in SIDES:
        b.xf = LOW
        b.joint("Fin" + k, "Chest", (3.4 * s, 7.0, 2.6))
        b.xf = Matrix.Identity(4)
        for (upper, lower, hand), parent, (a, q, f), first in ((ARM, "Chest", FRONT, .5), (LEG, "Hips", REAR, 0)):
            m = lambda p: (p[0] * s, p[1], p[2])
            b.joint(upper + k, parent, m(a))
            b.joint(lower + k, upper + k, m(q))
            b.joint(hand + k, lower + k, m(f))
            b.leg(hand + k, (upper + k, lower + k, hand + k), m(f), first if s < 0 else .5 - first)
    b.xf = LOW

    def hide(n, c):
        return "Back" if n.y > .5 else "Light" if n.y < -.35 else "Skin"
    # One long body, wide in front and thin behind
    b.tube("Chest", hide, [((0, 5.6, -2.0), 3.1, 2.3, 2.3), ((0, 5.8, 1.8), 3.7, 2.7, 2.6), ((0, 6.0, 5.6), 3.0, 2.4, 2.3)], n=10)
    b.tube("Hips", hide, [((0, 5.6, -1.2), 3.0, 2.2, 2.2), ((0, 5.4, -4.8), 2.9, 2.2, 2.1), ((0, 5.3, -7.8), 2.2, 1.9, 1.7)], n=10)
    b.tube("Neck", hide, [((0, 6.0, 4.6), 2.8, 2.3, 2.2), ((0, 6.2, 8.2), 2.7, 2.2, 2.0)], n=10)
    b.tube("Tail", hide, [((0, 5.3, -6.8), 2.2, 1.9, 1.7), ((0, 5.0, -11.8), 1.5, 1.45, 1.35)], n=8)
    b.tube("Tail2", hide, [((0, 5.0, -10.9), 1.5, 1.45, 1.35), ((0, 4.9, -15.6), .85, 1.0, .95)], n=8)
    b.tube("Tail3", "Skin", [((0, 4.9, -14.8), .85, 1.0, .95), ((0, 5.0, -18.0), .35, .55)], n=6)
    # Head: a wide, flat snout
    b.hull("Head", hide, [(2.7, 7.4, 7.6), (3.2, 6.1, 7.8), (1.7, 8.7, 8.2), (2.9, 6.9, 10.4), (3.0, 5.7, 10.6), (1.5, 8.4, 10.2), (1.8, 6.9, 14.4), (2.1, 5.7, 14.9), (1.0, 7.3, 13.6), (1.0, 6.4, 15.9), (1.1, 5.7, 16.0)])
    b.hull("Head", "Mouth", [(2.6, 5.85, 8.2), (1.8, 5.8, 14.6), (2.6, 5.5, 8.2), (1.8, 5.55, 14.6), (.8, 5.6, 15.4)])
    b.hull("Jaw", lambda n, c: "Light" if n.y < -.3 else "Skin", [(3.0, 5.1, 7.6), (2.9, 5.0, 10.6), (2.2, 4.9, 14.0), (1.2, 4.9, 15.3), (2.4, 3.6, 8.0), (2.2, 3.4, 11.0), (1.3, 3.7, 14.2), (.8, 3.3, 9.4)])
    b.hull("Jaw", "Mouth", [(2.5, 5.12, 8.2), (1.8, 5.05, 14.0), (.9, 5.0, 14.9), (2.5, 4.8, 8.2), (1.8, 4.75, 14.0)])
    b.teeth("Head", [(x * s, 5.8, z) for s in (-1, 1) for x, z in ((2.85, 9.4), (2.75, 10.8), (2.5, 12.2), (2.2, 13.6), (1.75, 14.9), (.7, 15.75))], (0, -1.0, .06), .34, big=(1, 4, 7, 10))
    b.teeth("Jaw", [(x * s, 4.95, z) for s in (-1, 1) for x, z in ((2.6, 10.1), (2.4, 11.5), (2.05, 12.9), (1.5, 14.2), (.55, 14.95))], (0, .9, .06), .3, big=(3, 8))
    b.horn("Lure", "Limb", [(0, 8.3, 9.2), (0, 10.6, 10.0), (0, 11.4, 12.0), (0, 10.7, 13.8)], .42, n=5)
    b.gem("Lure", "Spark", (0, 10.1, 14.0), (.75, .95, .75))
    for s, k in SIDES:
        b.xf = LOW
        b.hull("Head", "Plate", [(1.3 * s, 8.75, 8.9), (3.1 * s, 8.0, 8.8), (3.3 * s, 7.3, 9.2), (1.2 * s, 8.2, 12.0), (2.4 * s, 7.6, 11.4), (3.0 * s, 7.3, 10.6)], mirror=False)
        b.gem("Head", "Energy", (2.86 * s, 7.05, 10.2), (.4, .42, .85), (6, 14 * s, 0))
        for i in range(3):
            b.gem("Neck", "Energy", (2.95 * s, 6.3 - .1 * i, 5.4 + 1.0 * i), (.24, 1.2 - .12 * i, .22), (18, 0, 0))
        # Side fins with a glowing rim
        root = V((3.2 * s, 7.0, 2.8))
        b.blade("Fin" + k, "Plate", [root + V((0, .2, 1.3)), root + V((2.6 * s, 1.7, .4)), root + V((4.5 * s, 2.6, -2.6)), root + V((3.4 * s, 1.5, -2.9)), root + V((2.7 * s, 1.2, -4.0)), root + V((1.6 * s, .5, -3.1)), root + V((0, -.2, -1.6))], .28, .4)
        b.tube("Fin" + k, "Energy", [(root + V((0, .3, 1.3)), .24), (root + V((2.6 * s, 1.75, .45)), .24), (root + V((4.7 * s, 2.75, -2.8)), 0)], n=4)
        # Legs like paddles
        b.xf = Matrix.Identity(4)
        for (upper, lower, hand), (a, q, f) in ((ARM, FRONT), (LEG, REAR)):
            m = lambda p: V((p[0] * s, p[1], p[2]))
            b.tube(upper + k, "Skin", [(m(a).lerp(m(q), -.25), 1.6, 1.9), (m(a).lerp(m(q), .5), 1.5, 1.75), (m(q), 1.1, 1.2)], n=6, ref=(0, 1, 0))
            b.tube(lower + k, "Limb", [(m(q) + V((0, .5, 0)), 1.1, 1.2), (m(q).lerp(m(f), .45), 1.15, 1.3), (m(f), .85, .9)], n=6, ref=(0, 0, 1))
            c = m(f)
            fan = [c + V((x * s, -1.25 + (.12 if z < 1 else 0), z)) for x, z in ((-1.0, -.8), (-1.7, 2.0), (-.5, 1.7), (.1, 3.1), (.9, 1.6), (2.3, 2.1), (1.5, -.3), (.9, -.9))]
            b.hull(hand + k, "Limb", [c + V((-.8, .1, -.6)), c + V((.8, .1, -.6)), c + V((-.8, .1, .7)), c + V((.8, .1, .7)), c + V((-1.0, -1.3, -.9)), c + V((1.0, -1.3, -.9)), c + V((-1.1, -1.3, 1.4)), c + V((1.1, -1.3, 1.4))], mirror=False)
            mid = c + V((.2 * s, -.75, .9))
            n = len(fan)
            low = [V((p.x, 0, p.z)) for p in fan]
            b.piece(hand + k, "Plate", low + [mid], [[i, (i + 1) % n, n] for i in range(n)] + [list(range(n))])
    # Sail and tail fin
    b.xf = LOW
    b.extra = True
    for joint, z, y, h, w in (("Chest", 3.9, 8.0, 3.2, 2.6), ("Chest", 1.2, 8.2, 5.0, 3.3), ("Hips", -2.2, 7.6, 4.6, 3.3), ("Hips", -5.4, 7.2, 3.4, 2.9), ("Tail", -8.4, 6.7, 2.5, 2.4), ("Tail", -10.7, 6.2, 1.7, 2.0)):
        b.stem = (0, y - .3, z)
        b.blade(joint, "Plate", [(0, y - .4, z + w * .5), (0, y + h * .5, z + w * .15), (0, y + h, z - w * .75), (0, y + h * .45, z - w * .55), (0, y - .4, z - w * .5)], .3, .4)
        b.spike(joint, "Energy", (0, y - .1, z + w * .42), (0, y + h * 1.06, z - w * .8), .2, n=4)
    b.stem = (0, 4.8, -15.9)
    b.blade("Tail3", "Plate", [(0, 5.0, -15.8), (0, 7.4, -17.6), (0, 10.0, -20.4), (0, 7.2, -19.6), (0, 5.2, -18.9), (0, 3.9, -19.2), (0, 2.7, -19.8), (0, 3.7, -17.4)], .34, .35)
    b.spike("Tail3", "Energy", (0, 5.4, -16.0), (0, 10.3, -20.7), .24, n=4)
    b.spike("Tail3", "Energy", (0, 4.6, -16.0), (0, 2.5, -20.0), .22, n=4)
    b.extra, b.stem = False, None
    return b


def clips(b):
    stride, duty, length = 7.0, .62, 1.4

    def wave(p, a, u, up=0):
        for i, (j, k) in enumerate((("Tail", .8), ("Tail2", 1.1), ("Tail3", 1.4))):
            p.turn(j, up, a * k * math.sin(2 * math.pi * (u - .14 * i)), 0)

    def idle(p, u):
        w = 2 * math.pi * u
        breath, look = math.sin(2 * w), math.sin(w)
        p.move("Hips", 0, -.1 - .1 * breath, 0).turn("Chest", 1 * breath, 2.5 * look, 0).turn("Neck", -1.2 * breath, 5 * look, 0).turn("Head", 0, 4 * look, 2 * look).turn("Jaw", 5 + 3 * breath)
        p.turn("Lure", 9 * math.sin(2 * w - .8), 0, 10 * math.sin(w - .6)).both("Fin", 0, 4 * breath, 9 * math.sin(2 * w - .5))
        wave(p, 9, u)

    def walk(p, u):
        w = 2 * math.pi * u
        s = math.sin(w)
        p.move("Hips", .3 * math.cos(w), -.2 + .12 * math.cos(2 * w), 0).turn("Hips", 0, 9 * s, 2 * math.cos(w)).turn("Chest", 1.5, -13 * s, -2 * math.cos(w))
        p.turn("Neck", 0, -2 * s + 4 * math.sin(w - .7), 0).turn("Head", -1, 5 * math.sin(w - .3), 2 * s).turn("Jaw", 6 + 3 * math.cos(2 * w))
        p.turn("Lure", 8 * math.sin(2 * w - .8), 0, 14 * math.sin(w - .9)).both("Fin", 0, 6 * math.sin(2 * w), 8 * math.sin(2 * w - .6))
        wave(p, 17, u + .45)
        walk_legs(p, u, stride, duty, 1.5)

    def attack(p, t):
        # Pulls back like a bow, shoots forward, clamps down and rolls.
        coil, dash = curve(t, (0, 0), (.42, 1), (.56, 0)), snap(t, .42, .56) * curve(t, (.56, 1), (.95, .9), (1.4, 0))
        roll = math.sin((t - .56) * 17) * curve(t, (.56, 0), (.64, 1), (.92, 1), (1.12, 0))
        p.move("Hips", 0, -.35 * coil + .1 * dash, -2.2 * coil + 2.4 * dash).turn("Hips", 3 * coil - 2 * dash, 9 * coil)
        p.turn("Chest", -5 * coil + 3 * dash, -14 * coil, 6 * roll).turn("Neck", -10 * coil + 4 * dash, -6 * coil, 14 * roll).turn("Head", -17 * coil + 1 * dash, 0, 22 * roll)
        p.turn("Jaw", 36 * curve(t, (0, 0), (.38, 1), (.5, 1), (.57, 0), (1.4, 0)) + 2)
        p.turn("Lure", 38 * coil - 30 * dash).both("Fin", 0, -22 * coil + 26 * dash, -28 * coil + 16 * dash)
        p.turn("Tail", 4 * coil, -20 * coil + 16 * dash * math.cos(t * 9)).turn("Tail2", 5 * coil, -26 * coil + 24 * dash * math.cos(t * 9 - .8)).turn("Tail3", 0, -30 * coil + 30 * dash * math.cos(t * 9 - 1.6))

    return [Clip("Idle", 4, idle, every=4), Clip("Walk", length, walk, speed=stride / duty / length, every=1), Clip("Attack", 1.4, attack, loop=False, hit=.56, every=1)]


SCALE = (1.0, 1.5)     # one factor for a first deployment and for a full-grown Kaiju
# Drafts for other growth stages: a start for a designer, not a finished form.
STAGES = {
    "Hatchling": dict(size=.45, extra=.5, Head=1.2, Tail2=.85, Tail3=.85, Fin=.8),
    "Evolved": dict(size=1.3, extra=1.2, Fin=1.3, Head=1.04),
}
