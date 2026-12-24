# Biomechanical, redesigned: a beast and a machine that can no longer be told apart. Its mark is the face, half bone
# and half steel, between two cannons that grow out of its shoulders.
#   Hatchling  a pup in a helmet that is too large, one eye alive and one eye a lens
#   Adult      ropes of muscle under gun metal, hubs for joints, a reactor between its ribs
#   Evolved    a siege engine that breathes: barrels as long as its back, a chest that opens, a chimney for every rib
# Joints and motion are those of the base model, tools/kaiju-base/bodies/biomechanical.py.
from anatomy import *

BASE, NAME = "biomechanical", "Biomechanical"
COLORS = palette(Deep="080A0E", Skin="35242C", Limb="573B40", Back="171C23", Plate="4E5A66", Light="87939C", Pale="C6BCA6", Energy="2F7DFF", Accent="A5683A",
                 Spark="DCEBFF", Bone="D9CEB4", Mouth="1D0E16", Iris="FFB338")
FIBER = ("Limb", "Skin", "Skin")
STEEL = ("Plate", "Plate", "Back")
BRIGHT = ("Light", "Plate", "Back")
KEEP = ("Bone", "Pale", "Skin")
HULL = ((0, -.8), (0, .8), (.62, 1), (.9, .7), (1.04, .15), (1.04, -.15), (.9, -.7), (.62, -1))      # cut like a tank


LIFT = 27      # how far the cannons of Evolved point up, so that the face stays free


def rig(b, hips, chest, head, jaw, tail, tail2, arm, claw, cannon, leg, shin, foot_):
    for n, p, at in (("Hips", "Base", hips), ("Chest", "Hips", chest), ("Head", "Chest", head), ("Jaw", "Head", jaw), ("Tail", "Hips", tail), ("Tail2", "Tail", tail2)):
        b.joint(n, p, at)
    for n, p, at in (("Arm", "Chest", arm), ("Claw", "Arm", claw), ("Cannon", "Chest", cannon), ("Leg", "Hips", leg), ("Shin", "Leg", shin), ("Foot", "Shin", foot_)):
        b.pair(n, p, at)
    for s, k in SIDES:
        b.leg(k, ("Leg" + k, "Shin" + k, "Foot" + k), (foot_[0] * s, foot_[1], foot_[2]), 0 if s < 0 else .5)


def ropes(b, joint, a, c, r, count=6, thick=.42, twist=.5, front=(0, 0, 1), start=0):
    """Muscle as cables: strands that wind around the bone and swell between their tendons."""
    a, c = V(a), V(c)
    t = (c - a).normalized()
    f = V(front) - t * V(front).dot(t)
    f = f.normalized()
    q = t.cross(f)
    r0, r1 = r if isinstance(r, (tuple, list)) else (r, r)
    b.skin(joint, "Skin", [(a - t * r0 * .1, r0 * .78), (a.lerp(c, .4), max(r0, r1) * .9), (c + t * r1 * .1, r1 * .78)], n=7, ref=f)
    for i in range(count):
        w = 2 * math.pi * i / count + start
        at = lambda u, k: a.lerp(c, u) + (f * math.cos(w + twist * u) + q * math.sin(w + twist * u)) * lerp(r0, r1, u) * k
        th = thick * (r0 + r1) / 2 * (1.12 if i % 2 else .9)
        b.skin(joint, FIBER, [(at(-.02, .55), th * .5), (at(.2, .74), th * .95), (at(.45, .82), th * 1.12), (at(.75, .74), th * .8), (at(1.02, .5), th * .4)], n=6, ref=f)


def hub(b, joint, c, axis, r, w, glow=True):
    """A joint you can see: a drum in a fork, with the light of the axle in the middle of it."""
    c, axis = V(c), V(axis).normalized()
    ref = (0, 1, 0) if abs(axis.y) < .8 else (0, 0, 1)
    b.skin(joint, "Back", [(c - axis * w, r * .92), (c + axis * w, r * .92)], n=10, ref=ref)
    for s in (1, -1):
        e = c + axis * s * w
        b.skin(joint, "Plate", [(e - axis * s * r * .06, r * 1.12), (e + axis * s * r * .2, r * 1.12), (e + axis * s * r * .36, r * .82)], n=10, ref=ref)
        if glow:
            b.lens(joint, "Energy", e + axis * s * r * .34, axis * s, (r * .44, r * .44, r * .16), ref)


def ram(b, joint, a, c, r):
    """A piston that lies in the muscle: sleeve, rod, and an eye at both ends."""
    a, c = V(a), V(c)
    b.skin(joint, "Back", [(a, r * 1.0), (a.lerp(c, .55), r * 1.0)], n=8)
    b.skin(joint, "Plate", [(a.lerp(c, .46), r * 1.22), (a.lerp(c, .58), r * 1.22)], n=8)
    b.skin(joint, "Accent", [(a.lerp(c, .5), r * .62), (c, r * .62)], n=8)
    for p in (a, c):
        b.skin(joint, "Back", [(p - (c - a).normalized() * r * .9, r * .7), (p, r * 1.3), (p + (c - a).normalized() * r * .9, r * .7)], n=8)


