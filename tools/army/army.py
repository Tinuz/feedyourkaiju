# The army: every unit as rig, shapes and clips. Village, City and Metropolis each bring something new.
#   build.py makes the files, shots.py the pictures. The kits are only needed to build.
from armykit import *

T = tokens(os.path.join(ROOT, "src", "shared", "ArtTokens.luau"))
UNITS = OrderedDict()


def unit(side, height=None, long=None):
    """height or long: the size in studs, on one scale for every axis."""
    def run(fn):
        def make():
            u = Unit(fn.__name__, T, side)
            fn(u)
            lo, hi, _ = u.bounds()
            u.resize(height / (hi.y - lo.y) if height else long / (hi.z - lo.z) if long else 1)
            return u.finish()
        UNITS[fn.__name__] = make
        return fn
    return run


mech = lambda: source("Mech", "SK_PolygonMech_Main_Full", "PolygonMech_Texture_01_A.png")
royale = lambda n: source("BattleRoyale", n, "PolygonBattleRoyale_Vehicles_01.png")
space = lambda n: source("SciFi", n, "PolygonSciFiSpace_Texture_01_A.png")
# Kit bones in our axes: x > 0 is the kit's left and our right. Only that side is used, the other is its mirror image.
B = {"Hips": (0, 2.65, 0), "Chest": (0, 3.29, 0), "Head": (0, 4.93, .22), "Arm": (1.06, 4.30, .03), "Fore": (1.56, 4.37, .08),
     "Hand": (2.64, 4.37, .06), "Leg": (.64, 2.47, 0), "Shin": (.64, 1.62, .1), "Foot": (.64, .39, -.14)}
FLIP = Matrix.Scale(-1, 4, (1, 0, 0))


def pair(u, name, parent, at):
    x, y, z = at
    for s, side in SIDES: u.joint(name + side, parent if parent in u.joints else parent + side, (s * x, y, z))


def both(u, name, *a, M, **k):
    u.kit(name + "R", *a, M=M, **k)
    u.kit(name + "L", *a, M=FLIP @ M, **k)


# --- vehicles ----------------------------------------------------------------------
@unit("Village", long=9.6)
def Tank(u):
    s, n = royale("SM_Veh_Tank_USA_01"), "SM_Veh_Tank_USA_"
    u.joint("Turret", "Base", (0, 1.55, .1))
    u.joint("Barrel", "Turret", (0, 1.92, 1.9))
    for k, side in (("L", "R"), ("R", "L")):
        u.joint("Track" + side, "Base", (1.4 if k == "L" else -1.4, .63, 0))
        u.kit("Track" + side, s, [n + "Track_" + k], lambda c: "frame", budget=170, cull=False)
        u.kit("Track" + side, s, [n + "Track_Wheel_%s_0%d" % (k, i) for i in range(1, 10)], lambda c: "metal", budget=330)
    u.kit("Base", s, n + "01", of_army, budget=620, small=.35)
    u.kit("Turret", s, n + "Turret_01", of_army, budget=700, small=.5, keep=lambda p: p.y < 2.75)
    u.kit("Barrel", s, n + "Turret_Barrel_01", of_army, budget=130, small=.3, M=near((0, 1.92, 1.9), (1.7, 1.7, .92)))
    u.tube("Barrel", "glow", [((0, 1.84, 5.05), .26), ((0, 1.83, 5.3), .26)], n=8)
    for i in (-1, 1):
        u.box("Base", "glow", (i * 1.35, 1.2, 3.86), (.55, .24, .3), chamfer=.05)
        u.box("Turret", "glow", (i * .95, 2.02, 2.05), (.5, .2, .4), chamfer=.04)
    u.mark("Muzzle", "Barrel", (0, 1.92, 5.6))


def wheels(u, s, n, axles, budget):
    """One mesh per axle: left and right turn together."""
    for i, (name, parts) in enumerate(axles):
        c, _ = span(s, [n + p for p in parts])
        u.joint(name, "Base", (0, c.y, c.z))
        u.kit(name, s, [n + p for p in parts], lambda c: "frame" if hsv(c)[2] < .32 else "metal", budget=budget, small=.12, flat=20)


@unit("Village", long=5.8)
def Car(u):
    """Light: a scout with a gun on its roof."""
    s, n = royale("SM_Veh_Armored_Car_01"), "SM_Veh_Armored_Car_"
    wheels(u, s, n, (("AxleF", ["Wheel_fl", "Wheel_fr"]), ("AxleR", ["Wheel_rl", "Wheel_rr"])), 260)
    u.kit("Base", s, [n + "01"], of_army, budget=900, small=.3, keep=lambda p: p.y < 2.12)
    u.kit("Base", s, [n + "Glass_01"], lambda c: "glass", budget=70)
    u.joint("Turret", "Base", (0, 2.1, -.35))
    u.tube("Turret", "frame", [((0, 2.02, -.35), .5), ((0, 2.2, -.35), .46)], n=10)
    u.hull("Turret", "armor", [(.42, 2.2, .15), (.5, 2.2, -.75), (.34, 2.75, .0), (.4, 2.75, -.75), (.25, 2.35, .4)])
    u.joint("Barrel", "Turret", (0, 2.5, .15))
    for x in (-.13, .13): u.tube("Barrel", "metal", [((x, 2.5, .1), .1), ((x, 2.5, 1.15), .08), ((x, 2.5, 1.2), .12), ((x, 2.5, 1.45), .12)], n=6)
    u.box("Turret", "glow", (0, 2.42, .42), (.5, .13, .12), chamfer=.03)
    for i in (-1, 1): u.box("Base", "glow", (i * .82, 1.12, 2.32), (.36, .2, .16), chamfer=.04)
    u.mark("Muzzle", "Barrel", (0, 2.5, 1.5))


def truck(u):
    """The chassis under the Relay and the Launcher; its load bed is empty."""
    s, n = royale("SM_Veh_Truck_01"), "SM_Veh_Truck_"
    wheels(u, s, n, (("AxleF", ["Wheel_fl", "Wheel_fr"]), ("AxleM", ["Wheel_rl_01", "Wheel_rr_01"]), ("AxleR", ["Wheel_rl_02", "Wheel_rr_02"])), 240)
    u.kit("Base", s, [n + "01"], of_army, budget=1150, small=.35)
    u.kit("Base", s, [n + "Glass_01"], lambda c: "glass", budget=60)
    for i in (-1, 1): u.box("Base", "glow", (i * 1.02, 1.08, 3.42), (.4, .24, .2), chamfer=.04)
    return s, n


