# Avian: two legs and folding wings. Stands with its wings up like a cloak and opens them for the blow.
from kaijukit import *

# Wing in three parts. Spread: where a part points with an open wing. Folded: the same at rest. A frame is the way
# along the arm and the way the feathers hang; both for the right wing, the left one is its mirror image.
SPREAD = (((1, .18, -.18), (0, 0, -1)), ((1, .06, .16), (0, 0, -1)), ((1, -.1, -.22), (0, 0, -1)))
FOLDED = (((.52, .36, -.80), (.1, -.9, -.4)), ((.20, .50, .86), (.16, -1, -.12)), ((-.05, -.42, -.90), (.10, -.9, .42)))
LONG = (5.0, 7.4, 3.2)
SHOULDER = V((3.1, 13.9, .8))
LOW = shift((0, -1.7, 0))                                                           # the trunk, on shorter legs
BROAD = LOW @ Matrix.Diagonal((1.38, 1, 1.18, 1))
BIG = LOW @ shift((0, 20, 4.4)) @ Matrix.Scale(1.22, 4) @ shift((0, -20, -4.4))     # the head


def axes(way, hang):
    a = V(way).normalized()
    f = V(hang) - a * V(hang).dot(a)
    f.normalize()
    return Matrix((a, f, a.cross(f))).transposed()


def fold(i, s):
    """Rotation from the spread to the folded wing part, for side s."""
    m = axes(*FOLDED[i]) @ axes(*SPREAD[i]).inverted()
    if s < 0:
        flip = Matrix.Diagonal((-1, 1, 1))
        m = flip @ m @ flip
    return m


