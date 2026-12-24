# Aquatic, redesigned: what lives where no light comes. Its mark is the light it brings itself: rows of lamps and a sail.
#   Hatchling  a tadpole on four paws, plumes of gills, a lantern it is proud of
#   Adult      a long low hunter: a wedge of bone for a head, a tail thicker than its body, gills that glow
#   Evolved    a leviathan that rises: neck up like a wave, a crown of fins around its throat, a sail down its back
# Joints and motion are those of the base model, tools/kaiju-base/bodies/aquatic.py.
from anatomy import *

BASE, NAME = "aquatic", "Aquatic"
COLORS = palette(Deep="050A12", Skin="12273D", Limb="1F465C", Back="0B1626", Plate="3D6072", Light="6C8E94", Pale="A7C6C0", Energy="2BFF9E", Accent="17806F",
                 Spark="E9FFF8", Bone="DDE6DC", Mouth="3E1638", Iris="FFD25E")
WET = ("Limb", "Skin", "Skin")
MASK = ("Plate", "Limb", "Back")


def rig(b, hips, chest, neck, head, jaw, lure, tails, fin, front, rear):
    b.joint("Hips", "Base", hips)
    b.joint("Chest", "Hips", chest)
    b.joint("Neck", "Chest", neck)
    b.joint("Head", "Neck", head)
    b.joint("Jaw", "Head", jaw)
    b.joint("Lure", "Head", lure)
    for n, p, at in zip(("Tail", "Tail2", "Tail3"), ("Hips", "Tail", "Tail2"), tails):
        b.joint(n, p, at)
    b.pair("Fin", "Chest", fin)
    for names, parent, spots, first in ((("Arm", "Claw", "Hand"), "Chest", front, .5), (("Leg", "Shin", "Foot"), "Hips", rear, 0)):
        for n, p, at in zip(names, (parent,) + names, spots):
            b.pair(n, p, at)
        b.legs2(names[2], names, spots[2], first)


def oval(z, y, x, top, low, belly=.62):
    """A cross-section of a swimmer: a keel above, full flanks, a flat belly."""
    return ((0, y, z), back(1, 0), [(0, top), (x * .55, top * .82), (x, top * .22), (x * .96, -low * .35), (x * belly, -low * .9), (0, -low)])


def paddle(b, names, spots, r, w, long, claw, high):
    """A leg with the elbow out and a hand made for mud and for water: webbed, with claws."""
    a, q, f = (V(p) for p in spots)
    b.limb(names[0] + "R", a, q, (r[0], r[1]), WET, belly=1.2, front=(0, 1, 0), thews=(.7, .6))
    b.limb(names[1] + "R", q, f, (r[1], r[2]), WET, belly=1.2, front=(.6, 0, 1), thews=(.6, .6))
    b.guard(names[1] + "R", q + V((0, r[1] * .5, 0)), q.lerp(f, .8), (1, .3, .3), (r[1] * 1.2, r[2] * 1.15), 64, r[1] * .2, MASK, crown=r[1] * .15, lift=(r[1] * .35, 0))
    j = names[2] + "R"
    foot(b, f.x, (f.x, f.y, f.z), f.z + long, w, high, claw, toes=4, yaw=16, joint=j, heel=False)
    # A fin on the elbow.
    e = q + V((r[1] * .4, 0, -r[1] * .3))
    b.sail(names[1] + "R", [e, e.lerp(f, .35), e.lerp(f, .7)], [e + V((r[1] * 1.1, r[1] * 1.1, -r[1] * 2.2)), e.lerp(f, .35) + V((r[1] * 1.0, r[1] * .2, -r[1] * 2.2)), e.lerp(f, .7) + V((r[1] * .8, 0, -r[1] * 1.4))], r[1] * .16, light=None)


