# Biomechanical: armour plates and cannons. A war machine on two legs around a living core.
from kaijukit import *


def build(T):
    black = (0, 0, 0)
    b = Body("Biomechanical", {
        "Deep": mix(T["Ink"], black, .2), "Skin": T["Hull"], "Limb": T["Steel"], "Back": mix(T["Hull"], black, .28),
        "Plate": mix(T["Rim"], T["Steel"], .25), "Light": T["Mist"], "Pale": T["Paper"], "Energy": T["Safe"], "Bone": T["Mist"],
        "Accent": T["Build"], "Spark": T["Safe"], "Mouth": mix(T["Ink"], black, .5)}, 23)
    b.joint("Hips", "Base", (0, 9.0, -.6))
    b.joint("Chest", "Hips", (0, 10.8, -.3))
    b.joint("Head", "Chest", (0, 15.6, 3.0))
    b.joint("Jaw", "Head", (0, 14.7, 3.8))
    b.joint("Tail", "Hips", (0, 9.0, -2.8))
    b.joint("Tail2", "Tail", (0, 8.0, -7.0))
    for s, k in SIDES:
        b.joint("Arm" + k, "Chest", (4.6 * s, 14.2, .8))
        b.joint("Claw" + k, "Arm" + k, (6.0 * s, 10.8, .8))
        b.joint("Cannon" + k, "Chest", (3.3 * s, 17.4, -.8))
        b.joint("Leg" + k, "Hips", (2.6 * s, 8.8, -.4))
        b.joint("Shin" + k, "Leg" + k, (3.5 * s, 5.9, 2.4))
        b.joint("Foot" + k, "Shin" + k, (3.5 * s, 2.0, -1.4))
        b.leg(k, ("Leg" + k, "Shin" + k, "Foot" + k), (3.5 * s, 2.0, -1.4), 0 if s < 0 else .5)
    # Pelvis and a flexible waist
    b.box("Hips", "Skin", (0, 9.0, -.6), (4.6, 2.8, 4.0), taper=(.8, .9), chamfer=.4)
    b.box("Hips", "Plate", (0, 8.2, 1.5), (2.6, 2.6, .9), turn=(14, 0, 0), taper=(1.3, 1), chamfer=.3)
    b.tube("Hips", "Deep", [((0, 9.6, -.4), 1.8, 1.7), ((0, 11.6, -.2), 1.9, 1.8)], n=8)
    # Chest: a reactor between two breastplates
    b.hull("Chest", lambda n, c: "Back" if n.z < -.5 or n.y > .85 else "Skin", [(3.6, 16.6, 1.6), (4.2, 14.2, 2.2), (2.6, 11.2, 1.8), (3.6, 16.8, -2.0), (4.0, 13.8, -2.6), (2.6, 11.2, -2.2), (1.8, 16.2, 3.4), (2.0, 13.6, 4.0), (1.4, 11.2, 2.8), (2.0, 17.4, -1.2)])
    for s in (-1, 1):
        b.hull("Chest", "Plate", [(.9 * s, 16.4, 3.4), (3.7 * s, 16.5, 2.0), (4.3 * s, 14.4, 2.6), (1.4 * s, 14.9, 4.5), (2.9 * s, 13.2, 3.9), (1.6 * s, 13.0, 4.4), (3.6 * s, 13.2, 2.2), (2.4 * s, 15.6, 4.0)], mirror=False)
        b.hull("Chest", "Accent", [(1.7 * s, 12.7, 4.35), (3.3 * s, 12.8, 3.1), (1.6 * s, 12.1, 4.0), (3.0 * s, 12.2, 2.9), (1.7 * s, 12.4, 3.0), (3.0 * s, 12.5, 2.0)], mirror=False)
        # Exhausts
        b.tube("Chest", "Limb", [((1.5 * s, 15.2, -2.0), .8), ((1.9 * s, 16.6, -4.0), .8), ((2.1 * s, 18.4, -5.0), .72)], n=7)
        b.tube("Chest", "Energy", [((2.1 * s, 18.3, -4.95), .52), ((2.13 * s, 18.75, -5.2), .4)], n=7)
    b.tube("Chest", "Deep", [((0, 13.9, 2.8), 1.5), ((0, 13.9, 4.5), 1.35)], n=8)
    b.tube("Chest", "Energy", [((0, 13.9, 4.2), 1.02), ((0, 13.9, 4.8), .7)], n=8)
    b.tube("Chest", "Deep", [((0, 15.4, 1.6), 1.5, 1.4), ((0, 15.8, 3.4), 1.3, 1.2)], n=7)
    # Head: a wedge with one visor
    b.hull("Head", "Skin", [(1.6, 17.6, 2.6), (1.9, 16.2, 2.8), (1.5, 15.0, 3.2), (1.3, 17.7, 4.8), (1.75, 16.4, 5.4), (1.4, 15.0, 5.2), (.9, 16.9, 7.2), (1.2, 16.1, 7.6), (1.0, 15.0, 7.6)])
    b.hull("Head", "Plate", [(1.1, 18.2, 2.4), (2.0, 17.4, 2.8), (1.9, 16.95, 4.8), (1.0, 17.9, 5.2), (.35, 17.4, 7.4), (1.1, 16.95, 7.0), (.5, 18.3, 3.6)])
    b.hull("Head", "Spark", [(1.88, 16.75, 4.4), (1.3, 16.72, 7.15), (.35, 16.75, 7.75), (1.9, 16.3, 4.5), (1.35, 16.32, 7.35), (.35, 16.35, 7.95)])
    b.hull("Jaw", "Limb", [(1.6, 14.9, 3.8), (1.35, 14.8, 6.8), (.8, 14.8, 8.0), (1.3, 13.6, 4.2), (1.0, 13.5, 6.8), (.6, 13.9, 7.8)])
    b.teeth("Head", [(x * s, 15.05, z) for s in (-1, 1) for x, z in ((1.25, 6.0), (1.1, 6.9), (.5, 7.5))], (0, -.6, .05), .3)
    b.teeth("Jaw", [(x * s, 14.75, z) for s in (-1, 1) for x, z in ((1.1, 5.5), (1.0, 6.4), (.75, 7.3))], (0, .5, .05), .26)
    b.extra = True
    for s in (-1, 1):
        b.stem = (1.65 * s, 17.0, 2.7)
        b.blade("Head", "Accent", [(1.6 * s, 17.2, 3.4), (1.9 * s, 18.6, 2.6), (2.5 * s, 20.6, .2), (2.2 * s, 18.4, .8), (1.7 * s, 16.8, 2.0)], .26, .4)
    b.extra, b.stem = False, None
    # Tail: a counterweight of armoured links
    b.tube("Tail", "Deep", [((0, 9.0, -2.0), 1.3, 1.2), ((0, 8.0, -7.2), .9, .85)], n=7)
    b.tube("Tail2", "Deep", [((0, 8.0, -6.8), .9, .85), ((0, 7.8, -10.6), .6, .6)], n=7)
    for joint, y, z, w in (("Tail", 8.9, -3.4, 2.0), ("Tail", 8.4, -5.6, 1.7), ("Tail2", 8.05, -8.0, 1.4), ("Tail2", 7.9, -9.9, 1.1)):
        b.hull(joint, "Plate", [(w * .6, y + w * .95, z + .8), (w, y + w * .2, z + .9), (w * .8, y - w * .7, z + .7), (w * .5, y + w * .9, z - .9), (w * .85, y + w * .1, z - .8), (w * .7, y - w * .6, z - .7)])
    b.extra, b.stem = True, (0, 7.9, -10.2)
    b.blade("Tail2", "Accent", [(0, 7.9, -10.0), (0, 9.8, -11.6), (0, 10.6, -14.0), (0, 8.2, -13.0), (0, 6.2, -13.6), (0, 6.6, -11.4)], .36, .4)
    b.extra, b.stem = False, None
    for s, k in SIDES:
        # Shoulder, arm and gripper
        b.hull("Arm" + k, "Plate", [(3.9 * s, 16.4, 2.4), (3.9 * s, 16.4, -1.2), (6.3 * s, 15.9, 2.6), (6.3 * s, 15.9, -1.4), (7.0 * s, 13.9, 2.2), (7.0 * s, 13.9, -1.0), (4.6 * s, 13.2, 2.4), (4.6 * s, 13.2, -1.2)], mirror=False)
        b.hull("Arm" + k, "Accent", [(6.35 * s, 15.6, 2.0), (6.35 * s, 15.6, -.8), (7.05 * s, 14.5, 1.9), (7.05 * s, 14.5, -.7), (6.9 * s, 15.6, 1.6), (6.9 * s, 15.6, -.4), (7.3 * s, 14.6, 1.4), (7.3 * s, 14.6, -.3)], mirror=False)
        b.tube("Arm" + k, "Deep", [((5.2 * s, 13.8, .7), 1.05), ((6.0 * s, 10.6, .8), .95)], n=7)
        b.hull("Claw" + k, "Limb", [(4.9 * s, 11.8, -.4), (7.2 * s, 11.8, -.4), (4.8 * s, 10.0, -.6), (7.4 * s, 10.0, -.6), (4.6 * s, 11.0, 3.6), (7.4 * s, 11.0, 3.6), (4.7 * s, 8.6, 3.4), (7.3 * s, 8.6, 3.4), (6.0 * s, 12.2, 1.4), (6.0 * s, 8.4, 1.8)], mirror=False)
        b.hull("Claw" + k, "Plate", [(5.2 * s, 12.2, .2), (7.0 * s, 12.2, .2), (7.8 * s, 11.0, .2), (5.2 * s, 11.6, 3.4), (7.0 * s, 11.6, 3.4), (7.8 * s, 10.4, 3.2), (7.6 * s, 9.6, 1.4)], mirror=False)
        for x, y, tx, ty in ((-.8, .5, -.9, .5), (.8, .5, .9, .5), (0, -1.0, 0, -1.2)):
            b.horn("Claw" + k, "Bone", [((6.0 + x) * s, 9.9 + y, 3.4), ((6.0 + tx * 1.5) * s, 9.8 + ty * 1.3, 5.0), ((6.0 + tx * .5) * s, 9.7 + ty * .5, 6.6)], .5, n=4)
        # Cannon on its mount
        b.box("Cannon" + k, "Skin", (3.3 * s, 17.5, -.8), (1.6, 2.0, 2.2), chamfer=.3)
        b.hull("Cannon" + k, "Plate", [((3.3 + x) * s, 18.9 + y, z) for x in (-1.15, 1.15) for y, z in ((-.9, -3.2), (1.0, -3.0), (-.9, 2.2), (.8, 1.8), (1.3, -1.4))], mirror=False)
        b.tube("Cannon" + k, "Deep", [((3.3 * s, 18.9, 1.6), .82), ((3.3 * s, 18.9, 5.8), .74)], n=8)
        b.tube("Cannon" + k, "Accent", [((3.3 * s, 18.9, 5.2), 1.02), ((3.3 * s, 18.9, 6.8), 1.02)], n=8)
        b.tube("Cannon" + k, "Energy", [((3.3 * s, 18.9, 6.6), .62), ((3.3 * s, 18.9, 6.92), .56)], n=8)
        b.box("Cannon" + k, "Accent", (3.3 * s, 20.05, -1.0), (1.3, .4, 1.6), chamfer=.12)
        # Legs
        b.tube("Leg" + k, "Deep", [((2.4 * s, 9.2, -.8), 1.2), ((3.5 * s, 5.7, 2.4), 1.05)], n=7)
        b.hull("Leg" + k, "Skin", [(1.9 * s, 10.0, 1.0), (4.6 * s, 9.8, .9), (1.9 * s, 9.2, -2.2), (4.7 * s, 9.0, -2.2), (2.2 * s, 6.6, 3.4), (4.8 * s, 6.6, 3.4), (2.2 * s, 6.0, .6), (4.8 * s, 6.0, .6), (4.0 * s, 8.8, 2.4)], mirror=False)
        b.hull("Shin" + k, "Plate", [(2.4 * s, 7.4, 3.4), (4.6 * s, 7.4, 3.4), (2.5 * s, 5.6, 3.9), (4.5 * s, 5.6, 3.9), (2.5 * s, 6.6, 1.6), (4.5 * s, 6.6, 1.6), (2.7 * s, 2.6, .5), (4.3 * s, 2.6, .5), (2.7 * s, 2.4, -1.6), (4.3 * s, 2.4, -1.6), (2.5 * s, 4.6, .0), (4.5 * s, 4.6, .0)], mirror=False)
        b.tube("Shin" + k, "Limb", [((3.5 * s, 6.0, .6), .42), ((3.5 * s, 2.6, -2.3), .42)], n=6)
        b.gem("Shin" + k, "Energy", (3.5 * s, 4.6, 3.25), (.3, 1.1, .3), (38, 0, 0))
        paw(b, "Foot" + k, 3.5 * s, 1.9, -1.4, 3.5, 3.4, role="Limb", claw="Accent", toes=2, back=1.9, high=1.6, long=.7, r=.62)
    return b