def build(T):
    black = (0, 0, 0)
    red = T["Barn"]
    b = Body("Avian", {
        "Deep": mix(red, black, .62), "Skin": T["Porch"], "Limb": T["Rail"], "Back": mix(red, black, .22),
        "Plate": red, "Light": T["Paper"], "Pale": mix(T["Peach"], T["Porch"], .35), "Energy": T["LavaCore"], "Bone": mix(T["Hull"], T["Steel"], .3),
        "Accent": T["Peach"], "Spark": T["Charge"], "Mouth": mix(red, black, .35)}, 11)
    b.xf = LOW
    b.joint("Hips", "Base", (0, 10.6, -1.0))
    b.joint("Chest", "Hips", (0, 12.0, .2))
    b.joint("Neck", "Chest", (0, 15.6, 2.6))
    b.joint("Head", "Neck", (0, 20.0, 4.4))
    b.joint("Jaw", "Head", (0, 19.4, 5.4))
    b.joint("Tail", "Hips", (0, 11.0, -3.4))
    b.joint("Tail2", "Tail", (0, 9.4, -7.4))
    for s, k in SIDES:
        b.xf = Matrix.Identity(4)
        b.joint("Leg" + k, "Hips", (2.5 * s, 8.7, -1.0))
        b.joint("Shin" + k, "Leg" + k, (3.2 * s, 6.0, 1.8))
        b.joint("Foot" + k, "Shin" + k, (3.2 * s, 1.7, -1.0))
        b.leg(k, ("Leg" + k, "Shin" + k, "Foot" + k), (3.2 * s, 1.7, -1.0), 0 if s < 0 else .5)
    b.xf = BROAD

    def down(n, c):
        return "Back" if n.y > .62 or n.z < -.7 else "Skin"
    b.hull("Hips", down, [(2.0, 12.8, .4), (2.4, 10.8, .6), (1.6, 8.6, .4), (1.9, 12.6, -2.4), (2.2, 10.6, -2.8), (1.4, 8.9, -1.8), (.8, 13.2, -1.8), (.8, 11.4, -4.0), (.7, 9.8, 1.6)])
    b.hull("Chest", down, [(2.7, 16.0, 1.2), (3.1, 13.8, 1.6), (2.2, 11.4, 1.2), (1.7, 16.6, 3.2), (2.1, 14.0, 4.4), (1.3, 11.4, 3.2), (2.2, 16.2, -1.0), (2.3, 13.2, -2.0), (1.6, 11.2, -1.6), (.8, 17.2, .4), (.6, 14.2, 5.1), (.8, 13.6, -2.8)])
    # Breast feathers in three rows
    for y, z, w, n in ((15.6, 4.0, 1.9, 3), (13.8, 4.7, 2.1, 3), (12.2, 4.0, 1.6, 2)):
        for i in range(n):
            x = (i / (n - 1) - .5) * w * 1.5
            b.spike("Chest", "Pale", (x, y + .5, z - .1 - abs(x) * .4), (x * 1.05, y - 1.9, z + .35 - abs(x) * .35), .8, n=4, flat=.4, bulge=.1)
    b.tube("Neck", "Skin", [((0, 14.8, 1.4), 2.0, 2.0), ((0, 17.2, 2.8), 1.45, 1.5), ((0, 19.0, 3.7), 1.25, 1.25), ((0, 20.6, 4.4), 1.35, 1.3)], n=8, ref=(0, .4, -1))
    # Collar
    for s in (-1, 1):
        for x, y, z, tx, ty, tz in ((.5, 17.0, 1.7, .8, 15.6, -1.2), (1.3, 16.8, 2.2, 2.7, 15.2, .4), (1.5, 16.4, 3.2, 2.6, 14.3, 3.0), (.8, 16.0, 4.2, 1.2, 13.6, 5.0)):
            b.spike("Neck", "Plate", (x * s, y, z), (tx * s, ty, tz), .85, n=4, flat=.45, bulge=.15)
    # Head: a hooked beak below a crest
    b.xf = BIG
    b.hull("Head", down, [(1.2, 21.8, 3.8), (1.6, 20.4, 3.8), (1.3, 19.2, 4.2), (1.1, 21.9, 5.4), (1.5, 20.6, 5.9), (1.3, 19.5, 6.0), (.6, 21.2, 6.8), (.7, 19.7, 6.8), (.7, 21.4, 3.0)])
    b.hull("Head", "Limb", [(1.1, 20.7, 6.0), (1.25, 19.65, 5.9), (.62, 20.65, 7.9), (.8, 19.65, 8.0), (.25, 21.05, 6.6), (.2, 20.75, 8.4), (.3, 20.1, 10.0), (.4, 19.45, 9.2)])
    b.hull("Head", "Bone", [(.34, 20.35, 9.3), (.42, 19.4, 9.1), (.2, 20.3, 10.0), (.2, 19.2, 10.6), (0, 17.9, 10.7), (.25, 19.1, 9.6)])
    b.hull("Jaw", "Limb", [(1.05, 19.45, 5.6), (.6, 19.35, 8.0), (.2, 19.2, 8.9), (.8, 18.85, 5.8), (.35, 18.8, 7.8)])
    for s, k in SIDES:
        b.gem("Head", "Spark", (1.38 * s, 20.75, 5.35), (.3, .32, .62), (14, -10 * s, 0))
        b.hull("Head", "Plate", [(1.0 * s, 22.1, 3.6), (2.0 * s, 21.7, 3.7), (2.05 * s, 21.1, 4.5), (.3 * s, 21.35, 7.6), (1.1 * s, 20.95, 6.9), (.6 * s, 22.0, 5.6)], mirror=False)
    b.extra = True
    for x, y, z, tx, ty, tz, r in ((0, 21.6, 4.6, 0, 26.4, .4, .75), (.55, 21.6, 4.0, 1.5, 25.0, -.9, .62), (-.55, 21.6, 4.0, -1.5, 25.0, -.9, .62), (.7, 21.0, 3.4, 2.2, 22.9, -1.4, .5), (-.7, 21.0, 3.4, -2.2, 22.9, -1.4, .5)):
        b.stem = (x, y, z)
        b.spike("Head", "Plate", (x, y, z), (tx, ty, tz), r, n=4, flat=.4, bulge=.3)
        a, c = V((x, y, z)), V((tx, ty, tz))
        b.spike("Head", "Energy", a.lerp(c, .66), a.lerp(c, 1.07), r * .62, n=4, flat=.55)
    b.extra, b.stem = False, None
    # Tail: a fan of long feathers
    b.xf = BROAD
    b.tube("Tail", "Skin", [((0, 11.2, -2.4), 1.6, 1.6), ((0, 9.8, -6.0), .95, .9), ((0, 9.3, -7.8), .8, .6)], n=7)
    for x, y, l, w in ((0, 9.7, 7.4, 1.0), (1.0, 9.5, 6.6, .95), (2.1, 9.2, 5.4, .85)):
        for s in ((-1, 1) if x else (1,)):
            a, c = V((x * .35 * s, y, -6.8)), V((x * 1.35 * s, y - 2.6, -7.0 - l))
            b.spike("Tail2", "Plate", a, c, w, n=4, flat=.3, bulge=.25)
            b.spike("Tail2", "Energy", a.lerp(c, .72), a.lerp(c, 1.05), w * .55, n=4, flat=.42)
    for s, k in SIDES:
        # Legs: feathered thighs, scaly shanks, talons
        b.xf = Matrix.Identity(4)
        b.tube("Leg" + k, "Skin", [((2.5 * s, 9.6, -1.4), 1.8, 2.2), ((3.0 * s, 7.4, .5), 2.0, 2.4), ((3.2 * s, 5.4, 1.9), 1.2, 1.25)], n=7)
        b.tube("Shin" + k, "Limb", [((3.2 * s, 6.3, 1.9), 1.05, 1.0), ((3.2 * s, 3.9, .3), .85, .95), ((3.2 * s, 1.6, -1.0), .8, .85)], n=6)
        b.spike("Shin" + k, "Bone", (3.2 * s, 3.4, -.5), (3.3 * s, 4.4, -2.6), .5, n=4)
        for x, z, l in ((-1.0, 1.0, 3.1), (0, 1.0, 3.8), (1.0, 1.0, 3.1)):
            way = V((x * .55, 0, z)).normalized()
            foot = V((3.2 * s, 0, -1.0))
            b.tube("Foot" + k, "Limb", [(foot + V((0, 1.5, -.1)), .85), (foot + way * l * .5 + V((0, .92, 0)), .72, .66), (foot + way * l + V((0, .66, 0)), .5, .5)], n=5)
            b.horn("Foot" + k, "Bone", [foot + way * (l - .15) + V((0, .55, 0)), foot + way * (l + .9) + V((0, .7, 0)), foot + way * (l + 1.6) + V((0, .01, 0))], .5, n=4)
        b.horn("Foot" + k, "Bone", [(3.2 * s, 1.3, -1.3), (3.2 * s, .9, -2.9), (3.2 * s, .01, -3.6)], .55, n=4)
        # Wings, built open and laid against the body
        at_open, at = V((SHOULDER.x * s, SHOULDER.y, SHOULDER.z)), V((SHOULDER.x * s, SHOULDER.y, SHOULDER.z))
        parent = "Chest"
        for i, joint in enumerate(("Wing" + k, "Wing2" + k, "Wing3" + k)):
            way, hang = V(SPREAD[i][0]).normalized(), V((0, 0, -1))
            way.x *= s
            R = fold(i, s)
            b.joint(joint, parent, at)
            b.xf = shift(at) @ R.to_4x4() @ shift(-at_open)
            q = at_open + way * LONG[i]
            r1, r2 = ((1.5, 1.1), (1.1, .85), (.85, .5))[i]
            b.tube(joint, "Plate", [(at_open - way * .4, r1, r1 * .85), (at_open.lerp(q, .5), r1 * 1.05, r1 * .85), (q + way * .2, r2, r2 * .85)], n=6, ref=(0, 1, 0))
            # Long feathers below, short ones over their roots
            count, reach, spread = ((3, 5.0, 0), (4, 7.2, .12), (6, 10.5, 1.3))[i]
            for f in range(count):
                t = (f + .5) / count
                root = at_open.lerp(q, t if i < 2 else .25 + .75 * t)
                turn = spread * (t if i == 2 else t - .5)
                go = (hang * math.cos(turn) + way * math.sin(turn)).normalized()
                size = reach * (1 if i < 2 else .82 + .18 * math.sin(math.pi * t)) * (.86 + .14 * t if i < 2 else 1)
                tip = root + go * size + V((0, -.12 * f, 0))
                wide = LONG[i] / count * .66 if i < 2 else 1.05
                b.spike(joint, "Plate", root + V((0, -.12 - .1 * (f % 2), 0)), tip, wide, n=4, flat=.24, bulge=.18, ref=(0, 1, 0))
                if i > 0:
                    b.spike(joint, "Energy", root.lerp(tip, .74) + V((0, -.1 * (f % 2), 0)), root.lerp(tip, 1.04), wide * .52, n=4, flat=.36, ref=(0, 1, 0))
            for f in range(3):
                root = at_open.lerp(q, (f + .5) / 3)
                b.spike(joint, "Pale", root + V((0, .3, .2)), root + hang * (2.5 + .5 * i) + V((0, .1, 0)), LONG[i] / 3 * .62, n=4, flat=.3, bulge=.15, ref=(0, 1, 0))
            if i == 2:
                b.horn(joint, "Bone", [at_open + V((0, .2, .5)), at_open + V((.3 * s, .5, 1.6)), at_open + V((1.2 * s, .2, 2.4))], .42, n=4)
            b.xf = Matrix.Identity(4)
            at, at_open, parent = at + R @ (q - at_open), q, joint
    return b


