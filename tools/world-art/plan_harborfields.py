# Harborfields Village (zone Village). Start on a low hill in the south, the red barn left of the road, the mill
# free against the sky, three yards with their own work, and the fishing harbour at the end of the road.
import math
from plankit import *
P = PLAN = Plan("Village", "Harborfields Village", ["harborfields"])
SEA = -2.4
FALL = (-60, -236)
road = smooth([(16, 215), (14, 150), (9, 112), (-4, 74), (-7, 34), (3, -8), (28, -50), (62, -92), (92, -124), (112, -142)], 7)
lane = smooth([(16, 215), (20, 262), (2, 312), (-46, 346), (-112, 366)], 7); whole = lane[::-1][:-1] + road; south = [p for p in whole if p[1] > 128]
coast = smooth([(-60, -620), (-10, -480), (16, -380), (8, -292), (44, -232), (84, -196), (124, -176), (152, -146), (172, -104), (190, -52), (214, 8), (236, 78), (272, 160), (330, 270), (380, 420)], 14)
land = coast + [(-480, 420), (-480, -620)]
play = [(-136, 150), (-140, -120), (-90, -172), (60, -190), (165, -110), (190, -20), (205, 60), (190, 150)]
def bump(x, z): return .5 + .5 * math.sin(x * .021 + 1.2) * math.cos(z * .017 - .5) + .22 * math.sin((x - z) * .043)
def height(x, z):
    if inside((x, z), play): return 0
    d = near((x, z), play + play[:1]); c = near((x, z), coast)
    k = min(1, d / 210); k = k * k * (3 - 2 * k)
    low = 22 if z > 140 else 78
    h = max(0, k * low * (.45 + .75 * bump(x, z)) * min(1, max(0, c - 6) / 75))
    h *= dale((x, z), [south])
    b = math.hypot(x - FALL[0], z - FALL[1] - 26)
    return h * min(1, max(0, (b - 30) / 12)) if b < 42 else h
def grass(n, c, r):
    v = math.sin(c.x * .05 + 2) * math.cos(c.z * .043) + r.uniform(-.5, .5)
    if n.y < .8: return r.choice(("GrassDeep", "Leaf", "LeafDeep"))
    return "GrassLight" if v > .5 else "Grass" if v > -.5 else "GrassMid"
P.layer("land", mesh="Land", area=land, height=height, step=26, fine=[(-150, 165), (-150, -190), (210, -190), (225, 165)], fstep=8, tone=grass, skirt=(-6, ("RockBody", "RockLight", "RockBody", "RockDeep")), lean=2)
far = [(-900, -1300), (1300, -1300), (1300, 700), (300, 700), (200, 100), (0, -300), (-200, -700), (-900, -900)]
P.layer("sea", mesh="Sea", y=SEA, area=[(-900, -1300), (1400, -1300), (1400, 800), (200, 800), (100, 100), (-60, -240), (-200, -640), (-900, -700)], near=[(-60, -500), (420, -420), (460, 300), (200, 200), (60, -200)], coast=[coast], step=62, nstep=20,
    shades=[(16, ("Lagoon", "Lagoon", "LagoonLight")), (40, ("Lagoon", "LagoonDeep", "LagoonDeep")), (120, ("OceanLight", "Ocean", "OceanLight")), (999, ("Ocean", "Ocean", "OceanLight"))])
P.layer("foam", mesh="Sea", y=SEA + .12, lines=[coast[8:62]], off=-1.6, width=-1.6)
# yards, road and quay
yard = [(-56, -14), (-44, -30), (-30, -44), (-6, -40), (12, -52), (30, -40), (38, -18), (52, -8), (34, 6), (18, 22), (-6, 26), (-24, 14), (-44, 6)]
P.layer("area", y=.05, area=smooth(yard + yard[:1], 6)[:-1], step=6, color=("Dirt", "Dirt", "DirtLight", "Dirt", "DirtDeep"))
P.layer("road", y=.11, line=whole[:-1], width=12, rough=1.1, lanes=5, color=("Dirt", "DirtLight", "Dirt", "DirtDeep"))
for o in (-2.1, 2.1): P.layer("road", y=.17, line=whole[:-2], width=.8, off=o, rough=.12, color=("Clay", "DirtDeep", "Clay"))
quay = [(84, -190), (82, -146), (96, -112), (128, -96), (166, -112), (152, -146), (124, -176)]
P.layer("tiles", y=0, rise=.16, area=quay, size=5, color=("StoneLight", "StonePale", "StoneLight", "StoneWarm"))
P.layer("road", y=.1, line=smooth([(-7, 34), (-36, 44), (-70, 40), (-104, 24)], 7), width=7, rough=.7, lanes=2, color=("Dirt", "DirtLight", "DirtDeep"))
P.layer("road", y=.1, line=smooth([(40, -16), (72, -14), (100, -8)], 7), width=6, rough=.7, lanes=2, color=("Dirt", "DirtLight", "DirtDeep"))
P.layer("road", y=.1, line=smooth([(-20, -60), (-34, -80), (-36, -86)], 6), width=5, rough=.5, color=("Dirt", "DirtLight"))
P.layer("area", y=.06, area=box(98, -44, 46, 42, 4), step=12, color=("Dirt", "ClayDeep", "Clay"))
P.keep(road, 25); P.keep([(math.cos(a * .5236) * 50, -18 + math.sin(a * .5236) * 50) for a in range(12)]); P.keep(quay); P.keep([(11, 136), (-60, -10)], 13); P.keep([(11, 136), (-64, 34)], 5); P.keep(yard)

