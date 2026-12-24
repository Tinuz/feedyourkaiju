# Shared modelling tools for the attack worlds (Blender, headless).
# Kit models are the base: kit() reads the colour of every face from the kit's own atlas and maps it to the
# nearest anchor in a small table of ArtTokens. What the kits lack is modelled with the same Shape helpers.
# Axes are Roblox axes: x east, y up, z south, front of a model = +z. One unit = one stud = about one metre.
import bpy, bmesh, sys, os, json, math, random, hashlib
from contextlib import contextmanager
from mathutils import Vector, Matrix
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "facility-art"))
import lowpoly as lp
from lowpoly import COLORS as C, INDEX, mix, to_blender, to_roblox

ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
KITS = os.environ.get("KITS", os.path.abspath(os.path.join(ROOT, "..", "..", "kits")))
CSV = os.path.join(ROOT, "design", "Feed-Your-Kaiju-Art-Kit", "palette.csv")
OUT = os.path.join(ROOT, "assets", "upload", "worlds")
pi, tau = math.pi, math.tau

# --- palette -----------------------------------------------------------------
def palette():
    lp.load_palette(CSV)
    black, white = (0, 0, 0), (255, 255, 255)
    # The dark blue tokens lean further to blue once Studio lights them; a touch of Clay brings them back.
    for name, k in {"Hull": .13, "Basalt": .15, "BasaltLight": .12, "BasaltDeep": .12, "Steel": .1, "HullLight": .13}.items():
        C[name] = mix(C[name], C["Clay"], k)
    extra = {
        "LeafSun": mix(C["Leaf"], C["Sunleaf"], .72), "Grass": mix(C["Leaf"], C["Sunleaf"], .3), "GrassLight": mix(C["Leaf"], C["Sunleaf"], .45), "GrassDeep": mix(C["Leaf"], C["Canopy"], .14),
        "Stone": mix(C["Shelf"], C["Sand"], .38), "StoneLight": mix(C["Rim"], C["Sand"], .5), "StoneDeep": mix(C["Shelf"], C["Clay"], .22),
        "RockBody": mix(C["Basalt"], C["Clay"], .19), "RockLight": mix(C["Steel"], C["Clay"], .2), "RockDeep": mix(C["Basalt"], black, .3), "RockSun": mix(C["Shelf"], C["Sand"], .16),
        "BarnDeep": mix(C["Barn"], black, .2), "BarnLight": mix(C["Barn"], C["Peach"], .3), "BarnDark": mix(C["Barn"], black, .42),
        "ClayLight": mix(C["Clay"], C["Sand"], .4), "ClayDeep": mix(C["Clay"], black, .18), "Dirt": mix(C["Clay"], C["Sand"], .26),
        "Timber": mix(C["Clay"], C["Porch"], .25), "TimberDeep": mix(C["Clay"], black, .32), "TimberGrey": mix(C["Clay"], C["Rim"], .5),
        "WheatDeep": mix(C["Wheat"], C["Clay"], .4), "WheatLight": mix(C["Wheat"], C["Porch"], .4),
        "PorchShade": mix(C["Porch"], C["Clay"], .16), "SageDeep": mix(C["Sage"], C["Hull"], .3), "SageLight": mix(C["Sage"], C["Porch"], .4),
        "WallBlue": mix(C["Steel"], C["Sky"], .4), "WallBlueDeep": mix(C["Steel"], C["Sky"], .2), "WallCream": mix(C["Porch"], C["Wheat"], .28), "WallYellow": mix(C["Porch"], C["Wheat"], .62),
        "Slate": mix(C["Steel"], C["Dusk"], .3), "SlateDeep": mix(C["Hull"], C["Dusk"], .35), "SlateLight": mix(C["Steel"], C["Rim"], .3),
        "Asphalt": mix(C["Hull"], C["Steel"], .55), "AsphaltLight": mix(C["Hull"], C["Steel"], .72), "AsphaltDeep": mix(C["Hull"], C["Steel"], .38),
        "Pavement": mix(C["Ceramic"], C["Rim"], .38), "PavementDeep": mix(C["Ceramic"], C["Rim"], .62), "PavementLight": mix(C["Ceramic"], C["Rim"], .16), "Curb": mix(C["Ceramic"], C["Rim"], .25),
        "Glass": mix(C["Ocean"], C["Hull"], .45), "GlassSky": mix(C["River"], C["Sky"], .45), "GlassPale": mix(C["Sky"], C["Foam"], .4), "GlassDeep": mix(C["Hull"], C["Ocean"], .3),
        "BrickDeep": mix(C["Brick"], black, .18), "BrickLight": mix(C["Brick"], C["Peach"], .25), "BrickDark": mix(C["Brick"], C["Hull"], .45), "BrickBrown": mix(C["Brick"], C["Clay"], .45),
        "BridgeDeep": mix(C["Bridge"], black, .2), "BridgeLight": mix(C["Bridge"], C["Peach"], .4), "RailDeep": mix(C["Rail"], C["Clay"], .4),
        "PeachLight": mix(C["Peach"], C["Ceramic"], .5), "PeachPale": mix(C["Peach"], C["Ceramic"], .75), "PeachDeep": mix(C["Peach"], C["Barn"], .3), "MintLight": mix(C["Mint"], C["Ceramic"], .5), "MintDeep": mix(C["Mint"], C["River"], .4),
        "LilacLight": mix(C["Lilac"], C["Ceramic"], .5), "LilacDeep": mix(C["Lilac"], C["Dusk"], .28), "Rose": mix(C["Bloom"], C["Peach"], .5),
        "OceanLight": mix(C["Ocean"], C["River"], .45), "RiverLight": mix(C["River"], C["Sky"], .4), "RiverDeep": mix(C["River"], C["Ocean"], .5),
        "Tire": mix(C["Ink"], C["Clay"], .1), "Chrome": mix(C["Rim"], C["Paper"], .4), "White": C["Paper"], "Skin": mix(C["Clay"], C["Porch"], .45), "SkinDeep": mix(C["Clay"], black, .38), "Hair": mix(C["Clay"], black, .68),
        "NovaBody": mix(C["Hull"], C["Twilight"], .3), "NovaDeep": mix(C["Hull"], C["Dusk"], .5), "NovaLight": mix(C["Steel"], C["Twilight"], .42), "NovaEdge": mix(C["Rim"], C["Twilight"], .42), "NovaFloor": mix(C["Steel"], C["Twilight"], .35), "NovaFloorLight": mix(C["Rim"], C["Twilight"], .4), "NovaFloorDeep": mix(C["Hull"], C["Twilight"], .45),
        "FarBlue": mix(C["Haze"], C["Steel"], .35), "FarBlueDeep": mix(C["Haze"], C["Steel"], .6), "FarBlueLight": mix(C["Haze"], C["Paper"], .3), "FarWarm": mix(C["Haze"], C["Peach"], .3), "FarGreen": mix(C["Leaf"], C["Haze"], .42), "FarGreenDeep": mix(C["Canopy"], C["Haze"], .42),
        "FarDusk": mix(C["Dusk"], C["Twilight"], .5), "FarDuskLight": mix(C["Dusk"], C["Twilight"], .85), "Cloud": mix(C["Paper"], C["Ceramic"], .3), "CloudShade": mix(C["Haze"], C["Lilac"], .3),
        "SteelGreen": mix(C["Canopy"], C["Steel"], .5), "SteelGreenDeep": mix(C["Canopy"], C["Hull"], .55), "SteelGreenLight": mix(C["Canopy"], C["Rim"], .5),
    }
    # Tones that start with @ become separate meshes: Neon in Studio, emission in the preview.
    for name in ("Window", "Charge", "Build", "Ice"):
        extra["@" + name] = C[name]
    # Only add at the end of this list: the place in the palette texture must stay the same for every set.
    extra.update({
        "SlateMid": mix(C["Steel"], C["Dusk"], .44), "SlateSoft": mix(C["Steel"], C["Dusk"], .2), "BarnMid": mix(C["Barn"], (0, 0, 0), .1), "BarnSoft": mix(C["Barn"], C["Peach"], .14), "StonePale": mix(C["Rim"], C["Sand"], .42), "StoneWarm": mix(C["Rim"], C["Sand"], .58), "DirtLight": mix(C["Clay"], C["Sand"], .36), "DirtDeep": mix(C["Clay"], C["Sand"], .14), "GrassMid": mix(C["Leaf"], C["Sunleaf"], .17),
        "Asphalt2": mix(C["Hull"], C["Steel"], .61), "Pavement2": mix(C["Ceramic"], C["Rim"], .44), "Pavement3": mix(C["Ceramic"], C["Rim"], .32),
        "NovaFloor2": mix(mix(C["Steel"], C["Twilight"], .35), mix(C["Rim"], C["Twilight"], .4), .22), "NovaFloor3": mix(mix(C["Steel"], C["Twilight"], .35), C["Hull"], .16),
    })
    for name, v in extra.items():
        INDEX[name] = len(C) if name not in C else INDEX[name]
        C[name] = v
    os.makedirs(OUT, exist_ok=True)
    return lp.palette_material(lp.palette_image(os.path.join(OUT, "worlds-palette.png")))

