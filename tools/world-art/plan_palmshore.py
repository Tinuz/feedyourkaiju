# Palmshore City (zone Palmshore). A boulevard runs diagonally from the south-west to the pier plaza. Hotels stand on
# the land side, promenade and beach on the other side; the shopping street opens straight onto the sea.
import math
from plankit import *
P = PLAN = Plan("Palmshore", "Palmshore City", ["palmshore", "willow"])
SEA = -1.3
main = smooth([(-92, 300), (-70, 250), (-48, 190), (-22, 130), (10, 70), (44, 12), (80, -42), (112, -92)], 7)
C = (112, -92); RC = 52
inland = smooth([(-92, 300), (-116, 342), (-168, 370), (-256, 380), (-360, 378), (-470, 372)], 7)          # the boulevard turns inland behind the start
north = smooth([(112, -92), (138, -160), (148, -240), (136, -340), (116, -470), (100, -620)], 8)
shopst = smooth([(-250, -8), (-190, 4), (-140, 16), (-86, 32), (-40, 47), (8, 73)], 7)
back = smooth([(-210, 240), (-140, 130), (-92, 30), (-40, -60), (20, -140), (60, -200), (100, -262), (146, -282)], 8)
west = smooth([(-300, -60), (-200, -70), (-110, -60), (-46, -50), (36, -30), (66, -20)], 8)
coast = smooth([(-40, 420), (-24, 330), (-9, 284), (13, 223), (39, 163), (71, 103), (105, 46), (140, -6), (168, -44), (180, -92), (184, -140), (198, -210), (198, -300), (184, -400), (172, -540), (150, -760)], 10)
LAND = coast + [(-760, -760), (-760, 420)]
def over(line, d, off):
    q, h = along(line, d); a = math.radians(h); return q[0] - math.cos(a) * off, q[1] + math.sin(a) * off
def height(x, z):
    c = near((x, z), coast)
    if not inside((x, z), LAND): return -7
    if c < 42 and math.dist((x, z), C) > RC: return -.3 if c > 13 else -.3 - (13 - c) / 13 * 1.6
    return -.05
def tone(n, c, r):
    d = near((c.x, c.z), coast)
    if d < 5.5: return r.choice(("SandWet", "Sand"))
    if d < 42.5: return r.choice(("Sand", "Sand", "Sand", "WallCream"))
    v = math.sin(c.x * .045) * math.cos(c.z * .05 + 1)
    if near((c.x, c.z), main) < 60 or near((c.x, c.z), inland) < 45 or near((c.x, c.z), shopst) < 37: return r.choice(("Pavement2", "Pavement", "Pavement3"))
    return r.choice(("GrassMid", "Grass", "Leaf")) if v > .1 else r.choice(("Pavement2", "PavementDeep", "Pavement"))
fine = [(-190, 320), (-190, -330), (215, -330), (215, 320)]
P.layer("land", mesh="Land", area=LAND, height=height, step=34, fine=fine, fstep=11, extra=[p for o in (-5, -13.2, -42) for p in offset(coast, o)], tone=tone, skirt=(-4, ("SandWet",)), dense=lambda x, z: not inside((x, z), fine))
P.layer("sea", mesh="Sea", y=SEA, area=[(-1500, 405), (-60, 405), (-30, 300), (30, 130), (120, -30), (150, -100), (160, -300), (120, -800), (100, -1300), (1500, -1300), (1500, 900), (-1500, 900)], near=[(-40, 400), (20, 130), (120, -40), (160, -120), (170, -420), (420, -420), (420, 300), (140, 400)], coast=[coast, [(-1500, 405), (-60, 415)]], step=66, nstep=17,
    shades=[(15, ("LagoonLight", "LagoonLight", "Lagoon")), (46, ("Lagoon", "Lagoon", "LagoonLight")), (110, ("Lagoon", "LagoonDeep", "Lagoon")), (240, ("LagoonDeep", "OceanLight", "LagoonDeep")), (9999, ("Ocean", "OceanLight", "Ocean"))])
P.layer("foam", mesh="Sea", y=SEA + .16, lines=[coast[6:-14]], off=.4, width=1.3, skip=.1); P.layer("foam", mesh="Sea", y=SEA + .1, lines=[coast[6:-14]], off=5.5, width=.8, skip=.45)

