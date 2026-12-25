# Ironhaven City (zone Ironhaven). Main street under the viaduct to a round square at the terminal. From there an open
# quay and a sheltered passage behind the warehouses both lead east. The red bridge closes the horizon.
import math
from plankit import *
P = PLAN = Plan("Ironhaven", "Ironhaven City", ["ironhaven"])
SEA = -4.5
main = smooth([(-14, 300), (-10, 230), (-4, 160), (2, 100), (6, 40), (12, -20), (20, -70), (24, -116)], 7)
T = (24, -116); RT = 53
via = smooth([(-560, 120), (-420, 66), (-200, 20), (-60, -8), (12, -18), (150, -28), (300, -20), (460, 20), (600, 80)], 10)
cross = smooth([(-340, 92), (-160, 76), (0, 64), (160, 58), (340, 70)], 8)
edge = lambda x: -200 + .12 * x
south = smooth([(-330, 334), (-160, 317), (-14, 312), (140, 317), (330, 336)], 8)          # the street that closes the view behind the start
quay = smooth([(24, -116), (54, -151), (92, -164), (140, -158.4), (240, -146.6), (306, -136), (344, -98)], 8)
passage = smooth([(24, -116), (74, -92), (130, -85.6), (240, -72.2), (310, -66), (344, -84)], 8)
SHORE = [(-560, edge(-560)), (560, edge(560))]
LAND = [SHORE[0], SHORE[1], (620, 420), (-620, 420)]
WEST = [(-1300, -470), (-420, -480), (-160, -452), (-20, -400), (52, -392), (70, -430), (40, -520), (120, -680), (200, -1300), (-1300, -1300)]
EAST = [(706, -650), (790, -610), (940, -610), (1500, -520), (1500, -1300), (700, -1300), (680, -720)]
def tone(n, c, r):
    if n.y < .5: return "StoneDeep"
    return r.choice(("PavementDeep", "Pavement2", "Pavement2", "Pavement"))
def far(n, c, r): return r.choice(("FarGreenDeep", "FarBlue", "FarGreenDeep"))
P.layer("land", mesh="Land", area=LAND, height=lambda x, z: -.05, step=36, tone=tone, skirt=(-9, ("StoneDeep",)))
P.layer("land", mesh="Far", area=WEST, height=lambda x, z: -1, step=90, tone=far, skirt=(-9, ("Steel", "RockLight"))); P.layer("land", mesh="Far", area=EAST, height=lambda x, z: -1, step=90, tone=far, skirt=(-9, ("Steel", "RockLight")))
P.layer("sea", mesh="Sea", y=SEA, area=[(-1500, -230), (-600, -230), (0, -180), (600, -110), (700, 460), (1600, 460), (1600, -1500), (-1500, -1500)], near=[(-560, -290), (600, -130), (660, -520), (-560, -520)], coast=[SHORE], step=84, nstep=26,
    shades=[(60, ("LagoonDeep", "Lagoon", "LagoonDeep")), (170, ("LagoonDeep", "OceanLight", "LagoonDeep")), (380, ("OceanLight", "RiverDeep", "OceanLight")), (9999, ("Ocean", "OceanLight", "Ocean"))])
# --- streets ------------------------------------------------------------------------------------------------------------
asphalt = ("Asphalt", "Asphalt2", "Asphalt"); walk = ("Pavement", "Pavement2", "PavementDeep")
mm = [p for p in main if math.dist(p, T) > RT - 2]; whole = [(-14.2, 303.4)] + mm; trunk = [(-14.2, 303.4)] + main
def street(line, half, lanes, side, wall, dash=(0,), cut=()):
    P.layer("road", y=.06, line=line, width=half * 2, lanes=lanes, color=asphalt)
    for o in dash: P.layer("dashes", y=.14, line=line, off=o, color="White" if o or len(dash) == 1 else "Rail", on=3, gap=4.5, width=.32)
    for o in (-1, 1): P.layer("road", y=.13, line=line, off=o * (half - .7), width=.26, color="Rail")
    for o in (-1, 1):
        qs = [offset(line, o * (half + side / 2))]
        for other, d in cut: qs = [k for q in qs for k in (clip(q, other, d) if not (other is trunk and line is south and o > 0) else [q])]
        for q in qs: P.layer("road", y=.05, rise=.22, line=q, width=side, lanes=max(2, round(side / 4)), color=walk, edge="Curb")
