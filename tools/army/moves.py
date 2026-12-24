# The clips of the army. Lengths in kit metres (a man is 1.8, a mech about 5 to 6.5): the size of the unit turns them into studs.
# A blow or a shot lands at Hit, the moment the game already uses as wind-up time in DefenseConfig.Kinds.
# Turning: x + bows forward and swings a hanging arm back, y + turns to the right (our L comes forward), z + leans to the left.
from armykit import *
W = 2 * math.pi


def bump(t, a, top, b):
    """0, up to 1 at top, back to 0."""
    return curve(t, (a, 0), (top, 1), (b, 0))


def kick(t, at, back=.35):
    """A recoil: at once, then slowly back."""
    return 0 if t < at else max(0, 1 - (t - at) / back) ** 2 if t - at > .034 else (t - at) / .034


def lowest(p, joints):
    D, low = p.solve(), 1e9
    for j in joints:
        m, q = np.array(D[j]), p.body.cloud().get(j)
        if q is not None: low = min(low, float((q @ m[1, :3]).min() + m[1, 3]))
    return low


def clear(p, joint, joints, most=70):
    """Lifts an arm or a sword just so far that it rests on the ground instead of going through it."""
    if lowest(p, joints) >= 0: return
    was, a, b = p.local.get(joint, Matrix.Identity(4)), 0, most
    for _ in range(9):
        c = (a + b) / 2
        p.local[joint] = rot(-c) @ was
        if lowest(p, joints) < 0: a = c
        else: b = c
    p.local[joint] = rot(-b) @ was


def toe(p, name, move, pitch):
    """A foot on its toes."""
    leg = p.body.legs[name]
    p.foot(name, (move[0], move[1] + p.body.dip(leg, pitch) / p.body.size, move[2]), pitch)


# --- soldiers -------------------------------------------------------------------
def soldiers(kind):
    aim = {"Soldier": .17, "Elite": .15, "Rocketeer": 0}[kind]

    def idle(p, u):
        b = math.sin(u * W)
        p.move("Hips", 0, -.02 + .006 * b, 0).turn("Chest", 1.5 * b + 3, 0, 0)
        p.turn("Head", 0, curve(u, (0, 0), (.2, 28), (.4, 28), (.6, -24), (.85, -24), (1, 0)), 0)
        p.turn("Gun", 6 + 2 * b, 0, 0)

    def go(stride, duty, lift, lean, bob, low, sway):
        def pose(p, u):
            s, c = math.sin(u * W), math.cos(u * W)
            p.move("Hips", 0, low + bob * math.cos(2 * u * W + .6), 0).turn("Hips", lean * .4, sway * c, 0)
            p.turn("Chest", lean * .6, -1.7 * sway * c, 0).turn("Head", -lean * .8, sway * .7 * c, 0)
            p.turn("Gun", 10, 0, 0).move("Gun", 0, .012 * math.sin(2 * u * W), 0)
            walk_legs(p, u, stride, duty, lift, 0)
        return pose

    def stand(p, w):
        """Feet apart, knees bent."""
        p.foot("L", (-.05 * w, 0, .2 * w)).foot("R", (.05 * w, 0, -.16 * w)).move("Hips", 0, -.075 * w, 0).turn("Hips", 0, 14 * w, 0)

    def burst(p, t):
        w = curve(t, (0, 0), (.45, 1), (1.7, 1), (2.2, 0))
        r = sum(kick(t, a, .12) for a in (.8, .95, 1.1, 1.25))
        stand(p, w)
        p.turn("Chest", 5 * w - 2.5 * r, -10 * w, 0).turn("Head", 5 * w, -4 * w, 5 * w)
        p.move("Gun", -.02 * w, aim * w, -.13 * w - .03 * r).turn("Gun", -13 * w - 2 * r, -10 * w, 0)

    def rail(p, t):
        w = curve(t, (0, 0), (.45, 1), (1.7, 1), (2.2, 0))
        shake, r = (.004 * math.sin(t * 90) if .5 < t < 1.05 else 0), kick(t, 1.05, .5)
        stand(p, w)
        p.turn("Chest", 6 * w - 14 * r, -10 * w, 0).turn("Head", 4 * w + 6 * r, -4 * w, 5 * w)
        p.move("Gun", -.02 * w + shake, aim * w + shake, -.13 * w - .06 * r).turn("Gun", -13 * w - 9 * r, -10 * w, 0)

    def rocket(p, t):
        w = curve(t, (0, 0), (.6, 1), (2.1, 1), (2.8, 0))         # down on one knee
        r = kick(t, 1.45, .5)
        p.move("Hips", 0, -.33 * w, -.02 * w).foot("L", (-.04 * w, 0, .33 * w)).foot("R", (.03 * w, .06 * w, -.3 * w))
        p.turn("Hips", 0, 10 * w, 0).turn("Chest", -4 * w - 12 * r, -10 * w, 0).turn("Head", -4 * w + 5 * r, 0, 4 * w)
        p.turn("Gun", -10 * w - 5 * r, 0, 0).move("Gun", 0, 0, -.06 * r)

    walk, run = (.74, .62, .11), (1.2, .4, .15)
    pace = lambda k, l: k[0] / (k[1] * l)
    fire = {"Soldier": Move("Attack", 2.2, burst, False, hit=.8), "Elite": Move("Attack", 2.2, rail, False, hit=1.05), "Rocketeer": Move("Attack", 2.8, rocket, False, hit=1.45)}[kind]
    return [Move("Idle", 4, idle), Move("Walk", 14 / 15, go(*walk, 5, .018, -.045, 7), speed=pace(walk, 14 / 15)),
            Move("Run", 12 / 15, go(*run, 17, .035, -.07, 11), speed=pace(run, 12 / 15)), fire]


