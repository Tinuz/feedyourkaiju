# Nova Prime Metropolis (zone NovaPrime). A broad quiet boulevard leads to the round plaza under the split tower.
# The glass train crosses at half height on the right, a lower line on the left disappears behind a block.
# Two escape routes leave the plaza: west under open sky, east below the high track (clearance 55).
import math
from plankit import *
P = PLAN = Plan("NovaPrime", "Nova Prime Metropolis", ["novaprime"])
T = (0, -44); RT = 58; TW = (0, -152)
main = smooth([(0, 330), (0, 200), (0, 80), (0, -44)], 10)
west = smooth([(0, -44), (-68, -34), (-130, -4), (-210, 8), (-300, 0), (-350, -8)], 9)
east = smooth([(0, -44), (70, -46), (140, -34), (230, -28), (310, -36), (360, -42)], 9)
high = smooth([(620, 40), (420, 84), (260, 96), (168, 90), (104, 64), (77, 18), (82, -46), (120, -106), (196, -146), (320, -164), (470, -176), (640, -230)], 8)
low = smooth([(-640, -20), (-480, -58), (-300, -70), (-176, -80), (-120, -112), (-108, -168), (-150, -236), (-262, -300), (-420, -330), (-600, -420)], 8)
LAND = rect(-640, -640, 640, 470)
P.layer("land", mesh="Land", area=LAND, height=lambda x, z: -.05, step=44, tone=lambda n, c, r: "NovaDeep" if n.y < .5 else r.choice(("NovaFloorDeep", "NovaFloorDeep", "NovaFloor")), skirt=(-9, ("NovaDeep",)))
P.layer("land", mesh="Far", area=[(-1700, -1700), (1700, -1700), (1700, 1300), (-1700, 1300)], height=lambda x, z: -9.5, step=300, tone=lambda n, c, r: r.choice(("NovaDeep", "NovaFloorDeep", "NovaBody")))
ring = lambda r, n=36, c=T: [(c[0] + math.cos(a * math.tau / n) * r, c[1] + math.sin(a * math.tau / n) * r) for a in range(n + 1)]
stone = ("NovaFloor", "NovaFloor2", "NovaFloor", "NovaFloor3")
P.layer("tiles", mesh="Plaza", y=.05, area=rect(-49, -104, 49, 336), size=8.17, color=stone); P.layer("tiles", mesh="Plaza", y=.05, area=[(-104, -100), (-49, -100), (-49, 60), (-104, 36)], size=8.17, color=stone); P.layer("tiles", mesh="Plaza", y=.05, area=[(49, -100), (72, -100), (68, 60), (49, 60)], size=8.17, color=stone)
off = lambda ln: [p for p in ln if math.dist(p, T) > RT - 4]
for ln in (off(west), off(east)):
    P.layer("road", mesh="Plaza", y=.09, line=ln, width=50, lanes=6, color=("NovaFloor3", "NovaFloorDeep", "NovaFloor3"))
    for o in (-25.4, 25.4): P.layer("road", y=.14, line=ln, off=o, width=.9, color="NovaEdge"); P.layer("road", y=.17, line=ln, off=o * .955, width=.36, color="@Charge")
    for o in (-30, 30): P.layer("road", y=.06, rise=.16, line=ln, off=o, width=9, lanes=2, color=stone, edge="NovaEdge")
for o in (-49, 49): P.layer("road", y=.12, line=[p for p in main if p[1] > 20], off=o, width=.9, color="NovaEdge")
for o in (-36, 36): P.layer("road", y=.12, line=[p for p in main if p[1] > 22], off=o, width=.3, color="@Charge")
P.layer("road", y=.12, line=ring(RT), width=1.6, color="NovaEdge"); P.layer("road", y=.13, line=ring(RT - 2), width=.36, color="@Charge"); P.layer("road", y=.12, line=ring(34), width=1.2, color="NovaFloorDeep"); P.layer("road", y=.12, line=ring(12, 24), width=1, color="NovaEdge")
for i in range(12): q = (i + .5) * math.tau / 12; P.layer("road", y=.11, line=[(T[0] + math.cos(q) * u, T[1] + math.sin(q) * u) for u in (14, 24, 33)], width=.8, color="NovaFloorDeep")
P.keep(main, 40); P.keep(west, 34); P.keep(east, 34); P.keep(ring(RT + 3, 20)[:-1])