street(whole, 11.5, 6, 14.5, 26, (-5.6, 5.6), ((cross, 16.6), (south, 16.6))); P.layer("road", y=.14, line=[p for p in mm if near(p, cross) > 12], off=0, width=.3, color="Rail")
cc = clip(cross, main, 11.6)
for q in cc: street(q, 8.5, 4, 8, 17, (0,), ((main, 11.6),))
street(south, 8.5, 4, 8, 17, (0,), ((trunk, 11.6),))
for x, z, t, w in ((3.2, 86, 3, 21), (5.4, 42, 4, 21), (-13, 66, 88, 15), (21, 63, 92, 15), (-6, 178, -5, 21), (17.5, -58, 10, 21)): P.layer("zebra", y=.17, x=x, z=z, turn=t, width=w, bars=9)
ring = lambda r, n=32, c=T: [(c[0] + math.cos(a * math.tau / n) * r, c[1] + math.sin(a * math.tau / n) * r) for a in range(n + 1)]
P.layer("tiles", y=.03, rise=.1, area=[(78, edge(78) + 2), (420, edge(420) + 2), (420, edge(420) + 46), (78, edge(78) + 46)], size=7, color=("Pavement2", "PavementDeep", "Pavement"))
P.layer("tiles", y=.03, rise=.08, area=[(-330, edge(-330) + 2), (-24, edge(-24) + 2), (-26, -84), (-330, -112)], size=8, color=("Shelf", "PavementDeep", "Shelf"))
P.layer("road", y=.12, line=passage[7:-2], width=26, lanes=4, color=("AsphaltLight", "Shelf", "AsphaltLight"))
for o in (-9, 9): P.layer("road", y=.16, line=passage[8:-3], off=o, width=.4, color="Rail")
P.layer("area", y=.05, area=ring(RT + 2, 24)[:-1], color="Curb", rise=.12, edge="Curb"); P.layer("tiles", y=.21, area=ring(RT, 24)[:-1], size=5, color=walk)
for r, w, c in ((45, 2.6, ("BrickBrown", "Brick")), (24, 1.6, ("Rail",)), (10, 1.4, ("Brick",))): P.layer("road", y=.25, line=ring(r), width=w, color=c)
for i in range(12): q = i * math.tau / 12; P.layer("road", y=.24, line=[(T[0] + math.cos(q) * u, T[1] + math.sin(q) * u) for u in (26, 34, 43)], width=1.2, color=("Brick", "BrickBrown"))
P.layer("area", y=.26, area=ring(8, 16)[:-1], color="Steel"); P.layer("area", y=.28, area=ring(5, 12)[:-1], color="StoneLight")
# crane rails and yellow safety line along the quay
for o, w, c in ((6, .5, "Hull"), (26, .5, "Hull"), (10, .5, "Rail")): P.layer("road", y=.24, line=[(x, edge(x) + o) for x in range(-330, 431, 20)], width=w, color=c)
P.keep(main, 27); P.keep(cross, 18); P.keep(via, 15); P.keep(quay, 24); P.keep(passage, 19); P.keep(ring(RT + 4, 20)[:-1])

