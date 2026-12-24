# Crustacean, redesigned: the siege. Its mark is a pair of claws that do not match: a crusher and a shear.
#   Hatchling  a round shell on little legs, two warm eyes that peep out from under it
#   Adult      a low fortress: plates over plates, a visor with a row of small sensors, claws like doors
#   Evolved    a citadel that rears up: tiers of shell with towers of glowing coral, shoulders like bastions
# Joints and motion are those of the base model, tools/kaiju-base/bodies/crustacean.py.
from anatomy import *

BASE, NAME = "crustacean", "Crustacean"
COLORS = palette(Deep="12070A", Skin="38161D", Limb="5E2428", Back="1E0D15", Plate="94504A", Light="B59A7E", Pale="CDB596", Energy="2FE6D0", Accent="1A8F8C",
                 Spark="E6FFFB", Bone="E4D2B4", Mouth="350E1C", Iris="FFC23C")
SHELL = ("Plate", "Limb", "Skin")
MEAT = ("Limb", "Skin", "Back")
TURN = lambda s: rot(9, -16 * s, 72 * s)        # how the base holds a claw; its finger turns in that frame


def rig(b, hips, chest, jaw, tail, tail2, eye, arm, claw, size, legs):
    b.joint("Hips", "Base", hips)
    b.joint("Chest", "Hips", chest)
    b.joint("Jaw", "Chest", jaw)
    b.joint("Tail", "Hips", tail)
    b.joint("Tail2", "Tail", tail2)
    b.pair("Eye", "Chest", eye)
    b.frames = {}
    for (s, k), at in zip(SIDES, claw):
        b.joint("Arm" + k, "Chest", (arm[0] * s, arm[1], arm[2]))
        b.joint("Claw" + k, "Arm" + k, (at[0] * s, at[1], at[2]))
        m = shift((at[0] * s, at[1], at[2])) @ TURN(s) @ Matrix.Scale(size[0 if s < 0 else 1], 4)
        b.joint("Pinch" + k, "Claw" + k, tuple(m @ V((0, 1.0, 4.0))))
        # The left claw is written like a right one and mirrored, so that its finger closes the same way.
        b.frames[k] = m if s > 0 else m @ Matrix.Diagonal((-1, 1, 1, 1))
    b.table = legs
    for i, (n, hip, knee, tip) in enumerate(legs):
        b.pair("Leg" + n, "Hips", hip)
        b.pair("Shin" + n, "Leg" + n, knee)
        b.legs2(n, ("Leg" + n, "Shin" + n), tip, .5 * (i % 2), foot=False)


