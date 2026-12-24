# Several Kaiju in one picture, all at the same height: does each have its own shape, does each look like one family?
#   blender --background --factory-startup --python tools/kaiju-species/lineup.py -- OUT.jpg STAGE COLUMNS black|color Name [Name ...]
# Names as shots.py knows them: Voltide Mantyx AlienKaiju Crustacean ... Read from left to right, top to bottom.
import importlib, os, sys
args = sys.argv[sys.argv.index("--") + 1:]
if len(args) < 5 or args[3] not in ("black", "color"):
    raise SystemExit("Error: lineup.py -- OUT.jpg STAGE COLUMNS black|color Name [Name ...]")
out, stage_, columns, how, herd = args[0], args[1], int(args[2]), args[3], args[4:]
file = os.path.join(os.path.dirname(os.path.abspath(__file__)), "shots.py")
sys.argv = sys.argv[:sys.argv.index("--")] + ["--", herd[0], "none", out]
__file__ = file
exec(compile(open(file, encoding="utf-8").read(), file, "exec"))
dark = material("Ink", (8, 10, 14))
ground.hide_render = how == "black"
if how == "black":
    bpy.data.objects["Key"].data.energy = bpy.data.objects["Rim"].data.energy = 0
tiles = []
for name in herd:       # render.py has names of its own
    mod = importlib.import_module(name.lower())
    GAME, COLORS, base = getattr(mod, "GAME", None), getattr(mod, "COLORS", {}), name in NAMES
    glow = material("Iris", COLORS["Iris"], 1.1) if "Iris" in COLORS else None
    body = make(stage_)
    put(body, flat=dark) if how == "black" else put(body)
    lo, hi, _ = body.bounds()
    look((lo + hi) / 2, (-.72, .16, 1), big(lo, hi) * 2.75)
    tiles.append(shoot(TILE, int(TILE * .86)))
    wipe()
    print("SHOT", name, stage_)
while len(tiles) % columns:
    tiles.append(np.ones_like(tiles[0]))
sheet([tiles[i:i + columns] for i in range(0, len(tiles), columns)])
