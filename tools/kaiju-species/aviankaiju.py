# Avian, redesigned: the raider from before there were birds. Its mark is the wing of blades, folded like a drawn weapon.
#   Hatchling  a ball of down on feet that are far too big, stubs of wings, a soft little beak
#   Adult      a hunter that leans forward: long neck, hooked beak, a crest of bone, armour along the wings
#   Evolved    a storm front: wings raised like two sails above its own back, sickles on the wrists, a crown of three crests
# Joints and motion are those of the base model, tools/kaiju-base/bodies/avian.py; so is the way the wings fold.
from anatomy import *
from avian import SPREAD, axes, fold

BASE, NAME = "avian", "Avian"
COLORS = palette(Deep="120A0E", Skin="2D242C", Limb="5E2433", Back="1A141A", Plate="575364", Light="8C7458", Pale="B9A78C", Energy="FF3355", Accent="A81F45",
                 Spark="FFE3DC", Bone="E3D3B4", Mouth="4A1026", Iris="FFC23C")
DOWN = ("Limb", "Skin", "Back")
MAIL = ("Plate", "Plate", "Back")


# How Evolved carries its wings: not folded but raised, two sails above its back. Way and hang of each part, as in the base model.
RAISED = (((.38, .75, -.55), (.12, -.55, -.83)), ((.17, .97, .2), (.2, -.28, -.94)), ((.14, -.12, -.98), (.24, -.95, .05)))


def raised(i, s=1):
    m = axes(*RAISED[i]) @ axes(*SPREAD[i]).inverted()
    flip = Matrix.Diagonal((-1, 1, 1))
    return m if s > 0 else flip @ m @ flip


def unfurl(p, amount):
    """The clips of the base open a folded wing. This makes them open a raised one: amount 0 is at rest, 1 is spread."""
    for s, k in SIDES:
        was, now = Matrix.Identity(3), Matrix.Identity(3)
        for i, n in enumerate(("Wing", "Wing2", "Wing3")):
            m = p.local.get(n + k, Matrix.Identity(4))
            was = was @ m.to_3x3()
            back_ = (fold(i, s) @ raised(i, s).inverted()).to_quaternion()
            to = was @ Quaternion().slerp(back_, amount).to_matrix()
            p.local[n + k] = Matrix.Translation(m.to_translation()) @ (now.inverted() @ to).to_4x4()
            now = to


def rig(b, hips, chest, neck, head, jaw, tail, tail2, leg, shin, foot_, shoulder, long, hold=lambda i: fold(i, 1)):
    b.joint("Hips", "Base", hips)
    b.joint("Chest", "Hips", chest)
    b.joint("Neck", "Chest", neck)
    b.joint("Head", "Neck", head)
    b.joint("Jaw", "Head", jaw)
    b.joint("Tail", "Hips", tail)
    b.joint("Tail2", "Tail", tail2)
    for n, p, at in (("Leg", "Hips", leg), ("Shin", "Leg", shin), ("Foot", "Shin", foot_)):
        b.pair(n, p, at)
    b.legs2("", ("Leg", "Shin", "Foot"), foot_, 0)
    b.at, at, parent = [], V(shoulder), "Chest"
    for i, n in enumerate(("Wing", "Wing2", "Wing3")):
        for s, k in SIDES:
            b.joint(n + k, parent if parent == "Chest" else parent + k, (at.x * s, at.y, at.z))
        R = hold(i)
        b.at.append(shift(at) @ R.to_4x4())
        at, parent = at + R @ (V(SPREAD[i][0]).normalized() * long[i]), n
    b.long = long


def feather(p, joint, root, way, along, long, w, t, roles=("Skin", "Back", "Energy"), lean=.12):
    """A blade: flat, sharp, bent backwards, with the light running along its shaft."""
    p.crystal(joint, root, way, along, long, w, t, lean=lean, sheath=0, roles=roles, side=(0, 1, 0))


