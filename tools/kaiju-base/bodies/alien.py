# Alien: a tripod with tentacles. One eye under a tall hood, high above the ground on three thin legs.
from kaijukit import *

LEGS = (("L", (-2.6, 12.6, 1.0), (-7.0, 16.6, 3.2), (-9.0, 0, 5.2), 0), ("R", (2.6, 12.6, 1.0), (7.0, 16.6, 3.2), (9.0, 0, 5.2), 1 / 3), ("B", (0, 12.6, -2.6), (0, 17.0, -7.2), (0, 0, -9.6), 2 / 3))


def build(T):
    black = (0, 0, 0)
    skin = mix(T["Mint"], T["Twilight"], .28)
    b = Body("Alien", {
        "Deep": mix(T["Dusk"], black, .45), "Skin": skin, "Limb": mix(skin, T["Dusk"], .45), "Back": mix(T["Dusk"], T["Twilight"], .35),
        "Plate": mix(T["Dusk"], T["Lab"], .22), "Light": mix(T["Mint"], T["Foam"], .55), "Pale": T["Foam"], "Energy": T["Lab"], "Bone": T["Ceramic"],
        "Accent": T["Bloom"], "Spark": T["Iris"], "Mouth": mix(T["Dusk"], black, .7)}, 19)
    b.joint("Hips", "Base", (0, 12.6, 0))
    b.joint("Head", "Hips", (0, 15.0, .2))
    b.joint("Eye", "Head", (0, 16.8, 2.6))
    b.joint("Jaw", "Hips", (0, 12.8, 2.6))
    b.joint("Tail", "Head", (0, 20.6, -1.8))
    for n, hip, knee, tip, phase in LEGS:
        b.joint("Leg" + n, "Hips", hip)
        b.joint("Shin" + n, "Leg" + n, knee)
        b.joint("Foot" + n, "Shin" + n, (tip[0], 1.0, tip[2]))
        b.leg(n, ("Leg" + n, "Shin" + n, "Foot" + n), (tip[0], 1.0, tip[2]), phase)
    for s, k in SIDES:
        b.joint("Arm" + k, "Hips", (1.9 * s, 11.6, 2.0))
        b.joint("Claw" + k, "Arm" + k, (3.6 * s, 8.6, 4.4))
        b.joint("Hand" + k, "Claw" + k, (3.6 * s, 5.4, 6.0))
        b.joint("Whip" + k, "Hips", (1.2 * s, 11.2, -.6))
        b.joint("Whip2" + k, "Whip" + k, (1.9 * s, 8.0, -1.6))

    def hood(n, c):
        return "Back" if n.z < -.1 or n.y > .8 else "Skin"
    # Body: a pod with a ring of lights
    b.hull("Hips", lambda n, c: "Plate" if n.y > -.1 else "Limb", [(2.4, 14.4, 1.6), (3.1, 12.9, 1.2), (2.1, 11.0, 1.2), (1.3, 14.4, 3.0), (1.6, 12.8, 3.4), (.9, 11.0, 2.4), (2.4, 14.4, -1.6), (2.8, 12.8, -2.0), (1.8, 11.0, -1.4), (1.1, 14.2, -3.0), (1.2, 12.6, -3.5), (.7, 10.4, .2)])
    for a in (52, 90, 128):
        for s in (-1, 1):
            t = math.radians(a)
            b.gem("Hips", "Energy", (3.0 * math.sin(t) * s, 13.7, 3.1 * math.cos(t)), (.42, .5, .42))
    # Hood: a tall, backswept mantle
    b.tube("Head", hood, [((0, 14.2, .3), 2.5, 2.7, 2.5), ((0, 16.6, .6), 3.3, 3.1, 2.9), ((0, 18.9, -.2), 2.9, 2.6, 2.6), ((0, 21.2, -2.0), 1.8, 1.6, 1.7)], n=9, ref=(0, 0, 1))
    b.tube("Tail", hood, [((0, 20.7, -1.6), 1.9, 1.7, 1.8), ((0, 22.8, -3.6), 1.2, 1.1), ((0, 24.2, -6.4), .55, .55), ((0, 23.8, -9.0), 0)], n=9, ref=(0, .6, 1))
    b.gem("Tail", "Energy", (0, 23.4, -4.4), (.5, .4, 1.4), (38, 0, 0))
    # The eye: a dark socket, the ball and a slit
    b.hull("Head", "Deep", [(2.0, 16.8, 3.2), (1.2, 18.3, 2.9), (1.2, 15.3, 3.1), (1.5, 16.8, 3.9), (.9, 17.9, 3.6), (.9, 15.7, 3.7)])
    ball = [V((math.sin(a) * math.cos(e), math.sin(e), math.cos(a) * math.cos(e))) for a in [i * math.pi / 4 for i in range(8)] for e in (-.6, .6)] + [V((0, 1, 0)), V((0, -1, 0)), V((0, 0, 1)), V((1, 0, 0)), V((-1, 0, 0))]
    b.hull("Eye", "Spark", [V((0, 16.8, 3.1)) + V((p.x * 1.4, p.y * 1.3, p.z * 1.4)) for p in ball], mirror=False)
    b.gem("Eye", "Mouth", (0, 16.8, 4.35), (.34, 1.0, .34))
    for s, k in SIDES:
        b.hull("Head", "Back", [(.1 * s, 18.7, 3.4), (2.6 * s, 18.0, 2.6), (2.7 * s, 17.3, 2.7), (.15 * s, 17.75, 4.3), (1.6 * s, 17.3, 4.1), (1.8 * s, 18.8, 2.4)], mirror=False)
        for y, z, r in ((15.2, 3.0, .36), (16.0, 2.75, .3)):
            b.gem("Head", "Spark", ((2.0 + (y - 15.2) * .8) * s, y, z), (r, r, r))
        b.extra = True
        b.stem = root = V((2.6 * s, 18.4, -.2))
        b.blade("Head", "Plate", [root + V((-.4 * s, -1.6, .4)), root + V((2.2 * s, .2, -.8)), root + V((4.6 * s, 2.8, -3.0)), root + V((2.6 * s, 1.9, -2.4)), root + V((1.8 * s, 2.9, -3.0)), root + V((-.3 * s, 1.4, -1.4))], .32, .4)
        b.spike("Head", "Energy", root + V((-.2 * s, -1.2, .4)), root + V((4.8 * s, 2.95, -3.1)), .24, n=4)
        b.extra, b.stem = False, None
        # Feelers around the mouth
        b.horn("Jaw", "Accent", [(.6 * s, 12.6, 2.8), (1.1 * s, 11.6, 4.2), (.7 * s, 10.4, 4.7), (.3 * s, 9.6, 4.3)], .42, n=5)
        # Long tentacles with a barbed leaf
        a, q, h, e = (V((x * s, y, z)) for x, y, z in ((1.8, 12.0, 1.8), (3.6, 8.6, 4.4), (3.6, 5.4, 6.0), (2.9, 4.2, 8.6)))
        b.tube("Arm" + k, "Skin", [(a, 1.05), (a.lerp(q, .5) + V((.4 * s, 0, .2)), .95), (q, .78)], n=6)
        b.tube("Claw" + k, "Skin", [(q + V((-.1 * s, .3, -.2)), .78), (q.lerp(h, .5) + V((.2 * s, 0, .2)), .7), (h, .6)], n=6)
        b.tube("Hand" + k, "Skin", [(h + V((0, .3, -.1)), .6), (h.lerp(e, .5) + V((0, -.2, 0)), .52), (e, .45)], n=6)
        b.blade("Hand" + k, "Plate", [e + V((0, .4, -.6)), e + V((0, 1.7, 1.0)), e + V((0, .9, 1.6)), e + V((0, 1.2, 3.0)), e + V((0, 0, 5.2)), e + V((0, -1.2, 3.0)), e + V((0, -.8, 1.6)), e + V((0, -1.6, 1.0)), e + V((0, -.4, -.6))], .42, .45)
        b.gem("Hand" + k, "Energy", e + V((0, 0, 1.6)), (.5, .5, 1.5))
        for p, j in ((a.lerp(q, .75), "Arm"), (q.lerp(h, .4), "Claw")):
            b.gem(j + k, "Energy", p + V((.75 * s, 0, .3)), (.3, .55, .3))
        # Short ones behind
        w1, w2, w3 = V((1.2 * s, 11.6, -.6)), V((1.9 * s, 8.0, -1.6)), V((1.6 * s, 4.8, -3.4))
        b.tube("Whip" + k, "Limb", [(w1, .7), (w2, .52)], n=5)
        b.tube("Whip2" + k, "Limb", [(w2 + V((0, .3, .1)), .52), (w2.lerp(w3, .5) + V((.2 * s, 0, 0)), .4), (w3, 0)], n=5)
    b.hull("Jaw", "Mouth", [(.9, 13.0, 3.0), (.8, 12.2, 3.0), (.4, 13.0, 3.9), (.35, 12.0, 3.6)])
    for n, hip, knee, tip, _ in LEGS:
        h, q, f = V(hip), V(knee), V(tip)
        out = V((q.x - h.x, 0, q.z - h.z)).normalized()
        b.tube("Leg" + n, "Skin", [(h.lerp(q, -.08), 1.15, 1.2), (h.lerp(q, .45) + V((0, .3, 0)), 1.15, 1.35), (q, .8, .85)], n=6, ref=(0, 1, 0))
        b.hull("Leg" + n, "Plate", [q + V(d) for d in ((-.9, .3, -.9), (.9, .3, -.9), (-.9, .3, .9), (.9, .3, .9), (-.7, -.7, -.7), (.7, -.7, .7), (-.7, -.7, .7), (.7, -.7, -.7))] + [q + out * 1.1 + V((0, 2.4, 0))], mirror=False)
        b.tube("Shin" + n, "Limb", [(q, .8, .85), (q.lerp(f, .22), .9, 1.05), (q.lerp(f, .62), .5, .58), (q.lerp(f, .86), .66, .7), (V((f.x, 1.0, f.z)), .5, .5)], n=6, ref=(-out.z, 0, out.x))
        b.gem("Shin" + n, "Energy", q.lerp(f, .3) + out * .75, (.34, 1.7, .34), (6 if n == "B" else -4, 0, 6 if n == "R" else -6 if n == "L" else 0))
        for a in (-.7, 0, .7):
            m = Matrix.Rotation(a, 3, "Y")
            b.hull("Foot" + n, "Deep", [f + V((0, 1.3, 0)), f + V((.35, 0, .35)), f + V((-.35, 0, -.35)), f + V((.35, 0, -.35)), f + V((-.35, 0, .35)), f + (m @ out) * 1.9 + V((0, .01, 0)), f + (m @ out) * 1.0 + V((0, .7, 0))], mirror=False)
    return b


