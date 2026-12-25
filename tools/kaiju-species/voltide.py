# Voltide, the quality reference for every other species. Three beings instead of one body in three sizes:
#   Hatchling  a round pup on short legs: big warm eyes, nubs of horn, soft buds of light down its back
#   Adult      the hunter: deep chest, long neck, full armour, two bent storm horns, one row of crystal
#   Evolved    the storm itself: crouched on fists, shoulders above its head, a broken crown, an open core
# All of them keep the ten joints of the first Voltide, so every motion and attack of the game fits. Its legs have joints
# of their own as well (Hips, Leg, Shin, Foot), and `clips` makes the walk in which they step.
# Sizes are the real ones at scale 1: 7.79, 20.96 and 35.9 studs high.
from sculpt import *

HEX = {"Deep": "0A131A", "Skin": "173B46", "Limb": "285967", "Back": "17242F", "Plate": "3A5163", "Light": "82939E", "Pale": "93A4AF",
       "Energy": "00D9FF", "Accent": "1FB4DE", "Spark": "BFFFFF", "Bone": "E6DECB", "Mouth": "4A1730", "Iris": "FFC23C"}
COLORS = {k: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) for k, h in HEX.items()}
HIDE = ("Limb", "Skin", "Skin")        # skin: lighter where the sky reaches it
DARK = ("Skin", "Skin", "Back")
ARMOR = ("Plate", "Back", "Back")


def head(b, at, s, pitch, k):
    """k: open (degrees the jaw stands open), long, wide, horns(), and what the stage adds."""
    m = shift(at) @ rot(pitch, 0, 0)
    W = lambda x, y, z: m @ (V((x * k["wide"], y, z * (k["long"] if z > 1 else 1))) * s)
    D = lambda x, y, z: (m.to_3x3() @ V((x, y, z)))
    stations = [
        (-1.9, [(0, 1.15), (.75, 1.05), (1.35, .6), (1.55, -.15), (1.2, -.95), (.6, -1.1), (0, -1.1)]),
        (-.5, [(0, 1.62), (.95, 1.5), (1.72, .92), (2.02, -.05), (1.62, -1.12), (.8, -1.05), (0, -1.0)]),
        (.75, [(0, 1.62), (.85, 1.56), (1.42, 1.0), (1.82, .12), (1.62, -.86), (.8, -.7), (0, -.6)]),
        (1.9, [(0, 1.22), (.55, 1.2), (.92, .72), (1.3, -.02), (1.34, -.7), (.75, -.5), (0, -.35)]),
        (3.2, [(0, .98), (.42, .95), (.8, .5), (1.05, -.1), (1.12, -.72), (.65, -.5), (0, -.35)]),
        (4.5, [(0, .84), (.36, .78), (.7, .38), (.9, -.2), (.92, -.92), (.5, -.65), (0, -.5)]),
        (5.25, [(0, .4), (.22, .34), (.42, 0), (.55, -.45), (.5, -1.12), (.26, -.95), (0, -.9)]),
    ]
    rows = []
    for z, half in stations:
        rows.append(([W(x, y, z) for x, y in half], [W(-x, y, z) for x, y in half[1:-1]]))
    cols = [["Back", "Back", "Skin", "Skin", "Mouth", "Mouth"], ["Back", "Back", "Skin", "Limb", "Mouth", "Mouth"], ["Back", "Skin", "Deep", "Limb", "Mouth", "Mouth"],
            ["Back", "Skin", "Skin", "Limb", "Mouth", "Mouth"], ["Back", HIDE, "Skin", "Limb", "Mouth", "Mouth"], ["Back", HIDE, "Skin", "Skin", "Mouth", "Mouth"]]
    b.rings("Head", [r + l[::-1] for r, l in rows], [c + c[::-1] for c in cols], ends=("Skin", "Skin"))
    # Lower jaw: heavy at the hinge, a chin that juts. Its rest stands a little open: it breathes storm.
    hinge = V((0, -.75, -.3))
    jm = m @ shift(hinge * s) @ rot(k["open"], 0, 0)
    J = lambda x, y, z: jm @ (V((x * k["wide"], y - hinge.y, (z * (k["long"] if z > 1 else 1)) - hinge.z)) * s)
    jaw = [(-.9, [(0, -.95), (.8, -.95), (1.45, -.95), (1.62, -1.35), (1.15, -1.95), (0, -2.05)]),
           (.6, [(0, -1.0), (.8, -1.0), (1.42, -.92), (1.6, -1.35), (1.05, -2.1), (0, -2.2)]),
           (2.2, [(0, -1.0), (.7, -.98), (1.12, -.82), (1.28, -1.2), (.8, -1.75), (0, -1.88)]),
           (3.7, [(0, -.98), (.55, -.96), (.86, -.8), (1.02, -1.15), (.66, -1.62), (0, -1.75)]),
           (4.75, [(0, -.92), (.32, -.9), (.55, -.72), (.66, -1.05), (.42, -1.62), (0, -1.72)])]
    b.rings("Jaw", [[J(x, y, z) for x, y in h] + [J(-x, y, z) for x, y in h[1:-1]][::-1] for z, h in jaw],
            [c + c[::-1] for c in [["Mouth", "Mouth", "Limb", "Skin", "Back"]] * 4], ends=("Skin", "Skin"))
    # Tongue and throat: what you see between the teeth is dark flesh, never the sky.
    b.rings("Head", [[W(x * w, y, z) for x, y in ((-1, h), (1, h), (1, l), (-1, l))] for z, w, h, l in ((-1.2, 1.2, -.6, -1.5), (.4, 1.15, -.5, -1.6), (1.3, .95, -.5, -1.5))], "Mouth")
    b.rings("Jaw", [[J(x * w, y, z) for x, y in ((-1, h), (0, h + .12), (1, h), (1, -1.3), (-1, -1.3))] for z, w, h in ((-.2, 1.0, -.55), (1.6, .8, -.5), (3.3, .6, -.62), (4.35, .34, -.85))], "Mouth")
    # Chin: a plate that juts, two short spines under it.
    b.solid("Jaw", *slab([J(0, -1.1, 4.95), J(.5, -1.1, 4.7), J(.72, -1.5, 3.7), J(.4, -1.9, 3.2), J(0, -1.95, 3.1), J(-.4, -1.9, 3.2), J(-.72, -1.5, 3.7), J(-.5, -1.1, 4.7)], (jm.to_3x3() @ V((0, -.75, .5))) * s * .2, "Plate", "Back"))
    jd = lambda x, y, z: jm.to_3x3() @ V((x, y, z))
    for sx, _ in SIDES:
        # Teeth cross each other, uneven like those of a crocodile: no even row, or it grins.
        up = [(4.95, .5, -1.02, 1.0), (4.35, .84, -.86, .62), (3.75, .98, -.76, .5), (3.1, 1.04, -.68, .9), (2.5, 1.12, -.66, .5), (1.9, 1.2, -.64, .58), (1.35, 1.32, -.68, .42)]
        dn = [(4.45, .5, -.8, .85), (3.95, .74, -.8, .5), (3.4, .84, -.82, .75), (2.8, .92, -.84, .5), (2.2, 1.02, -.84, .52), (1.6, 1.12, -.86, .4)]
        for z, x, y, h in up[:k.get("teeth", 9)]:
            b.fang("Head", W(sx * x * .93, y, z), D(sx * .12, -1, -.12), h * s * k.get("bite", 1), .15 * s * (.7 + h * .5))
        for z, x, y, h in dn[:k.get("teeth", 9)]:
            b.fang("Jaw", J(sx * x, y, z), jd(sx * .1, 1, -.1), h * s * k.get("bite", 1) * .9, .14 * s * (.7 + h * .5))
        # Eye: small and deep under the brow, a slit of dark in warm light.
        e = W(sx * 1.52, .52, 1.42)
        turn = (pitch - 4, sx * 62, sx * -13)
        b.gem("Head", "Deep", e, (.62 * s, .4 * s, .34 * s), turn)
        b.gem("Head", "Iris", e + D(sx * .18, 0, .09) * s, (.5 * s, .28 * s, .28 * s), turn)
        b.gem("Head", "Deep", e + D(sx * .33, 0, .17) * s, (.07 * s, .24 * s, .16 * s), turn)
        # Brow: one plate from the horn to the nose that hangs over the eye.
        b.solid("Head", *slab([W(sx * 1.75, 1.05, -.35), W(sx * 2.05, 1.22, .5), W(sx * 1.78, .82, 1.95), W(sx * .95, .72, 3.0), W(sx * .4, 1.12, 3.1), W(sx * .55, 1.55, 1.6), W(sx * .95, 1.85, -.1)], D(sx * .35, .9, .1) * s * .26, "Plate", "Back"))
        # Cheekbone, with the first of the light behind it.
        b.solid("Head", *slab([W(sx * 1.78, -.05, 1.1), W(sx * 1.45, .02, 2.1), W(sx * 1.4, -.42, 2.0), W(sx * 1.95, -.95, .1), W(sx * 2.05, -1.0, -.9), W(sx * 2.2, -.2, -.5)], D(sx * .9, .1, .1) * s * .22, "Plate", "Back"))
        # Nostril and the ridge of the snout.
        b.gem("Head", "Deep", W(sx * .56, .02, 4.84), (.09 * s, .12 * s, .24 * s), (pitch - 12, sx * -27, 0))
        # Corner of the jaw: a guard that covers the muscle.
        b.solid("Jaw", *slab([J(sx * 1.6, -1.15, 1.2), J(sx * 1.2, -1.75, 1.5), J(sx * 1.25, -2.1, .3), J(sx * 1.75, -2.0, -1.5), J(sx * 1.75, -1.3, -.8)], jd(sx * .95, -.2, 0) * s * .2, "Plate", "Back"))
    # The mark of the species: a keel of crystal from the nose to the brow, set between two rails of armour.
    for sx in (1, -1):
        b.solid("Head", *slab([W(sx * .1, 1.42, 1.3), W(sx * .58, 1.2, 2.4), W(sx * .5, .95, 4.0), W(sx * .12, .66, 5.0), W(sx * .12, 1.0, 3.6)], D(sx * .3, 1, .1) * s * .18, "Plate", "Back"))
    # A beak of armour closes the snout: no soft nose, the plate runs down between the nostrils to the lip.
    b.solid("Head", *slab([W(0, .98, 4.3), W(.42, .82, 4.35), W(.4, .32, 5.05), W(.2, -.3, 5.42), W(0, -.62, 5.44), W(-.2, -.3, 5.42), W(-.4, .32, 5.05), W(-.42, .82, 4.35)], D(0, .45, .9) * s * .15, "Plate", "Back"))
    kh = k.get("keel", .6)
    for z, y, h, w in ((4.1, .72, .55, 1.0), (3.0, .95, .85, 1.25), (1.7, 1.2, 1.2, 1.55), (.2, 1.45, .95, 1.3)):
        b.crystal("Head", W(0, y, z), D(0, 1, -.15), D(0, .1, 1), h * kh * s * 1.7, w * s, .2 * s, lean=.55, sheath=0)
    return W, D, J, jd