@unit("City", long=10)
def Relay(u):
    """Carries the shield for the units around it. The antenna is violet: the game tells the player to break that first."""
    truck(u)
    u.hull("Base", "armor", [(1.35, 1.35, .75), (1.35, 1.35, -3.3), (1.2, 2.6, .55), (1.2, 2.6, -3.1), (1.35, 1.9, .8), (1.35, 1.9, -3.35)])
    for z in (-.1, -1.25, -2.4):
        for i in (-1, 1): u.box("Base", "frame", (i * 1.33, 2.0, z), (.12, .62, .8), chamfer=.04)
    u.tube("Base", "metal", [((0, 2.55, -1.3), .62), ((0, 2.95, -1.3), .5), ((0, 3.0, -1.3), .3), ((0, 4.3, -1.3), .22)], n=8)
    u.joint("Dish", "Base", (0, 4.3, -1.3))
    u.tube("Dish", "frame", [((0, 4.25, -1.3), .34), ((0, 4.62, -1.3), .3)], n=8)
    for s in (-1, 1):
        u.hull("Dish", "armor", [(s * .28, 4.35, -1.5), (s * .28, 5.5, -1.4), (s * 1.5, 4.55, -1.12), (s * 1.5, 5.4, -1.12), (s * 1.5, 4.7, -1.3), (s * .28, 4.35, -1.2), (s * .28, 5.5, -1.2)], mirror=False)
        u.box("Dish", "lab", (s * .92, 4.96, -1.1), (.85, .5, .14), turn=(0, -s * 7, 0), chamfer=.04)
    u.joint("Core", "Dish", (0, 5.75, -1.3))
    u.gem("Core", "lab", (0, 5.85, -1.3), (.42, .62, .42))


@unit("City", long=10)
def Launcher(u):
    """Eight missiles on a rack that tilts up before it fires."""
    truck(u)
    u.box("Base", "frame", (0, 1.5, -1.6), (2.2, .5, 3.4), chamfer=.1)
    u.joint("Turret", "Base", (0, 1.75, -2.5))
    u.tube("Turret", "metal", [((0, 1.7, -2.5), .85), ((0, 2.05, -2.5), .8)], n=10)
    for s in (-1, 1): u.hull("Turret", "armor", [(s * 1.15, 1.95, -2.1), (s * 1.15, 1.95, -3.2), (s * .95, 1.95, -2.1), (s * .95, 1.95, -3.2), (s * 1.15, 2.75, -2.4), (s * .95, 2.75, -2.4), (s * 1.15, 2.75, -2.8), (s * .95, 2.75, -2.8)], mirror=False)
    u.joint("Barrel", "Turret", (0, 2.5, -2.6))
    u.box("Barrel", "armor", (0, 2.95, -1.55), (1.86, 1.35, 3.6), chamfer=.16)
    u.box("Barrel", "trim", (0, 2.95, -1.0), (2.0, 1.48, .34), chamfer=.06)
    u.box("Barrel", "trim", (0, 2.95, -2.7), (2.0, 1.48, .34), chamfer=.06)
    for i in range(4):
        for k in range(2):
            x, y = (i - 1.5) * .43, 2.95 + (k - .5) * .56
            u.tube("Barrel", "frame", [((x, y, .2), .19), ((x, y, .34), .2)], n=8)
            u.spike("Barrel", "glow", (x, y, .3), (x, y, .72), .14, n=6)
    u.mark("Muzzle", "Barrel", (0, 2.95, .6))


@unit("Metropolis", long=12.5)
def SiegeTank(u):
    """Heavy of the capital: twin rail guns, skirts to the ground and a turret as wide as its hull."""
    s, n, g = royale("SM_Veh_Tank_Russia_01"), "SM_Veh_Tank_Russia_", space("SM_Prop_Turret_Large_02")
    wide = Matrix.Diagonal((1.3, 1, 1, 1))
    for k, side in (("L", "R"), ("R", "L")):
        u.joint("Track" + side, "Base", (1.95 if k == "L" else -1.95, .62, .1))
        u.kit("Track" + side, s, [n + "Track_" + k], lambda c: "frame", M=wide, budget=170, cull=False)
        u.kit("Track" + side, s, [n + "Track_Wheel_%s_0%d" % (k, i) for i in range(1, 8)], lambda c: "metal", M=wide, budget=260, small=.2)
    u.kit("Base", s, n + "01", of_army, M=wide, budget=700, small=.5, swap={"metal": "armor"})
    for i in (-1, 1):
        u.hull("Base", "armor", [(i * 2.5, .5, 2.9), (i * 2.5, .5, -2.9), (i * 2.62, 1.25, 3.3), (i * 2.62, 1.25, -3.6), (i * 2.35, 1.5, 3.4), (i * 2.35, 1.5, -3.7), (i * 2.3, .5, 2.9), (i * 2.3, .5, -2.9)], mirror=False)
        for z in (-2.3, -.75, .8, 2.3): u.box("Base", "frame", (i * 2.6, .98, z), (.12, .5, .16), chamfer=.03)
        u.box("Base", "glow", (i * 1.55, 1.25, 3.45), (.7, .2, .3), chamfer=.04)
    u.hull("Base", "armor", [(1.9, 1.35, 3.0), (1.6, .65, 3.75), (1.9, .9, 3.3), (1.6, 1.0, 4.1)])
    u.joint("Turret", "Base", (0, 1.95, -.2))
    top = "SM_Prop_Turret_Large_Top_Double_01" if "SM_Prop_Turret_Large_Top_Double_01" in g else [k for k in g if "Top" in k][0]
    gun = [k for k in g if "Barrel" in k][0]
    c, size = span(g, top)
    u.kit("Turret", g, top, of_space, M=near(c, (1.45, 1.05, 1.3), (0, 0, 0), (0, 2.65, -.55)), budget=800, small=.25, swap={"metal": "armor"})
    u.hull("Turret", "armor", [(1.7, 1.9, .9), (1.8, 1.9, -1.9), (1.45, 2.5, .7), (1.5, 2.6, -1.8), (.9, 1.95, 1.5), (.8, 2.4, 1.3)])
    c, size = span(g, gun)
    u.joint("Barrel", "Turret", (0, 2.72, .7))
    u.kit("Barrel", g, gun, of_space, M=near(c, (1.5, 1.35, 1.25), (0, 0, 0), (0, 2.72, 2.4)), budget=420, small=.2)
    u.mark("Muzzle", "Barrel", (0, 2.72, 2.4 + size.z * .625))
    u.box("Turret", "glow", (0, 2.2, 1.5), (1.0, .16, .14), chamfer=.03)