# --- tower and blocks -------------------------------------------------------------------------------------------------------
P.put("NovaTower", *TW, 0, .05, kind="tower", solid=True); P.move("NovaCore", "bob", x=TW[0], y=97, z=TW[1], t=0, s=1, speed=.5, spin=18)
W = dict(NovaSideA=(53, 21, "tower", None), NovaSideB=(47, 20, "tower", None), NovaBlockA=(33, 16.6, "tower", None), NovaBlockB=(35, 17.4, "tower", None), NovaBlockC=(39, 13.6, "tower", None), NovaBlockD=(27, 13.6, "tower", None), NovaHall=(42, 15, "hall", None))
F = Fronts(P, W)
F.put("NovaSideA", -76, 128, 90); F.put("NovaSideB", 76, 134, -90)
for i, m in enumerate(("NovaBlockA", "NovaSideB", "NovaBlockC", "NovaBlockB")): F.put(m, -(54 + W[m][1]), (173, 216, 262, 302)[i], 90)
for i, m in enumerate(("NovaBlockC", "NovaSideA", "NovaBlockD", "NovaBlockA")): F.put(m, 54 + W[m][1], (180, 229, 272, 306)[i], -90)
lines = lambda x, z, a: near((x, z), high) > a and near((x, z), low) > a
ok = lambda a=24, r=20: (lambda x, z: lines(x, z, a) and F.free(x, z, r) and math.dist((x, z), T) > 88 and abs(x) > 70)
F.row(west, 36, 118, ["NovaHall", "NovaBlockD"], 6, lambda x, z: False)
F.row(west, -36, 120, ["NovaBlockD", "NovaHall", "NovaBlockC", "NovaBlockA", "NovaSideA", "NovaBlockD"], 3, ok(22, 26))
F.row(east, 36, 108, ["NovaHall", "NovaBlockD", "NovaBlockC", "NovaBlockA", "NovaHall", "NovaBlockB"], 3, ok(22, 26))
F.row(east, -36, 100, ["NovaBlockC", "NovaBlockA", "NovaHall", "NovaBlockD", "NovaSideB"], 3, ok(24, 26))
r = random.Random(12); names = ["NovaBlockA", "NovaBlockD", "NovaBlockB", "NovaBlockC", "NovaBlockA", "NovaBlockB", "NovaBlockD", "NovaSideB"]; k = 0
for j, z in enumerate(range(-392, 330, 50)):
    for i, x in enumerate(range(-396, 397, 49)):
        x, z2 = x + r.uniform(-6, 6), z + r.uniform(-6, 6); m = names[(i * 3 + j * 5) % 8]
        if near((x, z2), main) < 88 or near((x, z2), west) < 62 or near((x, z2), east) < 62 or not lines(x, z2, 28) or math.dist((x, z2), T) < 112 or not F.free(x, z2, 40): continue
        if z2 < -70 and abs(x) < 104 + max(0, -190 - z2) * .32: continue           # open sky behind the tower
        F.put(m, x, z2, r.choice((0, 90, 180, 270)), 1 + r.uniform(-.06, .16)); k += 1
