# Mammalian, redesigned: the living volcano. Its mark is the basalt that grows out of its shoulders in six-sided columns.
#   Hatchling  a round cub on fat paws, nubs of horn, one warm stone on its back
#   Adult      a knuckle walker: shoulders far above its head, ram horns, a ridge of basalt with embers in the seams
#   Evolved    a mountain on two fists: a burning range of columns, a gate of four horns, gauntlets of stone
# Joints and motion are those of the base model, tools/kaiju-base/bodies/mammalian.py.
from anatomy import *

BASE, NAME = "mammalian", "Mammalian"
COLORS = palette(Deep="120C0A", Skin="3A241B", Limb="573626", Back="211512", Plate="5B5F6B", Light="8A7A68", Pale="A89A86", Energy="FF8A1E", Accent="C2491A",
                 Spark="FFE9C0", Bone="E3D5BC", Mouth="4A1620", Iris="FFB02E")
STONE = ("Plate", "Plate", "Back")
FUR = ("Limb", "Skin", "Back")


def rig(b, hips, chest, neck, head, jaw, arm, claw, hand, leg, shin, foot_):
    b.joint("Hips", "Base", hips)
    b.joint("Chest", "Hips", chest)
    b.joint("Neck", "Chest", neck)
    b.joint("Head", "Neck", head)
    b.joint("Jaw", "Head", jaw)
    for n, p, at in (("Arm", "Chest", arm), ("Claw", "Arm", claw), ("Hand", "Claw", hand), ("Leg", "Hips", leg), ("Shin", "Leg", shin), ("Foot", "Shin", foot_)):
        b.pair(n, p, at)
    b.legs2("H", ("Arm", "Claw", "Hand"), hand, .25)
    b.legs2("F", ("Leg", "Shin", "Foot"), foot_, 0)


def column(b, joint, base, up, r, h, lit=True, cut=.18):
    """Six-sided basalt, broken off at a slant, with the fire still in it."""
    base, up = V(base), V(up).normalized()
    q = up.cross(V((0, 0, 1)) if abs(up.z) < .8 else V((1, 0, 0))).normalized()
    f = q.cross(up)
    ring = lambda k, y, lean=0: [base + (q * math.cos(a) + f * math.sin(a)) * r * k + up * (y + lean * math.sin(a) * r) for a in [math.pi / 3 * i for i in range(6)]]
    seam = min(h * .62, h - .7 * r)
    rows = [ring(1.05, -.4 * r), ring(1, seam - .1 * r), ring(.88, seam), ring(.88, seam + .16 * r), ring(1, seam + .26 * r), ring(.98, h * .92, cut), ring(.74, h, cut)]
    b.rings(joint, rows, ["Plate", "Plate", "Energy" if lit else "Plate", "Plate", "Plate", "Plate"], ends=("Plate", "Energy" if lit else "Plate"))
    if lit:
        m = base + up * (h + .02 * r)
        b.solid(joint, ring(.5, h * .98, cut) + [m + up * r * .3], [[i, (i + 1) % 6, 6] for i in range(6)], "Energy")


def fist(b, joint, x, z, w, high, claws=.0):
    """Knuckles on the ground: a hand that is a hammer."""
    b.solid(joint, *block([(x - w * .36, high, z - w * .34), (x + w * .36, high, z - w * .34), (x + w * .42, high * .92, z + w * .22), (x - w * .42, high * .92, z + w * .22)],
                          [(x - w * .38, 0, z - w * .36), (x + w * .38, 0, z - w * .36), (x + w * .46, 0, z + w * .2), (x - w * .46, 0, z + w * .2)]), FUR)
    r = w * .135
    for i in range(4):
        px, k = x + (i - 1.5) * w * .245, 1 - .1 * abs(i - 1.6)
        b.skin(joint, FUR, [((px, high * .8, z + w * .1), r * 1.05), ((px, high * .74, z + w * .42 * k), r * 1.2), ((px, high * .36, z + w * .52 * k), r * 1.02), ((px, r * .95, z + w * .4 * k), r * .9)], n=6, ref=(1, 0, 0))
        b.guard(joint, (px, high * .86, z + w * .2), (px, high * .42, z + w * .5 * k), (0, .6, 1), r * 1.15, 58, r * .4, STONE, crown=r * .3)
        if claws:
            b.claw(joint, (px, high * .22, z + w * .5 * k), (0, -.35, 1), (0, -1, 0), claws, r * .62, ("Pale", "Bone"))
    b.skin(joint, FUR, [((x - w * .4, high * .6, z - w * .1), r * 1.2), ((x - w * .58, high * .36, z + w * .14), r * 1.1), ((x - w * .52, r, z + w * .36), r * .8)], n=6, ref=(1, 0, 0))