# --- boulevard: pavement, parking, two lanes, median, two lanes, bike lane, promenade -----------------------------------
bl = [p for p in main if math.dist(p, C) > RC - 3]; whole = inland[::-1][:-1] + bl
asphalt = ("Asphalt", "Asphalt2", "Asphalt")
P.layer("road", y=.06, line=whole, off=-8.2, width=16.4, lanes=4, color=asphalt); P.layer("road", y=.06, line=whole, off=7.4, width=11, lanes=3, color=asphalt)
P.layer("road", y=.08, rise=.3, line=whole, off=-.1, width=4.6, lanes=1, color=("GrassMid", "Grass"), edge="Curb")
P.layer("road", y=.05, rise=.22, line=whole, off=-21.8, width=11, lanes=3, color=("Pavement", "PeachPale", "Pavement2"), edge="Curb")
P.layer("road", y=.05, rise=.16, line=whole, off=14.7, width=3.4, lanes=1, color=("PeachDeep", "BrickLight", "PeachDeep"), edge="Curb"); P.layer("dashes", y=.24, line=whole, off=14.7, color="White", on=1.6, gap=2.6, width=.2)
P.layer("road", y=.05, rise=.22, line=whole, off=22.6, width=12.2, lanes=4, color=("Pavement", "PavementLight", "PeachPale", "Pavement2"), edge="Curb"); P.layer("road", y=.3, line=whole, off=19.4, width=.7, color="Lagoon"); P.layer("road", y=.3, line=whole, off=25.8, width=.7, color="Lagoon")
for o in (-7.2, 7.2): P.layer("dashes", y=.14, line=whole, off=o, color="White", on=3, gap=4.5, width=.32)
for o in (-2.9, 2.6): P.layer("road", y=.13, line=whole, off=o, width=.26, color="Rail")
P.layer("road", y=.13, line=whole, off=-12.4, width=.22, color="White")
d = 20
while d < length(bl) - 6:
    q, h = along(bl, d); P.layer("road", y=.13, line=[over(bl, d, -12.5), over(bl, d, -16)], width=.22, color="White"); d += 6
# shopping street, ring road and the way north
ss = [p for p in shopst if near(p, main) > 28]
P.layer("road", y=.05, rise=.18, line=ss, width=36.6, lanes=11, color=("PeachPale", "Pavement", "PavementLight", "Pavement2"), edge="Curb"); P.layer("road", y=.26, line=ss, off=0, width=1.6, color=("Lilac", "Mint", "Peach")); 
for o in (-11.6, 11.6): P.layer("road", y=.26, line=ss, off=o, width=.5, color="Lagoon")
nn = [p for p in north if math.dist(p, C) > RC - 3]
P.layer("road", y=.06, line=nn, width=18, lanes=4, color=asphalt); P.layer("dashes", y=.14, line=nn, color="White", on=3, gap=4.5, width=.32)
for o, w in ((-12.6, 7), (13.6, 9)): P.layer("road", y=.05, rise=.22, line=nn, off=o, width=w, lanes=2, color=("Pavement", "PeachPale", "Pavement2"), edge="Curb")
for ln in ([p for p in back if near(p, shopst) > 15 and near(p, north) > 9], [p for p in west if near(p, main) > 27 and near(p, back) > 1]):
    parts, cur = [], []
    for p, q in zip(ln, ln[1:] + [None]):
        cur.append(p)
        if q is None or math.dist(p, q) > 14: parts.append(cur); cur = []
    for q in parts:
        if len(q) > 1:
            P.layer("road", y=.04, line=q, width=13, lanes=3, color=asphalt); P.layer("dashes", y=.12, line=q, color="White", on=3, gap=4.5, width=.3)
            for o in (-8.6, 8.6): P.layer("road", y=.03, rise=.2, line=q, off=o, width=4.2, lanes=1, color=("Pavement", "Pavement2"), edge="Curb")