def wedge(b, at, s, pitch, open_=8, long=1.0, brow=1.0, barb=0):
    """A skull like an axe: shields of bone on top, a lower jaw that comes out further than the upper one."""
    m = shift(at) @ rot(pitch, 0, 0)
    W = lambda x, y, z: m @ (V((x, y, z if z < 1 else 1 + (z - 1) * long)) * s)
    D = lambda x, y, z: m.to_3x3() @ V((x, y, z))
    b.loft("Head", W, [(-2.2, [(0, 1.3), (1.0, 1.15), (1.8, .4), (1.9, -.4), (1.3, -1.1), (0, -1.2)]), (-.2, [(0, 1.8), (1.2, 1.6), (2.1, .75), (2.35, -.2), (1.8, -.95), (0, -.7)]), (1.6, [(0, 1.6), (1.0, 1.42), (1.55, .75), (2.05, -.2), (1.75, -.85), (0, -.4)]),
                       (3.4, [(0, 1.2), (.8, 1.08), (1.3, .5), (1.6, -.3), (1.42, -1.0), (0, -.45)]), (5.2, [(0, .95), (.62, .82), (1.0, .3), (1.18, -.4), (1.05, -1.25), (0, -.6)]), (6.5, [(0, .35), (.34, .24), (.6, -.15), (.68, -.6), (.55, -1.55), (0, -1.0)])],
           [["Back", WET, "Skin", "Skin", "Mouth"], ["Back", "Skin", "Skin", "Skin", "Mouth"], ["Back", "Skin", "Deep", "Limb", "Mouth"], ["Back", WET, "Skin", "Limb", "Mouth"], ["Back", WET, "Skin", "Limb", "Mouth"]], ends=("Skin", "Limb"))
    jm = m @ shift(V((0, -.7, -.6)) * s) @ rot(open_, 0, 0)
    J = lambda x, y, z: jm @ (V((x, y + .7, (z if z < 1 else 1 + (z - 1) * long) + .6)) * s)
    jd = lambda x, y, z: jm.to_3x3() @ V((x, y, z))
    b.loft("Jaw", J, [(-1.4, [(0, -.9), (1.6, -.8), (1.95, -1.4), (1.3, -2.1), (0, -2.3)]), (.8, [(0, -.95), (1.65, -.7), (1.9, -1.4), (1.25, -2.4), (0, -2.65)]), (3.0, [(0, -1.1), (1.35, -.95), (1.5, -1.5), (.95, -2.35), (0, -2.6)]),
                      (5.2, [(0, -1.5), (1.0, -1.35), (1.12, -1.8), (.7, -2.4), (0, -2.55)]), (6.9, [(0, -1.45), (.5, -1.3), (.6, -1.6), (.36, -2.0), (0, -2.1)])], [["Mouth", "Limb", "Skin", "Light"]] * 4, ends=("Skin", "Limb"))
    b.rings("Head", [[W(x * w, y, z) for x, y in ((-1, h), (1, h), (1, l), (-1, l))] for z, w, h, l in ((-1.4, 1.5, -.5, -1.7), (1.2, 1.3, -.4, -1.7), (3.0, 1.0, -.4, -1.4))], "Mouth")
    with b.sides():
        # Shields: three over the skull, their seams run to the eye.
        b.solid("Head", *slab([W(.08, 1.95, -.6), W(1.2, 1.78, -.7), W(1.75, 1.2, .3), W(1.35, 1.15, 1.7), W(.7, 1.5, 2.0), W(.08, 1.72, 1.7)], D(.2, .95, .1) * s * .24, "Plate", MASK))
        b.solid("Head", *slab([W(.08, 1.62, 2.0), W(.7, 1.4, 2.2), W(1.2, .85, 2.9), W(1.0, .8, 4.6), W(.4, 1.0, 5.6), W(.08, 1.05, 5.6)], D(.2, .95, .1) * s * .2, "Plate", MASK))
        b.solid("Head", *slab([W(1.75, 1.15, 0), W(2.3, .7, -.2), W(2.3 * brow, .62, 1.3), W(1.75, .5, 2.3), W(1.2, .95, 2.5), W(1.35, 1.3, 1.4)], D(.5, .85, .1) * s * .28, "Plate", MASK))
        b.solid("Head", *slab([W(2.0, .1, 1.0), W(1.75, -.05, 2.6), W(1.62, -.65, 2.9), W(1.95, -.85, 1.2), W(2.45, -.5, -.3), W(2.4, .15, -.6)], D(.95, 0, .1) * s * .24, "Plate", MASK))
        b.solid("Jaw", *slab([J(1.8, -.95, .6), J(1.55, -1.1, 2.8), J(1.2, -1.9, 3.0), J(1.55, -2.35, .8), J(1.85, -2.0, -1.2), J(2.0, -1.2, -1.2)], jd(.95, -.25, 0) * s * .22, "Plate", MASK))
        b.slit("Head", W(1.66, .34, 1.75), D(.88, .12, .42), .42 * s, D(-.1, 1, .1))
        b.lens("Head", "Deep", W(.5, .4, 6.2), D(.5, .4, 1), (.2 * s, .12 * s, .12 * s))
        # Teeth like needles and nails: no two the same, the long ones stand outside the lip.
        for z, x, h, r in ((6.1, .55, 1.15, .17), (5.3, .98, .6, .13), (4.6, 1.12, 1.45, .2), (3.8, 1.3, .7, .15), (3.0, 1.42, 1.2, .19), (2.2, 1.56, .55, .14), (1.4, 1.66, .8, .16)):
            b.fang("Head", W(x, -1.5 + .1 * (6.1 - z) if z > 4 else -.98, z), D(.12, -1, .05), h * s, r * s)
        for z, x, h, r in ((6.6, .42, 1.7, .2), (5.6, .86, .8, .15), (4.8, .98, 1.35, .19), (3.9, 1.14, .6, .14), (3.1, 1.26, 1.05, .17), (2.2, 1.4, .5, .13)):
            b.fang("Jaw", J(x, -1.35 if z > 4.5 else -1.05, z), jd(.14, 1, .1), h * s, r * s)
        b.lights("Jaw", [J(1.75, -1.75, .4), J(1.3, -2.0, 3.4), J(.8, -2.0, 6.0)], 5, .16 * s)
        b.lights("Head", [W(2.25, .4, -.9), W(2.0, 1.2, -.9), W(1.2, 1.9, -1.1)], 3, .17 * s)
        for i in range(barb):
            b.horn("Jaw", [J(1.5 - i * .35, -2.1, .4 + i * 1.3), J(1.9 - i * .3, -3.1, -.3 + i * 1.1), J(1.8 - i * .3, -4.0 + i * .3, -1.5 + i * .9)], [.3 * s, .2 * s, 0], ["Skin", "Accent"], n=5)
    return W, D, J


