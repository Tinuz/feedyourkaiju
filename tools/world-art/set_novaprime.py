# Nova Prime: a split tower with an amber core, dark angular blocks with warm rooms, a glass train on a cyan track.
# Facades, roof machines, pads, drones and benches come from the SciFi_Space kit; tower, track and ring decks are our own.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from worldkit import *
from deco import *
S = Set("novaprime"); model = S.model
DARK = lambda seed=3: tones("NovaBody", "NovaBody", "NovaDeep", "NovaBody", seed=seed)
MID = lambda seed=4: tones("NovaLight", "NovaBody", "NovaLight", seed=seed)
def skin(rng, top="NovaEdge"):
    """Mat blue in large facets: light tops, soft light fronts, dark undersides."""
    def p(n, c):
        if n.y > .55: return top if rng.random() < .3 else "NovaLight"
        if n.y < -.4: return "NovaDeep"
        if n.x > .3 or n.y > .12: return pick(rng, "NovaBody", "NovaBody", "NovaLight")
        return pick(rng, "NovaBody", "NovaDeep", "NovaBody", "NovaBody")
    return p
SCI = {"#848484": "NovaLight", "#6c6c78": "NovaLight", "#606060": "NovaBody", "#3c3c3c": "NovaBody", "#484848": "NovaBody", "#484854": "NovaBody", "#242424": "NovaDeep", "#3c3c48": "NovaDeep", "#30303c": "NovaDeep", "#a8b4c0": "NovaEdge", "#9c9c9c": "NovaEdge", "#fcfcfc": "@Window", "#f0a848": "NovaEdge", "#e4903c": "@Build", "#00fcd8": "@Charge", "#0cccf0": "@Charge", "#486c90": "Steel", "#487890": "Steel", "#a86c3c": "BuildDeep" if "BuildDeep" in C else "RailDeep", "#243054": "GlassDeep", "#304830": "LeafDeep", "#786c30": "Leaf", "#544830": "TimberDeep", "#60783c": "Leaf", "#84c03c": "LeafLight"}
def sci(name, scale=1, turn=0, at=(0, 0, 0), stretch=(1, 1, 1), flat=8, outside=False, **over):
    return kit("SciFi_Space", name, {**SCI, **{"#" + k[1:]: v for k, v in over.items()}}, scale, turn, at, stretch, flat=flat, outside=outside)