# plaza at the pier
ring = lambda r, n=32, c=C: [(c[0] + math.cos(a * math.tau / n) * r, c[1] + math.sin(a * math.tau / n) * r) for a in range(n + 1)]
P.layer("area", y=.04, area=ring(RC + 2, 24)[:-1], color="Curb", rise=.12, edge="Curb"); P.layer("tiles", y=.2, area=ring(RC, 24)[:-1], size=5, color=("Pavement", "PavementLight", "PeachPale", "Pavement2"))
for r, w, c in ((44, 3, ("Lagoon", "MintDeep")), (39.5, 1.2, ("White",)), (20, 2, ("Peach", "PeachDeep")), (9, 1.2, ("Lagoon",))): P.layer("road", y=.25, line=ring(r), width=w, color=c)
for i in range(12):
    q = i * math.tau / 12 + .13; P.layer("road", y=.24, line=[(C[0] + math.cos(q + k * .1) * u, C[1] + math.sin(q + k * .1) * u) for k, u in enumerate((21, 27, 33, 39))], width=1.3, color=("Peach", "PeachLight") if i % 2 else ("Mint", "MintLight"))
P.layer("area", y=.26, area=ring(7.5, 16)[:-1], color="Mint"); P.layer("area", y=.28, area=ring(4, 12)[:-1], color="White")
P.layer("tiles", y=.12, area=[(158, -112), (158, -72), (184, -76), (184, -108)], size=4, color=("ClayLight", "TimberGrey", "ClayLight"))
for d_, w in ((118, 11), (190, 11), (252, 11)):
    q, h = along(main, d_)
    for o, ww in ((-7.6, 9), (7.4, 10)): x, z = over(main, d_, o); P.layer("zebra", y=.17, x=x, z=z, turn=h, width=ww, bars=6)

for ln, w in ((main, 30), (shopst, 20), (north, 19), (back, 12), (west, 12)): P.keep(ln, w)
P.keep(ring(RC + 6, 20)[:-1])

# --- fronts --------------------------------------------------------------------------------------------------------------
W = dict(HotelLilac=(22.8, 7.5), HotelPeach=(21, 7.6), HotelAqua=(18.6, 8), HotelCream=(18, 7), DecoMint=(20, 7.5), DecoPeach=(16.8, 7), ShopMint=(11.4, 5.5), ShopPeach=(12.4, 5.5), ShopLilac=(10.4, 5.5), ShopCream=(13.4, 6), CubaMint=(9.5, 5), CubaPeach=(9.8, 4.8), CubaLilac=(9.9, 5), CubaCream=(9.8, 5), BlockPeach=(13, 4.4), BlockLilac=(17.6, 6), BlockMint=(14.6, 6.5), BlockCream=(13, 5.8), CubaHall=(17.6, 3.5), CubaTower=(6, 2.5))
def front(line, off, start, names, gap=.5):
    """Buildings shoulder to shoulder. off < 0 is the left side; the front stands on the line off."""
    d = start; s = 1 if off > 0 else -1
    for m in names:
        if isinstance(m, (int, float)): d += m; continue
        w, f = W[m]; d += w / 2; q, h = along(line, d); x, z = over(line, d, off + s * f); P.put(m, x, z, h + (90 if s > 0 else -90), .05, kind="tower" if m == "CubaTower" else "hotel" if m[:3] in ("Hot", "Dec", "Blo") else "shop", solid=True); d += w / 2 + gap
    return d
front(main, -27.4, 38, ["CubaCream", "ShopMint", "BlockPeach", "HotelCream", "ShopLilac", "HotelAqua", "ShopCream", "CubaMint", "HotelPeach", "ShopPeach", "DecoPeach"])
front(main, -27.4, 269, ["DecoMint", "ShopPeach", "HotelLilac"])
front(shopst, -18.6, 20, ["ShopMint", "CubaCream", "ShopLilac", "CubaPeach", 14, "BlockPeach", "CubaMint", "CubaLilac", "ShopCream", "CubaPeach", "CubaCream", "ShopMint", "CubaMint", "CubaLilac", "CubaCream", "ShopPeach", "CubaPeach", "ShopCream"])
front(shopst, 18.6, 26, ["CubaPeach", "ShopCream", "CubaMint", "ShopPeach", 13, "CubaLilac", "CubaCream", "ShopMint", "CubaPeach", "ShopLilac", "CubaTower", "CubaMint", "ShopPeach", "CubaCream", "ShopLilac", "CubaLilac", "ShopMint", "CubaMint", "CubaPeach"])
front(north, -16.6, 60, ["HotelPeach", "ShopCream", "CubaPeach", "HotelLilac", "ShopMint", "HotelCream", "BlockLilac", "ShopPeach", "HotelAqua", "BlockMint", "DecoMint", "HotelPeach", "BlockCream", "HotelLilac"])
for a, m in ((168, "CubaHall"), (194, "HotelAqua"), (217, "ShopCream"), (234, "HotelPeach"), (256, "DecoPeach")):
    q = math.radians(a); r = RC + 7 + W[m][1]; x, z = C[0] + math.cos(q) * r, C[1] + math.sin(q) * r; P.put(m, x, z, heading((x, z), C), .05, kind="hotel" if m != "CubaHall" else "hall", solid=True)
