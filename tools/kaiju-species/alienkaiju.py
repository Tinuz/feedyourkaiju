# Alien, redesigned: something that learned about bodies from a distance. Its mark is the hole in its head, a ring of
# bone with teeth on the inside and a star that floats in it and looks at you.
#   Hatchling  a drop on three stout legs, one great eye, two feelers that already try to close the ring
#   Adult      a broken ring over a maw in the chest, three pillars, one arm a crusher and the other a blade
#   Evolved    the ring is closed, plates circle around it in its own field, the chest hangs open below it
# Joints and motion are those of the base model, tools/kaiju-base/bodies/alien.py.
from anatomy import *

BASE, NAME = "alien", "Alien"
COLORS = palette(Deep="070B12", Skin="1E383D", Limb="37595A", Back="142027", Plate="8A93A0", Light="6E9A8E", Pale="C9CFCB", Energy="E05CFF", Accent="7B2E9E",
                 Spark="FBE3FF", Bone="C2C6C0", Mouth="2A0B33", Iris="FFD14B")
FLESH = ("Limb", "Skin", "Back")
BONE = ("Plate", "Plate", "Skin")
PALE = ("Pale", "Plate", "Skin")
PHASE = {"L": 0, "R": 1 / 3, "B": 2 / 3}


def rig(b, hips, head, eye, jaw, tail, legs, arms, whips):
    b.joint("Hips", "Base", hips)
    b.joint("Head", "Hips", head)
    b.joint("Eye", "Head", eye)
    b.joint("Jaw", "Hips", jaw)
    b.joint("Tail", "Head", tail)
    for n, (hip, knee, tip) in legs.items():
        b.joint("Leg" + n, "Hips", hip)
        b.joint("Shin" + n, "Leg" + n, knee)
        b.joint("Foot" + n, "Shin" + n, tip)
        b.leg(n, ("Leg" + n, "Shin" + n, "Foot" + n), tip, PHASE[n])
    for (s, k), arm_, whip_ in zip(SIDES, arms, whips):
        for n, p, (x, y, z) in zip(("Arm", "Claw", "Hand"), ("Hips", "Arm" + k, "Claw" + k), arm_):
            b.joint(n + k, p, (x * s, y, z))
        for n, p, (x, y, z) in zip(("Whip", "Whip2"), ("Hips", "Whip" + k), whip_):
            b.joint(n + k, p, (x * s, y, z))
    b.limbs, b.arms, b.whips = legs, dict(zip("LR", arms)), dict(zip("LR", whips))


def feeler(b, joint, pts, r, roles=FLESH, bands=0, n=7, end=.0, glow=True):
    """A boneless limb: rings of muscle, a seam of light between them."""
    pts = [V(p) for p in pts]
    m = len(pts) - 1
    R = lambda w: r * (1 - (1 - end) * (w / m) ** 1.25)
    at = lambda w: pts[min(m - 1, int(w))].lerp(pts[min(m - 1, int(w)) + 1], w - min(m - 1, int(w)))
    b.skin(joint, roles, [(p, max(.004, R(i))) for i, p in enumerate(pts)], n=n)
    for i in range(bands):
        w = m * (i + .5) / bands * .86
        p, t = at(w), (at(w + .05) - at(w)).normalized()
        q = R(w)
        b.skin(joint, BONE, [(p - t * q * .5, q * .95), (p - t * q * .2, q * 1.32), (p + t * q * .3, q * 1.24), (p + t * q * .55, q * .9)], n=n)
        if glow:
            b.skin(joint, "Energy", [(p + t * q * .5, q * 1.02), (p + t * q * .66, q * 1.12), (p + t * q * .84, q * .98)], n=n)