for m, x, z, t in (("RingHigh", -98, -58, 0), ("RingMid", -80, 40, 20), ("RingLow", -72, -112, 0), ("RingLow", 78, -112, 40), ("RingHigh", 166, 58, 0), ("RingMid", 100, -182, 0), ("RingHigh", -184, -102, 0), ("RingMid", -176, 62, 0)): P.put(m, x, z, t, .05, kind="pier")
# --- tracks -----------------------------------------------------------------------------------------------------------------------------
for ln, h, pier in ((high, 60, "MonoPierHigh"), (low, 32, "MonoPierLow")):
    n = int(length(ln) // 20)
    for i in range(n):
        q, t = along(ln, 10 + i * 20); P.put("MonoSpan", q[0], q[1], t, h, kind="track")
        q, t = along(ln, i * 20)
        if i % 2 == 0 and near(q, east) > 31 and near(q, west) > 31 and near(q, main) > 44: P.put(pier, q[0], q[1], t, .05, kind="pier")
P.move("MonoHead", "path", pts=high, speed=34, loop=False, back=False, start=.425, y=60.3, cars=["MonoHead", "MonoCar", "MonoCar", "MonoCar"], gap=18.4, train=True)
P.move("MonoHead", "path", pts=low[::-1], speed=26, loop=False, back=False, start=.545, y=32.3, cars=["MonoHead", "MonoCar", "MonoCar"], gap=18.4, train=True)
# --- plaza life ---------------------------------------------------------------------------------------------------------------------------
for s_ in (-1, 1):
    for i, z in enumerate((152, 126, 100, 74, 48, 24, 178, 204, 230, 256, 282)):
        x = s_ * 41.5; P.put("NovaPlanter", x, z, 90 * -s_, .1)
        if i % 2 == (s_ > 0): P.put("TreeRound", x + s_ * .6, z + 2, z * 3, 2.4, .86); P.put("AgaveViolet", x - s_, z - 5, z, 2.5, 1.1)
        else: P.put("AgaveViolet", x - s_ * .8, z + 3.4, z * 2, 2.5, 1.4); P.put("AgaveViolet", x - s_ * .6, z - 2.8, z, 2.5, 1.2); P.put("AgaveGreen", x + s_, z - 6, 0, 2.5, 1.2)
        P.put("Bollard", s_ * 38.4, z - 13, 0, .1, .9); P.put("NovaMast", s_ * 46.4, z - 13, -90 * s_, .1, 1.05) if i % 2 == 0 else None
for i in range(30):
    a = i * 12 + 6; q = math.radians(a); x, z = T[0] + math.cos(q) * (RT + 5), T[1] + math.sin(q) * (RT + 5)
    if near((x, z), main) < 42 or near((x, z), west) < 31 or near((x, z), east) < 31 or z < -96: continue
    t = heading((x, z), T); k = i % 3
    if k == 0: P.put("NovaPlanter", x, z, t, .1, .8); P.put("TreeRound", x, z, i * 40, 2, .72)
    elif k == 1: P.put("Bollard", x, z, t, .1, .9)
    else: P.put("NovaPlanter", x, z, t, .1, .8); P.put("AgaveViolet", x, z, i * 20, 2.1, 1.3)
for x in (-46, -34, 34, 46): P.put("NovaPlanter", x, -99, 0, .1); P.put("TreeRound", x, -99.6, x * 9, 2.4, .84); P.put("AgaveViolet", x - 4, -98.4, x, 2.5, 1.2)
for x in (-24, 24): P.put("Bollard", x, -101, 0, .1, 1.1)
for x, z, t in ((-44, 90, 45), (44, 62, 225), (-60, 10, 200), (60, 36, 300), (-44, 190, 45), (44, 216, 225)): P.put("NovaBench", x, z, t, .1)
for x, z, t, m in ((-51, 98, 90, "NovaLift"), (54, 100, -90, "NovaLift"), (-52, 155, 90, "NovaLift"), (-60, -8, 0, "MapTable"), (62, 8, 0, "NovaPort"), (-47, 60, 0, "NovaPort"), (47, 164, 0, "NovaPot"), (47, 112, 90, "NovaPot"), (-47, 114, 90, "NovaPot")): P.put(m, x, z, t, .1, kind="kiosk" if m == "NovaLift" else None, solid=m == "NovaLift")
for x, z, t, m in ((-58, 72, 60, "AdTall"), (60, 74, -60, "AdTall"), (-132, -44, 120, "AdWide"), (152, 8, 200, "AdWide"), (-54, 196, 90, "AdTall")): P.put(m, x, z, t, .1, 1, kind="ad")
for ln in (west, east):
    for o in (-29.6, 29.6):
        for i, d in enumerate(range(96, int(length(ln)) - 6, 15)):
            x, z = over(ln, d, o); h = along(ln, d)[1]; m = ("NovaMast", "Guard", "NovaPot", "Bollard")[i % 4]; P.put(m, x, z, h + (-90 if m == "Guard" else 90 if o < 0 else -90), .22, .95)
        for i, d in enumerate(range(103, int(length(ln)) - 6, 30)): x, z = over(ln, d, o * 1.04); P.put("NovaPlanter", x, z, along(ln, d)[1] + 90, .22, .7); P.put(("TreeRound", "AgaveViolet")[i % 2], x, z, i * 50, 1.9, .72 if i % 2 == 0 else 1.2)
P.put("ExitPad", -350, -8, 90, .1, kind="pad"); P.put("ExitPad", 360, -42, -90, .1, kind="pad")
people = [(-9, 158), (13, 150), (15.4, 149), (7, 140), (-6, 120), (-3.6, 119), (22, 128), (-22, 134), (2, 96), (4.2, 95), (-14, 88), (18, 84), (-28, 70), (30, 60), (-2, 60), (8, 34), (-18, 20), (-12, -86), (6, -90), (10, -88), (-44, 86), (45, 60), (-31, 108), (29, 104)]
for i, (x, z) in enumerate(people): P.put("Person%d" % (1 + i * 3 % 7), x, z, 180 if i % 3 else i * 50, .14)
for i, (x, a, b) in enumerate(((-12, 180, 20), (9, 30, 200), (24, 190, 40), (-26, 40, 170), (3, 210, 60), (-19, 150, -20), (17, -10, 160))): P.move("Person%d" % (1 + i), "path", pts=[(x, a), (x + (-1) ** i * 4, (a + b) / 2), (x, b)], speed=1.5, start=.1 + i * .12, y=.14)
P.scatter(["TreeRound", "BushRound", "TreeOak"], rect(-330, -260, 330, 300), 60, 1, 9, (.75, 1), seed=3, test=lambda x, z: F.free(x, z, 26) and lines(x, z, 9) and near((x, z), main) > 56 and math.dist((x, z), TW) > 90)
for i, (ln, o, s0) in enumerate(((west, 19, .4), (east, -19, .5), (east, 19, .8), (west, -19, .75))): q = offset(ln, o)[9:]; P.move("NovaPod", "path", pts=q if o > 0 else q[::-1], speed=13, loop=False, back=False, start=s0, y=.6)
for i, (x, y, z, rad) in enumerate(((-46, 48, 10, 22), (52, 76, -20, 26), (-24, 62, -84, 20), (150, 84, -60, 34), (-160, 70, -20, 30))): P.move("Drone", "orbit", x=x, y=y, z=z, r=rad, speed=7, phase=i * 1.3)
# --- the city beyond ----------------------------------------------------------------------------------------------------------------------------
fars = ["NovaFarA", "NovaFarB", "NovaFarD", "NovaFarC", "NovaFarB", "NovaFarD"]
for i in range(76):
    a = i / 76 * math.tau; d = 500 + (i * 53 % 4) * 52; x, z = math.sin(a) * d, -60 - math.cos(a) * d; back = abs(math.sin(a)) < .2 and math.cos(a) > 0
    if lines(x, z, 30): P.put("NovaFarD" if back else fars[i % 6], x, z, i * 31, -6, (.62 + i % 3 * .1) if back else .9 + (i % 5) * .13, far=True)
for i in range(60): a = i / 60 * math.tau; d = 860 + (i * 37 % 5) * 70; P.put(fars[(i * 5) % 6], math.sin(a) * d, -60 - math.cos(a) * d, i * 47, -10, 1.1 + (i % 4) * .16 if abs(math.sin(a)) > .16 or math.cos(a) < 0 else .8, far=True)
for i, (x, z, y, t, s) in enumerate(((-300, -1000, 330, 10, 6), (260, -1050, 420, 190, 7), (640, -900, 300, 30, 6), (-760, -800, 400, 80, 6), (60, -1200, 260, 60, 7), (-560, -1000, 240, 20, 5))): P.move("CloudDusk", "drift", x=x, y=y, z=z, t=t, s=s, speed=1.2)
import check_items
for x, z in ((92, -9), (-144, 78), (281, 45), (197, -107)): P.put("ShieldCore", x, z, 0, kind="grid", solid=True)      # shields the landmark beside it
check_items.tidy(P)                             # nothing loose on roads, bridges or inside buildings
P.light = dict(toward=(-.38, .52, .76), sun=1.75, suncolor=(255, 214, 206), ambient=(156, 154, 220), fill=.95, horizon=(232, 154, 214), zenith=(66, 54, 158), haze=(126, 106, 200), fog=(240, 1500, .82), clock=18.4)
P.views = [("key", dict(pos=(0, 9, 188), look=(0, 47, -100), fov=62)), ("game", dict(pos=(0, 52, 92), look=(0, 4, 22), fov=62)), ("plaza", dict(pos=(44, 44, 30), look=(-20, 14, -90), fov=66)), ("west", dict(pos=(-64, 24, -34), look=(-210, 12, 8), fov=62)), ("east", dict(pos=(40, 26, -44), look=(180, 18, -32), fov=62)), ("map", dict(x=0, z=-10, size=760))]
P.spawn = (0, 176); P.square = (T[0], T[1], RT); P.routes = [dict(name="Prime Boulevard", line=main, width=72), dict(name="West gate", line=west, width=50), dict(name="East gate", line=east, width=50)]