def glow_material(name):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    n = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    rgb = [(c / 255) ** 2.2 for c in C[name[1:]]] + [1]
    n.inputs["Base Color"].default_value = rgb
    n.inputs["Emission Color"].default_value = rgb
    n.inputs["Emission Strength"].default_value = 1.0
    return m

# --- colour rules --------------------------------------------------------------
def pick(rng, *names): return names[rng.randrange(len(names))]

def tones(*names, seed=3):
    """A quiet mix: every face gets one of the given shades."""
    rng = random.Random(seed)
    return lambda n, c: names[rng.randrange(len(names))]

def leaves(rng, sun="LeafSun", light="LeafLight", mid="Leaf", deep="LeafDeep", dark="Canopy"):
    def paint(n, c):
        if n.y > .62: return pick(rng, sun, sun, light)
        if n.y > .18: return pick(rng, light, "LeafSoft" if mid == "Leaf" else mid, light)
        if n.y > -.3: return pick(rng, mid, mid, deep)
        return pick(rng, deep, dark)
    return paint

def rock(rng, top=("RockSun", "RockSun", "Stone"), side=("RockBody", "RockLight", "RockLight", "RockBody")):
    def paint(n, c):
        if n.y > .62: return pick(rng, *top)
        if n.y > .25: return pick(rng, "RockLight", "RockSun")
        return pick(rng, *side)
    return paint

