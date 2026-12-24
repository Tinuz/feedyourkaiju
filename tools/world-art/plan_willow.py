# Willow Creek Town (zone Town). The main street follows the river from the verandas to the shopping square with the
# clock tower. The second route runs behind the houses, over two bridges and through the park.
import math
from plankit import *
P = PLAN = Plan("Town", "Willow Creek Town", ["willow", "harborfields"])
road = smooth([(36, 215), (36, 150), (33, 110), (24, 70), (13, 30), (13, -10), (26, -50), (44, -92)], 7)
east = smooth([(44, -92), (96, -98), (150, -90), (215, -66), (300, -50)], 8); north = smooth([(44, -92), (54, -150), (60, -210), (84, -300), (110, -380)], 8)
side = smooth([(30, 96), (70, 92), (120, 96), (175, 92), (240, 96)], 8)
sout = smooth([(36, 215), (34, 262), (62, 316), (124, 346), (196, 356)], 8); eout = smooth([(300, -50), (372, -20), (430, 34), (470, 110)], 8); nout = smooth([(110, -380), (150, -440), (224, -470), (310, -476)], 8); hout = smooth([(240, 96), (300, 112), (352, 150), (384, 206)], 8)
whole = sout[::-1][:-1] + road; EXITS = [[p for p in whole if p[1] > 148], [p for p in east if p[0] > 160] + eout[1:], [p for p in north if p[1] < -150] + nout[1:], [p for p in side if p[0] > 165] + hout[1:]]
river = smooth([(-46, -420), (-30, -310), (-34, -220), (-26, -150), (-26, -90), (-46, -40), (-70, 6), (-116, 44), (-190, 66), (-300, 70), (-460, 90)], 8)
park = smooth([(34, 158), (-8, 156), (-50, 128), (-84, 92), (-98, 56), (-104, 10), (-100, -50), (-76, -92), (-26, -112), (20, -104)], 8)
SQ = (46, -94)
play = [(-150, 170), (-150, -150), (-60, -172), (120, -175), (190, -140), (190, 170)]
def bump(x, z): return .5 + .5 * math.sin(x * .019 + .4) * math.cos(z * .021 + .9) + .2 * math.sin((x + z) * .04)
LAND = [(-560, 420), (-560, -540), (520, -540), (520, 420)]
def height(x, z):
    r = near((x, z), river)
    if inside((x, z), play): h = 0
    else:
        d = near((x, z), play + play[:1]); k = min(1, d / 230); k = k * k * (3 - 2 * k)
        e = min(1, near((x, z), LAND + LAND[:1]) / 130); e = e * e * (3 - 2 * e)
        h = k * (26 if z > 120 else 54) * (.42 + .85 * bump(x, z)) * min(1, max(0, r - 14) / 60) * e - 4 * (1 - e); h *= dale((x, z), EXITS)
    if r < 14: h = -4 if r < 8.5 else -4 + 4 * (r - 8.5) / 5.5
    return h
def grass(n, c, r):
    if c.y < -2.2: return r.choice(("Sand", "RockLight", "StoneDeep"))
    v = math.sin(c.x * .05 + 1) * math.cos(c.z * .043 + .7) + r.uniform(-.5, .5)
    if c.y < -.3: return r.choice(("GrassDeep", "RockLight", "Leaf"))
    if n.y < .8: return r.choice(("GrassDeep", "Leaf", "LeafDeep"))
    return "GrassLight" if v > .5 else "Grass" if v > -.5 else "GrassMid"
