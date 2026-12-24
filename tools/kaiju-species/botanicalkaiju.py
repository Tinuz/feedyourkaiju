# Botanical, redesigned: the forest that got up. Its mark is the crooked tree that grows out of one shoulder.
#   Hatchling  a seed with a face: two leaves, four little roots, a spark behind its bark
#   Adult      a bent stump on arches of root: a mask of wood, one arm a club, the other a rake of splinters
#   Evolved    a walking grove, older than the city: a crown over its back, a trunk burst open around a heart of amber
# Joints and motion are those of the base model, tools/kaiju-base/bodies/botanical.py.
from anatomy import *

BASE, NAME = "botanical", "Botanical"
COLORS = palette(Deep="0D0906", Skin="382A1F", Limb="584331", Back="22180F", Plate="71604A", Light="2C4423", Pale="BBA87F", Energy="FFC93A", Accent="5B8538",
                 Spark="FFF3C8", Bone="D8C79C", Mouth="2A1408", Iris="F0A233")
BARK = ("Limb", "Skin", "Back")
RIND = ("Plate", "Limb", "Skin")
LEAF = ("Accent", "Accent", "Light")
SLAB = ((0, -.7), (.06, .1), (-.03, .8), (.45, 1), (.96, .7), (1.04, -.1), (.92, -.9), (.5, -1))


def rig(b, hips, chest, neck, head, jaw, petal, arms, roots):
    b.joint("Hips", "Base", hips)
    b.joint("Chest", "Hips", chest)
    b.joint("Neck", "Chest", neck)
    b.joint("Head", "Neck", head)
    b.joint("Jaw", "Head", jaw)
    b.pair("Petal", "Neck", petal)
    for (s, k), spots in zip(SIDES, arms):
        for n, p, (x, y, z) in zip(("Arm", "Claw", "Hand"), ("Chest", "Arm" + k, "Claw" + k), spots):
            b.joint(n + k, p, (x * s, y, z))
    b.arms, b.table = dict(zip("LR", arms)), roots
    for n, hip, knee, tip, phase in roots:
        b.pair("Leg" + n, "Hips", hip)
        b.pair("Shin" + n, "Leg" + n, knee)
        b.pair("Foot" + n, "Shin" + n, tip)
        b.legs2(n, ("Leg" + n, "Shin" + n, "Foot" + n), tip, phase)


def rind(b, joint, a, c, r, around=5, rows=2, thick=.2, lift=.2, skip=(), start=0, roles=RIND):
    """Old bark: long slabs along the grain, no two alike, with dark splits between them."""
    a, c = V(a), V(c)
    t = (c - a).normalized()
    q = t.cross(V((0, 0, 1)) if abs(t.z) < .8 else V((1, 0, 0))).normalized()
    f = q.cross(t)
    b.near((0, 0, 0), (joint,))
    skin = dict(b.tree)
    for row in range(rows):
        for i in range(around):
            if (row, i) in skip:
                continue
            w = 2 * math.pi * (i + .5 * (row % 2) + b.rng.uniform(-.12, .12)) / around + start
            u0, u1 = (row + b.rng.uniform(-.05, .12)) / rows, (row + 1 + b.rng.uniform(-.1, .16)) / rows
            b.tree = dict(skin)
            b.guard(joint, a.lerp(c, u0), a.lerp(c, u1), q * math.cos(w) + f * math.sin(w), r, 180 / around * b.rng.uniform(.78, .98), thick * b.rng.uniform(.7, 1.3), roles, "Limb", crown=thick * .4, lift=(b.rng.uniform(0, .3) * lift, b.rng.uniform(.3, 1) * lift), form=SLAB, on=(joint,))
    b.tree = {}


def root(b, joint, pts, r, roles=BARK, n=6, knots=0, end=.12):
    """A root or a branch: it thickens at every bend."""
    pts = [V(p) for p in pts]
    m = len(pts) - 1
    b.skin(joint, roles, [(p, r * (1 - (1 - end) * (i / m) ** .8) * (1.12 if 0 < i < m else 1)) for i, p in enumerate(pts)], n=n, ref=(0, 0, 1) if abs((pts[-1] - pts[0]).normalized().z) < .8 else (0, 1, 0))
    for i in range(1, min(m, knots + 1)):
        t = (pts[i + 1] - pts[i - 1]).normalized()
        q = r * (1 - (1 - end) * (i / m) ** .8)
        b.skin(joint, roles, [(pts[i] - t * q * .5, q * .9), (pts[i], q * 1.42), (pts[i] + t * q * .6, q * .85)], n=n)