def pillar(b, n, r, toes, long, spur=1.0):
    """A leg that carries a mountain: two rolls of muscle, a plate over the knee, a foot like a drill bit laid flat."""
    h, q, f = (V(p) for p in b.limbs[n])
    leg, shin, foot_ = "Leg" + n, "Shin" + n, "Foot" + n
    flat = V((f.x - h.x, 0, f.z - h.z)).normalized()
    side = V((0, 1, 0)).cross(flat)
    b.limb(leg, h, q, (r * 1.25, r), FLESH, belly=1.12, front=(0, 1, 0), thews=(.66, .6), over=.1)
    b.limb(shin, q, f, (r * .98, r * .72), FLESH, belly=1.25, at=.3, front=flat, thews=(.62, .72), over=.02)
    for s in (1, -1):
        b.muscle(shin, ("Limb", "Skin", "Back"), q + side * s * r * .5, q.lerp(f, .7) + side * s * r * .35, r * .62, .95, .35, (.5, .3), ref=flat)
    b.guard(leg, h.lerp(q, .1), q + (q - h).normalized() * r * .4, V((0, 1, 0)) + flat * .35, (r * 1.45, r * 1.2), 72, r * .22, BONE, crown=r * .2, lift=(0, r * .3))
    b.guard(shin, q - (f - q).normalized() * r * .9, q.lerp(f, .26), flat + V((0, .3, 0)), (r * .95, r * 1.3), 66, r * .26, PALE, crown=r * .3, lift=(r * .25, r * .1))
    b.guard(shin, q.lerp(f, .3), q.lerp(f, .62), flat, (r * 1.25, r * 1.0), 58, r * .2, BONE, crown=r * .18, lift=(r * .05, r * .28))
    b.guard(shin, q.lerp(f, .62), q.lerp(f, .97), flat, (r * 1.0, r * .85), 62, r * .18, BONE, crown=r * .16, lift=(r * .05, r * .3))
    b.horn(shin, [q + flat * r * .8, q + flat * r * 1.7 + V((0, r * .9, 0)), q + flat * r * (1.7 + .4 * spur) + V((0, r * (1.5 + spur), 0))], [r * .5, r * .36, 0], ["Plate", "Pale"], n=5)
    for s in (1, -1):
        b.channel(shin, [q.lerp(f, .16) + (side * s + flat * .4) * r * 1.4, q.lerp(f, .45) + (side * s + flat * .3) * r * 1.3, q.lerp(f, .85) + (side * s + flat * .3) * r], r * .17, on=(shin,))
    g = V((f.x, 0, f.z))
    b.skin(foot_, FLESH, [(f + V((0, r * .45, 0)), r * .78), (f, r * 1.05), (g + V((0, f.y * .4, 0)), r * 1.35), (g, r * 1.3)], n=9)
    for i in range(toes):
        w = math.atan2(flat.x, flat.z) + 2 * math.pi * i / toes
        d = V((math.sin(w), 0, math.cos(w)))
        k = long * (1 if i == 0 else .8)
        b.skin(foot_, FLESH, [(g + d * r * .4 + V((0, f.y * .5, 0)), r * .5), (g + d * k * .5 + V((0, r * .34, 0)), r * .52, r * .34), (g + d * k * .72 + V((0, r * .22, 0)), r * .4, r * .22)], n=6, ref=(0, 1, 0))
        b.claw(foot_, g + d * k * .6 + V((0, r * .34, 0)), d, (0, -1, 0), k * .5, r * .34, ("Pale", "Bone"))


def halo(b, joint, c, n, R, r, a0, a1, teeth, long, segs=14, swell=.3, plates=8, spikes=1.0, tips=(1, 1)):
    """The ring. Angles in degrees, 0 is the top, clockwise for who looks at it. It is thickest below."""
    c, n = V(c), V(n).normalized()
    q = V((0, 1, 0)).cross(n).normalized()
    u = n.cross(q)
    way = lambda a: u * math.cos(math.radians(a)) - q * math.sin(math.radians(a))
    thick = lambda a: r * (1 - swell * math.cos(math.radians(a)))
    closed = abs(a1 - a0) >= 359
    rows = []
    for i in range(segs + 1):
        a = lerp(a0, a1, i / segs)
        k = 1
        if not closed:
            e = min(i / segs * tips[0], (1 - i / segs) * tips[1]) * 4
            k = max(.02, min(1, .25 + e) if e > 0 else .02)
        rows.append((c + way(a) * R * (1 + .16 * (1 - k)), thick(a) * k * 1.05, thick(a) * k * 1.3))
    b.skin(joint, FLESH, rows, n=8, ref=n)
    lo, hi = (a0, a1) if closed else (lerp(a0, a1, .06), lerp(a0, a1, .94))
    for i in range(plates):
        a, z = lerp(lo, hi, i / plates), lerp(lo, hi, (i + 1.12) / plates)
        m = (a + z) / 2
        k = 1 if closed else min(1, .45 + 2.2 * min(i + .5, plates - i - .5) / plates)
        b.guard(joint, c + way(a) * R, c + way(z) * R, way(m) + n * .35, thick(m) * k * 1.1, 74, thick(m) * .24, PALE if i % 2 else BONE, crown=thick(m) * .24, lift=(0, thick(m) * .3))
        l = thick(m) * spikes * k * (1.5 + .7 * math.sin(i * 2.1))
        p = c + way(m) * (R + thick(m) * k)
        b.horn(joint, [p - way(m) * thick(m) * .3, p + way(m) * l * .55 - n * l * .3, p + way(m) * l * .9 - n * l * 1.0], [thick(m) * .42 * k, thick(m) * .28 * k, 0], ["Plate", "Pale"], n=5)
    for i in range(teeth):
        a = lerp(lo, hi, (i + .5) / teeth)
        k = 1 if closed else min(1, .4 + 2.4 * min(i + .5, teeth - i - .5) / teeth)
        p = c + way(a) * (R - thick(a) * k * .8) + n * thick(a) * .3
        b.fang(joint, p, (-way(a) + n * .35), long * k * (1.25 if i % 2 else .8), long * .2, "Pale")
    # The seam of light on the inside of the ring.
    pts = [c + way(a) * (R - thick(a) * .7) + n * thick(a) * .95 for a in [lerp(lo, hi, i / 12) for i in range(13)]]
    b.channel(joint, pts, r * .2, on=(joint,))
    return way