land = LAND
banks = [p for o in (-14.5, -11, -8, 0, 8, 11, 14.5) for p in offset(river, o)]
P.layer("land", mesh="Land", area=land, height=height, step=22, fine=[(-160, 180), (-160, -190), (200, -190), (200, 180)], fstep=9, extra=banks, dense=lambda x, z: near((x, z), river) > 17, tone=grass, skirt=(-6, ("RockBody",)))
P.layer("road", mesh="Water", line=river, width=26, y=-1.7, lanes=5, color=("River", "RiverLight", "River", "RiverDeep", "River"))
for o in (-9.6, 9.6): P.layer("road", mesh="Water", line=river, off=o, width=.7, y=-1.6, rough=.4, color=("Foam", "RiverLight", "RiverLight", "Foam"))
# streets
W = 18
sq = [(SQ[0] + math.cos(a * .3927) * 46, SQ[1] + math.sin(a * .3927) * 46) for a in range(16)]
P.layer("area", y=.05, area=[(SQ[0] + math.cos(a * .3927) * 49, SQ[1] + math.sin(a * .3927) * 49) for a in range(16)], color="Curb", rise=.1, edge="Curb")
P.layer("tiles", y=.19, area=sq, size=4.5, color=("Pavement", "Pavement2", "Pavement", "Pavement3"))
ringof = lambda r, n=32: [(SQ[0] + math.cos(a * math.tau / n) * r, SQ[1] + math.sin(a * math.tau / n) * r) for a in range(n + 1)]
P.layer("road", y=.24, line=ringof(41), width=3.4, lanes=2, color=("ClayLight", "Dirt")); P.layer("road", y=.24, line=ringof(17), width=2.2, lanes=1, color=("ClayLight", "Dirt"))
for a in range(8):
    q = math.radians(a * 45 + 22.5); P.layer("road", y=.23, line=[(SQ[0] + math.cos(q) * u, SQ[1] + math.sin(q) * u) for u in (18, 29, 39.4)], width=1.5, color=("StoneWarm", "ClayLight"))
P.layer("area", y=.25, area=[(SQ[0] + math.cos(a * .3927) * 9, SQ[1] + math.sin(a * .3927) * 9) for a in range(16)], color="ClayLight"); P.layer("area", y=.27, area=[(SQ[0] + math.cos(a * .3927) * 6, SQ[1] + math.sin(a * .3927) * 6) for a in range(16)], color="StoneWarm")
# broad pavement in front of the shops
P.layer("area", y=.05, rise=.2, area=[(p[0] + 13.5, p[1]) for p in road if -44 < p[1] < 24] + [(44.5, 22), (44.5, -4), (46.5, -18), (55, -36)][::1][::-1], color=("Pavement2", "Pavement"), edge="Curb") if False else None
for z1, z2, x1, x2 in ((8, 21, 26, 42.5), (-6, 8, 26, 42.8), (-19, -6, 29, 43.6), (-31, -19, 33, 47.4)): P.layer("tiles", y=.25, area=rect(x1, z1, x2, z2), size=3.2, color=("Pavement2", "Pavement3", "StonePale"))
main = [p for p in road if math.dist(p, SQ) > 44]; ea = [p for p in east if math.dist(p, SQ) > 44]; no = [p for p in north if math.dist(p, SQ) > 44]; si = clip(side, road, 9)[0]
for ln, w in ((sout[::-1][:-1] + main, W), (ea + eout[1:], W), (no + nout[1:], 14), (si + hout[1:], 12)):
    P.layer("road", y=.06, line=ln, width=w, lanes=4, color=("Asphalt", "Asphalt2", "Asphalt"))
    P.layer("dashes", y=.14, line=ln, color="White", on=3, gap=4, width=.36)
    for o in (-1, 1):
        for q in (clip(ln, side, 6) if w == W and o > 0 and ln[0] == sout[-1] else [ln]): P.layer("road", y=.13, line=q, off=o * (w / 2 - .7), width=.24, color="Rail")
for ln, w, sd in ((main, W, (-1, 1)), (ea, W, (-1, 1)), (no, 14, (-1, 1)), (si, 12, (-1, 1))):
    for o in sd:
        for q in clip(ln, side, 11.1) if ln is main and o > 0 else [ln]:
            if len(q) > 1: P.layer("road", y=.05, rise=.22, line=q, off=o * (w / 2 + 2.6), width=5, lanes=2, color=("Pavement", "Pavement2", "Pavement3"), edge="Curb")
P.layer("road", y=.07, line=clip(park, road, 14.2)[0], width=9, rough=.5, lanes=3, color=("Dirt", "DirtLight", "Dirt"))
P.layer("zebra", y=.16, x=33.6, z=122, turn=6, width=15); P.layer("zebra", y=.16, x=13.2, z=6, turn=0, width=15)
P.layer("area", y=.08, area=box(63, 122, 12, 9, 0), color=("Pavement2",)); P.layer("area", y=.08, area=box(-5, 98, 13, 7, 15), color=("Pavement2",))
P.layer("area", y=.09, area=box(-118, -24, 24, 16, 0), color=("PeachDeep", "PeachDeep"))
P.keep(road, 25); P.keep(sq); P.keep(east, 24); P.keep(park, 17); P.keep(river, 15); P.keep(side, 11); P.keep(north, 13)