def leg(b, r, toes, long):
    """Right side, inside sides()."""
    h, q, f = (b.joints[n + "R"]["at"] for n in ("Leg", "Shin", "Foot"))
    ropes(b, "LegR", h, q, (r * 1.45, r * 1.0), 7, front=(0, .4, 1))
    b.shingles("LegR", [(h.lerp(q, -.12), r * 1.7), (q, r * 1.25)], 3, (.75, .3, .7), 78, r * .24, r * .42, roles=STEEL, rim="Plate", form=HULL, long=1.25)
    b.guard("LegR", h.lerp(q, .05), q.lerp(h, .1), (-.2, -.2, -1), (r * 1.5, r * 1.1), 52, r * .2, STEEL, crown=r * .1, form=HULL)
    hub(b, "ShinR", q, (1, 0, 0), r * .98, r * .98)
    ropes(b, "ShinR", q.lerp(f, .1), f, (r * 1.0, r * .62), 6, front=(0, 0, 1))
    b.guard("ShinR", q + V((0, r * 1.25, r * .3)), q.lerp(f, .42), (0, .5, 1), (r * 1.0, r * 1.25), 66, r * .28, BRIGHT, crown=r * .3, lift=(r * .3, r * .2), form=HULL)
    b.guard("ShinR", q.lerp(f, .36), f + V((0, r * .2, 0)), (0, .4, 1), (r * 1.15, r * .85), 70, r * .24, STEEL, crown=r * .2, lift=(0, r * .3), form=HULL)
    ram(b, "ShinR", q.lerp(f, .2) + V((0, -r * .2, -r * 1.35)), f + V((0, r * .5, -r * .95)), r * .3)
    for s in (1, -1):
        b.channel("ShinR", [q.lerp(f, u) + V((s * r * 1.5, .3 * r, r * .35)) for u in (.24, .55, .9)], r * .15, on=("ShinR",))
    hub(b, "FootR", f, (1, 0, 0), r * .7, r * .72, False)
    g = V((f.x, 0, f.z))
    b.skin("FootR", FIBER, [(f, r * .8, r * .9), (g + V((0, f.y * .45, r * .5)), r * 1.15, r * 1.3), (g + V((0, 0, r * .5)), r * 1.2, r * 1.4)], n=8, ref=(1, 0, 0))
    for i in range(toes):
        w = math.radians(lerp(-34, 34, i / (toes - 1)))
        d = V((math.sin(w), 0, math.cos(w)))
        l = long * (1 if 0 < i < toes - 1 else .86)
        o = g + V((0, 0, r * .4))
        b.skin("FootR", FIBER, [(o + d * r * .5 + V((0, f.y * .5, 0)), r * .52, r * .5), (o + d * l * .5 + V((0, r * .5, 0)), r * .52, r * .5), (o + d * l * .78 + V((0, r * .3, 0)), r * .42, r * .3)], n=7, ref=(1, 0, 0))
        b.guard("FootR", o + d * r * .5 + V((0, f.y * .5, 0)), o + d * l * .8 + V((0, r * .25, 0)), (0, 1, .1), r * .55, 80, r * .2, STEEL, crown=r * .16, form=HULL)
        b.claw("FootR", o + d * l * .7 + V((0, r * .42, 0)), d, (0, -1, 0), l * .52, r * .42, ("Light", "Pale"))
    b.claw("FootR", g + V((0, r * .6, -r * .8)), (0, 0, -1), (0, -1, 0), r * 1.7, r * .42, ("Light", "Pale"))


def gauntlet(b, r, long, tiers):
    """An arm of rope in a sleeve of steel, and a hand that is all lever. Right side."""
    a, q = b.joints["ArmR"]["at"], b.joints["ClawR"]["at"]
    t = (q - a).normalized()
    ropes(b, "ArmR", a, q, (r * 1.2, r * .9), 7, front=(0, 0, 1))
    ram(b, "ArmR", a + V((-.1, -r * .6, -r * 1.2)), q + V((0, r * .6, -r * 1.0)), r * .28)
    for i in reversed(range(tiers)):
        b.guard("ArmR", a - t * r * (1.7 - .9 * i), a + t * r * (.1 + 1.0 * i), (1, .55 - .28 * i, .1), (r * (1.6 - .1 * i), r * (1.75 - .16 * i)), 88, r * .3, BRIGHT if i == 0 else STEEL, crown=r * .24, lift=(r * .1, r * (.55 - .1 * i)), form=HULL)
    b.channel("ArmR", [a.lerp(q, u) + V((r * .3, 0, r * 1.5)) for u in (.4, .7, .98)], r * .15, on=("ArmR",))
    hub(b, "ClawR", q, (1, 0, .1), r * .85, r * .85)
    w = q + V((-.03, -.82, .5)).normalized() * long
    d = (w - q).normalized()
    ropes(b, "ClawR", q.lerp(w, .1), w, (r * 1.0, r * 1.1), 7, front=(0, 0, 1))
    b.guard("ClawR", q.lerp(w, .05), q.lerp(w, .62), (1, .3, .25), (r * 1.3, r * 1.55), 86, r * .28, BRIGHT, crown=r * .26, lift=(r * .15, r * .5), form=HULL)
    b.guard("ClawR", q.lerp(w, .5), w + d * r * .3, (1, .25, .3), (r * 1.35, r * 1.4), 82, r * .26, STEEL, crown=r * .2, lift=(0, r * .35), form=HULL)
    b.guard("ClawR", q.lerp(w, .25), w, (-1, 0, .1), (r * 1.15, r * 1.25), 62, r * .2, STEEL, crown=r * .1, form=HULL)
    b.channel("ClawR", [q.lerp(w, u) + V((r * .2, r * .6, r * 1.6)) for u in (.15, .5, .9)], r * .17, on=("ClawR",))
    b.skin("ClawR", FIBER, [(w - d * r * .3, r * 1.0, r * .8), (w + d * r * .6, r * 1.35, r * .9), (w + d * r * 1.3, r * 1.1, r * .7)], n=8, ref=(1, 0, 0))
    b.guard("ClawR", w - d * r * .1, w + d * r * 1.4, (.5, .5, 1), (r * 1.2, r * 1.15), 74, r * .22, STEEL, crown=r * .16, form=HULL)
    for x in (-.85, 0, .85):
        e = w + d * r * 1.2 + V((x * r, 0, 0))
        m = e + (d + V((x * .28, 0, .55))).normalized() * r * 1.35
        b.skin("ClawR", FIBER, [(e, r * .42), (e.lerp(m, .5), r * .48), (m, r * .38)], n=6)
        b.skin("ClawR", "Plate", [(m - (m - e).normalized() * r * .25, r * .52), (m + (m - e).normalized() * r * .12, r * .54)], n=8)
        b.claw("ClawR", m, (d + V((x * .1, 0, -.05))).normalized(), (0, -.4, -1), r * 1.9, r * .4, ("Light", "Pale"))
    e = w + d * r * .5 + V((-r * 1.1, 0, r * .2))
    b.claw("ClawR", e, (-.35, -.75, .6), (.4, -.5, 0), r * 1.9, r * .44, ("Light", "Pale"))


