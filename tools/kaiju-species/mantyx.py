# Mantyx, the first species besides Voltide: a storm mantis on six legs. It starts from the Insectoid base body and has
# four forms of its own. Colours: the roles take the plain Tide palette of client/Looks; in the game a strain and a
# mutation repaint them by role, as they do for Voltide.
#   Egg        a ribbed pod with two curled horns
#   Hatchling  a round nymph: huge eyes, stub hooks, no blades yet
#   Adult      the hunter: long scythes, a hood behind the head, closed wing cases
#   Evolved    four raised storm wings, a crown, double scythes and a tail that arches over its back
from kaijukit import *
import insectoid

TIDE = {"Deep": "10172D", "Skin": "19223A", "Limb": "304064", "Back": "466086", "Plate": "4D6CA8", "Light": "8EADE1", "Pale": "D5E9FF",
        "Energy": "00EBFF", "Bone": "FFF6DF", "Accent": "086BFF", "Spark": "A4FFFF"}
COLORS = {k: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) for k, h in TIDE.items()}
# Six decimals of blue are too many: the inside of the mouth is dark, whatever the strain.
COLORS["Mouth"] = (58, 18, 34)


def drop(b, joint, *roles, extra=None):
    """Takes parts of the base body off again."""
    for key in [k for k in b.tris if k[0] == joint and (not roles or k[1] in roles) and (extra is None or k[2] == extra)]:
        del b.tris[key], b.roots[key]


def base(T):
    """The Insectoid body with a jaw that opens like every other Kaiju, and a point that says where its mouth is."""
    b = insectoid.build(T)
    b.colors = COLORS
    old = b.joints.copy()
    b.joints.clear()
    for name, info in old.items():
        if name == "JawL":
            b.joint("Jaw", "Head", (0, 14.0, 6.6))
        if name in ("JawL", "JawR"):
            info["parent"] = "Jaw"
        b.joints[name] = info
    b.joint("Mouth", "Head", (0, 13.1, 8.9))
    b.joint("Crown", "Head", (0, 16.2, 6.0))
    # Lower lip, and the dark inside that shows when it opens.
    b.hull("Jaw", "Limb", [(.75, 13.5, 6.4), (.6, 12.9, 8.3), (.7, 13.0, 6.4), (.4, 13.3, 8.6)])
    b.hull("Head", "Mouth", [(.5, 13.75, 7.0), (.4, 13.7, 8.1), (.3, 13.45, 7.6)])
    # The abdomen glows stronger from the side: two lines of light along it.
    for s, _ in SIDES:
        for joint, at, w in (("Tail", (2.35 * s, 8.6, -5.7), 1.0), ("Tail2", (2.2 * s, 9.3, -8.4), .9)):
            b.gem(joint, "Energy", at, (.3, .34, w), (0, -8 * s, 0))
    return b


