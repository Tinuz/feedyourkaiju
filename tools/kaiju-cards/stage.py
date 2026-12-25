# The studio for card pictures: Cycles, painted edges on every facet, and props of our own. No bought models.
# Same axes as the kit: x side, y up, z nose, one unit one stud.
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [os.path.join(ROOT, "tools", "kaiju-base"), os.path.join(ROOT, "tools", "kaiju-species")]
from kaijukit import *

T = tokens(os.path.join(ROOT, "src", "shared", "ArtTokens.luau"))
W, H = 1500, 2100
MATS = {}


def linear(rgb):
    if isinstance(rgb, str):
        rgb = tuple(int(rgb[i:i + 2], 16) for i in (0, 2, 4))
    return [((c / 255 + .055) / 1.055) ** 2.4 if c > 10 else c / 255 / 12.92 for c in rgb]


def start(samples=32, scale=.25):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    MATS.clear()
    s = bpy.context.scene
    s.render.engine = "CYCLES"
    p = bpy.context.preferences.addons["cycles"].preferences
    s.cycles.device = "CPU"
    for kind in ("METAL", "OPTIX", "CUDA", "HIP", "ONEAPI"):        # the first kind of graphics card this computer has
        try:
            p.compute_device_type = kind
        except TypeError:
            continue
        p.get_devices()
        if any(d.type == kind for d in p.devices):
            for d in p.devices:
                d.use = d.type == kind
            s.cycles.device = "GPU"
            break
    s.cycles.samples = samples
    s.cycles.use_denoising = True
    s.cycles.max_bounces, s.cycles.diffuse_bounces, s.cycles.glossy_bounces = 5, 3, 3
    s.cycles.sample_clamp_indirect = 6
    s.cycles.caustics_reflective = s.cycles.caustics_refractive = False
    s.render.resolution_x, s.render.resolution_y = int(W * scale), int(H * scale)
    s.render.resolution_percentage = 100
    s.render.image_settings.file_format = "OPEN_EXR"
    s.render.image_settings.color_mode = "RGBA"
    s.view_settings.view_transform = "Standard"
    return s


def sky(bottom, top, power=1.0, mid=None):
    """A gradient from the horizon up, seen by the camera and by every facet."""
    w = bpy.data.worlds.new("Sky")
    bpy.context.scene.world = w
    w.use_nodes = True
    n, l = w.node_tree.nodes, w.node_tree.links
    bg = next(x for x in n if x.type == "BACKGROUND")
    co, sep, ramp = n.new("ShaderNodeTexCoord"), n.new("ShaderNodeSeparateXYZ"), n.new("ShaderNodeValToRGB")
    l.new(co.outputs["Generated"], sep.inputs[0])
    l.new(sep.outputs["Z"], ramp.inputs[0])
    e = ramp.color_ramp.elements
    e[0].position, e[0].color = 0, (*linear(bottom), 1)
    e[1].position, e[1].color = .75, (*linear(top), 1)
    if mid:
        m = e.new(mid[0])
        m.color = (*linear(mid[1]), 1)
    l.new(ramp.outputs[0], bg.inputs[0])
    bg.inputs[1].default_value = power


def paint(name, rgb, rough=.55, metal=0, glow=0, edge=.35, bevel=.06, glowrgb=None, clear=0):
    """Flat paint with a worn light edge along every facet, as if a brush went over the corners."""
    if name in MATS:
        return MATS[name]
    m = MATS[name] = bpy.data.materials.new(name)
    m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links
    q = next(x for x in n if x.type == "BSDF_PRINCIPLED")
    c = linear(rgb)
    q.inputs["Base Color"].default_value = (*c, 1)
    q.inputs["Roughness"].default_value, q.inputs["Metallic"].default_value = rough, metal
    if clear:
        q.inputs["Coat Weight"].default_value = clear
        q.inputs["Coat Roughness"].default_value = .18
    if glow:
        q.inputs["Emission Color"].default_value = (*linear(glowrgb or rgb), 1)
        q.inputs["Emission Strength"].default_value = glow
    if edge:
        bev, geo, dot = n.new("ShaderNodeBevel"), n.new("ShaderNodeNewGeometry"), n.new("ShaderNodeVectorMath")
        bev.samples, bev.inputs["Radius"].default_value = 6, bevel
        dot.operation = "DOT_PRODUCT"
        l.new(bev.outputs[0], dot.inputs[0])
        l.new(geo.outputs["True Normal"], dot.inputs[1])
        ramp = n.new("ShaderNodeMapRange")
        ramp.inputs["From Min"].default_value, ramp.inputs["From Max"].default_value = .995, .90
        ramp.inputs["To Min"].default_value, ramp.inputs["To Max"].default_value = 0, edge
        l.new(dot.outputs["Value"], ramp.inputs["Value"])
        mixer = n.new("ShaderNodeMix")
        mixer.data_type = "RGBA"
        a, b = [i for i in mixer.inputs if i.type == "RGBA"]
        a.default_value, b.default_value = (*c, 1), (*[min(1, v * 3.2 + .10) for v in c], 1)
        l.new(ramp.outputs[0], mixer.inputs[0])
        l.new(next(o for o in mixer.outputs if o.type == "RGBA"), q.inputs["Base Color"])
        l.new(bev.outputs[0], q.inputs["Normal"])
    return m