def cannon(b, r, long, second=False):
    """It is an organ: muscle holds it, ribs of steel cool it, a vein of light feeds it. Right side."""
    c = b.joints["CannonR"]["at"]
    j = "CannonR"
    b.skin(j, FIBER, [(c + V((0, -r * 1.7, -r * .1)), r * 1.3), (c + V((0, -r * .5, 0)), r * 1.5), (c + V((0, r * .5, 0)), r * 1.0)], n=8)
    y = c.y + r * .55
    P = lambda x, z, u=0: V((c.x + x * r, y + u * r, c.z + z * r))
    b.skin(j, FIBER, [(P(0, -2.6), r * .55), (P(0, -1.7), r * 1.12), (P(0, 0), r * 1.3), (P(0, 1.5), r * 1.0), (P(0, 2.4), r * .8)], n=9, ref=(0, 1, 0))
    b.skin(j, "Back", [(P(0, 1.6), r * .7), (P(0, long), r * .6)], n=10, ref=(0, 1, 0))
    for i in range(4):
        z = 2.0 + i * (long - 3.4) / 4
        b.skin(j, "Plate", [(P(0, z), r * .8), (P(0, z + .16), r * 1.0), (P(0, z + .42), r * .96), (P(0, z + .55), r * .76)], n=10, ref=(0, 1, 0))
        b.skin(j, "Energy", [(P(0, z + .6), r * .66), (P(0, z + .84), r * .66)], n=10, ref=(0, 1, 0))
    # The muzzle: jaws of steel around the light.
    e = long
    b.skin(j, "Plate", [(P(0, e - 1.5), r * .72), (P(0, e - 1.1), r * 1.08), (P(0, e - .1), r * 1.14), (P(0, e), r * .98)], n=8, ref=(0, 1, 0), turn=22.5)
    b.skin(j, "Deep", [(P(0, e - .4), r * .84), (P(0, e + .03), r * .84)], n=8, ref=(0, 1, 0), turn=22.5)
    b.lens(j, "Energy", P(0, e + .02), (0, 0, 1), (r * .6, r * .6, r * .3))
    for a in (0, 120, 240):
        w = math.radians(a)
        o = V((math.sin(w), math.cos(w), 0))
        b.horn(j, [P(0, e - 1.0) + o * r * .95, P(0, e - .1) + o * r * 1.25, P(0, e + .75) + o * r * 1.0], [r * .4, r * .32, 0], ["Plate", "Pale"], n=5)
    b.shingles(j, [(P(0, -2.6), r * 1.0), (P(0, -1), r * 1.35), (P(0, 2.2), r * 1.0)], 3, (.45, 1, 0), 84, r * .24, r * .4, roles=BRIGHT, form=HULL, long=1.25)
    b.channel(j, [P(1.3, -1.6, -.2), P(1.5, 0, -.3), P(1.1, 1.8, -.2)], r * .17, on=(j,))
    if second:
        b.skin(j, "Back", [(P(1.0, -.6, -.9), r * .62), (P(1.0, long * .62, -.9), r * .46)], n=8, ref=(0, 1, 0))
        b.skin(j, "Plate", [(P(1.0, long * .5, -.9), r * .66), (P(1.0, long * .66, -.9), r * .7)], n=8, ref=(0, 1, 0))
        b.lens(j, "Energy", P(1.0, long * .67, -.9), (0, 0, 1), (r * .4, r * .4, r * .2))


def chimney(b, pts, r):
    pts = [V(p) for p in pts]
    b.skin("Chest", "Back", [(p, r * (1.1 - .1 * i)) for i, p in enumerate(pts)], n=8)
    t = (pts[-1] - pts[-2]).normalized()
    b.skin("Chest", "Plate", [(pts[-1] - t * r * 1.1, r * .9), (pts[-1] - t * r * .8, r * 1.28), (pts[-1] + t * r * .1, r * 1.2)], n=8)
    b.lens("Chest", "Energy", pts[-1] + t * r * .05, t, (r * .95, r * .95, r * .55), (1, 0, 0))


