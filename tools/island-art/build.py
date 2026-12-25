"""Makes one model file of the island scenery (research island P-V01): the shapes the art pass kept as packed text, on one palette.

  blender -b --factory-startup --python tools/island-art/arms.py
  blender -b --factory-startup --python tools/island-art/build.py -- <FYK-PV01/visual> <lagoon.txt>

Writes assets/upload/island/IslandScenery.glb (kit shapes, so not in Git) and src/shared/IslandShapes.json (size and centre of every shape).
The lagoon carries its own picture: colour and a soft edge. lagoon.txt comes from lagoon.luau, which uses the noise of the engine.
"""
import base64, json, os, re, struct, sys
import bpy
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "assets", "upload", "island")
SOURCE, LAGOON = sys.argv[sys.argv.index("--") + 1:][:2]
UNUSED = {"Islet", "Beacon"}
GRID, CELL = 32, 16
os.makedirs(OUT, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)


def unpack(text):
    data = base64.b64decode(text + "=" * (-len(text) % 4))
    factor, nv, nf, nc = struct.unpack_from("<4H", data, 0)
    points = np.frombuffer(data, "<i2", nv * 3, 8).reshape(nv, 3) / factor
    at = 8 + nv * 6
    tones = np.frombuffer(data, "u1", nc * 3, at).reshape(nc, 3)
    faces = np.frombuffer(data, "<u2", nf * 4, at + nc * 3).reshape(nf, 4)
    return points, faces[:, :3].astype(int), tones[faces[:, 3]].astype(float)


library = dict(re.findall(r'(\w+)="([^"]*)"', open(os.path.join(SOURCE, "Library.luau")).read()))
shapes = {name: unpack(text) for name, text in sorted(library.items()) if name not in UNUSED}
for name, arm in json.load(open(os.path.join(OUT, "arms.json"))).items():       # see arms.py
    shapes[name] = np.array(arm["points"]), np.array(arm["faces"], int), np.array(arm["tones"], float)

# Thousands of slightly different facet colours become 1024 that are close to all of them.
every = np.unique(np.concatenate([tone for _, _, tone in shapes.values()]), axis=0)
# Start with colours that lie far apart, so a rare one keeps its own cell.
first, away = [0], ((every - every[0]) ** 2).sum(1)
while len(first) < min(GRID * GRID, len(every)):
    first.append(int(away.argmax()))
    away = np.minimum(away, ((every - every[first[-1]]) ** 2).sum(1))
centres = every[first].copy()


def nearest(colours):
    return ((colours[:, None] - centres[None]) ** 2).sum(2).argmin(1)


for _ in range(8):
    mine = nearest(every)
    for i in np.unique(mine):
        centres[i] = every[mine == i].mean(0)
centres = centres.round()
# Look-alikes side by side: far away the picture shrinks and neighbours mix.
low, high = centres.min(1), centres.max(1)
strongest = centres.argmax(1)
centres = centres[np.lexsort((centres.sum(1), strongest, (high - low) > 40))]
worst = np.sqrt(((every - centres[nearest(every)]) ** 2).sum(1))
print("@@ colours %d -> %d, error mean %.1f max %.1f of 255" % (len(every), len(centres), worst.mean(), worst.max()))


def picture(name, pixels):
    """pixels: rows from the top, RGBA 0..1."""
    h, w = pixels.shape[:2]
    image = bpy.data.images.new(name, w, h, alpha=True)
    image.alpha_mode = "CHANNEL_PACKED"
    image.pixels = pixels[::-1].astype(np.float32).ravel()
    image.filepath_raw = os.path.join(OUT, name + ".png")
    image.file_format = "PNG"
    image.save()
    return bpy.data.images.load(image.filepath_raw)


def material(name, image, clear=False):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    tree = m.node_tree
    shader = next(n for n in tree.nodes if n.type == "BSDF_PRINCIPLED")
    tex = tree.nodes.new("ShaderNodeTexImage")
    tex.image = image
    tex.interpolation = "Linear" if clear else "Closest"
    tree.links.new(tex.outputs[0], shader.inputs["Base Color"])
    if clear:
        tree.links.new(tex.outputs[1], shader.inputs["Alpha"])
    tree.nodes.active = tex
    return m


sheet = np.ones((GRID * CELL, GRID * CELL, 4))
for i, c in enumerate(centres):
    y, x = divmod(i, GRID)
    sheet[y * CELL:(y + 1) * CELL, x * CELL:(x + 1) * CELL, :3] = c / 255