def slab(points, lift, rim="Plate", top="Back", inset=.3):
    """A free plate: points around it, lifted by a vector. Gives what solid wants."""
    n, mid = len(points), sum(points, V()) / len(points)
    lo, hi = [p - lift * .6 for p in points], [p.lerp(mid, inset) + lift for p in points]
    edge = [p + lift * .3 for p in points]
    verts = lo + edge + hi + [mid + lift * 1.25]
    faces, roles = [list(range(n))], ["Deep"]
    for i in range(n):
        j = (i + 1) % n
        faces += [[i, j, n + j, n + i], [n + i, n + j, 2 * n + j, 2 * n + i], [2 * n + i, 2 * n + j, 3 * n]]
        roles += ["Deep", rim, top]
    return verts, faces, roles


def digit(b, joint, base, way, down, long, r, claw, splay=0, n=6, skin="Skin", roles=("Pale", "Pale")):
    """Two bones with a knuckle between them, and the claw set into the last one."""
    base, way, down = V(base), V(way).normalized(), V(down).normalized()
    k = base + way * long * .55 - down * long * .12
    e = base + way * long + down * long * .1
    b.skin(joint, ("Limb", "Skin", "Back"), [(base - way * r * .6, r * .9), (base.lerp(k, .5), r * .86), (k, r * 1.1), (k.lerp(e, .55), r * .84), (e, r * .8)], n=n, ref=-down)
    b.claw(joint, e - way * r * .15, (e - k).normalized(), down, claw, r * .74, roles)


def foot(b, x, ankle, front, w, high, claw, toes=3, yaw=8, joint="FootL", heel=True):
    """ankle: point, front: z where the toes end. The sole lies on y = 0."""
    sx = 1 if x > 0 else -1
    a = V(ankle)
    long = front - a.z
    b.solid(joint, *block([(x - w * .3, high * 1.5, a.z - w * .2), (x + w * .3, high * 1.5, a.z - w * .2), (x + w * .3, high * 1.35, a.z + long * .25), (x - w * .3, high * 1.35, a.z + long * .25)],
                          [(x - w * .26, 0, a.z - w * .4), (x + w * .26, 0, a.z - w * .4), (x + w * .5, 0, a.z + long * .52), (x - w * .5, 0, a.z + long * .52)]), HIDE)
    for i in range(toes):
        t = i / (toes - 1) - .5
        d = V((math.sin(math.radians(yaw * sx + t * 46)), 0, math.cos(math.radians(yaw * sx + t * 46))))
        r = w * .19 * (1.12 if abs(t) < .1 else 1)
        p = V((x + t * w * .66, r * .9, a.z + long * .34))
        tip = long * (.66 if abs(t) < .1 else .56)
        k = p + d * tip * .5 + V((0, r * .35, 0))
        b.skin(joint, ("Limb", "Skin", "Back"), [(p - d * r, r * 1.0, r * 1.15, r * .9), (k, r * 1.08, r * 1.15, r * 1.2), (p + d * tip, r * .82, r * .72, r * .9)], n=6, ref=(0, 1, 0))
        # A plate on every toe, and a claw that takes hold of the street.
        b.plate(joint, [k + V((0, r * 1.2, 0)) + d * f * r + V((d.z, 0, -d.x)) * g * r for f, g in ((-1.1, -.55), (-1.1, .55), (.2, .75), (1.0, 0), (.2, -.75))], r * .32, inset=.3, on=(joint,), away=(0, 1, 0))
        b.claw(joint, p + d * tip * .96, d, (0, -1, 0), claw * (1.1 if abs(t) < .1 else 1), r * .74)
    if heel:
        b.claw(joint, (x - sx * w * .12, high * .5, a.z - w * .3), (sx * -.2, .1, -1), (0, -1, 0), claw * .6, w * .13)


def limbs(b, hips, leg, shin, ankle):
    """The hips and two legs of three joints each, that can step."""
    b.joint("Hips", "Base", hips)
    for s, k in SIDES:
        for n, up, at in (("Leg", "Hips", leg), ("Shin", "Leg" + k, shin), ("Foot", "Shin" + k, ankle)):
            b.joint(n + k, up, (at[0] * s, at[1], at[2]))


FIST = -1.8         # an Evolved steps with its fists around a place this much behind where they hang at rest
LIMBS = ("Arm", "Claw", "Leg", "Shin", "Foot")


def stepping(b):
    """Tells the kit which joints are legs. The Evolved is so heavy that it goes on its fists as well."""
    at = lambda j: b.joints[j]["at"]
    for s, k in SIDES:
        b.leg(k, ("Leg" + k, "Shin" + k, "Foot" + k), at("Foot" + k), 0 if s < 0 else .5)
    if b.id == "Evolved":
        for s, k in SIDES:
            fist = [p for p in b.cloud()["Claw" + k]]
            low = min(p[1] for p in fist)
            ground = [p for p in fist if p[1] < low + 1.2]
            b.leg("H" + k, ("Arm" + k, "Claw" + k), (sum(p[0] for p in ground) / len(ground), low, sum(p[2] for p in ground) / len(ground)), .75 if s < 0 else .25, foot=False)
    return b


def block(top, bottom):
    top, bottom = [V(p) for p in top], [V(p) for p in bottom]
    n = len(top)
    return bottom + top, [list(range(n)), [n + i for i in range(n)]] + [[i, (i + 1) % n, n + (i + 1) % n, n + i] for i in range(n)]


def egg(T):
    raise NotImplementedError("The egg stays the one of the game: the hatching film takes E00 to E05 apart by name.")