def claw(b, k, crusher, tier=0):
    """Written along z, the finger above. crusher: short, thick, with molars; otherwise long with saw teeth."""
    p = b.part(b.frames[k], "Claw", "Pinch")
    W = lambda x, y, z: V((x, y, z))
    w, l = (1.12, .92) if crusher else (.84, 1.12)
    S = lambda rows: [(z if z < 4 else 4 + (z - 4) * l, [(x * w, y) for x, y in h]) for z, h in rows]
    cols = ["Limb", MEAT, MEAT, "Skin", "Skin"]
    p.loft("Claw", W, S([(-1.4, [(0, .8), (.7, .65), (.9, 0), (.65, -.75), (0, -.9)]), (.4, [(0, 1.9), (1.2, 1.5), (1.6, .2), (1.1, -1.5), (0, -1.8)]), (2.6, [(0, 2.4), (1.4, 1.9), (1.95, .2), (1.35, -2.0), (0, -2.4)]), (4.3, [(0, 1.1), (1.2, .8), (1.75, -.3), (1.3, -2.1), (0, -2.6)]),
                         (6.4, [(0, -.45), (.85, -.55), (1.2, -1.2), (.9, -2.1), (0, -2.45)]), (8.4, [(0, -.5), (.5, -.6), (.65, -1.05), (.45, -1.6), (0, -1.8)]), (9.7, [(0, .05), (.1, -.05), (.14, -.3), (.1, -.5), (0, -.6)])]),
           [["Limb", MEAT, "Skin", "Skin"]] * 3 + [["Deep", MEAT, "Skin", "Skin"]] * 2 + [["Bone", "Bone", "Bone", "Bone"]])
    p.loft("Pinch", W, S([(3.2, [(0, 2.0), (.9, 1.7), (1.15, 1.1), (.8, .5), (0, .3)]), (5.0, [(0, 2.95), (1.05, 2.5), (1.35, 1.7), (.95, .85), (0, .65)]), (7.4, [(0, 2.6), (.75, 2.25), (.95, 1.5), (.6, .75), (0, .6)]), (9.2, [(0, 1.5), (.36, 1.3), (.45, .85), (.28, .4), (0, .3)]), (10.3, [(0, .2), (.06, .12), (.1, -.1), (.06, -.3), (0, -.35)])]),
           [["Limb", MEAT, "Skin", "Deep"]] * 3 + [["Bone"] * 4])
    Z = lambda z: 4 + (z - 4) * l
    if crusher:
        for z, r in ((5.2, .5), (6.3, .56), (7.3, .46)):
            for x in (-.42, .42):
                p.fang("Claw", (x, -.65, Z(z)), (0, 1, 0), .62, r * .62)
                p.fang("Pinch", (x, .8, Z(z + .45)), (0, -1, 0), .6, r * .62)
    else:
        for i in range(6):
            p.fang("Claw", (0, -.65, Z(4.9 + i * .72)), (0, 1, .25), .72 - .05 * i, .26)
            p.fang("Pinch", (0, .75, Z(5.1 + i * .7)), (0, -1, .25), .7 - .05 * i, .26)
    # Mail over mail: three plates over the back of the hand, one that rides on the finger.
    out = (.75, .7, 0)
    for a, c, r, lift in (((0, .2, 2.2), (0, .3, 4.6), (2.35, 1.9), .4), ((0, .2, .6), (0, .2, 3.2), (2.0, 2.3), .5), ((0, .1, -1.2), (0, .2, 1.6), (1.2, 2.0), .5)):
        p.guard("Claw", a, c, out, (r[0] * w, r[1] * w), 78, .3, SHELL, crown=.2, lift=(0, lift), form=SLATE)
    p.guard("Claw", (0, -1.0, 3.6), (0, -1.2, 8.0), (.8, -.65, 0), (1.9 * w, .8), 60, .24, SHELL, crown=.15, lift=(0, .15))
    p.guard("Pinch", (0, 1.5, 3.6), (0, 1.4, 8.6), (.55, 1, 0), (1.25 * w, .7), 72, .28, SHELL, crown=.25, lift=(.35, .1))
    p.channel("Claw", [(1.9 * w, .9, 3.4), (2.0 * w, -.4, 3.9), (1.7 * w, -1.5, Z(5.0)), (1.1 * w, -1.5, Z(7.0))], .2, on=("Claw",))
    for z, y, h in ((.4, 1.7, 1.3), (1.9, 2.3, 1.8), (3.3, 2.1, 1.5))[: 3 if crusher else 2]:
        p.horn("Claw", [(.3, y - .3, z), (.55, y + h * .6, z - .1), (.5, y + h, z + .35)], [.5, .34, 0], ["Plate", "Bone"], n=5)
    if tier:
        for z, y, h in ((5.0, 2.7, 1.9), (6.6, 2.5, 1.5), (8.0, 1.9, 1.1)):
            p.horn("Pinch", [(.35, y - .5, Z(z)), (1.0, y + h * .25, Z(z) - .1), (1.2, y + h * .75, Z(z) + .3)], [.5, .34, 0], ["Plate", "Bone"], n=5)
    b.graft(p, {"Claw": "Claw" + k, "Pinch": "Pinch" + k})