# --- aircraft ------------------------------------------------------------------------
@unit("City", long=13)
def Helicopter(u):
    """Not in the kits, so all our own: a narrow gunship with stub wings and a chin gun."""
    u.trunk = None
    u.hull("Base", "armor", [(.75, 1.6, 2.6), (.95, 1.5, .8), (.95, 1.6, -1.6), (.85, 3.4, 0), (.75, 3.5, -1.6), (.5, 1.2, 2.0), (.6, 1.1, -.8), (.45, 1.7, 4.2), (.35, 2.1, 4.3), (.6, 2.9, 1.6)])
    u.hull("Base", "glass", [(.5, 2.35, 3.75), (.62, 2.3, 2.3), (.45, 3.15, 2.2), (.62, 3.0, 1.0), (.42, 3.75, .95), (.5, 3.55, .2)])
    u.hull("Base", "trim", [(.62, 3.3, .4), (.62, 3.3, -2.0), (.45, 4.05, .1), (.45, 4.0, -1.9)])
    u.hull("Base", "armor", [(.5, 2.1, -1.2), (.45, 3.3, -1.2), (.2, 2.75, -6.4), (.18, 3.2, -6.4)])
    u.hull("Base", "armor", [(.1, 2.7, -5.6), (.1, 2.8, -6.7), (.08, 5.0, -6.9), (.08, 5.0, -7.5), (.1, 3.0, -7.0)])
    u.hull("Base", "stripe", [(.12, 4.55, -6.75), (.12, 4.55, -7.36), (.11, 4.95, -6.86), (.11, 4.95, -7.46)])
    for s in (-1, 1):
        u.hull("Base", "trim", [(s * .8, 2.1, .5), (s * .8, 2.1, -.9), (s * 2.6, 1.95, .1), (s * 2.6, 1.95, -.8), (s * .8, 2.35, .3), (s * .8, 2.35, -.8), (s * 2.6, 2.08, 0), (s * 2.6, 2.08, -.7)], mirror=False)
        u.tube("Base", "metal", [((s * 1.6, 1.62, -1.0), .32), ((s * 1.6, 1.62, .9), .34)], n=8)
        u.tube("Base", "glow", [((s * 1.6, 1.62, .9), .24), ((s * 1.6, 1.62, 1.0), .2)], n=8)
        u.tube("Base", "metal", [((s * 2.45, 1.7, -.9), .12), ((s * 2.45, 1.7, .8), .13), ((s * 2.45, 1.7, 1.2), 0)], n=6)
        u.tube("Base", "frame", [((s * .75, 3.35, -.9), .36), ((s * .75, 3.35, .7), .34)], n=8)
        u.tube("Base", "metal", [((s * 1.0, .62, 1.9), .09), ((s * 1.0, .32, 1.5), .09), ((s * 1.0, .32, -1.7), .09)], n=5)
        for z in (1.1, -1.1): u.tube("Base", "metal", [((s * 1.0, .35, z), .08), ((s * .6, 1.4, z * .9), .08)], n=5)
        u.hull("Base", "trim", [(s * .1, 3.0, -6.0), (s * .1, 3.0, -6.7), (s * 1.6, 3.0, -6.4), (s * 1.6, 3.0, -6.8), (s * .1, 3.12, -6.3), (s * 1.6, 3.08, -6.6)], mirror=False)
        u.box("Base", "glow", (s * .5, 1.75, 4.02), (.26, .2, .3), chamfer=.04)
    u.tube("Base", "metal", [((0, 4.0, -.8), .28), ((0, 4.6, -.8), .16)], n=8)
    u.joint("Rotor", "Base", (0, 4.6, -.8))
    u.tube("Rotor", "frame", [((0, 4.5, -.8), .4), ((0, 4.78, -.8), .3)], n=8)
    for i in range(4):
        M = shift((0, 4.66, -.8)) @ rot(0, i * 90 + 20, 0)
        box = [M @ V(p) for p in ((.2, -.03, -.17), (.2, -.03, .17), (5.4, .05, -.24), (5.4, .05, .24), (.2, .05, -.17), (.2, .05, .17), (5.4, .13, -.2), (5.4, .13, .2))]
        u.hull("Rotor", "frame", box, mirror=False)
        u.hull("Rotor", "stripe", [M @ V(p) for p in ((5.4, .04, -.25), (5.4, .04, .25), (5.8, .05, -.22), (5.8, .05, .22), (5.4, .14, -.21), (5.4, .14, .21), (5.8, .12, -.2), (5.8, .12, .2))], mirror=False)
    u.joint("TailRotor", "Base", (.28, 4.0, -7.0))
    for i in range(4):
        M = shift((.3, 4.0, -7.0)) @ rot(i * 90 + 30, 0, 0)
        u.hull("TailRotor", "frame", [M @ V(p) for p in ((-.03, .05, -.1), (.05, .05, .1), (-.03, 1.15, -.14), (.05, 1.15, .14), (.05, .05, -.1), (-.03, .05, .1), (.05, 1.15, -.14), (-.03, 1.15, .14))], mirror=False)
    u.joint("Turret", "Base", (0, 1.35, 2.9))
    u.gem("Turret", "frame", (0, 1.3, 2.9), (.42, .42, .42))
    u.tube("Turret", "metal", [((0, 1.2, 2.9), .13), ((0, 1.12, 4.7), .1)], n=6)
    u.mark("Muzzle", "Turret", (0, 1.12, 4.8))


@unit("City", long=14)
def Jet(u):
    """Crosses the battlefield in one pass; its engines light up behind it."""
    s, n = space("SM_Ship_Fighter_04"), "SM_Ship_Fighter_04"
    c, size = span(s, n)
    u.kit("Base", s, n, of_space, M=near(c, (.86, 1.15, 1), to=(0, 1.6, 0)), budget=2100, small=.7)
    for i in (-1, 1): u.mark("Exhaust" + ("L" if i < 0 else "R"), "Base", (i * 1.1, 1.9, -size.z / 2))
    u.mark("Muzzle", "Base", (0, 1.2, size.z / 2))