def skull(b, at, s, pitch, open_=6, tusk=1.0, wide=1.0, long=1.0):
    """More boar and bear than ape: a long broad muzzle, the eyes low under a boss of stone."""
    m = shift(at) @ rot(pitch, 0, 0)
    W = lambda x, y, z: m @ (V((x * wide, y, z * (long if z > 1 else 1))) * s)
    D = lambda x, y, z: m.to_3x3() @ V((x, y, z))
    b.loft("Head", W, [(-1.7, [(0, 1.25), (.9, 1.1), (1.6, .5), (1.7, -.3), (1.2, -1.0), (0, -1.1)]),
                       (-.4, [(0, 1.75), (1.15, 1.6), (2.0, .85), (2.2, -.15), (1.6, -1.05), (0, -.9)]),
                       (.9, [(0, 1.5), (.95, 1.35), (1.55, .75), (2.0, -.1), (1.6, -.85), (0, -.5)]),
                       (1.9, [(0, .95), (.62, .85), (1.0, .35), (1.4, -.25), (1.35, -.9), (0, -.4)]),
                       (3.3, [(0, .72), (.62, .62), (1.02, .15), (1.22, -.4), (1.18, -1.0), (0, -.5)]),
                       (4.15, [(0, .42), (.5, .34), (.8, 0), (.95, -.5), (.86, -1.05), (0, -.7)])],
           [["Back", FUR, "Skin", "Skin", "Mouth"], ["Back", FUR, "Skin", "Skin", "Mouth"], ["Back", "Skin", "Deep", "Limb", "Mouth"], ["Back", FUR, "Skin", "Limb", "Mouth"], ["Back", "Limb", "Limb", "Limb", "Mouth"]], ends=("Skin", "Back"))
    jm = m @ shift(V((0, -.85, -.1)) * s) @ rot(open_, 0, 0)
    J = lambda x, y, z: jm @ (V((x * wide, y + .85, z * (long if z > 1 else 1) + .1)) * s)
    jd = lambda x, y, z: jm.to_3x3() @ V((x, y, z))
    b.loft("Jaw", J, [(-.7, [(0, -.9), (1.5, -.9), (1.75, -1.35), (1.1, -2.0), (0, -2.1)]), (1.0, [(0, -1.0), (1.5, -.9), (1.72, -1.4), (1.1, -2.2), (0, -2.3)]),
                      (2.6, [(0, -1.05), (1.12, -.98), (1.3, -1.4), (.8, -2.0), (0, -2.1)]), (3.75, [(0, -1.1), (.75, -1.02), (.85, -1.35), (.5, -1.75), (0, -1.8)])], ["Mouth", "Limb", "Skin", "Back"], ends=("Skin", "Limb"))
    b.rings("Head", [[W(x * w, y, z) for x, y in ((-1, h), (1, h), (1, l), (-1, l))] for z, w, h, l in ((-1.0, 1.35, -.5, -1.6), (1.4, 1.1, -.4, -1.5))], "Mouth")
    # The boss: one slab of stone from horn to horn, broken in the middle, with its edge over the eyes.
    with b.sides():
        b.solid("Head", *slab([W(.06, 1.95, -.2), W(.95, 1.9, -.5), W(1.95, 1.3, -.2), W(2.05, .82, .85), W(1.2, .72, 1.75), W(.5, .8, 2.3), W(.06, 1.0, 2.2)], D(.12, .9, .3) * s * .3, "Plate", "Plate"))
        b.solid("Head", *slab([W(.08, .95, 2.4), W(.55, .8, 2.5), W(.6, .62, 3.5), W(.3, .45, 4.1), W(.08, .52, 4.1)], D(.1, .9, .35) * s * .16, "Plate", "Back"))
        b.solid("Head", *slab([W(1.75, .12, .7), W(1.35, -.02, 1.7), W(1.42, -.5, 1.9), W(1.95, -.9, .4), W(2.3, -.4, -.5), W(2.15, .2, -.2)], D(.95, .1, .2) * s * .24, "Plate", "Back"))
        b.slit("Head", W(1.36, .42, 1.36), D(.72, .16, .72), .36 * s, D(-.25, 1, .1))
        b.solid("Head", *slab([W(.1, .3, 4.2), W(.52, .26, 4.1), W(.72, -.1, 4.05), W(.4, -.4, 4.25), W(.1, -.42, 4.3)], D(0, .15, 1) * s * .16, "Deep", "Deep"))
        # Fangs inside, and a pair of boar tusks outside the lip: uneven, or it grins.
        for z, x, h in ((3.85, .62, .8), (3.1, 1.06, .45), (2.4, 1.18, .5), (1.8, 1.24, .4)):
            b.fang("Head", W(x, -.88, z), D(.08, -1, 0), h * s, .17 * s)
        for z, x, h in ((3.45, .72, .5), (1.9, 1.16, .42)):
            b.fang("Jaw", J(x, -1.05, z), jd(.08, 1, 0), h * s, .15 * s)
        b.horn("Jaw", [J(1.0, -1.5, 2.7), J(1.5, -1.3, 3.2), J(1.75, -.5, 3.6), J(1.6, .5 * tusk, 3.5 + .2 * tusk)], [.36 * s, .36 * s, .26 * s, 0], ["Light", "Bone", "Bone"], n=5)
        # Beard and cheeks: locks that point back and down.
        for x, y, z, l, w in ((1.6, -1.7, .6, 1.9, .55), (1.0, -2.0, 1.5, 1.7, .5), (.35, -2.0, 2.4, 1.3, .42)):
            b.tuft("Jaw", J(x, y, z), jd(.15, -.8, -.6), l * s, w * s, FUR, jd(0, .5, 1))
        for y, z, l in ((.35, -.9, 1.9), (-.4, -.8, 2.2), (-1.0, -.5, 1.9)):
            b.tuft("Head", W(1.8, y, z), D(.65, -.25, -.75), l * s, .62 * s, FUR, D(1, .2, .2))
    return W, D, J, jd