def legroot(b, n, hip, knee, tip, r, toes, long, seed=0):
    """An arch of root. It splits before the ground and holds on with every end."""
    h, q, f = V(hip), V(knee), V(tip)
    leg, shin, foot_ = "Leg" + n + "R", "Shin" + n + "R", "Foot" + n + "R"
    b.limb(leg, h, q, (r * 1.1, r * .95), BARK, belly=1.1, front=(0, 1, 0), thews=(.62, .6))
    b.limb(shin, q, f, (r * .95, r * .8), BARK, belly=1.12, at=.25, front=(f.x - q.x, 0, f.z - q.z), thews=(.6, .56), over=.02)
    b.skin(shin, BARK, [(q + V((0, -.6, 0)) * r, r * .9), (q + V((0, .1, 0)) * r, r * 1.22), (q + V((0, .9, 0)) * r, r * .7)], n=7)
    out = V((f.x, 0, f.z)).normalized()
    # A second, thinner root that winds along the first.
    for j, a, c in ((leg, h, q), (shin, q, f)):
        side = (c - a).normalized().cross(V((0, 1, 0))).normalized()
        root(b, j, [a.lerp(c, .02) + side * r * .8, a.lerp(c, .3) + side * r * .5 + V((0, r * .9, 0)) + out * r * .5 * (j == shin), a.lerp(c, .65) - side * r * .5 + V((0, r * .7, 0)) + out * r * .7 * (j == shin), a.lerp(c, 1.0) - side * r * .8], r * .42, end=.7, n=5)
    rind(b, leg, h.lerp(q, .1), q, r * 1.1, 5, 1, r * .2, r * .22, start=.4)
    rind(b, shin, q.lerp(f, .02), q.lerp(f, .92), r, 5, 2, r * .2, r * .22)
    b.channel(shin, [q.lerp(f, .12) + out * r * 1.4, q.lerp(f, .42) + out * r * 1.3 + V((r * .2, 0, 0)), q.lerp(f, .78) + out * r * 1.2], r * .15, on=(shin,))
    b.skin(foot_, BARK, [(f + V((0, r * .5, 0)), r * .8), (V((f.x, .5 * f.y, f.z)), r * 1.25), (V((f.x, 0, f.z)), r * 1.2)], n=8)
    for i in range(toes):
        w = math.atan2(out.x, out.z) + math.radians(-150 + 300 * i / (toes - 1) + 9 * math.sin(i * 2.3 + seed))
        d = V((math.sin(w), 0, math.cos(w)))
        l = long * (1 - .28 * abs(i / (toes - 1) - .5) * 2) * (1 + .12 * math.sin(i * 1.7 + seed))
        e = V((f.x, 0, f.z))
        s = V((d.z, 0, -d.x)) * (.18 * long * math.sin(i * 2.1 + seed))
        root(b, foot_, [e + d * r * .3 + V((0, f.y * .85, 0)), e + d * l * .42 + V((0, r * .62, 0)) + s, e + d * l * .74 + V((0, r * .34, 0)) + s * .6, e + d * l + V((0, r * .05, 0))], r * .52, n=5, end=.12)


def leaves(b, joint, c, r, count=5, spread=1.0, sprigs=5):
    """A crown: clumps of leaf, dark below and lit above, with loose sprigs at the edge."""
    c = V(c)
    for i in range(count):
        w = i * 2.4 + .4
        k = r * (.72 if i else .95) * b.rng.uniform(.88, 1.12)
        m = c + V((math.cos(w) * r * .8 * spread, r * .25 * math.sin(i * 1.7), math.sin(w) * r * .7 * spread)) * (1 if i else 0)
        rows = []
        for y, q in ((-.62, .5), (-.3, .98), (.2, 1.0), (.62, .62), (.86, .2)):
            rows.append([m + V((math.cos(a) * q * k * b.rng.uniform(.84, 1.14), y * k * .8 + b.rng.uniform(-.07, .07) * k, math.sin(a) * q * k * b.rng.uniform(.84, 1.14))) for a in [2 * math.pi * (h + .5 * (y > 0)) / 7 for h in range(7)]])
        b.rings(joint, rows, LEAF)
    for i in range(sprigs):
        w = i * 2 * math.pi / sprigs + .3
        d = V((math.cos(w), -.25 + .3 * math.sin(i * 2.2), math.sin(w)))
        b.tuft(joint, c + V((d.x * r * 1.2 * spread, d.y * r * .4, d.z * r * 1.1 * spread)), d, r * .85, r * .24, LEAF, (0, 1, 0), flat=.35)


def bough(b, joint, pts, r, twigs=(), crown=()):
    """A branch that grew out of the body: its foot spreads over the bark before it leaves it."""
    pts = [V(p) for p in pts]
    t = (pts[1] - pts[0]).normalized()
    b.skin(joint, BARK, [(pts[0] - t * r * .9, r * 2.0), (pts[0] + t * r * .3, r * 1.45), (pts[0] + t * r * 1.5, r * 1.02)], n=7)
    root(b, joint, pts, r, n=7, knots=len(pts) - 2, end=.3)
    for at, way, long, q in twigs:
        p = pts[int(at)].lerp(pts[min(len(pts) - 1, int(at) + 1)], at % 1)
        w = V(way).normalized()
        root(b, joint, [p, p + w * long * .5 + V((0, -.06 * long, 0)), p + w * long + V((0, .12 * long, 0))], q, n=5, end=.1)
    for c, q, n in crown:
        leaves(b, joint, c, q, n)