@unit("Metropolis", long=19)
def Gunship(u):
    """Hangs over the street on two tilting engines."""
    s, n = space("SM_Ship_Bomber_02"), "SM_Ship_Bomber_02"
    c, size = span(s, n)
    M = near(c, (.8, 1.1, .9), to=(0, 3, 0))
    side = size.x * .155                                 # beyond this lies an engine
    b, _ = span(s, n)
    u.kit("Base", s, n, of_space, M=M, budget=1500, small=.9, keep=lambda p: abs(p.x) < side)
    pair(u, "Pod", "Base", M @ V((size.x * .25, c.y, c.z)))
    for way, name in ((1, "PodR"), (-1, "PodL")): u.kit(name, s, n, of_space, M=M, budget=620, small=.9, keep=lambda p: p.x * way >= side)
    u.mark("Muzzle", "Base", (0, 1.8, size.z * .45))


@unit("Metropolis", long=4.6)
def Drone(u):
    """Comes in a swarm. One amber eye, two guns."""
    s, n = space("SM_Veh_Drone_Attach_01"), "SM_Veh_Drone_Attach_01"
    c, size = span(s, n)
    u.kit("Base", s, n, of_space, M=shift((0, .7, 0)) @ shift(-c), budget=900, small=.16)
    u.mark("Muzzle", "Base", (0, .6, size.z / 2))


# --- soldiers --------------------------------------------------------------------------
# Eleven stiff parts on eleven joints, and a weapon that is a part of its own. The game swaps the motors for ball sockets
# and hinges, and the same soldier is a ragdoll; the limits are in ragdoll.py. Nobody is hurt in sight: no wounds, no blood.
PARTS = (("Hips", ["Hips", "Root"], None), ("Chest", ["Spine_01", "Spine_02", "Spine_03", "Neck", "Clavicle_L", "Clavicle_R"], None), ("Head", ["Head", "Eyes", "Eyebrows"], None),
         ("Arm", ["Shoulder_L", "Elbow_L"], "Shoulder_L"), ("Fore", ["Shoulder_L", "Elbow_L"], "Elbow_L"), ("Leg", ["UpperLeg_L"], "UpperLeg_L"), ("Shin", ["LowerLeg_L", "Ankle_L", "Ball_L", "Toes_L"], "LowerLeg_L"))


def man(u, body="SK_Chr_MilitaryMale_01"):
    s = source("BattleRoyale", body, "PolygonBattleRoyale_Texture_01_A.png")
    b = s["bones"]
    mesh = next(k for k in s if k != "bones")
    u.joint("Hips", "Base", b["Hips"])
    u.joint("Chest", "Hips", b["Spine_01"])
    u.joint("Head", "Chest", b["Neck"])
    pair(u, "Arm", "Chest", b["Shoulder_L"])
    pair(u, "Fore", "Arm", b["Elbow_L"])
    pair(u, "Leg", "Hips", b["UpperLeg_L"])
    pair(u, "Shin", "Leg", b["LowerLeg_L"])
    fat = {"Arm": (1, 1.3, 1.3), "Fore": (1, 1.35, 1.35), "Leg": (1.28, 1, 1.28), "Shin": (1.3, 1, 1.3), "Head": (1.18, 1.12, 1.18), "Chest": (1.12, 1, 1.15), "Hips": (1.15, 1, 1.15)}
    for (j, bones, root), n in zip(PARTS, (90, 120, 110, 40, 44, 80, 90)):
        M = near(b[root] if root else u.joints[j]["at"], fat[j])
        e = b["Elbow_L"]
        cut = {"Arm": [(b["Shoulder_L"] - V((.05, 0, 0)), (-1, 0, 0)), (e + V((.015, 0, 0)), (1, 0, 0))], "Fore": [(e - V((.015, 0, 0)), (-1, 0, 0))]}.get(j)
        if root: both(u, j, s, mesh, of_man, M=M, cut=cut, bones=bones, budget=n, cull=False, small=.03, flat=20)
        else: u.kit(j, s, mesh, of_man, M=M, bones=bones, budget=n, cull=False, small=.03, flat=20)
    # Balls close the gaps of a folded limb; gloves replace fourteen finger bones.
    for name, r in (("Fore", .062), ("Arm", .1), ("Leg", .115), ("Shin", .082)):
        for _, side in SIDES: u.gem(name + side, "cloth", u.joints[name + side]["at"], (r, r, r))
    u.gem("Hips", "cloth", u.joints["Chest"]["at"], (.17, .12, .13))
    for k, side in SIDES:
        h = b["Hand_L"]
        u.box("Fore" + side, "strap", (k * (h.x + .055), h.y - .01, h.z), (.16, .1, .115), chamfer=.03)
        a = b["Ankle_L"]
        u.leg(side, ["Leg" + side, "Shin" + side], (k * a.x, a.y, a.z), 0 if k < 0 else .5, foot=False)
    return b


def wear(u, elite=False):
    """Helmet, vest and pack of our own. Elite: a closed mask and plates on shoulders, knees and shins."""
    k = 1.12 if elite else 1
    u.hull("Head", "armor", [(.17 * k, 1.68, .13), (.18 * k, 1.66, -.15), (.15, 1.83, .15), (.15, 1.86, -.12), (.07, 1.92, .08), (.07, 1.92, -.08), (.1, 1.72, .22), (.05, 1.75, .235), (.12, 1.63, -.2)])
    if elite:
        u.hull("Head", "trim", [(.13, 1.68, .16), (.14, 1.6, .02), (.05, 1.68, .2), (.06, 1.52, .17), (.1, 1.52, .05)])
        u.hull("Head", "armor", [(.02, 1.76, .24), (.02, 1.99, .04), (.02, 1.96, -.14), (.02, 1.85, -.2), (.02, 1.86, .18)])
    else:
        for s in (-1, 1): u.box("Head", "trim", (s * .175, 1.62, -.03), (.05, .13, .12), chamfer=0)
    u.box("Head", "glow", (0, 1.672, .185), (.235, .062, .06), chamfer=0)
    u.hull("Chest", "armor", [(.2, 1.41, .1), (.13, 1.45, .1), (.23, 1.28, .16), (.21, 1.06, .13), (.09, 1.3, .22), (.09, 1.09, .19), (.23, 1.08, .0), (.24, 1.26, .0)])
    u.hull("Chest", "armor", [(.2, 1.42, -.13), (.23, 1.28, -.19), (.21, 1.06, -.15), (.23, 1.08, -.03), (.24, 1.26, -.03), (.1, 1.45, -.12)])
    for s in (-1, 1): u.box("Chest", "trim", (s * .14, 1.44, -.02), (.085, .07, .27), chamfer=0)
    u.box("Chest", "strap" if not elite else "trim", (0, 1.25, -.25), (.33, .38, .16), chamfer=.04)
    if elite:
        for s in (-1, 1): u.tube("Chest", "metal", [((s * .09, 1.05, -.3), .05), ((s * .09, 1.38, -.3), .05), ((s * .09, 1.44, -.3), .025)], n=6)
        u.box("Chest", "glow", (0, 1.27, -.335), (.05, .2, .03), chamfer=0)
        u.gem("Chest", "glow", (0, 1.3, .215), (.05, .05, .03))
    else:
        for x in (-.11, 0, .11): u.box("Chest", "strap", (x, 1.1, .205), (.085, .13, .07), chamfer=0)
        u.tube("Chest", "frame", [((.13, 1.4, -.27), .012), ((.14, 1.95, -.31), .008)], n=3)
    for s, side in SIDES:
        a, e, n = (u.joints[j + side]["at"] for j in ("Arm", "Fore", "Shin"))
        r = 1.3 if elite else 1
        u.box("Arm" + side, "armor", a + V((s * .055, .055 * r, 0)), (.2 * r, .1, .2 * r), chamfer=.045)
        u.box("Fore" + side, "strap" if not elite else "armor", e + V((s * .13, .03, 0)), (.14, .09, .13 if not elite else .16), chamfer=.03)
        u.box("Shin" + side, "armor", n + V((0, .0, .095)), (.13 * r, .16, .06), chamfer=.03)
        if elite:
            u.box("Shin" + side, "armor", n + V((0, -.19, .085)), (.13, .22, .06), chamfer=0)
            u.box("Leg" + side, "armor", n + V((s * .07, .24, .02)), (.07, .2, .15), chamfer=.03)