def visor(b, at, s, eyes, wide=1.0):
    """No face but a slot under the edge of the shell, with small sensors in it, and jaws like shutters below."""
    P = lambda x, y, z: V(at) + V((x * wide, y, z)) * s
    b.loft("Chest", P, [(-2.6, [(0, .9), (1.6, .8), (2.5, 0), (2.0, -1.2), (0, -1.5)]), (-.6, [(0, .75), (1.6, .62), (2.35, 0), (1.9, -1.1), (0, -1.4)]), (.25, [(0, .35), (1.2, .25), (1.75, -.1), (1.35, -.7), (0, -.9)])], ["Deep", "Deep", "Skin", "Back"], ends=("Deep", "Deep"))
    with b.sides():
        b.solid("Chest", *slab([P(.08, .95, .35), P(1.2, .95, .1), P(2.5, .55, -.9), P(3.1, -.1, -1.9), P(2.6, .9, -2.0), P(1.3, 1.4, -1.0), P(.08, 1.5, -.8)], V((.1, .55, .55)) * s * .5, "Plate", SHELL))
        for x, y, z, r in eyes:
            b.slit("Chest", P(x, y, z), (x * .28, .05, 1), r * s, iris="Energy", pupil=False)
        # The shutters: three pairs of mouth parts that lie over each other.
        j = "Jaw"
        for i, (x, y, l) in enumerate(((.42, -.75, 1.9), (1.0, -.7, 1.7), (1.55, -.55, 1.35))):
            a = P(x, y, .15 - i * .35)
            b.skin(j, MEAT, [(a, .38 * s, .3 * s), (a + V((.12 * i, -.5 * l, .32)) * s, .42 * s, .34 * s), (a + V((-.1, -.85 * l, .12)) * s, .26 * s, .22 * s)], n=6, ref=(0, 0, 1))
            b.horn(j, [a + V((.02, -.75 * l, .2)) * s, a + V((-.12, -1.05 * l, .3)) * s, a + V((-.4, -1.3 * l, .05)) * s], [.24 * s, .17 * s, 0], ["Plate", "Bone"], n=4)
            b.guard(j, a + V((0, .15, .1)) * s, a + V((.1 * i, -.7 * l, .4)) * s, (0, .1, 1), .4 * s, 60, .09 * s, SHELL, crown=.06 * s)
        b.lens("EyeR", "Deep", b.joints["EyeR"]["at"], (.4, .2, 1), (.62 * s, .4 * s, .4 * s))
        b.lens("EyeR", "Energy", b.joints["EyeR"]["at"], (.4, .2, 1), (.4 * s, .2 * s, .3 * s), push=.24 * s)
        e = b.joints["EyeR"]["at"]
        b.solid("EyeR", *slab([e + V(p) * s for p in ((-.6, .1, .3), (0, .3, .55), (.7, .05, .2), (.8, .3, -.6), (.1, .65, -.6), (-.6, .4, -.5))], V((.05, .3, .15)) * s, "Plate", SHELL))
    return P


def pauldron(b, r, tiers, coral=0):
    """The arm, and over its shoulder plates in tiers. Only what the two arms share is mirrored."""
    a, c = b.joints["ArmR"]["at"], None
    for s, k in SIDES:
        a, c = b.joints["Arm" + k]["at"], b.joints["Claw" + k]["at"]
        b.limb("Arm" + k, a, c, (r * .8, r * .62), MEAT, belly=1.2, front=(0, 1, 0), thews=(.6, .6))
        b.skin("Arm" + k, "Back", [(c.lerp(a, .2), r * .55), (c.lerp(a, .06), r * .85), (c.lerp(a, -.08), r * .6)], n=8, ref=(0, 1, 0))
        up = V((s * .7, 1, .1))
        for i in reversed(range(tiers)):
            u = .55 - i * .32
            b.guard("Arm" + k, a.lerp(c, u - .35) + V((0, i * r * .22, 0)), a.lerp(c, u + .42) + V((0, i * r * .16, 0)), up, (r * 1.15, r * 1.05), 88, .26 * r, SHELL, crown=.22 * r, lift=(.1 * r + i * .2 * r, .4 * r + i * .16 * r), form=SLATE)
        for i in range(tiers):
            p, _ = b.near(a.lerp(c, .35 - i * .3) + V((s * r * (1.6 - i * .5), r * (1.6 + i * .5), 0)), ("Arm" + k,))
            p -= V((s * .2, .3, 0)) * r
            b.horn("Arm" + k, [p, p + V((s * .55, .75, -.1)) * r, p + V((s * .75, 1.5, .25)) * r], [r * .42, r * .3, 0], ["Plate", "Bone"], n=5)
        q = a.lerp(c, .55)
        b.channel("Arm" + k, [q + V((s * r * .9, -.2 * r, .5 * r)), q + V((s * r * 1.0, .1 * r, -.1 * r)), q + V((s * r * .9, .1 * r, -.8 * r))], .12 * r, on=("Arm" + k,))


def tower(b, joint, at, up, r, h, seed=0):
    """Coral that settled on the shell and took over: a cup with light deep inside."""
    at, up = V(at), V(up).normalized()
    q = up.cross(V((0, 0, 1))).normalized()
    f = q.cross(up)
    ring = lambda k, y: [at + (q * math.cos(a) + f * math.sin(a)) * r * k * (1 + .1 * math.sin(i * 2.4 + seed)) + up * y * (1 + .06 * math.sin(i * 3.1 + seed)) for i, a in ((i, math.pi / 4 * i) for i in range(8))]
    e = min(.14 * r, h * .06)
    b.rings(joint, [ring(1.35, -.3 * r), ring(.95, h * .26), ring(.8, h * .5), ring(.66, h * .5 + e), ring(.66, h * .5 + 2.4 * e), ring(.8, h * .5 + 3.4 * e), ring(1.02, h), ring(.7, h * .98), ring(.4, h * .8)],
            ["Skin", "Light", "Light", "Energy", "Light", "Light", "Bone", "Energy"], ends=("Skin", "Energy"))