def wing(b, thick, blades, reach, claw, k=1.0, sickle=0):
    """The right wing, built open and laid against the body. blades: how many per part. reach: how long they are."""
    for i, n in enumerate(("WingR", "Wing2R", "Wing3R")):
        p = b.part(b.at[i], n)
        way = V(SPREAD[i][0]).normalized()
        L, r0, r1 = b.long[i], thick[i], thick[i + 1]
        E = way * L
        p.limb(n, (0, 0, 0), E, (r0, r1), DOWN, belly=1.12, front=(0, 0, 1), thews=(.6, .55) if i < 2 else None, over=.05)
        hang = V((0, 0, -1))
        # Long blades below, two rows of shorter ones over their roots on both faces.
        m = blades[i]
        for f in range(m):
            u = (f + .5) / m
            fan = (0, .1, 1.25)[i] * (u - (.5 if i < 2 else 0))
            go = hang * math.cos(fan) + way * math.sin(fan)
            cross = way * math.cos(fan) - hang * math.sin(fan)
            size = reach[i] * ((.84 + .16 * u) if i < 2 else (.8 + .2 * math.sin(math.pi * min(1, u * 1.2 + .1))))
            feather(p, n, E * (u if i < 2 else .2 + .8 * u) + V((0, -.1 * (f % 2) * k, -.2 * r0)), go, cross, size, (L / m * 1.35 if i < 2 else L / m * 2.1), .16 * k, ("Skin", "Back", "Energy" if i else "Back"))
        for y in (1, -1):
            for row, (size, count) in enumerate(((.52, m), (.3, m + 1))):
                for f in range(count):
                    u = (f + .5) / count
                    p.tuft(n, E * u + V((0, y * (.5 + .22 * row) * r0, -.15 * r0)), hang + way * (.1 + (.5 * u if i == 2 else 0)), reach[i] * size, L / count * .78, ("Limb", "Limb", "Skin") if row else DOWN, (0, y, 0), flat=.24, bend=.05)
        # Mail along the leading edge: this wing can take a building.
        p.shingles(n, [((0, 0, 0), r0), (E, r1)], 3 if i < 2 else 2, (0, .1, 1), 84, .3 * k, .42 * k, 1.3, MAIL, crown=.15 * k)
        if i == 1:
            p.channel(n, [E * .12 + V((0, r0 * 1.2, -.3 * r0)), E * .5 + V((0, r0 * 1.2, -.1 * r0)), E * .88 + V((0, r1 * 1.2, -.3 * r1))], .17 * k)
        if i == 2:
            # Three fingers of the wrist, still good for climbing a tower.
            for a, l in ((.0, 1), (.5, .8), (-.5, .75)):
                p.claw(n, V((a * r0, 0, r0 * .6)), (a * .8 + .2, .12, 1), (.9, -.2, .1), claw * l, r0 * .42, ("Pale", "Bone"))
            if sickle:
                p.crystal(n, V((0, 0, r0 * .7)), (-.35, .1, 1), (1, 0, .3), sickle, sickle * .34, .3 * k, lean=-.35, sheath=.2, roles=("Accent", "Accent", "Energy"), cover="Plate", side=(0, 1, 0))
        b.graft(p)