def lantern(b, base, points, r, bulb):
    """A rod that grew out of the brow. The light hangs in a cage of three claws."""
    pts = [V(base)] + [V(p) for p in points]
    n = len(pts) - 1
    b.skin("Lure", WET, [(p, r * (1 - .6 * i / n)) for i, p in enumerate(pts)], n=6, ref=(0, .3, 1))
    e, t = pts[-1], (pts[-1] - pts[-2]).normalized()
    c = e + t * bulb * 1.05
    b.lens("Lure", "Energy", c, t, (bulb * .72, bulb * .72, bulb * 1.15), (1, 0, 0))
    q = t.cross(V((1, 0, 0))).normalized()
    for w in (0, 2.1, 4.2):
        o = V((1, 0, 0)) * math.cos(w) + q * math.sin(w)
        b.horn("Lure", [e - t * bulb * .2, e + t * bulb * .7 + o * bulb * .95, e + t * bulb * 2.0 + o * bulb * .35], [r * .5, r * .42, 0], ["Plate", "Bone"], n=4)


def gills(b, joint, at, step_, count, high, w, out, light=.12):
    """Slits that open backwards, each under a lid, the glow of its blood behind them."""
    for i in range(count):
        p = V(at) + V(step_) * i
        k = 1 - .12 * i
        b.channel(joint, [p + V((-.1 * w, high * .5 * k, -.12 * w)), p + V((.12 * w, 0, .05 * w)), p + V((-.15 * w, -high * .5 * k, -.12 * w))], light * w, on=(joint,))
        b.guard(joint, p + V((0, high * .55 * k, .62 * w)), p + V((-.1, -high * .6 * k, .5 * w)), out, .5 * w, 46, .14 * w, MASK, crown=.1 * w, lift=(.1 * w, .1 * w))