def adult(T):
    b = Beast("Adult", COLORS, 3)
    legs = (("1", (4.4, 6.0, 1.4), (7.3, 9.8, 2.6), (9.2, 0, 4.6)), ("2", (4.8, 6.0, -1.8), (7.9, 10.2, -2.4), (9.8, 0, -3.0)), ("3", (4.1, 6.1, -4.8), (6.7, 9.8, -7.0), (8.4, 0, -9.6)))
    rig(b, (0, 6.2, -1.4), (0, 7.0, -2.6), (0, 6.6, 6.0), (0, 6.8, -7.0), (0, 6.2, -10.8), (2.3, 9.0, 5.0), (4.7, 8.4, 3.8), ((7.0, 7.6, 7.4), (6.9, 7.8, 7.0)), (1.0, 1.26), legs)
    cols = [MEAT, MEAT, "Skin", "Light", "Light"]
    b.trunk("Hips", [((0, 6.2, -7.0), back(1, 0), [(0, 1.7), (1.6, 1.4), (2.8, .2), (2.4, -1.0), (1.4, -1.7), (0, -1.9)]), ((0, 6.0, -3.0), back(1, 0), [(0, 2.2), (2.8, 1.8), (4.6, .3), (3.8, -1.5), (2.2, -2.4), (0, -2.6)]),
                     ((0, 6.0, 1.2), back(1, 0), [(0, 2.2), (2.8, 1.8), (4.6, .3), (3.8, -1.5), (2.2, -2.3), (0, -2.5)]), ((0, 6.4, 4.4), back(1, 0), [(0, 1.4), (1.6, 1.2), (2.8, .1), (2.4, -1.0), (1.4, -1.6), (0, -1.7)])], [cols] * 3)
    # The shell, a vault. On it four great plates that slide over each other, the seams light up.
    vault = [MEAT, MEAT, MEAT, "Skin", "Back"]
    dome = [((0, 7.4, 5.0), back(1, 0), [(0, 2.4), (1.8, 2.0), (3.0, .8), (3.1, -.1), (1.8, -.8), (0, -.9)]), ((0, 7.4, 2.8), back(1, 0), [(0, 4.6), (2.9, 3.8), (5.0, 1.5), (5.2, 0), (3.0, -.8), (0, -.9)]),
            ((0, 7.4, -.8), back(1, 0), [(0, 5.8), (3.4, 4.8), (5.8, 1.9), (6.1, .2), (3.4, -.8), (0, -.9)]), ((0, 7.2, -4.6), back(1, 0), [(0, 4.6), (2.9, 3.8), (5.1, 1.5), (5.4, .1), (3.0, -.7), (0, -.8)]),
            ((0, 7.0, -7.8), back(1, 0), [(0, 1.8), (1.6, 1.5), (2.9, .5), (3.0, 0), (1.6, -.5), (0, -.6)])]
    b.trunk("Chest", dome, [["Back", "Back", "Skin", "Skin", "Back"]] * 4)
    b.carapace("Chest", dome, [0, .75, 1.6, 2.5, 3.3, 4], lift=.75, thick=.5, peak=.35, crown=.2)
    with b.sides():
        for z, x, y in ((2.6, 3.0, 11.0), (-.4, 3.7, 12.0), (-3.6, 3.1, 11.0)):
            at, _ = b.near((x, y, z), ("Chest",))
            b.horn("Chest", [at - V((0, .3, 0)), at + V((.5, 1.0, -.3)), at + V((.6, 2.1, -1.0))], [.8, .55, 0], ["Plate", "Bone"], n=5)
        for n, h, q, f in b.table:
            b.spear("Leg" + n + "R", "Shin" + n + "R", h, q, f, (1.35, .92, .62), MEAT, SHELL, out=.9, thick=.24, toe=("Plate", "Bone"))
            b.channel("Shin" + n + "R", [V(q).lerp(V(f), .14) + V((1.2, .1, .5)), V(q).lerp(V(f), .28) + V((1.3, .1, .55)), V(q).lerp(V(f), .4) + V((1.3, 0, .5))], .13, on=("Shin" + n + "R",))
    at, _ = b.near((0, 13, .2), ("Chest",))
    for dx, z, r, h in ((-.7, .4, .85, 1.7), (.8, -1.2, .65, 1.2)):
        tower(b, "Chest", at + V((dx, -.2, z)), (dx * .25, 1, -.1), r, h, dx)
    visor(b, (0, 8.1, 5.9), 1.0, ((.5, .1, .3, .26), (1.15, .12, .12, .22), (1.72, .1, -.25, .17)))
    pauldron(b, 1.9, 2)
    claw(b, "R", True)
    claw(b, "L", False)
    # The tail: a hinged gate with a fan of shovels.
    b.skin("Tail", MEAT, [((0, 7.0, -6.4), 2.5, 1.9, 1.5), ((0, 6.7, -8.6), 2.1, 1.6, 1.2), ((0, 6.2, -11.0), 1.5, 1.2, .9)], n=8, ref=(0, 1, 0))
    b.shingles("Tail", [((0, 7.1, -6.4), 2.3), ((0, 6.2, -11.0), 1.4)], 3, (0, 1, 0), 76, .34, .5, 1.3, SHELL, form=SLATE)
    b.skin("Tail2", MEAT, [((0, 6.2, -10.6), 1.4, 1.1, .8), ((0, 5.6, -12.4), .9, .7, .5)], n=8, ref=(0, 1, 0))
    for x in (0, 1, -1, 2, -2):
        way = V((x * .3, -.12, -1)).normalized()
        a = V((x * .55, 5.9 - abs(x) * .1, -11.6))
        b.solid("Tail2", *slab([a + V((-.4, 0, 0)), a + way * 2.6 + V((-1.0, 0, 0)), a + way * 4.0 + V((-.5, .1, 0)), a + way * 4.0 + V((.5, .1, 0)), a + way * 2.6 + V((1.0, 0, 0)), a + V((.4, 0, 0))], V((0, .28, 0)), "Plate", SHELL))
        b.channel("Tail2", [a + way * 1.2 + V((0, .5, 0)), a + way * 2.4 + V((0, .5, 0)), a + way * 3.6 + V((0, .5, 0))], .13, on=("Tail2",))
    return b.fit(15.6).thrift("Skin Limb Plate Bone", Chest="Skin Limb Plate Bone Deep", Hips="Skin Light", Jaw="Skin Bone", Tail="Skin Plate", Tail2="Plate", Eye="Plate", Leg="Skin Plate", Shin="Skin Plate", Pinch="Limb Plate Bone", Arm="Skin Plate Bone")