def face(b, at, s, pitch, open_=8):
    """The left half was rebuilt. The right half remembers."""
    m = shift(at) @ rot(pitch, 0, 0)
    W = lambda x, y, z: m @ (V((x, y, z)) * s)
    D = lambda x, y, z: m.to_3x3() @ V((x, y, z))
    b.loft("Head", W, [(-1.6, [(0, 1.3), (.9, 1.1), (1.4, .3), (1.3, -.6), (.8, -1.0), (0, -1.1)]), (0, [(0, 1.6), (1.1, 1.35), (1.75, .4), (1.7, -.4), (1.15, -.9), (0, -.8)]), (1.4, [(0, 1.3), (.9, 1.1), (1.25, .4), (1.65, -.3), (1.2, -.85), (0, -.5)]), (3.0, [(0, .8), (.6, .66), (.9, .1), (1.1, -.45), (.85, -.9), (0, -.5)]), (4.3, [(0, .35), (.4, .25), (.62, -.15), (.72, -.6), (.55, -1.05), (0, -.6)]), (4.8, [(0, -.1), (.25, -.15), (.4, -.4), (.45, -.7), (.35, -1.0), (0, -.75)])],
           [["Skin", FIBER, "Skin", "Skin", "Mouth"]] * 5, ends=("Skin", "Skin"))
    jm = m @ shift(V((0, -.7, -.2)) * s) @ rot(open_, 0, 0)
    J = lambda x, y, z: jm @ (V((x, y + .7, z + .2)) * s)
    jd = lambda x, y, z: jm.to_3x3() @ V((x, y, z))
    b.loft("Jaw", J, [(-.8, [(0, -.85), (1.1, -.8), (1.4, -1.2), (.9, -1.8), (0, -1.9)]), (1.2, [(0, -.9), (1.15, -.8), (1.3, -1.25), (.8, -1.9), (0, -2.0)]), (3.0, [(0, -.95), (.8, -.85), (.9, -1.25), (.55, -1.75), (0, -1.85)]), (4.3, [(0, -1.05), (.42, -.98), (.48, -1.25), (.3, -1.6), (0, -1.65)])], [["Mouth", "Skin", FIBER, "Back"]] * 3, ends=("Skin", "Skin"))
    b.rings("Head", [[W(x * w, y, z) for x, y in ((-1, h), (1, h), (1, l), (-1, l))] for z, w, h, l in ((-.9, 1.0, -.5, -1.4), (1.6, .85, -.4, -1.3))], "Mouth")
    for sx in (1, -1):
        P = lambda x, y, z: W(sx * x, y, z)
        k = KEEP if sx > 0 else STEEL
        # Brow, cheek and snout: bone on the right, plate on the left, cut alike.
        t = s * (.2 if sx > 0 else .3)
        b.solid("Head", *slab([P(.06, 1.62, -1.2), P(1.15, 1.4, -1.3), P(1.75, .85, -.3), P(1.55, .6, 1.1), P(.95, .72, 1.9), P(.06, 1.2, 1.6)], D(sx * .3, .95, .1) * t, "Pale" if sx > 0 else "Light", k if sx > 0 else BRIGHT))
        b.solid("Head", *slab([P(.06, 1.12, 1.8), P(.6, .85, 1.9), P(.72, .4, 3.4), P(.5, .1, 4.5), P(.06, .1, 4.8)], D(sx * .25, .9, .3) * t * .85, "Pale" if sx > 0 else "Plate", k))
        b.solid("Head", *slab([P(1.35, -.05, 1.5), P(1.0, 0, 3.0), P(1.05, -.55, 3.4), P(1.45, -.85, 1.2), P(1.75, -.6, -.6), P(1.75, .15, -.4)], D(sx, 0, .15) * t, "Pale" if sx > 0 else "Plate", k))
        for z, x, h in ((4.35, .4, .95), (3.6, .72, .55), (2.9, .86, .8), (2.2, 1.0, .5), (1.5, 1.15, .7)):
            if sx > 0:
                b.fang("Head", P(x, -.75, z), D(0, -1, .1), h * s, .2 * s, "Bone")
            elif h > .52:      # the machine cuts, it does not bite
                b.solid("Head", *slab([P(x, -.7, z + .34), P(x, -.7, z - .34), P(x - .06, -.8 - h * .8, z - .1), P(x - .06, -.8 - h, z + .22)], D(1, 0, 0) * s * .07, "Light", "Light"))
        for z, x, h in ((4.0, .36, .8), (3.2, .7, .5), (2.4, .86, .7), (1.6, .98, .45)):
            b.fang("Jaw", J(sx * x, -.95, z), jd(0, 1, 0), h * s, .18 * s, "Bone" if sx > 0 else "Light")
        b.solid("Jaw", *slab([J(sx * .5, -1.2, 4.3), J(sx * .92, -1.05, 2.8), J(sx * 1.32, -1.0, 1.0), J(sx * 1.4, -1.6, -.4), J(sx * .92, -1.9, 1.4), J(sx * .45, -1.75, 3.6)], jd(sx * .9, -.3, .1) * t * .8, "Pale" if sx > 0 else "Plate", k))
    # Right: an eye, deep in the bone. Left: a slot with three lenses, one behind the other.
    b.slit("Head", W(1.36, .34, 1.62), D(.85, .1, .6), .42 * s, D(-.25, 1, 0))
    b.solid("Head", *slab([W(-1.72, .62, .2), W(-1.36, .6, 1.5), W(-.86, .5, 2.6), W(-.95, .16, 2.7), W(-1.45, .16, 1.6), W(-1.78, .2, .2)], D(-.85, .1, .4) * s * .12, "Deep", "Deep"))
    for x, y, z, r in ((-1.05, .36, 2.3, .22), (-1.42, .4, 1.55, .3), (-1.72, .42, .7, .2)):
        b.lens("Head", "Energy", W(x, y, z), D(-.85, .05, .5), (r * 1.3 * s, r * .62 * s, r * .8 * s), D(0, 1, 0), push=.12 * s)
    # A horn that grew, and the blade that replaced the other one.
    b.horn("Head", [W(1.1, 1.1, -.8), W(1.75, 1.9, -1.6), W(2.05, 2.3, -3.0), W(1.75, 2.8, -4.4)], [.62 * s, .5 * s, .3 * s, 0], ["Skin", "Pale", "Bone"], n=6)
    b.solid("Head", *slab([W(-.9, 1.2, .3), W(-1.35, 1.7, -.6), W(-1.8, 2.4, -2.6), W(-1.7, 3.0, -4.6), W(-1.5, 2.0, -3.0), W(-1.2, .9, -1.5)], D(-.8, .5, 0) * s * .16, "Light", BRIGHT))
    b.channel("Head", [W(-1.5, 1.5, -.6), W(-1.75, 2.1, -2.0), W(-1.72, 2.6, -3.4)], .12 * s, on=("Head",))
    return W