def adult(T):
    b = Beast("Adult", COLORS, 3)
    front, rear = ((3.2, 4.8, 3.4), (6.3, 5.6, 1.8), (6.5, 1.35, 3.6)), ((2.8, 4.5, -6.4), (5.8, 5.3, -4.8), (6.0, 1.35, -7.0))
    rig(b, (0, 5.3, -5.8), (0, 5.9, -.8), (0, 6.4, 5.4), (0, 6.8, 8.0), (0, 6.0, 7.6), (0, 8.6, 9.6), ((0, 5.3, -9.0), (0, 4.9, -13.8), (0, 5.2, -18.2)), (3.4, 6.8, 2.8), front, rear)
    cols = ["Back", WET, "Skin", "Light", "Light"]
    b.trunk("Hips", [oval(-9.8, 5.2, 2.4, 2.6, 2.2), oval(-7.0, 5.3, 3.2, 3.2, 2.7), oval(-3.0, 5.6, 3.3, 3.5, 3.0)], [cols] * 2)
    b.trunk("Chest", [oval(-3.8, 5.6, 3.3, 3.5, 3.0), oval(-.4, 5.9, 3.9, 4.0, 3.3), oval(2.8, 6.2, 4.1, 3.9, 3.4), oval(5.4, 6.4, 3.3, 3.0, 2.8)], [cols] * 3)
    b.trunk("Neck", [oval(4.2, 6.4, 3.4, 3.1, 2.9), oval(6.4, 6.6, 2.9, 2.6, 2.6), oval(8.2, 6.7, 2.3, 2.0, 2.0)], [cols] * 2)
    # The engine: a tail as deep as the body, flattened towards the fluke.
    b.trunk("Tail", [oval(-8.4, 5.3, 2.9, 3.0, 2.5), oval(-11.4, 5.0, 2.7, 3.0, 2.5), oval(-14.4, 4.9, 2.1, 2.6, 2.2)], [cols] * 2)
    b.trunk("Tail2", [oval(-13.4, 4.9, 2.2, 2.7, 2.3), oval(-16.4, 5.0, 1.5, 2.1, 1.9), oval(-18.8, 5.2, 1.0, 1.6, 1.5)], [cols] * 2)
    b.trunk("Tail3", [oval(-17.8, 5.2, 1.1, 1.7, 1.6), oval(-20.6, 5.6, .5, 1.1, 1.0), oval(-23.0, 6.2, .2, .5, .5)], [cols] * 2)
    spine = [((0, 6.8, 6.0), 2.7), ((0, 6.4, 2.6), 3.9), ((0, 6.0, -.8), 3.9), ((0, 5.6, -3.8), 3.4)]
    b.shingles("Chest", spine, 5, (0, 1, 0), 52, .34, .18, 1.3, MASK, crown=.12)
    b.shingles("Hips", [((0, 5.6, -3.4), 3.4), ((0, 5.2, -9.6), 2.6)], 3, (0, 1, 0), 52, .32, .18, 1.3, MASK, crown=.12)
    b.shingles("Tail", [((0, 5.2, -9.0), 2.9), ((0, 4.9, -14.2), 2.4)], 3, (0, 1, 0), 52, .3, .16, 1.3, MASK, crown=.1)
    # Sail: low, in one line from the neck to the tail.
    fins = {"Chest": ((9.2, 3.6, 1.2), (10.0, 1.4, 2.7), (10.2, -.8, 3.7), (9.6, -2.8, 3.8)), "Hips": ((9.0, -4.0, 3.5), (8.6, -6.0, 3.1), (8.0, -8.2, 2.6)), "Tail": ((7.9, -10.0, 2.1), (7.8, -12.0, 2.0), (7.4, -13.8, 1.8))}
    for j, rays in fins.items():
        b.sail(j, [(0, y - .5, z) for y, z, h in rays], [(0, y + h, z - h * .75) for y, z, h in rays], .24, out=(1, 0, 0))
    # The fluke.
    b.sail("Tail3", [(0, 6.4, -19.0), (0, 6.4, -20.2), (0, 6.2, -21.6), (0, 6.1, -22.6)], [(0, 10.4, -21.4), (0, 10.6, -23.6), (0, 9.2, -25.0), (0, 6.6, -25.2)], .24)
    b.sail("Tail3", [(0, 4.2, -19.4), (0, 4.8, -20.8), (0, 5.8, -22.2)], [(0, 1.6, -22.4), (0, 2.8, -24.2), (0, 5.4, -25.2)], .22)
    with b.sides():
        b.muscle("Chest", WET, (1.2, 4.2, 5.6), (3.4, 5.6, 1.4), 1.7, .8, .5, (.6, .6), ref=(0, 0, 1))
        b.muscle("Hips", WET, (2.6, 6.4, -3.6), (2.6, 5.2, -8.8), 1.7, .8, .5, (.6, .5), ref=(1, 0, 0))
        b.muscle("Tail", WET, (2.0, 5.2, -9.0), (1.6, 5.0, -14.2), 1.4, .8, .4, (.7, .5), ref=(1, 0, 0))
        paddle(b, ("Arm", "Claw", "Hand"), front, (1.6, 1.15, .85), 2.9, 2.6, 1.2, 1.0)
        paddle(b, ("Leg", "Shin", "Foot"), rear, (1.7, 1.15, .85), 2.8, 2.4, 1.1, 1.0)
        gills(b, "Neck", (3.0, 6.6, 7.0), (.25, .02, -1.0), 3, 3.0, 1.0, (1, .1, .1), .17)
        b.lights("Chest", [(3.9, 6.9, 4.2), (4.2, 6.7, 1.0), (3.7, 6.3, -3.0)], 6, .27)
        b.lights("Hips", [(3.4, 6.2, -4.0), (2.8, 5.9, -9.2)], 5, .25)
        b.lights("Tail", [(2.8, 5.7, -9.6), (2.2, 5.4, -14.0)], 4, .22)
        b.lights("Tail2", [(2.2, 5.3, -14.6), (1.1, 5.3, -18.4)], 4, .18)
        # Breast fins: stiff, like the wings of a plane.
        f = V((3.4, 6.8, 2.8))
        b.skin("FinR", WET, [(f + V((-.7, -.1, 0)), 1.0, .7), (f + V((.8, .3, -.5)), .8, .5)], n=6, ref=(0, 1, 0))
        b.sail("FinR", [f + V((.2, .1, 1.0)), f + V((.6, .2, .4)), f + V((.7, .2, -.3)), f + V((.4, .1, -.9))], [f + V((4.2, 2.6, -1.6)), f + V((4.4, 2.0, -3.6)), f + V((3.6, 1.3, -5.0)), f + V((2.0, .7, -5.4))], .3, bow=.04, out=(0, 1, 0))
    wedge(b, (0, 6.7, 8.8), 1.05, 6, long=1.08)
    lantern(b, (0, 8.3, 9.8), [(0, 10.6, 10.0), (0, 12.0, 11.4), (0, 12.2, 13.2), (0, 11.4, 14.4)], .34, .55)
    return b.fit(14.4).thrift("Skin Limb Plate", Head="Skin Limb Plate Bone Deep Back", Jaw="Skin Limb Bone Light", Chest="Skin Light Plate Accent", Hips="Skin Light Plate Accent", Tail="Skin Light Plate Accent", Tail2="Skin Light", Tail3="Skin Accent", Neck="Skin Light Plate", Hand="Skin Pale", Foot="Skin Pale",
                               Arm="Skin Limb", Leg="Skin Limb", Claw="Skin Plate", Shin="Skin Plate", Fin="Accent Plate", Lure="Skin Plate")