# --- mechs ----------------------------------------------------------------------
def gait(p, u, stride, duty, lift, curl, lean, bob, low, sway, roll):
    """Weight first: the trunk drops when a foot lands and leans over the leg that carries it."""
    s, c = math.sin(u * W), math.cos(u * W)
    p.move("Hips", -roll * .012 * s, low + bob * math.cos(2 * u * W + .9), 0).turn("Hips", lean * .4, sway * c, roll * .4 * s)
    p.turn("Chest", lean * .6 + 1.5 * math.cos(2 * u * W), -1.6 * sway * c, -roll * .6 * s)
    p.turn("Head", -lean * .7, .6 * sway * c, 0)
    walk_legs(p, u, stride, duty, lift, curl)
    return s, c


def mk1():
    axis = V((0, -math.sin(math.radians(10)), math.cos(math.radians(10))))
    spin = lambda p, a: p.set("Barrels", Matrix.Rotation(math.radians(a), 4, axis))

    def idle(p, u):
        b = math.sin(u * W)
        p.move("Hips", 0, -.05 + .025 * b, 0).turn("Chest", 1.5 * b, 4 * math.sin(u * W + 1), 0)
        p.turn("Head", 0, curve(u, (0, 0), (.25, 22), (.45, 22), (.7, -22), (.9, -22), (1, 0)), 0)
        p.turn("ArmL", 2 * b, 0, -2).turn("ArmR", -2 * b, 0, 2).turn("ForeL", -4 * b, 0, 0)
        spin(p, 360 * u)

    def walk(p, u):
        s, c = gait(p, u, 1.25, .62, .34, 10, 6, .06, -.12, 7, 6)
        p.turn("ArmL", 16 * c, 0, -3).turn("ArmR", -7 * c, 0, 3).turn("ForeL", -8 + 8 * c, 0, 0)

    def run(p, u):
        s, c = gait(p, u, 1.75, .5, .5, 14, 16, .1, -.2, 11, 7)
        p.turn("ArmL", 34 * c, 0, -8).turn("ArmR", -14 * c + 8, 0, 6).turn("ForeL", -22 + 18 * c, 0, 0)

    def shot(p, t):
        w = curve(t, (0, 0), (.8, 1), (2.6, 1), (3.2, 0))
        f = 1 if 1.8 <= t <= 2.6 else 0
        r = f * (.5 + .5 * math.sin((t - 1.8) * W * 7.5))
        p.foot("L", (-.1 * w, 0, .35 * w)).foot("R", (.15 * w, 0, -.35 * w)).move("Hips", 0, -.22 * w, -.05 * r)
        p.turn("Hips", 0, -8 * w, 0).turn("Chest", 4 * w - 3 * r, -8 * w, 0).turn("Head", 0, 12 * w, 0)
        p.turn("ArmR", -34 * w - 3 * r, 8 * w, 6 * w).turn("ForeR", 14 * w - 2 * r, 6 * w, 0)
        p.turn("ArmL", 10 * w, 0, -14 * w).turn("ForeL", -20 * w, 0, 0)
        spin(p, 720 * (curve(t, (0, 0), (1.8, 1)) ** 2) + 1100 * max(0, min(t, 2.6) - 1.8) + 200 * curve(t, (2.6, 0), (3.2, 1)))

    def punch(p, t):
        a, b = curve(t, (0, 0), (.7, 1)), snap(t, .7, .98)
        back = curve(t, (1.35, 0), (2.2, 1))
        wind, blow = a * (1 - b), b * (1 - back)
        shock = kick(t, .98, .3)
        p.foot("L", (0, .25 * math.sin(math.pi * max(0, min(1, (t - .7) / .28))), .75 * blow)).foot("R", (.1 * (wind + blow), 0, -.3 * (wind + blow)))
        p.move("Hips", 0, -.2 * wind - .3 * blow - .05 * shock, -.2 * wind + .38 * blow)
        p.turn("Hips", 0, -14 * wind + 18 * blow, 0).turn("Chest", -6 * wind + 16 * blow, -30 * wind + 34 * blow, -6 * wind).turn("Head", 0, 34 * wind - 38 * blow, 0)
        p.turn("ArmL", 52 * wind - 74 * blow + 5 * shock, 0, -24 * wind + 4 * blow).turn("ForeL", -48 * wind + 34 * blow, 0, 0)
        p.turn("ArmR", -14 * wind + 34 * blow, 0, 12 * (wind + blow))

    def stagger(p, u):
        b, q = math.sin(u * W), math.sin(2 * u * W)
        p.move("Hips", .08 * b, -.42, -.12).turn("Hips", 6, 0, 4 * b).turn("Chest", 24 + 3 * q, 5 * b, 5 * b).turn("Head", 14, 8 * q, 0)
        p.foot("L", (-.2, 0, .3)).foot("R", (.2, 0, -.25))
        p.both("Arm", -14 + 4 * q, 0, 8).both("Fore", 4, 0, 0)
        for side in "LR": clear(p, "Arm" + side, ("Fore" + side, "Barrels") if side == "R" else ("ForeL",))

    def defeat(p, t):
        q = kick(t, .1, .5)
        a, b = curve(t, (.1, 0), (.9, 1)), snap(t, .9, 1.6)
        land = kick(t, 1.6, .5)
        p.move("Hips", .1 * a, -.3 * a - .72 * b + .06 * land, -.15 * a).foot("L", (-.35 * a, 0, .5 * a)).foot("R", (.3 * a, 0, -.15 * a))
        p.turn("Hips", 6 * a + 6 * b, 0, 5 * a).turn("Chest", -14 * q + 16 * a + 14 * b - 4 * land, 0, 6 * b).turn("Head", 14 * a + 16 * b, 0, 10 * b)
        p.both("Arm", -20 * a - 12 * b, 0, 10 * a + 10 * b).both("Fore", 14 * a - 6 * b, 0, 0)
        for side in "LR": clear(p, "Arm" + side, ("Fore" + side, "Barrels") if side == "R" else ("ForeL",))

    return [Move("Idle", 4, idle), Move("Walk", 1.2, walk, speed=1.25 / (.62 * 1.2)), Move("Run", 1, run, speed=1.75 / .5),
            Move("Shot", 3.2, shot, False, hit=1.8), Move("Punch", 2.2, punch, False, hit=.98), Move("Stagger", 1.6, stagger), Move("Defeat", 2.6, defeat, False)]