# --- the first street ------------------------------------------------------------------------------------------------
P.put("HouseBlue", -1, 118, 72, kind="house", solid=True); P.put("GarageBlue", -10, 100, 90, kind="shed", solid=True); P.put("Pickup", 1.5, 98.6, 76)
P.put("Bicycle", 13.4, 110, 120, .1); P.put("VegGarden", -20, 122, 70); P.put("VegGarden", -20, 114.6, 70)
P.put("HouseSage", 68, 122, -88, kind="house", solid=True); P.put("GarageOpen", 74, 108.5, -90, kind="shed", solid=True); P.put("CarRed", 64, 108.4, -88); P.put("Hoop", 70.5, 113.5, -100)
P.put("HouseCream", -10, 74, 82, kind="house", solid=True); P.put("HouseStone", 62, 66, -78, kind="house", solid=True); P.put("HouseRose", -20, 48, 60, kind="house", solid=True); P.put("HouseBlue", 58, 44, -78, kind="house", solid=True)
P.put("HouseCream", 74, 152, -90, kind="house", solid=True); P.put("HouseRose", -4, 148, 100, kind="house", solid=True); P.put("HouseStone", -30, 92, 80, kind="house", solid=True)
for x, z, t, m in ((98, 116, 180, "HouseBlue"), (122, 116, 180, "HouseCream"), (146, 116, 176, "HouseStone"), (170, 114, 184, "HouseSage"), (94, 70, 0, "HouseRose"), (116, 71, 0, "HouseSage"), (140, 74, 4, "HouseBlue"), (166, 71, 0, "HouseCream"), (100, 144, 180, "HouseSage"), (128, 146, 180, "HouseRose"), (156, 144, 180, "HouseBlue"), (-60, 158, 160, "HouseSage"), (-92, 140, 130, "HouseBlue"), (-116, 116, 110, "HouseCream"), (-58, 96, -60, "HouseCream")): P.put(m, x, z, t, kind="house", solid=True)
# fences and gardens
lf = [(p[0] - 14.6, p[1]) for p in road if 62 < p[1] < 160]; rf = [(p[0] + 14.6, p[1]) for p in road if 36 < p[1] < 82]; rg = [(p[0] + 14.6, p[1]) for p in road if 116 < p[1] < 160]
gap = lambda ln, zs: [[p for p in ln if a < p[1] < b] for a, b in zs]
for q in gap(lf, ((121, 160), (103, 115), (78, 94), (62, 71))): P.fence("PicketFence", q, 4.85) if len(q) > 1 else None
for q in gap(rg, ((126, 160),)): P.fence("PicketFence", q, 4.85)
P.fence("Hedge", rf, 5.6)
P.side("Planter", [p for p in road if p[1] > 20], -11.2, 21, 6, 90, y=.27); P.side("Lamp", road, -11.4, 21, 16, 0, y=.27, end=50); P.side("Lamp", road, 11.4, 25, 8, 0, y=.27, end=50)
P.side("Planter", [p for p in road if p[1] < 70], 11.2, 25, 12, 90, y=.27, end=48); P.side("Lamp", east, -11.4, 24, 54, 0, y=.27); P.side("Lamp", east, 11.4, 24, 66, 0, y=.27); P.side("Lamp", side, 8.6, 30, 24, 0); P.side("Lamp", north, 9.6, 26, 56, 0)
for x, z, t in ((16.4, 128, 0), (15.6, 118, 90), (14, 86, 30), (9.2, 126, 0), (8, 108, 0), (52, 128, 0), (51, 138, 40), (55, 114, 0), (43.5, 62, 0), (4, 76, 0), (0, 66, 0)): P.put("FlowersLilac" if (x + z) % 3 else "FlowersWarm", x, z, t, s=1.15)
for x, z, m, q in ((9, 122.6, "BushRound", 1), (7.8, 112, "BushTall", 1), (10, 135, "BushRound", 1.2), (57, 130, "BushTall", 1), (57.5, 116, "BushRound", 1), (50, 72, "BushRound", 1.2), (-2.5, 82, "BushTall", 1.1), (17.6, 144, "BushRound", 1)): P.put(m, x, z, x * 13, s=q)
P.put("Mailbox", 18.3, 116.5, 90, .27); P.put("Mailbox", 50.8, 122.4, -90, .27); P.put("Mailbox", 11, 77.5, 90, .27); P.put("Washing", -26, 132, 30)
# --- shopping street and square ------------------------------------------------------------------------------------------
shops = [("ShopRed", 45.5, 14, -90), ("ShopGold", 45.5, 5.8, -90), ("ShopBlue", 46, -2, -90), ("ShopGreen", 47.4, -12.4, -98), ("ShopRed", 51.4, -23.4, -108)]
for i, a in enumerate((-28, -14.4, 0.5, 14.6)): pass
for m, x, z, t in shops: P.put(m, x, z, t, kind="shop", solid=True)
ring = [("ShopGreen", -62), ("ShopBlue", -51), ("ShopGold", -42.6), ("ShopRed", -34), ("ShopGreen", 28), ("ShopRed", 38.4), ("ShopBlue", 47.6)]
for m, a in ring: r = 58.5; q = math.radians(a); P.put(m, SQ[0] + math.cos(q) * r, SQ[1] + math.sin(q) * r, heading((SQ[0] + math.cos(q) * r, SQ[1] + math.sin(q) * r), SQ), kind="shop", solid=True)
P.put("ClockTower", 26, -152, 10, kind="tower", solid=True, s=1.0); P.put("TownHall", 2, -156, 12, kind="hall", solid=True)
for i, (x, z, t, m) in enumerate(((72, -168, 176, "ShopRed"), (81, -171, 170, "ShopBlue"), (90, -170, 164, "ShopGreen"), (38, -178, 96, "ShopGold"), (37, -187, 96, "ShopRed"), (36, -198, 96, "ShopGreen"), (84, -186, -84, "ShopBlue"), (86, -196, -84, "ShopRed"), (128, -118, 176, "ShopGreen"), (139, -116, 172, "ShopBlue"), (149, -113, 168, "ShopRed"), (160, -108, 160, "ShopGold"), (126, -68, -8, "ShopRed"), (138, -67, -12, "ShopGreen"), (150, -63, -18, "ShopBlue"))):
    if near((x, z), north) > 13 and near((x, z), east) > 15: P.put(m, x, z, t, kind="shop", solid=True)