def ram(b, W, s, points, r, roles, rings=0):
    """A horn that curls. rings: ridges that show its age."""
    pts = [V(W(*p)) for p in points]
    n = len(pts) - 1
    b.skin("Head", ("Plate", "Back", "Back"), [(pts[0].lerp(pts[1], -.25), r * 1.2), (pts[0].lerp(pts[1], .2), r * 1.32), (pts[0].lerp(pts[1], .5), r * 1.1)], n=6)
    b.horn("Head", pts, [r * (1 - (i / n) ** 1.5) if i < n else 0 for i in range(n + 1)], roles, n=6, flat=1.15)
    for i in range(rings):
        u = .7 + i * .62
        k = min(n - 1, int(u))
        p, t = pts[k].lerp(pts[k + 1], u - k), (pts[k + 1] - pts[k]).normalized()
        q = r * (1 - (u / n) ** 1.5) * 1.12
        b.skin("Head", "Light", [(p - t * r * .17, q * .92, q * 1.05), (p, q * 1.04, q * 1.18), (p + t * r * .17, q * .9, q * 1.03)], n=6)


def mane(b, joint, rows):
    """Locks in rows from the shoulders towards the head. A row: centre, radius sideways, radius up, count, way back, length, width, from, to (degrees from the top)."""
    for c, rx, ry, count, way, long, w, lo, hi in rows:
        for i in range(count):
            a = math.radians(lerp(lo, hi, i / max(1, count - 1)))
            out = V((math.sin(a) * rx, math.cos(a) * ry, 0))
            k = 1 - .16 * (i % 2)
            b.tuft(joint, V(c) + out, V(way) + out.normalized() * .55, long * k, w, FUR, out)