# --- shapes ----------------------------------------------------------------------
class Art(lp.Shape):
    """Shape with a transform stack and building parts. Wall parts are written on the plane z = 0, facing +z."""
    def __init__(self, name, seed=1):
        super().__init__(name, seed)
        self.stack = [Matrix.Identity(4)]

    @contextmanager
    def at(self, x=0, y=0, z=0, turn=0, scale=1, tilt=0):
        """turn is in degrees around y, like CFrame.Angles(0, turn, 0); tilt is around x."""
        m = Matrix.Translation(to_blender((x, y, z))) @ Matrix.Rotation(math.radians(turn), 4, "Z") @ Matrix.Rotation(math.radians(tilt), 4, "X") @ Matrix.Scale(scale, 4)
        self.stack.append(self.stack[-1] @ m)
        try: yield self
        finally: self.stack.pop()

    def add(self, part, color, fix=True):
        if len(self.stack) > 1:
            part.transform(self.stack[-1])
        return super().add(part, color, fix)

    def blade(self, *a, **k):
        n = len(self.bm.verts)
        super().blade(*a, **k)
        self.bm.verts.ensure_lookup_table()
        for i in range(n, len(self.bm.verts)):
            self.bm.verts[i].co = self.stack[-1] @ self.bm.verts[i].co
        return self

    def raw(self, part):
        """Adds a mesh whose faces already carry their tone (see kit)."""
        part.transform(self.stack[-1])
        me = bpy.data.meshes.new("tmp")
        part.to_mesh(me); part.free()
        self.bm.from_mesh(me)
        bpy.data.meshes.remove(me)
        return self

    # flat faces with a known outward direction
    def faces(self, quads, color, out=(0, 0, 1)):
        part = bmesh.new()
        o = to_blender(out)
        for q in quads:
            f = part.faces.new([part.verts.new(to_blender(p)) for p in q])
            f.normal_update()
            if f.normal.dot(o) < 0: f.normal_flip()
        return self.add(part, color, fix=False)

    def wall(self, w, h, color, cw=4, ch=1.2, x=0, y=0, z=0, brick=False):
        """A wall in courses. Neighbouring stones or boards differ a little, so a large plane keeps scale."""
        rows = max(1, round(h / ch)); quads = []
        for r in range(rows):
            y1, y2 = y + h * r / rows, y + h * (r + 1) / rows
            cols = max(1, round(w / cw)) if cw else 1
            cuts = [i / cols for i in range(cols + 1)]
            if brick and r % 2 and cols > 1: cuts = [0] + [(i + .5) / cols for i in range(cols)] + [1]
            for a, b in zip(cuts, cuts[1:]):
                quads.append([(x + w * (a - .5), y1, z), (x + w * (b - .5), y1, z), (x + w * (b - .5), y2, z), (x + w * (a - .5), y2, z)])
        return self.faces(quads, color)

    def boards(self, w, h, color, bw=1, x=0, y=0, z=0):
        n = max(1, round(w / bw))
        return self.faces([[(x + w * (i / n - .5), y, z), (x + w * ((i + 1) / n - .5), y, z), (x + w * ((i + 1) / n - .5), y + h, z), (x + w * (i / n - .5), y + h, z)] for i in range(n)], color)

    def panel(self, x1, y1, x2, y2, d, color, edge=None, z=0):
        """A box on a wall without its hidden back."""
        self.faces([[(x1, y1, z + d), (x2, y1, z + d), (x2, y2, z + d), (x1, y2, z + d)]], color)
        e = edge or color
        self.faces([[(x1, y2, z), (x2, y2, z), (x2, y2, z + d), (x1, y2, z + d)]], e, (0, 1, 0))
        self.faces([[(x1, y1, z), (x2, y1, z), (x2, y1, z + d), (x1, y1, z + d)]], color, (0, -1, 0))
        self.faces([[(x1, y1, z), (x1, y1, z + d), (x1, y2, z + d), (x1, y2, z)]], color, (-1, 0, 0))
        self.faces([[(x2, y1, z), (x2, y1, z + d), (x2, y2, z + d), (x2, y2, z)]], color, (1, 0, 0))
        return self

    def window(self, x, y, w, h, glass="Glass", frame="Porch", sill="Porch", shutter=None, bars=1, z=0, d=.16):
        """x is the middle, y the lower edge of the glass."""
        f = min(.22, w * .14)
        if frame: self.panel(x - w / 2 - f, y - f, x + w / 2 + f, y + h + f, d, frame, z=z)
        self.faces([[(x - w / 2, y, z + d + .05), (x + w / 2, y, z + d + .05), (x + w / 2, y + h, z + d + .05), (x - w / 2, y + h, z + d + .05)]], glass)
        if bars and frame:
            t = .06
            self.faces([[(x - t, y, z + d + .1), (x + t, y, z + d + .1), (x + t, y + h, z + d + .1), (x - t, y + h, z + d + .1)], [(x - w / 2, y + h * .5 - t, z + d + .1), (x + w / 2, y + h * .5 - t, z + d + .1), (x + w / 2, y + h * .5 + t, z + d + .1), (x - w / 2, y + h * .5 + t, z + d + .1)]], frame)
        elif not glass.startswith("@"):
            self.faces([[(x - w * .42, y + h * .55, z + d + .1), (x - w * .2, y + h * .55, z + d + .1), (x + w * .18, y + h * .94, z + d + .1), (x - w * .06, y + h * .94, z + d + .1)]], "GlassSky" if glass == "Glass" else glass)
        if sill: self.panel(x - w / 2 - .34, y - f - .2, x + w / 2 + .34, y - f + .06, .4, sill, z=z)
        if shutter:
            sw = w * .42
            for k in (-1, 1):
                a = x + k * (w / 2 + f + sw / 2)
                self.panel(a - sw / 2, y - .1, a + sw / 2, y + h + .1, .12, shutter, z=z)
        return self

    def door(self, x, w=1.3, h=2.5, color="Barn", frame="Porch", y=0, light="Window", z=0):
        self.panel(x - w / 2 - .25, y, x + w / 2 + .25, y + h + .28, .2, frame, z=z)
        self.faces([[(x - w / 2, y, z + .26), (x + w / 2, y, z + .26), (x + w / 2, y + h, z + .26), (x - w / 2, y + h, z + .26)]], color)
        if light: self.faces([[(x - w * .3, y + h * .62, z + .32), (x + w * .3, y + h * .62, z + .32), (x + w * .3, y + h * .9, z + .32), (x - w * .3, y + h * .9, z + .32)]], light)
        return self

    def gable(self, w, d, y, rise, color, over=.7, thick=.35, trim="Porch", rows=5, cols=5, ends=None, board=1.1):
        """Roof with the ridge along x over a w x d plan. ends = colour of the triangular walls."""
        W, D = w / 2 + over, d / 2 + over
        k = rise / (d / 2)
        ye = y - over * k
        for s in (-1, 1):
            quads = []
            for r in range(rows):
                a, b = r / rows, (r + 1) / rows
                off = .5 if r % 2 else 0
                cuts = [0] + [(i + off) / cols for i in range(0 if off else 1, cols)] + [1]
                step = .12
                for p, q in zip(cuts, cuts[1:]):
                    x1, x2 = -W + 2 * W * p, -W + 2 * W * q
                    lift = thick
                    quads.append([(x1, ye + (rise + over * k) * a + lift + step, s * D * (1 - a)), (x2, ye + (rise + over * k) * a + lift + step, s * D * (1 - a)), (x2, ye + (rise + over * k) * b + lift, s * D * (1 - b)), (x1, ye + (rise + over * k) * b + lift, s * D * (1 - b))])
            self.faces(quads, color, (0, 1, s * .4))
            self.faces([[(-W, ye, s * D), (W, ye, s * D), (W, ye + thick + .12, s * D), (-W, ye + thick + .12, s * D)]], trim, (0, 0, s))
            self.faces([[(-W, ye, s * D), (W, ye, s * D), (W, y + rise, 0), (-W, y + rise, 0)]], trim, (0, -1, 0))
            for e in (-1, 1):
                self.faces([[(e * W, ye - .15, s * D), (e * W, ye + thick + .12, s * D), (e * W, y + rise + thick + .12, 0), (e * W, y + rise - .15, 0)]], trim, (e, 0, 0))
        self.box(-W, y + rise + thick - .1, -.22, W, y + rise + thick + .22, .22, trim if trim != "Porch" else color, bevel=0)
        if ends:
            for e in (-1, 1):
                n = max(2, round(d / board)); quads = []
                for i in range(n):
                    z1, z2 = -d / 2 + d * i / n, -d / 2 + d * (i + 1) / n
                    h1, h2 = rise * (1 - abs(z1) / (d / 2)), rise * (1 - abs(z2) / (d / 2))
                    q = [(e * w / 2, y, z1), (e * w / 2, y, z2)]
                    if h2 > .01: q.append((e * w / 2, y + h2, z2))
                    if h1 > .01: q.append((e * w / 2, y + h1, z1))
                    if len(q) > 2: quads.append(q)
                self.faces(quads, ends, (e, 0, 0))
        return self

    def hip(self, w, d, y, rise, color, over=.6, top=(.12, .12), trim=None, thick=.3):
        W, D = w / 2 + over, d / 2 + over
        if trim: self.box(-W, y - .05, -D, W, y + thick, D, trim, bevel=0)
        b = y + (thick if trim else 0)
        return self.loft([[(-W, b, -D), (W, b, -D), (W, b, D), (-W, b, D)], [(-W * top[0], y + rise, -D * top[1]), (W * top[0], y + rise, -D * top[1]), (W * top[0], y + rise, D * top[1]), (-W * top[0], y + rise, D * top[1])]], color)

    def awning(self, x, y, w, d, drop, a="Porch", b="Barn", n=None, z=0):
        n = n or max(3, round(w / .9)); lo = y - drop
        for i in range(n):
            x1, x2 = x - w / 2 + w * i / n, x - w / 2 + w * (i + 1) / n
            t = b if i % 2 == 0 else a
            self.faces([[(x1, y, z), (x2, y, z), (x2, lo, z + d), (x1, lo, z + d)]], t, (0, 1, .5))
            self.faces([[(x1, lo - .45, z + d), (x2, lo - .45, z + d), (x2, lo, z + d), (x1, lo, z + d)]], t)
            self.faces([[(x1, y - .12, z), (x2, y - .12, z), (x2, lo - .12, z + d), (x1, lo - .12, z + d)]], t, (0, -1, 0))
        for e in (x - w / 2, x + w / 2):
            self.faces([[(e, y, z), (e, lo, z + d), (e, lo - .45, z + d), (e, y - .3, z)]], b, (1 if e > x else -1, 0, 0))
        return self

    def flowers(self, x, y, z, r, n, colors, leaf=True, size=.32):
        for i in range(n):
            a, q = self.rng.random() * tau, r * math.sqrt(self.rng.random())
            px, pz, s = x + math.cos(a) * q, z + math.sin(a) * q, size * self.rng.uniform(.8, 1.25)
            top = y + s * .6 + (r - q) * .25
            self.loft([[(px + math.cos(k * tau / 5) * s, top, pz + math.sin(k * tau / 5) * s) for k in range(5)], [(px + math.cos(k * tau / 5) * s * .3, top + s * .75, pz + math.sin(k * tau / 5) * s * .3) for k in range(5)]], pick(self.rng, *colors), cap=(False, True))
        return self

    def blob(self, x, y, z, rx, ry, rz, color, sub=1, jitter=.12):
        """Faceted ball: bushes, fruit, smoke."""
        part = bmesh.new()
        bmesh.ops.create_icosphere(part, subdivisions=sub, radius=1)
        for v in part.verts:
            k = 1 + self.rng.uniform(-jitter, jitter)
            v.co = to_blender((x + v.co.x * rx * k, y + v.co.z * ry * k, z + v.co.y * rz * k))
        return self.add(part, color)

    # --- finish: one mesh for the palette and one per glowing colour -------------------
    def done(self, mat, manifest):
        bm = self.bm
        for i in (0, 1):            # see the 2048 limit below: cut long sheets along the middle first
            q = [v.co[i] for v in bm.verts]
            if max(q) - min(q) > 2000: n = Vector((0, 0, 0)); n[i] = 1; bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=n * (max(q) + min(q)) / 2, plane_no=n)
        bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method="BEAUTY", ngon_method="BEAUTY")
        names = {INDEX[k]: k for k in C}
        groups = {}
        for f in bm.faces:
            if f.calc_area() < 1e-6: continue
            t = names[f[self.layer]]
            groups.setdefault(t if t.startswith("@") else "", []).append(f)
        # Roblox meshes stop at 2048 studs: larger sheets are cut in four.
        for g in list(groups):
            v = [w.co for f in groups[g] for w in f.verts]
            if max(max(c[i] for c in v) - min(c[i] for c in v) for i in (0, 1)) > 2000:
                mid = [(max(c[i] for c in v) + min(c[i] for c in v)) / 2 for i in (0, 1)]
                for f in groups.pop(g): c = f.calc_center_median(); groups.setdefault("%s#%d" % (g, 1 + (c.x > mid[0]) + 2 * (c.y > mid[1])), []).append(f)
        parts, objs = [], []
        for g, faces in sorted(groups.items()):
            g, _, cut = g.partition("#"); name = self.name + ("_Glow" + g[1:] if g else "") + ("_Q" + cut if cut else "")
            verts, polys, uvs, seen = [], [], [], {}
            for f in faces:
                i = f[self.layer]; step = 1 / lp.GRID
                u, v = (i % lp.GRID + .5) * step, (i // lp.GRID + .5) * step
                row = []
                for l, (a, b) in zip(f.loops, ((-.06, -.06), (.06, -.06), (0, .06))):
                    k = l.vert.index if l.vert.index >= 0 else id(l.vert)
                    key = tuple(round(c, 4) for c in l.vert.co)
                    if key not in seen: seen[key] = len(verts); verts.append(l.vert.co.copy())
                    row.append(seen[key]); uvs.append((u + a * step, v + b * step))
                if len(set(row)) < 3: del uvs[-3:]; continue
                polys.append(row)
            lo = Vector([min(v[i] for v in verts) for i in range(3)]); hi = Vector([max(v[i] for v in verts) for i in range(3)])
            c = (lo + hi) / 2
            me = bpy.data.meshes.new(name)
            me.from_pydata([v - c for v in verts], [], polys)
            layer = me.uv_layers.new(name="UVMap")
            for k, uv in enumerate(uvs): layer.data[k].uv = uv
            me.materials.append(glow_material(g) if g else mat)
            me.update()
            o = bpy.data.objects.new(name, me)
            bpy.context.collection.objects.link(o)
            s, m = hi - lo, to_roblox(c)
            parts.append({"mesh": name, "glow": g[1:] or None, "size": [round(s.x, 3), round(s.z, 3), round(s.y, 3)], "center": [round(m.x, 3), round(m.y, 3), round(m.z, 3)], "tris": len(me.polygons)})
            objs.append(o)
        bm.free()
        manifest[self.name] = {"parts": parts}
        return objs

# --- kit models ------------------------------------------------------------------------
TEX = {
    "War": "War/Source Files/Textures/PolygonWar_Texture_01_A.png", "City": "City/Textures/Alts/Generic_01_A.png",
    "Pirates": "Pirates/Textures/PolygonPirates_01_A.png", "Military": "Military/Textures/PolygonMilitary_Texture_01_A.png",
    "SciFi_Space": "SciFi_Space/Textures/PolygonSciFiSpace_Texture_01_A.png", "NatureBiomes_TropicalJungle": None, "nature": None,
}
UNIT = {"War": 100, "Pirates": 100}
SOURCES = {}
_index, _tex = {}, {}

def kit_path(k, name):
    if k not in _index:
        d = _index[k] = {}
        for b, _, fs in os.walk(os.path.join(KITS, k)):
            for f in fs:
                if f.lower().endswith(".fbx") and not f.startswith("._"): d.setdefault(f[:-4].lower(), os.path.join(b, f))
    return _index[k].get(name.lower()) or _index[k]["sm_" + name.lower()]

def atlas(k):
    if k not in _tex:
        p = TEX.get(k)
        if p and not os.path.exists(os.path.join(KITS, p)):
            base = os.path.basename(p)
            p = next((os.path.join(b, f) for b, _, fs in os.walk(os.path.join(KITS, k)) for f in fs if f == base), None)
        if not p: _tex[k] = None
        else:
            im = bpy.data.images.load(os.path.join(KITS, p)); w, h = im.size
            _tex[k] = (np.array(im.pixels[:], dtype=np.float32).reshape(h, w, -1), w, h)
    return _tex[k]

def rgb(h): return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))