P.put("WaterTower", 108, 22, 20, kind="tower", solid=True); P.put("Fountain", 4, -124, 0, .05)
for x, z in ((36, -2), (36, 12), (37.6, -14), (88, -128), (94, -120), (74, -140)): P.put("ParasolRose" if x < 60 else "ParasolGold", x, z, 0, .2); P.put("Table", x, z, x * 9, .2)
# the edge of the square: trees, lamps, benches and flowers between the streets, the middle stays open
for i in range(40):
    a = i * 9; q = math.radians(a); u = 46.5; x, z = SQ[0] + math.cos(q) * u, SQ[1] + math.sin(q) * u
    if near((x, z), road) < 17 or near((x, z), east) < 16 or near((x, z), north) < 14 or near((x, z), park) < 13: continue
    h = heading((x, z), SQ)
    P.put(("Lamp", "Planter", "Bench", "Planter", "TreeRound")[i % 5], x + (math.cos(q) * 4 if i % 5 == 4 else 0), z + (math.sin(q) * 4 if i % 5 == 4 else 0), h, .2, .95 if i % 5 == 4 else 1)
for x, z, t in ((-6, -70, 100), (-2, -48, 110), (-1.6, 14, 90), (-2, 32, 80), (20, -136, 190), (52, -140, 180)): P.put("Bench", x, z, t, .1)
P.put("BusStop", 26.5, 40, -76, .27); P.put("TrafficLight", 2.2, 0, 180, .2); P.put("TrafficLight", 23.6, 12, 0, .2)
for x, z in ((1, -20), (34, -30), (60, -46), (92, -76), (4, -60), (34, 34)): P.put("Bin", x, z, 0, .2)
# --- river and park ------------------------------------------------------------------------------------------------------------
P.put("StoneBridge", -103, 38, heading((-98, 56), (-104, 10)), .1); P.put("StoneBridge", -28, -112, heading((-76, -92), (20, -104)) , .1)
P.put("Swing", -124, -26, 20, .1); P.put("Slide", -114, -20, 200, .1); P.put("Bench", -106, -34, -60); P.put("Bench", -84, -40, 80); P.put("Bench", -112, 0, 90); P.put("Fountain", -128, -66, 0); P.put("RowBoat", -52, -26, 40, -1.9) if False else None
P.fence("Boardwalk", offset([p for p in river if -76 < p[1] < -34], -15.5), 4.8, face=90) if False else None
for i in range(5): P.put("Boardwalk", *[(q[0] - math.cos(math.radians(h)) * -15.8, q[1] + math.sin(math.radians(h)) * -15.8) for q, h in [along([p for p in river if -96 < p[1] < 10], 26 + i * 4.8)]][0], along([p for p in river if -96 < p[1] < 10], 26 + i * 4.8)[1], -.1)
parkarea = [(-148, 30), (-148, -148), (-56, -148), (-50, -100), (-66, -30), (-90, 8)]
P.scatter(["TreeOak", "TreeWide", "TreeRound", "TreeBig"], parkarea, 30, 3, 11, (1.1, 1.5), seed=4)
P.scatter(["BushRound", "FlowersGold", "FlowersLilac", "Tuft", "Tuft"], parkarea, 40, -8, 5, (.9, 1.3), seed=6)
hills = [(-450, 370), (-450, -430), (410, -430), (410, 370), (200, 370), (200, -190), (-160, -190), (-160, 370)]
out = lambda x, z: not inside((x, z), play)
P.scatter(["Grove"], land, 150, 5, 15, (.9, 1.6), seed=3, test=out, y=lambda x, z: height(x, z) - .6)
P.scatter(["TreeOak", "TreeRound", "TreeWide", "Cypress", "Cypress"], land, 110, 5, 9, (1, 1.6), seed=5, test=out, y=lambda x, z: height(x, z) - .3)
P.scatter(["FarHouse"], [(-60, -200), (-60, -420), (330, -420), (330, -160), (120, -190)], 26, 8, 22, (1, 1.35), seed=15, test=lambda x, z: out(x, z) and near((x, z), river) > 30, y=lambda x, z: height(x, z) - .8)
P.scatter(["TreeOak", "TreeRound", "TreeWide", "TreeBig"], play, 60, 2.5, 11, (1, 1.4), seed=8, test=lambda x, z: not any(i.get("solid") and math.hypot(i["x"] - x, i["z"] - z) < 11 for i in P.items) and math.dist((x, z), (10, 150)) > 24)
P.scatter(["BushRound", "BushTall", "FlowersWarm", "FlowersLilac", "Tuft", "Tuft"], play, 90, -7, 5, (.8, 1.2), seed=9, test=lambda x, z: near((x, z), road) > 16 and near((x, z), east) > 15 and not any(i.get("solid") and math.hypot(i["x"] - x, i["z"] - z) < 7.5 for i in P.items))
for i in range(26):
    q, h = along(river, 150 + i * 13); s = 1 if i % 2 else -1; a = math.radians(h); o = s * 12.6; P.put(("Boulder", "RockPile", "BushRound")[i % 3], q[0] - math.cos(a) * o, q[1] + math.sin(a) * o, i * 40, -2, .7 + (i % 4) * .15)