def adult(T):
    b = Sculpt("Adult", COLORS, 3)
    limbs(b, (0, 7.9, -1.4), (2.6, 8.0, -1.1), (3.75, 5.0, 1.0), (3.7, 1.7, -0.9))
    b.joint("Chest", "Hips", (0, 7.9, -1.0))
    b.joint("Neck", "Chest", (0, 14.6, 2.9))
    b.joint("Head", "Neck", (0, 17.5, 5.6))
    b.joint("Jaw", "Head", (0, 16.95, 5.7))
    b.joint("Tail", "Hips", (0, 7.4, -2.6))
    for s, k in SIDES:
        b.joint("Arm" + k, "Chest", (4.3 * s, 14.0, 2.0))
        b.joint("Claw" + k, "Arm" + k, (6.0 * s, 10.5, 1.5))
    b.joint("Mouth", "Jaw", (0, 16.6, 9.0))
    b.joint("Crown", "Head", (0, 19.4, 5.4))

    # --- trunk ---
    back = lambda y, z: (0, y, z)
    cols = [ARMOR, HIDE, HIDE, HIDE, "Limb"]
    b.trunk("Hips", [((0, 5.4, -1.5), back(.1, -1), [(0, 1.6), (1.0, 1.4), (1.9, .5), (1.9, -.8), (1.1, -1.7), (0, -1.9)]),
                     ((0, 7.2, -1.4), back(.25, -1), [(0, 2.5), (1.5, 2.2), (2.9, .8), (2.9, -.8), (1.6, -2.0), (0, -2.3)]),
                     ((0, 9.0, -.9), back(.4, -1), [(0, 2.3), (1.3, 2.0), (2.4, .8), (2.4, -.7), (1.5, -1.9), (0, -2.2)])], [cols[:4] + ["Skin"]] * 2)
    b.trunk("Chest", [((0, 8.0, -1.0), back(.4, -1), [(0, 2.1), (1.2, 1.9), (2.2, .8), (2.2, -.7), (1.4, -1.7), (0, -2.0)]),
                      ((0, 10.0, -.3), back(.5, -.87), [(0, 2.9), (1.6, 2.6), (3.0, 1.1), (3.1, -.7), (1.9, -2.2), (0, -2.5)]),
                      ((0, 12.2, .8), back(.55, -.84), [(0, 3.4), (2.1, 3.0), (3.9, 1.4), (3.9, -.9), (2.3, -2.6), (0, -2.8)]),
                      ((0, 14.2, 2.1), back(.62, -.78), [(0, 3.1), (2.0, 2.8), (3.6, 1.4), (3.5, -.6), (2.0, -2.1), (0, -2.4)]),
                      ((0, 15.4, 3.1), back(.66, -.75), [(0, 2.2), (1.4, 1.9), (2.1, .8), (2.0, -.6), (1.2, -1.6), (0, -1.8)])], [cols] * 4)
    b.trunk("Neck", [((0, 14.2, 2.2), back(.7, -.7), [(0, 2.1), (1.2, 1.9), (2.1, .8), (2.1, -.7), (1.2, -1.7), (0, -2.0)]),
                     ((0, 15.9, 3.7), back(.76, -.65), [(0, 2.0), (1.1, 1.75), (1.85, .7), (1.85, -.7), (1.05, -1.6), (0, -1.8)]),
                     ((0, 17.3, 5.2), back(.86, -.5), [(0, 1.6), (.9, 1.4), (1.5, .6), (1.5, -.5), (.9, -1.2), (0, -1.35)])], [cols] * 2)
    for s, k in SIDES:
        S = lambda x, y, z: (x * s, y, z)
        # Breast, side of the back, and the slope from neck to shoulder.
        b.muscle("Chest", HIDE, S(.5, 12.4, 3.6), S(4.2, 13.7, 2.8), 1.35, .7, .45, (.7, .6), ref=(0, .3, 1))
        b.muscle("Chest", HIDE, S(2.0, 9.6, -.6), S(3.9, 13.6, .5), 1.35, .8, .6, (.4, .7), ref=(0, 0, 1))
        b.muscle("Chest", HIDE, S(1.3, 15.6, 2.2), S(4.4, 14.3, 1.4), 1.15, .9, .5, (.7, .7), ref=(0, 1, 0))
        b.muscle("Neck", HIDE, S(1.3, 14.4, 3.2), S(1.1, 17.0, 5.6), .85, .9, .4, (.8, .6), ref=(0, 0, 1))
        # Ribs that show under the skin.
        for i in range(3):
            y = 11.9 - i * 1.05
            b.plate("Chest", [S(3.7 - i * .2, y + .35, -.2), S(3.9 - i * .25, y - .05, 1.3), S(3.0 - i * .3, y - .55, 2.7), S(2.6 - i * .3, y - .85, 2.6), S(3.4 - i * .25, y - .5, .9), S(3.5 - i * .2, y - .2, -.4)], .2, HIDE, "Limb", on=("Chest",), away=S(1, 0, .4))
        for i in range(3):
            y = 11.45 - i * 1.05
            b.channel("Chest", [S(3.7 - i * .2, y + .2, 0), S(3.8 - i * .25, y - .2, 1.3), S(3.0 - i * .25, y - .6, 2.3)], .24, on=("Chest",))
    # Plates down the front, each over the next.
    for i, (y, z, w) in enumerate(((13.2, 4.6, 1.7), (12.0, 4.0, 1.75), (10.9, 3.2, 1.6), (9.8, 2.4, 1.45), (8.7, 1.6, 1.35), (7.6, 1.2, 1.25), (6.5, .6, 1.05))):
        joint = "Chest" if i < 5 else "Hips"
        b.plate(joint, [(-w, y + .35, z), (0, y + .55, z + .4), (w, y + .35, z), (w * .82, y - .5, z), (0, y - .85, z + .3), (-w * .82, y - .5, z)], .24, ("Limb", "Limb", "Skin"), "Plate", on=(joint,), flare=[0, 0, 0, .1, .22, .1], away=(0, .1, 1))
    for i in range(4):
        y, z, w = 14.7 + i * .72, 4.9 + i * .72, 1.15 - i * .1
        b.plate("Neck", [(-w, y + .25, z), (0, y + .35, z + .3), (w, y + .25, z), (w * .8, y - .35, z), (0, y - .6, z), (-w * .8, y - .35, z)], .2, ("Limb", "Limb", "Skin"), "Plate", on=("Neck",), flare=[0, 0, 0, .06, .16, .06], away=(0, -.3, 1))

    # --- legs ---
    for s, k in SIDES:
        S = lambda x, y, z: (x * s, y, z)
        T, C = "Leg" + k, "Shin" + k
        b.skin(T, HIDE, [(S(2.3, 8.9, -1.4), 1.5, 1.7, 1.7), (S(3.0, 7.6, -1.0), 1.95, 2.3, 2.3), (S(3.55, 5.9, .2), 1.65, 1.9, 2.0), (S(3.75, 4.7, 1.1), 1.2, 1.25, 1.35)], n=8)
        b.muscle(T, HIDE, S(3.6, 8.6, -.5), S(3.9, 4.9, 1.8), 1.35, .9, .45, (.5, .5))
        b.muscle(T, DARK, S(3.3, 7.8, -2.6), S(3.6, 4.6, -.1), 1.1, .9, .4, (.6, .4))
        b.skin(C, HIDE, [(S(3.75, 5.2, 1.0), 1.15, 1.2, 1.1), (S(3.75, 4.0, .4), 1.15, .9, 1.35), (S(3.7, 2.7, -.55), .82, .75, .95), (S(3.7, 1.7, -.9), .85, .9, .85)], n=8)
        b.muscle(C, DARK, S(3.8, 4.9, -.1), S(3.7, 2.0, -1.5), .85, .9, .35, (.6, .35))
        foot(b, 3.75 * s, S(3.7, 1.7, -.9), 3.3, 3.0, 1.15, 1.7, joint="Foot" + k)
        # Guards on hip, knee and shin.
        b.plate(T, [S(3.2, 9.4, -1.2), S(4.2, 8.9, .4), S(5.1, 7.5, .7), S(5.2, 6.1, -.1), S(4.9, 6.6, -1.8), S(4.3, 8.3, -2.3)], .3, ARMOR, "Plate", crown=.15, on=(T, "Hips",), flare=[0, 0, 0, .3, .1, 0], away=S(1, .2, 0))
        b.plate(T, [S(3.1, 5.8, 2.6), S(4.4, 5.8, 2.6), S(4.7, 4.9, 2.2), S(3.8, 4.1, 2.0), S(2.9, 4.9, 2.2)], .3, ARMOR, "Plate", crown=.25, on=(T, C,), away=(0, .2, 1))
        b.plate(C, [S(3.1, 4.0, 1.6), S(4.4, 4.0, 1.6), S(4.3, 2.6, .5), S(3.7, 1.9, .3), S(3.1, 2.6, .5)], .22, ARMOR, "Plate", crown=.15, on=(C,), flare=[.1, .1, 0, 0, 0], away=(0, .1, 1))
        b.channel(T, [S(5.0, 5.9, .9), S(4.8, 5.2, 1.1), S(4.4, 4.5, .9)], .2, on=(T,))

    # --- arms ---
    for s, k in SIDES:
        S = lambda x, y, z: (x * s, y, z)
        A, C = "Arm" + k, "Claw" + k
        b.skin(A, HIDE, [(S(3.6, 14.2, 1.9), 1.5, 1.6, 1.5), (S(4.9, 13.2, 1.9), 1.55, 1.6, 1.6), (S(5.6, 11.8, 1.7), 1.2, 1.25, 1.35), (S(6.0, 10.4, 1.5), 1.0, 1.0, 1.05)], n=8)
        b.muscle(A, HIDE, S(4.3, 15.0, 1.9), S(6.1, 11.6, 1.8), 1.3, 1.05, .35, (.6, .3))
        b.muscle(A, HIDE, S(5.1, 13.2, 2.9), S(5.9, 10.8, 2.3), .8, .9, .5, (.5, .5))
        b.muscle(A, DARK, S(5.2, 13.2, .6), S(6.0, 10.6, .7), .85, .9, .4, (.5, .5))
        b.skin(C, HIDE, [(S(6.0, 10.9, 1.1), .95, 1.0, 1.0), (S(6.15, 9.8, 2.2), 1.4, 1.3, 1.4), (S(6.1, 8.6, 3.5), 1.05, 1.0, 1.1), (S(6.0, 7.8, 4.3), .8, .75, .8)], n=8, ref=(0, .7, .7))
        b.muscle(C, HIDE, S(6.7, 10.6, 1.6), S(6.4, 8.3, 3.9), .8, .9, .3, (.5, .4), ref=(0, .7, .7))
        # Hand: a broad back, three fingers and a thumb.
        b.skin(C, HIDE, [(S(6.0, 8.0, 4.1), .8, .7, .7), (S(5.95, 7.3, 4.8), 1.15, .7, .75), (S(5.85, 6.7, 5.4), 1.15, .6, .65)], n=8, ref=(0, .7, .7))
        for i in range(3):
            t = i - 1
            digit(b, C, S(5.85 + t * .72, 6.75 - abs(t) * .05, 5.35), S(t * .28, -.62, .72), (0, -.75, -.65), 1.4 - abs(t) * .12, .43, 2.05)
        digit(b, C, S(5.1, 7.2, 4.6), S(-.75, -.6, .5), (0, -.8, -.5), 1.05, .4, 1.6)
        # Shoulder: two plates that slide over each other, the lower one ends in a spike of the bone itself.
        b.plate(A, [S(3.4, 15.7, 3.0), S(5.0, 15.0, 3.3), S(6.4, 13.4, 2.8), S(6.8, 12.3, 1.6), S(6.4, 13.2, .1), S(4.8, 15.0, .1), S(3.4, 15.9, 1.0)], .36, ARMOR, "Plate", crown=.3, inset=.22, on=(A,), flare=[0, 0, .15, .45, .15, 0, 0], away=S(.75, .75, .1))
        b.plate(A, [S(3.0, 16.3, 2.7), S(4.4, 15.9, 3.0), S(5.6, 14.8, 2.6), S(6.0, 14.2, 1.5), S(5.5, 14.8, .4), S(4.2, 16.0, .3)], .34, ARMOR, "Plate", crown=.35, inset=.22, on=(A,), flare=[.25, .25, .35, .7, .35, .25], away=S(.6, .85, .1))
        b.crystal(A, S(4.7, 15.5, 1.5), S(.6, 1, -.6), (0, .4, 1), 2.6, 1.3, .3, lean=.2, side=S(1, -.6, 0))
        b.crystal(A, S(6.0, 14.2, 1.3), S(1, .7, -.6), (0, .4, 1), 1.7, 1.0, .26, lean=.2, side=S(.7, -1, 0))
        # Guard on the forearm, with its groove of light.
        b.plate(C, [S(6.5, 11.0, .6), S(7.4, 10.2, 1.5), S(7.2, 8.9, 3.1), S(6.5, 8.0, 4.4), S(6.0, 8.6, 4.4), S(6.3, 10.0, 2.9)], .26, ARMOR, "Plate", crown=.12, on=(C,), flare=[.5, .1, 0, 0, 0, 0], away=S(.8, .5, .4))
        b.channel(C, [S(7.4, 9.9, 1.9), S(7.2, 9.1, 2.8), S(6.8, 8.4, 3.7)], .17, on=(C,))

    # --- head ---
    W, D, J, jd = head(b, (0, 17.75, 5.9), .93, 14, {"open": 7, "long": 1.0, "wide": .98})
    for s, k in SIDES:
        S = lambda x, y, z: W(x * s, y, z)
        # The storm horns: out of a socket in the skull, back, and then a break upwards like lightning.
        b.skin("Head", ("Plate", "Back", "Back"), [(S(.9, .7, .1), .95), (S(1.25, 1.4, -.5), .98), (S(1.6, 1.85, -1.3), .84)], n=6)
        b.horn("Head", [S(1.25, 1.5, -.6), S(1.95, 2.15, -2.0), S(2.45, 2.15, -3.3), S(2.6, 2.95, -4.1), S(3.2, 3.9, -6.8)], [.82, .7, .54, .4, 0], ["Back", "Back", "Light", "Pale"], n=5, flat=1.2)
        # Cheek: two spines of the jaw joint that lie back along the neck, gills of light between them.
        for i, (y, z, l) in enumerate(((-.2, -1.0, 2.1), (-1.1, -1.0, 1.7))):
            b.horn("Head", [S(1.7, y, z), S(2.2, y + .1, z - l * .5), S(2.35, y + .35 - i * .5, z - l)], [.42, .3, 0], ["Back", "Light"], n=4)
        b.channel("Head", [S(1.5, .25, -.4), S(1.7, .15, -1.1), S(1.6, .1, -1.8)], .15, on=("Head",))
    # --- crystals: one row, highest over the shoulders ---
    row = [("Neck", (0, 18.2, 3.9), (0, .8, -.6), 1.7, 1.1), ("Neck", (0, 17.0, 2.3), (0, .74, -.67), 3.0, 1.6), ("Chest", (0, 15.8, .7), (0, .74, -.67), 5.2, 2.4), ("Chest", (0, 14.0, -1.5), (0, .7, -.71), 6.3, 2.8),
           ("Chest", (0, 11.8, -2.9), (0, .55, -.83), 5.2, 2.6), ("Chest", (0, 9.8, -3.5), (0, .55, -.83), 3.8, 2.1)]
    for joint, at, up, h, w in row:
        at, _ = b.near(at, (joint,))
        up = V(up)
        b.crystal(joint, at - up * .1, up, (0, -up.z, up.y), h, w, .3 + h * .06)
        for s, _ in SIDES:
            b.plate(joint, [at + V((s * x, 0, 0)) + V((0, -up.z, up.y)) * a for x, a in ((.35, .75), (1.3, .5), (1.75, -.2), (1.2, -.75), (.35, -.8))], .26, ARMOR, "Plate", on=(joint,), flare=[0, 0, .2, .1, 0], away=up + V((s * .6, 0, 0)))

    # --- tail ---
    path = [((0, 7.5, -2.0), 2.35, 2.3), ((0, 6.5, -4.6), 1.95, 1.9), ((0, 5.0, -7.4), 1.5, 1.5), ((.1, 3.6, -10.2), 1.12, 1.15), ((.45, 2.6, -13.0), .8, .85), ((1.0, 2.4, -15.4), .55, .6), ((1.6, 3.0, -17.4), .32, .36)]
    tail(b, path, 6, .27, first=1.9)
    e, w = V(path[-1][0]), (V(path[-1][0]) - V(path[-2][0])).normalized()
    b.crystal("Tail", e - w * .5, w, (0, 1, -.2), 3.6, 1.9, .34, lean=-.3, sheath=.16)
    b.stance({"Chest": (23, 0, 0), "Neck": (-17, 0, 0), "Head": (-1, 0, 0), "Jaw": (0, 0, 0), "ArmL": (-12, 0, -7), "ArmR": (-12, 0, 7), "ClawL": (-32, 0, 14), "ClawR": (-32, 0, -14), "Tail": (4, 0, 0)})
    return stepping(b.fit(HEIGHT["Adult"]).thin(THIN["Adult"]).twin(LIMBS))