def beak(b, at, s, pitch, open_=7, long=1.0, crest=()):
    m = shift(at) @ rot(pitch, 0, 0)
    W = lambda x, y, z: m @ (V((x, y, z if z < 1.4 else 1.4 + (z - 1.4) * long)) * s)
    D = lambda x, y, z: m.to_3x3() @ V((x, y, z))
    b.loft("Head", W, [(-1.7, [(0, .8), (.6, .7), (.95, .3), (1.0, -.3), (.65, -.9), (0, -1.0)]), (-.5, [(0, 1.4), (.85, 1.25), (1.4, .6), (1.5, -.2), (1.05, -.95), (0, -.9)]),
                       (.8, [(0, 1.25), (.7, 1.15), (1.05, .62), (1.42, -.1), (1.2, -.85), (0, -.5)]), (1.7, [(0, .95), (.5, .85), (.75, .35), (1.0, -.25), (1.0, -.85), (0, -.45)])],
           [["Back", DOWN, "Skin", "Skin", "Mouth"], ["Back", DOWN, "Skin", "Limb", "Mouth"], ["Back", "Skin", "Deep", "Limb", "Mouth"]], ends=("Skin", "Mouth"))
    # The beak: high as a hatchet, a hook in front, a notch that breaks bone.
    b.loft("Head", W, [(1.35, [(0, 1.18), (.52, 1.02), (.92, .3), (1.1, -.3), (1.02, -.92), (0, -.5)]), (3.0, [(0, 1.08), (.4, .86), (.68, .2), (.78, -.35), (.68, -.92), (0, -.5)]), (4.5, [(0, .62), (.28, .46), (.46, -.05), (.52, -.5), (.44, -1.0), (0, -.72)]),
                       (5.4, [(0, -.16), (.16, -.28), (.28, -.62), (.3, -.95), (.22, -1.42), (0, -1.35)]), (5.85, [(0, -1.05), (.07, -1.15), (.13, -1.42), (.13, -1.7), (.08, -2.05), (0, -2.2)])],
           [["Plate", "Light", "Light", "Light", "Mouth"], ["Plate", "Light", "Light", "Light", "Mouth"], ["Light", "Light", "Light", "Bone", "Mouth"], ["Light", "Bone", "Bone", "Bone", "Bone"]], ends=("Skin", "Bone"))
    jm = m @ shift(V((0, -.75, .1)) * s) @ rot(open_, 0, 0)
    J = lambda x, y, z: jm @ (V((x, y + .75, (z if z < 1.4 else 1.4 + (z - 1.4) * long) - .1)) * s)
    b.loft("Jaw", J, [(-.7, [(0, -.85), (1.0, -.85), (1.25, -1.15), (.8, -1.6), (0, -1.7)]), (1.2, [(0, -.95), (1.0, -.88), (1.12, -1.2), (.7, -1.72), (0, -1.82)]), (3.2, [(0, -1.0), (.62, -.94), (.68, -1.2), (.4, -1.55), (0, -1.62)]), (4.7, [(0, -1.12), (.26, -1.06), (.28, -1.2), (.16, -1.36), (0, -1.4)])],
           [["Mouth", "Skin", "Skin", "Limb"], ["Mouth", "Light", "Light", "Light"], ["Mouth", "Light", "Bone", "Light"]], ends=("Skin", "Bone"))
    b.rings("Head", [[W(x * w, y, z) for x, y in ((-1, h), (1, h), (1, l), (-1, l))] for z, w, h, l in ((-1.0, .85, -.5, -1.4), (1.2, .8, -.4, -1.3))], "Mouth")
    with b.sides():
        b.fang("Head", W(.6, -.85, 3.7), (0, -1, 0), .42 * s, .2 * s, "Bone")
        b.lens("Head", "Deep", W(.62, .42, 2.6), D(1, .25, .1), (.3 * s, .1 * s, .1 * s), D(0, 1, -.25))
        b.slit("Head", W(1.1, .34, .95), D(.86, .1, .5), .4 * s, D(-.1, 1, .1))
        # Brow: a hard ridge from the beak to behind the eye. This gives an eagle its anger.
        b.solid("Head", *slab([W(.3, 1.25, 1.7), W(.85, .78, 1.75), W(1.35, .72, .9), W(1.62, .95, -.3), W(1.25, 1.35, -.6), W(.6, 1.5, .2)], D(.3, .9, .1) * s * .2, "Plate", "Plate"))
        for y, z, l in ((.5, -1.0, 2.0), (-.1, -1.0, 2.2), (-.7, -.8, 1.8)):
            b.tuft("Head", W(1.25, y, z), D(.42, -.1, -1), l * s, .5 * s, DOWN, D(1, .2, 0))
        b.channel("Head", [W(1.3, .1, .2), W(1.45, -.1, -.4), W(1.35, -.2, -1.1)], .11 * s, on=("Head",))
    # The crest: a blade of bone that starts at the beak and grows out behind the skull.
    for x, back_, up, w in crest:
        a = W(x, 1.0, .7)
        way = D(x * .45, up, -back_).normalized()
        L = math.hypot(back_, up) * s
        b.crystal("Head", a, way, D(0, 1, .3), L, w * s, .24 * s, lean=.12, sheath=0, roles=("Light", "Plate", "Energy"), side=D(1, 0, 0))
    return W, D, J


def leg(b, hip, knee, ankle, r, w, high, claw, front):
    """A thigh of muscle and feather, a shank of mail, talons to carry off a train."""
    b.limb("LegR", hip, knee, r[:2], DOWN, belly=1.3, at=.3, thews=(.75, .7))
    b.limb("ShinR", knee, (ankle[0], ankle[1], ankle[2]), (r[1] * .95, r[2]), ("Plate", "Skin", "Back"), belly=1.1, thews=(.4, .75))
    foot(b, ankle[0], ankle, front, w, high, claw, joint="FootR", yaw=9)
    h, q, a = V(hip), V(knee), V(ankle)
    for u, l in ((.25, .9), (.5, .8), (.75, .62)):
        for x, z in ((.9, -.3), (.35, -1)):
            b.tuft("LegR", h.lerp(q, u) + V((x * r[0] * .8, 0, z * r[0] * .8)), V((x * .3, -1, z * .6)), l * (q - h).length * .7, r[0] * .5, DOWN, (x, .3, z))
    b.shingles("ShinR", [(q, r[1] * 1.0), (a, r[2] * 1.05)], 4, (.1, .1, 1), 62, .2 * r[1], .22 * r[1], 1.25, MAIL, crown=.05)
    b.claw("ShinR", q.lerp(a, .72) + V((0, 0, -r[2] * .7)), (0, .3, -1), (0, 1, 0), claw * .7, r[2] * .5, ("Pale", "Bone"))