# --- brick fronts ----------------------------------------------------------------------------------------------------------
W = dict(BrickCorner=(20, 9, "brick", 37.12), BrickRow=(17, 8, "brick", 30.12), BrickLow=(16, 7.5, "brick", 22.12), BrickTan=(21, 8.5, "brick", 40.62), BrickDark=(19, 8, "brick", 26.62), KitBrickA=(12.4, 6, "brick", None), KitBrickD=(9.4, 6.6, "brick", None), HighBrick=(18, 7.4, "office", None), HighTan=(19, 8, "office", None), HighSteel=(24.6, 9.6, "office", None), HighBrown=(21, 10.2, "office", None), HighStone=(17, 6.5, "office", None))
roofs = [[("RoofTankBig", -4, -3.4, 0), ("RoofVents", 1.6, 3.4, 0)], [("RoofStair", -.6, -1, 0)], [("RoofDucts", .6, 2.6, 0), ("RoofTank", 3.6, -4, 20)], [("RoofStair", .8, 2, 180)], [("RoofVents", -.4, -2.4, 0), ("RoofTankBig", 3.4, 3, 45)], [("RoofDucts", -.4, -1.6, 180)]]
F = Fronts(P, W, roofs)
F.row(main, -26.2, 34, ["BrickDark", "BrickLow", "BrickTan", "BrickCorner", "BrickRow", "KitBrickA", "BrickDark", "BrickLow", "KitBrickD", "BrickCorner"])
F.row(main, 26.2, 34, ["BrickRow", "BrickDark", "BrickCorner"]); F.i = 0; F.row(main, 26.2, 92, ["BrickLow", "KitBrickD", "BrickDark", "KitBrickA", "BrickLow", "KitBrickD", "BrickRow", "BrickDark"], end=218)
F.row(main, -26.2, 257, ["BrickTan", "BrickRow"]); F.row(main, 26.2, 257, ["BrickLow", "BrickCorner"])
F.row(main, -26.2, 336, ["BrickCorner"]); F.row(main, 26.2, 336, ["BrickDark"])
seq = ["BrickRow", "KitBrickA", "BrickDark", "BrickTan", "KitBrickD", "BrickLow", "BrickCorner"]
clear = lambda pad=0: (lambda x, z: near((x, z), main) > 42 + pad and near((x, z), via) > 24 and near((x, z), passage) > 28 and F.free(x, z, 17))
low = ["HighStone", "BrickLow", "HighBrick", "HighTan", "KitBrickA", "HighStone", "HighBrick", "BrickDark", "HighSteel"]
mid = lambda t: (lambda x, z: t(x, z) and abs(x) < 150)
far_ = lambda t: (lambda x, z: t(x, z) and abs(x) > 120)
for off, names, test, s_ in ((-17.4, seq * 7, mid(clear()), 0), (17.4, seq[3:] + seq * 7, mid(clear()), 0), (-17.4, low * 6, far_(clear()), 1), (17.4, low[2:] + low * 6, far_(clear()), 1)): F.row(cross, off, 6 if s_ == 0 else 0, names, .4, test)
F.row([p for p in passage if 90 < p[0] < 330], 25.8, 4, ["BrickLow", "BrickDark", "KitBrickA", "BrickLow", "KitBrickD", "BrickRow", "BrickDark", "BrickLow", "KitBrickA", "BrickDark"], .6, lambda x, z: near((x, z), via) > 22)
P.put("Terminal", T[0] - 71, T[1] - 6, 90, .1, kind="terminal", solid=True)
for i, (a, m) in enumerate(((137, "BrickTan"),)):
    q = math.radians(a); r = RT + 6 + W[m][1]; x, z = T[0] + math.cos(q) * r, T[1] + math.sin(q) * r; F.put(m, x, z, heading((x, z), T))
high = ["HighSteel", "HighBrick", "HighTan", "HighStone", "HighSteel", "HighBrick", "HighTan"]
def fill(line, off, names, step, pad=0, lo=0, s=1):
    d = 12; i = lo
    while d < length(line) - 8:
        x, z = over(line, d, off); q, h = along(line, d)
        if clear(pad)(x, z) and F.free(x, z, 23) and near((x, z), cross) > 30 and z > edge(x) + 96: F.put(names[i % len(names)], x, z, h + (90 if off > 0 else -90), s + (i % 3) * .06); i += 1
        d += step