def star(b, c, n, r, shards, R, arc=30):
    """The eye that floats: a burning stone, split from top to bottom, and the pieces of its own shell in orbit."""
    c, n = V(c), V(n).normalized()
    q = V((0, 1, 0)).cross(n).normalized()
    u = n.cross(q)
    P = lambda x, y, z: c + (q * x + u * y + n * z) * r
    rows = []
    for z, k in ((-.95, .3), (-.55, .85), (0, 1.0), (.5, .84), (.86, .46)):
        rows.append([P(math.cos(a) * k, math.sin(a) * k * 1.08, z) for a in [2 * math.pi * (i + .5) / 8 for i in range(8)]])
    b.rings("Eye", rows, ["Accent", "Accent", "Energy", "Energy"], ends=("Accent", "Spark"))
    b.lens("Eye", "Deep", P(0, 0, .8), n, (r * .2, r * .82, r * .34), u)
    # Half a shell, broken open in front.
    for sx in (1, -1):
        for y0, y1 in ((.1, .95), (-.95, -.12)) if sx > 0 else ((-.75, .8),):
            ring = [P(sx * x, y, z) for x, y, z in ((1.02, y0, .5), (1.22, y0, -.15), (1.1, y0 * .9, -.8), (.8, y1 * 1.12, -.7), (.75, y1 * 1.2, -.1), (.72, y1 * 1.02, .55))]
            b.solid("Eye", *slab(ring, q * sx * r * .17 + u * (y0 + y1) * r * .05, "Plate", PALE))
    for i, (a, w) in enumerate(shards):
        A = lambda x: math.radians(a + w * x)
        D = lambda x: u * math.cos(A(x)) - q * math.sin(A(x))
        b.solid("Eye", *slab([c + D(-.5) * R, c + D(-.2) * R * 1.1, c + D(.3) * R * 1.14, c + D(.55) * R, c + D(.2) * R * .9, c + D(-.25) * R * .92], n * r * .17, "Plate", PALE))
        # The field that holds them: a thin bow of light from piece to piece.
        nxt = shards[(i + 1) % len(shards)]
        a1 = a + .5 * w
        a2 = nxt[0] - .5 * nxt[1] + (360 if nxt[0] < a else 0)
        if 0 < a2 - a1 < 100:
            b.skin("Eye", "Energy", [(c + (u * math.cos(math.radians(x)) - q * math.sin(math.radians(x))) * R, r * .055) for x in [lerp(a1 - 3, a2 + 3, k / 4) for k in range(5)]], n=4, ref=n)


def maw(b, c, n, w, h, teeth, long, drop):
    """A mouth where no mouth should be: across the chest, lips of plate, a jaw that falls out of it."""
    c, n = V(c), V(n).normalized()
    q = V((0, 1, 0)).cross(n).normalized()
    u = n.cross(q)
    P = lambda x, y, z: c + q * x * w + u * y * h + n * z * w
    b.rings("Hips", [[P(x * k, y * k, z) for x, y in ((-1, .1), (-.6, .7), (0, .9), (.6, .7), (1, .1), (.5, -.9), (-.5, -.9))] for z, k in ((-.7, .7), (.12, 1.0))], "Mouth")
    for i in range(teeth):
        x = lerp(-.88, .88, i / (teeth - 1))
        b.fang("Hips", P(x, .82 - .55 * abs(x) ** 1.6, .2), -u + n * .35 - q * x * .3, long * (1.3 if i % 2 else .8) * (1.15 - .4 * abs(x)), long * .2, "Pale")
    for sx in (1, -1):
        b.solid("Hips", *slab([P(sx * .02, .95, .2), P(sx * .7, .78, .16), P(sx * 1.2, .1, -.05), P(sx * 1.5, .5, -.3), P(sx * .95, 1.45, -.1), P(sx * .05, 1.6, .1)], (n + u * .3) * w * .16, "Plate", BONE))
    D = lambda x, y, z: P(x, y - drop, z)
    for sx in (1, -1):
        b.solid("Jaw", *slab([D(sx * .04, -.35, .55), D(sx * .62, .0, .3), D(sx * 1.05, .35, -.1), D(sx * 1.1, -.3, -.3), D(sx * .6, -1.05, .05), D(sx * .04, -1.45, .35)], (n * .8 - u * .4) * w * .2, "Plate", PALE))
        for x, z in ((.18, .5), (.5, .32), (.82, .1)):
            b.fang("Jaw", D(sx * x, -.32 + x * .55, z), u + n * .2, long * (1.2 - .4 * x), long * .19, "Pale")
    b.rings("Jaw", [[D(x * k, y * k - .1, z) for x, y in ((-1, .3), (0, -.2), (1, .3), (.6, -.7), (0, -1.1), (-.6, -.7))] for z, k in ((-.6, .9), (.28, .85))], ["Skin"], ends=("Skin", "Mouth"))