def evolved(T):
    b = Beast("Evolved", COLORS, 5)
    front, rear = ((4.6, 7.4, 4.4), (8.6, 9.2, 2.2), (8.8, 2.0, 4.8)), ((3.8, 6.4, -7.0), (7.8, 7.8, -4.8), (8.0, 2.0, -7.8))
    rig(b, (0, 7.4, -6.4), (0, 8.6, 0), (0, 10.4, 7.2), (0, 12.2, 11.4), (0, 11.0, 11.0), (0, 14.8, 13.4), ((0, 7.2, -10.4), (0, 6.2, -15.6), (0, 6.6, -20.4)), (4.8, 10.4, 5.4), front, rear)
    cols = ["Back", WET, "Skin", "Light", "Light"]
    b.trunk("Hips", [oval(-11.2, 7.2, 3.3, 3.6, 3.1), oval(-7.8, 7.4, 4.5, 4.4, 3.8), oval(-3.0, 8.0, 4.6, 4.9, 4.2)], [cols] * 2)
    b.trunk("Chest", [oval(-4.0, 7.9, 4.6, 4.9, 4.2), oval(.2, 8.8, 5.6, 5.7, 4.8), oval(4.4, 9.8, 5.7, 5.4, 5.0), oval(7.8, 10.6, 4.3, 4.2, 4.0)], [cols] * 3)
    b.trunk("Neck", [oval(6.4, 10.5, 4.4, 4.3, 4.1), oval(9.2, 11.4, 3.7, 3.6, 3.6), oval(11.8, 12.2, 3.0, 2.8, 2.8)], [cols] * 2)
    b.trunk("Tail", [oval(-9.8, 7.2, 4.0, 4.2, 3.6), oval(-13.0, 6.6, 3.7, 4.1, 3.5), oval(-16.4, 6.2, 2.9, 3.5, 3.0)], [cols] * 2)
    b.trunk("Tail2", [oval(-15.2, 6.3, 3.1, 3.7, 3.1), oval(-18.4, 6.3, 2.1, 2.9, 2.6), oval(-21.0, 6.6, 1.4, 2.2, 2.0)], [cols] * 2)
    b.trunk("Tail3", [oval(-20.0, 6.5, 1.6, 2.3, 2.1), oval(-22.8, 7.4, .8, 1.5, 1.4), oval(-25.0, 8.6, .3, .7, .7)], [cols] * 2)
    b.shingles("Chest", [((0, 11.0, 8.4), 3.8), ((0, 9.9, 4.4), 5.4), ((0, 8.8, 0), 5.6), ((0, 7.9, -4.0), 4.8)], 6, (0, 1, 0), 60, .55, .36, 1.3, MASK, crown=.25)
    b.shingles("Neck", [((0, 12.4, 11.4), 2.8), ((0, 11.2, 8.4), 3.8)], 3, (0, 1, -.2), 60, .45, .32, 1.3, MASK, crown=.2)
    b.shingles("Hips", [((0, 7.9, -3.6), 4.8), ((0, 7.2, -11.0), 3.5)], 4, (0, 1, 0), 60, .5, .34, 1.3, MASK, crown=.2)
    b.shingles("Tail", [((0, 7.0, -10.6), 4.1), ((0, 6.2, -16.0), 3.4)], 4, (0, 1, 0), 60, .45, .32, 1.3, MASK, crown=.2)
    # The sail: as high as the body, torn between two storms.
    fins = {"Chest": ((14.8, 5.2, 3.0), (15.0, 2.6, 6.6), (14.4, 0, 8.8), (13.4, -2.6, 9.0)), "Hips": ((12.4, -4.6, 8.2), (11.6, -7.0, 6.8), (10.8, -9.4, 5.2)), "Tail": ((10.6, -11.6, 4.4), (10.0, -13.6, 4.0), (9.4, -15.4, 3.4)), "Tail2": ((9.2, -17.0, 3.0), (8.8, -18.6, 2.8), (8.4, -20.2, 2.4))}
    for j, rays in fins.items():
        b.sail(j, [(0, y - .9, z) for y, z, h in rays], [(0, y + h, z - h * .62) for y, z, h in rays], .42, dip=.36)
    b.sail("Tail3", [(0, 8.2, -21.0), (0, 8.6, -22.6), (0, 8.8, -24.0), (0, 8.8, -25.0)], [(0, 14.8, -22.6), (0, 14.6, -25.6), (0, 12.4, -27.4), (0, 9.2, -27.6)], .4, dip=.36)
    b.sail("Tail3", [(0, 5.2, -21.4), (0, 6.2, -23.0), (0, 8.0, -24.6)], [(0, 1.6, -24.8), (0, 3.6, -26.8), (0, 7.4, -27.6)], .36, dip=.36)
    with b.sides():
        b.muscle("Chest", WET, (1.8, 6.8, 8.0), (5.0, 9.0, 2.2), 2.5, .8, .5, (.6, .6), ref=(0, 0, 1))
        b.muscle("Hips", WET, (3.8, 8.8, -4.0), (3.6, 7.2, -10.4), 2.4, .8, .5, (.6, .5), ref=(1, 0, 0))
        b.muscle("Tail", WET, (2.8, 7.0, -10.6), (2.3, 6.4, -16.2), 2.0, .8, .4, (.7, .5), ref=(1, 0, 0))
        paddle(b, ("Arm", "Claw", "Hand"), front, (2.5, 1.8, 1.35), 4.4, 3.7, 2.3, 1.6)
        paddle(b, ("Leg", "Shin", "Foot"), rear, (2.5, 1.75, 1.3), 4.1, 3.5, 2.0, 1.5)
        gills(b, "Neck", (3.9, 11.4, 10.2), (.32, -.35, -1.25), 4, 4.4, 1.3, (1, .1, .1), .24)
        for y in (0, -1.5):
            b.lights("Chest", [(5.2, 10.6 + y, 6.6), (6.0, 9.8 + y, 1.4), (5.0, 8.7 + y, -3.4)], 8, .36 + y * .06)
            b.lights("Hips", [(4.8, 8.6 + y, -4.4), (3.7, 7.9 + y, -10.6)], 6, .34 + y * .06)
        b.lights("Tail", [(4.0, 7.7, -11.0), (3.2, 6.9, -15.6)], 5, .32)
        b.lights("Tail2", [(3.0, 6.8, -16.4), (1.6, 6.8, -20.6)], 5, .26)
        # The crown: fins around the throat that open when it is angry, and it is always angry.
        f = V((4.8, 10.4, 5.4))
        b.skin("FinR", WET, [(f + V((-1.0, -.2, .4)), 1.7, 1.2), (f + V((1.0, .6, -.2)), 1.3, .9)], n=6, ref=(0, 1, 0))
        b.sail("FinR", [f + V((-.3, 2.0, .8)), f + V((.3, 1.3, .9)), f + V((.7, .5, .8)), f + V((.8, -.4, .5)), f + V((.5, -1.3, .1))],
               [f + V((4.0, 10.6, -3.4)), f + V((6.6, 7.8, -4.4)), f + V((7.6, 4.2, -5.4)), f + V((7.2, .6, -5.8)), f + V((5.4, -2.4, -5.2))], .48, dip=.34, bow=.05, out=(0, .3, 1))
    wedge(b, (0, 12.4, 12.4), 1.55, 4, open_=16, long=1.0, brow=1.05, barb=3)
    lantern(b, (0, 14.8, 13.6), [(0, 18.0, 13.2), (0, 20.4, 14.8), (0, 21.0, 17.6), (0, 19.8, 20.0)], .52, .95)
    # It rises: the front of the body comes up, the hips stay down.
    b.warp(lambda p: (p.x, p.y + 6.0 * smooth((p.z + 4) / 17) * smooth((p.y - 3) / 5), p.z - 2.6 * smooth((p.z + 4) / 17)))
    return b.fit(27.0).thrift("Skin Limb Plate", Head="Skin Limb Plate Bone Deep Back", Jaw="Skin Limb Bone Light", Chest="Skin Light Plate Accent", Hips="Skin Light Plate Accent", Tail="Skin Light Plate Accent", Tail2="Skin Light Plate Accent", Tail3="Skin Accent", Neck="Skin Light Plate", Hand="Skin Pale", Foot="Skin Pale",
                               Arm="Skin Limb", Leg="Skin Limb", Claw="Skin Plate", Shin="Skin Plate", Fin="Accent Plate", Lure="Skin Plate")