def tail(b, path, crystals, glow, joint="Tail", plates=True, first=1.5):
    b.skin(joint, HIDE, [(p, x, y, y * .95) for p, x, y in path], n=8, ref=(0, 1, 0))
    n = len(path)

    def along(u):
        i = min(n - 2, int(u))
        f = u - i
        p, q = path[i], path[i + 1]
        return V(p[0]).lerp(V(q[0]), f), lerp(p[1], q[1], f), lerp(p[2], q[2], f), (V(q[0]) - V(p[0])).normalized()
    for i in range(crystals):
        u = .35 + i * (n - 1.75) / (crystals - 1) if crystals > 1 else .5
        p, x, y, t = along(u)
        side = V((1, 0, 0))
        up = side.cross(t)
        up = up if up.y > 0 else -up
        if plates:
            # A collar over every joint of the tail: middle plate and two flanks.
            for s in (1, -1):
                b.plate(joint, [p + up * y + side * s * .02 - t * y * .7, p + up * y * .8 + side * s * x * .8 - t * y * .6, p + side * s * x * 1.1 - t * y * .35, p + side * s * x * 1.05 + up * y * .1 + t * y * .25, p + up * y * .8 + side * s * x * .75 + t * y * .45, p + up * y * 1.1 + side * s * .02 + t * y * .75],
                        .14 + y * .09, ARMOR, "Plate", on=(joint,), flare=[0, 0, 0, y * .1, y * .14, y * .2], away=up + side * s * .8)
        h = y * first * (1 - i * .05)
        b.crystal(joint, p + up * y * .95, (up - t * -.35).normalized(), -t, h, y * 1.05, y * .2 + .06)
        for s in (1, -1):
            if i < crystals - 1:
                q, x2, y2, _ = along(u + (n - 1.75) / (crystals - 1) * .55)
                b.channel(joint, [q + side * s * x2 * 1.1 + up * y2 * .28 - t * y2 * .3, q + side * s * x2 * 1.1 - up * y2 * .05, q + side * s * x2 * 1.0 - up * y2 * .4 + t * y2 * .25], max(.09, y2 * glow * .5), on=(joint,))