def mk2():
    ends = ("FrontL", "FrontR", "BackL", "BackR")

    def idle(p, u):
        b = math.sin(u * W)
        p.move("Hips", 0, .03 * b, 0).turn("Chest", 0, curve(u, (0, 0), (.25, 14), (.45, 14), (.7, -14), (.9, -14), (1, 0)), 0)
        p.turn("Head", 0, 10 * math.sin(u * W + .6), 0).both("Cannon", -2 + 2 * b, 0, 0)

    def go(stride, duty, lift, bob, low, lean):
        def pose(p, u):
            s, c = math.sin(u * W), math.cos(u * W)
            p.move("Hips", 0, low + bob * math.cos(2 * u * W + .9), 0).turn("Hips", lean + 1.2 * math.cos(2 * u * W), 0, 2.2 * s)
            p.turn("Chest", -lean, 3 * c, -2 * s).both("Cannon", 2 * math.cos(2 * u * W + 1.5) - 3, 0, 0)
            walk_legs(p, u, stride, duty, lift, 0)
        return pose

    def shot(p, t):
        w = curve(t, (0, 0), (1, 1), (2.7, 1), (3.4, 0))
        l, r = kick(t, 1.8, .7), kick(t, 2.15, .7)
        p.move("Hips", 0, -.42 * w - .1 * (l + r), -.18 * (l + r)).turn("Hips", -3 * (l + r), 0, 3 * (r - l))
        for n in ends: p.foot(n, ((-.16 if n[-1] == "L" else .16) * w, 0, (.16 if n[0] == "F" else -.16) * w))
        p.turn("Chest", -3 * (l + r), 5 * (r - l), 0).turn("Head", 4 * w, 0, 0)
        for side, k in (("L", l), ("R", r)): p.turn("Cannon" + side, -7 * w - 6 * k, 0, 0).move("Cannon" + side, 0, 0, -.55 * k)

    def punch(p, t):
        """Rears up on its hind legs and stamps with both front feet."""
        a, b, back = curve(t, (0, 0), (.78, 1)), snap(t, .78, .98), curve(t, (1.45, 0), (2.4, 1))
        up, down = a * (1 - b), b * (1 - back)
        shock = kick(t, .98, .45)
        p.move("Hips", 0, .35 * up - .42 * down - .1 * shock, -.4 * up + .3 * down).turn("Hips", -24 * up + 7 * down, 0, 0).turn("Chest", -4 * up + 7 * down, 0, 0)
        p.turn("Head", 16 * up, 0, 0).both("Cannon", -10 * up + 9 * down + 6 * shock, 0, 0)
        for n, s in (("FrontL", -1), ("FrontR", 1)): p.foot(n, (s * -.25 * up, 1.75 * up, .35 * up + .4 * down))
        for n, s in (("BackL", -1), ("BackR", 1)): p.foot(n, (s * .1 * (up + down), 0, 0))

    def stagger(p, u):
        b, q = math.sin(u * W), math.sin(2 * u * W)
        p.move("Hips", .1 * b, -.62, 0).turn("Hips", 7 + q, 0, 5 * b).turn("Chest", 8, 7 * b, 0).turn("Head", 16, 8 * q, 0)
        p.turn("CannonL", 14 + 2 * q, 0, 0).turn("CannonR", 9 - 2 * q, 0, 0)
        for n in ends: p.foot(n, (-.2 if n[-1] == "L" else .2, 0, .12 if n[0] == "F" else -.12))

    def defeat(p, t):
        a, b = curve(t, (.1, 0), (.9, 1)), snap(t, .9, 1.5)
        land = kick(t, 1.5, .5)
        p.move("Hips", 0, -.35 * a - 1.4 * b + .08 * land, 0).turn("Hips", 6 * a - 2 * b, 0, 6 * a - 3 * b)
        for n in ends: p.foot(n, ((-1 if n[-1] == "L" else 1) * (.2 * a + .38 * b), 0, (1 if n[0] == "F" else -1) * (.12 * a + .25 * b)))
        p.turn("Chest", 4 * a + 6 * b - 3 * land, 0, 0).turn("Head", 12 * a + 14 * b, 0, 0).turn("CannonL", 9 * a + 9 * b, 0, 0).turn("CannonR", 5 * a + 7 * b, 0, 0)

    walk, run = (1.05, .68, .3), (1.5, .5, .42)
    return [Move("Idle", 4, idle), Move("Walk", 1.2, go(*walk, .04, -.08, 1), speed=walk[0] / (walk[1] * 1.2)), Move("Run", .8, go(*run, .07, -.18, 5), speed=run[0] / (run[1] * .8)),
            Move("Shot", 3.4, shot, False, hit=1.8), Move("Punch", 2.4, punch, False, hit=.98), Move("Stagger", 1.6, stagger), Move("Defeat", 2.4, defeat, False)]