def links(b, stations, r, joints, split, blade_):
    """The tail: rope inside, a link of steel around it for every joint of the spine."""
    pts = [V(p) for p in stations]
    n = len(pts) - 1
    for i in range(n):
        j = joints[0] if i < split else joints[1]
        a, c = pts[i], pts[i + 1]
        ra, rc = r * (1 - .68 * i / n), r * (1 - .68 * (i + 1) / n)
        t = (c - a).normalized()
        up = V((0, -t.z, t.y))      # its upper side, also where the tail curls
        ropes(b, j, a, c, (ra, rc), 6, front=up, start=.3 * i)
        b.guard(j, a, a.lerp(c, .82), up, (ra * 1.15, rc * 1.3), 84, r * .2, BRIGHT if i % 2 else STEEL, crown=r * .16, lift=(0, ra * .35), form=HULL)
        b.guard(j, a, a.lerp(c, .8), -up, (ra * 1.1, rc * 1.2), 62, r * .16, STEEL, crown=r * .08, form=HULL)
        p = a.lerp(c, .4)
        b.horn(j, [p + up * ra * .9, p + up * ra * 1.7 + t * ra * .5, p + up * ra * 2.1 + t * ra * 1.3], [ra * .42, ra * .3, 0], ["Plate", "Pale"], n=5)
        for s in (1, -1):
            b.lens(j, "Energy", a.lerp(c, .92) + V((s * rc * 1.08, 0, 0)), (s, 0, 0), (rc * .4, rc * .4, rc * .3))
    e, t, j = pts[-1], (pts[-1] - pts[-2]).normalized(), joints[1]
    l = blade_
    hub(b, j, e, (1, 0, 0), r * .42, r * .36)
    for side in (1, -1):
        u = V((0, -t.z, t.y)) * side
        b.solid(j, *slab([e + u * l * .06, e + t * l * .2 + u * l * .3, e + t * l * .62 + u * l * .42, e + t * l * 1.05 + u * l * .3, e + t * l * .62 + u * l * .16, e + t * l * .4 + u * l * .02], V((r * .13, 0, 0)), "Light", BRIGHT))


def adult(T):
    b = Beast("Adult", COLORS, 23)
    rig(b, (0, 9.0, -1.4), (0, 11.2, -.8), (0, 15.0, 4.0), (0, 14.2, 4.6), (0, 8.8, -3.8), (0, 7.4, -8.2), (4.5, 14.6, .8), (6.3, 10.6, .8), (2.9, 17.4, -2.0), (2.6, 8.8, -.9), (3.9, 5.9, 2.6), (3.9, 1.9, -1.5))
    b.skin("Hips", FIBER, [((0, 7.0, -1.2), 1.5, 1.4), ((0, 8.4, -1.5), 2.9, 2.5), ((0, 10.0, -1.4), 2.7, 2.3), ((0, 11.4, -1.0), 2.3, 1.9)], n=9)
    for s in (1, -1):
        for x, r in ((.5, .5), (1.4, .5), (2.1, .42)):      # the belly: cables, not a stomach
            b.muscle("Hips", FIBER, (s * x * .8, 8.0, .4 - x * .3), (s * x, 12.0, 1.4 - x * .5), r, 1, .5)
    b.shingles("Hips", [((0, 7.0, -3.2), 2.2), ((0, 11.0, -3.0), 2.4)], 3, (0, 0, -1), 80, .3, .4, roles=STEEL, form=HULL)
    b.guard("Hips", (0, 9.4, .6), (0, 6.4, -.2), (0, 0, 1), (1.7, 1.0), 76, .34, STEEL, crown=.3, lift=(.1, .2), form=HULL)
    b.skin("Chest", FIBER, [((0, 10.8, -.9), 2.4, 2.0), ((0, 12.6, -.5), 3.4, 2.7), ((0, 14.6, 0), 4.3, 3.0), ((0, 16.2, .1), 3.7, 2.7), ((0, 17.4, .4), 2.0, 1.8)], n=9)
    with b.sides():
        b.muscle("Chest", FIBER, (1.0, 13.8, 2.6), (4.2, 15.2, 1.4), 1.25, .9, .5, n=7)
        b.muscle("Chest", FIBER, (1.2, 16.6, 1.2), (4.2, 16.2, -.2), 1.1, .9, .5, n=7)
        b.guard("Chest", (2.4, 16.5, 1.6), (2.6, 13.1, 2.3), (.45, .1, 1), (1.7, 1.6), 72, .36, BRIGHT, crown=.4, lift=(.1, .35), form=HULL)
        b.guard("Chest", (3.0, 13.4, .8), (2.4, 11.0, .6), (.9, 0, .5), (1.7, 1.3), 74, .3, STEEL, crown=.2, lift=(.1, .4), form=HULL)
        # Ribs that hold the reactor.
        for y, w in ((14.7, 1.0), (13.7, 1.15), (12.7, 1.0)):
            b.horn("Chest", [(1.9 * w, y + .5, 2.6), (1.4 * w, y + .2, 3.45), (.55 * w, y - .1, 3.6)], [.32, .28, .1], ["Plate", "Light"], n=5)
        b.shingles("Chest", [((2.0, 16.8, -1.8), 2.0), ((1.9, 11.4, -2.4), 1.7)], 4, (.35, 0, -1), 74, .3, .5, roles=STEEL, form=HULL)
        chimney(b, [(1.3, 15.4, -2.2), (1.7, 16.6, -3.8), (2.0, 18.2, -4.8), (2.1, 19.4, -5.4)], .5)
        chimney(b, [(1.2, 13.6, -2.4), (1.7, 14.4, -4.2), (2.1, 15.8, -5.4), (2.2, 16.8, -6.0)], .44)
        b.channel("Chest", [(1.0, 12.4, 2.7), (1.7, 11.6, 2.2), (2.2, 10.9, 1.4)], .16, on=("Chest",))
        leg(b, 1.25, 3, 3.0)
        gauntlet(b, 1.12, 3.0, 2)
        cannon(b, .92, 7.2)
    b.core("Chest", (0, 13.7, 3.0), (0, 0, 1), 1.0, 1.5, roles=("Energy", "Spark"), deep=.7, dome=.35)
    ropes(b, "Chest", (0, 15.2, .6), (0, 15.3, 4.0), (1.9, 1.35), 8, front=(0, 1, 0))
    b.shingles("Chest", [((0, 17.0, 0), 2.0), ((0, 16.4, 3.8), 1.5)], 3, (0, 1, .1), 76, .3, .5, roles=STEEL, form=HULL)
    face(b, (0, 15.4, 5.0), 1.0, 9)
    links(b, [(0, 8.9, -3.0), (0, 8.6, -5.6), (0, 7.6, -8.2), (0, 6.6, -10.8), (0, 6.2, -13.2)], 1.8, ("Tail", "Tail2"), 2, 4.0)
    return b.fit(20.6).thrift("Skin Plate", Head="Skin Plate Pale Light Deep", Jaw="Skin Plate Bone", Chest="Skin Limb Plate Light", Cannon="Skin Plate Back", Hips="Skin Plate", Arm="Skin Plate", Claw="Skin Plate Light", Leg="Skin Plate", Shin="Skin Plate Accent", Foot="Skin Plate", Tail="Skin Plate", Tail2="Skin Plate")