def evolved(T):
    b = Sculpt("Evolved", COLORS, 5)
    limbs(b, (0, 12.0, -4.2), (4.6, 12.2, -3.8), (6.9, 8.2, 1.3), (6.9, 3.0, -2.6))
    b.joint("Chest", "Hips", (0, 12.4, -3.6))
    b.joint("Neck", "Chest", (0, 22.2, 7.4))
    b.joint("Head", "Neck", (0, 23.4, 11.6))
    b.joint("Jaw", "Head", (0, 22.3, 11.7))
    b.joint("Tail", "Hips", (0, 11.2, -6.4))
    for s, k in SIDES:
        b.joint("Arm" + k, "Chest", (7.0 * s, 21.4, 5.2))
        b.joint("Claw" + k, "Arm" + k, (9.6 * s, 14.4, 3.6))
    b.joint("Mouth", "Jaw", (0, 21.2, 17.4))
    b.joint("Crown", "Head", (0, 26.4, 11.0))

    back = lambda y, z: (0, y, z)
    cols = [ARMOR, HIDE, HIDE, HIDE, "Limb"]
    b.trunk("Hips", [((0, 8.0, -4.6), back(.2, -1), [(0, 2.8), (1.8, 2.4), (3.0, .9), (3.0, -1.2), (1.8, -2.8), (0, -3.1)]),
                     ((0, 11.0, -4.8), back(.45, -.9), [(0, 4.2), (2.4, 3.7), (4.6, 1.4), (4.6, -1.2), (2.6, -3.2), (0, -3.6)]),
                     ((0, 14.0, -3.2), back(.6, -.8), [(0, 3.9), (2.2, 3.4), (4.0, 1.4), (4.0, -1.2), (2.5, -3.1), (0, -3.5)])], [cols[:4] + ["Skin"]] * 2)
    b.trunk("Chest", [((0, 12.6, -3.6), back(.6, -.8), [(0, 3.6), (2.0, 3.2), (3.7, 1.3), (3.7, -1.1), (2.3, -2.8), (0, -3.2)]),
                      ((0, 15.6, -1.4), back(.68, -.73), [(0, 4.8), (2.7, 4.3), (5.1, 1.8), (5.2, -1.2), (3.1, -3.6), (0, -4.0)]),
                      ((0, 18.8, 1.6), back(.76, -.65), [(0, 5.7), (3.5, 5.0), (6.6, 2.3), (6.6, -1.5), (3.9, -4.3), (0, -4.6)]),
                      ((0, 21.2, 4.9), back(.84, -.54), [(0, 5.4), (3.6, 4.8), (6.4, 2.2), (6.2, -1.2), (3.5, -3.7), (0, -4.1)]),
                      ((0, 22.4, 7.6), back(.9, -.44), [(0, 3.9), (2.5, 3.4), (4.0, 1.4), (3.7, -1.1), (2.1, -2.7), (0, -3.0)])], [cols] * 4)
    b.trunk("Neck", [((0, 21.6, 5.8), back(.9, -.44), [(0, 4.1), (2.3, 3.6), (3.8, 1.4), (3.7, -1.2), (2.1, -2.9), (0, -3.4)]),
                     ((0, 22.9, 9.0), back(.95, -.3), [(0, 3.4), (1.9, 3.0), (3.1, 1.2), (3.0, -1.2), (1.7, -2.6), (0, -2.9)]),
                     ((0, 23.4, 11.4), back(1, -.1), [(0, 2.5), (1.4, 2.2), (2.3, .9), (2.2, -.9), (1.3, -2.0), (0, -2.2)])], [cols] * 2)
    for s, k in SIDES:
        S = lambda x, y, z: (x * s, y, z)
        b.muscle("Chest", HIDE, S(.9, 18.0, 7.0), S(6.6, 20.6, 6.0), 2.5, .75, .45, (.7, .6), ref=(0, .2, 1))
        b.muscle("Chest", HIDE, S(3.4, 14.4, -2.2), S(6.4, 21.0, 2.0), 2.4, .8, .6, (.4, .7))
        b.muscle("Chest", HIDE, S(2.0, 24.2, 6.4), S(7.4, 22.8, 4.0), 2.1, .95, .5, (.7, .7), ref=(0, 1, 0))
        b.muscle("Neck", HIDE, S(2.6, 21.6, 7.4), S(1.7, 23.2, 12.0), 1.5, .95, .4, (.8, .6), ref=(0, 1, 0))
        b.muscle("Neck", HIDE, S(1.9, 24.8, 6.4), S(1.1, 25.0, 11.2), 1.2, .9, .4, (.8, .6), ref=(0, 1, 0))
        for i in range(4):
            y, z = 18.9 - i * 1.55, 2.9 - i * 1.25
            b.plate("Chest", [S(6.7, y + .9, z - 1.5), S(6.8, y - .1, z + .7), S(5.0, y - 1.2, z + 2.9), S(4.4, y - 1.8, z + 2.6), S(6.2, y - .9, z + .2), S(6.4, y + .1, z - 1.9)], .34, HIDE, "Limb", on=("Chest",), away=S(1, -.1, .3))
        for i in range(4):
            y, z = 18.1 - i * 1.55, 2.6 - i * 1.25
            b.channel("Chest", [S(6.7, y + .7, z - 1.0), S(6.7, y - .3, z + .7), S(5.0, y - 1.3, z + 2.6)], .42, on=("Chest",))
    # The open core: the breastbone has split, and the storm shows.
    for i, (y, z, w) in enumerate(((13.4, 2.8, 2.8), (11.7, .8, 2.6), (10.1, -.4, 2.3), (8.7, -1.0, 2.0), (7.4, -1.6, 1.6))):
        joint = "Chest" if i < 1 else "Hips"
        b.plate(joint, [(-w, y + .6, z), (0, y + .9, z + .6), (w, y + .6, z), (w * .8, y - .9, z), (0, y - 1.5, z + .4), (-w * .8, y - .9, z)], .42, ("Limb", "Limb", "Skin"), "Plate", on=(joint,), flare=[0, 0, 0, .2, .45, .2], away=(0, -.35, 1))
    c, n = b.near((0, 16.6, 8.6), ("Chest",))
    n = V((0, -.25, 1)).normalized()
    u = V((0, 1, .25)).normalized()
    F = lambda x, y, o=0: c + V((x * 1.35, 0, 0)) + u * y * 1.25 + n * o * 1.2
    b.solid("Chest", [F(0, 2.5, -.5), F(1.25, .9, -.5), F(.95, -1.2, -.5), F(0, -2.6, -.5), F(-.95, -1.2, -.5), F(-1.25, .9, -.5), F(0, .3, 1.35)], [[i, (i + 1) % 6, 6] for i in range(6)] + [list(range(6))], ["Energy", "Accent", "Energy", "Energy", "Accent", "Energy", "Deep"])
    for sx in (1, -1):
        b.solid("Chest", *slab([F(sx * .2, 2.9, .2), F(sx * 1.6, 2.6, -.2), F(sx * 3.2, 1.7, -.6), F(sx * 2.9, .2, -.4), F(sx * 1.35, .85, .45)], n * .5 + V((sx * .15, 0, 0)), "Plate", "Back"))
        b.solid("Chest", *slab([F(sx * 1.4, .6, .45), F(sx * 2.9, 0, -.3), F(sx * 2.5, -1.6, -.4), F(sx * 1.6, -2.9, -.2), F(sx * .15, -3.0, .2), F(sx * 1.05, -1.3, .45)], n * .5 + V((sx * .15, 0, 0)), "Plate", "Back"))
    for i in range(4):
        y, z, w = 19.6 + i * .5, 9.0 + i * 1.15, 1.9 - i * .18
        b.plate("Neck", [(-w, y, z - .3), (0, y + .2, z), (w, y, z - .3), (w * .85, y - .2, z + .8), (0, y - .3, z + 1.2), (-w * .85, y - .2, z + .8)], .32, ("Limb", "Limb", "Skin"), "Plate", on=("Neck",), flare=[.1, .3, .1, 0, 0, 0], away=(0, -1, .3))

    for s, k in SIDES:
        S = lambda x, y, z: (x * s, y, z)
        T, C = "Leg" + k, "Shin" + k
        b.skin(T, HIDE, [(S(3.6, 13.6, -4.6), 2.6, 3.0, 3.0), (S(5.2, 11.8, -3.4), 3.3, 3.8, 3.9), (S(6.4, 9.6, -.8), 2.9, 3.2, 3.4), (S(6.9, 7.8, 1.2), 2.1, 2.1, 2.3)], n=8)
        b.muscle(T, HIDE, S(6.2, 13.4, -2.4), S(7.2, 8.0, 2.6), 2.3, .95, .45, (.5, .5))
        b.muscle(T, DARK, S(5.6, 12.0, -6.4), S(6.7, 7.4, -1.0), 2.0, .9, .4, (.6, .4))
        b.skin(C, HIDE, [(S(6.9, 8.6, 1.1), 2.0, 2.0, 1.9), (S(6.95, 6.6, -.2), 2.0, 1.5, 2.3), (S(6.9, 4.6, -2.0), 1.45, 1.3, 1.7), (S(6.9, 3.0, -2.8), 1.55, 1.6, 1.5)], n=8)
        b.muscle(C, DARK, S(7.0, 8.0, -.8), S(6.9, 3.4, -3.8), 1.5, .95, .35, (.6, .35))
        foot(b, 7.0 * s, S(6.9, 3.0, -2.6), 4.8, 5.2, 2.0, 3.3, joint="Foot" + k)
        for lift, pts in ((.55, [S(5.4, 15.4, -4.2), S(7.4, 14.8, -1.4), S(9.0, 12.2, -.2), S(9.2, 9.8, -1.4), S(8.8, 10.6, -4.4), S(7.4, 13.8, -5.8)]), (.5, [S(5.0, 16.4, -4.0), S(6.8, 16.0, -1.8), S(8.0, 14.4, -1.2), S(8.2, 13.0, -2.6), S(7.8, 13.6, -4.8), S(6.2, 15.6, -5.4)])):
            b.plate(T, pts, lift, ARMOR, "Plate", crown=.3, on=(T, "Hips",), flare=[.3, .2, .3, .9, .4, .3], away=S(1, .35, 0))
        b.plate(T, [S(5.7, 9.8, 3.2), S(8.0, 9.8, 3.2), S(8.6, 8.2, 2.8), S(7.0, 6.4, 2.2), S(5.4, 8.2, 2.8)], .55, ARMOR, "Plate", crown=.7, on=(T, C,), away=(0, .25, 1))
        b.horn(T, [S(7.0, 8.8, 3.4), S(7.1, 9.3, 4.8), S(7.2, 10.6, 5.8)], .7, ["Back", "Light"], n=4)
        b.plate(C, [S(5.8, 6.8, 2.0), S(8.1, 6.8, 2.0), S(8.0, 4.6, .2), S(6.9, 3.2, -.4), S(5.8, 4.6, .2)], .42, ARMOR, "Plate", crown=.3, on=(C,), flare=[.3, .3, 0, 0, 0], away=(0, .1, 1))
        b.channel(T, [S(9.0, 9.6, .8), S(8.8, 8.4, 1.4), S(8.2, 7.2, 1.2)], .36, on=(T,))
        b.channel(C, [S(8.8, 6.8, -.6), S(8.6, 5.6, -1.4), S(8.2, 4.4, -2.2)], .3, on=(C,))

    for s, k in SIDES:
        S = lambda x, y, z: (x * s, y, z)
        A, C = "Arm" + k, "Claw" + k
        b.skin(A, HIDE, [(S(5.6, 22.0, 5.0), 2.6, 2.8, 2.6), (S(7.8, 20.2, 5.0), 2.7, 2.8, 2.8), (S(9.0, 17.2, 4.2), 2.2, 2.3, 2.4), (S(9.6, 14.2, 3.6), 1.8, 1.8, 1.9)], n=8)
        b.muscle(A, HIDE, S(6.8, 23.4, 5.0), S(9.8, 16.6, 4.6), 2.4, 1.05, .35, (.6, .3))
        b.muscle(A, HIDE, S(8.0, 20.2, 6.8), S(9.4, 15.0, 5.2), 1.5, .95, .5, (.5, .5))
        b.muscle(A, DARK, S(8.2, 20.4, 2.6), S(9.6, 14.6, 2.0), 1.6, .95, .4, (.5, .5))
        # Forearms thicker than the upper arms: it walks into buildings with these.
        b.skin(C, HIDE, [(S(9.6, 15.2, 3.0), 1.8, 1.9, 1.9), (S(9.9, 12.9, 4.8), 2.65, 2.5, 2.7), (S(9.7, 10.6, 6.9), 2.2, 2.1, 2.3), (S(9.4, 8.8, 8.3), 1.6, 1.5, 1.6)], n=8, ref=(0, .7, .7))
        b.muscle(C, HIDE, S(10.9, 14.6, 3.8), S(10.2, 9.8, 7.6), 1.5, .95, .3, (.5, .4), ref=(0, .7, .7))
        b.muscle(C, DARK, S(8.6, 14.0, 3.6), S(8.8, 9.6, 7.2), 1.3, .95, .35, (.5, .4), ref=(0, .7, .7))
        b.skin(C, HIDE, [(S(9.4, 9.2, 8.0), 1.6, 1.4, 1.4), (S(9.3, 7.6, 9.2), 2.3, 1.4, 1.5), (S(9.1, 6.5, 10.1), 2.3, 1.2, 1.3)], n=8, ref=(0, .7, .7))
        for i in range(3):
            t = i - 1
            digit(b, C, S(9.1 + t * 1.45, 6.6 - abs(t) * .1, 10.0), S(t * .3, -.62, .72), (0, -.7, -.7), 2.7 - abs(t) * .25, .86, 4.3)
        digit(b, C, S(7.5, 7.5, 8.7), S(-.6, -.7, .5), (0, -.7, -.6), 2.1, .8, 3.3)
        # Three plates over the shoulder, the storm stands out of the highest.
        for i, (d, lift) in enumerate(((0, .6), (1.7, .6), (3.4, .6))):
            y, x = d * .95, d * .85
            b.plate(A, [S(6.0 - x * .7, 23.6 + y * .6, 7.6), S(9.0 - x, 21.6 + y, 7.8), S(11.0 - x, 18.8 + y, 6.6), S(11.6 - x, 17.0 + y, 4.6), S(11.0 - x, 18.6 + y, 2.6), S(8.6 - x, 21.8 + y, 1.8), S(5.8 - x * .6, 24.0 + y * .6, 2.6)],
                    lift, ARMOR, "Plate", crown=.35, inset=.2, on=(A,), flare=[i * .5, i * .5, i * .45, .9 + i * .35, i * .45, i * .5, i * .5], away=S(.75, .75, 0))
        for x, y, z, h, w, out in ((6.4, 25.0, 4.4, 7.4, 2.9, .42), (8.4, 23.4, 4.0, 5.2, 2.4, .6), (10.0, 21.4, 3.6, 3.2, 1.8, .8)):
            b.crystal(A, S(x, y, z), S(out, 1, -.45), (0, .3, 1), h, w, .55, lean=.25, sheath=.22, side=S(1, -out, 0))
        # Forearm: armour in two pieces and a saw of crystal behind it.
        b.plate(C, [S(10.4, 15.6, 2.0), S(12.0, 14.0, 3.6), S(11.9, 12.2, 5.4), S(11.0, 11.2, 7.0), S(10.0, 12.4, 6.6), S(10.4, 14.4, 4.6)], .5, ARMOR, "Plate", crown=.25, on=(C,), flare=[1.1, .5, 0, 0, 0, .3], away=S(.8, .5, .4))
        b.plate(C, [S(10.8, 11.9, 5.4), S(11.6, 10.8, 6.4), S(11.0, 9.0, 8.4), S(9.8, 8.2, 9.4), S(9.2, 9.4, 9.2), S(9.8, 11.2, 7.6)], .42, ARMOR, "Plate", crown=.2, on=(C,), flare=[.5, .2, 0, 0, 0, .2], away=S(.7, .5, .5))
        b.channel(C, [S(12.0, 13.4, 4.2), S(11.8, 11.8, 5.6), S(11.0, 10.0, 7.2)], .36, on=(C,))
        for i, (u, h) in enumerate(((0, 4.6), (.45, 3.5), (.85, 2.5))):
            p = V(S(10.6, 14.4, 2.2)).lerp(V(S(10.4, 10.2, 5.8)), u)
            b.crystal(C, p, S(.2, .3, -1), (0, -.8, .55), h, 1.7 - i * .2, .4, lean=-.3, sheath=.24, side=S(1, 0, .4))

    W, D, J, jd = head(b, (0, 23.6, 12.0), 1.5, 16, {"open": 12, "long": 1.06, "wide": 1.06, "keel": 1.0, "bite": 1.15})
    for s, k in SIDES:
        S = lambda x, y, z: W(x * s, y, z)
        b.skin("Head", ("Plate", "Back", "Back"), [(S(.9, .7, .1), 1.5), (S(1.3, 1.4, -.4), 1.6), (S(1.75, 2.0, -1.3), 1.45)], n=6)
        # The crown: horns that broke twice while they grew, each with a branch of its own.
        b.horn("Head", [S(1.35, 1.5, -.5), S(2.3, 2.5, -1.9), S(3.2, 2.6, -3.3), S(3.6, 3.7, -4.3), S(4.7, 5.0, -7.6)], [1.2, 1.04, .8, .58, 0], ["Back", "Back", "Light", "Pale"], n=5, flat=1.25)
        b.horn("Head", [S(3.0, 2.7, -3.0), S(3.7, 3.7, -3.0), S(4.0, 5.1, -3.6)], [.66, .44, 0], ["Light", "Pale"], n=4)
        b.horn("Head", [S(1.75, 1.2, .5), S(2.4, 1.6, -.1), S(2.9, 2.6, -.5)], [.42, .32, 0], ["Back", "Light"], n=4)
        for i, (y, z, l) in enumerate(((.3, -1.0, 3.0), (-.5, -1.0, 2.7), (-1.2, -1.0, 2.1))):
            b.horn("Head", [S(1.8, y, z), S(2.6, y + .1, z - l * .5), S(2.9, y + .5 - i * .5, z - l)], [.62, .44, 0], ["Back", "Light"], n=4)
        b.channel("Head", [S(1.5, .1, -.6), S(1.8, 0, -1.1), S(1.7, -.1, -1.8)], .26, on=("Head",))
        # Tusks of the lower jaw, outside the bite.
        b.horn("Jaw", [J(s * 1.3, -1.5, 2.0), J(s * 1.75, -1.1, 3.0), J(s * 1.6, -.1, 3.9)], [.5, .4, 0], ["Back", "Light"], n=5)
        b.horn("Jaw", [J(s * 1.4, -1.8, .6), J(s * 1.9, -2.3, .2), J(s * 2.1, -2.7, -1.0)], [.5, .36, 0], ["Back", "Light"], n=4)
    # --- crystals: a mountain range. One row in the middle, one over each shoulder blade.
    row = [("Neck", (0, 26.6, 9.6), (0, .95, -.3), 3.4, 2.0), ("Neck", (0, 26.6, 7.0), (0, .95, -.3), 6.8, 3.1), ("Chest", (0, 26.6, 4.2), (0, .95, -.3), 10.8, 4.3), ("Chest", (0, 24.8, .8), (0, .9, -.44), 13.4, 5.2),
           ("Chest", (0, 22.2, -2.2), (0, .8, -.6), 11.6, 4.8), ("Chest", (0, 18.8, -5.0), (0, .7, -.71), 8.6, 4.0), ("Hips", (0, 15.4, -7.2), (0, .62, -.78), 5.8, 3.2)]
    for joint, at, up, h, w in row:
        at, _ = b.near(at, (joint,))
        up = V(up).normalized()
        fore = V((0, -up.z, up.y))
        b.crystal(joint, at - up * .3, up, fore, h, w, .5 + h * .06)
        for s, _ in SIDES:
            b.plate(joint, [at + V((s * x, 0, 0)) + fore * a for x, a in ((.6, 1.4), (2.2, 1.1), (3.2, -.2), (2.1, -1.5), (.6, -1.6))], .5, ARMOR, "Plate", on=(joint,), flare=[0, 0, .5, .3, 0], away=up + V((s * .6, 0, 0)))
    for s, _ in SIDES:
        for x, y, z, h, w in ((3.6, 24.6, 3.2, 7.4, 3.1), (4.1, 21.8, -.8, 8.4, 3.4), (3.5, 18.4, -3.6, 5.8, 2.8)):
            at, _ = b.near((x * s, y, z), ("Chest",))
            up = V((s * .48, .75, -.6)).normalized()
            b.crystal("Chest", at - up * .3, up, (0, .6, .75), h, w, .55, side=(1, -s * .5, 0))

    path = [((0, 11.8, -5.2), 4.3, 4.2), ((0, 9.6, -8.6), 3.7, 3.5), ((.3, 6.8, -12.0), 3.0, 2.8), ((1.1, 4.7, -15.0), 2.3, 2.2), ((2.5, 4.0, -17.6), 1.65, 1.65), ((4.2, 4.8, -19.3), 1.15, 1.2), ((5.6, 6.8, -20.0), .75, .8)]
    tail(b, path, 6, .3, first=1.75)
    e, w = V(path[-1][0]), (V(path[-1][0]) - V(path[-2][0])).normalized()
    side = V((1, 0, 0))
    for turn, h, wd in ((0, 6.6, 2.8), (.8, 4.4, 2.0), (-.8, 4.4, 2.0)):
        b.crystal("Tail", e - w * .6, (w + side * turn).normalized(), (0, .3, -1), h, wd, .5, lean=-.2, sheath=.22)
    b.stance({"Chest": (17, 0, 0), "Neck": (-4, 0, 0), "Head": (-6, 0, 0), "ArmL": (-17, 0, 2), "ArmR": (-17, 0, -2), "ClawL": (-17, 0, 3), "ClawR": (-17, 0, -3), "Tail": (-6, 0, 0)})
    return stepping(b.fit(HEIGHT["Evolved"]).thin(THIN["Evolved"]).twin(LIMBS))