def evolved(T):
    b = Beast("Evolved", COLORS, 5)
    legs = (("1", (5.6, 8.0, 1.0), (9.2, 14.2, 2.6), (11.8, 0, 5.4)), ("2", (6.0, 8.0, -2.8), (9.8, 14.8, -3.8), (12.4, 0, -4.8)), ("3", (5.0, 8.2, -6.4), (8.2, 14.0, -9.4), (10.6, 0, -13.2)))
    rig(b, (0, 8.4, -2.6), (0, 9.6, -4.0), (0, 12.6, 7.4), (0, 9.0, -9.2), (0, 9.4, -14.0), (2.9, 16.4, 6.8), (6.0, 14.4, 4.4), ((8.0, 10.2, 9.4), (7.6, 10.6, 9.0)), (1.4, 1.95), legs)
    cols = [MEAT, MEAT, "Skin", "Light", "Light"]
    b.trunk("Hips", [((0, 8.4, -9.4), back(1, 0), [(0, 2.2), (2.1, 1.8), (3.6, .3), (3.1, -1.3), (1.8, -2.2), (0, -2.5)]), ((0, 8.2, -4.4), back(1, 0), [(0, 2.9), (3.6, 2.4), (5.9, .4), (4.9, -2.0), (2.8, -3.1), (0, -3.4)]),
                     ((0, 8.6, .6), back(.96, -.28), [(0, 2.9), (3.6, 2.4), (5.8, .4), (4.8, -2.0), (2.8, -3.0), (0, -3.3)]), ((0, 10.2, 4.6), back(.85, -.53), [(0, 2.0), (2.4, 1.7), (3.8, .1), (3.2, -1.5), (1.8, -2.4), (0, -2.6)])], [cols] * 3)
    dome = [((0, 14.8, 6.6), back(.88, -.47), [(0, 3.4), (2.3, 2.9), (3.8, 1.2), (3.9, -.1), (2.3, -1.0), (0, -1.2)]), ((0, 13.4, 3.4), back(.9, -.43), [(0, 6.6), (3.7, 5.4), (6.1, 2.1), (6.4, 0), (3.8, -1.0), (0, -1.2)]),
            ((0, 11.4, -1.4), back(.94, -.34), [(0, 8.4), (4.3, 6.8), (7.0, 2.7), (7.4, .2), (4.3, -1.0), (0, -1.2)]), ((0, 10.2, -6.4), back(.97, -.25), [(0, 6.3), (3.7, 5.2), (6.2, 2.0), (6.6, .1), (3.8, -.9), (0, -1.0)]),
            ((0, 9.4, -10.4), back(.98, -.2), [(0, 2.4), (2.1, 2.0), (3.6, .7), (3.7, 0), (2.0, -.6), (0, -.7)])]
    b.trunk("Chest", dome, [["Back", "Back", "Skin", "Skin", "Back"]] * 4)
    b.carapace("Chest", dome, [0, .6, 1.25, 1.9, 2.6, 3.3, 4], lift=1.5, thick=.8, peak=.9, crown=.3)
    with b.sides():
        for x, y, z, l in ((3.4, 20, 4.4, 2.6), (4.8, 20, .6, 3.4), (5.0, 18, -3.6, 3.2), (3.9, 15, -7.4, 2.6)):
            at, _ = b.near((x, y, z), ("Chest",))
            b.horn("Chest", [at - V((.2, .5, 0)), at + V((.45, .5, -.1)) * l * .8, at + V((.55, 1.0, -.3)) * l], [l * .36, l * .26, 0], ["Plate", "Bone"], n=5)
        for n, h, q, f in b.table:
            m = b.spear("Leg" + n + "R", "Shin" + n + "R", h, q, f, (2.0, 1.4, .95), MEAT, SHELL, out=1.3, thick=.4, toe=("Plate", "Bone"))
            k = V(q)
            b.horn("Leg" + n + "R", [k + V((-.4, .6, 0)), k + V((.4, 2.0, -.1)), k + V((1.0, 3.3, .2))], [.85, .6, 0], ["Plate", "Bone"], n=5)
            b.channel("Shin" + n + "R", [k.lerp(m, .2) + V((1.8, .1, .7)), k.lerp(m, .5) + V((1.9, .1, .8)), k.lerp(m, .85) + V((1.7, 0, .7))], .24, on=("Shin" + n + "R",))
    # The city on its back. It grew, nobody planned it: high on the left, broken on the right.
    for x, z, r, h, tilt in ((-.7, .6, 1.7, 7.6, -.07), (1.6, .2, 1.2, 4.8, .16), (-2.9, -.6, 1.35, 5.6, -.28), (.8, -2.6, 1.4, 5.8, .1), (-1.6, -4.6, 1.1, 4.0, -.16), (3.3, -2.4, 1.0, 3.4, .42), (2.6, -5.4, .85, 2.6, .3), (-4.2, -3.4, .85, 2.8, -.5)):
        at, _ = b.near((x, 21, z), ("Chest",))
        tower(b, "Chest", at - V((0, .4, 0)), (tilt, 1, -.18), r, h, x)
    visor(b, (0, 15.0, 7.9), 1.42, ((.42, .12, .32, .25), (1.0, .14, .18, .24), (1.5, .12, -.05, .2), (1.95, .06, -.42, .16)), 1.05)
    pauldron(b, 2.9, 3)
    claw(b, "R", True, 1)
    claw(b, "L", False, 1)
    # The tail stands up behind it like a banner of shovels.
    b.skin("Tail", MEAT, [((0, 9.2, -8.6), 3.3, 2.5, 2.0), ((0, 8.8, -11.6), 2.8, 2.1, 1.7), ((0, 9.6, -14.4), 2.0, 1.6, 1.3)], n=8, ref=(0, 1, 0))
    b.shingles("Tail", [((0, 9.4, -8.6), 3.1), ((0, 8.8, -11.6), 2.7), ((0, 9.6, -14.4), 1.9)], 4, (0, 1, -.1), 78, .5, .9, 1.3, SHELL, form=SLATE)
    b.skin("Tail2", MEAT, [((0, 9.4, -14.0), 1.9, 1.5, 1.2), ((0, 11.0, -16.2), 1.3, 1.0, .8)], n=8, ref=(0, .7, .7))
    for x in (0, 1, -1, 2, -2, 3, -3):
        way = V((x * .3, .75 - abs(x) * .08, -.75)).normalized()
        up = V((0, .7, .75))
        a = V((x * .55, 10.4 - abs(x) * .15, -15.4))
        side = way.cross(up).normalized()
        P = lambda u, w: a + way * u + side * w
        b.solid("Tail2", *slab([P(0, -.5), P(4.0, -1.2), P(6.6, -.3), P(6.6, .3), P(4.0, 1.2), P(0, .5)], up * .4, "Plate", SHELL))
        b.channel("Tail2", [P(1.8, 0) + up * .9, P(3.8, 0) + up * .9, P(6.0, 0) + up * .7], .24, on=("Tail2",))
    b.warp(lambda p: (p.x if abs(p.x) < 8 else math.copysign(8 + (abs(p.x) - 8) * .72, p.x), p.y, p.z))
    return b.fit(28.0).thrift("Skin Limb Plate Bone", Chest="Skin Limb Plate Bone Deep Light", Hips="Skin Light", Jaw="Skin Bone", Tail="Skin Plate", Tail2="Plate", Eye="Plate", Leg="Skin Plate", Shin="Skin Plate", Pinch="Limb Plate Bone", Arm="Skin Plate Bone")