def fan(b, tail, tail2, r, blades, long, w, light="Energy"):
    a, c = V(tail), V(tail2)
    t = (c - a).normalized()
    b.skin("Tail", DOWN, [(a - t * r * .8, r * 1.1, r), (a.lerp(c, .5), r * .85, r * .8), (c + t * r * .5, r * .6, r * .55)], n=8, ref=(0, 1, 0))
    b.shingles("Tail", [(a, r), (c, r * .62)], 3, (0, 1, .1), 60, .2 * r, .25 * r, 1.3, MAIL)
    b.skin("Tail2", DOWN, [(c - t * r * .3, r * .62, r * .55), (c + t * long * .3, r * .3, r * .26)], n=6, ref=(0, 1, 0))
    for i in range(blades):
        x = (i - (blades - 1) / 2)
        way = (t + V((x * .24, -.03 * abs(x), 0))).normalized()
        b.crystal("Tail2", c + V((x * w * .3, -.05 * abs(x), 0)), way, way.cross(V((0, 1, 0))) * (1 if x >= 0 else -1), long * (1 - .1 * abs(x)), w, .1 * w + .05, lean=.06, sheath=0, roles=("Skin", "Back", light), side=(0, 1, 0))
        b.tuft("Tail2", c + V((x * w * .34, .12 * w, 0)), way, long * .45, w * .5, DOWN, (0, 1, 0), flat=.3)


def ruff(b, joint, c, rx, ry, count, way, long, w, lo=-150, hi=150, roles=DOWN):
    for i in range(count):
        a = math.radians(lerp(lo, hi, i / (count - 1)))
        out = V((math.sin(a) * rx, math.cos(a) * ry, 0))
        b.tuft(joint, V(c) + out, V(way) + out.normalized() * .5, long * (1 - .15 * (i % 2)), w, roles, out)