def light_only(name, rgb, power):
    if name not in MATS:
        m = MATS[name] = bpy.data.materials.new(name)
        m.use_nodes = True
        n = m.node_tree.nodes
        e = n.new("ShaderNodeEmission")
        e.inputs[0].default_value, e.inputs[1].default_value = (*linear(rgb), 1), power
        m.node_tree.links.new(e.outputs[0], next(x for x in n if x.type == "OUTPUT_MATERIAL").inputs[0])
    return MATS[name]


def halo(name, rgb, at, size, power, look, soft=2.2):
    """A round glow without an edge that hangs in the air and faces the camera."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links
    e, tr, mixer = n.new("ShaderNodeEmission"), n.new("ShaderNodeBsdfTransparent"), n.new("ShaderNodeMixShader")
    co, ln, mp, pw = n.new("ShaderNodeTexCoord"), n.new("ShaderNodeVectorMath"), n.new("ShaderNodeMapRange"), n.new("ShaderNodeMath")
    ln.operation, pw.operation = "LENGTH", "POWER"
    e.inputs[0].default_value, e.inputs[1].default_value = (*linear(rgb), 1), power
    l.new(co.outputs["Object"], ln.inputs[0])
    l.new(ln.outputs["Value"], mp.inputs["Value"])
    mp.inputs["From Min"].default_value, mp.inputs["From Max"].default_value = 1, 0
    l.new(mp.outputs[0], pw.inputs[0])
    pw.inputs[1].default_value = soft
    l.new(pw.outputs[0], mixer.inputs[0])
    l.new(tr.outputs[0], mixer.inputs[1])
    l.new(e.outputs[0], mixer.inputs[2])
    l.new(mixer.outputs[0], next(x for x in n if x.type == "OUTPUT_MATERIAL").inputs[0])
    me = bpy.data.meshes.new(name)
    me.from_pydata([(-1, -1, 0), (1, -1, 0), (1, 1, 0), (-1, 1, 0)], [], [(0, 1, 2, 3)])
    me.materials.append(m)
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    o.location, o.scale = AXES @ V(at), (size, size, size)
    o.rotation_euler = (AXES @ V(look) - o.location).to_track_quat("Z", "Y").to_euler()
    o.visible_shadow = False
    return o


def mesh(name, verts, faces, mat, kit=True):
    me = bpy.data.meshes.new(name)
    me.from_pydata([AXES @ V(v) if kit else v for v in verts], [], faces)
    me.materials.append(mat)
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    return o


def kaiju(body, D, mats, at=(0, 0, 0), turn=0):
    """The whole Kaiju as one mesh, so the painted edges also run where two colours meet."""
    base = AXES @ shift(at) @ rot(0, turn, 0)
    bm, slots = bmesh.new(), []
    for (joint, role, _), tris in body.tris.items():
        if role not in slots:
            slots.append(role)
        k, m = slots.index(role), base @ D[joint]
        for t in tris:
            f = bm.faces.new([bm.verts.new(m @ p) for p in t])
            f.material_index = k
    me = bpy.data.meshes.new("Kaiju")
    bm.to_mesh(me)
    bm.free()
    for r in slots:
        me.materials.append(mats[r])
    o = bpy.data.objects.new("Kaiju", me)
    o["Kaiju"] = 1
    bpy.context.scene.collection.objects.link(o)
    where = lambda j: shift(at) @ rot(0, turn, 0) @ D[j] @ body.joints[j]["at"]
    return o, where


def area(name, at, to, size, power, rgb):
    d = bpy.data.lights.new(name, "AREA")
    d.size, d.energy, d.color = size, power, linear(rgb)
    o = bpy.data.objects.new(name, d)
    bpy.context.scene.collection.objects.link(o)
    o.location = AXES @ V(at)
    o.rotation_euler = (AXES @ V(to) - o.location).to_track_quat("-Z", "Y").to_euler()
    o.visible_camera = False
    return o


def camera(at, to, lens, roll=0, blur=None, stop=2.8):
    d = bpy.data.cameras.new("Cam")
    d.sensor_fit, d.sensor_height, d.lens, d.clip_end = "VERTICAL", 36, lens, 5000
    o = bpy.data.objects.new("Cam", d)
    s = bpy.context.scene
    s.collection.objects.link(o)
    s.camera = o
    o.location = AXES @ V(at)
    q = (AXES @ V(to) - o.location).to_track_quat("-Z", "Y")
    o.rotation_euler = (q.to_matrix().to_4x4() @ Matrix.Rotation(math.radians(roll), 4, "Z")).to_euler()
    if blur:
        d.dof.use_dof, d.dof.aperture_fstop = True, stop
        d.dof.focus_distance = (AXES @ V(blur) - o.location).length
    return o


# --- props ---------------------------------------------------------------------
def bolt(a, b, r, rng, mat, rough=.16, forks=3, deep=0):
    """Lightning from a to b: a crooked thread that gets thinner, with side branches."""
    pts = [V(a), V(b)]
    while len(pts) < 24:
        out = [pts[0]]
        for p, q in zip(pts, pts[1:]):
            d = (q - p).length * rough
            out += [(p + q) / 2 + V([rng.uniform(-d, d) for _ in range(3)]), q]
        pts = out
    verts, faces = [], []
    for i, p in enumerate(pts):
        k = r * (1 - .75 * i / (len(pts) - 1))
        w = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        u = w.cross(V((.3, .2, 1))).normalized()
        v = w.cross(u)
        verts += [p + (u * math.cos(t) + v * math.sin(t)) * k for t in (0, 1.57, 3.14, 4.71)]
        if i:
            s = 4 * i
            faces += [(s - 4 + j, s - 4 + (j + 1) % 4, s + (j + 1) % 4, s + j) for j in range(4)]
    mesh("Bolt", verts, faces, mat)
    if deep < 2:
        for _ in range(forks):
            i = rng.randrange(4, len(pts) - 6)
            way = (pts[i + 3] - pts[i - 3]).normalized() + V([rng.uniform(-.9, .9) for _ in range(3)])
            bolt(pts[i], pts[i] + way.normalized() * (V(b) - V(a)).length * rng.uniform(.14, .34), r * .5, rng, mat, rough, 1, deep + 1)


def rock(at, size, rng, mat, squash=1, chips=.28, detail=2, name="Rock"):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=detail, radius=1)
    cuts = [V([rng.gauss(0, 1) for _ in range(3)]).normalized() for _ in range(9)]
    for v in bm.verts:
        for c in cuts:
            d = v.co.dot(c) - (1 - chips)
            if d > 0:
                v.co -= c * d
    sx, sy, sz = (size, size * squash, size) if isinstance(size, (int, float)) else size
    turn = Matrix.Rotation(rng.uniform(0, 6.28), 3, "Y")
    pts = [(turn @ v.co) for v in bm.verts]
    o = mesh(name, [(at[0] + p.x * sx, at[1] + p.y * sy, at[2] + p.z * sz) for p in pts], [[v.index for v in f.verts] for f in bm.faces], mat)
    bm.free()
    return o


def cloud(at, size, rng, mat, puffs=7, flat=.62):
    for i in range(puffs):
        a, d = rng.uniform(0, 6.28), rng.uniform(.1, .95)
        k = size * rng.uniform(.32, .62)
        p = (at[0] + math.cos(a) * d * size, at[1] + rng.uniform(-.22, .3) * size, at[2] + math.sin(a) * d * size * .55)
        rock(p, (k, k * flat, k), rng, mat, chips=.16, detail=2, name="Cloud")


def shards(center, count, spread, size, rng, mat, up=0):
    """Loose pieces in the air: spray, sparks, rubble."""
    verts, faces = [], []
    for _ in range(count):
        way = V((rng.gauss(0, 1), rng.gauss(0, 1) + up, rng.gauss(0, 1))).normalized() * (rng.random() ** .6)
        p = V(center) + V((way.x * spread[0], way.y * spread[1], way.z * spread[2]))
        k, m = size * rng.uniform(.35, 1) ** 2, rot(rng.uniform(0, 360), rng.uniform(0, 360), 0)
        n = len(verts)
        verts += [p + m @ (V(c) * k) for c in ((1, 0, 0), (-1, 0, 0), (0, 1.5, 0), (0, -1.5, 0), (0, 0, 1), (0, 0, -1))]
        faces += [(n + a, n + b, n + c) for a in (0, 1) for b in (2, 3) for c in (4, 5)]
    return mesh("Shards", verts, faces, mat)


def block(center, size, mat, turn=0, taper=(1, 1), chamfer=.1):
    b = Body("Prop", {r: (255, 255, 255) for r in ROLES})
    b.joint("Base", None, (0, 0, 0)) if "Base" not in b.joints else None
    b.box("Base", "Skin", (0, 0, 0), size, chamfer=chamfer, taper=taper)
    m = shift(center) @ rot(0, turn, 0)
    verts, faces = [], []
    for tris in b.tris.values():
        for t in tris:
            faces.append((len(verts), len(verts) + 1, len(verts) + 2))
            verts += [m @ p for p in t]
    return mesh("Block", verts, faces, mat)


# --- the picture -----------------------------------------------------------------
def shot(path):
    s = bpy.context.scene
    s.render.filepath = path
    bpy.ops.render.render(write_still=True)
    im = bpy.data.images.load(path)
    w, h = im.size
    px = np.empty(w * h * 4, dtype=np.float32)
    im.pixels.foreach_get(px)
    bpy.data.images.remove(im)
    os.remove(path)
    return px.reshape(h, w, 4)[::-1]


def alone(path):
    """The Kaiju by itself in the same light. What stands in front of it cuts a hole in it."""
    s = bpy.context.scene
    s.render.film_transparent = True
    for o in s.objects:
        if o.type == "MESH" and not o.get("Kaiju"):
            if o.get("Front"):
                o.is_holdout = True
            else:
                o.visible_camera = False
    return shot(path)


def blur(a, r):
    h, w = a.shape[:2]
    pad = int(r * 3)
    a = np.pad(a, ((pad, pad), (pad, pad), (0, 0)), mode="edge")
    fy, fx = np.fft.fftfreq(a.shape[0])[:, None], np.fft.rfftfreq(a.shape[1])[None]
    g = np.exp(-2 * (math.pi * r) ** 2 * (fx ** 2 + fy ** 2))
    out = np.stack([np.fft.irfft2(np.fft.rfft2(a[..., i]) * g, a.shape[:2]) for i in range(a.shape[2])], -1)
    return out[pad:pad + h, pad:pad + w]


def develop(px, bloom=.5, gain=1.0, sat=1.12, over=None):
    """Bloom, film curve and colour. Works on light, before anything is clipped."""
    rgb = px[..., :3].astype(np.float64) * gain
    if bloom:
        hot = np.minimum(np.maximum(rgb - .85, 0), 14)
        k = rgb.shape[1] / 1500
        rgb = rgb + bloom * sum(blur(hot, r * k) * f for r, f in ((6, .35), (24, .3), (80, .28), (220, .22)))
    a = rgb * .62
    a = np.clip((a * (2.51 * a + .03)) / (a * (2.43 * a + .59) + .14), 0, 1)
    grey = (a @ np.array([.2126, .7152, .0722]))[..., None]
    a = np.clip(grey + (a - grey) * sat, 0, 1)
    return np.where(a <= .0031308, a * 12.92, 1.055 * np.maximum(a, 1e-9) ** (1 / 2.4) - .055)


def save(rgb, path, alpha=None):
    h, w = rgb.shape[:2]
    out = np.ones((h, w, 4), dtype=np.float32)
    out[..., :3] = rgb
    if alpha is not None:
        out[..., 3] = alpha
    im = bpy.data.images.new("Out", w, h, alpha=alpha is not None)
    im.pixels.foreach_set(out[::-1].ravel())
    im.filepath_raw, im.file_format = path, "PNG"
    im.save()
    bpy.data.images.remove(im)
    print("SAVED", path, w, h)