def egg(T):
    """Parts E00 to E05 as in the Voltide egg, because the hatching film takes them apart one by one: foot, ribs,
    lower shell, lid, light and sparks. The lid comes off at 3.9."""
    b = Body("Egg", COLORS, 9)
    b.joint("Shell", "Base", (0, 0, 0))
    ring = lambda y0, r0, y1, r1, y2, r2: [((0, y0, 0), r0 / G), ((0, y1, 0), r1 / G), ((0, y2, 0), r2 / G)]
    G = 1.0
    b.tube("Shell", "Deep", [((0, 0, 0), 1.35), ((0, .3, 0), 1.62), ((0, .62, 0), 1.55)], n=10, turn=0)
    # Ribs: dark plates that stand out between the rings, a spine down each side.
    for i in range(5):
        a = i * 2 * math.pi / 5 + math.pi / 2
        d = V((math.sin(a), 0, math.cos(a)))
        b.blade("Shell", "Limb", [d * 1.55 + V((0, .25, 0)), d * 2.42 + V((0, 1.15, 0)), d * 2.2 + V((0, 1.75, 0)), d * 2.5 + V((0, 2.45, 0)), d * 2.15 + V((0, 3.0, 0)), d * 2.25 + V((0, 3.62, 0)), d * 1.7 + V((0, 3.8, 0))], .2, .3)
    for y0, r0, y1, r1, y2, r2 in ((.45, 1.5, .95, 2.02, 1.5, 1.86), (1.42, 1.74, 2.05, 2.16, 2.7, 1.92), (2.6, 1.8, 3.15, 2.08, 3.9, 1.76)):
        b.tube("Shell", "Skin", ring(y0, r0, y1, r1, y2, r2), n=10, turn=0)
    # Lid: two smaller rings, and horns that curl towards each other.
    for role, rows in (("Back", ring(3.92, 1.74, 4.3, 1.78, 4.85, 1.34)), ("Back", ring(4.78, 1.22, 5.1, 1.26, 5.62, .5))):
        b.tube("Shell", role, rows, n=10, turn=0)
    for s, _ in SIDES:
        b.horn("Shell", "Back", [(.45 * s, 5.2, 0), (1.05 * s, 5.75, -.1), (1.0 * s, 6.25, -.1), (.55 * s, 6.38, 0)], .3, n=5)
    # Light in the grooves between the rings, brightest where it will open.
    for y, r in ((1.46, 1.86), (2.65, 1.94), (4.82, 1.36)):
        b.tube("Shell", "Energy", [((0, y - .07, 0), r), ((0, y + .07, 0), r)], n=10, turn=0)
    for i in range(5):
        a = i * 2 * math.pi / 5 + math.pi / 2 + math.pi / 5
        d, w = V((math.sin(a), 0, math.cos(a))), V((math.cos(a), 0, -math.sin(a)))
        b.blade("Shell", "Energy", [d * 2.1 + V((0, 2.5, 0)), d * 2.12 + w * .2 + V((0, 2.05, 0)), d * 2.05 + V((0, 1.62, 0)), d * 2.12 - w * .2 + V((0, 2.05, 0))], .12, .3)
    for s, _ in SIDES:
        b.gem("Shell", "Spark", (0, 5.72, .02), (.26, .4, .26))
        break
    return b


def hatchling(T):
    b = base(T)
    for k in "LR":
        drop(b, "Claw" + k)
        drop(b, "Arm" + k, "Plate")
        for n in "123":
            drop(b, "Leg%s%s" % (n, k), "Plate")
    drop(b, "Head", extra=True)
    drop(b, "Tail", extra=True)
    drop(b, "Tail2", extra=True)
    drop(b, "Head", "Spark")
    drop(b, "Chest", "Plate")
    b.hull("Chest", "Back", [(1.2, 13.6, 4.2), (1.7, 12.4, 3.6), (1.2, 10.8, 2.6), (.5, 13.8, 3.4), (.5, 11.4, 2.0)])
    for s, k in SIDES:
        # Eyes that are half of its face, with a glint.
        b.gem("Head", "Energy", (1.55 * s, 15.2, 6.7), (.95, 1.3, 1.05), (-16, 24 * s, 12 * s))
        b.gem("Head", "Spark", (1.75 * s, 15.75, 7.35), (.3, .36, .3))
        # Feelers with a bulb of light.
        b.extra = True
        b.horn("Head", "Limb", [(.55 * s, 16.0, 5.8), (1.0 * s, 17.4, 5.2), (1.5 * s, 18.3, 5.6)], .3, n=4)
        b.extra = False
        b.gem("Head", "Energy", (1.5 * s, 18.3, 5.6), (.42, .42, .42))
        # A stub of a hook where the scythe will be.
        x = 4.95 * s
        b.hull("Claw" + k, "Limb", [(x - .75, 15.2, 8.0), (x + .75, 15.2, 8.0), (x - .7, 13.6, 8.0), (x + .7, 13.6, 8.0), (x - .55, 14.8, 9.8), (x + .55, 14.8, 9.8), (x - .5, 13.5, 9.6), (x + .5, 13.5, 9.6)], mirror=False)
        b.blade("Claw" + k, "Pale", [(x, 14.7, 9.2), (x, 14.6, 10.6), (x * .97, 13.4, 11.4), (x * .95, 11.7, 11.2), (x * .97, 12.8, 10.4), (x, 13.5, 9.2)], .4, .35)
        # Buds of the wings to come.
        b.hull("Hips", "Light", [(.6 * s, 9.9, 1.4), (1.7 * s, 9.6, 1.0), (.7 * s, 10.3, -2.2), (1.9 * s, 9.7, -2.4), (1.3 * s, 10.5, -.6), (1.2 * s, 9.5, -3.4)], mirror=False)
    b.gem("Head", "Pale", (0, 15.7, 7.15), (.35, .5, .3))
    return b.grow(size=.462, extra=1, Head=1.62, Neck=.8, Chest=.92, Claw=1.0, Arm=.85, Tail=1.12, Tail2=.72, Hips=1.08, Shin1=.72, Shin2=.72, Shin3=.72)