def mask(b, at, s, pitch, open_=8, stubs=1.0, twist=4):
    """A face nobody carved: a wedge of old wood, split where the mouth is, with two hollows that look back."""
    m = shift(at) @ rot(pitch, 0, twist)
    W = lambda x, y, z: m @ (V((x, y, z)) * s)
    D = lambda x, y, z: m.to_3x3() @ V((x, y, z))
    b.loft("Head", W, [(-2.0, [(0, 1.0), (.8, .85), (1.3, .2), (1.3, -.5), (.8, -1.1), (0, -1.2)]), (-.5, [(0, 1.6), (1.1, 1.4), (1.75, .5), (1.8, -.4), (1.25, -1.0), (0, -.8)]), (1.0, [(0, 1.45), (.85, 1.25), (1.2, .5), (1.75, -.3), (1.35, -.95), (0, -.5)]),
                       (2.4, [(0, .95), (.6, .8), (.95, .2), (1.25, -.4), (1.05, -1.0), (0, -.5)]), (4.1, [(0, .55), (.42, .42), (.7, -.05), (.85, -.55), (.7, -1.15), (0, -.65)]), (5.3, [(0, -.15), (.2, -.25), (.35, -.55), (.4, -.85), (.3, -1.5), (0, -1.2)])],
           [["Back", BARK, "Skin", "Skin", "Mouth"], ["Limb", BARK, "Skin", "Skin", "Mouth"], ["Limb", "Skin", "Deep", "Limb", "Mouth"], ["Limb", BARK, "Skin", "Limb", "Mouth"], ["Limb", "Limb", "Limb", "Limb", "Mouth"]], ends=("Skin", "Limb"))
    jm = m @ shift(V((0, -.75, -.3)) * s) @ rot(open_, 0, -twist * .6)
    J = lambda x, y, z: jm @ (V((x, y + .75, z + .3)) * s)
    jd = lambda x, y, z: jm.to_3x3() @ V((x, y, z))
    b.loft("Jaw", J, [(-1.0, [(0, -.9), (1.2, -.85), (1.5, -1.3), (1.0, -1.9), (0, -2.0)]), (.9, [(0, -.95), (1.3, -.8), (1.45, -1.35), (.9, -2.2), (0, -2.4)]), (2.8, [(0, -1.05), (.95, -.95), (1.05, -1.4), (.6, -2.0), (0, -2.2)]), (4.6, [(0, -1.2), (.45, -1.1), (.5, -1.4), (.3, -1.8), (0, -1.9)])], [["Mouth", "Limb", "Skin", "Back"]] * 3, ends=("Skin", "Limb"))
    b.rings("Head", [[W(x * w, y, z) for x, y in ((-1, h), (1, h), (1, l), (-1, l))] for z, w, h, l in ((-1.0, 1.1, -.5, -1.5), (1.6, .95, -.4, -1.4))], "Mouth")
    for sx in (1, -1):
        # Slabs of bark that grew over the brow and the cheeks: the left one heavier than the right.
        k = 1.12 if sx < 0 else .95
        b.solid("Head", *slab([W(sx * .08, 1.75, -.9), W(sx * 1.2, 1.65, -1.0), W(sx * 1.95 * k, .95, 0), W(sx * 1.6 * k, .62, 1.5), W(sx * .95, .72, 2.4), W(sx * .15, 1.15, 2.3)], D(sx * .25, .95, .15) * s * .26 * k, "Plate", RIND))
        b.solid("Head", *slab([W(sx * 1.55, -.05, 1.1), W(sx * 1.15, -.1, 2.7), W(sx * 1.05, -.7, 3.0), W(sx * 1.6, -1.1, 1.0), W(sx * 2.0, -.8, -.8), W(sx * 1.95, .1, -.6)], D(sx * .95, 0, .15) * s * .22 * k, "Plate", RIND))
        b.solid("Head", *slab([W(sx * .06, .85, 2.7), W(sx * .5, .7, 2.8), W(sx * .62, .3, 4.2), W(sx * .3, .1, 5.0), W(sx * .06, .25, 4.9)], D(sx * .15, .95, .3) * s * .16, "Plate", RIND))
        e = W(sx * 1.24, .3, 1.42)
        b.lens("Head", "Deep", e, D(sx * .8, .05, .6), (.62 * s, .46 * s, .34 * s), D(-.3 * sx, 1, 0))
        b.lens("Head", "Iris", e, D(sx * .8, .05, .6), (.36 * s, .24 * s, .26 * s), D(-.3 * sx, 1, 0), push=.2 * s)
        # Splinters where the wood tore: they fit each other like a trap.
        for z, x, h in ((4.9, .32, 1.0), (4.0, .74, .62), (3.1, .9, .95), (2.2, 1.06, .55), (1.4, 1.2, .8)):
            b.fang("Head", W(sx * x, -.95, z + .1 * sx), D(sx * .1, -1, .1), h * s * k, .2 * s, "Pale")
        for z, x, h in ((4.3, .4, 1.0), (3.5, .72, .55), (2.6, .9, .85), (1.7, 1.05, .5)):
            b.fang("Jaw", J(sx * x, -1.05, z + .12 * sx), jd(sx * .1, 1, 0), h * s, .19 * s, "Pale")
        # Broken branches behind the brow, not antlers: each went its own way.
        l = stubs * (1.25 if sx < 0 else .8)
        root(b, "Head", [W(sx * 1.2, 1.2, -.7), W(sx * 2.0, 1.9, -1.5), W(sx * 2.3, 2.6 + .5 * l, -2.4 - l), W(sx * (2.4 + l), 3.0 + l, -3.0 - 1.6 * l)], .46 * s, n=5, end=.14)
        root(b, "Head", [W(sx * 2.1, 2.2, -1.9), W(sx * 2.9, 2.4, -2.2), W(sx * (3.0 + .4 * l), 2.9, -2.3 - .7 * l)], .24 * s, n=5, end=.12)
        for x, z, h in ((.95, .5, 1.5), (.7, 1.9, 1.9), (.35, 3.2, 1.6)):
            b.tuft("Jaw", J(sx * x, -2.1, z), jd(sx * .05, -1, -.25), h * s, .3 * s, LEAF, D(0, 0, 1), flat=.5)
    return W, D, J


