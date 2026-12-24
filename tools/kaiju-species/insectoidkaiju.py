# Insectoid, redesigned: the hive that walks. Its mark is a pair of antler jaws that close from the sides.
#   Hatchling  a grub with six stub legs, a lamp for a tail and two wing cases that do not open yet
#   Adult      a battering ram on six jointed legs: hoops of shell, a belly full of acid, two scythes
#   Evolved    a queen: she rears up, throws her wing cases open like a cloak and burns underneath
# Joints and motion are those of the base model, tools/kaiju-base/bodies/insectoid.py. Mantyx is another animal.
from anatomy import *

BASE, NAME = "insectoid", "Insectoid"
COLORS = palette(Deep="09060F", Skin="2B1D3D", Limb="402C54", Back="160F20", Plate="6A5280", Light="9A86A0", Pale="CBBAD0", Energy="B4FF2E", Accent="41631A",
                 Spark="F6FFD2", Bone="E2D6E0", Mouth="2C0E20", Iris="E4FF5C")
SHELL = ("Plate", "Limb", "Skin")
MEAT = ("Limb", "Skin", "Back")
HORN = ("Pale", "Plate", "Skin")


def rig(b, hips, chest, neck, head, jaw, tail, tail2, arm, claw, legs):
    b.joint("Hips", "Base", hips)
    b.joint("Chest", "Hips", chest)
    b.joint("Neck", "Chest", neck)
    b.joint("Head", "Neck", head)
    b.pair("Jaw", "Head", jaw)
    b.joint("Tail", "Hips", tail)
    b.joint("Tail2", "Tail", tail2)
    b.pair("Arm", "Chest", arm)
    b.pair("Claw", "Arm", claw)
    b.table = legs
    for i, (n, hip, knee, tip) in enumerate(legs):
        b.pair("Leg" + n, "Hips", hip)
        b.pair("Shin" + n, "Leg" + n, knee)
        b.legs2(n, ("Leg" + n, "Shin" + n), tip, .5 * (i % 2), foot=False)


def cluster(b, joint, c, n, r, up=(0, 1, 0), rings=6):
    """An eye made of eyes: small facets in a dark dome. It has no pupil, so it looks at everything."""
    c, n = V(c), V(n).normalized()
    q = V(up).cross(n).normalized()
    u = n.cross(q)
    b.lens(joint, "Deep", c, n, (r * 1.5, r * 1.15, r * .8), up)
    b.lens(joint, "Energy", c, n, (r * .46, r * .4, r * .5), up, push=r * .5)
    for i in range(rings):
        a = 2 * math.pi * i / rings
        b.lens(joint, "Iris" if i % 2 else "Energy", c + q * math.cos(a) * r * .78 + u * math.sin(a) * r * .6, (n + q * math.cos(a) * .5 + u * math.sin(a) * .4), (r * .28, r * .25, r * .34), up, push=r * .22)