def adult(T):
    b = Beast("Adult", COLORS, 3)
    rig(b, (0, 7.4, -4.6), (0, 8.8, -2.2), (0, 12.6, 3.6), (0, 12.2, 6.0), (0, 11.3, 6.2), (5.0, 13.2, 1.8), (6.7, 7.9, .8), (6.3, 2.4, 3.6), (2.3, 7.2, -5.0), (3.5, 4.6, -3.3), (3.4, 1.7, -5.8))
    cols = [FUR, FUR, FUR, "Skin", "Back"]
    b.trunk("Hips", [((0, 6.3, -7.6), back(.55, -.83), [(0, 1.5), (.9, 1.3), (1.6, .5), (1.6, -.6), (.8, -1.3), (0, -1.4)]),
                     ((0, 7.2, -5.6), back(.8, -.6), [(0, 2.6), (1.5, 2.3), (2.7, .8), (2.6, -.8), (1.4, -1.9), (0, -2.0)]),
                     ((0, 8.6, -2.6), back(.85, -.53), [(0, 2.8), (1.6, 2.4), (2.9, .9), (2.7, -.8), (1.5, -1.9), (0, -2.1)])], [cols] * 2)
    b.trunk("Chest", [((0, 8.3, -3.2), back(.85, -.53), [(0, 2.8), (1.6, 2.4), (2.8, .9), (2.7, -.8), (1.5, -1.9), (0, -2.1)]),
                      ((0, 10.2, -1.0), back(.86, -.5), [(0, 4.2), (2.3, 3.7), (4.0, 1.5), (3.8, -1.2), (2.2, -2.8), (0, -3.1)]),
                      ((0, 11.9, 1.3), back(.95, -.3), [(0, 4.7), (2.8, 4.1), (4.9, 1.7), (4.6, -1.4), (2.6, -3.4), (0, -3.8)]),
                      ((0, 12.3, 3.4), back(1, 0), [(0, 3.4), (2.2, 3.0), (3.8, 1.3), (3.6, -1.3), (2.1, -3.0), (0, -3.4)]),
                      ((0, 12.2, 4.8), back(1, .1), [(0, 2.0), (1.4, 1.7), (2.3, .7), (2.2, -.9), (1.3, -2.0), (0, -2.2)])], [cols] * 4)
    b.trunk("Neck", [((0, 12.6, 2.8), back(1, 0), [(0, 2.9), (1.8, 2.5), (2.9, 1.0), (2.8, -1.1), (1.6, -2.4), (0, -2.7)]),
                     ((0, 12.4, 5.6), back(1, .1), [(0, 1.9), (1.3, 1.7), (2.0, .7), (2.0, -.9), (1.1, -1.8), (0, -2.0)])], [cols])
    with b.sides():
        b.muscle("Chest", FUR, (.5, 10.4, 4.4), (5.0, 12.6, 2.6), 2.0, .75, .45, (.7, .6), ref=(0, 0, 1))
        b.muscle("Chest", FUR, (2.6, 9.0, -2.8), (4.8, 13.6, .6), 1.9, .8, .6, (.4, .7))
        b.muscle("Chest", FUR, (1.4, 15.6, 2.6), (5.2, 14.4, 1.6), 1.7, .9, .5, (.7, .7), ref=(0, 1, 0))
        # Hind legs: short, thick, always ready to rise.
        b.limb("LegR", (2.3, 7.4, -5.2), (3.5, 4.6, -3.3), (1.9, 1.3), FUR, belly=1.15)
        b.limb("ShinR", (3.5, 4.8, -3.3), (3.4, 1.7, -5.6), (1.3, .9), FUR, thews=(.5, .8))
        foot(b, 3.4, (3.4, 1.7, -5.9), -2.6, 2.7, 1.1, 1.1, joint="FootR", yaw=10)
        b.guard("LegR", (2.7, 8.4, -5.3), (3.9, 5.0, -3.6), (1, .3, .2), (2.1, 1.7), 60, .3, STONE, crown=.15, lift=(0, .4))
        b.guard("ShinR", (3.5, 5.2, -2.9), (3.4, 2.4, -4.6), (.1, .2, 1), 1.25, 58, .26, STONE, crown=.2, lift=(.3, 0))
        for y, z, l in ((3.9, -4.6, 1.7), (3.2, -5.2, 1.4)):
            b.tuft("ShinR", (3.7, y, z), (.25, -.55, -1), l, .55, FUR, (0, .5, -1))
        # Arms: this is where its strength is. The forearm is thicker than the thigh.
        b.limb("ArmR", (4.7, 13.4, 1.8), (6.7, 7.9, .8), (2.3, 1.6), FUR, belly=1.12, at=.28, thews=(.8, .7))
        b.limb("ClawR", (6.7, 8.2, .6), (6.3, 2.6, 3.3), (1.75, 1.5), FUR, belly=1.36, at=.42, thews=(.72, .76))
        b.muscle("ClawR", FUR, (7.4, 8.4, .6), (6.9, 3.2, 3.1), 1.35, .9, .35, (.5, .5), ref=(1, 0, 0))
        fist(b, "HandR", 6.3, 3.6, 3.9, 2.7)
        for i, (d, l) in enumerate(((0, .5), (1.5, .35))):
            b.guard("ArmR", (4.0 - d * .5, 15.6 + d * .3, 1.7), (6.6 - d * .6, 11.0 + d, 1.4), (1, .6, 0), 2.5, 74, .42, STONE, crown=.3, lift=(.25 + i * .4, .8 + i * .3), form=SHIELD)
        b.guard("ClawR", (7.0, 8.6, .4), (6.7, 3.4, 2.9), (1, .1, .55), (2.1, 1.9), 66, .4, STONE, crown=.35, lift=(.6, 0))
        b.channel("ClawR", [(8.3, 7.4, 1.7), (8.6, 6.0, 2.6), (8.1, 4.6, 3.6)], .24, on=("ClawR",))
        for y, z, l in ((7.6, -.6, 1.9), (6.3, .2, 2.2), (5.0, .9, 2.0), (3.9, 1.5, 1.6)):
            b.tuft("ClawR", (7.0, y, z), (.35, -.75, -1), l, .72, FUR, (.3, .5, -1))
        # Fringe of the flank.
        for x, y, z, l in ((3.4, 9.2, -1.8, 2.2), (3.7, 9.0, -.3, 2.6), (3.6, 9.0, 1.2, 2.6), (2.9, 9.1, 2.8, 2.2)):
            b.tuft("Chest", (x, y, z), (.12, -1, -.35), l, .85, FUR, (1, 0, .2))
    mane(b, "Neck", [((0, 12.5, 4.0), 3.5, 3.3, 11, (0, 0, -.8), 3.6, 1.15, -140, 140), ((0, 12.3, 5.4), 2.4, 2.3, 9, (0, 0, -.7), 3.0, .95, -140, 140)])
    b.tuft("Hips", (0, 7.4, -7.9), (0, -.7, -.8), 2.6, .8, FUR, (0, 1, -.6))
    # The ridge: slabs of basalt over the spine, the fire in the seams between them.
    spine = [((0, 13.0, 3.4), 3.0), ((0, 12.6, 1.4), 4.0), ((0, 10.8, -1.0), 3.8), ((0, 8.8, -3.4), 3.0), ((0, 7.4, -5.8), 2.4)]
    b.shingles("Chest", spine[:4], 4, lambda w: (0, 1, -.15 - .5 * w), 50, .5, .5, 1.25, STONE, crown=.25)
    b.shingles("Hips", spine[3:], 2, (0, .8, -.6), 50, .4, .4, 1.2, STONE, crown=.2)
    for joint, x, y, z, up, r, h in (("Chest", 1.3, 16.0, 1.9, (.18, 1, -.1), 1.0, 1.9), ("Chest", 1.6, 15.2, -.3, (.24, 1, -.35), 1.15, 2.7), ("Chest", 1.3, 12.8, -2.2, (.2, .9, -.6), .95, 2.0), ("Hips", 1.0, 10.2, -4.3, (.2, .85, -.7), .75, 1.4)):
        with b.sides():
            at, _ = b.near((x, y, z), (joint,))
            column(b, joint, at, up, r, h)
            column(b, joint, at + V((r * 1.5, -.35 * r, .25 * r)), V(up) + V((.25, 0, 0)), r * .7, h * .5, lit=False)
            b.channel(joint, [at + V((.2, .4, 1.5 * r)), at + V((r * 1.1, 0, 1.5 * r)), at + V((r * 2.1, -r, 1.2 * r))], .2 * r + .05, on=(joint,))
    W, D, J, jd = skull(b, (0, 12.1, 6.2), 1.0, 16)
    with b.sides():
        ram(b, W, 1, [(1.2, 1.3, -.4), (2.9, 2.3, -1.0), (4.6, 1.9, -1.0), (5.5, .5, .1), (5.3, -.7, 1.8), (4.4, -.8, 3.6)], 1.3, ["Light", "Light", "Light", "Bone", "Bone"], rings=3)
    return b.fit(18.5).thrift("Skin Limb Plate", Head="Skin Limb Plate Light Bone Deep", Jaw="Skin Bone", Neck="Skin Limb", Hand="Skin Plate", Foot="Skin Pale")