def crusher(b, k, r):
    """The heavy arm: a trunk of muscle, three plates that close around a lamp."""
    a, q, f = (V((x * (1 if k == "R" else -1), y, z)) for x, y, z in b.arms[k])
    b.limb("Arm" + k, a, q, (r * 1.25, r), FLESH, belly=1.2, thews=(.7, .66), over=.12)
    b.limb("Claw" + k, q, f, (r, r * 1.1), FLESH, belly=1.25, at=.55, thews=(.7, .66))
    s = 1 if k == "R" else -1
    b.shingles("Arm" + k, [(a - (q - a) * .15, r * 1.5), (q, r * 1.1)], 3, (s, .5, 0), 72, r * .24, r * .34, roles=BONE)
    b.shingles("Claw" + k, [(q, r * 1.15), (f, r * 1.25)], 3, (s, .4, .3), 70, r * .24, r * .34, roles=PALE)
    b.channel("Claw" + k, [q.lerp(f, u) + V((s * r * .5, r * .3, r * 1.4)) for u in (.1, .5, .92)], r * .17, on=("Claw" + k,))
    t = (f - q).normalized()
    e = t.cross(V((0, 0, 1)) if abs(t.z) < .9 else V((0, 1, 0))).normalized()
    g = t.cross(e)
    b.skin("Hand" + k, FLESH, [(f - t * r * .5, r * 1.05), (f + t * r * .4, r * 1.45), (f + t * r * 1.0, r * 1.2)], n=9)
    b.lens("Hand" + k, "Energy", f + t * r * 1.0, t, (r * .75, r * .75, r * .7), e)
    for i in range(3):
        w = 2 * math.pi * i / 3 + .5
        d = e * math.cos(w) + g * math.sin(w)
        base = f + t * r * .5 + d * r * 1.1
        b.skin("Hand" + k, FLESH, [(base - t * r * .4, r * .55), (base + t * r * .8 + d * r * .75, r * .6), (base + t * r * 1.8 + d * r * .75, r * .42)], n=6, ref=d)
        b.guard("Hand" + k, base - t * r * .4 + d * r * .1, base + t * r * 1.7 + d * r * .8, d, r * .62, 74, r * .2, PALE, crown=r * .2, lift=(0, r * .15))
        b.claw("Hand" + k, base + t * r * 1.5 + d * r * .8, (t - d * .25).normalized(), -d, r * 1.9, r * .42, ("Pale", "Bone"))


def blade(b, k, r, long):
    """The other arm never grew a hand. It grew an edge."""
    s = 1 if k == "R" else -1
    a, q, f = (V((x * s, y, z)) for x, y, z in b.arms[k])
    b.limb("Arm" + k, a, q, (r * 1.2, r * .9), FLESH, belly=1.15, thews=(.68, .62), over=.12)
    b.limb("Claw" + k, q, f, (r * .9, r * .75), FLESH, belly=1.25, at=.3, thews=(.68, .62))
    b.shingles("Arm" + k, [(a - (q - a) * .15, r * 1.4), (q, r * 1.0)], 3, (s, .5, 0), 70, r * .22, r * .3, roles=PALE)
    b.shingles("Claw" + k, [(q, r * 1.05), (f, r * .85)], 2, (s, .4, .3), 66, r * .2, r * .3, roles=BONE)
    b.channel("Claw" + k, [q.lerp(f, w) + V((-s * r * .4, r * .4, r * 1.3)) for w in (.1, .5, .9)], r * .17, on=("Claw" + k,))
    t = (f - q).normalized()
    d = (V((0, -.5, 1)).normalized() + t * .4).normalized()
    u = (V((0, 1, 0)) - d * d.y).normalized()
    b.skin("Hand" + k, FLESH, [(f - t * r * .4, r * .8), (f + d * r * .5, r * 1.1), (f + d * r * 1.5, r * .7)], n=8, ref=u)
    P = lambda x, y: f + d * x * long + u * y * long
    edge = [P(-.12, .12), P(.05, .24), P(.35, .27), P(.7, .17), P(1.05, -.12), P(.66, -.06), P(.36, -.02), P(.12, -.14), P(-.06, -.1)]
    b.solid("Hand" + k, *slab(edge, V((s * r * .34, 0, 0)), "Pale", PALE))
    b.solid("Hand" + k, *slab([f + (p - f) * .82 + V((s * r * .24, 0, 0)) + u * long * .035 for p in edge], V((s * r * .3, 0, 0)), "Plate", BONE))
    b.channel("Hand" + k, [P(x, y) + V((s * r * 1.5, 0, 0)) for x, y in ((.1, .1), (.38, .14), (.68, .06))], r * .17, on=("Hand" + k,))
    b.horn("Hand" + k, [P(-.02, .16), P(-.16, .34), P(-.2, .56)], [r * .42, r * .3, 0], ["Plate", "Pale"], n=5)