def skull(b, at, s, pitch, crest):
    """A wedge that is all shield and jaw. The eyes sit low at the sides, where the shield does not cover them."""
    m = shift(at) @ rot(pitch, 0, 0)
    W = lambda x, y, z: m @ (V((x, y, z)) * s)
    D = lambda x, y, z: m.to_3x3() @ V((x, y, z))
    b.loft("Head", W, [(-1.6, [(0, 1.0), (.9, .8), (1.3, 0), (.9, -.9), (0, -1.1)]), (0, [(0, 1.35), (1.3, 1.1), (1.9, .1), (1.4, -.95), (0, -1.2)]), (1.5, [(0, 1.0), (1.2, .8), (1.75, 0), (1.4, -.8), (0, -1.0)]), (2.7, [(0, .45), (.8, .35), (1.15, -.1), (.95, -.6), (0, -.7)]), (3.2, [(0, .1), (.45, .05), (.6, -.15), (.5, -.4), (0, -.45)])],
           [["Limb", MEAT, "Skin", "Back"]] * 3 + [["Limb", "Skin", "Deep", "Mouth"]], ends=("Skin", "Mouth"))
    with b.sides():
        b.solid("Head", *slab([W(.05, 1.6, -1.8), W(1.2, 1.5, -1.9), W(2.2, .85, -.8), W(1.95, .55, .9), W(1.2, .62, 2.3), W(.05, .75, 2.9)], D(.12, .95, .15) * s * .3, "Plate", SHELL))
        b.solid("Head", *slab([W(1.5, -.35, 2.5), W(2.05, -.2, 1.0), W(2.15, -.4, -.4), W(1.6, -1.05, -.6), W(1.4, -1.05, 1.4)], D(1, -.2, .2) * s * .26, "Plate", SHELL))
        cluster(b, "Head", W(1.78, .22, 1.0), D(.9, .12, .45), .62 * s, D(0, 1, 0))
        for x, y, z, r in ((.55, .5, 2.78, .15), (.95, .5, 2.35, .13), (.28, .62, 2.95, .1)):
            b.lens("Head", "Energy", W(x, y - .12, z), D(.2, .2, 1), (r * s, r * s, r * s))
        # Inner mouth parts, short and busy, behind the big jaws.
        for x, l, t in ((.3, 1.0, .1), (.72, 1.3, .35)):
            b.horn("Head", [W(x, -.55, 2.5), W(x + t, -.95, 2.5 + l * .55), W(x * .5, -1.3, 2.4 + l)], [.26 * s, .2 * s, 0], ["Skin", "Pale"], n=5)
        # Antennae, jointed, laid back along the shield.
        pts = [W(.9, 1.0, 1.7), W(1.5, 2.1, 1.9), W(2.4, 2.9, .4), W(3.2, 3.0, -2.2), W(3.5, 2.5, -4.6)]
        for i in range(4):
            b.skin("Head", MEAT, [(pts[i], (.2 - .035 * i) * s), (pts[i].lerp(pts[i + 1], .85), (.13 - .025 * i) * s), (pts[i + 1], (.19 - .035 * i) * s if i < 3 else .01)], n=5)
    for i, (z, h) in enumerate(crest):
        b.horn("Head", [W(0, 1.2, z), W(0, 1.5 + h * .5, z + .1 * h), W(0, 1.4 + h, z + .55 * h)], [.42 * s, .3 * s, 0], ["Plate", "Pale"], n=5)
    return W


def antler(b, W, s, long, tines):
    """Half of the trap: a bow of horn with teeth on the inside. Written for the right side, inside sides()."""
    P = lambda x, y, z: W(1.15 + x * long, -.45 + y * long, 2.0 + z * long)
    path = [P(-.1, -.02, -.1), P(.32, .12, .2), P(.52, .2, .58), P(.44, .12, .96), P(.16, -.08, 1.24), P(-.14, -.3, 1.38)]
    r = .62 * s
    b.skin("JawR", MEAT, [(P(-.18, 0, -.18), r * 1.0), (P(.05, .04, .02), r * 1.35), (P(.2, .09, .12), r * 1.0)], n=8)
    b.horn("JawR", path, [r * 1.05, r * 1.15, r * 1.05, r * .85, r * .55, 0], ["Skin", "Limb", "Plate", "Pale", "Pale"], n=6, flat=1.35)
    for i, (w, l) in enumerate(tines):
        k = min(len(path) - 2, int(w))
        p = path[k].lerp(path[k + 1], w - k)
        way = (W(0, -.45, 2.0 + (.62 + .12 * i) * long) - p).normalized()
        b.horn("JawR", [p, p + way * l * s * .55, p + way * l * s + (path[-1] - path[-2]).normalized() * l * s * .25], [r * .62, r * .42, 0], ["Plate", "Pale"], n=5)
    b.guard("JawR", path[0], path[2], W(1, .5, 0) - W(0, 0, 0), r * 1.25, 70, .18 * s, SHELL, crown=.14 * s, lift=(.1 * s, .25 * s))
    b.channel("JawR", [path[1].lerp(path[2], u) + (W(.2, 1, 0) - W(0, 0, 0)).normalized() * r * 1.2 for u in (0, .6)] + [path[3] + (W(.2, 1, 0) - W(0, 0, 0)).normalized() * r * .8], r * .2, on=("JawR",))