def kit(k, name, table, scale=1, turn=0, at=(0, 0, 0), stretch=(1, 1, 1), seed=5, flat=1.2, glass="Glass", keep=None, skip=None, by=None, outside=False):
    """One kit model as a bmesh in our axes, foot at y = 0, middle of the plan at 0.
    table: {"#rrggbb": token | (tokens...) | function(n, c, rng)} - each face takes the entry of the nearest source colour.
    flat: coplanar neighbours of one tone are merged (degrees), which removes painted-in dirt and saves triangles."""
    SOURCES.setdefault(name if name.startswith("SM_") else "SM_" + name, k)
    rng = random.Random(seed)
    before = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=kit_path(k, name))
    new = [o for o in bpy.data.objects if o not in before]
    bpy.context.view_layer.update()
    meshes = [o for o in new if o.type == "MESH" and not (skip and any(s in o.name for s in skip)) and not (keep and not any(s in o.name for s in keep))]
    first = [o for o in meshes if "LOD0" in o.name] or [o for o in meshes if "LOD" not in o.name] or meshes
    px = atlas(k)
    keys = [(rgb(h), t) for h, t in table.items() if h.startswith("#")]
    bm = bmesh.new(); tone = bm.faces.layers.int.new("tone")
    S = scale * UNIT.get(k, 1)
    pend = []
    for o in first:
        me = o.data
        uv = me.uv_layers.active.data if me.uv_layers else None
        mw = o.matrix_world
        vs = [bm.verts.new(mw @ v.co) for v in me.vertices]
        flip = mw.determinant() < 0
        for p in me.polygons:
            idx = list(p.vertices)
            if flip: idx.reverse()
            try: f = bm.faces.new([vs[i] for i in idx])
            except ValueError: continue
            slot = me.materials[p.material_index].name if me.materials and p.material_index < len(me.materials) and me.materials[p.material_index] else ""
            t = None
            if "glass" in slot.lower(): t = glass
            elif px and uv:
                u = sum(uv[l].uv[0] for l in p.loop_indices) / p.loop_total % 1; v = sum(uv[l].uv[1] for l in p.loop_indices) / p.loop_total % 1
                c = px[0][min(px[2] - 1, int(v * px[2])), min(px[1] - 1, int(u * px[1]))][:3] * 255
                t = min(keys, key=lambda e: sum((e[0][i] - c[i]) ** 2 for i in range(3)))[1]
            elif by: t = by
            else: t = table.get("*", "Stone")
            pend.append((f, t, slot))
        
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=.0002 if S > 10 else .004)
    lo = [min(v.co[i] for v in bm.verts) for i in range(3)]; hi = [max(v.co[i] for v in bm.verts) for i in range(3)]
    mx, my = (lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2
    c, n = math.cos(math.radians(turn)), math.sin(math.radians(turn))
    for v in bm.verts:
        x, y, z = (v.co.x - mx) * S * stretch[0], (v.co.z - lo[2]) * S * stretch[1], -(v.co.y - my) * S * stretch[2]
        v.co = to_blender((at[0] + x * c + z * n, at[1] + y, at[2] - x * n + z * c))
    bm.normal_update()
    H = (hi[2] - lo[2]) * S * stretch[1]
    for f, t, slot in pend:
        if not f.is_valid: continue
        if callable(t):
            m = to_roblox(f.calc_center_median())
            t = t(to_roblox(f.normal), m, rng) if t.__code__.co_argcount == 3 else t(to_roblox(f.normal), m, rng, H, slot)
        elif isinstance(t, (tuple, list)): t = t[rng.randrange(len(t))]
        f[tone] = INDEX[t]; f.material_index = INDEX[t]
    if outside: cull(bm)
    if flat:
        bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(flat), verts=bm.verts[:], edges=bm.edges[:], delimit={"MATERIAL"})
    for f in bm.faces: f[tone] = f.material_index; f.material_index = 0
    for o in new:
        d = o.data
        bpy.data.objects.remove(o)
    return bm