def clips(b):
    stride, duty, length = 7.2, .72, 1.6

    def drift(p, w, a, lag=.9):
        for k, f in (("L", 0), ("R", 2.2)):
            p.turn("Arm" + k, a * .6 * math.sin(w + f), 0, a * .5 * math.sin(2 * w + f)).turn("Claw" + k, a * math.sin(w + f - lag), 0, a * .7 * math.sin(2 * w + f - lag)).turn("Hand" + k, a * 1.5 * math.sin(w + f - 2 * lag), a * .8 * math.sin(2 * w + f), 0)
            p.turn("Whip" + k, a * math.sin(w + f + 1), 0, a * .8 * math.sin(2 * w + f + 1)).turn("Whip2" + k, a * 1.6 * math.sin(w + f), 0, a * math.sin(2 * w + f))

    def idle(p, u):
        w = 2 * math.pi * u
        a, c = math.sin(w), math.sin(2 * w)
        p.move("Hips", .3 * a, -.35 + .35 * c, .15 * math.cos(w)).turn("Hips", 0, 3 * a, 1.5 * a).turn("Head", 2 * math.sin(2 * w - .5), 5 * a, 2 * a).turn("Tail", 5 * math.sin(2 * w - 1.3), 6 * math.sin(w - .7))
        dart = curve(u, (.08, 0), (.1, 1), (.3, 1), (.32, -.6), (.55, -.6), (.57, .3), (.85, .3), (.87, 0))
        p.turn("Eye", 9 * curve(u, (.3, 0), (.32, 1), (.55, 1), (.57, -.6), (.85, -.6), (.87, 0)), 20 * dart).turn("Jaw", 6 * math.sin(4 * w))
        drift(p, w, 9)

    def walk(p, u):
        w = 2 * math.pi * u
        p.move("Hips", .35 * math.sin(w + .6), -.5 + .14 * math.sin(3 * w), .2 * math.sin(w - .8)).turn("Hips", 2 + 1.6 * math.sin(w - .6), 3 * math.cos(w), 2.4 * math.sin(w + .6))
        p.turn("Head", 2 - 1.5 * math.sin(w - 1.2), -3 * math.cos(w), -2 * math.sin(w)).turn("Tail", 5 * math.sin(w - 1.8) - 4, 5 * math.sin(w - 1)).turn("Eye", 0, 6 * math.sin(w)).turn("Jaw", 5 * math.sin(2 * w))
        drift(p, w, 11)
        walk_legs(p, u, stride, duty, 2.6, curl=18)

    def attack(p, t):
        # Rises high above its prey, spreads its tentacles and drives both blades down and forward.
        up, stab = curve(t, (0, 0), (.52, 1), (.64, 1), (.78, 0)), snap(t, .63, .78) * curve(t, (.78, 1), (1.05, 1), (1.6, 0))
        shiver = math.sin(t * 60) * curve(t, (.4, 0), (.5, 1), (.62, 1), (.66, 0))
        p.move("Hips", 0, 1.7 * up - 2.9 * stab, -1.4 * up + 2.2 * stab).turn("Hips", -9 * up + 15 * stab).turn("Head", -10 * up + 11 * stab + .6 * shiver).turn("Tail", 26 * up - 34 * stab)
        p.turn("Eye", 12 * up - 6 * stab).turn("Jaw", -20 * up + 10 * stab)
        for s, k in SIDES:
            p.turn("Arm" + k, -54 * up - 44 * stab + shiver, (22 * up - 14 * stab) * s, 26 * up * s)
            p.turn("Claw" + k, -42 * up + 2 * stab + shiver, -8 * up * s, -10 * up * s)
            p.turn("Hand" + k, -30 * up + 22 * stab, 0, 0)
            p.turn("Whip" + k, 34 * up - 26 * stab, 0, 22 * up * s).turn("Whip2" + k, 30 * up - 34 * stab, 0, 16 * up * s)

    return [Clip("Idle", 5, idle, every=3), Clip("Walk", length, walk, speed=stride / duty / length), Clip("Attack", 1.6, attack, loop=False, hit=.78, every=1)]


SCALE = (.95, 1.36)     # one factor for a first deployment and for a full-grown Kaiju
# Drafts for other growth stages: a start for a designer, not a finished form.
STAGES = {
    "Hatchling": dict(size=.42, extra=.5, Eye=1.25, Tail=.8, Hand=.85),
    "Evolved": dict(size=1.25, extra=1.4, Tail=1.15, Head=1.08, Claw=.94),
}