def hatchling(T):
    b = Sculpt("Hatchling", COLORS, 7)
    limbs(b, (0, 1.75, -0.4), (0.85, 1.75, -0.25), (1.2, 1.15, 0.2), (1.26, 0.5, -0.05))
    b.joint("Chest", "Hips", (0, 1.9, -.5))
    b.joint("Neck", "Chest", (0, 3.5, .1))
    b.joint("Head", "Neck", (0, 4.2, .4))
    b.joint("Jaw", "Head", (0, 4.05, .75))
    b.joint("Tail", "Hips", (0, 1.7, -1.0))
    for s, k in SIDES:
        b.joint("Arm" + k, "Chest", (1.05 * s, 3.2, .3))
        b.joint("Claw" + k, "Arm" + k, (1.6 * s, 2.55, .75))
    b.joint("Mouth", "Jaw", (0, 4.0, 2.4))
    b.joint("Crown", "Head", (0, 6.9, .2))
    back = lambda y, z: (0, y, z)
    cols = [HIDE, HIDE, HIDE, "Light", "Light"]
    # A pear of a body with a soft pale belly.
    b.trunk("Hips", [((0, .75, -.3), back(.1, -1), [(0, .8), (.55, .7), (.95, .2), (.95, -.4), (.5, -.85), (0, -.95)]),
                     ((0, 1.6, -.35), back(.2, -1), [(0, 1.15), (.75, 1.0), (1.35, .3), (1.35, -.4), (.75, -1.1), (0, -1.25)]),
                     ((0, 2.4, -.25), back(.3, -.95), [(0, 1.05), (.7, .95), (1.2, .3), (1.2, -.4), (.65, -1.05), (0, -1.2)])], [cols] * 2)
    b.trunk("Chest", [((0, 2.0, -.3), back(.25, -.97), [(0, 1.05), (.7, .95), (1.22, .3), (1.22, -.4), (.65, -1.05), (0, -1.2)]),
                      ((0, 2.9, -.05), back(.3, -.95), [(0, .95), (.65, .85), (1.1, .3), (1.05, -.35), (.6, -.9), (0, -1.0)]),
                      ((0, 3.7, .15), back(.35, -.94), [(0, .75), (.5, .65), (.8, .2), (.78, -.3), (.45, -.65), (0, -.75)])], [cols] * 2)
    b.skin("Neck", HIDE, [((0, 3.4, .05), .72, .68), ((0, 4.2, .35), .72, .7)], n=8)
    # Head: half of all there is of it. Round at the back, cheeks, a short soft snout.
    H = lambda x, y, z: V((x, 5.05 + y, .55 + z))
    skull = [(-1.45, [(0, .55), (.45, .5), (.85, .2), (.9, -.2), (.6, -.55), (0, -.65)]),
             (-.85, [(0, 1.15), (.8, 1.02), (1.42, .45), (1.5, -.25), (1.0, -.8), (0, -.9)]),
             (0, [(0, 1.42), (.95, 1.28), (1.68, .6), (1.78, -.25), (1.25, -.85), (0, -.85)]),
             (.75, [(0, 1.25), (.85, 1.1), (1.45, .5), (1.62, -.2), (1.25, -.5), (0, -.6)]),
             (1.3, [(0, .66), (.56, .55), (.92, .15), (1.06, -.3), (.88, -.62), (0, -.66)]),
             (1.85, [(0, .28), (.4, .22), (.66, -.02), (.76, -.36), (.6, -.7), (0, -.68)]),
             (2.12, [(0, .02), (.24, -.02), (.4, -.18), (.46, -.38), (.36, -.58), (0, -.6)])]
    hc = [["Limb", "Limb", "Skin", "Skin", "Skin"], ["Limb", "Limb", "Skin", "Skin", "Skin"], ["Limb", "Skin", "Skin", "Skin", "Mouth"], ["Limb", "Skin", "Skin", "Limb", "Mouth"], ["Limb", "Limb", "Limb", "Limb", "Mouth"], ["Limb", "Limb", "Limb", "Limb", "Mouth"]]
    b.rings("Head", [[H(x, y, z) for x, y in h] + [H(-x, y, z) for x, y in h[1:-1]][::-1] for z, h in skull], [c + c[::-1] for c in hc], ends=("Skin", "Limb"))
    jaw = [(-.1, [(0, -.72), (.95, -.74), (1.1, -.9), (.6, -1.2), (0, -1.25)]), (.8, [(0, -.66), (1.1, -.5), (1.18, -.72), (.7, -1.12), (0, -1.2)]),
           (1.5, [(0, -.7), (.78, -.62), (.86, -.78), (.48, -1.02), (0, -1.08)]), (1.9, [(0, -.7), (.36, -.66), (.42, -.76), (.25, -.9), (0, -.94)])]
    b.rings("Jaw", [[H(x, y, z) for x, y in h] + [H(-x, y, z) for x, y in h[1:-1]][::-1] for z, h in jaw], [c + c[::-1] for c in [["Mouth", "Limb", "Light", "Light"]] * 3], ends=("Skin", "Light"))
    for s, k in SIDES:
        S = lambda x, y, z: (x * s, y, z)
        # Eyes to look into: warm, wide open, a big pupil and two sparks of light.
        c, n = H(1.08 * s, .32, 1.07), V((s * .6, .22, .8)).normalized()
        r = V((n.z, 0, -n.x)).normalized()
        u = n.cross(r)
        u = u if u.y > 0 else -u
        disc = lambda x, y, rx, ry, o, dome, role, m=8: b.solid("Head", [c + r * (x + rx * math.cos(a)) + u * (y + ry * math.sin(a)) + n * o for a in [2 * math.pi * (i + .5) / m for i in range(m)]] + [c + r * x + u * y + n * (o + dome), c + r * x + u * y - n * .3],
                                                                                     [[i, (i + 1) % m, m] for i in range(m)] + [[i, (i + 1) % m, m + 1] for i in range(m)], role)
        disc(0, 0, .56, .66, .03, .1, "Deep")
        disc(0, -.02, .46, .56, .12, .1, "Iris")
        disc(-.05 * s, .02, .25, .4, .2, .06, "Deep")
        disc(-.17 * s, .24, .13, .15, .27, .04, "Spark", 6)
        disc(.1 * s, -.2, .07, .08, .26, .03, "Spark", 6)
        # A soft lid: curious, not cross.
        b.solid("Head", *slab([c - r * .6 + u * .5, c - r * .3 + u * .78, c + r * .3 + u * .78, c + r * .6 + u * .5, c + r * .28 + u * .62, c - r * .28 + u * .62], n * .1 + u * .06, "Plate", "Back"))
        b.gem("Head", "Deep", H(.2 * s, -.06, 2.06), (.07, .06, .1), (0, 0, 20 * s))
        b.fang("Head", H(.44 * s, -.6, 1.72), (0, -1, 0), .26, .07)
        # Nubs where the storm horns will be, already bent.
        b.skin("Head", "Back", [(H(.78 * s, .95, -.35), .36), (H(.92 * s, 1.35, -.55), .3)], n=6)
        b.horn("Head", [H(.9 * s, 1.25, -.5), H(1.08 * s, 1.65, -.85), H(1.05 * s, 1.95, -.85), H(1.2 * s, 2.25, -1.2)], [.26, .22, .17, 0], ["Light", "Light", "Pale"], n=5)
        # Ears of fin: they show its mood.
        for y, z, l, t in ((.35, -.5, 1.15, .5), (-.15, -.55, .95, .05)):
            a = H(1.45 * s, y, z)
            b.solid("Head", *slab([a + V((0, .22, .15)), a + V((s * l * .55, .3 + t * .5, -.3)), a + V((s * l, t, -.62)), a + V((s * l * .55, -.12 + t * .3, -.42)), a + V((0, -.2, 0))], V((s * .02, .1, .1)), "Accent", "Skin"))
        b.gem("Head", "Energy", H(1.52 * s, -.36, .62), (.06, .1, .12), (0, 0, 0))
        b.gem("Head", "Energy", H(1.66 * s, -.3, .25), (.06, .09, .1), (0, 0, 0))
        b.gem("Head", "Energy", H(1.7 * s, -.24, -.1), (.05, .07, .08), (0, 0, 0))
        # Short legs with fat thighs, paws that are too big for it.
        T, C = "Leg" + k, "Shin" + k
        b.skin(T, HIDE, [(S(.8, 1.9, -.3), .6, .75, .75), (S(1.12, 1.3, .03), .68, .82, .78), (S(1.2, 1.0, .1), .52, .62, .6)], n=8)
        b.skin(C, HIDE, [(S(1.14, 1.25, .1), .58, .66, .62), (S(1.22, .85, .05), .56, .62, .62), (S(1.25, .5, .02), .5, .55, .55)], n=8)
        foot(b, 1.28 * s, S(1.26, .5, -.05), 1.35, 1.12, .42, .32, yaw=12, heel=False, joint="Foot" + k)
        A, C = "Arm" + k, "Claw" + k
        b.skin(A, HIDE, [(S(.8, 3.3, .2), .42, .44), (S(1.25, 3.0, .45), .42, .42), (S(1.62, 2.5, .75), .34, .34)], n=7)
        b.skin(C, HIDE, [(S(1.58, 2.7, .62), .33, .34), (S(1.62, 2.3, 1.05), .42, .42), (S(1.5, 2.1, 1.5), .42, .34)], n=7, ref=(0, .7, .7))
        for t in (-1, 0, 1):
            digit(b, C, S(1.5 + t * .25, 2.05, 1.5), S(t * .22 - .1, -.45, .8), (0, -.9, -.4), .36, .15, .3)
        b.channel("Chest", [S(1.12, 2.85, .0), S(1.05, 2.7, .4)], .1, on=("Chest",))
        b.channel("Chest", [S(1.18, 2.45, -.05), S(1.1, 2.3, .4)], .1, on=("Chest",))
    # Soft folds over the belly: they will be plates one day.
    for joint, y, z, w in (("Chest", 3.05, 1.0, .72), ("Chest", 2.55, 1.15, .84), ("Chest", 2.05, 1.2, .86), ("Hips", 1.5, 1.2, .8)):
        b.plate(joint, [(-w, y + .2, z - .3), (0, y + .24, z + .1), (w, y + .2, z - .3), (w * .96, y - .2, z - .3), (0, y - .3, z + .1), (-w * .96, y - .2, z - .3)], .05, "Light", "Light", crown=.05, on=(joint,), flare=[0, 0, 0, .02, .07, .02], away=(0, -.1, 1))
    # A bud of light on the brow and soft ones down the back: the crystals still have to break through.
    b.gem("Head", "Energy", H(0, 1.18, .86), (.15, .26, .12), (-38, 0, 0))
    for joint, at, up, h, w in (("Head", (0, 6.35, -.35), (0, .75, -.66), .72, .7), ("Head", (0, 5.7, -.95), (0, .4, -.9), .66, .62), ("Chest", (0, 3.4, -.9), (0, .35, -.94), .72, .72), ("Chest", (0, 2.6, -1.3), (0, .3, -.95), .66, .66)):
        at, _ = b.near(at, (joint,))
        up = V(up)
        b.crystal(joint, at - up * .05, up, (0, -up.z, up.y), h, w, .17, lean=.2, sheath=.3)
    path = [((0, 1.75, -.8), .82, .8), ((0, 1.35, -1.75), .7, .68), ((.12, 1.0, -2.6), .52, .52), ((.42, 1.05, -3.35), .37, .38), ((.85, 1.5, -3.85), .25, .27), ((1.15, 2.1, -4.0), .16, .17)]
    tail(b, path, 3, .3, plates=False, first=.95)
    e = V(path[-1][0])
    for t in (-.55, .55):
        b.crystal("Tail", e - V((0, .1, 0)), (t + .3, 1, -.1), (0, .1, -1), .95, .5, .13, lean=.1, sheath=.25)
    return stepping(b.fit(HEIGHT["Hatchling"]).thin(THIN["Hatchling"]).twin(LIMBS))