def evolved(T):
    b = Beast("Evolved", COLORS, 29)
    rig(b, (0, 14.0, -3.4), (0, 17.2, -2.6), (0, 27.2, 4.2), (0, 25.8, 5.0), (0, 13.6, -7.2), (0, 16.2, -15.4), (6.5, 23.4, .4), (8.4, 15.6, 1.8), (4.4, 28.6, -4.0), (4.0, 13.6, -2.8), (6.2, 9.6, 3.2), (6.2, 2.9, -3.0))
    b.skin("Hips", FIBER, [((0, 11.0, -3.2), 2.3, 2.2), ((0, 13.2, -3.6), 4.6, 4.0), ((0, 15.8, -3.4), 4.2, 3.6), ((0, 18.0, -2.6), 3.6, 3.0)], n=9)
    for s in (1, -1):
        for x, r in ((.7, .8), (2.1, .8), (3.3, .7)):
            b.muscle("Hips", FIBER, (s * x * .8, 12.4, -.6 - x * .3), (s * x, 19.0, 1.4 - x * .5), r, 1, .5)
    b.shingles("Hips", [((0, 11.0, -6.0), 3.6), ((0, 17.8, -6.0), 3.9)], 4, (0, 0, -1), 82, .5, .9, roles=STEEL, form=HULL)
    b.shingles("Hips", [((0, 15.2, -.2), 2.8), ((0, 9.6, -1.6), 1.7)], 2, (0, 0, 1), 78, .5, .7, roles=BRIGHT, form=HULL)
    b.skin("Chest", FIBER, [((0, 16.6, -2.8), 3.7, 3.1), ((0, 19.4, -2.0), 5.0, 4.2), ((0, 22.8, -1.4), 6.2, 4.9), ((0, 25.8, -1.4), 5.4, 4.4), ((0, 28.0, -1.0), 3.2, 2.9)], n=9)
    with b.sides():
        b.muscle("Chest", FIBER, (1.8, 21.4, 3.0), (6.8, 23.8, 1.6), 2.0, .9, .5, n=7)
        b.muscle("Chest", FIBER, (1.8, 26.0, 1.0), (6.8, 25.4, -.8), 1.8, .9, .5, n=7)
        # The chest stands open like the doors of a furnace.
        b.guard("Chest", (4.3, 26.6, 1.0), (4.4, 21.0, 2.6), (.7, .1, 1), (2.2, 2.0), 66, .6, BRIGHT, crown=.7, lift=(.2, .9), form=HULL)
        b.solid("Chest", *slab([V(q) for q in ((3.0, 24.6, 3.0), (3.2, 18.0, 2.6), (3.9, 17.4, 4.4), (4.7, 18.6, 6.4), (4.7, 22.6, 6.8), (4.0, 24.8, 5.0))], V((.42, .1, -.2)), "Plate", BRIGHT))
        b.solid("Chest", *slab([V(q) for q in ((3.1, 23.4, 3.6), (3.3, 19.0, 3.4), (4.2, 19.2, 5.6), (4.2, 22.2, 5.9))], V((-.3, 0, .1)), "Back", ("Back", "Back", "Back")))
        ram(b, "Chest", (3.6, 17.2, 1.6), (4.3, 19.4, 5.0), .4)
        b.shingles("Chest", [((5.6, 22.0, .4), 2.6), ((3.8, 16.6, -.6), 2.0)], 3, (.9, 0, .4), 78, .45, .8, roles=STEEL, form=HULL)
        for y, w in ((23.2, .9), (21.4, 1.0), (19.6, 1.0), (17.8, .85)):
            b.horn("Chest", [(3.0 * w, y + .8, 2.8), (2.6 * w, y + .4, 4.2), (1.5 * w, y - .2, 4.7)], [.55, .48, .14], ["Plate", "Light"], n=5)
        b.shingles("Chest", [((3.2, 26.4, -4.4), 3.2), ((3.0, 17.4, -5.2), 2.7)], 5, (.4, 0, -1), 76, .48, 1.0, roles=STEEL, form=HULL)
        # The exhausts stand up behind the shoulders like a fan: heat has to go somewhere.
        for x, y, z, w, l, k in ((1.5, 25.6, -4.4, 10, 9.6, .92), (2.4, 24.4, -5.0, 32, 11.0, .92), (2.8, 22.6, -5.4, 53, 11.0, .9), (2.6, 20.2, -5.4, 75, 9.2, .82)):
            o = V((math.sin(math.radians(w)), math.cos(math.radians(w)), 0))
            p = V((x, y, z))
            q = p + o * 1.6 + V((0, 0, -2.6))
            chimney(b, [p, q, q + o * l * .55 + V((0, 0, -1.3)), q + o * l + V((0, 0, -1.0))], k)
        for p in (((2.0, 18.6, 3.0), (3.2, 17.4, 2.0), (3.9, 16.2, .6)), ((3.4, 24.8, 3.4), (5.0, 25.4, 2.4), (6.4, 25.0, 1.0))):
            b.channel("Chest", p, .28, on=("Chest",))
        leg(b, 1.95, 3, 4.6)
        gauntlet(b, 1.72, 5.6, 3)
        cannon(b, 1.5, 9.0, True)
        b.swivel("CannonR", -LIFT)
        for x, y, z, l in ((8.4, 26.6, 1.0, 2.2), (8.8, 25.0, -.8, 1.7)):
            p, _ = b.near((x, y, z), ("ArmR",))
            b.horn("ArmR", [p - V((.7, .7, 0)), p + V((.35, .8, -.1)) * l * .6, p + V((.3, 1.3, -.6)) * l], [.9, .62, 0], ["Plate", "Pale"], n=5)
    b.core("Chest", (0, 20.6, 3.5), (0, .05, 1), 2.4, 3.9, roles=("Energy", "Spark"), deep=.7, dome=.3)
    ropes(b, "Chest", (0, 26.2, -.6), (0, 27.6, 4.4), (3.0, 2.1), 9, front=(0, 1, 0))
    b.shingles("Chest", [((0, 28.6, -2.0), 3.2), ((0, 29.4, 4.0), 2.3)], 4, (0, 1, .15), 78, .48, .95, roles=STEEL, form=HULL)
    face(b, (0, 28.0, 6.2), 1.5, 17, 18)
    links(b, [(0, 13.6, -6.0), (0, 13.6, -11.0), (0, 16.2, -15.4), (0, 20.8, -17.6), (0, 25.4, -16.6), (0, 28.4, -13.8)], 3.0, ("Tail", "Tail2"), 2, 6.4)
    return b.fit(35.0).thrift("Skin Plate", Head="Skin Plate Pale Light Deep", Jaw="Skin Plate Bone", Chest="Skin Limb Plate Light", Cannon="Skin Plate Back", Hips="Skin Plate", Arm="Skin Plate", Claw="Skin Plate Light", Leg="Skin Plate", Shin="Skin Plate Accent", Foot="Skin Plate", Tail="Skin Plate", Tail2="Skin Plate")