def heart(b, c, n, w, h, ribs):
    """The trunk has burst open. Behind the splinters burns what kept it alive for a thousand years."""
    c, n = V(c), V(n).normalized()
    b.core("Chest", c + n * .1 * w, n, w, h, deep=.6, dome=.35)
    u = V((0, 1, 0))
    u = (u - n * u.dot(n)).normalized()
    q = u.cross(n)
    for i, (x, y0, y1, r, o) in enumerate(ribs):
        P = lambda x, y, o: c + q * x * w + u * y * h + n * o * w
        root(b, "Chest", [P(x * 1.5, y0, -.2), P(x, y0 * .55 + y1 * .1, .55 + o), P(x * .72, y0 * .15 + y1 * .55, .62 + o), P(x * 1.15, y1, -.1)], r * w, n=5, end=.75)


def arm(b, k, club, r, thorns):
    """k L is the club: knots of root grown into a hammer. The other one ends in long splinters."""
    p = b.part(Matrix.Identity(4) if k == "R" else Matrix.Diagonal((-1, 1, 1, 1)), "Arm", "Claw", "Hand")
    p.rng = random.Random(4 if club else 9)
    a, q, f = (V(v) for v in b.arms[k])
    p.limb("Arm", a, q, (r * 1.25, r * .95), BARK, belly=1.12, thews=(.72, .7))
    p.limb("Claw", q, f, (r * .95, r * (1.15 if club else .85)), BARK, belly=1.2, at=.6 if club else .35, thews=(.7, .7))
    for j, s, e, w in (("Arm", a, q, r * 1.2), ("Claw", q, f, r * 1.1)):
        side = V((0, 0, 1))
        root(p, j, [s + side * w * .7, s.lerp(e, .35) + V((w * .9, 0, 0)), s.lerp(e, .7) - side * w * .8, e + V((-w * .5, 0, -w * .4))], r * .34, n=5, end=.7)
        rind(p, j, s.lerp(e, .04), s.lerp(e, .98), w, 5, 2, r * .2, r * .3)
    p.channel("Claw", [q.lerp(f, .12) + V((r * 1.3, 0, .3 * r)), q.lerp(f, .45) + V((r * 1.2, 0, r * .9)), q.lerp(f, .85) + V((r * .9, 0, r * 1.2))], r * .15, on=("Claw",))
    t = (f - q).normalized()
    if club:
        c = f + t * r * 1.1
        p.skin("Hand", BARK, [(f - t * r * .5, r * 1.1), (f + t * r * .3, r * 1.9), (c + t * r * .4, r * 2.15), (c + t * r * 1.3, r * 1.5), (c + t * r * 1.7, r * .6)], n=8)
        rind(p, "Hand", f, c + t * r * 1.2, r * 2.0, 6, 1, r * .3, r * .3)
        for i in range(thorns):
            w = i * 2.4
            d = (V((math.cos(w), 0, math.sin(w))) + t * (.5 * math.sin(i * 1.3))).normalized()
            at, _ = p.near(c + d * r * 3, ("Hand",))
            p.horn("Hand", [at - d * r * .5, at + d * r * .45, at + d * r * 1.15 - V((0, .15 * r, 0))], [r * .5, r * .34, 0], ["Skin", "Pale"], n=5)
    else:
        p.skin("Hand", BARK, [(f - t * r * .4, r * .85), (f + t * r * .6, r * 1.15), (f + t * r * 1.3, r * .9)], n=8, ref=(0, .5, 1))
        for i, x in enumerate((-.75, -.1, .55, 1.1)):
            e = f + t * r * .9 + V((x * r * .75, 0, r * .25))
            d = (t + V((x * .3, -.12, .5))).normalized()
            l = r * (3.6 - .5 * abs(i - 1.4))
            p.skin("Hand", BARK, [(e, r * .42), (e + d * l * .36 + V((0, .1 * r, .1 * r)), r * .46), (e + d * l * .62, r * .3)], n=6, ref=(0, .5, 1))
            p.claw("Hand", e + d * l * .55, (d + V((0, -.25, 0))).normalized(), (0, -.7, -.7), l * .62, r * .3, ("Pale", "Bone"))
        e = f + t * r * .3 + V((-r * .8, 0, 0))
        p.claw("Hand", e, (-.7, -.6, .4), (0, -.8, -.4), r * 1.9, r * .36, ("Pale", "Bone"))
        rind(p, "Hand", f - t * r * .2, f + t * r * 1.3, r * 1.1, 5, 1, r * .18, r * .2)
    b.graft(p, {n: n + k for n in ("Arm", "Claw", "Hand")})