def wings(p, amount, flap=0, sweep=0, late=.0):
    """amount 0 is folded, 1 is spread. flap lifts the open wing (degrees), sweep brings it forward."""
    for s, k in SIDES:
        up = Matrix.Identity(3)
        for i, joint in enumerate(("Wing" + k, "Wing2" + k, "Wing3" + k)):
            to = fold(i, s).inverted()
            a = max(0, min(1, amount * (1 + late * i) - late * i)) if late else amount
            local = Matrix.Identity(3).to_quaternion().slerp((up.inverted() @ to).to_quaternion(), a).to_matrix()
            if i == 0:
                local = rot(0, -sweep * s * a, flap * s * a).to_3x3() @ local
            elif flap:      # the outer parts follow a little later
                axis = (up.inverted() @ V((0, 0, 1)))
                local = Matrix.Rotation(math.radians(flap * .35 * s * a), 3, axis) @ local
            p.set(joint, local.to_4x4())
            up = to


def clips(b):
    stride, duty, length = 8.4, .6, 1.2

    def idle(p, u):
        w = 2 * math.pi * u
        breath, look = math.sin(2 * w), math.sin(w)
        p.move("Hips", 0, -.15 - .1 * breath, 0).turn("Chest", 1.5 * breath, 2 * look, 0).turn("Neck", -2 * breath, 6 * look, 0)
        peek = curve(u, (.1, 0), (.14, 1), (.36, 1), (.4, 0), (.6, 0), (.64, -1), (.84, -1), (.88, 0))      # a bird looks in jumps
        p.turn("Head", 2, 22 * peek, 12 * peek).turn("Jaw", 2 + 10 * max(0, math.sin(w * 2 + 1)) ** 12)
        wings(p, .035 + .03 * breath)
        p.turn("Tail", 4 * math.sin(2 * w - .8), 4 * look).turn("Tail2", 6 * math.sin(2 * w - 1.5), 5 * look)

    def walk(p, u):
        w = 2 * math.pi * u
        dip = math.cos(2 * w)
        p.move("Hips", -.3 * math.cos(w - .5), -.55 - .26 * dip, 0).turn("Hips", 5, -5 * math.cos(w), 2.5 * math.cos(w - .5)).turn("Chest", 3 + 2 * dip, 6 * math.cos(w), -2 * math.cos(w - .5))
        bob = math.sin(2 * w + .4)
        p.turn("Neck", 5 * bob, 0, 0).turn("Head", -8 - 5 * bob, -1 * math.cos(w), 0).turn("Jaw", 3 + 2 * dip)
        wings(p, .06 + .035 * math.sin(2 * w - .6))
        p.turn("Tail", 4 + 4 * math.sin(2 * w - .8), 6 * math.sin(w)).turn("Tail2", 6 * math.sin(2 * w - 1.5), 8 * math.sin(w - .8))
        walk_legs(p, u, stride, duty, 2.2, curl=40)

    def attack(p, t):
        # Wings open wide and high, then one beat forward with the beak behind it.
        up, beat = curve(t, (0, 0), (.5, 1), (.6, 1), (.76, 0)), snap(t, .6, .76) * curve(t, (.76, 1), (1.0, .85), (1.5, 0))
        p.move("Hips", 0, .8 * up - 1.5 * beat, -.9 * up + 1.7 * beat).turn("Hips", -10 * up + 16 * beat).turn("Chest", -12 * up + 14 * beat)
        p.turn("Neck", -16 * up + 30 * beat).turn("Head", 6 * up - 34 * beat).turn("Jaw", 24 * curve(t, (.1, 0), (.45, 1), (.72, 1), (.78, .1), (1.1, 0)) + 2)
        wings(p, curve(t, (.05, 0), (.42, 1), (1.05, 1), (1.5, 0)), 40 * up - 4 * beat, -14 * up + 40 * beat)
        p.turn("Tail", 14 * up - 18 * beat).turn("Tail2", 12 * up - 14 * beat)

    return [Clip("Idle", 5, idle, every=2), Clip("Walk", length, walk, speed=stride / duty / length, every=1), Clip("Attack", 1.6, attack, loop=False, hit=.76, every=1)]


SCALE = (.9, 1.15)     # one factor for a first deployment and for a full-grown Kaiju
# Drafts for other growth stages: a start for a designer, not a finished form.
STAGES = {
    "Hatchling": dict(size=.42, extra=.45, Head=1.35, Wing=.7, Wing2=.75, Wing3=.7),
    "Evolved": dict(size=1.15, extra=1.3, Wing=1.08, Wing2=1.1, Wing3=1.1),
}