# The poses that the game puts on every Voltide, to see here whether a new body can take them. From client/RiftbreakerMoves
# (in degrees) and client/VoltideMotion; same joints, same order of turning.
def both(a, spread, elbow, right=None):
    return {"ArmL": (a, 0, -spread), "ArmR": (a if right is None else right, 0, spread), "ClawL": (elbow, 0, 0), "ClawR": (elbow, 0, 0)}


GAME = {
    "rest": {"Jaw": (5, 0, 0), "ArmL": (0, 0, -3), "ArmR": (0, 0, 3)},
    "roar": {"Chest": (-10, 0, 0), "Neck": (-15, 0, 0), "Head": (-9, 0, 0), "Jaw": (28, 0, 0), "ArmL": (0, 0, -28), "ArmR": (0, 0, 28), "ClawL": (-13, 0, 0), "ClawR": (-13, 0, 0)},
    "claw": {"Chest": (15, -16, 0), "Neck": (-6, 9, 0), "Head": (4, 0, 0), "Jaw": (22, 0, 0), "Tail": (0, 8, 0), "ArmR": (-54, -24, 5), "ClawR": (-15, -16, 0), "ArmL": (14, 0, -22), "ClawL": (7, 0, 0)},
    "slam up": {"Chest": (-17, 0, 0), "Neck": (5, 0, 0), "Head": (-9, 0, 0), "Jaw": (23, 0, 0), "Tail": (0, 15, 0), **both(-100, 24, -23)},
    "slam": {"Chest": (48, 0, 0), "Neck": (-16, 0, 0), "Head": (-13, 0, 0), "Jaw": (12, 0, 0), "Tail": (0, -6, 0), **both(-36, 2, -4, -28)},
    "storm": {"Chest": (15, 0, 0), "Neck": (4, 0, 0), "Head": (-5, 0, 0), "Jaw": (31, 0, 0), "Tail": (0, -8, 0), **both(14, 39, 9)},
}

