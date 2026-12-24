# Pictures of the stages of one species. Run from the project root:
#   blender --background --factory-startup --python tools/kaiju-species/render.py -- Mantyx <line|turn|shape|clips> <out.png> [stages]
# line: all stages at their real sizes with a person. turn: every stage from four sides. shape: only the outlines.
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
own = sys.argv[sys.argv.index("--") + 1:]
name, mode, target, stages = own[0], own[1], os.path.abspath(own[2]), own[3:]
sys.path[:0] = [HERE, os.path.join(HERE, "..", "kaiju-base", "bodies")]
# The studio of the base models: light, floor, camera and sheets. Its own modes stay out of it.
sys.argv = sys.argv[:sys.argv.index("--")] + ["--", "none", target, "Insectoid"]
studio = os.path.join(HERE, "..", "kaiju-base", "render.py")
__file__ = studio
exec(compile(open(studio, encoding="utf-8").read(), studio, "exec"))
name, mode = own[0], own[1]
mod = importlib.import_module(name.lower())
stages = stages or list(mod.STAGES)
if mode == "line":
    x, made = 0, []
    for stage in stages:
        body, scale = mod.STAGES[stage](T), mod.SCALE.get(stage, (1, 1))[1]
        lo, hi, _ = body.bounds()
        w = (hi.x - lo.x) * scale
        x += w / 2
        put(body, at=(x, 0, -hi.z * scale), turn=-20, scale=scale)
        person((x + w / 2 + 1.2, 0, 1))
        x += w / 2 + 3.6
    look((x / 2, 11, -8), (0, .16, 1), x * 1.25, 40)
    sheet([[shoot(1900, 900)]])
elif mode in ("turn", "shape"):
    rows = []
    dark = material("Ink", T["Ink"])
    ground.hide_render = mode == "shape"
    for stage in stages:
        body = mod.STAGES[stage](T)
        D = None
        if stage != "Egg" and "pray" in os.environ.get("POSE", ""):
            D = mod.clips(body, stage)[0].at(body, 1).solve()
        obs = put(body, D, flat=dark if mode == "shape" else None)
        c, size = frame(body, D)
        row = []
        for way in ((-.62, .26, 1), (-1, .06, 0), (0, .1, 1), (.7, .45, -1)):
            look(c, way, size * 1.42)
            row.append(shoot(480, 430))
        rows.append(row)
        clear(obs)
    sheet(rows)
elif mode == "clips":
    rows = []
    for stage in stages:
        body = mod.STAGES[stage](T)
        for clip in mod.clips(body, stage):
            row = []
            c, size = frame(body)
            for i in range(8):
                t = clip.length * i / 8 if clip.loop else [0, clip.hit * .4, clip.hit * .75, clip.hit * .92, clip.hit, clip.hit + .1, clip.hit + .3, clip.length * .92][i]
                obs = put(body, clip.at(body, t).solve())
                look(c + V((0, 0, 1)), (-1, .18, .42), size * 1.45)
                row.append(shoot(250, 225))
                clear(obs)
            rows.append(row)
    sheet(rows)