def hatchling(T):
    b = Beast("Hatchling", COLORS, 5)
    rig(b, (0, 1.9, -.2), (0, 2.5, -.1), (0, 3.5, .3), (0, 3.4, .8), (0, 1.8, -.9), (0, 1.6, -1.8), (.95, 2.9, .3), (1.35, 2.3, .6), (.9, 3.4, -.6), (.65, 1.8, -.1), (.95, 1.25, .45), (.95, .5, -.1))
    soft = ("Limb", "Limb", "Skin")
    b.skin("Hips", soft, [((0, 1.1, -.2), .7), ((0, 1.7, -.2), 1.1, 1.0), ((0, 2.4, -.15), 1.0, .92)], n=9)
    b.skin("Chest", soft, [((0, 2.2, -.1), .98, .92), ((0, 2.8, 0), 1.08, .98), ((0, 3.5, .1), .8, .8)], n=9)
    b.core("Chest", (0, 2.65, 1.2), (0, .1, 1), .3, .36, roles=("Energy", "Spark"), deep=.4, dome=.4)
    b.skin("Chest", "Plate", [((0, 2.65, .8), .52), ((0, 2.65, 1.02), .5), ((0, 2.65, 1.08), .4)], n=8, ref=(0, 1, 0))
    W = lambda x, y, z: V((x * 1.06, 4.62 + y * 1.06, .55 + z * .98))
    b.pupskull(W, soft, "Light", "Light", snout=.7, wide=1.0)
    # The helmet: steel over the left side and the crown, not grown into yet.
    tilt = rot(-6, 0, -13)      # too large, so it slides over the eye that is alive
    cap = [[W(*(tilt @ V((math.cos(a) * r, y, math.sin(a) * r * .88 - .18)))) for a in [2 * math.pi * k / 10 for k in range(10)]] for y, r in ((.72, 1.72), (.86, 1.84), (1.25, 1.62), (1.6, 1.05), (1.74, .45))]
    b.rings("Head", cap, ["Plate", STEEL, BRIGHT, BRIGHT], ends=("Back", "Light"))
    b.solid("Head", *slab([W(-1.72, .9, .4), W(-1.9, .6, -.2), W(-1.86, -.3, -.3), W(-1.5, -.66, .3), W(-1.7, -.2, .6)], V((-.14, 0, 0)), "Plate", STEEL))
    b.horn("Head", [W(.35, 1.55, -.3), W(.5, 1.95, -.7), W(.55, 2.1, -1.25)], [.3, .22, .05], ["Plate", "Accent"], n=5)
    b.pupeye("Head", W(1.0, .02, 1.16), (.52, .1, .84), .66, 1.12, lid=None)
    # The other eye is a lens in a ring, just as curious.
    c, n = W(-1.0, .02, 1.2), V((-.52, .1, .84)).normalized()
    b.skin("Head", "Plate", [(c - n * .3, .72), (c + n * .16, .8), (c + n * .24, .68)], n=10)
    b.skin("Head", "Deep", [(c, .62), (c + n * .26, .62)], n=10)
    b.skin("Head", "Energy", [(c, .5), (c + n * .32, .5), (c + n * .38, .34)], n=10)
    b.skin("Head", "Deep", [(c, .26), (c + n * .43, .26)], n=8)
    b.lens("Head", "Spark", c + n * .45 + V((-.12, .2, 0)), n, (.13, .14, .06))
    for i in range(3):
        a, c_ = V((0, 1.85 - .08 * i, -.8 - .62 * i)), V((0, 1.77 - .02 * i, -1.42 - .62 * i))
        j = "Tail" if i < 2 else "Tail2"
        b.skin(j, soft, [(a, .55 - .1 * i), (c_, .45 - .1 * i)], n=7)
        b.skin(j, "Plate", [(a - V((0, 0, .12)), .62 - .1 * i), (a - V((0, 0, .32)), .62 - .1 * i)], n=8)
    b.lens("Tail2", "Energy", (0, 1.75, -2.85), (0, 0, -1), (.28, .28, .34))
    with b.sides():
        h, q, f = (b.joints[x + "R"]["at"] for x in ("Leg", "Shin", "Foot"))
        b.limb("LegR", h, q, (.62, .52), soft, thews=None)
        b.limb("ShinR", q, f, (.5, .4), soft, thews=None)
        b.guard("ShinR", q + V((0, .32, .1)), q + V((0, -.35, .1)), (.2, .1, 1), .5, 66, .1, ("Plate", "Plate", "Back"), crown=.1, form=HULL)
        b.skin("FootR", soft, [(f + V((0, .15, 0)), .42), (V((f.x, .3, .12)), .54, .62), (V((f.x, 0, .14)), .55, .66)], n=8, ref=(1, 0, 0))
        for x in (-.3, 0, .3):
            b.skin("FootR", "Light", [(V((f.x + x, .16, .56)), .15), (V((f.x + x * 1.1, .12, .84)), .14), (V((f.x + x * 1.1, .06, .98)), .05)], n=6)
        a, q = b.joints["ArmR"]["at"], b.joints["ClawR"]["at"]
        b.limb("ArmR", a, q, (.4, .32), soft, thews=None)
        e = q + V((.05, -.55, .35))
        b.limb("ClawR", q, e, (.33, .34), soft, thews=None)
        b.skin("ClawR", "Plate", [(q.lerp(e, .35), .4), (q.lerp(e, .8), .44)], n=8)
        for x in (-.18, .04, .24):
            b.skin("ClawR", "Light", [(e + V((x, -.12, .12)), .12), (e + V((x * 1.2, -.34, .26)), .11), (e + V((x * 1.1, -.5, .28)), .03)], n=6)
        # Two buds where the cannons will come.
        c = b.joints["CannonR"]["at"]
        b.skin("CannonR", soft, [(c + V((-.1, -.35, .1)), .42), (c + V((.05, .1, 0)), .44), (c + V((.1, .35, 0)), .3)], n=7)
        b.skin("CannonR", "Plate", [(c + V((.1, .2, -.2)), .32), (c + V((.1, .2, .42)), .34), (c + V((.1, .2, .5)), .26)], n=8, ref=(0, 1, 0))
        b.lens("CannonR", "Energy", c + V((.1, .2, .48)), (0, 0, 1), (.2, .2, .14))
    return b.fit(7.0).thrift("Limb Plate", Head="Skin Limb Light Plate Deep", Jaw="Light", Chest="Limb Plate", Foot="Limb Light", Claw="Limb Plate Light", Hips="Limb")


STAGES = {"Hatchling": hatchling, "Adult": adult, "Evolved": evolved}
SCALE = {"Hatchling": SMALL, "Adult": (.86, 1.22), "Evolved": LAST}
PREFIX = {"Hatchling": "RXH", "Adult": "RXA", "Evolved": "RXE"}


def clips(b, stage):
    def level(p, t):        # the raised cannons come down before they fire
        p.both("Cannon", (LIFT - 7) * curve(t, (0, 0), (.4, 1), (1.05, 1), (1.6, 0)))
    return moves(BASE, b, b.joints["Hips"]["at"].y / 9.0, {"Hatchling": {"Walk": flatfoot}, "Evolved": {"Attack": level}}.get(stage))