blocks = ["BlockLilac", "BlockMint", "BlockPeach", "BlockCream", "HotelAqua", "BlockMint", "HotelCream", "BlockLilac"]
used = lambda x, z, r: any(i.get("solid") and math.hypot(i["x"] - x, i["z"] - z) < r for i in P.items)
def fill(line, off, names, step):
    d = 10; i = 0
    while d < length(line) - 10:
        x, z = over(line, d, off); q, h = along(line, d)
        if not used(x, z, 19) and all(near((x, z), l) > w for l, w in ((main, 42), (shopst, 30), (north, 28), (back, 16), (west, 17))) and near((x, z), coast) > 60: m = names[i % len(names)]; P.put(m, x, z, h + (90 if off > 0 else -90), .02, 1.0 + (i % 3) * .08, kind="hotel", solid=True); i += 1
        d += step
fill(back, 19, blocks, 20); fill(back, -19, blocks[3:] + blocks[:3], 20); fill(west, -19, blocks, 21); fill(west, 19, blocks[2:], 21); fill(back, -48, blocks[1:], 25); fill(north, -52, blocks, 24)

# behind the start: hotels along the inland bend, so the street does not end in nothing
inn = inland[::-1]; front(inn, -27.4, 96, ["BlockCream", "HotelAqua", "ShopPeach", "CubaMint", "HotelCream", "ShopLilac", "DecoPeach", "BlockMint", "CubaPeach", "HotelPeach", "ShopCream", "BlockPeach", "CubaLilac"])
fill(inn, -62, blocks[2:], 24)

# --- palms, beds, lamps, parking, terraces ------------------------------------------------------------------------------------
palms = ["PalmA", "PalmB", "PalmA", "PalmC", "PalmB"]
def palmrow(line, off, step, start, end=0, y=.26, s=1.1, skip=(0, 0)):
    d = start; i = 0
    while d < length(line) - end:
        if skip[0] < d < skip[1]: d += step; i += 1; continue
        x, z = over(line, d, off); P.put(palms[(i * 2 + int(abs(off))) % 5], x, z, i * 83 + off * 7, y, s * (.92 + (i % 4) * .06)); d += step; i += 1
P.side("MedianBed", bl, 0, 14, 24, 0, y=.3, end=8);   # the median stays low where a Kaiju walks: palms there hide it from the camera
palmrow(bl, 17.6, 26, 21, 4, skip=(182, 214)); palmrow(bl, -17.6, 30, 46, 4); palmrow(nn, 10.8, 26, 10); palmrow(nn, -10.6, 26, 20)
palmrow(inn, 0, 24, 110, 10, .3, 1.15); palmrow(inn, 17.6, 26, 120, 10); palmrow(inn, -17.6, 30, 104, 14); P.side("MedianBed", inn, 0, 24, 98, 0, y=.3, end=16)
P.side("LampTall", bl, 17.4, 26, 34, 90, y=.27); P.side("LampTall", bl, -17.4, 30, 61, -90, y=.27); P.side("LampTall", nn, 10.6, 26, 23, 90, y=.27); P.side("LampTall", ss, -15, 34, 22, 0, y=.24); P.side("LampTall", ss, 15, 34, 34, 0, y=.24)
cars = ["CarWhite", "CarBlue", "CarGreen", "CarWhite", "CarRed", "Van", "CarBlue"]
for i in range(44):
    d = 23 + i * 6
    if d > length(bl) - 10: break
    if 142 < d < 166: P.put("Taxi", *over(bl, d, -14.2), along(bl, d)[1], .07) if i % 1 == 0 else None
    elif i % 5 not in (1, 4) and not (184 < d < 198): P.put(cars[i % 7], *over(bl, d, -14.2), along(bl, d)[1], .07)