def adult(T):
    b = base(T)
    drop(b, "Head", "Spark")
    for s, k in SIDES:
        # Eyes of light: in the films they are all that is left of it in the dark.
        b.gem("Head", "Energy", (1.85 * s, 15.2, 6.4), (.75, 1.15, .95), (-20, 26 * s, 18 * s))
        b.gem("Head", "Spark", (2.2 * s, 15.65, 7.0), (.24, .3, .24))
        # Hood: a plate behind the head that opens like a collar.
        b.hull("Chest", "Back", [(.5 * s, 13.6, 3.7), (2.4 * s, 13.3, 3.6), (3.7 * s, 14.9, 2.6), (3.3 * s, 16.6, 1.9), (1.7 * s, 15.9, 2.4), (.4 * s, 14.6, 3.1), (2.3 * s, 14.4, 2.5), (1.6 * s, 13.2, 2.6)], mirror=False)
        b.blade("Chest", "Energy", [(1.3 * s, 14.3, 3.65), (2.7 * s, 14.7, 3.45), (3.0 * s, 15.8, 2.75), (1.9 * s, 15.3, 3.1)], .16, .4)
        # Closed wing cases, tips past the first plates of the abdomen.
        b.blade("Hips", "Light", [(.45 * s, 9.9, 1.9), (1.7 * s, 9.6, 1.9), (2.9 * s, 9.9, -1.2), (3.1 * s, 11.2, -5.4), (2.0 * s, 12.0, -7.6), (.9 * s, 11.7, -5.2), (.4 * s, 10.7, -1.4)], .3, .3)
        b.blade("Hips", "Energy", [(1.2 * s, 10.25, .8), (1.7 * s, 10.3, .2), (2.35 * s, 11.5, -5.2), (1.9 * s, 11.7, -5.8)], .3, .3)
        # A comb on the scythe.
        for i, (y, z) in enumerate(((14.0, 9.6), (12.9, 10.7), (11.5, 11.6))):
            b.spike("Claw" + k, "Bone", (4.75 * s, y, z), (4.55 * s, y - 1.1, z - .75), .26, n=4)
    return b