def evolved(T):
    b = Beast("Evolved", COLORS, 5)
    rig(b, (0, 9.4, -6.8), (0, 11.4, -4.0), (0, 17.6, 5.0), (0, 16.6, 8.8), (0, 15.2, 9.2), (7.0, 18.6, 2.4), (9.3, 10.6, 1.2), (8.7, 3.4, 5.4), (3.1, 9.0, -7.4), (4.8, 5.9, -4.9), (4.7, 2.2, -8.4))
    cols = [FUR, FUR, FUR, "Skin", "Back"]
    b.trunk("Hips", [((0, 7.6, -10.6), back(.5, -.86), [(0, 1.7), (1.1, 1.5), (1.9, .6), (1.9, -.7), (1.0, -1.6), (0, -1.7)]),
                     ((0, 8.8, -8.0), back(.75, -.66), [(0, 3.0), (1.9, 2.6), (3.3, 1.0), (3.2, -1.0), (1.8, -2.3), (0, -2.5)]),
                     ((0, 10.8, -4.6), back(.8, -.6), [(0, 3.3), (1.9, 2.9), (3.4, 1.1), (3.2, -.9), (1.8, -2.2), (0, -2.5)])], [cols] * 2)
    b.trunk("Chest", [((0, 10.6, -5.2), back(.8, -.6), [(0, 3.3), (1.9, 2.9), (3.3, 1.1), (3.2, -.9), (1.8, -2.2), (0, -2.5)]),
                      ((0, 13.6, -2.2), back(.8, -.6), [(0, 5.4), (3.1, 4.8), (5.4, 2.0), (5.2, -1.4), (3.0, -3.6), (0, -4.0)]),
                      ((0, 16.6, 1.2), back(.92, -.4), [(0, 6.2), (3.9, 5.5), (6.9, 2.4), (6.4, -1.8), (3.6, -4.6), (0, -5.1)]),
                      ((0, 17.4, 4.6), back(1, 0), [(0, 4.6), (3.1, 4.0), (5.4, 1.8), (5.1, -1.8), (3.0, -4.2), (0, -4.8)]),
                      ((0, 17.0, 6.9), back(1, .1), [(0, 2.7), (2.0, 2.3), (3.2, 1.0), (3.1, -1.3), (1.8, -2.8), (0, -3.1)])], [cols] * 4)
    b.trunk("Neck", [((0, 17.6, 3.8), back(1, 0), [(0, 4.0), (2.5, 3.5), (4.0, 1.4), (3.9, -1.5), (2.3, -3.3), (0, -3.7)]),
                     ((0, 16.9, 8.4), back(1, .1), [(0, 2.7), (1.8, 2.3), (2.8, 1.0), (2.8, -1.3), (1.6, -2.5), (0, -2.8)])], [cols])
    with b.sides():
        b.muscle("Chest", FUR, (.9, 14.4, 6.4), (7.0, 17.6, 3.4), 2.8, .75, .45, (.7, .6), ref=(0, 0, 1))
        b.muscle("Chest", FUR, (3.2, 11.4, -4.6), (6.8, 19.0, .8), 2.6, .8, .6, (.4, .7))
        b.muscle("Chest", FUR, (2.0, 21.8, 3.0), (7.4, 20.4, 2.0), 2.5, .9, .5, (.7, .7), ref=(0, 1, 0))
        b.limb("LegR", (3.1, 9.4, -7.6), (4.8, 5.9, -4.9), (2.5, 1.8), FUR, belly=1.15)
        b.limb("ShinR", (4.8, 6.2, -4.9), (4.7, 2.2, -8.1), (1.8, 1.25), FUR, thews=(.5, .8))
        foot(b, 4.7, (4.7, 2.2, -8.5), -3.9, 3.7, 1.5, 1.7, joint="FootR", yaw=12)
        b.guard("LegR", (3.7, 10.8, -7.8), (5.4, 6.4, -5.2), (1, .3, .2), (2.8, 2.3), 62, .5, STONE, crown=.3, lift=(0, .7))
        b.guard("ShinR", (4.8, 6.8, -4.2), (4.7, 3.0, -6.8), (.1, .3, 1), 1.75, 60, .42, STONE, crown=.4, lift=(.6, 0))
        for y, z, l in ((5.2, -6.6, 2.4), (4.0, -7.6, 2.0)):
            b.tuft("ShinR", (5.1, y, z), (.25, -.55, -1), l, .75, FUR, (0, .5, -1))
        b.limb("ArmR", (6.6, 18.8, 2.4), (9.3, 10.6, 1.2), (3.1, 2.1), FUR, belly=1.1, at=.28, thews=(.8, .7))
        b.limb("ClawR", (9.3, 11.2, .9), (8.7, 3.4, 5.1), (2.2, 2.0), FUR, belly=1.3, at=.45, thews=(.7, .74))
        fist(b, "HandR", 8.7, 5.5, 5.5, 3.8)
        # Three plates of stone over the shoulder, the lowest one stands off like a roof.
        for i, (d, l) in enumerate(((0, 1.0), (1.9, .8), (3.7, .6))):
            b.guard("ArmR", (5.4 - d * .7, 21.4 + d * .25, 2.3), (9.6 - d * .75, 14.4 + d, 1.8), (1, .7, 0), 3.4, 76, .62, STONE, crown=.4, lift=(.3 + i * .55, l + i * .5))
        # The gauntlet: a sleeve of columns, each a different length, closed by a slab over the back of the hand.
        for ang, u0, h, r in ((-62, .06, 6.6, .95), (-22, -.06, 7.6, 1.15), (22, -.02, 7.0, 1.1), (62, .1, 5.8, .95)):
            a, c = V((9.3, 11.2, .9)), V((8.7, 3.4, 5.1))
            t = (c - a).normalized()
            o = V((1, .1, .3))
            o = (o - t * o.dot(t)).normalized()
            q = t.cross(o)
            d = o * math.cos(math.radians(ang)) + q * math.sin(math.radians(ang))
            column(b, "ClawR", a + t * (h * 1.0 + u0 * 6) + d * 2.35, -t + d * .13, r, h, lit=True, cut=.3)
        b.guard("HandR", (8.7, 4.6, 4.4), (8.7, 2.9, 7.4), (0, 1, .4), 2.6, 60, .5, STONE, crown=.4, lift=(.6, 0))
        for y, z, l in ((9.4, -1.0, 2.8), (7.6, .2, 3.2), (5.8, 1.4, 2.8)):
            b.tuft("ClawR", (9.0, y, z), (.1, -.75, -1), l, 1.0, FUR, (0, .5, -1))
        for x, y, z, l in ((4.6, 12.6, -2.6, 3.2), (5.2, 12.3, -.4, 3.8), (5.0, 12.2, 1.8, 4.0), (4.0, 12.6, 4.2, 3.6)):
            b.tuft("Chest", (x, y, z), (.12, -1, -.35), l, 1.15, FUR, (1, 0, .2))
    # The furnace: ribs of stone around a heart of fire.
    c, n = b.near((0, 12.6, 6.6), ("Chest",))
    n = V((0, -.45, 1)).normalized()
    b.core("Chest", c + n * .1, n, 1.9, 2.5, dome=.45)
    with b.sides():
        u = V((0, 1, .32)).normalized()
        for y0, y1, w in ((2.7, 1.5, 3.9), (1.1, -.1, 4.1), (-.5, -1.7, 3.7), (-2.1, -3.1, 2.8)):
            P = lambda x, y, o: c + V((x, 0, 0)) + u * y + n * (o - x * x * .055)
            k = 1.35 * math.sqrt(max(.02, 1 - ((y0 + y1) / 2 / 3.0) ** 2))
            b.solid("Chest", *slab([P(k * .55, (y0 + y1) / 2, .75), P(k + .7, y0, .55), P(w, y0 + .7, 0), P(w + .2, y1 + .9, -.1), P(k + .8, y1, .5)], n * .45 + V((.12, 0, 0)), "Plate", "Plate"))
    mane(b, "Neck", [((0, 17.4, 5.4), 5.0, 4.5, 13, (0, 0, -.8), 5.2, 1.6, -145, 145), ((0, 16.8, 7.4), 3.4, 3.2, 11, (0, 0, -.7), 4.2, 1.3, -145, 145)])
    b.tuft("Hips", (0, 9.0, -11.0), (0, -.7, -.8), 3.6, 1.1, FUR, (0, 1, -.6))
    spine = [((0, 18.4, 4.0), 4.2), ((0, 17.4, 1.2), 5.4), ((0, 14.4, -2.2), 5.0), ((0, 11.0, -5.4), 3.6), ((0, 9.0, -8.4), 2.8)]
    b.shingles("Chest", spine[:4], 5, lambda w: (0, 1, -.15 - .5 * w), 56, .7, .8, 1.25, STONE, crown=.35)
    b.shingles("Hips", spine[3:], 3, (0, .8, -.6), 54, .55, .6, 1.2, STONE, crown=.3)
    # The range: columns as high as houses, broken at every height, never the same left and right.
    for joint, x, y, z, up, r, h in (("Chest", 0, 23, 2.6, (0, 1, -.05), 1.3, 3.6), ("Chest", 2.2, 23, 1.6, (.16, 1, -.12), 1.5, 6.4), ("Chest", -2.2, 23, 1.2, (-.12, 1, -.12), 1.6, 8.6), ("Chest", 4.6, 22, 1.0, (.42, 1, -.1), 1.35, 5.4), ("Chest", -4.6, 22, .6, (-.4, 1, -.14), 1.3, 4.2),
                                     ("Chest", .3, 22, -.8, (.04, 1, -.35), 1.6, 7.2), ("Chest", 2.9, 20, -1.8, (.24, 1, -.5), 1.4, 5.4), ("Chest", -2.7, 20, -2.0, (-.2, 1, -.5), 1.35, 3.6), ("Chest", -.3, 18, -4.2, (0, .9, -.6), 1.25, 3.4),
                                     ("Hips", 1.3, 14, -6.4, (.15, .85, -.65), 1.0, 2.6), ("Hips", -1.2, 14, -7.0, (-.15, .85, -.65), .95, 2.0)):
        at, _ = b.near((x, y, z), (joint,))
        column(b, joint, at, up, r, h)
        for a in (0, 1, 2):
            w = a * 2.1 + x
            column(b, joint, at + V((math.cos(w) * r * 1.5, -.5 * r, math.sin(w) * r * 1.5)), V(up) + V((math.cos(w), 0, math.sin(w))) * .16, r * .62, h * (.32 + .14 * a), lit=False)
    with b.sides():
        for p in (((2.0, 20.8, 5.2), (3.4, 20.2, 5.0), (4.9, 19.2, 4.4)), ((5.7, 16.2, 0), (5.9, 14.8, .4), (5.4, 13.4, .8)), ((5.4, 16.6, -2.0), (5.4, 15.2, -1.8), (4.8, 13.6, -1.6))):
            b.channel("Chest", p, .42, on=("Chest",))
    W, D, J, jd = skull(b, (0, 16.4, 9.2), 1.5, 14, open_=13, tusk=1.8, wide=1.04)
    with b.sides():
        # The gate: a pair that curls like a ram's and a pair that rises like a bull's, out of one boss.
        ram(b, W, 1.5, [(1.3, 1.2, -.3), (3.0, 1.9, -.8), (4.6, 1.2, -.7), (5.2, -.4, .6), (4.8, -1.4, 2.4), (3.9, -1.2, 4.3)], 1.95, ["Light", "Light", "Light", "Bone", "Bone"], rings=3)
        b.horn("Head", [W(.8, 1.7, -.2), W(1.7, 3.0, -.3), W(3.0, 4.0, .1), W(3.7, 5.2, 1.3), W(3.6, 6.2, 2.9)], [1.4, 1.2, .95, .6, 0], ["Light", "Light", "Bone", "Bone"], n=6, flat=1.15)
        b.channel("Head", [W(.5, 1.75, .3), W(1.0, 1.5, .9), W(1.5, 1.05, 1.1)], .22, on=("Head",))
    b.warp(lambda p: (p.x, p.y + 3.2 * smooth((p.y - 7) / 11), p.z - 1.6 * smooth((p.y - 7) / 11)))
    return b.fit(31.5).thrift("Skin Limb Plate", Head="Skin Limb Plate Light Bone Deep", Jaw="Skin Bone", Neck="Skin Limb", Hand="Skin Plate", Foot="Skin Pale")