# --- yard 1: grain, silos and the combine -----------------------------------------------------------------
P.put("RedBarn", -66, -20.6, 52, kind="barn", solid=True)
P.put("Silo", -88, -40, 40, kind="silo", solid=True); P.put("Silo", -79, -50, 20, s=.88, kind="silo", solid=True)
P.put("WindmillTower", -66, 34, 24, kind="mill", solid=True); P.move("WindmillRotor", "spin", x=-66 + math.sin(math.radians(24)) * 1.7, y=19.6, z=34 + math.cos(math.radians(24)) * 1.7, t=24, axis="z", speed=24)
for i in range(4):
    for j in range(5): P.put("WheatPatch", -130 + i * 10.0, -128 + j * 10.0, 0)
P.keep(rect(-136, -134, -94, -82))
P.move("Combine", "path", pts=[(-90, -126), (-90, -88)], speed=2.4, turn=True, loop=False)
P.put("Trailer", -80, -72, 60); P.put("HayPile", -46, -40, 10); P.put("HayPile", -42, -46, 80, s=.8)
for x, z, t, y in ((-50, 2, 20, 0), (-52, 4.4, 35, 0), (-51, 3, 28, 1.75), (-104, -26, 80, 0), (-107, -23, 60, 0), (-20, -64, 10, 0), (30, 26, 70, 0), (32, 28.4, 80, 0)): P.put("HayBale", x, z, t, y, 1.25)
P.put("Coop", -50, 14, 60, s=1.2); P.put("Barrel", -53, -9, 0, s=1.3); P.put("Barrel", -53.6, -7.6, 0, s=1.3); P.put("CratePile", -44, -30, 30, s=1.2)
P.fence("FenceRail", [(-104, 12), (-104, -14), (-100, -58), (-70, -70), (-46, -64)], 4.7)
# corn along the road
P.keep(rect(-108, 58, -26, 126))
for i in range(9):
    for j in range(8):
        x, z = -96 + i * 8.4, 63 + j * 8.2
        if near((x, z), road) > 22: P.put("CornPatch", x, z, 90 * ((i + j) % 4))
cornline = [p for p in offset(road, 0) if 52 < p[1] < 132]
edge = [(p[0] - 15.5, p[1]) for p in cornline]
P.fence("FenceRail", edge, 4.7); P.fence("FenceRail", [edge[-1], (-106, 53)], 4.7); P.fence("FenceRail", [edge[0], (-60, 132), (-106, 131)], 4.7)
# --- yard 2: orchard with a picking ladder ----------------------------------------------------------------------
P.keep(rect(58, 6, 128, 62))
for i in range(6):
    for j in range(4): P.put("AppleTree", 66 + i * 11.5 + (j % 2) * 3, 14 + j * 13.5, i * 70 + j * 40, s=1 + .12 * ((i * 3 + j) % 3))
P.put("Ladder", 78.5, 31.5, 180); P.put("CrateApples", 75, 34, 10); P.put("CrateApples", 76.8, 34.4, 60); P.put("CrateApples", 75.6, 34.2, 30, .64); P.put("Person7", 79.2, 34, 200)
P.fence("FenceRail", [(56, 4), (56, 66), (132, 66)], 4.7)
# sunflowers right of the road
P.keep(rect(38, 78, 118, 132))
for i in range(10):
    for j in range(9):
        x, z = 32 + i * 6.8, 82 + j * 5.2
        if near((x, z), road) > 19: P.put("Sunflowers", x, z, -14 + 9 * ((i + j) % 4))