def adult(T):
    b = Beast("Adult", COLORS, 19)
    rig(b, (0, 10.6, -.4), (0, 13.2, .4), (0, 17.2, 2.2), (0, 11.0, 2.6), (0, 14.2, -1.6),
        {"L": ((-2.5, 10.4, .6), (-5.6, 11.4, 2.8), (-6.9, 1.1, 4.4)), "R": ((2.5, 10.4, .6), (5.6, 11.4, 2.8), (6.9, 1.1, 4.4)), "B": ((0, 10.4, -2.4), (0, 11.8, -5.8), (0, 1.1, -8.0))},
        (((3.0, 13.2, 1.0), (5.6, 10.6, 4.0), (5.0, 6.8, 6.2)), ((2.8, 13.0, 1.2), (4.9, 10.2, 4.0), (4.4, 7.2, 6.0))), (((1.6, 10.4, -2.0), (3.0, 7.4, -3.6)),) * 2)
    b.trunk("Hips", [((0, 11.0, -3.6), (0, 1, 0), [(0, 1.3), (1.0, .9), (1.4, 0), (1.0, -.9), (0, -1.2)]), ((0, 11.0, -1.8), (0, 1, 0), [(0, 2.4), (2.0, 1.8), (2.7, 0), (1.9, -1.7), (0, -2.1)]), ((0, 11.4, .4), (0, 1, 0), [(0, 3.1), (2.3, 2.3), (3.2, .2), (2.3, -1.9), (0, -2.7)]), ((0, 11.5, 2.2), (0, 1, .1), [(0, 2.6), (1.9, 2.0), (2.6, .2), (1.9, -1.8), (0, -2.6)]), ((0, 11.4, 3.2), (0, 1, .2), [(0, 1.7), (1.3, 1.3), (1.8, .1), (1.2, -1.4), (0, -1.9)])], FLESH)
    for x, y, z in ((2.3, 10.8, .6), (-2.3, 10.8, .6), (0, 11.0, -2.5)):
        b.skin("Hips", FLESH, [((x * .5, y + .5, z * .5), 1.5), ((x, y, z), 1.75), ((x * 1.35, y + .2, z * 1.35), 1.3)], n=8)
    maw(b, (0, 11.5, 3.0), (0, -.05, 1), 1.6, 1.15, 7, 1.0, .75)
    # Two roots that carry the ring, not equal.
    for s, r in ((-1, 1.35), (1, 1.05)):
        b.skin("Head", FLESH, [((s * 1.0, 12.4, -.4), r * 1.35), ((s * 1.75, 13.8, -.1), r * 1.1), ((s * 1.9, 15.2, .6), r)], n=8)
        b.guard("Head", (s * 1.5, 12.8, -.4), (s * 2.0, 15.4, .5), (s, 0, -.4), r * 1.15, 76, .26, BONE, crown=.24, lift=(0, .3))
    c, n = (0, 17.4, 1.4), (.1, .05, 1)
    halo(b, "Head", c, n, 3.3, .98, 38, 338, 15, 1.05, segs=16, plates=9, spikes=1.0, tips=(1.4, .8))
    star(b, (0, 17.3, 1.7), n, 1.22, (), 0)
    # Small hunting eyes in the bone below, three on one side and one on the other.
    for x, y, r in ((-1.7, 14.45, .4), (-2.5, 15.1, .3), (-.95, 14.1, .26), (1.9, 14.5, .42)):
        p, m = b.near((x, y, 4.2), ("Head",))
        b.slit("Head", p + V((0, 0, .1)), (x * .12, 0, 1), r, (.3 if x < 0 else -.3, 1, 0))
    # The mantle: what hangs behind the ring, longer on the left.
    b.skin("Tail", FLESH, [((0, 13.4, -.4), 1.9, 1.7), ((-.2, 14.8, -2.6), 1.6, 1.4), ((-.6, 15.0, -5.2), 1.05, .9), ((-.4, 14.0, -7.6), .6, .55), ((-.1, 12.8, -9.6), .02)], n=8, ref=(0, 1, 0))
    b.shingles("Tail", [((0, 14.6, -1.2), 1.7), ((-.4, 15.8, -4.0), 1.3), ((-.5, 14.8, -7.0), .8)], 5, (0, 1, 0), 74, .28, .45, roles=PALE)
    for x, y, z, l in ((-.4, 15.8, -2.6, 2.0), (-.7, 15.9, -4.4, 1.7), (-.6, 15.2, -6.2, 1.2)):
        b.horn("Tail", [(x, y, z), (x - .3, y + l * .6, z - l * .5), (x - .4, y + l, z - l * 1.3)], [.42, .3, 0], ["Plate", "Pale"], n=5)
    for s in (1, -1):
        b.lights("Tail", [(s * 1.6 - .1, 14.2, -1.8), (s * 1.3 - .5, 14.6, -4.6), (s * .7 - .3, 13.6, -7.4)], 6, .3)
    b.shingles("Hips", [((0, 13.4, -.4), 2.6), ((0, 11.4, -3.6), 1.4)], 3, (0, 1, -.4), 76, .3, .45, roles=BONE)
    for n_, r in (("L", 1.5), ("R", 1.35), ("B", 1.55)):
        pillar(b, n_, r, 5, 2.5)
    crusher(b, "L", 1.0)
    blade(b, "R", .85, 5.0)
    for s, k in SIDES:
        (x0, y0, z0), (x1, y1, z1) = b.whips[k]
        feeler(b, "Whip" + k, [(x0 * s, y0, z0), (x0 * s * 1.5, y0 - 1.4, z0 - 1.0), (x1 * s, y1, z1)], .72, bands=2, end=.75)
        feeler(b, "Whip2" + k, [(x1 * s, y1 + .1, z1), (x1 * s * 1.2, y1 - 1.6, z1 - 1.4), (x1 * s * 1.0, y1 - 2.6, z1 - 3.2), (x1 * s * 1.1, y1 - 2.2, z1 - 4.8)], .56, bands=3, end=.1)
    for x, l in ((-.95, 1.7), (-.3, 2.3), (.35, 1.9), (.9, 1.4)):
        feeler(b, "Jaw", [(x, 9.6, 3.3), (x * 1.2, 9.6 - l * .5, 3.9), (x * 1.1, 9.6 - l, 3.7), (x * 1.3, 9.2 - l, 4.3)], .24, n=5)
    return b.fit(21.4).thrift("Skin Plate Limb", Head="Skin Plate Limb Pale", Hand="Skin Plate Pale", Foot="Skin Limb Pale", Leg="Skin Plate", Arm="Skin Plate", Claw="Skin Plate", Whip="Skin", Whip2="Skin", Jaw="Skin Pale", Eye="Plate Accent Deep", Tail="Skin Plate Pale")