def adult(T):
    b = Beast("Adult", COLORS, 3)
    rig(b, (0, 9.4, -2.2), (0, 10.4, -.2), (0, 13.0, 4.0), (0, 16.6, 7.0), (0, 15.9, 7.2), (0, 9.4, -4.8), (0, 8.9, -8.4), (2.2, 8.9, -1.8), (3.2, 6.0, 1.9), (3.2, 1.9, -1.6), (3.0, 12.8, 1.8), (6.0, 9.4, 5.2))
    cols = [DOWN, DOWN, DOWN, "Limb", "Limb"]
    b.trunk("Hips", [((0, 9.2, -5.4), back(.95, -.3), [(0, 1.3), (.8, 1.1), (1.3, .3), (1.3, -.5), (.7, -1.1), (0, -1.3)]), ((0, 9.2, -3.2), back(.95, -.3), [(0, 2.1), (1.3, 1.8), (2.2, .6), (2.2, -.7), (1.2, -1.8), (0, -2.1)]),
                     ((0, 10.0, -.4), back(.93, -.37), [(0, 2.3), (1.4, 2.0), (2.3, .7), (2.3, -.8), (1.3, -2.0), (0, -2.4)])], [cols] * 2)
    b.trunk("Chest", [((0, 10.0, -.8), back(.93, -.37), [(0, 2.3), (1.4, 2.0), (2.3, .7), (2.3, -.8), (1.3, -2.0), (0, -2.4)]), ((0, 11.2, 1.4), back(.9, -.44), [(0, 2.8), (1.8, 2.4), (3.0, .9), (2.9, -1.0), (1.6, -2.7), (0, -3.4)]),
                      ((0, 12.4, 3.4), back(.82, -.57), [(0, 2.5), (1.6, 2.1), (2.5, .8), (2.5, -.9), (1.4, -2.4), (0, -3.0)]), ((0, 13.2, 4.6), back(.8, -.6), [(0, 1.6), (1.0, 1.4), (1.6, .5), (1.6, -.6), (.9, -1.4), (0, -1.7)])], [cols] * 3)
    b.skin("Neck", DOWN, [((0, 12.8, 3.6), 1.9, 1.9, 1.9), ((0, 14.4, 5.4), 1.35, 1.4, 1.4), ((0, 15.8, 6.3), 1.15, 1.2, 1.2), ((0, 16.9, 7.2), 1.15, 1.2, 1.1)], n=8, ref=(0, .6, -.8))
    b.shingles("Neck", [((0, 13.4, 3.8), 1.9), ((0, 14.4, 5.4), 1.4), ((0, 15.8, 6.3), 1.2), ((0, 16.8, 7.0), 1.15)][::-1], 5, (0, .7, -.8), 62, .2, .32, 1.35, MAIL)
    ruff(b, "Neck", (0, 13.6, 4.6), 1.5, 1.5, 10, (0, -.5, -.6), 2.7, .85)
    ruff(b, "Chest", (0, 12.8, 4.2), 2.0, 2.0, 11, (0, -.55, -.7), 3.4, 1.05, roles=("Limb", "Limb", "Skin"))
    b.shingles("Chest", [((0, 13.0, 2.8), 2.4), ((0, 11.6, .8), 2.8), ((0, 10.2, -1.2), 2.3)], 4, (0, .9, -.45), 50, .34, .5, 1.3, MAIL, crown=.15)
    b.shingles("Hips", [((0, 10.0, -1.2), 2.2), ((0, 9.2, -4.6), 1.6)], 3, (0, 1, -.2), 52, .28, .4, 1.3, MAIL, crown=.1)
    # The keel of the breast, in plates, with a seam of light on both sides.
    b.shingles("Chest", [((0, 12.4, 4.6), 2.4), ((0, 11.0, 2.6), 3.0), ((0, 9.6, .4), 2.4)], 4, (0, -.75, .65), 34, .3, .3, 1.25, ("Limb", "Limb", "Skin"), "Plate")
    with b.sides():
        b.muscle("Chest", DOWN, (.5, 10.0, 2.6), (3.0, 12.6, 2.4), 1.5, .8, .45, (.7, .6), ref=(0, -.5, 1))
        for y in (0, 1, 2):
            b.channel("Chest", [(1.9, 11.4 - y * .8, 4.0 - y * .9), (2.7, 11.6 - y * .8, 2.7 - y * .9), (3.0, 12.0 - y * .8, 1.5 - y * .9)], .15, on=("Chest",))
        leg(b, (2.2, 9.2, -2.0), (3.2, 6.0, 1.9), (3.2, 1.9, -1.6), (1.9, 1.15, .85), 2.8, 1.15, 2.3, 2.4)
        wing(b, (1.3, 1.05, .8, .45), (3, 4, 5), (5.4, 7.6, 9.8), 1.7)
    fan(b, (0, 9.4, -4.8), (0, 8.9, -8.4), 1.35, 5, 5.6, 1.5)
    beak(b, (0, 17.2, 7.7), 1.02, 10, crest=((0, 6.0, 2.6, 2.3),))
    return b.fit(22.0).thrift("Skin Limb Plate", Head="Skin Limb Plate Light Bone Deep", Jaw="Light Bone", Neck="Skin Limb Plate", Foot="Skin Pale", Leg="Skin Limb", Shin="Skin Plate", Tail="Skin Limb Plate", Tail2="Skin Limb", Wing="Skin Limb Plate", Wing2="Skin Limb Plate", Wing3="Skin Limb Plate Bone")