class Face:
    """A sloping wall: a, b, c, d = lower left, lower right, upper right, upper left, seen from outside."""
    def __init__(self, s, a, b, c, d):
        self.s, self.q = s, [Vector(p) for p in (a, b, c, d)]; self.n = (self.q[1] - self.q[0]).cross(self.q[3] - self.q[0]).normalized()
        self.w = ((self.q[1] - self.q[0]).length + (self.q[2] - self.q[3]).length) / 2; self.h = ((self.q[3] - self.q[0]).length + (self.q[2] - self.q[1]).length) / 2
    def at(self, u, v, o=0): a, b, c, d = self.q; return tuple((a.lerp(b, u)).lerp(d.lerp(c, u), v) + self.n * o)
    def grid(self, color, pw=8, ph=8):
        nu, nv = max(1, round(self.w / pw)), max(1, round(self.h / ph))
        self.s.faces([[self.at(i / nu, j / nv), self.at((i + 1) / nu, j / nv), self.at((i + 1) / nu, (j + 1) / nv), self.at(i / nu, (j + 1) / nv)] for i in range(nu) for j in range(nv)], color, tuple(self.n)); return self
    def pane(self, u1, v1, u2, v2, color, o=.12): self.s.faces([[self.at(u1, v1, o), self.at(u2, v1, o), self.at(u2, v2, o), self.at(u1, v2, o)]], color, tuple(self.n))
    def rooms(self, share=.5, bay=3.6, floor=4.2, m=.09, lit="@Window", dark="GlassDeep", block=(2, 3), seed=1):
        """Groups of warm windows with dark pieces between them."""
        r = random.Random(seed * 77 + int(self.w * 10)); nu, nv = max(1, int(self.w / bay)), max(1, int(self.h / floor)); g = {}
        for i in range(nu):
            for j in range(nv):
                k = (i // block[0], j // block[1]); g.setdefault(k, r.random()); q = r.random()
                if g[k] > share * 1.25: continue
                on = q < .74; self.pane(m + (1 - 2 * m) * (i + .16) / nu, m * .6 + (1 - 1.2 * m) * (j + .26) / nv, m + (1 - 2 * m) * (i + .84) / nu, m * .6 + (1 - 1.2 * m) * (j + .72) / nv, lit if on else dark)
    def bands(self, rows, n, u1=.08, u2=.92, lit="@Window", share=.8, seed=1):
        """Long rows of windows. rows = [(v, height in studs)]."""
        r = random.Random(seed)
        for v, h in rows:
            t = h / self.h; self.pane(u1 - .012, v - .5 / self.h, u2 + .012, v + t + .5 / self.h, "NovaDeep", .1)
            for i in range(n):
                a = u1 + (u2 - u1) * i / n; e = u1 + (u2 - u1) * (i + 1) / n; self.pane(a + .006, v, e - .006, v + t, lit if r.random() < share else "GlassDeep", .2)
    def line(self, u, w=.5, v1=0, v2=1, color="@Charge"): t = w / 2 / self.w; self.pane(u - t, v1, u + t, v2, color, .24)

def block(s, levels, share=.5, cut=3, seed=1, faces=4, bay=3.6, floor=4.2, grid=9, top="NovaEdge", cyan=(), size=(2, 3), skip=()):
    """Stacked body with cut corners. levels = [(y, width, depth, x, z)]; every step gets walls, roof edge and rooms."""
    p = skin(s.rng, top); out = []
    def ring(l):
        y, w, d, x, z = (*l, 0, 0)[:5]; w, d = w / 2, d / 2; c = min(cut, w * .5, d * .5)
        return [(x - w + c, y, z + d), (x + w - c, y, z + d), (x + w, y, z + d - c), (x + w, y, z - d + c), (x + w - c, y, z - d), (x - w + c, y, z - d), (x - w, y, z - d + c), (x - w, y, z + d - c)]
    R_ = [ring(l) for l in levels]
    for k, (a, b) in enumerate(zip(R_, R_[1:])):
        flatstep = abs(levels[k][0] - levels[k + 1][0]) < .02
        for i in range(8):
            j = (i + 1) % 8
            if flatstep:
                grow = levels[k + 1][1] + levels[k + 1][2] > levels[k][1] + levels[k][2]; s.faces([[a[i], a[j], b[j], b[i]]], "NovaDeep" if grow else "NovaLight", (0, -1 if grow else 1, 0)); continue
            f = Face(s, a[i], a[j], b[j], b[i]); f.grid(p, grid, grid)
            if i % 2 == 0 and k not in skip and f.h > 6 and i // 2 < faces: f.rooms(share, bay, floor, seed=seed + k * 5 + i, block=size); out.append((k, i // 2, f))
            if i % 2 and i // 2 in cyan and f.h > 6: f.line(.5, .55)
    s.faces([R_[-1]], "NovaLight", (0, 1, 0)); return out
def lip(s, w, d, y, x=0, z=0, h=.9, g=.5, color="NovaEdge", cut=3):
    c = cut; w, d = w / 2 + g, d / 2 + g; s.prism([(x - w + c, z + d), (x + w - c, z + d), (x + w, z + d - c), (x + w, z - d + c), (x + w - c, z - d), (x - w + c, z - d), (x - w, z - d + c), (x - w, z + d - c)], y, y + h, color)
def shrubs(s, x1, z1, x2, z2, y, n, r=1.2): p = leaves(s.rng); [s.blob(lp_(x1, x2, (i + .5) / n), y + r * .35, lp_(z1, z2, (i + .5) / n), r * s.rng.uniform(.9, 1.4), r * s.rng.uniform(.7, 1), r * s.rng.uniform(.8, 1.1), p) for i in range(n)]
lp_ = lambda a, b, t: a + (b - a) * t

# --- the split tower ------------------------------------------------------------------------------------------------
@model("NovaTower", 1, kind="tower")
def _(s):
    p = skin(s.rng); Y = [14, 34, 66, 82, 112, 126, 152, 172]; I = [8, 8, 8, 17, 17, 9, 9, 15.5]; O = [57, 47, 37.5, 34.5, 29.5, 27.5, 24, 21.5]; D = [21, 18, 14.5, 13, 10.5, 9.5, 8, 6.5]
    for k in (-1, 1):
        rows = []
        for y, i, o, d in zip(Y, I, O, D): m = i + (o - i) * .36; rows.append([(k * i, y, d), (k * m, y, d + 3.2), (k * o, y, d * .55), (k * o, y, -d * .55), (k * m, y, -d - 3.2), (k * i, y, -d)])
        for a, b in zip(rows, rows[1:]):
            for i in range(6):
                j = (i + 1) % 6; q = (a[i], a[j], b[j], b[i]) if k > 0 else (a[j], a[i], b[i], b[j]); f = Face(s, *q); f.grid(p, 11, 13)
                if i == 1 and k > 0 or i == 1: f.rooms(.16, 4, 4.4, seed=int(a[0][1]) + k, block=(1, 2))
        s.faces([rows[-1]], "NovaEdge", (0, 1, 0))
        for a, b in zip(rows, rows[1:]):            # the lit edge that follows the split, front and back
            for i, g, z in ((0, 1, .25), (5, 4, -.25)):
                A, G, B_, H = a[i], a[g], b[i], b[g]; t = 2 / abs(G[0] - A[0]); t2 = 2 / abs(H[0] - B_[0]); q = [(A[0], A[1], A[2] + z), (lp_(A[0], G[0], t), A[1], lp_(A[2], G[2], t) + z), (lp_(B_[0], H[0], t2), B_[1], lp_(B_[2], H[2], t2) + z), (B_[0], B_[1], B_[2] + z)]
                s.faces([q], "@Window", (0, 0, 1 if z > 0 else -1))
            s.faces([[(a[0][0] - k * .1, a[0][1], a[0][2] - 1), (a[5][0] - k * .1, a[5][1], a[5][2] + 1), (b[5][0] - k * .1, b[5][1], b[5][2] + 1), (b[0][0] - k * .1, b[0][1], b[0][2] - 1)]], pick(s.rng, "RailDeep", "WheatDeep"), (-k, 0, 0))
        # side wings, buttresses and terraces
        for x1, x2, z, h, w in ((24, 62, 27, 26, 7), (40, 76, 18, 20, 7)):
            a = [(k * x1, h + 8, z - 9), (k * (x1 + w), h + 8, z - 9), (k * x2, 0, z + 12), (k * (x2 - w * 1.6), 0, z + 12)]
            s.loft([[(x, y, zz - 11) for x, y, zz in a], [(x, y, zz) for x, y, zz in a]], p); s.faces([[(a[1][0] - k * 1.2, a[1][1], a[1][2] + .3), (a[1][0] - k * .4, a[1][1], a[1][2] + .3), (a[2][0] - k * .4, .3, a[2][2] + .3), (a[2][0] - k * 1.4, .3, a[2][2] + .3)]], "@Charge", (0, .3, 1))
        for y, x1, x2, zf, n in ((14, 21, 56, 25, 9), (24, 16, 46, 22, 8)):
            f = Face(s, *((k * x1, y + 1, zf), (k * x2, y + 1, zf - 5), (k * (x2 - 3), y + 6.6, zf - 6), (k * x1, y + 6.6, zf - 1.5))[::1 if k > 0 else -1]) if k > 0 else Face(s, (k * x2, y + 1, zf - 5), (k * x1, y + 1, zf), (k * x1, y + 6.6, zf - 1.5), (k * (x2 - 3), y + 6.6, zf - 6))
            f.grid("NovaDeep", 12, 6); f.bands([(.2, 3.4)], n, share=.9, seed=y); s.faces([[(k * x1, y + 6.6, zf + .6), (k * x2, y + 6.6, zf - 4.4), (k * x2, y + 6.6, zf - 13), (k * x1, y + 6.6, zf - 13)]], "NovaLight", (0, 1, 0)); s.faces([[(k * x1, y + 5.8, zf + .6), (k * x2, y + 5.8, zf - 4.4), (k * x2, y + 7.4, zf - 4.4), (k * x1, y + 7.4, zf + .6)]], "NovaEdge", (0, 0, 1))
            shrubs(s, k * (x1 + 4), zf - 2, k * (x2 - 4), zf - 6.6, y + 7, 7, 1.7)
    # podium and the golden gate
    for y1, y2, w, d1, d2 in ((0, 7, 132, -30, 33), (7, 15, 116, -27, 27)):
        s.prism([(-w / 2, d1), (w / 2, d1), (w / 2, d2 - 16), (w / 2 - 24, d2), (-w / 2 + 24, d2), (-w / 2, d2 - 16)], y1, y2 - .8, p); s.prism([(-w / 2 - .6, d1), (w / 2 + .6, d1), (w / 2 + .6, d2 - 15.6), (w / 2 - 23.6, d2 + .7), (-w / 2 + 23.6, d2 + .7), (-w / 2 - .6, d2 - 15.6)], y2 - .8, y2, "NovaEdge")
        for k in (-1, 1): Face(s, *(((-w / 2 + 24, y1, d2), (-18, y1, d2), (-18, y2 - .8, d2), (-w / 2 + 24, y2 - .8, d2)) if k < 0 else ((18, y1, d2), (w / 2 - 24, y1, d2), (w / 2 - 24, y2 - .8, d2), (18, y2 - .8, d2)))).bands([(.3, 2.6)], 6, .1, .9, share=.85, seed=k + y1)
    arch = lambda w, h: [(-w, 0), (-w, h * .56), (-w * .55, h), (w * .55, h), (w, h * .56), (w, 0)]
    for w, h, z, c, e in ((22, 30, 36, "NovaBody", "NovaEdge"), (17.4, 25, 37.6, "NovaLight", "@Build"), (13.4, 21, 38.6, "NovaBody", "@Window")):
        A, B_ = arch(w, h), arch(w - 3.4, h - 3.2)
        for i in range(5):
            s.faces([[(*A[i], z), (*A[i + 1], z), (*B_[i + 1], z), (*B_[i], z)]], c); s.faces([[(*A[i], z), (*A[i + 1], z), (*A[i + 1], 24), (*A[i], 24)]], p, (A[i][0] + A[i + 1][0], 30, 0) if 0 < i < 4 else (A[i][0], 0, 0))
            s.faces([[(*B_[i], z + .1), (*B_[i + 1], z + .1), (*B_[i + 1], z - 2.4), (*B_[i], z - 2.4)]], e, (-(B_[i][0] + B_[i + 1][0]), -20 if 0 < i < 4 else 0, 0)); q = lambda P_, Q, t: (lp_(P_[0], Q[0], t), lp_(P_[1], Q[1], t)); s.faces([[(*q(B_[i], A[i], .06), z + .12), (*q(B_[i + 1], A[i + 1], .06), z + .12), (*q(B_[i + 1], A[i + 1], .24), z + .12), (*q(B_[i], A[i], .24), z + .12)]], e)
    G = arch(10, 17.8); s.faces([[(*g, 35.6) for g in G]], "@Window")
    for x in (-6.6, -3.3, 0, 3.3, 6.6): s.box(x - .22, 0, 35.6, x + .22, 17.4, 36.1, "RailDeep", 0)
    for y in (5.2, 10.4): s.box(-10, y - .22, 35.6, 10, y + .22, 36.1, "RailDeep", 0)
    for i in range(3): s.box(-20 + i * 1.5, 0, 38, 20 - i * 1.5, .35 * (3 - i), 44 - i * 1.6, "NovaFloorLight", 0)
@model("NovaCore", 2)
def _(s):
    # amber diamond, drawn in four tones so its facets also read without glow
    P_ = [(0, 0, 7.6), (6.4, 0, 0), (0, 0, -7.6), (-6.4, 0, 0)]
    for i in range(4):
        a, b = P_[i], P_[(i + 1) % 4]
        for y, c in ((15, ("@Window", "@Build", "Rail", "@Build")), (-15, ("@Build", "RailDeep", "@Build", "Rail"))): s.faces([[a, b, (0, y, 0)]], c[i], (a[0] + b[0], y * .3, a[2] + b[2]))

# --- blocks along the boulevard -----------------------------------------------------------------------------------------
def arcade(s, w, d, h=8, turnto=(0, 90, -90), name="Bld_Wall_Exterior_Window_01"):
    """Ground floor of kit wall panels with lamplight behind the glass."""
    k = h / 5
    for t in turnto:
        L, o = (w, d / 2) if t in (0, 180) else (d, w / 2); n = max(1, round(L / h)); q = L / n
        with s.at(turn=t):
            for i in range(n): x = -L / 2 + q * (i + .5); s.raw(sci(name, k, 0, (x, 0, o - .3), (q / h, 1, 1))); s.faces([[(x - q / 2 + .4, h * .38, o - .42), (x + q / 2 - .4, h * .38, o - .42), (x + q / 2 - .4, h * .8, o - .42), (x - q / 2 + .4, h * .8, o - .42)]], "@Window" if (i * 7 + int(t)) % 4 else "GlassDeep")
@model("NovaSideA", 3, kind="tower")
def _(s):
    # dark overhanging block that frames the plaza on the left
    s.box(-20, 0, -15, 20, 8.4, 13, DARK(2), 0); arcade(s, 40, 28.8)
    f = block(s, [(8.4, 42, 30), (14, 52, 38, 0, 2), (34, 52, 38, 0, 2), (34, 46, 32, 0, -1), (68, 40, 28, 0, -2)], .0, 5, 3, grid=11)
    for k, i, q in f:
        if k == 1: q.bands([(.16, 4.2), (.56, 5)], 7, .1, .9, share=.85, seed=i)
        if k == 3: q.rooms(.42, 4, 4.4, seed=i + 2, block=(3, 2)); q.line(.94, .5, 0, .9)
    lip(s, 52, 38, 33.4, 0, 2, 1.2, .3, "NovaEdge", 5); shrubs(s, -20, 18.4, 20, 18.4, 34.6, 11, 1.8); lip(s, 40, 28, 68, 0, -2, 1, .2, "NovaEdge", 5); s.raw(sci("Prop_AirVent_Large_01", 2.4, 0, (-9, 69, -4))); s.raw(sci("Prop_Antenna_01", 3.4, 0, (12, 69, -8)))
@model("NovaSideB", 4, kind="tower")
def _(s):
    s.box(-19, 0, -15, 19, 8.4, 13, DARK(5), 0); arcade(s, 38, 28.8)
    f = block(s, [(8.4, 40, 30), (30, 46, 36, 0, 2), (52, 40, 32), (52, 36, 28, -1), (96, 28, 24, -3, -1), (96, 22, 18, -3, -1), (106, 20, 16, -3, -1)], .0, 5, 4, grid=11)
    for k, i, q in f:
        if k == 0: q.bands([(.2, 4.2), (.6, 4.2)], 7, .1, .9, share=.8, seed=i)
        if k == 1: q.bands([(.3, 4.6)], 6, .12, .88, share=.7, seed=i + 5)
        if k == 3: q.rooms(.5, 4, 4.4, seed=i + 7, block=(2, 3))
    lip(s, 40, 32, 51.4, 0, 0, 1.2, .4, "NovaEdge", 5); shrubs(s, -15, 14.6, 15, 14.6, 52.6, 8, 1.6); s.raw(sci("Prop_Satellite_Stand_01", 3.4, 30, (-3, 106, -1)))
@model("NovaBlockA", 5, kind="tower")
def _(s):
    s.box(-15, 0, -15, 15, 8.4, 14.4, DARK(6), 0); arcade(s, 30, 30.6)
    block(s, [(8.4, 32, 32), (78, 29, 29), (78, 24, 26, -2), (112, 21, 23, -2), (112, 13, 15, -2), (124, 11, 13, -2)], .55, 3.4, 5, cyan=(0, 2)); lip(s, 29, 29, 77.4, 0, 0, 1.2, .3); lip(s, 21, 23, 111.6, -2, 0, 1, .3); s.raw(sci("Prop_Antenna_01", 4.4, 0, (-2, 124, 0)))
@model("NovaBlockB", 6, kind="tower")
def _(s):
    s.box(-13, 0, -13, 13, 8.4, 12.4, DARK(7), 0); arcade(s, 26, 26.6); block(s, [(8.4, 28, 28), (46, 28, 28), (52, 34, 34), (62, 34, 34), (62, 24, 24), (138, 17, 17), (138, 9, 9), (150, 3, 3)], .5, 4, 6, cyan=(1,)); lip(s, 34, 34, 61.4, 0, 0, 1.4, .3, "NovaEdge", 4)
    for t in range(4):
        with s.at(turn=t * 90): shrubs(s, -11, 14.4, 11, 14.4, 62.8, 5, 1.6); Face(s, (-13, 53, 17), (13, 53, 17), (13, 61, 17), (-13, 61, 17)).bands([(.28, 3.4)], 6, share=.9, seed=t)
@model("NovaBlockC", 7, kind="tower")
def _(s):
    s.box(-18, 0, -12, 18, 8.4, 11.4, DARK(8), 0); arcade(s, 36, 24.6); block(s, [(8.4, 38, 26), (58, 38, 26), (74, 24, 24, -7), (92, 24, 24, -7)], .6, 3, 7, cyan=(3,), size=(3, 2)); lip(s, 24, 24, 92, -7, 0, 1, .3); s.raw(sci("Prop_Solar_Hex_01", 5, 0, (-7, 93, 0)))
@model("NovaBlockD", 8, kind="tower")
def _(s):
    s.box(-12, 0, -12, 12, 8.4, 11.4, DARK(9), 0); arcade(s, 24, 24.6); block(s, [(8.4, 26, 26), (30, 22, 22), (30, 26, 26), (54, 22, 22), (54, 26, 26), (80, 21, 21), (80, 18, 18), (86, 16, 16)], .5, 4, 8, size=(2, 2)); [lip(s, 26, 26, y, 0, 0, .9, .2, "NovaEdge", 4) for y in (29.8, 53.8)]; s.raw(sci("Prop_AirVent_Large_01", 2.6, 45, (0, 86, 0)))
@model("NovaHall", 9, kind="hall")
def _(s):
    # low hall, walls completely from kit panels, with a kit landing pad on the roof
    s.box(-19, 0, -13, 19, 19, 13, DARK(10), 0)
    for y, n in ((0, "Bld_Wall_Exterior_01"), (10, "Bld_Wall_Exterior_Window_02")):
        for t, L, o, m in ((0, 40, 14, 3), (180, 40, 14, 3), (90, 28, 20, 2), (-90, 28, 20, 2)):
            with s.at(0, y, 0, t):
                for i in range(m):
                    q = L / m; x = -L / 2 + q * (i + .5); s.raw(sci(n, 2, 0, (x, 0, o - .9), (q / 10, 1, 1), outside=True))
                    if y: s.faces([[(x - q / 2 + .5, 3.8, o - .9), (x + q / 2 - .5, 3.8, o - .9), (x + q / 2 - .5, 8, o - .9), (x - q / 2 + .5, 8, o - .9)]], "@Window" if (i + int(t)) % 3 else "GlassDeep")
    lip(s, 40, 28, 19.6, 0, 0, 1.2, .3, "NovaEdge", 2); s.raw(sci("Bld_Landing_Platform_01", 1.7, 0, (-6, 20.6, 0), (1, .5, 1), c60a8c8="NovaLight")); s.raw(sci("Prop_AirVent_Large_01", 2, 0, (14, 20.6, 4))); s.raw(sci("Prop_Satellite_Stand_01", 2, 40, (14, 20.6, -6)))
@model("NovaLift", 10, kind="kiosk")
def _(s): s.raw(sci("Bld_Lift_01", 1.7, 0, (0, 0, 0), outside=True)); s.box(-3.2, 6.1, -3.2, 3.2, 6.6, 3.2, "NovaEdge", .1); s.box(-1.8, 4.7, 2.9, 1.8, 5.5, 3.1, "@Charge", 0)

# --- ring decks, track and train --------------------------------------------------------------------------------------------
def ringdeck(s, h, r, green=True):
    p = skin(s.rng); s.lathe(0, 0, [(6.4, 0), (4.6, 5), (3.8, h - 12), (6, h - 6)], 8, p, .39); s.lathe(0, 0, [(6, h - 6), (r * .8, h - 2.6), (r, h - 1), (r, h + 1.6)], 16, lambda n, c: "NovaDeep" if n.y < -.3 else pick(s.rng, "NovaBody", "NovaLight")); s.lathe(0, 0, [(r + .15, h - .5), (r + .15, h + .1)], 16, "@Charge", cap=(False, False))
    s.lathe(0, 0, [(r - .1, h + 1.6), (r - 1.4, h + 1.6)], 16, "NovaEdge", cap=(False, False)); s.lathe(0, 0, [(r - 1.4, h + 1.6), (r - 1.4, h + 1)], 16, "NovaEdge", cap=(False, False)); s.cyl(0, 0, h + .6, h + 1, r - 1.3, r - 1.3, 16, "NovaLight")
    s.lathe(0, 0, [(r * .56, h + 1), (r * .56, h + 1.8)], 12, "NovaBody", cap=(False, False)); s.lathe(0, 0, [(r * .54, h + 1.8), (r * .54, h + 4.6)], 12, lights(s.rng, .8, "@Window", "GlassDeep"), cap=(False, False)); s.lathe(0, 0, [(r * .64, h + 4.6), (r * .6, h + 5.8), (r * .2, h + 6.4)], 12, p)
    for i in range(8): a = i * tau / 8 + .39; s.faces([[(math.cos(a - .1) * 4.9, 8, math.sin(a - .1) * 4.9), (math.cos(a + .1) * 4.9, 8, math.sin(a + .1) * 4.9), (math.cos(a + .1) * 4.6, h - 14, math.sin(a + .1) * 4.6), (math.cos(a - .1) * 4.6, h - 14, math.sin(a - .1) * 4.6)]], "@Charge", (math.cos(a), 0, math.sin(a))) if i % 4 == 0 else None
    if green:
        q = leaves(s.rng)
        for i in range(14):
            if i % 5: a = i * tau / 14; s.blob(math.cos(a) * (r - 3.4), h + 1.8, math.sin(a) * (r - 3.4), 1.8, 1.4, 1.8, q)
model("RingHigh", 11, kind="pier")(lambda s: ringdeck(s, 66, 17))
model("RingMid", 12, kind="pier")(lambda s: ringdeck(s, 44, 14))
model("RingLow", 13, kind="pier")(lambda s: ringdeck(s, 26, 11))
@model("MonoSpan", 14, kind="track")
def _(s):
    # 20 long along z, deck at y = 0
    L = 10.4; p = lambda n, c: "NovaDeep" if n.y < -.3 else "NovaLight" if n.y > .5 else "NovaBody"; s.loft([[(-5, 0, z), (5, 0, z), (5.4, -1.8, z), (3, -4.6, z), (-3, -4.6, z), (-5.4, -1.8, z)] for z in (-L, L)], p)
    for k in (-1, 1): s.box(k * 5 - .35, 0, -L, k * 5 + .35, 1.3, L, "NovaEdge", 0); s.faces([[(k * 5.38, -1.2, -L), (k * 5.38, -1.2, L), (k * 5.38, .2, L), (k * 5.38, .2, -L)]], "@Charge", (k, 0, 0))
    s.box(-1, 0, -L, 1, .8, L, "NovaDeep", 0); s.faces([[(-1.4, -4.7, -3), (1.4, -4.7, -3), (1.4, -4.7, 3), (-1.4, -4.7, 3)]], "@Window", (0, -1, 0))
def monopier(s, h):
    p = skin(s.rng); s.box(-5.4, 0, -4.4, 5.4, 2, 4.4, "NovaDeep", .3); s.loft([[(-w, y, -d), (w, y, -d), (w, y, d), (-w, y, d)] for y, w, d in ((2, 4.2, 3.4), (h - 16, 3.6, 3), (h - 9, 5, 3.6), (h - 5, 7.6, 4), (h - 4.4, 7.6, 4))], p)
    for k in (-1, 1): s.faces([[(-1, 5, k * 3.6), (1, 5, k * 3.6), (.9, h - 18, k * 3.3), (-.9, h - 18, k * 3.3)]], "@Charge", (0, 0, k)); s.faces([[(-3.4, h - 8.4, k * 3.9), (3.4, h - 8.4, k * 3.9), (4.6, h - 5.8, k * 4.1), (-4.6, h - 5.8, k * 4.1)]], "@Window", (0, 0, k)); s.faces([[(k * 4.35, 2.6, -2), (k * 4.35, 2.6, 2), (k * 4.2, 9, 1.8), (k * 4.2, 9, -1.8)]], "@Window", (k, 0, 0))
model("MonoPierHigh", 15, kind="pier")(lambda s: monopier(s, 60)); model("MonoPierLow", 16, kind="pier")(lambda s: monopier(s, 32))
def mono(s, head):
    L = 9; prof = [(-1.9, .6), (1.9, .6), (2.5, 1.6), (2.4, 3.6), (1.7, 5), (-1.7, 5), (-2.4, 3.6), (-2.5, 1.6)]; p = lambda n, c: "PavementLight" if n.y > -.2 else "NovaBody"
    ring = lambda z, k=1, dy=0: [(x * k, .6 + (y - .6) * k + dy, z) for x, y in prof]
    s.loft([ring(-L), ring(L)] if not head else [ring(-L), ring(L - 5), ring(L - 1.4, .86), ring(L + 1.4, .4, .3)], p)
    for k in (-1, 1):
        for i in range(5 if head else 6): z = -L + 1.5 + i * 3; s.faces([[(k * 2.5, 2.2, z - 1.2), (k * 2.5, 2.2, z + 1.2), (k * 2.36, 3.9, z + 1.2), (k * 2.36, 3.9, z - 1.2)]], "GlassSky" if i % 3 else "@Ice", (k, 0, 0)) if not head or i < 4 else None
        s.faces([[(k * 2.56, 1.3, -L), (k * 2.56, 1.3, L - (5 if head else 0)), (k * 2.56, 1.65, L - (5 if head else 0)), (k * 2.56, 1.65, -L)]], "@Charge", (k, 0, 0))
    if head: s.faces([[(-1.5, 3.1, L + .1), (1.5, 3.1, L + .1), (1.5, 4.5, L - 1.7), (-1.5, 4.5, L - 1.7)]], "GlassDeep", (0, .5, 1)); s.box(-1, 1.2, L + 1.1, 1, 1.5, L + 1.6, "@Window", 0)
model("MonoHead", 17)(lambda s: mono(s, True)); model("MonoCar", 18)(lambda s: mono(s, False))
# --- plaza furniture ------------------------------------------------------------------------------------------------------------
@model("NovaPlanter", 20, kind="planter")
def _(s):
    p = skin(s.rng); s.loft([[(-8, 0, -2.4), (8, 0, -2.4), (8, 0, 2.6), (-8, 0, 2.6)], [(-7.2, 2.1, -2.2), (7.2, 2.1, -2.2), (7.2, 2.1, 2.1), (-7.2, 2.1, 2.1)]], p); s.box(-7.5, 2.1, -2.5, 7.5, 2.6, 2.4, "NovaEdge", .08); s.box(-7, 2.5, -2, 7, 2.75, 2, "Canopy", 0)
    s.faces([[(-5.6, .7, 2.55), (-1, .7, 2.55), (-1.3, 1.4, 2.42), (-5.3, 1.4, 2.42)], [(1, .7, 2.55), (5.6, .7, 2.55), (5.3, 1.4, 2.42), (1.3, 1.4, 2.42)]], "@Window"); shrubs(s, -6.4, -.6, 6.4, -.6, 2.6, 8, 1); shrubs(s, -5, 1.2, 5, 1.2, 2.5, 6, .7)
def agave(name, seed, deep, light, size, n=13):
    @model(name, seed)
    def _(s):
        for i in range(n):
            a = i * 2.4 + s.rng.uniform(-.1, .1); t = i / n; L = size * lp_(1, .62, t); e = lp_(.28, 1.24, t); w = size * .17; d = (math.cos(a), math.sin(a)); q = lambda r, y, o=0: (d[0] * r - d[1] * o, y, d[1] * r + d[0] * o)
            m, tip = L * .5, L; ym, yt = math.sin(e) * m, math.sin(e) * tip; rm, rt = math.cos(e) * m, math.cos(e) * tip
            for k in (-1, 1): s.sheet([[q(.05, .05), q(rm, ym - .05), q(rt, yt), q(rm, ym + .12, k * w)], [q(rm, ym + .12, k * w), q(rt, yt), q(rm, ym - .05), q(.05, .05)]], light if k > 0 else deep)
agave("AgaveViolet", 21, "Bloom", "Lab", 2.6); agave("AgaveGreen", 22, "Leaf", "LeafSun", 2, 11)
@model("Bollard", 23)
def _(s): s.box(-1.2, 0, -1.2, 1.2, .8, 1.2, "NovaDeep", .06); s.box(-1.3, 1.9, -1.3, 1.3, 2.6, 1.3, "NovaLight", .1, "NovaEdge"); s.box(-1.1, .8, -1.1, 1.1, 1.9, 1.1, "@Window", 0); [s.box(x - .16, .8, z - .16, x + .16, 1.9, z + .16, "NovaDeep", 0) for x in (-1.1, 1.1) for z in (-1.1, 1.1)]
@model("NovaBench", 24)
def _(s): s.raw(sci("Prop_CornerSeat_01", 1.1, 0, flat=5, cd8ccc0="PavementDeep"))
@model("NovaPot", 25)
def _(s): s.raw(sci("Prop_Plant_Vase_02", 1.7))
@model("NovaMast", 26)
def _(s): s.box(-.6, 0, -.6, .6, .7, .6, "NovaDeep", .08); s.box(-.22, .7, -.22, .22, 8.4, .22, "NovaLight", 0); s.box(-.3, 8.2, -.3, .3, 8.6, 3, "NovaLight", .06); s.box(-.2, 8.02, .8, .2, 8.2, 2.9, "@Window", 0); s.box(-.26, 2, -.26, .26, 5, .26, "@Charge", 0)
@model("Guard", 27)
def _(s): s.loft([[(x, 0, -.9), (x, 0, .9), (x, 1.5, .5), (x, 1.5, -.5)] for x in (-5, 5)], skin(s.rng)); [s.faces([[(-4.6, .5, k * .78), (4.6, .5, k * .78), (4.6, .8, k * .7), (-4.6, .8, k * .7)]], "@Charge", (0, 0, k)) for k in (-1, 1)]
@model("NovaPort", 28)
def _(s): s.raw(sci("Prop_EnergyPort_01", 2.2))
@model("MapTable", 29)
def _(s): s.raw(sci("Prop_MapTable_01", 1.4))
@model("Drone", 30)
def _(s): s.raw(sci("Veh_Drone_Repair_01", 1.1, 0, flat=14, outside=True, c486c90="Ceramic", cf0a848="@Charge"))
@model("NovaPod", 31)
def _(s): s.raw(sci("Veh_EscapePod_Large_01", 1.35, 0, (0, .7, 0), flat=8, outside=True, c487890="PavementDeep", ca86c3c="@Window")); s.box(-1.1, .5, -1.5, 1.1, .62, 1.5, "@Charge", 0)
@model("ExitPad", 32, kind="pad")
def _(s): s.raw(sci("Bld_Landing_Platform_01", 3.3, 0, (0, 0, 0), (1, .1, 1), ce4903c="Safe", c00fcd8="Safe")); [s.faces([[(-7 + o, 1.12, 3), (-3.6 + o, 1.12, 3), (o - .1, 1.12, -3), (-3.5 + o, 1.12, -3)], [(o - .1, 1.12, -3), (o + 3.4, 1.12, 3), (o + 6.8, 1.12, 3), (o + 3.3, 1.12, -3)]], "Safe", (0, 1, 0)) for o in (0,)]
def ad(name, seed, w, h, board, ink):
    @model(name, seed, kind="ad")
    def _(s):
        s.box(-w / 2 - .4, 0, -.5, w / 2 + .4, h + .8, .5, "NovaDeep", .1); r = s.rng
        for k in (0, 180):
            with s.at(turn=k): s.faces([[(-w / 2, .4, .56), (w / 2, .4, .56), (w / 2, h + .4, .56), (-w / 2, h + .4, .56)]], board); s.faces([[(0, h * .78, .62), (w * .3, h * .5, .62), (0, h * .22, .62), (-w * .3, h * .5, .62)]], ink); s.faces([[(-w * .4, h * .1, .62), (w * .4, h * .1, .62), (w * .4, h * .15, .62), (-w * .4, h * .15, .62)]], ink)
ad("AdTall", 33, 7, 13, "Twilight", "@Ice"); ad("AdWide", 34, 14, 7.5, "LilacDeep", "@Window")
@model("CloudDusk", 35)
def _(s):
    def p(n, c, r): return pick(r, "Rose", "Lilac", "LilacLight") if n.y > .1 else pick(r, "Lilac", "LilacDeep")
    s.raw(kit("City", "Gen_Env_Cloud_01", {"*": p, "#ffffff": p, "#242424": p}, 1, stretch=(1, 1.25, 1.2), flat=0))
for a in (("NovaFarA", "07", 150, 81, "FarDusk", "NovaBody", ("NovaBody", "NovaBody", "FarDuskLight", "Window"), 2.6, 6), ("NovaFarB", "09", 112, 82, "FarDuskLight", "FarDusk", ("FarDusk", "FarDusk", "Window", "FarDusk"), 2.6), ("NovaFarC", "10", 176, 83, "FarDusk", "NovaBody", ("NovaBody", "NovaBody", "NovaBody", "Window"), 5, 4), ("NovaFarD", "05", 84, 84, "FarDuskLight", "FarDusk", ("FarDusk", "Window", "FarDusk", "FarDusk"), 3)): far(model, *a)
S.export()
for f in S.flags:
    if f.startswith("--sheet="): S.sheet(f[8:], 7)