def adult(T):
    b = Beast("Adult", COLORS, 3)
    rig(b, (0, 6.0, -.4), (0, 8.4, -.5), (0, 12.4, 1.6), (0, 13.0, 3.8), (0, 12.3, 4.2), (1.6, 13.4, .8), (((3.7, 12.0, .4), (6.0, 8.6, 1.4), (6.4, 5.2, 3.2)), ((3.5, 12.2, .5), (5.9, 9.2, 1.3), (6.5, 6.5, 3.6))),
        (("1", (1.8, 5.9, 1.2), (4.7, 7.3, 3.4), (6.0, 1.1, 6.0), 0), ("2", (1.8, 5.9, -1.9), (4.5, 7.5, -4.4), (5.7, 1.1, -7.2), .5)))
    lean = lambda y: .35 * math.sin((y - 4) * .5)      # no tree grows straight
    b.skin("Hips", BARK, [((lean(3), 3.4, -.4), 1.6, 1.5), ((lean(5), 5.0, -.4), 2.6, 2.5), ((lean(7), 7.0, -.5), 2.7, 2.6), ((lean(9), 9.0, -.5), 2.4, 2.2)], n=9)
    b.skin("Chest", BARK, [((lean(8), 8.0, -.6), 2.4, 2.2), ((lean(10), 9.8, -.5), 3.1, 2.7), ((lean(12), 12.0, 0), 3.6, 2.9), ((lean(13), 13.6, .4), 2.9, 2.5), ((0, 14.6, .8), 1.6, 1.5)], n=9)
    rind(b, "Hips", (0, 4.2, -.4), (.2, 8.6, -.5), 2.7, 8, 2, .3, .35)
    rind(b, "Chest", (.2, 8.6, -.5), (.1, 13.6, .3), 3.2, 8, 2, .34, .45, skip=((0, 1), (0, 2), (1, 1), (1, 2)))
    heart(b, (.2, 10.6, 2.7), (0, .1, 1), 1.15, 1.6, ((-.75, 1.25, -1.2, .2, 0), (-.18, 1.3, -1.3, .17, .1), (.4, 1.2, -1.15, .19, 0), (.95, 1.0, -1.0, .24, -.05)))
    b.skin("Neck", BARK, [((0, 12.2, 1.0), 2.1, 2.0), ((0, 13.0, 2.6), 1.7, 1.6), ((0, 13.2, 4.0), 1.45, 1.35)], n=8, ref=(0, 1, 0))
    rind(b, "Neck", (0, 12.4, 1.2), (0, 13.2, 3.8), 1.8, 6, 1, .24, .4)
    with b.sides():
        for n, h, q, f, _ in b.table:
            legroot(b, n, h, q, f, 1.2, 6, 2.6, int(n))
    # Roots of the body itself that never reached the ground.
    for x, z, l in ((-1.0, 1.4, 2.6), (.9, 1.0, 2.0), (.2, -1.8, 2.4), (-1.3, -1.0, 1.8)):
        root(b, "Hips", [(x, 4.4, z), (x * 1.4, 3.6, z * 1.3), (x * 1.3, 4.0 - l * .6, z * 1.5), (x * 1.9, 4.2 - l, z * 1.4)], .42, n=5)
    arm(b, "L", True, 1.2, 9)
    arm(b, "R", False, 1.05, 0)
    # The crooked tree on the left shoulder, a broken trunk on the right one.
    bough(b, "Chest", [(-2.4, 13.4, -.4), (-3.4, 15.6, -1.0), (-2.6, 17.4, -2.0), (-3.4, 19.0, -2.6)], .82, (((1.3), (-1, .5, .3), 2.6, .34), ((2.2), (1, .6, -.3), 2.4, .3), ((.8), (.5, .6, -1), 2.4, .32)), (((-3.2, 19.4, -2.6), 1.9, 5), ((-5.6, 17.4, -.4), 1.05, 3), ((-.4, 18.8, -2.9), 1.1, 3)))
    bough(b, "Chest", [(2.4, 13.4, -.6), (3.0, 15.2, -1.4), (2.6, 16.4, -2.2)], .7, (((1.1), (1, .5, -.4), 1.8, .28),), (((4.6, 16.6, -2.0), .8, 3),))
    for x, y, z in ((-4.4, 18.2, -1.2), (-2.4, 18.2, -3.9), (-5.7, 16.6, .3), (4.5, 16.0, -1.4)):
        b.lens("Chest", "Energy", (x, y, z), (0, 0, 1), (.24, .36, .24))
    for x, y, z in ((-1.6, 12.6, -2.6), (1.2, 11.0, -3.0), (0, 13.6, -1.9)):
        at, n = b.near((x, y, z), ("Chest",))
        leaves(b, "Chest", at, .7, 3, 1, 3)
    b.channel("Chest", [(1.6, 13.0, -2.6), (.8, 11.2, -3.2), (1.0, 9.4, -3.0)], .16, on=("Chest",))
    b.channel("Chest", [(-1.0, 12.4, -3.0), (-1.4, 10.8, -3.0), (-.8, 9.2, -2.9)], .16, on=("Chest",))
    # Leaves of the collar, dark and leathery: what is left of the flower.
    with b.sides():
        for x, y, z, tx, ty, tz, w in ((1.2, 14.2, 1.6, 3.2, 15.4, 2.4, .8), (1.6, 13.4, 2.0, 4.0, 13.4, 3.6, .85), (1.4, 12.4, 2.4, 3.2, 11.2, 4.2, .75)):
            b.tuft("PetalR", (x, y, z), V((tx - x, ty - y, tz - z)), 2.6, w, LEAF, (0, .4, 1), flat=.22, bend=-.2)
    mask(b, (0, 13.4, 4.8), 1.0, 12)
    return b.fit(20.6).thrift("Skin Limb Plate", Head="Skin Limb Plate Pale Deep", Jaw="Skin Pale Accent", Chest="Skin Limb Plate Accent Light", Hips="Skin Plate", Neck="Skin Plate", Petal="Accent Light", Hand="Skin Limb Pale", Foot="Skin Limb", Leg="Skin Plate", Shin="Skin Plate", Arm="Skin Limb Plate", Claw="Skin Limb Plate")