def hatchling(T):
    b = Beast("Hatchling", COLORS, 7)
    front, rear = ((1.0, 1.6, .6), (1.75, 1.4, .5), (1.8, .45, .95)), ((.8, 1.45, -1.3), (1.5, 1.3, -1.1), (1.55, .45, -1.45))
    rig(b, (0, 1.6, -1.3), (0, 1.8, -.2), (0, 2.3, .8), (0, 2.7, 1.2), (0, 2.6, 1.6), (0, 4.4, 1.9), ((0, 1.6, -2.1), (0, 1.6, -3.1), (0, 1.8, -4.0)), (1.05, 2.1, .7), front, rear)
    soft = ("Limb", "Limb", "Skin")
    cols = [soft, soft, soft, "Pale", "Pale"]
    b.trunk("Hips", [oval(-2.4, 1.6, .7, .75, .6), oval(-1.4, 1.65, 1.0, 1.0, .85), oval(-.4, 1.8, 1.1, 1.1, .95)], [cols] * 2)
    b.trunk("Chest", [oval(-.7, 1.75, 1.1, 1.1, .95), oval(.3, 1.95, 1.2, 1.15, 1.0), oval(1.2, 2.2, .95, .95, .85)], [cols] * 2)
    b.skin("Neck", soft, [((0, 2.2, .6), .95, .95), ((0, 2.7, 1.3), .95, .95)], n=8)
    b.trunk("Tail", [oval(-1.9, 1.6, .8, .85, .7), oval(-3.2, 1.6, .55, .7, .55)], [cols])
    b.trunk("Tail2", [oval(-2.9, 1.6, .58, .7, .55), oval(-4.1, 1.8, .34, .5, .4)], [cols])
    b.trunk("Tail3", [oval(-3.9, 1.76, .36, .5, .4), oval(-5.0, 2.3, .12, .2, .2)], [cols])
    b.sail("Tail3", [(0, 2.1, -3.9), (0, 2.35, -4.5), (0, 2.4, -5.0)], [(0, 3.3, -4.5), (0, 3.4, -5.3), (0, 2.7, -5.9)], .09, dip=.18)
    b.sail("Tail3", [(0, 1.5, -4.0), (0, 1.8, -4.6), (0, 2.2, -5.0)], [(0, .75, -4.7), (0, 1.2, -5.5), (0, 2.1, -5.9)], .08, dip=.18)
    b.sail("Hips", [(0, 2.6, -.5), (0, 2.5, -1.2), (0, 2.2, -1.9)], [(0, 3.25, -.85), (0, 3.2, -1.65), (0, 2.75, -2.35)], .08, light=None, dip=.2)
    # A wide flat head, all smile without showing a tooth.
    W = lambda x, y, z: V((x * 1.3, 3.35 + y * .98, 1.65 + z * 1.02))
    b.pupskull(W, soft, "Limb", "Pale", snout=.62, wide=1.0)
    with b.sides():
        b.pupeye("Head", W(1.12, .36, .92), (.62, .22, .75), .6, 1.1, lid=None)
        # Plumes of gills: they go up when it is happy.
        for y, z, up in ((.45, -.55, .75), (.0, -.7, .15), (-.45, -.7, -.4)):
            a = W(1.42, y, z)
            way = V((1, up, -.45)).normalized()
            b.skin("Head", soft, [(a - way * .15, .2), (a + way * .6, .15), (a + way * 1.15, .04)], n=5, ref=(0, 0, 1))
            for u in (.35, .7, 1.05):
                for o in (1, -1):
                    b.tuft("Head", a + way * u, way * .5 + V((0, .35 * o, -.75 * (o > 0) + .2)), .42 - .1 * u, .11, "Accent", (0, 0, 1))
        b.lens("Head", "Deep", W(.2, .06, 1.5), (.2, .5, 1), (.07, .05, .05))
        for spots, names, w in ((front, ("Arm", "Claw", "Hand"), 1.05), (rear, ("Leg", "Shin", "Foot"), .95)):
            a, q, f = (V(p) for p in spots)
            b.limb(names[0] + "R", a, q, (.48, .4), soft, front=(0, 1, 0), thews=None)
            b.limb(names[1] + "R", q, f, (.42, .34), soft, thews=None)
            foot(b, f.x, (f.x, .4, f.z - .1), f.z + .75, w, .34, .14, toes=4, yaw=18, joint=names[2] + "R", heel=False)
        f = V((1.05, 2.1, .7))
        b.skin("FinR", soft, [(f + V((-.15, 0, 0)), .26, .2), (f + V((.2, .1, -.1)), .2, .14)], n=6, ref=(0, 1, 0))
        b.sail("FinR", [f + V((.05, .05, .2)), f + V((.18, .08, 0)), f + V((.1, .05, -.2))], [f + V((.9, .55, -.35)), f + V((.85, .35, -.85)), f + V((.45, .15, -1.05))], .07, light=None, dip=.2, out=(0, 1, 0))
        b.lights("Hips", [(1.15, 1.95, -.5), (.8, 1.8, -2.2)], 3, .1)
        b.lights("Chest", [(1.2, 2.2, .7), (1.2, 2.05, -.3)], 2, .11)
        b.lights("Head", [W(1.75, -.3, .5), W(1.8, -.3, 0)], 2, .12)
    pts = [(0, 5.15, 2.0), (0, 5.55, 2.5), (0, 5.45, 3.0)]
    b.skin("Lure", soft, [((0, 4.5, 1.9), .2), (pts[0], .13), (pts[1], .1), (pts[2], .08)], n=6, ref=(0, .3, 1))
    b.lens("Lure", "Energy", (0, 5.2, 3.2), (0, -1, .4), (.27, .27, .36), (1, 0, 0))
    return b.fit(5.6).thrift("Skin Limb", Head="Skin Limb Accent Deep", Jaw="Pale", Chest="Limb Pale", Hips="Limb Pale Accent", Tail="Limb Pale", Tail2="Limb", Tail3="Limb Accent", Neck="Limb", Arm="Limb", Leg="Limb", Claw="Limb", Shin="Limb", Hand="Limb Pale", Foot="Limb Pale", Fin="Limb Accent", Lure="Limb")


STAGES = {"Hatchling": hatchling, "Adult": adult, "Evolved": evolved}
SCALE = {"Hatchling": (1, 2.1), "Adult": (.87, 1.25), "Evolved": (.85, 1.13)}
PREFIX = {"Hatchling": "RQH", "Adult": "RQA", "Evolved": "RQE"}


def clips(b, stage):
    def bite(p, t):         # a heavier jaw, closer to the ground: the head stays up while it opens
        p.turn("Head", -9 * curve(t, (0, 0), (.38, 1), (.6, 1), (1.4, 0)))
    pup = stage == "Hatchling"
    return moves(BASE, b, b.joints["Hips"]["at"].y / 4.3 * (.72 if pup else 1), {"Walk": flatfoot} if pup else {"Attack": bite} if stage == "Adult" else None)