x, z = over(bl, 142, -17.2); P.put("TaxiSign", x, z, along(bl, 142)[1] - 90, .27)
for i, d in enumerate((70, 78, 100, 108, 122, 164, 172, 248, 256, 268, 276, 300, 308, 318)):
    x, z = over(main, d, -23.6); P.put("Table", x, z, d * 7, .27); (P.move("ParasolRose", "sway", x=x, y=.27, z=z, t=0, s=1.25, angle=2.2, speed=.5) if i == 5 else P.put(("ParasolRose", "ParasolMint", "ParasolGold")[i % 3], x, z, d * 5, .27, 1.25))
for i, d in enumerate(range(30, 220, 17)):
    for s in (-1, 1):
        x, z = over(shopst, d, s * 14)
        if near((x, z), back) < 12 or near((x, z), main) < 30: continue
        if (i + (s > 0)) % 3: P.put("Table", x, z, d, .24); P.put(("ParasolGold", "ParasolRose", "ParasolMint")[i % 3], x, z, 0, .24, 1.2)
        else: P.put("Planter", x, z, along(shopst, d)[1], .24)
for d, o in ((39, 15), (73, -15), (107, 15), (141, -15)): x, z = over(shopst, d, o); P.put("PalmB", x, z, d * 5, .24, .95)
P.side("Bench", bl, 26.8, 26, 40, 90, y=.27); P.side("Bin", bl, 26.8, 52, 47, 0, y=.27)
rail = offset(bl, 28.9); gaps = [(188, 208), (110, 122), (270, 282)]
seg = []; run = 0; cur = []
for a, b in zip(rail, rail[1:] + [None]):
    if any(g1 < run < g2 for g1, g2 in gaps):
        if len(cur) > 1: seg.append(cur)
        cur = []
    else: cur.append(a)
    if b: run += math.dist(a, b)
if len(cur) > 1: seg.append(cur)
for q in seg: P.fence("Railing", q, 4, y=.2)
nr = [p for p in offset(nn, 18.6)]; P.fence("Railing", nr[1:34], 4, y=.2)
for d, m in ((96, "Kiosk"), (228, "Kiosk"), (296, "Kiosk")): x, z = over(bl, d, 26.3); P.put(m, x, z, along(bl, d)[1] - 90, .27, kind="kiosk", solid=True)
for d in (84, 176, 250): x, z = over(bl, d, 18.6); P.put("BikeRack", x, z, along(bl, d)[1] + 90, .27); P.put("Bicycle", x + .3, z + .2, along(bl, d)[1] + 90, .27)
# --- beach and pier -----------------------------------------------------------------------------------------------------------------
def beach(m, d, o, t=0, y=-.32, **k): x, z = over(main, d, o); return P.put(m, x, z, along(main, d)[1] + t, y, **k)
for i in range(30):
    d = 64 + i * 9.4; o = 31.4 + (i * 7) % 4 * .8   # along the fence: the sand by the water stays open for a Kaiju
    if d > 330 or 190 < d < 208: continue
    beach("BigParasol", d, o, i * 20, s=1 + (i % 3) * .06); beach("Lounger", d - 1.6, o + .5, -90 + (i % 5) * 6); beach("Lounger" if i % 3 else "BeachSpot", d + 1.7, o + .4, -90)
for d, o, m, t in ((150, 33, "LifeTower", 90), (262, 33, "LifeTower", 90), (134, 34, "SurfRack", 90), (244, 34, "SurfRack", 90)): beach(m, d, o, t, kind="kiosk" if m == "LifeTower" else None) if m == "LifeTower" else beach(m, d, o, t)
for d, o in ((60, 32), (92, 31), (140, 32), (172, 31), (226, 32), (251, 31), (304, 32), (320, 31), (118, 32), (210, 32)): beach(palms[int(d) % 5], d, o, d * 3, s=1.05)
P.put("PierGate", 181, -92, 90, .1, kind="gate"); PX = 186
for i in range(7): P.put("PierDeck", PX + 6 + i * 12, -92, 90, .1)
for i in range(4):
    for j in (-1, 0, 1): P.put("PierDeck", PX + 90 + i * 12, -92 + j * 15, 90, .1)