def evolved(T):
    b = Beast("Evolved", COLORS, 5)
    rig(b, (0, 12.0, -5.0), (0, 13.0, -2.6), (0, 17.0, 4.0), (0, 18.6, 11.2), (0, 17.4, 11.4), (0, 11.6, -8.6), (0, 10.4, -13.4), (3.2, 11.4, -4.2), (4.9, 8.0, .8), (4.9, 2.8, -4.0), (4.6, 16.6, 1.6), (7.5, 12.2, 6.8), raised)
    cols = [DOWN, DOWN, DOWN, "Limb", "Limb"]
    b.trunk("Hips", [((0, 11.6, -9.4), back(.95, -.3), [(0, 1.9), (1.2, 1.6), (1.9, .5), (1.9, -.7), (1.0, -1.6), (0, -1.9)]), ((0, 11.6, -6.4), back(.95, -.3), [(0, 3.1), (1.9, 2.7), (3.2, .9), (3.1, -1.0), (1.8, -2.6), (0, -3.0)]),
                     ((0, 12.7, -2.6), back(.9, -.43), [(0, 3.4), (2.0, 3.0), (3.4, 1.0), (3.3, -1.2), (1.9, -3.0), (0, -3.5)])], [cols] * 2)
    b.trunk("Chest", [((0, 12.6, -3.2), back(.9, -.43), [(0, 3.4), (2.0, 3.0), (3.4, 1.0), (3.3, -1.2), (1.9, -3.0), (0, -3.5)]), ((0, 14.4, .4), back(.86, -.5), [(0, 4.4), (2.8, 3.8), (4.7, 1.5), (4.5, -1.5), (2.5, -4.2), (0, -5.4)]),
                      ((0, 16.0, 3.4), back(.84, -.54), [(0, 4.0), (2.6, 3.4), (4.1, 1.3), (4.0, -1.4), (2.2, -3.8), (0, -4.8)]), ((0, 16.9, 5.6), back(.84, -.54), [(0, 2.6), (1.7, 2.2), (2.6, .8), (2.5, -1.0), (1.4, -2.4), (0, -2.8)])], [cols] * 3)
    b.skin("Neck", DOWN, [((0, 16.6, 3.8), 3.1, 3.0, 3.0), ((0, 18.4, 6.8), 2.3, 2.3, 2.3), ((0, 19.2, 9.4), 1.9, 1.9, 1.9), ((0, 18.9, 11.8), 1.8, 1.8, 1.7)], n=8, ref=(0, 1, -.2))
    b.shingles("Neck", [((0, 17.2, 3.8), 3.1), ((0, 18.4, 6.8), 2.35), ((0, 19.2, 9.4), 1.95), ((0, 19.0, 11.4), 1.85)][::-1], 6, (0, 1, -.35), 66, .36, .7, 1.35, MAIL, crown=.15)
    ruff(b, "Neck", (0, 18.2, 6.4), 2.4, 2.4, 12, (0, -.5, -.7), 4.6, 1.4)
    ruff(b, "Chest", (0, 16.8, 4.8), 3.3, 3.2, 13, (0, -.5, -.8), 5.8, 1.7, roles=("Limb", "Limb", "Skin"))
    b.shingles("Chest", [((0, 17.6, 2.6), 3.8), ((0, 15.0, -.4), 4.5), ((0, 13.0, -3.4), 3.4)], 5, (0, .9, -.45), 56, .55, 1.0, 1.3, MAIL, crown=.3)
    b.shingles("Hips", [((0, 12.6, -3.6), 3.3), ((0, 11.6, -8.4), 2.2)], 4, (0, 1, -.2), 58, .48, .8, 1.3, MAIL, crown=.2)
    b.shingles("Chest", [((0, 15.6, 5.6), 3.6), ((0, 13.6, 2.4), 4.6), ((0, 11.8, -1.2), 3.4)], 5, (0, -.75, .65), 36, .5, .5, 1.25, ("Limb", "Limb", "Skin"), "Plate")
    # A row of blades down the spine: the crests go on where the neck ends.
    for j, y, z, h, w in (("Neck", 20.6, 6.6, 3.0, 1.9), ("Chest", 21, 3.4, 4.2, 2.4), ("Chest", 19, .2, 4.8, 2.6), ("Chest", 17, -2.6, 4.0, 2.3), ("Hips", 15.6, -5.6, 3.0, 1.9)):
        at, _ = b.near((0, y, z), (j,))
        b.crystal(j, at - V((0, .4, 0)), (0, .72, -.7), (0, .7, .72), h, w, .4, lean=.2, sheath=.2, roles=("Accent", "Accent", "Energy"), cover="Plate")
    with b.sides():
        b.muscle("Chest", DOWN, (.8, 12.4, 1.8), (4.6, 16.4, 2.4), 2.4, .8, .45, (.7, .6), ref=(0, -.5, 1))
        for y in range(4):
            b.channel("Chest", [(2.9, 14.9 - y * 1.0, 5.0 - y * 1.25), (4.0, 15.1 - y * 1.0, 3.2 - y * 1.25), (4.6, 15.8 - y * 1.0, 1.4 - y * 1.25)], .32, on=("Chest",))
        leg(b, (3.2, 11.8, -4.6), (4.9, 8.0, .8), (4.9, 2.8, -4.0), (2.8, 1.75, 1.35), 4.4, 1.8, 4.2, 2.6)
        wing(b, (2.1, 1.7, 1.35, .75), (3, 5, 7), (10.0, 13.6, 11.4), 3.0, 1.7, sickle=6.4)
    fan(b, (0, 11.6, -8.6), (0, 10.4, -13.4), 2.0, 7, 9.0, 2.0)
    beak(b, (0, 19.4, 12.0), 1.5, 12, open_=15, long=1.06, crest=((0, 6.6, 3.4, 2.5), (.55, 5.4, 1.5, 1.7), (-.55, 5.4, 1.5, 1.7)))
    return b.fit(35.4).thrift("Skin Limb Plate", Head="Skin Limb Plate Light Bone Deep", Jaw="Light Bone", Neck="Skin Limb Plate Accent", Chest="Skin Limb Plate Accent", Foot="Skin Pale", Leg="Skin Limb", Shin="Skin Plate", Tail="Skin Limb Plate", Tail2="Skin Limb", Wing="Skin Limb Plate", Wing2="Skin Limb Plate", Wing3="Skin Limb Plate Bone")