def evolved(T):
    b = Beast("Evolved", COLORS, 23)
    rig(b, (0, 13.4, -1.4), (0, 17.6, -.6), (0, 24.6, 1.6), (0, 14.6, 3.2), (0, 19.0, -3.6),
        {"L": ((-3.4, 13.0, .4), (-7.6, 15.4, 3.8), (-8.7, 1.6, 6.4)), "R": ((3.4, 13.0, .4), (7.6, 15.4, 3.8), (8.7, 1.6, 6.4)), "B": ((0, 13.0, -4.0), (0, 16.0, -8.8), (0, 1.6, -11.6))},
        (((4.4, 18.6, .8), (8.2, 15.4, 4.6), (7.0, 9.6, 8.0)), ((4.2, 18.4, 1.0), (7.0, 14.6, 4.8), (6.4, 10.4, 7.6))), (((2.4, 13.2, -3.0), (4.6, 9.6, -5.6)),) * 2)
    b.trunk("Hips", [((0, 13.4, -5.4), (0, 1, 0), [(0, 1.9), (1.4, 1.3), (2.0, 0), (1.4, -1.2), (0, -1.6)]), ((0, 13.6, -3.0), (0, 1, 0), [(0, 3.6), (2.8, 2.6), (3.7, 0), (2.6, -2.3), (0, -2.8)]), ((0, 14.8, 0), (0, 1, 0), [(0, 5.0), (3.4, 4.0), (4.5, .6), (2.9, -2.9), (0, -4.2)]), ((0, 15.4, 2.4), (0, 1, .1), [(0, 4.4), (3.2, 3.5), (4.0, .5), (2.4, -3.2), (0, -4.6)]), ((0, 15.4, 3.8), (0, 1, .2), [(0, 3.2), (2.4, 2.5), (3.0, .3), (1.7, -2.6), (0, -3.7)])], FLESH)
    for x, y, z in ((3.2, 13.6, .6), (-3.2, 13.6, .6), (0, 13.8, -4.0)):
        b.skin("Hips", FLESH, [((x * .5, y + .8, z * .5), 2.2), ((x, y, z), 2.6), ((x * 1.4, y + .6, z * 1.4), 1.9)], n=8)
    maw(b, (0, 15.3, 3.7), (0, -.05, 1), 2.7, 2.5, 9, 1.8, .55)
    b.core("Hips", (0, 14.9, 3.9), (0, 0, 1), 1.1, 1.5, deep=.5, dome=.3)
    for s, r in ((-1, 2.1), (1, 1.7)):
        b.skin("Head", FLESH, [((s * 1.7, 16.6, -1.8), r * 1.35), ((s * 3.3, 18.6, -1.4), r * 1.15), ((s * 3.5, 21.0, -.2), r)], n=8)
        b.shingles("Head", [((s * 2.4, 16.8, -2.0), r * 1.3), ((s * 3.6, 21.4, -.4), r * 1.05)], 3, (s, 0, -.5), 78, .4, .8, roles=BONE)
    c, n = (0, 24.6, .8), (.06, .02, 1)
    halo(b, "Head", c, n, 4.9, 1.4, 0, 360, 22, 1.75, segs=22, plates=13, spikes=.9)
    star(b, (0, 24.6, 1.2), n, 1.8, ((20, 34), (74, 26), (128, 20), (232, 24), (290, 38), (338, 18)), 7.9)
    for x, y, r in ((-2.4, 19.4, .62), (-3.7, 20.3, .46), (-1.2, 19.0, .4), (-4.6, 21.6, .34), (2.7, 19.5, .64), (3.9, 20.7, .4)):
        p, m = b.near((x, y, 5.0), ("Head",))
        b.slit("Head", p + V((0, 0, .15)), (x * .08, 0, 1), r, (.3 if x < 0 else -.3, 1, 0))
    b.skin("Tail", FLESH, [((0, 17.6, -2.0), 3.0, 2.7), ((-.4, 20.0, -5.4), 2.5, 2.2), ((-1.0, 20.4, -9.4), 1.7, 1.5), ((-.6, 18.6, -13.4), 1.0, .9), ((0, 16.0, -16.6), .03)], n=8, ref=(0, 1, 0))
    b.shingles("Tail", [((0, 19.8, -3.4), 2.7), ((-.7, 21.8, -7.4), 2.1), ((-.8, 20.0, -12.2), 1.2)], 7, (0, 1, 0), 76, .42, .85, roles=PALE)
    for x, y, z, l in ((-.4, 21.6, -4.8, 3.4), (-.9, 22.2, -7.2, 4.0), (-1.1, 21.8, -9.6, 3.2), (-.9, 20.4, -12.0, 2.2)):
        for sx, k in ((-1, 1), (1, .62)):
            b.horn("Tail", [(x + sx * .5, y - .4, z), (x + sx * l * .35, y + l * .5, z - l * .4), (x + sx * l * .45, y + l * .95 * k, z - l * 1.1)], [.62 * k, .44 * k, 0], ["Plate", "Pale"], n=5)
    for s in (1, -1):
        b.lights("Tail", [(s * 2.6 - .2, 18.8, -3.6), (s * 2.1 - .8, 19.8, -8.4), (s * 1.1 - .4, 17.8, -13.0)], 9, .46)
    b.shingles("Hips", [((0, 18.6, -1.4), 4.2), ((0, 14.4, -5.6), 2.1)], 4, (0, .8, -.6), 78, .45, .9, roles=BONE)
    for n_, r in (("L", 2.05), ("R", 1.85), ("B", 2.1)):
        pillar(b, n_, r, 5, 3.7, spur=2.2)
    crusher(b, "L", 1.65)
    blade(b, "R", 1.3, 9.0)
    for s, k in SIDES:
        (x0, y0, z0), (x1, y1, z1) = b.whips[k]
        feeler(b, "Whip" + k, [(x0 * s, y0, z0), (x0 * s * 1.5, y0 - 1.6, z0 - 1.6), (x1 * s, y1, z1)], 1.1, bands=2, end=.75)
        feeler(b, "Whip2" + k, [(x1 * s, y1 + .1, z1), (x1 * s * 1.2, y1 - 1.6, z1 - 2.4), (x1 * s * 1.0, y1 - 1.8, z1 - 5.0), (x1 * s * 1.15, y1 - .4, z1 - 7.0)], .86, bands=4, end=.1)
    for x, l in ((-2.0, 2.8), (-1.2, 4.2), (-.4, 3.2), (.5, 4.6), (1.3, 3.4), (2.0, 2.6)):
        feeler(b, "Jaw", [(x, 11.8, 4.0), (x * 1.15, 11.8 - l * .5, 5.0), (x * 1.05, 11.8 - l, 4.6), (x * 1.3, 11.2 - l, 5.6)], .4, n=5)
    return b.fit(34.4).thrift("Skin Plate Limb", Head="Skin Plate Limb Pale", Hand="Skin Plate Pale", Foot="Skin Limb Pale", Leg="Skin Plate", Arm="Skin Plate", Claw="Skin Plate", Whip="Skin", Whip2="Skin", Jaw="Skin Pale", Eye="Plate Accent Deep", Tail="Skin Plate Pale")