def cull(bm, rays=30, far=60):
    """Removes faces nobody can see from outside: kit houses have furnished rooms."""
    from mathutils.bvhtree import BVHTree
    bm.normal_update(); bm.faces.ensure_lookup_table()
    t = BVHTree.FromBMesh(bm); g = math.pi * (3 - math.sqrt(5)); dead = []
    dirs = [Vector((math.cos(g * i) * math.sqrt(1 - h * h), math.sin(g * i) * math.sqrt(1 - h * h), h)) for i in range(rays) for h in [.98 - 1.25 * i / rays]]
    for f in bm.faces:
        c, n = f.calc_center_median(), f.normal
        spots = [c] + [c.lerp(v.co, .8) for v in f.verts]
        if not any(d.dot(n) > .05 and t.ray_cast(p + n * .02 + d * .01, d, far)[0] is None for p in spots for d in dirs + [n]): dead.append(f)
    bmesh.ops.delete(bm, geom=dead, context="FACES")
    return bm

def island(bm):
    """Splits a tree into trunk (the connected part that touches the ground) and crown."""
    bm.faces.ensure_lookup_table(); bm.verts.ensure_lookup_table()
    seed = min(bm.verts, key=lambda v: v.co.z); seen, todo = {seed}, [seed]
    while todo:
        v = todo.pop()
        for e in v.link_edges:
            o = e.other_vert(v)
            if o not in seen: seen.add(o); todo.append(o)
    return seen