def scythe(b, r, long, drop, teeth=5):
    """The arm that kills: a mailed upper arm, a wrist you can see and a blade as long as a tram. Right side."""
    a, q = b.joints["ArmR"]["at"], b.joints["ClawR"]["at"]
    b.limb("ArmR", a, q, (r * 1.25, r * .95), MEAT, belly=1.2, front=(0, 1, 0), thews=(.66, .6), over=.06)
    b.shingles("ArmR", [(a - (q - a) * .1, r * 1.45), (q, r * 1.1)], 3, (.7, .7, -.2), 82, r * .22, r * .36, roles=SHELL)
    b.skin("ClawR", "Back", [(q - V((0, .2, -.6)) * r, r * .8), (q, r * 1.12), (q + V((0, -.5, .8)) * r, r * .8)], n=8, ref=(1, 0, 0))
    d = V((-.14, -math.sin(drop), math.cos(drop))).normalized()
    u = V((0, math.cos(drop), math.sin(drop)))
    n = V((1, 0, 0))
    e = q + d * long * .3
    b.limb("ClawR", q, e, (r * 1.0, r * .9), MEAT, belly=1.25, front=u, thews=(.6, .6), over=.04)
    b.guard("ClawR", q - d * r * .3, e + d * r * .8, u + n * .7, (r * 1.2, r * 1.1), 80, r * .22, SHELL, crown=r * .2, lift=(r * .1, r * .4))
    P = lambda x, y: q + d * x * long + u * y * long
    blade = [P(.2, .1), P(.42, .15), P(.7, .1), P(.92, -.04), P(1.08, -.26), P(.86, -.17), P(.64, -.11), P(.4, -.09), P(.2, -.09)]
    b.solid("ClawR", *slab(blade, n * r * .3, "Pale", HORN))
    b.solid("ClawR", *slab([P(.18, .12), P(.42, .165), P(.68, .11), P(.66, .02), P(.4, .03), P(.2, -.02)], n * r * .52, "Plate", SHELL))
    for i in range(teeth):
        w = .34 + .11 * i
        b.fang("ClawR", P(w, -.075 - .025 * max(0, i - 2) ** 1.5), (-u + d * .5), r * (1.05 - .1 * i), r * .24, "Bone")
    b.horn("ClawR", [q - d * r * .2 + u * r * .6, q - d * r * 1.1 + u * r * 1.4, q - d * r * 2.4 + u * r * 1.7], [r * .5, r * .36, 0], ["Plate", "Pale"], n=5)
    b.channel("ClawR", [P(.24, .05) + n * r * 1.4, P(.46, .07) + n * r * 1.2, P(.7, .04) + n * r * 1.0], r * .15, on=("ClawR",))


def sac(b, joint, at, r, stretch=1.0):
    """A window in the shell with the acid behind it."""
    p, n = b.near(at, (joint,))
    b.lens(joint, "Back", p, n, (r * 1.45 * stretch, r * 1.3, r * .5))
    b.lens(joint, "Accent", p, n, (r * 1.15 * stretch, r * 1.0, r * .55), push=r * .14)
    b.lens(joint, "Energy", p, n, (r * .8 * stretch, r * .66, r * .5), push=r * .36)