def hatchling(T):
    b = Beast("Hatchling", COLORS, 5)
    rig(b, (0, 2.1, 0), (0, 2.8, 0), (0, 3.9, 1.0), (0, 2.5, .9), (0, 5.0, -.7),
        {"L": ((-.75, 2.0, .3), (-1.35, 1.7, .7), (-1.5, .45, 1.0)), "R": ((.75, 2.0, .3), (1.35, 1.7, .7), (1.5, .45, 1.0)), "B": ((0, 2.0, -.7), (0, 1.75, -1.4), (0, .45, -1.8))},
        (((1.0, 2.6, .5), (1.55, 2.0, .9), (1.6, 1.4, 1.4)),) * 2, (((.6, 2.2, -.7), (1.0, 1.6, -1.2)),) * 2)
    soft = ("Light", "Limb", "Skin")
    b.skin("Hips", soft, [((0, 1.2, 0), .7), ((0, 1.7, 0), 1.2), ((0, 2.4, 0), 1.3), ((0, 3.0, 0), 1.0)], n=9)
    b.skin("Head", soft, [((0, 2.4, .05), 1.35, 1.3), ((0, 3.1, .1), 1.85, 1.7), ((0, 3.9, .1), 1.98, 1.78), ((0, 4.8, -.1), 1.6, 1.5), ((0, 5.4, -.4), .95, .95)], n=10)
    b.skin("Tail", soft, [((0, 5.1, -.3), 1.1, 1.05), ((0, 5.7, -1.0), .62, .6), ((.1, 5.7, -1.8), .3), ((.3, 5.3, -2.2), .02)], n=8, ref=(0, .5, 1))
    # A small smile and a soft chin under it, no lips.
    smile = [b.near((x, y, 1.55), ("Head",)) for x, y in ((-.5, 2.8), (-.28, 2.62), (0, 2.55), (.28, 2.62), (.5, 2.8))]
    b.skin("Head", "Light", [(p + n * .02, r) for (p, n), r in zip(smile, (.03, .06, .07, .06, .03))], n=5, ref=(0, 0, 1))
    b.pupeye("Eye", V((0, 4.05, 1.72)), (0, .06, 1), 1.0, 1.06, lid=None, slitted=.62, iris="Energy")
    b.loft("Jaw", lambda x, y, z: V((x * .8, 2.5 + y, .95 + z)), [(-.4, [(0, -.06), (.5, -.04), (.45, -.24), (0, -.3)]), (.3, [(0, -.1), (.4, -.07), (.34, -.22), (0, -.27)]), (.44, [(0, -.13), (.2, -.11), (.17, -.19), (0, -.22)])], ["Limb", "Limb", "Skin"], ends=("Skin", "Limb"))
    # Two more eyes, small and at the wrong height: it is not from here.
    b.lens("Head", "Deep", (-1.52, 3.2, 1.1), (-.8, 0, .7), (.27, .3, .14))
    b.lens("Head", "Iris", (-1.52, 3.2, 1.1), (-.8, 0, .7), (.18, .2, .14), push=.06)
    b.lens("Head", "Deep", (1.62, 3.7, .92), (.85, .1, .6), (.24, .27, .14))
    b.lens("Head", "Iris", (1.62, 3.7, .92), (.85, .1, .6), (.16, .18, .14), push=.06)
    # The ring that is still to come: two soft horns with a spark between their tips.
    for s, l in ((-1, 1.0), (1, .84)):
        b.skin("Head", soft, [((s * .75, 5.0, .1), .4), ((s * 1.15, 5.7, .2), .3), ((s * 1.05, 6.35 * (1 if s < 0 else .985), .3), .2), ((s * .55, 6.8 * (1 if s < 0 else .97), .35), .06)], n=7)
        b.skin("Head", "Energy", [((s * 1.13, 5.62, .2), .3), ((s * 1.16, 5.76, .2), .35), ((s * 1.15, 5.9, .22), .28)], n=7)
    b.lens("Head", "Energy", (0, 6.65, .35), (0, 0, 1), (.24, .3, .24))
    for s in (1, -1):
        b.lights("Head", [(s * 1.8, 4.6, -.4), (s * 2.0, 3.8, -.9), (s * 1.8, 3.0, -.9)], 3, .2)
    for n_, (h, q, f) in b.limbs.items():
        h, q, f = V(h), V(q), V(f)
        flat = V((f.x - h.x, 0, f.z - h.z)).normalized()
        b.limb("Leg" + n_, h, q, (.66, .55), soft, thews=None, front=(0, 1, 0), over=.12)
        b.limb("Shin" + n_, q, f, (.56, .46), soft, thews=None, front=flat)
        g = V((f.x, 0, f.z))
        b.skin("Foot" + n_, soft, [(f + V((0, .15, 0)), .45), (g + V((0, .2, 0)), .6), (g, .58)], n=8)
        for w in (-.8, 0, .8):
            d = Matrix.Rotation(w, 3, "Y") @ flat
            b.skin("Foot" + n_, "Pale", [(g + d * .4 + V((0, .16, 0)), .17), (g + d * .66 + V((0, .12, 0)), .16), (g + d * .8 + V((0, .08, 0)), .06)], n=6)
    for s, k in SIDES:
        a, q, f = (V((x * s, y, z)) for x, y, z in b.arms[k])
        b.skin("Arm" + k, soft, [(a - (q - a) * .3, .36), (q, .3)], n=7)
        b.skin("Claw" + k, soft, [(q - (f - q) * .15, .3), (f, .27)], n=7)
        b.skin("Hand" + k, soft, [(f - (f - q) * .2, .26), (f + V((0, -.05, .2)), .36), (f + V((0, .02, .5)), .3), (f + V((0, .06, .66)), .12)], n=8)
        b.lens("Hand" + k, "Energy", f + V((0, .3, .32)), (0, 1, .1), (.14, .16, .1), (0, 0, 1))
        (x0, y0, z0), (x1, y1, z1) = b.whips[k]
        b.skin("Whip" + k, soft, [((x0 * s, y0, z0), .3), ((x1 * s, y1, z1), .22)], n=6)
        b.skin("Whip2" + k, soft, [((x1 * s, y1, z1), .22), ((x1 * s * 1.2, y1 - .5, z1 - .5), .16), ((x1 * s * 1.1, y1 - .5, z1 - 1.0), .02)], n=6)
    return b.fit(6.9).thrift("Limb", Head="Skin Limb Light Pale Deep", Hips="Limb Light", Jaw="Limb", Foot="Limb Pale", Tail="Light", Eye="Deep Limb")


STAGES = {"Hatchling": hatchling, "Adult": adult, "Evolved": evolved}
SCALE = {"Hatchling": SMALL, "Adult": (.85, 1.22), "Evolved": LAST}
PREFIX = {"Hatchling": "RLH", "Adult": "RLA", "Evolved": "RLE"}


def clips(b, stage):
    return moves(BASE, b, b.joints["Hips"]["at"].y / 12.6, {"Walk": flatfoot} if stage == "Hatchling" else None)