right = [(p[0] + 15, p[1]) for p in road if 74 < p[1] < 136]
P.fence("FenceRail", right, 4.7); P.fence("FenceRail", [right[-1], (114, 76)], 4.7)
# --- yard 3: greenhouse with crates and sprinklers -------------------------------------------------------------------
P.put("Greenhouse", 86, -48, 4, kind="greenhouse", solid=True); P.put("Greenhouse", 98, -48, 4, kind="greenhouse", solid=True)
for i in range(2): P.put("VegRows", 114, -56 + i * 14, 90); 
P.put("VegRows", 88, -26, 0); P.put("VegRows", 101, -26, 0); P.put("VegRows", 114, -26, 0)
for i in range(6): P.move("Sprinkler", "spin", x=82 + i * 7.4, z=-32.6 if i % 2 else -19.4, t=i * 30, y=0, axis="y", speed=80, group="sprinkler", order=i)
P.put("CratePile", 78, -34, 20, s=1.3); P.put("CrateApples", 80, -36.5, 70); P.put("Van", 70, -36, 200); P.put("Person4", 76.4, -31, 90)
P.fence("FenceRail", [(122, -66), (124, -18)], 4.7)
# --- houses, market stalls -------------------------------------------------------------------------------------------
P.put("FarmHouse", -40, -96, 16, kind="house", solid=True); P.put("CottageCream", 6, -108, -8, kind="house", solid=True); P.put("CottageBlue", -78, -100, 30, kind="house", solid=True); P.put("CottageCream", 34, -128, -30, kind="house", solid=True, s=1.02)
P.put("FarmStand", 60, -6, -70, kind="house", solid=True); P.put("Shelter", 56, -34, -60, solid=True); P.put("Shelter", 46, 34, -130)
P.put("ParasolGold", 52, 24, 0); P.put("Table", 52, 24, 0); P.put("ParasolRose", 57.5, 18, 0); P.put("Table", 57.5, 18, 40)
P.put("Washing", -24, -98, 70); P.put("Washing", 20, -114, 20)
for m, x, z, t in (("HarborHouse", -16, -128, 10), ("NetShed", -56, -128, 40), ("HarborHouse", 30, -152, -20), ("CottageGreen", 58, -118, -60), ("CottageGreen", -100, -118, 60), ("HarborHouse", 4, -156, 0), ("CottageGreen", -30, -154, 20), ("NetShed", 84, -88, -100)): P.put(m, x, z, t, kind="house", solid=True)
P.fence("PicketFence", [(-52, -84), (-28, -78), (-22, -92)], 4.85); P.fence("PicketFence", [(-4, -96), (14, -94), (18, -104)], 4.85)
for x, z, m in ((-46, -87, "FlowersLilac"), (-33, -84, "FlowersWarm"), (0, -99, "FlowersGold"), (11, -98, "FlowersLilac"), (58, 5, "FlowersWarm"), (-29, -88, "BushRound"), (-52, -92, "BushTall")): P.put(m, x, z, x * 7)
# --- harbour --------------------------------------------------------------------------------------------------------------
P.put("FishHall", 141, -112, 240, kind="warehouse", solid=True); P.put("HarborHouse", 76, -138, 60, kind="house", solid=True); P.put("NetShed", 74, -160, 80, kind="house", solid=True); P.put("HarborHouse", 58, -168, 40, kind="house", solid=True, s=.95)
def pier(a, b):
    n = round(math.dist(a, b) / 5.6); h = heading(a, b)
    for i in range(n): q = (i + .5) / n; P.put("Dock", lerp(a[0], b[0], q), lerp(a[1], b[1], q), h, -9.3)