def torn(b, joint, a, c, r, spikes, seed=2):
    """What lightning left of a trunk: a ring of splinters around a glowing hollow."""
    a, c = V(a), V(c)
    t = (c - a).normalized()
    q = t.cross(V((0, 0, 1))).normalized()
    f = q.cross(t)
    b.skin(joint, BARK, [(a - t * r * .8, r * 1.7), (a + t * r * .4, r * 1.25), (c, r * 1.05)], n=8)
    b.lens(joint, "Energy", c + t * r * .1, t, (r * .72, r * .72, r * .5), q)
    rng = random.Random(seed)
    for i in range(spikes):
        w = 2 * math.pi * i / spikes
        d = q * math.cos(w) + f * math.sin(w)
        l = r * (1.6 + 2.6 * rng.random() ** 1.4)
        b.horn(joint, [c + d * r * .85 - t * r * .7, c + d * r * .98 + t * l * .4, c + d * r * (.9 + .5 * rng.random()) + t * l], [r * .42, r * .3, 0], ["Skin", "Limb"], n=4)
    rind(b, joint, a, c, r * 1.2, 6, 2, r * .2, r * .3)


def evolved(T):
    b = Beast("Evolved", COLORS, 5)
    rig(b, (0, 8.6, -1.0), (0, 13.0, -1.2), (0, 24.2, 1.4), (0, 24.9, 4.0), (0, 23.8, 4.6), (2.4, 24.4, .6), (((5.2, 22.6, -.2), (8.2, 15.4, 1.2), (8.0, 9.4, 4.4)), ((5.0, 23.0, 0), (8.2, 16.2, 1.0), (8.4, 11.0, 4.6))),
        (("1", (2.6, 8.4, 1.4), (6.2, 10.6, 4.4), (7.9, 1.6, 8.0), 0), ("2", (2.6, 8.4, -3.4), (6.0, 11.0, -6.8), (7.6, 1.6, -10.4), .5)))
    lean = lambda y: .8 * math.sin((y - 6) * .3)
    b.skin("Hips", BARK, [((lean(5), 4.6, -1.0), 2.4, 2.3), ((lean(8), 7.4, -1.0), 4.2, 4.1), ((lean(11), 11.0, -1.2), 3.9, 3.8), ((lean(14), 14.0, -1.2), 3.6, 3.4)], n=9)
    b.skin("Chest", BARK, [((lean(12), 12.4, -1.4), 3.4, 3.2), ((lean(15), 16.0, -1.4), 4.0, 3.6), ((lean(18), 20.0, -1.0), 5.0, 4.1), ((lean(21), 23.6, -.6), 5.3, 4.0), ((0, 26.2, -.4), 3.4, 3.0)], n=9)
    rind(b, "Hips", (0, 5.6, -1.0), (.4, 13.4, -1.2), 4.0, 9, 2, .5, .8)
    rind(b, "Chest", (.4, 13.0, -1.4), (.1, 24.6, -.6), 4.6, 9, 4, .55, .95, skip=((0, 2), (1, 1), (1, 2), (0, 1), (2, 2), (2, 1), (3, 2)))
    heart(b, (.4, 16.9, 2.5), (0, 0, 1), 2.1, 4.2, ((-1.2, 1.15, -1.1, .24, 0), (-.42, 1.25, -1.25, .11, .1), (.5, 1.2, -1.2, .13, .12), (1.25, 1.1, -1.05, .26, 0)))
    b.skin("Neck", BARK, [((0, 23.6, .2), 3.2, 3.0), ((0, 24.8, 2.4), 2.6, 2.4), ((0, 25.0, 4.4), 2.2, 2.0)], n=8, ref=(0, 1, 0))
    rind(b, "Neck", (0, 23.8, .4), (0, 25.0, 4.2), 2.8, 7, 1, .42, .9)
    with b.sides():
        for n, h, q, f, _ in b.table:
            legroot(b, n, h, q, f, 1.85, 7, 3.7, int(n))
    # A skirt of roots, torn out of the ground with everything that hung on them.
    for i in range(11):
        w = i * 2 * math.pi / 11 + .2
        x, z, l = math.sin(w) * 3.4, math.cos(w) * 3.3 - 1.0, 3.4 + 1.6 * math.sin(i * 2.6)
        root(b, "Hips", [(x * .8, 7.6, z * .8), (x * 1.18, 6.2, z * 1.18), (x * 1.05, 6.0 - l * .5, z * 1.1), (x * 1.3, max(2.2, 5.8 - l), z * 1.2)], .55, n=5)
    arm(b, "L", True, 1.95, 12)
    arm(b, "R", False, 1.65, 0)
    # The old tree on the left holds up a roof of leaves. The right side was struck by lightning and never healed.
    bough(b, "Chest", [(-3.0, 24.4, -1.4), (-4.4, 28.0, -2.6), (-2.6, 31.2, -4.2), (-3.0, 33.4, -4.6)], 1.55, (((1.2), (-1, .3, .6), 4.6, .62), ((2.0), (1, .3, .2), 6.2, .6), ((.9), (.1, .5, -1), 5.2, .62), ((1.7), (-.4, .2, -1), 4.6, .5)),
          (((-3.2, 34.2, -4.6), 3.6, 6), ((-8.0, 31.6, -1.2), 2.1, 4), ((3.2, 33.6, -3.8), 2.6, 5), ((-4.2, 31.6, -9.6), 2.4, 4), ((-7.4, 32.4, -5.4), 2.0, 4)))
    torn(b, "Chest", (3.4, 24.2, -1.6), (5.2, 27.4, -3.0), 1.25, 9)
    torn(b, "Chest", (.6, 21.6, -4.6), (1.4, 24.2, -7.6), .95, 7, 5)
    torn(b, "Chest", (5.2, 21.6, -1.6), (7.2, 23.4, -2.8), .7, 6, 8)
    for x, y, z in ((-6.6, 31.0, .2), (-9.0, 29.8, -1.6), (-2.0, 31.4, -8.6), (3.6, 31.4, -2.2), (5.0, 31.8, -4.8), (.6, 32.0, -6.0), (-5.4, 29.6, -10.2), (-6.0, 30.2, -4.0), (1.4, 31.6, -1.6)):
        b.lens("Chest", "Energy", (x, y, z), (0, 0, 1), (.42, .7, .42))
        b.horn("Chest", [(x, y + .4, z), (x + .05, y + 1.2, z), (x, y + 2.4, z)], [.09, .08, .05], ["Skin", "Skin"], n=4)
    for x, y, z, r in ((-3.0, 21.4, -5.0, 1.3), (2.8, 18.0, -5.4, 1.1), (-1.0, 15.0, -5.2, 1.0)):
        at, n = b.near((x, y, z), ("Chest",))
        leaves(b, "Chest", at, r, 3, 1, 4)
    for p in (((3.0, 21.0, -4.0), (1.4, 18.4, -5.0), (1.8, 14.6, -4.6)), ((-1.4, 21.6, -5.0), (-2.4, 17.8, -4.8), (-1.2, 14.0, -4.4)), ((3.6, 22.4, 2.2), (3.2, 20.6, 2.6), (2.0, 19.6, 3.0)), ((-3.8, 22.0, 2.0), (-3.0, 20.6, 2.4), (-1.6, 19.8, 3.0)), ((2.2, 13.4, 2.0), (3.0, 11.0, 2.4), (3.6, 8.8, 1.8)), ((-1.8, 13.4, 2.0), (-2.6, 11.2, 2.4), (-3.4, 8.8, 1.8))):
        b.channel("Chest" if p[0][1] > 13.5 else "Hips", p, .32, on=("Chest", "Hips"))
    with b.sides():
        for x, y, z, tx, ty, tz, w in ((1.8, 25.6, .8, 5.0, 27.6, 2.4, 1.1), (2.4, 24.4, 1.4, 6.0, 24.2, 4.2, 1.2), (2.2, 23.0, 2.0, 4.8, 20.4, 4.8, 1.1)):
            b.tuft("PetalR", (x, y, z), V((tx - x, ty - y, tz - z)), 4.4, w, LEAF, (0, .4, 1), flat=.2, bend=-.22)
            b.channel("PetalR", [V((x, y, z)).lerp(V((tx, ty, tz)), u) + V((0, .4, .5)) for u in (.15, .5, .85)], .14, on=("PetalR",))
    mask(b, (0, 25.0, 5.4), 1.5, 16, open_=15, stubs=1.1, twist=5)
    return b.fit(35.6).thrift("Skin Limb Plate", Head="Skin Limb Plate Pale Deep", Jaw="Skin Pale Accent", Chest="Skin Limb Plate Accent Light", Hips="Skin Plate", Neck="Skin Plate", Petal="Accent Light", Hand="Skin Limb Pale", Foot="Skin Limb", Leg="Skin Plate", Shin="Skin Plate", Arm="Skin Limb Plate", Claw="Skin Limb Plate")