# Both grown stages lean forward already, so these moves bend them less. They replace the ones above for that stage only.
OWN = {"Adult": {"slam": {**GAME["slam"], "Chest": (41, 0, 0)}}, "Evolved": {
    "claw": {**GAME["claw"], "Chest": (3, -16, 0), "Neck": (2, 9, 0), "ArmL": (-8, 0, -22), "ClawL": (-4, 0, 0)},
    "slam": {"Chest": (20, 0, 0), "Neck": (-14, 0, 0), "Head": (-12, 0, 0), "Jaw": (12, 0, 0), "Tail": (0, -6, 0), **both(-26, 2, -8)},
    "storm": {**GAME["storm"], "Chest": (3, 0, 0), "Neck": (-6, 0, 0), **both(-6, 30, 2)},
}}

# --- the walk ---
# L starts its step at u = 0 and R half a cycle later. stride: how far a foot goes back while it stands, duty: how much of
# the cycle it stands. The other numbers: lift of the foot, how low the hips hang, and how far they bob, sway and turn.
GAIT = {
    "Hatchling": dict(length=1, stride=1.75, duty=.58, lift=.6, curl=14, low=.1, bob=.08, sway=.2, turn=9, lean=3, arms=22, tail=12),
    "Adult": dict(length=1.2, stride=8.0, duty=.56, lift=2.1, curl=30, low=.55, bob=.3, sway=.45, turn=6, lean=5, arms=19, tail=11),
    "Evolved": dict(length=1.6, stride=12.5, duty=.6, lift=3.0, curl=24, low=.8, bob=.38, sway=.8, turn=5, lean=1, arms=0, tail=8),
}


def clips(b, stage):
    """Only the walk. Its rest comes from client/VoltideMotion and its attacks from client/RiftbreakerMoves."""
    g = GAIT[stage]

    def walk(p, u):
        w = 2 * math.pi * u
        fore, side, dip = math.cos(w), math.sin(w), math.cos(2 * w - .5)       # fore: left foot in front, side: weight on the left
        p.move("Hips", -g["sway"] * side, -g["low"] - g["bob"] * dip, 0).turn("Hips", 1.2 * dip, g["turn"] * fore, -.45 * g["turn"] * side)
        p.turn("Chest", g["lean"] + 1.6 * dip, -1.7 * g["turn"] * fore, .5 * g["turn"] * side)
        # The head stays on its prey while everything under it moves.
        p.turn("Neck", -.6 * g["lean"] - 1.6 * dip, .35 * g["turn"] * fore, 0).turn("Head", -.4 * g["lean"] - 1.2 * dip, .35 * g["turn"] * fore, 0)
        p.turn("Tail", 1.5 * dip, g["tail"] * math.cos(w - 1.1), 0)
        if stage == "Evolved":
            for k in "LR":
                leg = b.legs["H" + k]
                # An arm reaches less far than a leg, so a fist stands shorter. It leaves the ground at the same speed.
                move, _ = step(u + leg["phase"], g["stride"] / g["duty"] * .5, .5, 2.6)
                p.foot("H" + k, (0, move[1] - leg["tip"].y, move[2] + FIST))
        else:
            for s, k in SIDES:
                back = -s * fore                    # against the leg of the same side
                p.turn("Arm" + k, g["arms"] * back - 4, 0, 5 * s).turn("Claw" + k, .45 * g["arms"] * back - 8)
        for k in "LR":
            leg = b.legs[k]
            move, pitch = step(u + leg["phase"], g["stride"], g["duty"], g["lift"], g["curl"])
            p.foot(k, (move[0], move[1] + b.dip(leg, pitch), move[2]), pitch)
    return [Clip("Walk", g["length"], walk, speed=g["stride"] / g["duty"] / g["length"], every=1)]     # every picture: with half of them a foot creeps


THIN = {
    "Hatchling": {"*": {"Deep": "Back", "Plate": "Back", "Accent": "Accent"}, "Head": {"Deep": "Deep", "Plate": "Deep", "Back": "Deep", "Light": "Pale"}, "Jaw": {"Skin": "Limb"}, "Claw": {"Back": "Skin"}, "Arm": {"Back": "Skin"},
                  "Neck": {"Back": "Skin"}, "Tail": {"Back": "Skin"}, "Hips": {"Back": "Skin"}, "Leg": {"Back": "Skin", "Limb": "Skin"}, "Shin": {"Back": "Skin", "Limb": "Skin"}, "Foot": {"Back": "Skin", "Limb": "Skin"}, "Chest": {"Back": "Skin", "Pale": "Light"}},
    "Adult": {"*": {"Deep": "Back"}, "Head": {"Limb": "Skin", "Light": "Pale"}, "Jaw": {"Limb": "Skin", "Plate": "Back", "Light": "Pale"}, "Neck": {"Back": "Plate", "Limb": "Skin"}, "Tail": {"Limb": "Skin"}, "Arm": {"Limb": "Skin"}, "Claw": {"Back": "Skin", "Plate": "Plate"}, "Leg": {"Limb": "Skin"}, "Shin": {"Limb": "Skin", "Plate": "Back"}, "Foot": {"Limb": "Skin", "Plate": "Back"}},
    "Evolved": {"*": {"Deep": "Back"}, "Head": {"Limb": "Skin"}, "Jaw": {"Limb": "Skin", "Plate": "Back", "Light": "Back"}, "Neck": {"Limb": "Skin"}, "Tail": {"Limb": "Skin"}, "Arm": {"Limb": "Skin"}, "Claw": {"Back": "Plate"}, "Leg": {"Limb": "Skin", "Light": "Back"}, "Shin": {"Limb": "Skin", "Plate": "Back"}, "Foot": {"Limb": "Skin", "Plate": "Back"}},
}
STAGES = {"Hatchling": hatchling, "Adult": adult, "Evolved": evolved}
HEIGHT = {"Hatchling": 7.79, "Adult": 20.96, "Evolved": 35.9}
SCALE = {"Hatchling": (.8, 1.65), "Adult": (.72, 1.22), "Evolved": (.81, 1.13)}
PREFIX = {"Hatchling": "VH", "Adult": "VA", "Evolved": "VE"}