pier((128, -170), (152, -226)); pier((150, -222), (176, -211)); pier((160, -128), (206, -146)); pier((204, -148), (212, -124))
P.put("DockCrane", 118, -162, 200, .16); P.put("CratePile", 112, -160, 10, .16, 1.3); P.put("CratePile", 146, -132, 40, .16, 1.3); P.put("Barrel", 124, -160, 0, .16, 1.3); P.put("Barrel", 125.2, -159.4, 0, .16, 1.3); P.put("Truck", 112, -124, 60, .16)
for x, z, t in ((140, -192, 156), (165, -205, 60), (184, -128, 105), (196, -158, 285)): P.move("FishingBoat", "bob", x=x, z=z, y=SEA - .3, t=t, s=1.15)
for x, z, t in ((122, -186, 30), (170, -142, 110), (206, -122, 20)): P.move("RowBoat", "bob", x=x, z=z, y=SEA - .2, t=t)
P.move("SailBoat", "path", pts=smooth([(300, -90), (250, -190), (190, -280), (110, -330), (200, -390), (330, -300), (360, -170), (300, -90)], 12), speed=6, y=SEA - .3, loop=True, s=1.25)
P.move("FishingBoat", "path", pts=smooth([(420, -260), (300, -250), (230, -230), (290, -330), (430, -380), (420, -260)], 12), speed=5, y=SEA - .3, loop=True, s=1.3)
for x, z in ((226, -192), (262, -140), (170, -262)): P.move("Buoy", "bob", x=x, z=z, y=SEA, t=0, s=1.1)
# lighthouse on its own rock
cape = [(236, -372), (268, -386), (304, -372), (316, -336), (298, -306), (262, -300), (236, -318), (226, -346)]
P.layer("land", mesh="Cape", area=cape, height=lambda x, z: 10 + 3 * bump(x * 2, z * 2) - .1 * max(0, math.hypot(x - 270, z + 342) - 20), step=11, tone=grass, skirt=(-6, ("RockBody", "RockLight", "RockDeep")), lean=9)
P.put("Lighthouse", 270, -342, 220, 11, 1.15); P.put("TreeOak", 292, -330, 0, 11); [P.put("Cliff", 270 + math.cos(k * .57) * 51, -343 + math.sin(k * .57) * 44, k * 77, -8 + (k % 3), 1 + .12 * (k % 3)) for k in range(11)]; P.put("Cliff", 236, -330, 60, -7, .8); P.put("Cliff", 246, -372, 200, -7, .85); P.put("Crag", 298, -304, 0, -8, .9); P.put("Boulder", 262, -296, 40, -4, 2.4); P.put("Boulder", 226, -352, 90, -4, 2.8)
# --- hills with the waterfall --------------------------------------------------------------------------------------------------
fx, fz = FALL
P.put("Waterfall", fx, fz, 6, -.6, 1.3)
for x, z, t, y, q in ((-16, -2, 20, -2, 1.55), (15, -4, 200, -2, 1.6), (0, -9, 0, 2, 1.75), (-30, 8, 70, -2, 1.3), (29, 7, 150, -3, 1.25), (-40, 24, 100, -4, 1), (40, 22, 30, -4, .95)): P.put("Cliff", fx + x, fz + z, t, y, q)
P.put("Crag", fx - 22, fz + 16, 30, -2, .62); P.put("Crag", fx + 21, fz + 15, 100, -2, .55); P.put("RockPile", fx - 8, fz + 24, 10, -.3); P.put("RockPile", fx + 10, fz + 25, 80, -.3); P.put("TreeWide", fx - 14, fz + 2, 0, 26, 1.1); P.put("TreeOak", fx + 14, fz - 2, 0, 26, 1.2)
P.layer("area", y=.1, area=[(fx + math.cos(a * .6283) * 17, fz + 22 + math.sin(a * .6283) * 11) for a in range(10)], step=7, color=("Lagoon", "LagoonLight", "Lagoon"))
P.keep([(fx, fz + 20), (fx, fz + 90)], 16)
hills = [(-470, 400), (-470, -600), (-80, -600), (-10, -400), (0, -280), (50, -215), (0, -185), (-95, -180), (-146, -120), (-142, 150), (-60, 230), (-60, 400)]
P.scatter(["Grove"], hills, 150, 4, 14, (.9, 1.7), seed=3, y=lambda x, z: height(x, z) - .6)
P.scatter(["TreeOak", "TreeRound", "TreeWide", "TreeTall"], hills, 90, 4, 9, (1.1, 1.7), seed=5, y=lambda x, z: height(x, z) - .3)
P.scatter(["TreeOak", "TreeRound", "TreeWide", "TreeTall", "AppleTree"], [(-134, 146), (-138, -178), (120, -186), (186, -80), (200, 60), (188, 150)], 64, 3, 10, (1.05, 1.5), seed=8, test=lambda x, z: near((x, z), coast) > 9)
P.scatter(["BushRound", "BushTall", "FlowersGold", "Boulder", "Tuft", "Tuft"], [(-134, 146), (-138, -178), (120, -186), (186, -80), (200, 60), (188, 150)], 150, -9, 4, (.8, 1.3), seed=9, test=lambda x, z: near((x, z), coast) > 7 and near((x, z), road) > 11)
for x, z, r in ((44, -238, 2.2), (90, -200, 1.6), (178, -92, 2), (196, -40, 2.6), (222, 20, 2), (240, 80, 2.8), (10, -300, 3)): P.put("Boulder", x, z, x, -3.4, r); P.put("RockPile", x + 6, z - 4, z, -3.4, r * .7)
for i in range(70):
    d = 60 + i * 4.3; q, h = along(road, d)
    if inside(q, yard): continue
    sg = 1 if i % 2 else -1; o = sg * P.rng.uniform(7, 10.5); a = math.radians(h)
    P.put(("Tuft", "Tuft", "FlowersGold", "Tuft", "Pebbles", "Tuft", "FlowersWarm")[i % 7], q[0] - math.cos(a) * o, q[1] + math.sin(a) * o, i * 50, s=P.rng.uniform(.7, 1.15))