def hold(u, build, grip, right, left, tilt=(8, 14, 0)):
    """The weapon hangs on the chest and both hands follow it, whatever the body does. right, left: points on the weapon."""
    u.xf = shift(grip) @ rot(*tilt)
    u.joint("Gun", "Chest", (0, 0, 0))
    build(u)
    right, left = u.xf @ V(right), u.xf @ V(left)
    u.xf = Matrix.Identity(4)
    # Bend the arms first: the plane of the elbow follows from this rest pose.
    u.settle(lambda p: p.turn("ArmR", 0, 0, -62).turn("ForeR", 0, -80, 0).turn("ArmL", 0, 0, 62).turn("ForeL", 0, 80, 0))
    for s, side in SIDES:
        u.leg("Hand" + side, ["Arm" + side, "Fore" + side], u.joints["Fore" + side]["at"] + V((-s * .055, 0, .31)), 0, foot=False)
    u.holds = {"HandR": ("Gun", right), "HandL": ("Gun", left)}
    u.settle(lambda p: None)


def rifle(u):
    u.box("Gun", "frame", (0, .05, .04), (.065, .1, .4), chamfer=0)
    u.box("Gun", "trim", (0, .055, .33), (.075, .085, .22), chamfer=0)
    u.tube("Gun", "metal", [((0, .065, .42), .018), ((0, .065, .62), .018), ((0, .065, .62), .028), ((0, .065, .7), .028)], n=6)
    u.hull("Gun", "frame", [(.022, .08, -.15), (.022, .02, -.15), (.026, .09, -.38), (.026, -.07, -.38)])
    u.box("Gun", "frame", (0, -.05, -.02), (.045, .12, .06), turn=(-14, 0, 0), chamfer=0)
    u.box("Gun", "metal", (0, -.08, .12), (.042, .18, .075), turn=(12, 0, 0), chamfer=0)
    u.box("Gun", "frame", (0, .135, .05), (.04, .055, .15), chamfer=0)
    u.box("Gun", "glow", (0, .135, .13), (.028, .04, .02), chamfer=0)
    u.mark("Muzzle", "Gun", (0, .065, .72))


def launcher(u):
    u.tube("Gun", "trim", [((0, .02, -.62), .1), ((0, .02, -.5), .06), ((0, .02, .5), .06), ((0, .02, .54), .075), ((0, .02, .6), .075)], n=8)
    u.tube("Gun", "frame", [((0, .02, -.18), .074), ((0, .02, .16), .074)], n=8)
    u.tube("Gun", "stripe", [((0, .02, -.4), .068), ((0, .02, -.34), .068)], n=8)
    u.tube("Gun", "metal", [((0, .02, .58), .05), ((0, .02, .7), .095), ((0, .02, .82), .085)], n=8)
    u.spike("Gun", "glow", (0, .02, .82), (0, .02, 1.0), .085, n=8)
    u.box("Gun", "frame", (0, -.09, -.02), (.045, .15, .06), turn=(-10, 0, 0), chamfer=0)
    u.box("Gun", "frame", (0, -.08, .26), (.045, .13, .055), chamfer=0)
    u.box("Gun", "frame", (-.09, .09, .1), (.05, .07, .16), chamfer=0)
    u.mark("Muzzle", "Gun", (0, .02, 1.02))
    u.mark("Exhaust", "Gun", (0, .02, -.64))


def lance(u):
    """The rifle of the capital: a long rail with a glowing chamber."""
    u.box("Gun", "armor", (0, .05, .0), (.085, .13, .42), chamfer=.03)
    for y in (.0, .1): u.box("Gun", "metal", (0, y + .005, .48), (.05, .035, .6), chamfer=0)
    u.box("Gun", "glow", (0, .055, .4), (.03, .04, .5), chamfer=0)
    u.box("Gun", "frame", (0, .055, .76), (.075, .15, .07), chamfer=0)
    u.hull("Gun", "trim", [(.03, .1, -.2), (.03, .0, -.2), (.035, .11, -.42), (.035, -.08, -.42)])
    u.box("Gun", "frame", (0, -.06, -.04), (.045, .13, .06), turn=(-14, 0, 0), chamfer=0)
    u.box("Gun", "frame", (0, -.05, .22), (.045, .1, .05), chamfer=0)
    u.box("Gun", "frame", (0, .15, .02), (.04, .07, .2), chamfer=0)
    u.mark("Muzzle", "Gun", (0, .055, .82))


@unit("Village", height=1.9)
def Soldier(u):
    """Small on purpose: a squad shows how big the Kaiju is."""
    man(u)
    wear(u)
    hold(u, rifle, (.06, 1.15, .27), (.0, -.05, -.02), (0, .0, .24))


@unit("Village", height=1.9)
def Rocketeer(u):
    man(u, "SK_Chr_MilitaryFemale_01")
    wear(u)
    hold(u, launcher, (.2, 1.5, .22), (0, -.1, -.02), (0, -.1, .26), tilt=(0, 3, 0))