def evolved(T):
    b = adult(T)
    drop(b, "Hips", "Light")
    drop(b, "Hips", "Energy")
    for s, k in SIDES:
        # Four storm wings, raised: tall ones over the back, low ones behind them.
        b.blade("Hips", "Light", [(.9 * s, 9.4, 1.6), (2.2 * s, 9.3, .8), (4.6 * s, 13.4, -2.6), (6.5 * s, 18.6, -5.4), (6.3 * s, 21.6, -7.6), (4.3 * s, 19.0, -6.4), (2.2 * s, 14.2, -3.2)], .36, .28, root=(1.4 * s, 9.4, 1.0))
        b.blade("Hips", "Energy", [(1.9 * s, 10.6, .2), (3.0 * s, 12.0, -1.2), (5.7 * s, 18.2, -5.2), (6.0 * s, 20.6, -7.0), (4.7 * s, 18.0, -5.7)], .4, .25, root=(1.4 * s, 9.4, 1.0))
        b.blade("Hips", "Plate", [(1.0 * s, 9.2, -1.2), (2.4 * s, 8.9, -1.8), (5.8 * s, 11.0, -6.2), (7.6 * s, 13.8, -10.0), (5.2 * s, 13.2, -9.2), (2.2 * s, 11.0, -4.6)], .34, .28, root=(1.4 * s, 9.0, -1.4))
        b.blade("Hips", "Energy", [(2.4 * s, 9.9, -3.2), (3.6 * s, 10.5, -4.6), (6.7 * s, 13.0, -9.0), (4.9 * s, 12.4, -8.2)], .38, .25, root=(1.4 * s, 9.0, -1.4))
        # A second, shorter blade under the first.
        x = 5.1 * s
        b.blade("Claw" + k, "Light", [(x, 14.4, 8.0), (x * 1.04, 13.4, 9.4), (x * 1.08, 11.2, 10.2), (x * 1.06, 8.9, 9.7), (x * 1.03, 11.0, 8.9), (x, 12.8, 7.7)], .36, .35)
        b.blade("Claw" + k, "Energy", [(x * 1.03, 12.6, 8.6), (x * 1.075, 10.9, 9.5), (x * 1.06, 8.5, 9.45), (x * 1.03, 10.8, 8.7)], .22, .35)
        # Crown: three points a side.
        b.extra = True
        for base_, tip, r in (((.55, 16.2, 5.9), (.9, 19.3, 4.4), .5), ((1.3, 15.9, 5.1), (3.0, 18.4, 3.2), .5), ((1.7, 15.2, 4.9), (3.6, 15.9, 2.6), .45)):
            b.spike("Head", "Light", (base_[0] * s, *base_[1:]), (tip[0] * s, *tip[1:]), r, n=4, bulge=.25)
        b.extra = False
        # Shoulder guards.
        b.hull("Arm" + k, "Plate", [(1.7 * s, 13.6, 4.4), (3.6 * s, 14.9, 5.2), (4.3 * s, 14.2, 6.6), (2.2 * s, 13.9, 6.4), (3.9 * s, 15.9, 4.4), (2.6 * s, 13.0, 4.6)], mirror=False)
    b.gem("Head", "Energy", (0, 16.0, 7.0), (.42, .8, .4), (-24, 0, 0))
    # The sting: light that hangs over its back.
    drop(b, "Tail2", "Bone")
    b.horn("Tail2", "Limb", [(0, 10.0, -11.4), (0, 12.2, -13.6), (0, 14.8, -13.4)], .85, n=5)
    b.blade("Tail2", "Energy", [(0, 13.8, -13.9), (0, 15.6, -14.4), (0, 17.9, -12.2), (0, 16.0, -12.6), (0, 14.2, -12.8)], .4, .3)
    return b.grow(size=1.34, extra=1.15, Head=1.12, Claw=1.02, Chest=1.05, Tail2=1.05)


STAGES = {"Egg": egg, "Hatchling": hatchling, "Adult": adult, "Evolved": evolved}
PREFIX = {"Egg": "E", "Hatchling": "MH", "Adult": "MA", "Evolved": "ME"}
# Growth of each form, as in SpeciesRegistry: smallest and largest factor on the model.
SCALE = {"Hatchling": (.8, 1.65), "Adult": (.77, 1.22), "Evolved": (1, 1.15)}