def hatchling(T):
    b = Beast("Hatchling", COLORS, 7)
    rig(b, (0, 1.6, 0), (0, 2.1, 0), (0, 2.8, .1), (0, 3.1, .2), (0, 3.2, .7), (.7, 2.95, .2), (((1.05, 2.7, .1), (1.6, 2.15, .4), (1.8, 1.55, .8)),) * 2,
        (("1", (.6, 1.5, .4), (1.15, 1.45, .9), (1.4, .4, 1.3), 0), ("2", (.6, 1.5, -.5), (1.1, 1.45, -1.0), (1.35, .4, -1.5), .5)))
    soft = ("Limb", "Limb", "Skin")
    b.skin("Hips", soft, [((0, .8, 0), .7, .65), ((0, 1.4, 0), 1.05, 1.0), ((0, 2.1, 0), .95, .9)], n=8)
    b.skin("Chest", soft, [((0, 1.8, 0), .92, .86), ((.03, 2.5, 0), 1.08, .98), ((0, 3.2, .1), .8, .76)], n=8)
    b.skin("Neck", soft, [((0, 2.6, .1), .75, .72), ((0, 3.4, .25), .8, .76)], n=8)
    c, n = b.near((.05, 2.5, 2), ("Chest",))
    b.core("Chest", c, (0, .05, 1), .3, .4, deep=.5, dome=.3)
    for x, k in ((-.42, .1), (.45, .11)):
        root(b, "Chest", [c + V((x, .55, -.12)), c + V((x * .85, .1, .1)), c + V((x * .9, -.5, -.08))], k, n=5, end=.7)
    # Head: a nut with its cap still on, a soft face below.
    W = lambda x, y, z: V((x * 1.1, 4.3 + y * 1.1, .5 + z * 1.02))
    b.pupskull(W, soft, "Pale", "Pale", snout=.5, wide=1.0, brow=1.0)
    cap = [[W(math.cos(a) * r * (1 + .07 * math.sin(3 * a + i)), y + .07 * math.sin(2 * a + i * 2), math.sin(a) * r * .9 - .12) for a in [2 * math.pi * k / 9 for k in range(9)]] for i, (y, r) in enumerate(((.5, 1.62), (.62, 1.82), (1.05, 1.62), (1.45, 1.05), (1.68, .4)))]
    b.rings("Head", cap, ["Back", "Skin", ("Plate", "Skin", "Skin"), ("Plate", "Plate", "Skin")], ends=("Back", "Plate"))
    root(b, "Head", [W(0, 1.55, -.1), W(.12, 1.95, -.15), W(.02, 2.3, -.25)], .2, n=6, end=.5)
    # Two leaves that show how it feels.
    for sx, l, up in ((1, 1.5, .5), (-1, 1.2, .75)):
        a = W(.02, 2.2, -.22)
        way = V((sx, up, -.12)).normalized()
        q = V((0, -.75, .66))
        P = lambda u, w, h=0: a + way * u * l + q * w * l + V((0, -.45 * u * u * l + h, 0))
        b.solid("Head", *slab([P(0, 0), P(.35, .26), P(.72, .24), P(1.1, 0), P(.72, -.24), P(.35, -.26)], V((-.02 * sx, .07, 0)), "Accent", "Accent"))
    with b.sides():
        b.pupeye("Head", W(1.02, .02, 1.12), (.55, .1, .82), .58, 1.12, lid=None)
        for n_, h, q, f, _ in b.table:
            j = "Leg" + n_ + "R", "Shin" + n_ + "R", "Foot" + n_ + "R"
            b.limb(j[0], h, q, (.5, .42), soft, front=(0, 1, 0), thews=None)
            b.limb(j[1], q, f, (.42, .34), soft, thews=None, front=(1, 0, 0))
            b.skin(j[2], soft, [((f[0], .5, f[2]), .3), ((f[0], .2, f[2]), .4), ((f[0], 0, f[2]), .4)], n=7)
            for i in range(4):
                w = math.atan2(f[0], f[2]) + math.radians(-75 + 50 * i)
                d = V((math.sin(w), 0, math.cos(w)))
                root(b, j[2], [V((f[0], .28, f[2])), V((f[0], .17, f[2])) + d * .38, V((f[0], .05, f[2])) + d * .72], .17, n=5)
        a, q, f = (V(v) for v in b.arms["R"])
        b.limb("ArmR", a, q, (.32, .28), soft, thews=None)
        b.limb("ClawR", q, f, (.28, .24), soft, thews=None)
        t = (f - q).normalized()
        b.skin("HandR", soft, [(f - t * .1, .24), (f + t * .15, .3), (f + t * .35, .2)], n=7)
        for x in (-.18, .02, .2):
            root(b, "HandR", [f + t * .25 + V((x * .7, 0, .05)), f + t * .5 + V((x * 1.3, 0, .16)), f + t * .72 + V((x * 1.6, 0, .3))], .11, n=5)
        for y, l in ((0, .95), (-.28, .8)):
            b.tuft("PetalR", (.55, 3.0 + y, .35), (1, -.15 + y, .35), l, .3, LEAF, (0, 1, .3), flat=.22, bend=-.2)
        b.gem("Head", "Energy", W(1.5, -.42, .72), (.07, .1, .12))
    b.lens("Head", "Deep", W(0, -.12, 1.42), (0, .3, 1), (.12, .07, .06))
    return b.fit(7.2).thrift("Limb", Head="Skin Limb Plate Pale Accent Deep", Jaw="Pale", Chest="Limb Skin", Petal="Accent Light", Hand="Limb Skin")


STAGES = {"Hatchling": hatchling, "Adult": adult, "Evolved": evolved}
SCALE = {"Hatchling": SMALL, "Adult": (.85, 1.22), "Evolved": LAST}
PREFIX = {"Hatchling": "RBH", "Adult": "RBA", "Evolved": "RBE"}


def clips(b, stage):
    return moves(BASE, b, b.joints["Hips"]["at"].y / 6.0, {"Walk": flatfoot} if stage == "Hatchling" else None)