fill(main, -64, high, 26, 8); fill(main, -100, high[2:], 27, 8, 1); fill(main, -140, high[4:] + high, 30, 8, 2); fill(main, 74, ["BrickLow", "BrickDark", "KitBrickA", "BrickRow"], 23, 8); fill(main, 112, high[1:], 27, 8, 2); fill(main, 152, high, 28, 8, 1); fill(cross, 52, high[3:] + high, 28); fill(cross, -52, high, 28); fill(cross, 90, high, 30); fill(main, -190, high, 32, 8); fill(main, 200, high, 32, 8); fill(main, 250, high, 34, 8)
# behind the start: a row across the end of the street with high blocks over it
fr = lambda r: (lambda x, z: near((x, z), main) > 40 and F.free(x, z, r))
F.row(south, 17.4, 60, (seq + ["HighBrick", "HighStone"]) * 4, .4); F.row(south, -17.4, 60, (low + seq) * 3, .4, fr(17))
for i in range(17): x, z = over(south, 70 + i * 32, 56); F.put(high[(i * 3) % 7], x, z, along(south, 70 + i * 32)[1] + 90, 1.05 + (i % 3) * .1)
# --- viaduct: spans every 20, piers every 40, none in the street -----------------------------------------------------------------------
L = length(via); n = int(L // 20)
for i in range(n):
    d = 10 + i * 20; q, h = along(via, d); P.put("ViaSpan", q[0], q[1], h, 0, kind="viaduct", solid=False)
    e = i * 20; q, h = along(via, e)
    if i % 2 == 0 and near(q, main) > 40 and near(q, cross) > 19 and near(q, passage) > 34: P.put("ViaPier", q[0], q[1], h, 0, kind="pier")
sp = min(range(0, int(L)), key=lambda d: near(along(via, d)[0], main))
for e in (-35, 35): q, h = along(via, sp + e); P.put("ViaPier", q[0], q[1], h, 0, kind="pier")
# --- harbour ------------------------------------------------------------------------------------------------------------------------------
for x in range(-552, 553, 12): P.put("QuayEdge", x + 6, edge(x + 6), 180 - math.degrees(math.atan(.12)), 0)
qt = 180 - math.degrees(math.atan(.12))
CR = (20, -112, -230, 384)
for x in CR: P.put("Crane", x, edge(x) + 6.2, qt, .1, kind="crane", solid=True)
for k, x in enumerate(CR): P.move("CraneLoad", "trolley", x=x + 1.2 * (k % 3 - 1), y=46.2 + .1, z=edge(x) - 14 + k * 9, t=qt, a=(x, edge(x) + 22), b=(x, edge(x) - 32), low=26, phase=k * .33, speed=6)
rr = random.Random(5); stacks = ["StackB", "StackA", "StackB", "StackC", "StackA"]
for i in range(20):
    for j in range(4):
        x = -56 - i * 13.6; z = edge(x) + 40 + j * 15.5
        if (i % 7 == 3) or (j == 2 and i % 5 == 1) or math.dist((x, z), T) < RT + 14 or z > -96 or (x > -78 and z > -166): continue
        P.put(stacks[(i * 2 + j) % 5], x, z, 90 + math.degrees(math.atan(-.12)), .1, kind="container", solid=True)
for i in range(12):
    x = 384 + (i % 4) * 14; z = edge(x) + 44 + (i // 4) * 15.5; P.put(stacks[i % 5], x, z, 84, .1, kind="container", solid=True)
for i, m in enumerate(("WarehouseRed", "WarehouseTan", "WarehouseRed", "WarehouseTan", "WarehouseRed")): x = 104 + i * 39; P.put(m, x, edge(x) + 63, qt, .1, kind="warehouse", solid=True)
P.put("StorageTank", -150, -84, 0, .1, kind="tank", solid=True); P.put("StorageTank", -176, -80, 40, .1, kind="tank", solid=True); P.put("StorageTank", -202, -88, 80, .1, kind="tank", solid=True)
P.put("CargoShip", 106, edge(106) - 14, 90 - 6.8 + 180, SEA + .1, kind="ship"); P.put("Tug", 214, edge(214) - 12, 70, SEA + .1); P.put("Tug", -20, edge(-20) - 11, 100, SEA + .1)
for x, z, y, s in ((-117, -52, 43, 1.1), (-104, -54, 51, 1.7)): P.move("Smoke", "drift", x=x, y=y, z=z, t=0, s=s, speed=.6)
for x, z, t in ((96, -166, 20), (180, -156, 60), (-34, -150, 40), (150, -100, 90), (232, -88, 80)): P.put("Forklift", x, z, t, .15)
for x, z, t, m in ((88, -150, 10, "CratePile"), (91, -153, 50, "CratePile"), (170, -148, 80, "CratePile"), (212, -146, 0, "ContainerBlue"), (300, -120, 20, "ContainerRed"), (-34, -166, 60, "CratePile"), (124, -106, 0, "CratePile"), (206, -92, 30, "CratePile"), (276, -84, 70, "Barrel"), (278, -83, 0, "Barrel")): P.put(m, x, z, t, .15, 1.2 if m == "CratePile" else 1)
# --- bridge and the other shore ----------------------------------------------------------------------------------------------------------------
P.put("RedBridge", 166, -470, 19.9, SEA, 1.25, far=True)
sky = ["IronA", "IronB", "IronD", "IronC", "IronB", "IronA", "IronD"]
for i in range(54):
    a = i / 53; x = -780 + a * 800 + rr.uniform(-10, 10); z = -545 - (i % 3) * 75 + rr.uniform(-18, 18) - max(0, x + 60) * .7
    if inside((x, z), WEST) and near((x, z), WEST + WEST[:1]) > 26: P.put(sky[(i * 3) % 7], x, z, rr.choice((0, 90, 20, 200)), -1, .8 + rr.random() * .45, far=True)
for i in range(30): x = -480 + i * 17.5; z = -500 + (i % 2) * -22 + max(0, x + 160) * .45; P.put(("HighBrick", "KitBrickA", "BrickRow", "HighStone", "HighBrown", "KitBrickD")[i % 6], x, z, rr.choice((0, 0, 10, -10)), -1, .9, far=True) if inside((x, z), WEST) and near((x, z), WEST + WEST[:1]) > 10 else None
for i in range(15): x = 790 + i * 42; z = -690 - (i % 3) * 60; P.put(sky[i % 7], x, z, i * 30, -1, .7 + (i % 3) * .15, far=True)
for x, z, t, s in ((900, -1150, 20, 8), (-200, -1250, 60, 9), (-1000, -1000, 200, 8), (1300, -700, 90, 7)): P.put("HillFar", x, z, t, -8, s)
# --- street life -------------------------------------------------------------------------------------------------------------------------------------
ok = lambda p, a=20: near(p, cross) > a and near(p, via) > 12
for o in (-14.4, 14.4):
    for i, d in enumerate(range(40, int(length(mm)) - 4, 10)):
        x, z = over(mm, d, o)
        if not ok((x, z), 16): continue
        k = (i + 2 * (o > 0)) % 4; h = along(mm, d)[1]
        if k == 0: P.put("TreeGrate", x, z, 0, .27); P.put(("TreeRound", "TreeOak")[(i // 4) % 2], x, z, d * 7, .27, .96)
        elif k == 1: P.put("Lamp", x, z, 0, .27, 1.05)
        elif k == 2: P.put("Planter", x, z, h + 90, .27, .9)
        else: P.put(("Bench", "Hydrant", "Bin")[(i // 4) % 3], x, z, h + (90 if o > 0 else -90), .27)
for i, (d, o) in enumerate(((112, -18), (113, -19), (137, 18), (160, -18.4), (161, -17.2), (188, 18.6), (189, 17.6), (206, -19), (232, 18), (233, 19), (252, -18), (268, 18.4), (269, 17.4), (318, -18), (319, -19), (330, 18))):
    x, z = over(mm, d, o)
    if ok((x, z), 14): P.put("Person%d" % (1 + i % 7), x, z, i * 77, .27)
for i in range(9): q = i * .74; P.put("Person%d" % (1 + i % 7), T[0] + math.cos(q) * (30 + i % 3 * 6), T[1] + math.sin(q) * (28 + i % 2 * 9), i * 50, .24)
for o in (-20.4, 20.4):
    for i, d in enumerate(range(100, int(length(mm)) - 6, 11)):
        x, z = over(mm, d, o)
        if ok((x, z), 24) and i % 3 != 2: P.put("Table", x, z, d * 9, .27); P.put(("ParasolGold", "ParasolRose")[i % 2], x, z, 0, .27, 1.15) if i % 2 == 0 else None
for d, o in ((156, 14.2), (204, -14.2), (300, 14.2)): x, z = over(mm, d, o); P.put("NewsStand", x, z, along(mm, d)[1] + (90 if o < 0 else -90) + 180, .27, kind="kiosk", solid=True)
for q in cc: P.side("Lamp", q, -11.2, 27, 14, 0, y=.27); P.side("Lamp", q, 11.2, 27, 27, 0, y=.27); P.side(["TreeRound", "Planter", "TreeOak"], q, 11.6, 19, 18, 0, y=.27, s=.8)
P.put("TrafficLight", -9.5, 82, 180, .27); P.put("TrafficLight", 20.5, 46, 0, .27); P.put("BusStop", *over(mm, 214, 19), along(mm, 214)[1] - 90, .27)
for i, d in enumerate((118, 126, 141, 164, 172, 190, 262, 270)): x, z = over(mm, d, -9.8 if i % 2 else 9.8); P.put(("Taxi", "CarWhite", "CarBlue", "Van", "CarRed", "Taxi", "CarGreen", "CarWhite")[i], x, z, along(mm, d)[1] + (0 if i % 2 == 0 else 180), .08)
for i in range(24):
    a = i * 15 + 4; q = math.radians(a); x, z = T[0] + math.cos(q) * 49, T[1] + math.sin(q) * 49
    if near((x, z), main) < 27 or near((x, z), quay) < 21 or near((x, z), passage) < 16: continue
    P.put(("Lamp", "Planter", "Bench")[i % 3], x, z, heading((x, z), T), .22)
P.fence("QuayRail", [(x, edge(x) + 3.4) for x in range(-22, 71, 6)], 4, y=.2)
P.put("Truck", 116, -172, 96, .15); P.put("Truck", -48, -102, 60, .12); P.put("Van", 330, -112, 30, .15)
P.scatter(["TreeRound", "TreeOak", "TreeWide", "BushRound"], [(-300, 330), (-300, -30), (330, -40), (330, 330)], 90, 1, 9, (.8, 1.1), seed=6, test=lambda x, z: F.free(x, z, 14.5))
P.put("TreeRound", 13.5, 193, 40, .27, .9)
# --- moving things ------------------------------------------------------------------------------------------------------------------------------------------------
P.move("TrainHead", "path", pts=offset(via, 3), speed=26, loop=False, back=False, start=.577, y=57.2, cars=["TrainHead", "TrainCar", "TrainCar", "TrainCar", "TrainCar"], gap=18.7, train=True)
lane = lambda ln, o: offset(ln, o)
for m, o, s0, rev in (("Taxi", 4, .14, 0), ("CarWhite", 4, .42, 0), ("Taxi", 4, .3, 0), ("CarBlue", -4, .74, 1), ("Bus", -4, .5, 1), ("CarRed", -4, .32, 1)): q = lane(mm, o); P.move(m, "path", pts=q[::-1] if rev else q, speed=10, loop=False, back=False, start=s0, y=.09)
for i, m in enumerate(("CarGreen", "Van", "Taxi")): P.move(m, "path", pts=lane(cc[i % 2], 3.6 if i < 2 else -3.6)[::1 if i < 2 else -1], speed=9, loop=False, back=False, start=.2 + i * .25, y=.09)
P.move("Truck", "path", pts=quay[8:] , speed=7, loop=True, start=.4, y=.15)
wl, wr = lane(mm, -17.6), lane(mm, 17.6)
for i, (m, ln, a, b, s0) in enumerate((("Person1", wl, 14, 26, .2), ("Person2", wl, 12, 28, .5), ("Person3", wl, 16, 29, .8), ("Person5", wr, 14, 28, .3), ("Person6", wr, 12, 26, .6), ("Person7", wr, 10, 28, .9), ("Person4", wl, 36, 44, .4), ("Person1", wr, 36, 44, .5), ("Person5", wl, 10, 26, .15))): P.move(m, "path", pts=ln[a:b], speed=1.5, start=s0, y=.27)
for i, pts in enumerate(([(0, -150), (30, -168), (54, -150)], [(40, -90), (20, -84), (4, -96)], [(100, -178), (150, -172), (190, -168)], [(110, -92), (160, -84), (210, -76)])): P.move("Person%d" % (3 + i), "path", pts=pts, speed=1.3, start=.2 * i, y=.24)
P.move("Tug", "path", pts=smooth([(420, -230), (300, -300), (120, -310), (-60, -290), (100, -260), (320, -240), (420, -230)], 12), speed=9, start=.2, y=SEA + .1)
for i in range(5): P.move("Gull", "orbit", x=60 + i * 26, y=34 + i * 4, z=-250 - i * 14, r=22 + i * 6, speed=8, phase=i * 1.2)
for x, z, y, t, s in ((-300, -900, 300, 10, 4), (300, -980, 270, 190, 4.6), (720, -820, 300, 30, 4), (-800, -600, 290, 80, 4), (1000, -300, 260, 60, 4)): P.move("Cloud", "drift", x=x, y=y, z=z, t=t, s=s, speed=1.2)
import check_items
P.routes = [dict(name="Open quay", line=quay)]; check_items.aside(P, "Open quay", ("CratePile", "Forklift", "Container", "Van", "Truck"), 18.5)
for x, z in ((-20, -122), (74, -125), (290, -106)): P.put("ShieldCore", x, z, 0, kind="grid", solid=True)      # shields the landmark beside it
check_items.tidy(P)                             # nothing loose on roads, bridges or inside buildings
P.light = dict(toward=(-.72, .46, .4), sun=3.6, suncolor=(255, 226, 184), ambient=(178, 200, 236), fill=.72, horizon=(246, 222, 206), zenith=(84, 142, 214), haze=(196, 208, 230), fog=(320, 1700, .72), clock=16.2)
P.views = [("key", dict(pos=(8, 45, 214), look=(24, 31, 80), fov=56)), ("game", dict(pos=(-2, 52, 128), look=(8, 4, 60), fov=62)), ("under", dict(pos=(4, 12, 66), look=(20, 18, -30), fov=66)), ("quay", dict(pos=(70, 22, -128), look=(190, 12, -178), fov=62)), ("square", dict(pos=(26, 34, -44), look=(14, 8, -140), fov=64)), ("back", dict(pos=(-8, 16, 184), look=(-14, 18, 300), fov=62)), ("map", dict(x=30, z=20, size=560))]
P.spawn = (-7, 196); P.square = (T[0], T[1], RT); P.routes = [dict(name="Main street", line=main, width=52), dict(name="Open quay", line=quay, width=44), dict(name="Warehouse passage", line=passage, width=36, small=True)]