def clips(b, stage):
    old = {c.name: c for c in insectoid.clips(b)}
    young = stage == "Hatchling"

    def fold(p, k, arm=0, claw=0):
        """Scythes folded in front of the chest: it prays until it strikes."""
        for s, side in SIDES:
            p.turn("Arm" + side, (-26 + arm) * k, -6 * s * k, 5 * s * k)
            p.turn("Claw" + side, (62 + claw) * k, -4 * s * k)

    def idle(p, u):
        w = 2 * math.pi * u
        a, c = math.sin(w), math.sin(2 * w)
        p.move("Hips", .15 * a, -.3 + .22 * c, 0).turn("Chest", 2 * c, 4 * a, 0).turn("Neck", 0, 5 * a, 0)
        tick = curve(u % .5, (.0, 0), (.06, 1), (.2, 1), (.27, 0)) * (1 if u < .5 else -1)
        big = 1.35 if young else 1
        p.turn("Head", 3 * c, 8 * tick * big, 15 * tick * big).both("Jaw", 0, -9 - 8 * math.sin(6 * w))
        fold(p, 1)
        p.turn("ArmL", 4 * c, 0, 3 * a).turn("ArmR", 4 * c, 0, 3 * a).turn("ClawL", 6 * math.sin(2 * w - .6)).turn("ClawR", 6 * math.sin(2 * w - 1.4))
        p.turn("Tail", 3 * math.sin(2 * w - .8), (6 if young else 3) * a).turn("Tail2", 5 * math.sin(2 * w - 1.4), (9 if young else 4) * a)

    def walk(p, u):
        old["Walk"].pose(p, u)
        fold(p, .8)

    def reach(p, t, wind, cut):
        """From folded to open and back, so that a blow starts and ends in the pose it lives in."""
        fold(p, max(0, 1 - max(wind, cut)))

    def attack(p, t):
        # Folds back like a spring, then cuts crosswise: left first, right a beat later.
        wind = curve(t, (0, 0), (.36, 1), (.5, 0))
        cutL, cutR = snap(t, .36, .47) * curve(t, (.47, 1), (.75, .9), (1.2, 0)), snap(t, .46, .57) * curve(t, (.57, 1), (.8, .9), (1.2, 0))
        reach(p, t, curve(t, (0, 0), (.3, 1), (.57, 1), (.75, .9), (1.2, 0)), 0)
        old["Attack"].pose(p, t)
        # The longer blades of an Evolved stay just above the ground.
        p.move("Hips", 0, .75 * max(cutL, cutR) if stage == "Evolved" else 0, 0)

    def slam(p, t):
        # Rears up on its hind legs with both scythes high, and comes down on them.
        up = curve(t, (0, 0), (.42, 1), (.5, 1), (.62, 0))
        down = snap(t, .5, .6) * curve(t, (.6, 1), (.86, .95), (1.3, 0))
        reach(p, t, up, down)
        p.move("Hips", 0, 1.5 * up - (.75 if stage == "Evolved" else 1.2) * down, -1.6 * up + 1.0 * down).turn("Hips", -15 * up + 9 * down)
        p.turn("Chest", -20 * up + 25 * down).turn("Neck", 6 * up - 10 * down).turn("Head", 12 * up - 14 * down).both("Jaw", 0, -24 * max(up, down))
        for s, k in SIDES:
            p.turn("Arm" + k, -66 * up + 8 * down, -4 * s * up, 12 * s * up)
            p.turn("Claw" + k, -30 * up - 4 * down)
        p.turn("Jaw", 18 * up + 6 * down).turn("Tail", 14 * up - 12 * down).turn("Tail2", 12 * up - 14 * down)

    def storm(p, t):
        # Digs in, arches its tail over its back like a scorpion, and throws the charge out of its mouth.
        load = curve(t, (0, 0), (.6, 1), (.72, 1), (.86, 0))
        out = snap(t, .68, .8) * curve(t, (.8, 1), (1.3, .95), (1.7, 0))
        reach(p, t, load * .5, out)
        shake = .8 * math.sin(t * 70) * max(load * smooth(t / .5), out * .7)
        p.move("Hips", 0, -.9 * load - .5 * out, -1.2 * load + .9 * out).turn("Hips", 3 * load - 2 * out)
        p.turn("Chest", -14 * load + 15 * out + shake, shake).turn("Neck", -12 * load + 8 * out).turn("Head", 14 * load - 18 * out, 0, shake)
        p.turn("Jaw", 4 * load + 30 * out).both("Jaw", 0, -10 * load - 38 * out)
        for s, k in SIDES:
            p.turn("Arm" + k, -10 * load + 12 * out, 10 * s * out, (8 * load + 34 * out) * s).turn("Claw" + k, -10 * load - 14 * out)
        p.turn("Tail", 24 * load + 16 * out).turn("Tail2", 30 * load + 20 * out)

    made = [Clip("Idle", 4, idle, every=2), Clip("Walk", old["Walk"].length, walk, speed=old["Walk"].speed), Clip("Attack", 1.2, attack, loop=False, hit=.47, every=1)]
    # A hatchling never fights, so it only has the first three.
    return made if young else made + [Clip("Slam", 1.3, slam, loop=False, hit=.6, every=1), Clip("Storm", 1.7, storm, loop=False, hit=.8, every=1)]