def mk3():
    def idle(p, u):
        b = math.sin(u * W)
        p.move("Hips", 0, -.05 + .025 * b, 0).turn("Chest", -2 + 1.5 * b, -8, 0).turn("Head", 3, 8 + curve(u, (0, 0), (.3, 16), (.5, 16), (.75, -20), (.9, -20), (1, 0)), 0)
        p.foot("L", (-.08, 0, .12)).foot("R", (.1, 0, -.12))
        p.turn("ArmL", 3 * b, 0, -5).turn("ForeL", -10 - 3 * b, 0, 0).turn("ArmR", -2 * b, 0, 4).turn("Sword", 2 * b - 4, 0, 0)

    def walk(p, u):
        s, c = gait(p, u, 1.75, .62, .34, 14, 5, .05, -.09, 7, 4)
        p.turn("ArmL", 22 * c, 0, -4).turn("ForeL", -14 + 9 * c, 0, 0).turn("ArmR", -9 * c, 0, 6).turn("Sword", -12 + 4 * c, 0, 0)

    def run(p, u):
        s, c = gait(p, u, 2.3, .48, .6, 24, 16, .1, -.2, 12, 5)
        p.turn("ArmL", 42 * c, 0, -10).turn("ForeL", -46 + 16 * c, 0, 0)
        p.turn("ArmR", 6 - 8 * c, 0, 8).turn("ForeR", -30, 0, 0).turn("Sword", -62 + 5 * c, 0, 0)       # the blade upright beside it

    def shot(p, t):
        """Points, and the shoulders let their missiles go."""
        w = curve(t, (0, 0), (.8, 1), (2.5, 1), (3.2, 0))
        r = sum(kick(t, a, .25) for a in (1.8, 1.95, 2.1, 2.25))
        p.foot("L", (-.1 * w, 0, .4 * w)).foot("R", (.18 * w, 0, -.35 * w)).move("Hips", 0, -.2 * w - .04 * r, -.05 * r)
        p.turn("Hips", 0, 10 * w, 0).turn("Chest", 8 * w - 5 * r, 12 * w, 0).turn("Head", -4 * w, -20 * w, 0)
        p.turn("ArmL", -92 * w, 0, 6 * w).turn("ForeL", 34 * w, 0, 0).turn("ArmR", 26 * w, 0, 16 * w)
        clear(p, "Sword", ("Sword",))

    def punch(p, t):
        """Lifts the sword over its head and cuts down, one step forward."""
        a, b, back = curve(t, (0, 0), (.74, 1)), snap(t, .76, .98), curve(t, (1.5, 0), (2.6, 1))
        up, down = a * (1 - b), b * (1 - back)
        shock = kick(t, .98, .4)
        p.foot("R", (.05 * (up + down), .4 * math.sin(math.pi * max(0, min(1, (t - .66) / .32))), -.3 * up + .85 * down)).foot("L", (-.12 * (up + down), 0, .1 * up - .35 * down))
        p.move("Hips", 0, .02 * up - .34 * down - .05 * shock, -.2 * up + .4 * down)
        p.turn("Hips", -3 * up + 6 * down, 12 * up - 16 * down, 0).turn("Chest", -14 * up + 20 * down, 20 * up - 24 * down, 0).turn("Head", 8 * up - 14 * down, -26 * up + 32 * down, 0)
        p.turn("ArmR", -118 * up - 40 * down + 4 * shock, 0, 10 * up - 14 * down).turn("ForeR", -30 * up + 22 * down, 0, 0).turn("Sword", -28 * up - 2 * down, 0, 0)
        p.turn("ArmL", -40 * up + 36 * down, 0, -10 * up - 14 * down).turn("ForeL", -40 * up - 10 * down, 0, 0)
        clear(p, "Sword", ("Sword",))

    def stagger(p, u):
        b, q = math.sin(u * W), math.sin(2 * u * W)
        p.move("Hips", .08 * b, -.5, -.1).turn("Hips", 7, 0, 3 * b).turn("Chest", 24 + 3 * q, 6 * b, 4 * b).turn("Head", 18, 8 * q, 0)
        p.foot("L", (-.15, 0, .55)).foot("R", (.15, 0, -.45))
        p.turn("ArmL", -26 + 4 * q, 0, -8).turn("ForeL", 6, 0, 0).turn("ArmR", -22 + 4 * q, 0, 12)
        clear(p, "Sword", ("Sword",))

    def defeat(p, t):
        """Sinks on one knee and stays there, head down, with the point of the sword on the ground."""
        a, b = curve(t, (.1, 0), (.9, 1)), snap(t, .9, 1.6)
        land = kick(t, 1.6, .5)
        p.move("Hips", 0, -.35 * a - 1.12 * b + .06 * land, -.1 * a).foot("L", (-.12 * a, 0, .6 * a + .25 * b))
        toe(p, "R", (.12 * a, 0, -.5 * a - .75 * b), 50 * b)
        p.turn("Hips", 5 * a, 0, 0).turn("Chest", 14 * a + 14 * b - 4 * land, 0, 0).turn("Head", 14 * a + 16 * b, 0, 0)
        p.turn("ArmL", -26 * a - 14 * b, 0, -8 * a).turn("ForeL", 6 * a, 0, 0).turn("ArmR", -14 * a - 6 * b, 0, 12 * a).turn("ForeR", -12 * b, 0, 0)
        clear(p, "ArmL", ("ForeL",))
        clear(p, "Sword", ("Sword",))

    return [Move("Idle", 4, idle), Move("Walk", 1.4, walk, speed=1.75 / (.62 * 1.4)), Move("Run", 1.2, run, speed=2.3 / (.48 * 1.2)),
            Move("Shot", 3.2, shot, False, hit=1.8), Move("Punch", 2.6, punch, False, hit=.98), Move("Stagger", 1.6, stagger), Move("Defeat", 2.6, defeat, False)]


