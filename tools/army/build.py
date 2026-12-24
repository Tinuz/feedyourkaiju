# Builds the army into assets/upload/army (never in git: the kits are licensed).
#   KITS=<folder with the POLYGON kits> blender --background --factory-startup --python-exit-code 1 --python tools/army/build.py -- [unit ...]
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import army
from armykit import *
bpy.ops.wm.read_factory_settings(use_empty=True)
names = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if set(names) - set(army.UNITS): raise SystemExit("Error: no unit %s. There is %s" % (set(names) - set(army.UNITS), " ".join(army.UNITS)))
for n in names or army.UNITS:
    u = army.UNITS[n]()
    lo, hi, r = u.bounds()
    print("UNIT %-12s H %.1f W %.1f L %.1f reach %.1f parts %d tris %d" % (n, hi.y - lo.y, hi.x - lo.x, hi.z - lo.z, r, u.meshparts(), u.count()[1]), {j: sum(len(t) for (k, _, _), t in u.tris.items() if k == j) for j in u.joints})
    store(u)