def adult(T):
    b = Beast("Adult", COLORS, 5)
    legs = (("1", (2.5, 7.6, 2.0), (6.4, 11.2, 4.6), (8.3, 0, 7.4)), ("2", (3.0, 7.4, -.8), (7.2, 11.8, -1.0), (9.3, 0, -1.2)), ("3", (2.6, 7.5, -3.2), (6.4, 11.4, -6.0), (8.3, 0, -9.4)))
    rig(b, (0, 7.8, -.6), (0, 8.8, 2.4), (0, 11.6, 5.8), (0, 11.7, 7.4), (1.35, 11.0, 9.6), (0, 8.6, -3.4), (0, 10.0, -8.0), (2.7, 11.6, 4.6), (5.6, 15.4, 6.6), legs)
    up = lambda t: V((0, math.cos(t), -math.sin(t)))
    flesh = [MEAT, MEAT, "Skin", "Back"]
    b.trunk("Hips", [((0, 8.0, -4.4), up(0), [(0, 1.9), (1.8, 1.4), (2.3, 0), (1.5, -1.4), (0, -1.7)]), ((0, 7.9, -1.8), up(0), [(0, 2.7), (2.4, 2.0), (3.2, 0), (2.1, -1.8), (0, -2.2)]), ((0, 7.9, .8), up(0), [(0, 2.8), (2.4, 2.1), (3.2, 0), (2.1, -1.8), (0, -2.2)]), ((0, 8.4, 2.8), up(.2), [(0, 2.2), (1.9, 1.7), (2.5, 0), (1.6, -1.5), (0, -1.9)])], flesh)
    thorax = [((0, 8.6, 1.0), up(.5), [(0, 3.0), (2.2, 2.4), (3.0, .4), (2.0, -1.4), (0, -1.8)]), ((0, 10.2, 2.8), up(.55), [(0, 3.7), (2.8, 3.0), (3.8, .5), (2.5, -1.6), (0, -2.2)]), ((0, 11.4, 4.8), up(.4), [(0, 3.4), (2.6, 2.7), (3.5, .4), (2.3, -1.6), (0, -2.0)]), ((0, 11.8, 6.2), up(.2), [(0, 1.9), (1.5, 1.5), (2.0, .1), (1.4, -1.2), (0, -1.5)])]
    b.trunk("Chest", thorax, flesh)
    b.carapace("Chest", thorax[::-1], [.35, 1.35, 2.1, 3], lift=.75, thick=.42, crown=.25, peak=.5)
    # Belly plates of the thorax, like ribs that grew outside.
    for i, (y, z, w) in enumerate(((10.2, 5.6, 1.9), (8.9, 4.7, 1.8), (7.7, 3.6, 1.6))):
        b.guard("Chest" if i < 2 else "Hips", (0, y + .8, z + .35), (0, y - .8, z - .55), (0, -.4, 1), w, 78, .24, SHELL, crown=.16, lift=(0, .35), on=("Chest", "Hips"))
    b.skin("Neck", "Back", [((0, 11.4, 5.2), 1.5), ((0, 11.6, 6.6), 1.2), ((0, 11.7, 8.0), 1.2)], n=8, ref=(0, 1, 0))
    W = skull(b, (0, 11.8, 8.2), 1.08, 8, ((-.6, 1.5), (.9, .9)))
    a1 = [((0, 8.6, -3.0), up(-.1), [(0, 1.5), (1.4, 1.1), (1.8, 0), (1.2, -1.1), (0, -1.4)]), ((0, 9.4, -5.0), up(-.2), [(0, 3.0), (2.6, 2.3), (3.4, 0), (2.4, -2.0), (0, -2.5)]), ((0, 10.2, -7.4), up(-.1), [(0, 3.7), (3.2, 2.9), (4.2, 0), (3.0, -2.5), (0, -3.1)]), ((0, 10.4, -9.0), up(.05), [(0, 3.6), (3.1, 2.8), (4.1, 0), (2.9, -2.4), (0, -3.0)])]
    a2 = [((0, 10.3, -8.0), up(0), [(0, 3.4), (3.0, 2.7), (3.9, 0), (2.8, -2.4), (0, -3.0)]), ((0, 10.2, -10.6), up(.2), [(0, 3.3), (2.8, 2.6), (3.7, 0), (2.6, -2.2), (0, -2.8)]), ((0, 9.5, -13.4), up(.45), [(0, 2.4), (2.0, 1.8), (2.6, 0), (1.8, -1.6), (0, -2.0)]), ((0, 8.4, -15.4), up(.7), [(0, 1.1), (.9, .8), (1.2, 0), (.8, -.7), (0, -.9)])]
    b.trunk("Tail", a1, flesh)
    b.trunk("Tail2", a2, flesh)
    b.carapace("Tail", a1, [.4, 1.3, 2.1, 3], cols=3, lift=.8, thick=.42, crown=.25, peak=.4)
    b.carapace("Tail2", a2, [.55, 1.3, 2.05, 3], cols=3, lift=.8, thick=.4, crown=.22, peak=.4)
    b.horn("Tail2", [(0, 8.4, -15.0), (0, 7.4, -16.8), (0, 5.8, -17.9)], [.85, .55, 0], ["Plate", "Pale"], n=6)
    with b.sides():
        for z, y, r, j in ((-5.4, 9.0, .7, "Tail"), (-7.6, 9.4, .85, "Tail"), (-10.2, 9.4, .8, "Tail2"), (-12.6, 8.9, .6, "Tail2")):
            sac(b, j, (4.6, y - .4, z), r)
        for y, z, l in ((12.6, 2.0, 1.9), (13.4, 4.2, 1.5)):
            p, _ = b.near((3.2, y, z), ("Chest",))
            b.horn("Chest", [p - V((.3, .3, 0)), p + V((.5, .6, -.3)) * l * .6, p + V((.5, .9, -.9)) * l], [.62, .42, 0], ["Plate", "Pale"], n=5)
        antler(b, W, 1.08, 3.4, ((1.2, 1.1), (2.1, 1.5), (2.9, 1.0), (3.6, .7)))
        scythe(b, .92, 8.4, 1.0)
        for n, h, q, f in b.table:
            wr = b.spear("Leg" + n + "R", "Shin" + n + "R", h, q, f, (1.55, 1.15, .84), MEAT, SHELL, out=.8, thick=.24, toe=("Plate", "Pale"))
            b.channel("Shin" + n + "R", [V(q).lerp(wr, u) + V((1.2, .1, .4)) for u in (.2, .5, .85)], .13, on=("Shin" + n + "R",))
    return b.fit(18.6).thrift("Skin Limb Plate", Head="Skin Plate Pale Deep", Jaw="Skin Plate Pale", Chest="Skin Limb Plate Pale", Hips="Skin Plate", Neck="Back", Tail="Skin Limb Plate Accent", Tail2="Skin Limb Plate Accent", Leg="Skin Plate", Shin="Skin Plate", Arm="Skin Plate", Claw="Skin Plate Pale")