def tree(s, name, height, paint=None, k="nature", wide=1, at=(0, 0), turn=0, bark=("Bark", "BarkDeep", "TimberDeep"), split=None, y=0):
    bm = kit(k, name, {"*": "Leaf"}, flat=0)
    layer = bm.faces.layers.int["tone"]
    top = max(v.co.z for v in bm.verts); q = height / top
    trunk = island(bm)
    if split or len(trunk) > .8 * len(bm.verts): trunk = {v for v in bm.verts if v.co.z < top * (split or .34)}
    paint = paint or leaves(s.rng)
    c, n = math.cos(turn), math.sin(turn)
    for v in bm.verts:
        x, h, z = v.co.x * q * wide, v.co.z * q, -v.co.y * q * wide
        v.co = to_blender((at[0] + x * c + z * n, y + h, at[1] - x * n + z * c))
    bm.normal_update()
    for f in bm.faces:
        f[layer] = INDEX[pick(s.rng, *bark) if all(v in trunk for v in f.verts) else paint(to_roblox(f.normal), to_roblox(f.calc_center_median()))]
    s.raw(bm)

# --- registry ---------------------------------------------------------------------------
class Set:
    """One upload file: a list of models that are built and exported together."""
    def __init__(self, name):
        self.name, self.models, self.manifest, self.only = name, [], {}, []
        a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
        self.only = [x for x in a if not x.startswith("-")]
        self.flags = [x for x in a if x.startswith("-")]
        bpy.ops.wm.read_factory_settings(use_empty=True)
        self.mat = palette()

    def model(self, name, seed=1, **info):
        def run(fn):
            if self.only and not any(name.startswith(o) for o in self.only): return fn
            s = Art(name, seed)
            fn(s)
            self.models += s.done(self.mat, self.manifest)
            if info: self.manifest[name].update(info)
            return fn
        return run

    def export(self):
        tris = sum(p["tris"] for m in self.manifest.values() for p in m["parts"])
        big = [(p["mesh"], p["tris"]) for m in self.manifest.values() for p in m["parts"] if p["tris"] > 9000]
        print("@@", self.name, len(self.manifest), "models", len(self.models), "meshes", tris, "tris", "BIG", big)
        for n, m in self.manifest.items():
            print("  ", n, [(p["glow"] or "", p["tris"], p["size"]) for p in m["parts"]])
        if self.only: return
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, self.name + ".blend"))
        bpy.ops.object.select_all(action="DESELECT")
        for o in self.models: o.select_set(True)
        bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, self.name + ".glb"), export_format="GLB", use_selection=True, export_apply=False, export_yup=True, export_animations=False, export_normals=True)
        with open(os.path.join(OUT, self.name + ".json"), "w") as f: json.dump({"palette": hashlib.md5(repr([(k, C[k]) for k in C]).encode()).hexdigest(), "models": self.manifest, "kit": SOURCES}, f, indent=1)

    def sheet(self, path, cols=8, cell=10, turn=30):
        """Contact sheet of the set, for judging the shapes."""
        names = list(self.manifest)
        for i, n in enumerate(names):
            parts = self.manifest[n]["parts"]
            objs = [bpy.data.objects[p["mesh"]] for p in parts]
            lo = [min(p["center"][k] - p["size"][k] / 2 for p in parts) for k in range(3)]; hi = [max(p["center"][k] + p["size"][k] / 2 for p in parts) for k in range(3)]
            s = cell * .8 / max(hi[k] - lo[k] for k in range(3)); c, r = i % cols, i // cols
            M = Matrix.Translation((c * cell, -r * cell * 1.5, 0)) @ Matrix.Rotation(math.radians(turn), 4, "Z") @ Matrix.Scale(s, 4) @ Matrix.Translation(-to_blender(((lo[0] + hi[0]) / 2, lo[1], (lo[2] + hi[2]) / 2)))
            for o, p in zip(objs, parts): o.matrix_world = M @ Matrix.Translation(to_blender(p["center"]))
            t = bpy.data.curves.new("t", "FONT"); t.body = "%s\n%.0fx%.0fx%.0f  %d" % (n[:22], hi[0] - lo[0], hi[1] - lo[1], hi[2] - lo[2], sum(p["tris"] for p in parts)); t.size = .75; t.align_x = "CENTER"
            o = bpy.data.objects.new("t", t); o.location = (c * cell, -r * cell * 1.5 - 5.4, .1); o.rotation_euler = (math.radians(60), 0, 0); bpy.context.collection.objects.link(o)
        rows = (len(names) + cols - 1) // cols
        cam = bpy.data.cameras.new("c"); cam.type = "ORTHO"; cam.clip_end = 2000
        o = bpy.data.objects.new("c", cam); bpy.context.collection.objects.link(o); sc = bpy.context.scene; sc.camera = o
        o.rotation_euler = (math.radians(60), 0, 0)
        W, H = cols * cell, rows * cell * 1.5 * math.cos(math.radians(30)) + 6
        o.location = Vector(((cols - 1) * cell / 2, -(rows - 1) * cell * .75, 2)) + o.rotation_euler.to_matrix() @ Vector((0, 0, 400))
        cam.ortho_scale = max(W, H)
        sc.render.resolution_x = 1900 if W >= H else int(1900 * W / H); sc.render.resolution_y = int(1900 * H / W) if W >= H else 1900
        light(sc, (-.45, -.5, .74), 3.2, (.62, .74, .9), .8)
        sc.render.filepath = path; bpy.ops.render.render(write_still=True)

def light(sc, toward, power, sky, ambient, warm=(1, .95, .86)):
    """toward: direction from the ground to the sun in Blender axes."""
    l = bpy.data.lights.new("sun", "SUN"); l.energy = power; l.angle = .01; l.color = warm
    o = bpy.data.objects.new("sun", l); o.rotation_euler = Vector(toward).to_track_quat("Z", "Y").to_euler(); bpy.context.collection.objects.link(o)
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
    b = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND"); b.inputs[0].default_value = (*sky, 1); b.inputs[1].default_value = ambient
    for e in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):
        try: sc.render.engine = e; break
        except TypeError: pass
    sc.view_settings.view_transform = "Standard"