@unit("Metropolis", height=2.05)
def Elite(u):
    man(u)
    wear(u, True)
    hold(u, lance, (.05, 1.15, .25), (0, -.05, -.04), (0, -.05, .22))


# --- mechs -------------------------------------------------------------------------
def fist(u, joint, M, curl=62):
    """The kit hand, closed: every finger bone turns further than the one before."""
    m, b = mech(), mech()["bones"]
    u.kit(joint, m, ["geo_l_hand", "geo_l_hand_armor_02"], of_mech, M=M, budget=420, small=.2, flat=14)
    for name, bones, turn in (("index", ["indexFinger_01_l", "indexFinger_02_l", "indexFinger_03_l"], curl), ("mid", ["finger_01_l", "finger_02_l", "finger_03_l"], curl), ("thumb", ["thumb_01_l", "thumb_02_L"], 30)):
        way = Matrix.Identity(4)
        for i, bone in enumerate(bones):
            at = b[bone]
            way = way @ shift(at) @ (rot(0, 0, -turn) if name != "thumb" else rot(0, 35, -turn)) @ shift(-at)
            u.kit(joint, m, "geo_l_%s_0%d" % (name, i + 1), of_mech, M=M @ way, budget=70, small=.1)


def legs(u, k, hip, knee, ankle, thigh, shin, foot, feet=1, phase=(0, .5)):
    """Two legs from kit parts. k: thickness of thigh, shin and foot; the length follows from the joints."""
    m = mech()
    pair(u, "Leg", "Hips", hip)
    pair(u, "Shin", "Leg", knee)
    pair(u, "Foot", "Shin", ankle)
    for (j, a, c, parts, n, budget) in (("Leg", hip, knee, thigh, k[0], 900), ("Shin", knee, ankle, shin, k[1], 1100)):
        a0, c0 = V(B[j]), V(B["Shin" if j == "Leg" else "Foot"])
        long = (V(c) - V(a)).length / (c0 - a0).length
        turn = (c0 - a0).normalized().rotation_difference((V(c) - V(a)).normalized()).to_matrix().to_4x4()
        both(u, j, m, parts, of_mech, M=shift(a) @ turn @ Matrix.Diagonal((n, long, n, 1)) @ shift(-a0), budget=budget, small=.2, flat=14)
    both(u, "Foot", m, foot, of_mech, M=near(B["Foot"], k[2], to=ankle), budget=800, small=.2, flat=14)
    for (s, side), p in zip(SIDES, phase): u.leg(side, ["Leg" + side, "Shin" + side, "Foot" + side], (s * ankle[0], ankle[1], ankle[2]), p)


GUN = ["SM_Wep_GattlingGun_01", "SM_Wep_GattlingGun_01_Ammo_01", "SM_Wep_GattlingGun_01_Barrels_01"]


def weapon(name): return source("Mech", name, "PolygonMech_Texture_01_A.png")


@unit("Village", height=17.5)
def Guardian1(u):
    """A bulldozer on legs: no neck, a fist like a wrecking ball and a rotary cannon. The core sits in the hatch."""
    m = mech()
    u.joint("Hips", "Base", (0, 2.2, 0))
    u.joint("Chest", "Hips", (0, 2.65, 0))
    u.joint("Head", "Chest", (0, 4.35, .45))
    trunk = near((0, 3.3, 0), (1.75, 1.12, 1.5), to=(0, 2.6, 0))
    u.joint("Core", "Chest", trunk @ V((0, 3.88, .82)))
    legs(u, (1.6, 1.95, 1.9), (.95, 2.2, 0), (1.1, 1.4, .34), (1.15, .66, -.2), ["geo_l_upperleg", "geo_l_upperleg_armor_01"],
         ["geo_l_lowerleg", "geo_l_lowerleg_knee_armor_06", "geo_l_lowerleg_shin_armor_01"], ["geo_l_ankle", "geo_l_ankle_heel_03", "geo_l_ball_05"])
    u.kit("Hips", m, ["geo_c_hips", "geo_c_hips_armor_01", "geo_c_hips_belt_04"], of_mech, M=near(B["Hips"], (1.6, 1.0, 1.4), to=(0, 2.15, 0)), budget=700, small=.2, flat=14)
    u.kit("Chest", m, ["geo_c_chest", "geo_c_cockpit_door_02"], of_mech, M=trunk, budget=1700, small=.22, flat=14, swap={"glow": "frame"})
    u.kit("Chest", m, ["geo_c_collar_03", "geo_l_chest_attach_weapon_06", "geo_l_exhaust"], of_mech, M=trunk, budget=900, small=.22, flat=14)
    u.kit("Chest", m, ["geo_l_chest_attach_weapon_06", "geo_l_exhaust"], of_mech, M=FLIP @ trunk, budget=520, small=.22, flat=14)
    at = trunk @ V((0, 3.9, .8))
    u.tube("Chest", "frame", [(at - V((0, 0, .15)), .5), (at + V((0, 0, .1)), .46), (at + V((0, 0, .14)), .36)], n=8)
    u.tube("Core", "core", [(at - V((0, 0, .1)), .33), (at + V((0, 0, .15)), .31), (at + V((0, 0, .21)), .17)], n=8)
    u.kit("Head", m, "geo_c_head_08", of_mech, M=near(B["Head"], 1.35, to=(0, 4.42, .42)), budget=800, small=.14, flat=14)
    pair(u, "Arm", "Chest", (2.0, 3.95, 0))
    pair(u, "Fore", "Arm", (2.42, 3.05, -.12))
    both(u, "Arm", m, "geo_l_shoulder", of_mech, M=near(B["Arm"], 1.8, (0, 0, -68), (2.0, 3.95, 0)), budget=420, small=.2, flat=14)
    both(u, "Arm", m, "geo_l_shoulder_armor_08_heavy", of_mech, M=near(B["Arm"], (1.6, 1.8, 1.8), (0, 0, -14), (1.95, 3.95, 0)), budget=900, small=.24, flat=14)
    arm = FLIP @ near(B["Fore"], 1.75, (0, -62, -46), (2.42, 3.05, -.12))
    u.kit("ForeL", m, ["geo_l_elbow", "geo_L_elbow_armor_04"], of_mech, M=arm, budget=1000, small=.2, flat=14)
    fist(u, "ForeL", arm @ near(B["Hand"], 1.45))
    g = weapon("SM_Wep_GattlingGun_01")
    c, size = span(g, GUN)
    gun = near(c, 1.0, (10, 0, 0), (2.5, 2.4, 1.4))
    u.kit("ForeR", g, GUN[:2], of_mech, M=gun, budget=1000, small=.25, flat=14)
    b, _ = span(g, GUN[2])
    u.joint("Barrels", "ForeR", gun @ b)                 # turns around its own length while it fires
    u.kit("Barrels", g, GUN[2], of_mech, M=gun, budget=500, small=.2, flat=14)
    u.kit("ForeR", m, "geo_l_elbow", of_mech, M=near(B["Fore"], 1.75, (0, -60, -60), (2.42, 3.05, -.12)), budget=300, small=.2, flat=14)
    u.mark("Muzzle", "ForeR", (2.5, 1.95, 3.7))


