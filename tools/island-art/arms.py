"""Arms with an elbow for the two researchers of the island, from the City kit, in the clothes of tools/world-art/kitpeople.py.

  blender -b --factory-startup --python tools/island-art/arms.py

Writes assets/upload/island/arms.json (kit shapes, so not in Git) for build.py, and prints the joints Island/Cast.luau uses:
in studs, in the frame of somebody who looks along -Z.
"""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [os.path.join(ROOT, "tools", "world-art"), os.path.join(ROOT, "tools", "facility-art")]
import worldkit, kitpeople as kp
from lowpoly import COLORS, to_roblox

SCALE = 3.1
worldkit.palette()
names, out = list(COLORS), {}


class Taker:
    def raw(self, bm):
        bm.normal_update()
        tone = bm.faces.layers.int.get("tone")
        self.points, self.faces, self.tones = [], [], []
        for f in bm.faces:
            loops = f.verts[:]
            for i in range(1, len(loops) - 1):
                self.faces.append([len(self.points) + k for k in range(3)])
                self.points += [list(to_roblox(v.co)) for v in (loops[0], loops[i], loops[i + 1])]
                self.tones.append(list(COLORS[names[f[tone]]]))
        bm.free()


for who, a in kp.LAB.items():
    for part, limb in (("Upper", "Arm"), ("Fore", "Fore")):
        s = Taker()
        kp.piece(s, a["who"], [limb], scale=SCALE, **kp.args(a, "table"))
        out["%s_%s_L" % (who, part)] = {"points": s.points, "faces": s.faces, "tones": s.tones}
        # The other arm is its mirror image.
        out["%s_%s_R" % (who, part)] = {"points": [[-x, y, z] for x, y, z in s.points], "faces": [f[::-1] for f in s.faces], "tones": s.tones}
        print("@@", who, part, len(s.faces))
path = os.path.join(ROOT, "assets", "upload", "island", "arms.json")
os.makedirs(os.path.dirname(path), exist_ok=True)
json.dump(out, open(path, "w"))
for name in ("Shoulder_L", "Elbow_L", "Neck", "UpperLeg_L"):
    x, y, z = to_roblox(kp.JOINT[name] * SCALE)
    print("@@ %-11s %.3f %.3f %.3f" % (name, -x, y, -z))