def hatchling(T):
    b = Beast("Hatchling", COLORS, 7)
    legs = (("1", (1.1, 1.7, .6), (1.95, 2.05, 1.0), (2.35, 0, 1.45)), ("2", (1.25, 1.7, -.3), (2.15, 2.1, -.4), (2.6, 0, -.5)), ("3", (1.05, 1.7, -1.1), (1.8, 2.05, -1.6), (2.2, 0, -2.2)))
    rig(b, (0, 1.8, -.2), (0, 2.0, -.4), (0, 2.0, 1.6), (0, 1.9, -1.5), (0, 1.8, -2.2), (.78, 3.0, 1.35), (1.25, 1.9, 1.2), ((2.0, 2.05, 2.0), (1.95, 2.1, 1.95)), (.27, .36), legs)
    soft = ("Limb", "Limb", "Skin")
    b.trunk("Hips", [((0, 1.7, -1.6), back(1, 0), [(0, .5), (.6, .4), (.9, 0), (.6, -.5), (0, -.6)]), ((0, 1.7, 0), back(1, 0), [(0, .7), (.9, .6), (1.4, .1), (1.0, -.7), (0, -.85)]), ((0, 1.8, 1.5), back(1, 0), [(0, .6), (.8, .5), (1.2, .1), (.85, -.55), (0, -.7)])], [["Limb", "Limb", "Pale", "Pale"]] * 2)
    # A helmet, one size too large.
    b.trunk("Chest", [((0, 2.2, -2.2), back(1, 0), [(0, .8), (.7, .65), (1.0, .2), (.9, -.1), (0, -.2)]), ((0, 2.3, -1.2), back(1, 0), [(0, 1.9), (1.25, 1.6), (1.95, .6), (1.95, 0), (0, -.2)]), ((0, 2.4, 0), back(1, 0), [(0, 2.35), (1.45, 1.95), (2.2, .75), (2.2, .05), (0, -.2)]),
                      ((0, 2.5, 1.0), back(1, 0), [(0, 1.95), (1.25, 1.6), (1.85, .6), (1.85, .15), (0, -.1)]), ((0, 2.55, 1.6), back(1, 0), [(0, 1.3), (.9, 1.1), (1.4, .5), (1.4, .25), (0, 0)])], [["Plate", soft, soft, "Skin"]] * 4)
    b.shingles("Chest", [((0, 2.6, 1.5), 1.35), ((0, 2.6, 0), 2.05), ((0, 2.4, -1.9), 1.3)], 3, (0, 1, 0), 60, .1, .1, 1.1, ("Plate", "Limb", "Limb"), form=SLATE, crown=.08)
    # The face: a pale snub nose of soft shell, a small smile, cheeks.
    P = lambda x, y, z: V((x, 2.0 + y, 1.3 + z))
    b.loft("Chest", P, [(-.4, [(0, .75), (.9, .7), (1.3, .2), (1.0, -.5), (0, -.7)]), (.4, [(0, .7), (.8, .6), (1.1, .1), (.85, -.4), (0, -.6)]), (.85, [(0, .3), (.45, .25), (.62, 0), (.45, -.25), (0, -.35)])], ["Limb", "Pale", "Pale", "Light"], ends=("Skin", "Pale"))
    b.loft("Jaw", P, [(0, [(0, -.4), (.6, -.25), (.62, -.45), (0, -.72)]), (.72, [(0, -.42), (.42, -.2), (.44, -.36), (0, -.6)]), (.95, [(0, -.42), (.2, -.3), (.2, -.38), (0, -.5)])], ["Mouth", "Light", "Light"], ends=("Light", "Light"))
    with b.sides():
        e = b.joints["EyeR"]["at"]
        b.skin("EyeR", soft, [(e + V((-.1, -.7, -.35)), .34), (e + V((0, -.2, -.1)), .36), (e + V((.02, .2, -.02)), .52), (e + V((.02, .55, -.08)), .36)], n=8, ref=(0, 0, 1))
        b.pupeye("EyeR", e + V((.03, .14, .34)), (.22, .1, 1), .56, 1.12, lid=("Plate", "Limb"))
        for n, h, q, f in b.table:
            b.limb("Leg" + n + "R", h, q, (.42, .34), soft, front=(0, 1, 0), thews=None)
            b.skin("Shin" + n + "R", "Skin", [(V(q) + V((-.05, .12, 0)), .24), (V(q), .38), (V(q) + V((.03, -.15, 0)), .3)], n=7, ref=(1, 0, 0))
            b.horn("Shin" + n + "R", [q, V(q).lerp(V(f), .4) + V((.12, 0, 0)), f], [.33, .3, 0], ["Limb", "Bone"], n=6)
        b.gem("Chest", "Energy", P(1.12, .02, .1), (.07, .1, .1))
        for x, z, y in ((1.2, .5, 4.2), (1.35, -.6, 4.2)):
            at, _ = b.near((x, y, z), ("Chest",))
            b.horn("Chest", [at - V((.05, .1, 0)), at + V((.12, .22, 0)), at + V((.16, .46, -.08))], [.24, .18, 0], ["Plate", "Bone"], n=5)
    at, _ = b.near((0, 5, -.2), ("Chest",))
    tower(b, "Chest", at - V((0, .08, 0)), (0, 1, -.1), .3, .42)
    for s, k in SIDES:
        a, c = b.joints["Arm" + k]["at"], b.joints["Claw" + k]["at"]
        b.limb("Arm" + k, a, c, (.36, .32), soft, front=(0, 1, 0), thews=None)
        p = b.part(b.frames[k], "Claw", "Pinch")
        W = lambda x, y, z: V((x * 1.5, y * 1.15, z))
        p.loft("Claw", W, [(-1.6, [(0, .8), (.7, .6), (.9, 0), (.6, -.7), (0, -.8)]), (1.0, [(0, 2.2), (1.4, 1.7), (1.9, .1), (1.3, -1.7), (0, -2.1)]), (3.6, [(0, 1.5), (1.3, 1.1), (1.8, -.3), (1.3, -1.9), (0, -2.3)]), (5.4, [(0, -.4), (.9, -.5), (1.2, -1.2), (.8, -1.9), (0, -2.1)]), (7.0, [(0, -.4), (.3, -.5), (.4, -.8), (.25, -1.1), (0, -1.2)])], [soft, soft, soft, "Skin"], ends=("Skin", "Bone"))
        p.loft("Pinch", W, [(2.8, [(0, 2.0), (1.0, 1.7), (1.2, 1.0), (.7, .4), (0, .3)]), (4.8, [(0, 2.6), (1.0, 2.1), (1.2, 1.4), (.7, .6), (0, .5)]), (7.2, [(0, 1.0), (.3, .8), (.4, .4), (.25, 0), (0, -.1)])], [soft, soft, "Skin", "Skin"], ends=("Skin", "Bone"))
        b.graft(p, {"Claw": "Claw" + k, "Pinch": "Pinch" + k})
    b.skin("Tail", soft, [((0, 2.1, -1.5), .75, .5), ((0, 1.9, -2.3), .5, .36)], n=7, ref=(0, 1, 0))
    for x in (-1, 0, 1):
        a = V((x * .16, 1.85, -2.2))
        way = V((x * .5, .1, -1)).normalized()
        b.solid("Tail2", *slab([a + V((-.12, 0, 0)), a + way * .6 + V((-.26, 0, 0)), a + way * .9, a + way * .6 + V((.26, 0, 0)), a + V((.12, 0, 0))], V((0, .1, 0)), "Plate", "Limb"))
    return b.fit(5.6).thrift("Limb", Chest="Skin Limb Plate Pale Bone Light", Hips="Limb Pale", Jaw="Light", Eye="Limb Deep Plate", Claw="Limb Skin", Shin="Limb Bone", Tail="Limb", Tail2="Plate")


STAGES = {"Hatchling": hatchling, "Adult": adult, "Evolved": evolved}
SCALE = {"Hatchling": (1, 2.1), "Adult": (.97, 1.23), "Evolved": (.92, 1.13)}
PREFIX = {"Hatchling": "RCH", "Adult": "RCA", "Evolved": "RCE"}


def clips(b, stage):
    def heavy(p, t):        # the bigger crusher lands sooner: the arm goes down less far
        slam = snap(t, .6, .76) * curve(t, (.76, 1), (1.12, 1), (1.6, 0))
        p.turn("ArmR", -9 * slam).move("Hips", 0, .5 * slam, 0)
    return moves(BASE, b, b.joints["Hips"]["at"].y / 6.0, {"Attack": heavy} if stage == "Evolved" else None)