@unit("City", height=26)
def Guardian2(u):
    """A fortress that walks on four legs, with a siege cannon on each shoulder. It has no arms: it stamps."""
    m, g = mech(), space("SM_Prop_Turret_Large_02")
    u.joint("Hips", "Base", (0, 2.75, 0))
    u.joint("Chest", "Hips", (0, 3.35, 0))
    u.joint("Head", "Chest", (0, 5.0, .75))
    k = (2.05, 2.3, 2.3)
    for name, z in (("Front", 1), ("Back", -1)):
        hip, knee, ankle = (1.0, 2.85, z * .75), (1.9, 3.3, z * 1.45), (2.3, .62, z * 2.05)
        pair(u, name + "Leg", "Hips", hip)
        pair(u, name + "Shin", name + "Leg", knee)
        pair(u, name + "Foot", name + "Shin", ankle)
        for j, a, c, parts, n, budget in (("Leg", hip, knee, ["geo_l_upperleg", "geo_l_upperleg_armor_05"], k[0], 520), ("Shin", knee, ankle, ["geo_l_lowerleg", "geo_l_lowerleg_knee_armor_03", "geo_l_lowerleg_shin_armor_05"], k[1], 900)):
            a0, c0 = V(B[j]), V(B["Shin" if j == "Leg" else "Foot"])
            long = (V(c) - V(a)).length / (c0 - a0).length
            face = rot(0, 38 if z > 0 else 142, 0)          # the knee plate looks outward
            way = (face.to_3x3() @ (c0 - a0)).normalized()
            turn = way.rotation_difference((V(c) - V(a)).normalized()).to_matrix().to_4x4()
            both(u, name + j, m, parts, of_mech, M=shift(a) @ turn @ face @ Matrix.Diagonal((n, long, n, 1)) @ shift(-a0), budget=budget, small=.2, flat=14)
        for s, side in SIDES:
            x, y, zz = s * ankle[0], ankle[1], ankle[2]
            u.hull(name + "Foot" + side, "armor", [(x + a * .42, .34, zz + b * .42) for a in (-1, 1) for b in (-1, 1)] + [(x + a * .24, .85, zz + b * .24) for a in (-1, 1) for b in (-1, 1)], mirror=False)
            u.tube(name + "Foot" + side, "frame", [((x, 0, zz), .74), ((x, .2, zz), .7), ((x, .4, zz), .42)], n=8)
            for i in range(4):
                w = math.radians(45 + i * 90)
                u.box(name + "Foot" + side, "metal", (x + math.sin(w) * .68, .17, zz + math.cos(w) * .68), (.36, .34, .42), turn=(0, 45 + i * 90, 0), taper=(.8, .6), chamfer=.05)
        for (s, side), p in zip(SIDES, (0, .5) if z > 0 else (.5, 0)):
            u.leg(name + side, [name + j + side for j in ("Leg", "Shin", "Foot")], (s * ankle[0], ankle[1], ankle[2]), p)
    # the deck the legs hang on
    u.hull("Hips", "trim", [(1.05, 2.5, 1.0), (1.05, 2.5, -1.0), (.7, 2.3, 1.5), (.7, 2.3, -1.5), (1.25, 2.9, .8), (1.25, 2.9, -.8), (.75, 3.0, 1.75), (.75, 3.0, -1.75), (.5, 2.1, .6), (.5, 2.1, -.6)])
    u.hull("Hips", "armor", [(1.2, 2.95, .75), (1.2, 2.95, -.75), (.8, 3.05, 1.8), (.8, 3.05, -1.8), (.75, 3.4, 1.1), (.75, 3.4, -1.1), (1.0, 3.35, .5), (1.0, 3.35, -.5), (.6, 2.75, 1.85), (.6, 2.75, -1.85)])
    for z in (-1, 1): u.box("Hips", "glow", (0, 2.9, z * 1.84), (.7, .12, .1), chamfer=.03)
    for s in (-1, 1):
        for i in range(3): u.box("Hips", "stripe", (s * 1.17, 3.12, -.32 + i * .32), (.14, .2, .13), turn=(20, 0, 0), chamfer=0)
    u.tube("Hips", "metal", [((0, 3.2, 0), .95), ((0, 3.55, 0), .85)], n=10)
    trunk = near((0, 3.07, 0), (1.5, 1.0, 1.4), to=(0, 3.45, 0))
    u.kit("Chest", m, ["geo_c_chest", "geo_c_cockpit_door_03"], of_mech, M=trunk, budget=1300, small=.24, flat=14, swap={"glow": "frame"})
    u.kit("Chest", m, ["geo_c_collar_01"], of_mech, M=trunk, budget=380, small=.22, flat=14)
    at = trunk @ V((0, 3.86, .86))
    u.joint("Core", "Chest", at)
    u.tube("Chest", "frame", [(at - V((0, 0, .2)), .62), (at + V((0, 0, .1)), .56), (at + V((0, 0, .16)), .44)], n=6)
    u.tube("Core", "core", [(at - V((0, 0, .1)), .41), (at + V((0, 0, .17)), .38), (at + V((0, 0, .26)), .2)], n=6)
    u.kit("Head", m, "geo_c_head_04", of_mech, M=near(B["Head"], 1.25, to=(0, 5.05, .55)), budget=800, small=.14, flat=14, keep=lambda p: p.y < 5.45)
    top, gun = next(k for k in g if "Top" in k), next(k for k in g if "Barrel" in k)
    # one siege cannon per shoulder
    pair(u, "Cannon", "Chest", (1.45, 5.0, -.1))
    c, size = span(g, gun)
    both(u, "Cannon", g, gun, of_space, M=near(c, (.78, 1.0, .95), to=(1.6, 5.2, 1.55)), budget=420, small=.2)
    for s, side in SIDES:
        q = "Cannon" + side
        u.hull(q, "armor", [(s * x, y, z) for x in (.98, 2.22) for y, z in ((4.72, .55), (4.72, -1.1), (5.62, .35), (5.62, -1.0), (5.2, .8), (5.2, -1.45))], mirror=False)
        u.hull(q, "trim", [(s * x, y, z) for x in (1.2, 2.0) for y, z in ((5.6, .2), (5.6, -.95), (5.85, 0), (5.85, -.8))], mirror=False)
        u.tube(q, "metal", [((s * .8, 5.05, -.1), .4), ((s * 1.05, 5.05, -.1), .4)], n=8)
        u.box(q, "glow", (s * 2.24, 5.2, -.3), (.06, .16, .9), chamfer=0)
        for i in range(3): u.box(q, "frame", (s * 1.6, 5.15, -1.35 - i * .02), (.9, .14, .3), turn=(0, 0, 0), chamfer=.03) if i == 0 else None
        u.mark("Muzzle" + side, q, (s * 1.6, 5.2, 1.55 + size.z * .475))
    # reactor and exhausts at the back
    u.kit("Chest", m, "geo_c_cargo_02", of_mech, M=near((0, 2.95, -.4), (1.9, 1.6, 1.5), to=(0, 4.35, -1.35)), budget=420, small=.25, flat=14)