def hatchling(T):
    b = Beast("Hatchling", COLORS, 7)
    rig(b, (0, 2.6, -.5), (0, 2.8, -.2), (0, 3.9, .3), (0, 4.5, .5), (0, 4.4, 1.0), (0, 2.5, -1.5), (0, 2.5, -2.1), (.8, 2.1, -.2), (1.0, 1.35, .35), (1.0, .55, -.15), (1.35, 3.6, .1), (.9, 1.3, .9))
    fluff = ("Limb", "Limb", "Skin")
    cols = [fluff, fluff, fluff, "Pale", "Pale"]
    b.trunk("Hips", [((0, 1.5, -.3), back(.1, -1), [(0, .8), (.55, .7), (1.0, .2), (1.0, -.4), (.55, -.9), (0, -1.0)]), ((0, 2.5, -.4), back(.15, -1), [(0, 1.5), (.95, 1.3), (1.6, .4), (1.6, -.4), (.95, -1.2), (0, -1.4)]), ((0, 3.2, -.3), back(.2, -.98), [(0, 1.35), (.85, 1.2), (1.45, .4), (1.45, -.4), (.85, -1.15), (0, -1.35)])], [cols] * 2)
    b.trunk("Chest", [((0, 3.0, -.3), back(.2, -.98), [(0, 1.4), (.85, 1.25), (1.5, .4), (1.5, -.4), (.85, -1.2), (0, -1.4)]), ((0, 3.8, 0), back(.2, -.98), [(0, 1.05), (.7, .95), (1.2, .3), (1.15, -.3), (.65, -.9), (0, -1.05)]), ((0, 4.3, .2), back(.2, -.98), [(0, .8), (.5, .7), (.9, .2), (.85, -.2), (.5, -.65), (0, -.8)])], [cols] * 2)
    b.skin("Neck", fluff, [((0, 3.9, .2), .95, .9), ((0, 4.7, .5), 1.0, .95)], n=8)
    W = lambda x, y, z: V((x * 1.02, 5.5 + y * 1.0, .75 + z * .96))
    skull = [(-1.45, [(0, .55), (.45, .5), (.85, .2), (.9, -.2), (.6, -.55), (0, -.65)]), (-.85, [(0, 1.2), (.8, 1.05), (1.42, .45), (1.5, -.25), (1.0, -.85), (0, -.95)]), (0, [(0, 1.5), (.95, 1.32), (1.68, .6), (1.78, -.25), (1.25, -.95), (0, -1.05)]),
             (.75, [(0, 1.3), (.85, 1.12), (1.45, .5), (1.55, -.25), (1.05, -.85), (0, -1.0)]), (1.3, [(0, .7), (.5, .6), (.85, .2), (.9, -.25), (.6, -.65), (0, -.75)])]
    b.loft("Head", W, skull, [[fluff] * 5, [fluff] * 5, [fluff, fluff, fluff, fluff, "Pale"], [fluff, "Limb", "Pale", "Pale", "Pale"]], ends=("Skin", "Pale"))
    # A short broad beak with a tiny hook, a corner that smiles.
    b.loft("Head", W, [(1.1, [(0, .4), (.4, .3), (.66, 0), (.72, -.2), (0, -.3)]), (1.75, [(0, .3), (.3, .22), (.48, -.05), (.52, -.24), (0, -.32)]), (2.25, [(0, -.1), (.12, -.14), (.2, -.28), (.18, -.44), (0, -.52)])], ["Bone", "Bone", "Light", "Mouth"], ends=("Bone", "Bone"))
    b.loft("Jaw", W, [(1.0, [(0, -.34), (.66, -.26), (.6, -.5), (0, -.62)]), (1.6, [(0, -.38), (.44, -.32), (.38, -.52), (0, -.6)]), (2.0, [(0, -.46), (.14, -.44), (.12, -.52), (0, -.56)])], ["Mouth", "Light", "Light"], ends=("Light", "Light"))
    with b.sides():
        b.pupeye("Head", W(1.05, .22, .95), (.66, .14, .76), .62, 1.1, lid=None)
        for y, z, l in ((.55, -.7, .8), (.1, -.85, .9), (-.35, -.8, .8)):
            b.tuft("Head", W(1.45, y, z), (.8, .15, -.7), l, .3, fluff, (0, 1, 0))
        b.limb("LegR", (.8, 2.2, -.2), (1.0, 1.35, .35), (.62, .42), fluff, thews=None)
        b.limb("ShinR", (1.0, 1.45, .35), (1.0, .5, -.1), (.34, .28), ("Light", "Light", "Skin"), thews=None)
        foot(b, 1.05, (1.05, .45, -.2), 1.55, 1.25, .36, .42, joint="FootR", yaw=14)
        for i, n in enumerate(("WingR", "Wing2R", "Wing3R")):
            p = b.part(b.at[i], n)
            way, L = V(SPREAD[i][0]).normalized(), b.long[i]
            p.limb(n, (0, 0, 0), way * L, ((.42, .4), (.4, .34), (.32, .2))[i], fluff, thews=None)
            for f in range(3):
                p.tuft(n, way * L * (f + .5) / 3 + V((0, 0, -.1)), V((0, 0, -1)) + way * (.15 * i + .4 * (i == 2) * f / 2), (.9, 1.15, 1.3)[i], .32, ("Skin", "Skin", "Back") if i else fluff, (0, 1, 0), flat=.45)
            if i == 2:
                p.gem(n, "Energy", way * L * .9 + V((0, 0, -1.0)), (.09, .09, .2))
            b.graft(p)
        for x, y, z in ((.5, 3.3, 1.1), (.95, 2.9, .95), (.45, 2.6, 1.2)):
            b.tuft("Chest", (x, y, z), (.05, -1, .15), .75, .34, ("Pale", "Pale", "Light"), (0, 0, 1))
        b.gem("Head", "Energy", W(1.42, -.42, .55), (.06, .11, .13))
    b.tuft("Chest", (0, 3.0, 1.2), (0, -1, .15), .85, .38, ("Pale", "Pale", "Light"), (0, 0, 1))
    # Three feathers that will not lie down: the crest that is to come.
    for x, l, t in ((-.4, 1.0, -.5), (0, 1.5, 0), (.4, 1.1, .5)):
        b.tuft("Head", W(x, 1.05, -.55), (t, .75, -1), l, .27, ("Skin", "Skin", "Back"), (0, 1, 0), bend=-.3)
    b.gem("Head", "Energy", W(0, 1.36, .62), (.13, .09, .22), (-32, 0, 0))
    b.skin("Tail", fluff, [((0, 2.6, -1.3), .7, .6), ((0, 2.5, -2.0), .4, .36)], n=7, ref=(0, 1, 0))
    for x in (-1, 0, 1):
        b.tuft("Tail2", (x * .2, 2.5, -1.9), (x * .4, .3, -1), 1.15, .3, ("Skin", "Skin", "Back"), (0, 1, 0))
    return b.fit(7.4).thrift("Skin Limb", Head="Skin Limb Pale Light Bone Deep", Jaw="Light", Chest="Limb Pale", Hips="Limb Pale", Foot="Skin Pale", Shin="Light", Leg="Limb", Tail="Limb", Tail2="Skin", Neck="Limb")


STAGES = {"Hatchling": hatchling, "Adult": adult, "Evolved": evolved}
SCALE = {"Hatchling": SMALL, "Adult": (.75, 1.22), "Evolved": LAST}
PREFIX = {"Hatchling": "RVH", "Adult": "RVA", "Evolved": "RVE"}


def clips(b, stage):
    def dive(p, t):         # it already leans forward, so the beak goes less deep
        beat = snap(t, .6, .76) * curve(t, (.76, 1), (1.0, .85), (1.5, 0))
        p.turn("Neck", -24 * beat).turn("Head", 14 * beat)
        unfurl(p, curve(t, (.05, 0), (.42, 1), (1.05, 1), (1.5, 0)))
    return moves(BASE, b, b.joints["Hips"]["at"].y / 8.9 * (.55 if stage == "Hatchling" else 1), {"Attack": dive} if stage == "Evolved" else {"Walk": flatfoot} if stage == "Hatchling" else None)