palette = material("Scenery", picture("island-palette", sheet))
sizes = {}


def mesh(name, points, faces, uv, mat):
    """The importer turns every mesh half a circle around its own centre. Turning it once more here undoes that."""
    lo, hi = points.min(0), points.max(0)
    centre = (lo + hi) / 2
    sizes[name] = {"Size": [round(float(x), 4) for x in hi - lo], "Center": [round(float(x), 4) for x in centre]}
    p = (points - centre) * (-1, 1, -1)
    me = bpy.data.meshes.new(name)
    me.from_pydata([(x, -z, y) for x, y, z in p.tolist()], [], faces.tolist())
    layer = me.uv_layers.new(name="UV")
    flat = np.array([uv[loop] for loop in range(len(faces) * 3)], np.float32)
    layer.data.foreach_set("uv", flat.ravel())
    me.materials.append(mat)
    me.shade_flat()
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    return o


total = 0
for name, (points, faces, tones) in shapes.items():
    cell = nearest(tones)
    u, w = (cell % GRID + .5) / GRID, 1 - (cell // GRID + .5) / GRID
    # Faces without a surface would lose their normal on the way.
    a, b, c = (points[faces[:, i]] for i in range(3))
    good = np.linalg.norm(np.cross(b - a, c - a), axis=1) > 1e-7
    faces, u, w = faces[good], u[good], w[good]
    used, back = np.unique(faces, return_inverse=True)
    mesh(name, points[used], back.reshape(faces.shape), np.repeat(np.stack([u, w], 1), 3, axis=0), palette)
    total += len(faces)

# The lagoon: a grid of 16 studs with a picture of 4 studs a point.
rows = [line.strip() for line in open(LAGOON) if line.strip()]
n = len(rows[0]) // 11
raw = np.array([[[int(r[i * 11 + k:i * 11 + k + 2], 16) for k in (0, 2, 4, 6)] + [int(r[i * 11 + 8:i * 11 + 11])] for i in range(n)] for r in rows], float)
rgba, height = raw[..., :4] / 255, (raw[..., 4] - 500) / 1000


def grow(a, h, w):
    y, x = np.linspace(0, a.shape[0] - 1, h), np.linspace(0, a.shape[1] - 1, w)
    y0, x0 = np.minimum(y.astype(int), a.shape[0] - 2), np.minimum(x.astype(int), a.shape[1] - 2)
    fy, fx = (y - y0)[:, None, None], (x - x0)[None, :, None]
    return (a[y0][:, x0] * (1 - fy) + a[y0 + 1][:, x0] * fy) * (1 - fx) + (a[y0][:, x0 + 1] * (1 - fy) + a[y0 + 1][:, x0 + 1] * fy) * fx


water = material("Lagoon", picture("island-lagoon", grow(rgba, 384, 512)), clear=True)
STEP = 4
ys, xs = range(0, len(rows), STEP), range(0, n, STEP)
points, uvs, number = [], [], {}
for j in ys:
    for i in xs:
        number[j, i] = len(points)
        points.append((-208 + i * 4, height[j, i], -160 + j * 4))
        uvs.append((i / (n - 1), 1 - j / (len(rows) - 1)))
faces = []
for j in ys[:-1]:
    for i in xs[:-1]:
        corner = [(j, i), (j + STEP, i), (j + STEP, i + STEP), (j, i + STEP)]
        if max(rgba[c][3] for c in corner) <= 0:
            continue
        a, b, c, d = (number[k] for k in corner)
        faces += [(a, b, c), (a, c, d)]
points, uvs, faces = np.array(points), np.array(uvs), np.array(faces)
used, back = np.unique(faces, return_inverse=True)
faces = back.reshape(faces.shape)
mesh("Lagoon", points[used], faces, uvs[used][faces.ravel()], water)
total += len(faces)

bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "IslandScenery.glb"), export_format="GLB", export_yup=True, export_apply=False,
    export_animations=False, export_vertex_color="NONE", export_normals=True, export_image_format="AUTO")
with open(os.path.join(ROOT, "src", "shared", "IslandShapes.json"), "w", newline="\n") as f:
    json.dump(sizes, f, separators=(",", ":"))
print("@@ %d shapes, %d triangles, %.2f MB" % (len(sizes), total, os.path.getsize(os.path.join(OUT, "IslandScenery.glb")) / 1e6))
print("@@ lagoon", sizes["Lagoon"], len(faces))