def hatchling(T):
    b = Beast("Hatchling", COLORS, 7)
    rig(b, (0, 2.5, -1.6), (0, 2.8, -.7), (0, 3.5, .9), (0, 3.9, 1.3), (0, 3.7, 1.7), (1.4, 2.9, .7), (1.85, 1.65, .55), (1.75, .7, 1.2), (.95, 2.3, -1.7), (1.4, 1.4, -1.15), (1.35, .6, -1.75))
    cols = [FUR, FUR, FUR, "Skin", "Light"]
    b.trunk("Hips", [((0, 2.1, -2.9), back(.75, -.66), [(0, .7), (.45, .6), (.8, .2), (.8, -.3), (.4, -.65), (0, -.7)]), ((0, 2.45, -1.9), back(.95, -.3), [(0, 1.35), (.85, 1.2), (1.45, .4), (1.4, -.45), (.75, -1.1), (0, -1.2)]),
                     ((0, 2.75, -.7), back(1, -.1), [(0, 1.4), (.9, 1.2), (1.5, .4), (1.45, -.45), (.8, -1.15), (0, -1.25)])], [cols] * 2)
    b.trunk("Chest", [((0, 2.75, -.9), back(1, -.1), [(0, 1.4), (.9, 1.2), (1.5, .4), (1.45, -.45), (.8, -1.15), (0, -1.25)]), ((0, 3.0, .4), back(1, 0), [(0, 1.45), (.95, 1.25), (1.6, .4), (1.5, -.5), (.85, -1.2), (0, -1.3)]),
                      ((0, 3.2, 1.4), back(1, .1), [(0, .9), (.6, .75), (1.0, .25), (.95, -.4), (.5, -.9), (0, -1.0)])], [cols] * 2)
    b.skin("Neck", FUR, [((0, 3.5, .6), 1.0, 1.0), ((0, 4.1, 1.3), 1.0, 1.0)], n=8)
    W = lambda x, y, z: V((x * 1.12, 4.75 + y * 1.12, 1.7 + z * 1.08))
    b.pupskull(W, FUR, "Pale", "Pale", snout=.86, wide=1.02)
    with b.sides():
        b.pupeye("Head", W(1.0, .34, 1.1), (.58, .2, .8), .56, 1.12, lid=("Back", "Back"))
        # Round ears, soft inside; behind them the nubs of the horns.
        a = W(1.42, .95, -.25)
        b.solid("Head", *slab([a + V(p) for p in ((-.35, -.1, 0), (-.25, .62, -.1), (.2, .85, -.15), (.62, .55, -.15), (.62, .05, -.1), (.2, -.3, 0))], V((.03, .03, .2)), "Limb", "Light"))
        b.skin("Head", ("Plate", "Plate", "Back"), [(W(.55, 1.05, -.2), .34), (W(.62, 1.42, -.25), .3)], n=6)
        b.horn("Head", [W(.62, 1.3, -.22), W(.82, 1.72, -.25), W(1.12, 1.9, -.1)], [.24, .19, 0], ["Light", "Bone"], n=5)
        b.fang("Jaw", W(.5, -.66, 1.66), (.1, 1, .1), .3, .09)
        for y, z, l in ((-.35, -.5, .8), (-.75, -.3, .7)):
            b.tuft("Head", W(1.6, y, z), (.75, -.4, -.5), l, .34, FUR, (.5, .6, .4))
        b.limb("ArmR", (1.4, 3.0, .7), (1.85, 1.65, .55), (.68, .56), FUR, thews=None)
        b.limb("ClawR", (1.85, 1.8, .5), (1.75, .75, 1.0), (.58, .52), FUR, belly=1.22, thews=None)
        b.limb("LegR", (.95, 2.4, -1.75), (1.4, 1.4, -1.15), (.75, .6), FUR, thews=None)
        b.limb("ShinR", (1.4, 1.5, -1.2), (1.35, .6, -1.7), (.58, .48), FUR, thews=None)
        foot(b, 1.75, (1.75, .6, .95), 2.35, 1.35, .5, .26, joint="HandR", yaw=6, heel=False)
        foot(b, 1.38, (1.35, .5, -1.85), -.65, 1.2, .45, .24, joint="FootR", yaw=14, heel=False)
        b.tuft("Chest", (.75, 2.1, 1.5), (.1, -1, .25), .8, .42, ("Pale", "Light", "Light"), (0, 0, 1))
        for y, z in ((1.5, .1), (1.1, .4)):
            b.tuft("ClawR", (2.1, y, z), (.6, -.5, -.7), .6, .28, FUR, (1, .3, 0))
    b.solid("Head", *slab([W(x, y, z) for x, y, z in ((-.3, -.02, 1.9), (0, .08, 1.95), (.3, -.02, 1.9), (.2, -.3, 2.0), (0, -.38, 2.0), (-.2, -.3, 2.0))], V((0, .03, .12)), "Deep", "Deep"))
    b.tuft("Chest", (0, 2.2, 1.7), (0, -1, .3), 1.0, .5, ("Pale", "Light", "Light"), (0, 0, 1))
    for x, l, t in ((-.2, .85, -.5), (.05, 1.05, 0), (.25, .8, .5)):
        b.tuft("Head", W(x, 1.25, .35), (t, 1, -.1), l, .27, FUR, (0, 0, 1))
    # One warm stone on its back, and two crumbs of it: the mountain has begun.
    for x, y, z, r, h in ((0, 5, -.45, .46, .55), (.5, 5, -.75, .28, .3), (-.42, 5, -1.05, .32, .36)):
        at, _ = b.near((x, y, z), ("Chest",))
        column(b, "Chest", V((x, at.y - .05, z)), (x * .4, 1, -.3), r, h)
    b.tuft("Hips", (0, 2.6, -2.9), (0, .55, -1), 1.0, .42, FUR, (0, 1, .5))
    return b.fit(7.2).thrift("Skin Limb", Head="Skin Limb Pale Bone Deep Back", Jaw="Pale Bone", Chest="Skin Limb Light Plate", Hand="Skin Pale", Foot="Skin Pale", Leg="Skin Limb", Neck="Limb")


STAGES = {"Hatchling": hatchling, "Adult": adult, "Evolved": evolved}
SCALE = {"Hatchling": SMALL, "Adult": (.86, 1.22), "Evolved": LAST}
PREFIX = {"Hatchling": "RMH", "Adult": "RMA", "Evolved": "RME"}


def clips(b, stage):
    def rear(p, t):         # keeps its eyes on the target while it rears up
        up = curve(t, (0, 0), (.5, 1), (.62, 1), (.76, 0))
        p.turn("Neck", 16 * up).turn("Head", 12 * up)
    return moves(BASE, b, b.joints["Hips"]["at"].y / 7.6, {"Attack": rear} if stage != "Hatchling" else None)