WX, WZ, WT, WS = PX + 108, -92, -28, 1.75
P.put("FerrisBase", WX, WZ, WT, .1, WS, kind="wheel", solid=True); hub = .1 + 23 * WS; P.move("FerrisRotor", "spin", x=WX, y=hub, z=WZ, t=WT, s=WS, axis="z", speed=4)
for i in range(12):
    a = i * math.tau / 12; r = 18.5 * WS; ca, sa = math.cos(a) * r, math.sin(a) * r; t = math.radians(WT)
    P.move(("CabinPeach", "CabinMint", "CabinGold", "CabinPeach")[i % 4], "wheel", x=round(WX + ca * math.cos(t), 2), y=round(hub + sa, 2), z=round(WZ - ca * math.sin(t), 2), t=WT, s=WS * .95, hub=(WX, hub, WZ), r=r, phase=a, speed=4)
for i in range(8): P.put("LampTall", PX + 8 + i * 11, -98.6 if i % 2 else -85.4, 0, .1, .8)
for x, z, t in ((PX + 126, -109, 332), (PX + 115.5, -110.5, 352), (PX + 95, -75, 152)): P.put("Kiosk", x, z, t, .1)
P.put("Pavilion", 160, -148, 200, .1, kind="kiosk", solid=True)
for i in range(30):
    a = i * 12 + 3; q = math.radians(a); x, z = C[0] + math.cos(q) * 48.5, C[1] + math.sin(q) * 48.5
    if near((x, z), main) < 30 or near((x, z), north) < 17 or (abs(z + 92) < 13 and x > C[0]): continue
    P.put(("PalmA", "Bench", "LampTall", "Planter", "PalmB")[i % 5], x, z, heading((x, z), C), .22, 1.1 if i % 5 in (0, 4) else 1)
# --- greenery behind and the skyline ------------------------------------------------------------------------------------------------------
P.scatter(["PalmA", "PalmB", "PalmTall", "TreeRound", "BushRound", "BushRound", "Fern"], [(-230, 280), (-230, -330), (110, -330), (60, -160), (-60, 120), (-110, 280)], 130, 1.5, 7, (.9, 1.25), seed=5, test=lambda x, z: not used(x, z, 12.5))
P.scatter(["Bougain", "Fern", "FlowersWarm"], [(-60, 280), (-120, 40), (-60, -60), (90, -40), (0, 100)], 46, -9, 6, (.9, 1.2), seed=9, test=lambda x, z: not used(x, z, 11) and near((x, z), main) > 26 and near((x, z), shopst) > 17.5)
sky = ["SkyA", "SkyC", "SkyB", "SkyD", "SkyE", "SkyC", "SkyD", "SkyB"]; rr = random.Random(3)
for i in range(46):
    a = math.radians(-172 + i * 2.35 + rr.uniform(-1, 1)); r = 430 + (i % 4) * 75 + rr.uniform(-20, 20); x, z = -40 + math.cos(a) * r, 60 + math.sin(a) * r
    if near((x, z), north) < 34 or not inside((x, z), LAND) or near((x, z), coast) < 40: continue
    P.put(sky[(i * 3) % 8], x, z, rr.choice((0, 90, 20, 200)), -.1, .85 + rr.random() * .4 + (r > 560) * .3)