def wingcase(b, root, mid, tip, w, r):
    """Half of the cloak: a shell of plates on the outside, a burning wing below it. Right side, on the chest."""
    root, mid, tip = V(root), V(mid), V(tip)
    out = (mid - root).cross(V((0, 0, 1))).normalized()
    way = (tip - root).normalized()
    out = V((.55, .35, .75))
    out = (out - way * out.dot(way)).normalized()
    side = way.cross(out).normalized()
    b.skin("Chest", MEAT, [(root - way * r * .6, r * 1.1, r * .9), (root.lerp(mid, .3), w * .52, r * .62), (mid, w * .62, r * .55), (mid.lerp(tip, .55), w * .44, r * .4), (tip, .01)], n=8, ref=out, turn=90)
    b.shingles("Chest", [(root.lerp(mid, .05), w * .62), (mid, w * .62), (mid.lerp(tip, .8), w * .4)], 5, out, 66, .3, .8, roles=SHELL)
    b.shingles("Chest", [(root.lerp(mid, .15), w * .6), (mid, w * .6), (mid.lerp(tip, .75), w * .36)], 4, -out, 60, .22, .4, roles=("Limb", "Skin", "Back"), rim="Back")
    for s in (1, -1):
        p = [root.lerp(mid, .3) + side * s * w * .3 - out * r, mid + side * s * w * .32 - out * r, mid.lerp(tip, .7) + side * s * w * .14 - out * r]
        b.channel("Chest", p, .2, on=("Chest",))
    b.horn("Chest", [mid.lerp(tip, .75), tip + way * r * .4, tip + way * r * 1.8 + out * r * .6], [r * .55, r * .4, 0], ["Plate", "Pale"], n=5)