# the hill at the start frames the view
P.put("TreeBig", -29, 104, 20, 0, 1.25); P.put("TreeOak", -38, 150, 90, .4); P.put("Boulder", 21.5, 121, 0, -.3, .8); P.put("Boulder", 23.6, 122.4, 60, -.3, .6); P.put("BushRound", 20.5, 123, 0, 0, .8); P.put("TreeWide", 62, 146, 0, 0, 1.05); P.put("PowerPole", -26, 48, 0); P.put("PowerPole", -34, 88, 0)
for x, z, t, s in ((-560, -900, 20, 9), (-160, -1150, 200, 10), (420, -1220, 90, 9), (820, -980, 40, 8), (-900, -400, 80, 9), (-820, 200, 10, 8)): P.put("HillFar", x, z, t, -6, s)
for x, z, y, t, s in ((-240, -760, 210, 10, 2.6), (120, -900, 240, 190, 3), (460, -820, 200, 30, 2.4), (760, -520, 230, 60, 2.6), (-560, -420, 220, 80, 2.4), (860, 60, 220, 90, 2.6), (-640, 260, 230, 130, 2.6)): P.move("Cloud", "drift", x=x, y=y, z=z, t=t, s=s * 1.35, speed=1.2)
# life
P.move("Tractor", "path", pts=[(p[0] + 3.2, p[1]) for p in road if -20 < p[1] < 122][::-1], speed=5, loop=False, turn=True, trail="Trailer", start=.62)
for m, pts, v in (("Person1", [(38, -14), (50, -6), (54, 14)], 1.5), ("Person2", [(-30, -74), (-12, -58), (6, -88)], 1.4), ("Person6", [(98, -132), (122, -118), (136, -138)], 1.4), ("Person3", [(-40, -10), (-30, 16), (-44, 24)], 1.5), ("Person8", [(-20, -70), (6, -58), (20, -72)], 1.9)): P.move(m, "path", pts=pts, speed=v, loop=False, turn=True)
for i, (x, z, r, y) in enumerate(((60, -60, 60, 34), (150, -170, 46, 26), (150, -170, 60, 32), (-60, -90, 70, 44))): P.move("Gull", "path", pts=[(x + math.cos(a * tau / 16) * r, z + math.sin(a * tau / 16) * r) for a in range(17)] if False else [(x + math.cos(a * .3927) * r, z + math.sin(a * .3927) * r) for a in range(17)], speed=11, y=y, loop=True, start=i * .23, s=1.4)

P.light = dict(toward=(-.62, .46, .5), sun=3.6, suncolor=(255, 232, 196), ambient=(176, 206, 236), fill=.72, horizon=(214, 232, 236), zenith=(86, 164, 222), haze=(186, 218, 232), fog=(260, 1500, .72), clock=8.6)
P.views = [("key", dict(pos=(11, 15.5, 136), look=(-7, 5, 20), fov=44)), ("game", dict(pos=(2, 44, 62), look=(2, 5, 12), fov=62)), ("harbor", dict(pos=(48, 30, -84), look=(136, 2, -170), fov=55)), ("back", dict(pos=(10, 15, 116), look=(8, 8, 230), fov=62)), ("map", dict(x=20, z=-30, size=440)), ("yard", dict(pos=(36, 16, 40), look=(-60, 6, -22), fov=55))]
P.items = [i for i in P.items if near((i["x"], i["z"]), lane) > 15]
push(P, road, 22.4, 9)
import check_items
check_items.tidy(P)                             # nothing loose on roads, bridges or inside buildings
P.spawn = (12, 128); P.square = (0, -18, 50); P.routes = [dict(name="Main road", line=road, width=50)]