# frame of the first view
P.put("TreeBig", 5.5, 141, 200, 0, 1.15); P.put("TreeRound", -16, 109, 60, 0, 1.5); P.put("TreeWide", 58, 136, 0, 0, 1.2); P.put("BushRound", 12.4, 147, 0, 0, 1.4); P.put("BushTall", 16, 149.4, 0, 0, 1.1)
for x, z, t, s in ((-300, -760, 20, 8), (120, -860, 200, 10), (560, -720, 90, 9), (820, -300, 40, 8), (-760, -300, 80, 9)): P.put("HillFar", x, z, t, -6, s)
for x, z, y, t, s in ((-240, -700, 210, 10, 3.4), (120, -820, 240, 190, 4), (460, -760, 200, 30, 3.2), (760, -420, 230, 60, 3.4), (-560, -420, 220, 80, 3.2)): P.move("Cloud", "drift", x=x, y=y, z=z, t=t, s=s, speed=1.2)
# life: bus with a stop, cars, walkers
lane = lambda ln, o: offset(ln, o)
old = lane(road + east[1:], 4.6); long = lane(whole + east[1:] + eout[1:], 4.6); stop = (length(lane(sout[::-1], 4.6)) + .41 * length(old)) / length(long)
P.move("Bus", "path", pts=long, speed=9, loop=False, back=False, start=stop - .1, stops=[dict(at=round(stop, 4), wait=4)], y=.08); P.move("CarRed", "path", pts=long, speed=10, loop=False, back=False, start=stop + .32, y=.08)
west_ = lane(whole + east[1:] + eout[1:], -4.4)[::-1]; south_ = lane(whole + north[1:] + nout[1:], -4.4)[::-1]
P.move("CarBlue", "path", pts=west_, speed=11, loop=False, back=False, start=.62, y=.08); P.move("Taxi", "path", pts=west_, speed=11, loop=False, back=False, start=.2, y=.08); P.move("CarWhite", "path", pts=south_, speed=11, loop=False, back=False, start=.7, y=.08); P.move("Van", "path", pts=south_, speed=10, loop=False, back=False, start=.25, y=.08)
P.move("CarGreen", "path", pts=lane(si + hout[1:], 3), speed=9, loop=False, back=False, start=.2, y=.08); P.move("CarRed", "path", pts=lane(ea + eout[1:], -4.4)[::-1], speed=8, loop=False, back=False, start=.3, y=.08)
walk = lane(road, -12.4)
P.move("Person3", "path", pts=walk[8:24], speed=1.5, start=.05, y=.27); P.move("Person7", "path", pts=walk[8:26], speed=1.35, start=.3, y=.27); P.move("Person8", "path", pts=lane(road, -11.6)[8:26], speed=1.35, start=.3, y=.27); P.move("Person1", "path", pts=lane(road, 12.4)[10:36], speed=1.5, start=.4, y=.27); P.move("Person6", "path", pts=walk[14:36], speed=1.4, start=.6, y=.27)
for m, pts in (("Person2", [(30, 10), (32, -16), (38, -34)]), ("Person5", [(20, -128), (48, -132), (80, -122)]), ("Person4", [(84, -66), (92, -88), (88, -120)]), ("Person1", [(-104, -30), (-96, -70), (-60, -96)]), ("Person3", [(-70, -84), (-96, -40), (-108, 0)])): P.move(m, "path", pts=pts, speed=1.4, y=.12)
P.light = dict(toward=(-.66, .38, .52), sun=3.7, suncolor=(255, 222, 176), ambient=(178, 200, 232), fill=.72, horizon=(248, 226, 204), zenith=(98, 158, 214), haze=(206, 214, 226), fog=(260, 1300, .72), clock=8.0)
P.views = [("key", dict(pos=(21, 8.6, 156), look=(17, 6.6, 90), fov=52)), ("game", dict(pos=(26, 46, 8), look=(34, 4, -46), fov=62)), ("square", dict(pos=(24, 18, -46), look=(44, 8, -120), fov=58)), ("river", dict(pos=(-2, 12, 24), look=(-34, 0, -60), fov=58)), ("back", dict(pos=(35, 16, 112), look=(42, 8, 240), fov=62)), ("map", dict(x=20, z=-5, size=400))]
P.items = [i for i in P.items if min(near((i["x"], i["z"]), q) for q in (sout[1:], eout[1:], nout[1:], hout[1:])) > (24 if i["m"] == "FarHouse" else 15)]
push(P, park, 22.4); push(P, road, 22.7)
import check_items
P.routes = [dict(name="Park route", line=park)]; check_items.clear(P, "Park route", ("Lamp",), 15); check_items.aside(P, "Park route", ("Slide", "Washing", "TreeBig", "TreeRound"), 18)
for x, z in ((5, -138), (78, 31)): P.put("ShieldCore", x, z, 0, kind="grid", solid=True)      # shields the landmark beside it
check_items.tidy(P)                             # nothing loose on roads, bridges or inside buildings
P.spawn = (36, 150); P.square = (SQ[0], SQ[1], 50); P.routes = [dict(name="Main street", line=road, width=50), dict(name="Park route", line=park, width=30, small=True)]