def evolved(T):
    b = Beast("Evolved", COLORS, 9)
    legs = (("1", (3.6, 11.0, 2.0), (8.4, 16.8, 5.2), (11.2, 0, 9.6)), ("2", (4.2, 10.8, -2.0), (9.0, 17.4, -2.6), (11.7, 0, -3.0)), ("3", (3.6, 10.9, -5.4), (8.4, 16.8, -9.6), (11.0, 0, -14.6)))
    rig(b, (0, 11.4, -1.6), (0, 13.0, 1.8), (0, 21.6, 6.0), (0, 22.0, 8.2), (1.95, 21.0, 11.4), (0, 12.4, -6.0), (0, 13.6, -13.0), (4.2, 20.4, 4.2), (7.8, 25.4, 7.4), legs)
    up = lambda t: V((0, math.cos(t), -math.sin(t)))
    flesh = [MEAT, MEAT, "Skin", "Back"]
    b.trunk("Hips", [((0, 12.0, -7.4), up(0), [(0, 2.8), (2.6, 2.1), (3.4, 0), (2.2, -2.0), (0, -2.5)]), ((0, 11.6, -3.6), up(0), [(0, 4.0), (3.5, 3.0), (4.6, 0), (3.0, -2.6), (0, -3.2)]), ((0, 11.6, .4), up(.1), [(0, 4.4), (3.6, 3.3), (4.7, 0), (3.1, -2.7), (0, -3.3)]), ((0, 12.6, 3.2), up(.4), [(0, 3.6), (3.0, 2.8), (3.9, 0), (2.6, -2.4), (0, -3.0)])], flesh)
    b.carapace("Hips", [((0, 11.6, -3.6), up(0), [(0, 4.0), (3.5, 3.0), (4.6, 0), (3.0, -2.6), (0, -3.2)]), ((0, 12.0, -7.4), up(0), [(0, 3.0), (2.8, 2.3), (3.6, 0), (2.2, -2.0), (0, -2.5)])], 1, cols=3, lift=1.0, thick=.5, crown=.3)
    # The thorax stands up, wide at the shoulders.
    thorax = [((0, 12.4, .6), up(.9), [(0, 3.8), (3.0, 3.0), (3.9, .4), (2.6, -2.0), (0, -2.6)]), ((0, 15.6, 2.0), up(1.15), [(0, 4.6), (3.6, 3.6), (4.6, .4), (3.0, -2.2), (0, -3.0)]), ((0, 19.0, 3.2), up(1.0), [(0, 5.4), (4.2, 4.2), (5.6, .5), (3.6, -2.2), (0, -3.0)]), ((0, 21.6, 5.0), up(.6), [(0, 4.2), (3.3, 3.3), (4.2, .3), (2.8, -1.9), (0, -2.4)]), ((0, 22.2, 7.0), up(.3), [(0, 2.4), (1.9, 1.9), (2.4, .1), (1.7, -1.4), (0, -1.8)])]
    b.trunk("Chest", thorax, flesh)
    b.carapace("Chest", thorax[::-1], [.35, 1.2, 1.9], lift=1.2, thick=.6, crown=.35, peak=1.0)
    for i, (y, z, w) in enumerate(((19.6, 6.4, 3.0), (17.6, 5.4, 2.9), (15.6, 4.9, 2.7), (13.4, 4.4, 2.5))):
        b.guard("Chest", (0, y + 1.2, z + .5), (0, y - 1.3, z - .5), (0, -.15, 1), w, 76, .34, SHELL, crown=.25, lift=(0, .75), on=("Chest", "Hips"))
        with b.sides():
            p, n = b.near((w * .86, y - .4, z + .6), ("Chest",))
            b.lens("Chest", "Energy", p, n, (.5, .3, .3), (.5, 1, 0))
    b.skin("Neck", "Back", [((0, 21.4, 5.2), 2.2), ((0, 21.8, 7.2), 1.8), ((0, 22.0, 9.0), 1.75)], n=8, ref=(0, 1, 0))
    W = skull(b, (0, 22.1, 9.4), 1.55, 14, ((-1.0, 2.6), (.4, 2.0), (1.6, 1.2)))
    a1 = [((0, 12.2, -5.4), up(-.1), [(0, 2.4), (2.2, 1.8), (2.8, 0), (1.9, -1.7), (0, -2.2)]), ((0, 13.4, -8.6), up(-.2), [(0, 5.0), (4.2, 3.9), (5.4, 0), (3.8, -3.2), (0, -4.0)]), ((0, 14.2, -12.6), up(-.05), [(0, 6.2), (5.2, 4.8), (6.7, 0), (4.8, -4.0), (0, -5.0)]), ((0, 14.2, -15.0), up(.1), [(0, 6.0), (5.0, 4.6), (6.5, 0), (4.6, -3.8), (0, -4.8)])]
    a2 = [((0, 14.2, -13.2), up(0), [(0, 5.8), (4.9, 4.5), (6.3, 0), (4.5, -3.8), (0, -4.8)]), ((0, 13.8, -17.6), up(.25), [(0, 5.6), (4.6, 4.3), (6.0, 0), (4.2, -3.6), (0, -4.5)]), ((0, 12.2, -22.0), up(.5), [(0, 4.0), (3.3, 3.0), (4.3, 0), (3.0, -2.6), (0, -3.2)]), ((0, 10.0, -25.4), up(.8), [(0, 1.7), (1.4, 1.2), (1.8, 0), (1.2, -1.1), (0, -1.4)])]
    b.trunk("Tail", a1, flesh)
    b.trunk("Tail2", a2, flesh)
    b.carapace("Tail", a1, [.4, 1.1, 1.75, 2.4, 3], cols=3, lift=1.35, thick=.6, crown=.4, peak=1.1)
    b.carapace("Tail2", a2, [.5, 1.1, 1.7, 2.3, 3], cols=3, lift=1.3, thick=.55, crown=.35, peak=1.0)
    for s in (-.7, 0, .7):
        b.horn("Tail2", [(s, 10.0, -24.8), (s * 1.6, 8.4, -27.6), (s * 1.2, 5.6, -29.4 + abs(s))], [1.0 if not s else .7, .7 if not s else .45, 0], ["Plate", "Pale"], n=6)
    with b.sides():
        for z, y, r, j in ((-9.0, 12.0, 1.1, "Tail"), (-12.4, 12.4, 1.4, "Tail"), (-16.6, 12.6, 1.4, "Tail2"), (-20.0, 11.6, 1.15, "Tail2"), (-22.8, 10.2, .8, "Tail2")):
            sac(b, j, (7.0, y - .6, z), r)
        for z, y, x, r, j in ((-10.8, 9.6, 3.6, .7, "Tail"), (-15.4, 9.4, 3.8, .75, "Tail2"), (-18.8, 9.2, 3.2, .65, "Tail2")):
            sac(b, j, (x, y - 1, z), r)
        # The cloak: wing cases thrown open, wings of light that never fold again.
        wingcase(b, (2.4, 21.4, -.2), (6.2, 27.4, -4.4), (8.6, 33.4, -10.4), 5.4, 1.1)
        b.sail("Chest", [(1.6, 20.0, -1.0), (1.9, 19.0, -1.6), (2.0, 18.0, -2.0), (1.8, 17.0, -2.2)], [(5.0, 28.2, -10.0), (8.2, 25.6, -13.0), (9.6, 21.8, -14.4), (8.4, 18.6, -14.6)], .3, web=("Accent", "Accent", "Accent"), ray=("Energy", "Energy"), dip=.34, bow=.06, out=(.6, .6, .4))
        for y, z, l in ((22.8, 1.4, 2.8), (24.0, 4.2, 2.4), (17.6, .2, 2.2)):
            p, _ = b.near((5.4, y, z), ("Chest",))
            b.horn("Chest", [p - V((.5, .5, 0)), p + V((.7, .5, -.3)) * l * .6, p + V((.8, .9, -.9)) * l], [.95, .65, 0], ["Plate", "Pale"], n=5)
        antler(b, W, 1.55, 5.6, ((1.1, 1.3), (1.8, 1.9), (2.5, 1.5), (3.1, 1.1), (3.7, .8)))
        scythe(b, 1.45, 14.0, 1.12, 7)
        for n, h, q, f in b.table:
            wr = b.spear("Leg" + n + "R", "Shin" + n + "R", h, q, f, (2.35, 1.7, 1.2), MEAT, SHELL, out=1.2, thick=.36, toe=("Plate", "Pale"))
            b.channel("Shin" + n + "R", [V(q).lerp(wr, u) + V((1.8, .1, .6)) for u in (.15, .5, .9)], .2, on=("Shin" + n + "R",))
            p = V(q) + V((.2, .6, 0))
            b.horn("Shin" + n + "R", [p, p + V((.7, 1.5, 0)), p + V((.9, 3.2, -.4))], [.8, .5, 0], ["Plate", "Pale"], n=5)
    # She rears: everything in front of the hips goes up, the belly and the feet stay where they are.
    soft = lambda x: max(0, min(1, x)) ** 2 * (3 - 2 * max(0, min(1, x)))
    b.warp(lambda p: V((p.x, p.y + 5.0 * soft((p.y - 11.5) / 9) * max(soft((p.z + 9) / 6), soft((p.y - 21) / 3)), p.z)))
    return b.fit(32.5).thrift("Skin Limb Plate", Head="Skin Plate Pale Deep", Jaw="Skin Plate Pale", Chest="Skin Limb Plate Pale Accent", Hips="Skin Plate", Neck="Back", Tail="Skin Limb Plate Accent", Tail2="Skin Limb Plate Accent", Leg="Skin Plate", Shin="Skin Plate", Arm="Skin Plate", Claw="Skin Plate Pale")