def clips(b):
    stride, duty, length = 8.8, .64, 1.6

    def idle(p, u):
        w = 2 * math.pi * u
        breath, look = math.sin(2 * w), math.sin(w)
        p.move("Hips", 0, -.2 - .1 * breath, 0).turn("Chest", 1.0 * breath, 3 * look, 0)
        scan = curve(u, (.08, 0), (.2, 1), (.4, 1), (.6, -1), (.8, -1), (.92, 0))      # turns, holds, turns: a machine
        p.turn("Head", 2, 20 * scan, 0).turn("Jaw", 3 + 6 * max(0, math.sin(w + 1)) ** 10)
        p.turn("CannonL", -5 * curve(u, (.2, 0), (.3, 1), (.7, 1), (.8, 0)), 6 * scan).turn("CannonR", -5 * curve(u, (.25, 0), (.35, 1), (.75, 1), (.85, 0)), 6 * scan)
        p.both("Arm", -4 + 2 * breath, 0, 3).both("Claw", -4 - 3 * breath)
        p.turn("Tail", 2 * breath, 6 * look).turn("Tail2", 3 * math.sin(2 * w - .8), 8 * math.sin(w - .7))

    def walk(p, u):
        w = 2 * math.pi * u
        dip = math.cos(2 * w)
        drop = -.30 * abs(math.cos(w)) ** 3         # every step lands with weight
        p.move("Hips", -.35 * math.cos(w - .5), -.42 + drop, 0).turn("Hips", 3, -5 * math.cos(w), 2.6 * math.cos(w - .5)).turn("Chest", 3 + 1.2 * dip, 8 * math.cos(w), -2.6 * math.cos(w - .5))
        p.turn("Head", -4 - 1.5 * dip, -3 * math.cos(w)).turn("Jaw", 3).turn("ArmL", 17 * math.cos(w), 0, -5).turn("ArmR", -17 * math.cos(w), 0, 5).turn("ClawL", -16).turn("ClawR", -16)
        p.both("Cannon", -2 - 2.4 * math.sin(2 * w - .7)).turn("Tail", 2 * dip, 7 * math.sin(w)).turn("Tail2", 3 * math.sin(2 * w), 9 * math.sin(w - .8))
        walk_legs(p, u, stride, duty, 1.9, curl=24)

    def attack(p, t):
        # Braces, takes aim, fires left and right, and slides the barrels back home.
        aim = curve(t, (0, 0), (.4, 1), (1.05, 1), (1.6, 0))
        kick = [0 if t < f else math.exp(-(t - f) * 7) * min(1, (t - f) / .034) * curve(t, (1.2, 1), (1.5, 0)) for f in (.56, .84)]
        both = kick[0] + kick[1]
        p.move("Hips", 0, -1.0 * aim - .25 * both, .4 * aim - .9 * both).turn("Hips", 4 * aim - 3 * both, 0, 0).turn("Chest", 6 * aim - 7 * both, -9 * kick[0] + 9 * kick[1], 0)
        p.turn("Head", -8 * aim + 5 * both).turn("Jaw", 20 * curve(t, (.1, 0), (.5, 1), (.9, 1), (1.3, 0)) + 2)
        for i, (s, k) in enumerate(SIDES):
            p.turn("Cannon" + k, -10 * aim - 13 * kick[i], 5 * aim * s).move("Cannon" + k, 0, 0, -2.0 * kick[i])
            p.turn("Arm" + k, 14 * aim + 8 * kick[i], 0, 20 * aim * s).turn("Claw" + k, -46 * aim)
        p.turn("Tail", 9 * aim - 8 * both).turn("Tail2", -14 * aim + 10 * both)

    return [Clip("Idle", 5, idle, every=3), Clip("Walk", length, walk, speed=stride / duty / length), Clip("Attack", 1.6, attack, loop=False, hit=.56, every=1)]


SCALE = (1.0, 1.65)     # one factor for a first deployment and for a full-grown Kaiju
# Drafts for other growth stages: a start for a designer, not a finished form.
STAGES = {
    "Hatchling": dict(size=.45, extra=.5, Head=1.25, Cannon=.7, Claw=.9),
    "Evolved": dict(size=1.35, extra=1.4, Cannon=1.2, Claw=1.12),
}