# --- machines: only their moving parts ----------------------------------------------
def fire(length, hit, back, tilt=0, also=()):
    def pose(p, t):
        r = sum(kick(t, h, min(.6, (length - hit) / 3)) for h in (hit, *also))
        w = curve(t, (0, 0), (hit * .7, 1), (length - .6, 1), (length, 0))
        p.turn("Barrel", -tilt * w, 0, 0).move("Barrel", 0, 0, -back * r)
    return Move("Attack", length, pose, False, hit=hit)


def spin(name, length, turns):
    def pose(p, u):
        for joint, axis, n in turns: p.turn(joint, **{axis: 360 * n * u})
    return Move(name, length, pose)


def pulse(length, hit):
    """The Relay strikes too: the dish leans back while the antenna sinks in, then both snap at the target."""
    def pose(p, t):
        w, r = curve(t, (0, 0), (hit * .8, 1), (hit, 1), (hit + .1, 0), (length, 0)), kick(t, hit, .8)
        p.turn("Dish", 24 * r - 16 * w, 0, 0).move("Core", 0, .55 * r - .3 * w, 0)
    return Move("Attack", length, pose, False, hit=hit)


def hover(p, u):
    b = math.sin(u * W)
    p.turn("PodL", -8 + 3 * b, 0, 0).turn("PodR", -8 - 3 * b, 0, 0)


CLIPS = {"Soldier": lambda: soldiers("Soldier"), "Rocketeer": lambda: soldiers("Rocketeer"), "Elite": lambda: soldiers("Elite"),
         "Guardian1": mk1, "Guardian2": mk2, "Guardian3": mk3,
         "Car": lambda: [fire(1.6, 1.05, .12, also=(1.18, 1.31))], "Tank": lambda: [fire(2.8, 1.85, .8, 3)], "SiegeTank": lambda: [fire(2.8, 1.85, .9, 3)],
         "Launcher": lambda: [fire(3.4, 1.85, .12, 32, also=(2.0, 2.15, 2.3))], "Relay": lambda: [spin("Idle", 4, (("Dish", "y", 1),)), pulse(2.6, 1.45)],
         "Helicopter": lambda: [spin("Idle", 1, (("Rotor", "y", 3), ("TailRotor", "x", 3)))], "Gunship": lambda: [Move("Idle", 4, hover)]}


def clips(id): return CLIPS[id]() if id in CLIPS else []
