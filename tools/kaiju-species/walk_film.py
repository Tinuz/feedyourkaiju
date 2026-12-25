# A film of the walk of one Kaiju: every stage in turn, seen from the side and from the front corner, over a field with stripes
# that lie still, so a foot that slides shows at once. Half a minute per stage; for all three at once, start it once per stage.
#   blender --background --factory-startup --python-exit-code 1 --python tools/kaiju-species/walk_film.py -- <Name> <out.mp4> [stages]
# Name: Voltide, or a redesign such as AlienKaiju. The still pictures: shots.py with mode walk.
import os, sys
own = sys.argv[sys.argv.index("--") + 1:]
film, FPS, W, H = os.path.abspath(own[1]), 24, 800, 450
sys.argv = sys.argv[:sys.argv.index("--")] + ["--", own[0], "none", film] + own[2:]
shots = os.path.join(os.path.dirname(os.path.abspath(__file__)), "shots.py")
__file__ = shots
exec(compile(open(shots, encoding="utf-8").read(), shots, "exec"))

parts, begin = [], 1
for stage in stages:
    body = make(stage)
    clip = next(c for c in mod.clips(body, stage) if c.name == "Walk")
    speed, size = clip.speed * body.size, body.bounds()
    # Slow enough to see the feet, as at home: about one stride in a second and a half.
    slow = min(1, clip.length / 1.5)
    strides = 2
    count = round(strides * clip.length / slow * FPS)
    obs = put(body)
    far = big(*size[:2])
    b = Body("Lines", {r: T["Leaf"] for r in ROLES})
    for i in range(-6, 24):
        b.box("Base", "Skin", (0, .01, i * far * .35), (far * 6, .02 * far / 20, far * .05), chamfer=0)
    lines = old_put(b)
    for o in obs + lines:
        o.hide_render = True
    parts.append(dict(body=body, clip=clip, obs=obs, lines=lines, first=begin, count=count, speed=speed, slow=slow, far=far, mid=(size[0].z + size[1].z) / 2, high=size[1].y))
    begin += count
rest = {o: o.matrix_world.copy() for p in parts for o in p["obs"]}


def show_frame(sc, *_):
    p = next(p for p in parts if sc.frame_current < p["first"] + p["count"])
    t = (sc.frame_current - p["first"]) / FPS * p["slow"]
    D, gone = p["clip"].at(p["body"], t % p["clip"].length).solve(), p["speed"] * t
    for q in parts:
        for o in q["obs"] + q["lines"]:
            o.hide_render = q is not p
    for o in p["obs"]:
        o.matrix_world = AXES @ shift(V((0, 0, gone))) @ D[o["Joint"]] @ BACK
    k = (sc.frame_current - p["first"]) / p["count"]
    look((0, p["high"] * .47, p["mid"] + gone), (-1, .12, .15) if k < .55 else (-.55, .2, 1), p["far"] * 3.1)


if hasattr(scene, "eevee") and hasattr(scene.eevee, "taa_render_samples"):
    scene.eevee.taa_render_samples = 12
bpy.app.handlers.frame_change_pre.append(show_frame)
scene.frame_start, scene.frame_end, scene.render.fps = 1, begin - 1, FPS
scene.render.resolution_x, scene.render.resolution_y = W, H
if hasattr(scene.render.image_settings, "media_type"):
    scene.render.image_settings.media_type = "VIDEO"
scene.render.image_settings.file_format = "FFMPEG"
scene.render.ffmpeg.format, scene.render.ffmpeg.codec, scene.render.ffmpeg.constant_rate_factor = "MPEG4", "H264", "HIGH"
scene.render.filepath = film
scene.frame_set(1)
bpy.ops.render.render(animation=True)
print("FILM", film, "%d pictures, %.1f seconds" % (begin - 1, (begin - 1) / FPS))