for x, z, t, s in ((-420, -1180, 20, 9), (-1000, -500, 60, 8), (900, -1500, 200, 9)): P.put("HillFar", x, z, t, -8, s)
for x, z, y, t, s in ((-300, -700, 260, 10, 3.6), (180, -820, 230, 190, 4), (560, -640, 200, 30, 3.4), (800, -300, 240, 60, 3.8), (-560, -300, 260, 80, 3.4)): P.move("Cloud", "drift", x=x, y=y, z=z, t=t, s=s, speed=1.2)
# frame: palm leaf and flowers in the first view
P.put("PalmA", -40.5, 119, 150, .26, 1.1); P.put("PalmC", -44, 141, 210, .26, 1.0)
# --- life ----------------------------------------------------------------------------------------------------------------------------------------
lane = lambda ln, o: offset(ln, o)
away = lane(whole, 5) + lane(nn[4:], 4.6); home = (lane(whole, -5.2) + lane(nn[4:], -4.6))[::-1]; cab = lane(whole, -9.8)[::-1]; k = length(lane(bl, -9.8)) / length(cab)
for i, (m, s0) in enumerate((("CarWhite", .08), ("CarBlue", .2), ("CarGreen", .33), ("CarWhite", .55))): P.move(m, "path", pts=away, speed=11, loop=False, back=False, start=s0, y=.09)
for i, (m, s0) in enumerate((("CarWhite", .5), ("CarRed", .62), ("CarBlue", .9))): P.move(m, "path", pts=home, speed=11, loop=False, back=False, start=s0, y=.09)
P.move("Taxi", "path", pts=cab, speed=9, loop=False, back=False, start=round(.42 * k, 4), stops=[dict(at=round(.5 * k, 4), wait=5)], y=.09); P.move("Bus", "path", pts=lane(back, 3.4), speed=9, loop=False, back=False, start=.3, y=.08)
prom = lane(bl, 21); prom2 = lane(bl, 22.8); pav = lane(bl, -20.4)
for i, (m, ln, a, b, s0) in enumerate((("Person1", prom, 10, 40, .1), ("Person2", prom2, 12, 44, .3), ("Person3", prom, 18, 48, .6), ("Person6", prom2, 20, 46, .8), ("Person8", prom, 14, 40, .45), ("Person7", pav, 12, 34, .2), ("Person4", pav, 14, 40, .5), ("Person5", pav, 28, 48, .4), ("Person2", pav, 26, 46, .75))): P.move(m, "path", pts=ln[a:b], speed=1.5, start=s0, y=.27)
for i, (m, a, b) in enumerate((("Person3", 4, 20), ("Person6", 8, 26), ("Person1", 14, 30), ("Person8", 12, 28), ("Person5", 2, 18))): P.move(m, "path", pts=lane(ss, (-3, 3, 5, -5, 1.5)[i])[a:b], speed=1.4, start=.2 * i, y=.24)
for i, (d, o, m) in enumerate(((112, 47, "Person3"), (96, 48, "Person2"), (156, 60, "Person6"), (182, 46, "Person8"), (222, 52, "Person1"), (290, 46, "Person4"), (274, 47, "Person2"))): x, z = over(main, d, o); P.move(m, "path", pts=[(x, z), over(main, d + 9, o + 4), over(main, d + 3, o + 9)], speed=1.2, start=.1 * i, y=-.32)
P.move("Speedboat", "path", pts=smooth([(120, 150), (170, 90), (250, 20), (330, 40), (300, 140), (200, 220), (130, 220), (120, 150)], 10), speed=20, start=.12, y=SEA + .15, wake=True)
for i in range(6): P.move("Gull", "orbit", x=170 + i * 9, y=26 + i * 2.5, z=60 - i * 30, r=22 + i * 5, speed=7 + i, phase=i * 1.1)
import check_items
P.routes = [dict(name="Shopping street", line=shopst), dict(name="Beach", line=offset(main, 51))]; check_items.clear(P, "Beach", ("Palm", "LampTall", "Bench"), 17); check_items.clear(P, "Shopping street", ("LampTall", "Palm", "Parasol", "BigParasol", "Table", "Van", "Car", "Taxi", "Bench"), 13)
for x, z in ((66, -88), (148, -133)): P.put("ShieldCore", x, z, 0, kind="grid", solid=True)      # shields the landmark beside it
check_items.tidy(P)                             # nothing loose on roads, bridges or inside buildings
P.light = dict(toward=(.46, .72, .52), sun=3.5, suncolor=(255, 244, 218), ambient=(190, 214, 240), fill=.7, horizon=(206, 232, 246), zenith=(58, 142, 222), haze=(196, 220, 238), fog=(300, 1500, .74), clock=10.6)
P.views = [("key", dict(pos=(-29, 13.5, 131), look=(20.5, 8.5, 42), fov=52)), ("game", dict(pos=(-4, 50, 128), look=(24, 4, 64), fov=62)), ("shop", dict(pos=(-78, 9, 36), look=(20, 6, 76), fov=60)), ("plaza", dict(pos=(62, 30, -40), look=(150, 8, -110), fov=60)), ("beach", dict(pos=(76, 12, 70), look=(180, 14, -60), fov=60)), ("back", dict(pos=(-60, 17, 208), look=(-118, 8, 340), fov=62)), ("map", dict(x=20, z=20, size=520))]
P.spawn = over(bl, 206, 22);   # on the promenade, no palm or lamp between the player and the camera
P.square = (C[0], C[1], RC); P.routes = [dict(name="Boulevard", line=main, width=55), dict(name="Beach", line=offset(main, 51), width=28), dict(name="Shopping street", line=shopst, width=35, small=True)]