def hatchling(T):
    b = Beast("Hatchling", COLORS, 3)
    legs = (("1", (.7, 1.6, .7), (1.35, 1.75, 1.05), (1.75, 0, 1.35)), ("2", (.8, 1.6, 0), (1.5, 1.8, 0), (1.95, 0, 0)), ("3", (.7, 1.6, -.7), (1.35, 1.75, -1.1), (1.75, 0, -1.5)))
    rig(b, (0, 1.7, 0), (0, 2.0, .5), (0, 2.6, .9), (0, 2.9, 1.0), (.42, 2.55, 2.45), (0, 1.9, -.8), (0, 2.1, -1.8), (.75, 2.2, 1.2), (1.2, 2.0, 1.75), legs)
    soft = ("Light", "Limb", "Skin")
    b.skin("Hips", soft, [((0, 1.7, -.9), .85), ((0, 1.75, 0), 1.12), ((0, 1.8, .8), .95)], n=9, ref=(0, 1, 0))
    b.skin("Chest", soft, [((0, 1.8, .3), .98), ((0, 2.1, .9), 1.05), ((0, 2.6, 1.2), .8)], n=9, ref=(0, 1, 0))
    b.skin("Neck", soft, [((0, 2.3, .8), .8), ((0, 3.0, 1.1), .85)], n=8)
    W = lambda x, y, z: V((x * .98, 3.7 + y * .98, 1.15 + z * .84))
    b.pupskull(W, soft, "Light", "Light", snout=.35, wide=1.0, jaw=False, nose=False)
    # The tail is a lamp. Two little wing cases sit on it, still shut.
    b.skin("Tail", soft, [((0, 1.8, -.5), .85), ((0, 2.0, -1.3), 1.35), ((0, 2.1, -2.0), 1.4)], n=9, ref=(0, 1, 0))
    b.skin("Tail2", ("Accent", "Energy", "Energy"), [((0, 2.1, -1.9), 1.3), ((0, 2.1, -2.6), 1.16), ((0, 2.1, -3.2), .74), ((0, 2.1, -3.5), .3)], n=9, ref=(0, 1, 0))
    b.skin("Tail2", soft, [((0, 2.1, -1.75), 1.36), ((0, 2.1, -2.0), 1.42), ((0, 2.1, -2.2), 1.34)], n=9, ref=(0, 1, 0))
    b.skin("Tail2", soft, [((0, 2.1, -2.62), 1.18), ((0, 2.1, -2.78), 1.2), ((0, 2.1, -2.92), 1.06)], n=9, ref=(0, 1, 0))
    with b.sides():
        b.guard("Tail", (.1, 2.9, -.3), (.55, 3.0, -2.5), (.62, 1, 0), 1.25, 60, .14, ("Plate", "Limb", "Limb"), crown=.14, lift=(0, .12), on=("Tail", "Tail2"))
        b.pupeye("Head", W(1.12, .1, 1.0), (.62, .1, .78), .72, 1.14, lid=None, iris="Energy")
        b.skin("JawR", "Pale", [(W(.34, -.72, 1.1), .16), (W(.42, -.86, 1.6), .15), (W(.2, -.9, 1.95), .02)], n=6)
        pts = [W(.55, 1.2, .3), W(.85, 2.0, .5), W(1.25, 2.55, .9)]
        b.skin("Head", soft, [(pts[0], .16), (pts[1], .11), (pts[2], .09)], n=6)
        b.skin("Head", ("Accent", "Energy", "Energy"), [(pts[2] - V((.05, .1, .05)), .12), (pts[2] + V((.05, .1, .05)), .24), (pts[2] + V((.12, .28, .12)), .06)], n=7)
        for n, h, q, f in b.table:
            h, q, f = V(h), V(q), V(f)
            b.limb("Leg" + n + "R", h, q, (.42, .34), soft, thews=None, front=(0, 1, 0), over=.1)
            b.limb("Shin" + n + "R", q, f + V((0, .3, 0)), (.35, .28), soft, thews=None, front=(1, 0, 0))
            b.skin("Shin" + n + "R", ("Limb", "Skin", "Skin"), [(f + V((0, .42, 0)), .27), (f + V((0, .18, 0)), .34), (f, .32)], n=7)
        a, q = b.joints["ArmR"]["at"], b.joints["ClawR"]["at"]
        b.limb("ArmR", a, q, (.32, .26), soft, thews=None)
        b.skin("ClawR", soft, [(q - V((.1, 0, .1)), .24), (q + V((0, -.12, .25)), .27), (q + V((-.05, -.3, .5)), .16)], n=7)
        b.skin("ClawR", "Pale", [(q + V((-.04, -.22, .4)), .15), (q + V((-.1, -.5, .66)), .1), (q + V((-.16, -.8, .66)), .01)], n=6)
    b.lens("Head", "Deep", W(0, -.62, 2.0 * .6), (0, -.1, 1), (.16, .07, .06))
    return b.fit(5.8).thrift("Limb", Head="Skin Limb Light Deep", Tail="Plate Light", Hips="Limb", Claw="Limb Pale", Tail2="Limb Accent")


STAGES = {"Hatchling": hatchling, "Adult": adult, "Evolved": evolved}
SCALE = {"Hatchling": (1, 2.1), "Adult": (.87, 1.25), "Evolved": (.85, 1.13)}
PREFIX = {"Hatchling": "RIH", "Adult": "RIA", "Evolved": "RIE"}


def clips(b, stage):
    return moves(BASE, b, b.joints["Hips"]["at"].y / 7.4 * (.8 if stage == "Hatchling" else 1), {"Walk": flatfoot} if stage == "Hatchling" else None)