@unit("Metropolis", height=37)
def Guardian3(u):
    """The knight of the capital: horned helmet, shoulders like city gates, wings of steel and a sword as long as a street is wide."""
    m = mech()
    u.joint("Hips", "Base", (0, 3.0, 0))
    u.joint("Chest", "Hips", (0, 3.55, 0))
    u.joint("Head", "Chest", (0, 5.35, .15))
    legs(u, (1.25, 1.45, 1.45), (.66, 2.95, 0), (.86, 1.78, .3), (.95, .5, -.2), ["geo_l_upperleg", "geo_l_upperleg_armor_04"],
         ["geo_l_lowerleg", "geo_l_lowerleg_knee_armor_07", "geo_l_lowerleg_shin_armor_05"], ["geo_l_ankle", "geo_l_ankle_heel_02", "geo_l_ball_02"])
    u.kit("Hips", m, ["geo_c_hips", "geo_c_hips_armor_02", "geo_c_hips_belt_02"], of_mech, M=near(B["Hips"], (1.1, .95, 1.15), to=(0, 3.0, 0)), budget=1300, small=.22, flat=14)
    trunk = near((0, 3.3, 0), (1.45, 1.05, 1.35), to=(0, 3.6, 0))
    u.kit("Chest", m, ["geo_c_chest", "geo_c_cockpit_door_01"], of_mech, M=trunk, budget=1600, small=.24, flat=14, swap={"glow": "frame"})
    u.kit("Chest", m, "geo_c_collar_02", of_mech, M=trunk, budget=420, small=.22, flat=14)
    for M in (trunk, FLIP @ trunk):
        u.kit("Chest", m, ["geo_l_jetpack_intakes_02"], of_mech, M=M @ near((.5, 4.2, -.6), (1.0, 1.15, 1.0)), budget=420, small=.25, flat=14)
    at = trunk @ V((0, 3.95, .8))
    u.joint("Core", "Chest", at)
    u.tube("Chest", "trim", [(at - V((0, 0, .2)), .52), (at + V((0, 0, .08)), .5), (at + V((0, 0, .16)), .38)], n=8)
    u.tube("Core", "core", [(at - V((0, 0, .1)), .35), (at + V((0, 0, .17)), .33), (at + V((0, 0, .27)), .16)], n=8)
    u.hull("Chest", "armor", [at + V(p) for p in ((.12, .42, .12), (.5, .95, -.02), (.1, .95, .02), (.75, .55, -.12))])
    u.hull("Chest", "armor", [at + V(p) for p in ((.12, -.42, .12), (.42, -.8, -.02), (.05, -.95, .05), (.62, -.35, -.08))])
    u.kit("Head", m, "geo_c_head_02", of_mech, M=near(B["Head"], 1.28, to=(0, 5.42, .18)), budget=1150, small=.12, flat=12)
    pair(u, "Arm", "Chest", (1.5, 4.72, 0))
    pair(u, "Fore", "Arm", (1.76, 3.78, -.06))
    way = near(B["Arm"], (1.95, 1.5, 1.5), (0, 0, -68), (1.5, 4.72, 0))
    both(u, "Arm", m, "geo_l_shoulder", of_mech, M=way, budget=420, small=.2, flat=14)
    both(u, "Arm", m, "geo_l_shoulder_armor_03", of_mech, M=near(B["Arm"], (1.08, 1.75, 1.6), (0, 0, -16), (1.42, 4.78, 0)), budget=900, small=.24, flat=14)
    arm = near(B["Fore"], (1.25, 1.5, 1.5), (0, -58, -52), (1.76, 3.78, -.06))
    both(u, "Fore", m, ["geo_l_elbow", "geo_l_elbow_armor_05"], of_mech, M=arm, budget=1000, small=.2, flat=14)
    fist(u, "ForeL", FLIP @ arm @ near(B["Hand"], (1.1, 1, 1)))
    # the sword is a joint of its own, so the wrist can swing it
    wrist = arm @ V(B["Hand"])
    u.joint("Sword", "ForeR", wrist)
    fist(u, "Sword", arm @ near(B["Hand"], (1.1, 1, 1)), curl=70)
    w = weapon("SM_Wep_Sword_01")
    hand = arm @ V((3.02, 4.2, 0))
    blade = shift(hand) @ rot(118, 0, 0)                  # the grip lies in the origin of the kit part, the blade goes up
    u.kit("Sword", w, "SM_Wep_Sword_01", lambda c: {"armor": "stripe", "glow": "glow"}.get(of_mech(c), of_mech(c)), M=blade @ Matrix.Diagonal((1.3, 1.12, 1.3, 1)), budget=640, small=.2, flat=12)
    for x in (-.11, .11): u.hull("Sword", "glow", [blade @ V((x * q, y, z)) for q in (.4, 1) for y, z in ((1.35, -.03), (1.35, .03), (3.2, -.03), (3.2, .03))], mirror=False)
    u.mark("Tip", "Sword", blade @ V((0, 3.9, 0)))
    for s, side in SIDES: u.mark("Muzzle" + side, "Chest", (s * .9, 5.6, .4))


if __name__ == "__main__":
    print(list(UNITS))
