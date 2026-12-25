# Does a picture touch its own edge? That gives a straight cut over the frame. None on every side is good.
#   blender --background --factory-startup --python tools/kaiju-cards/rim.py -- <picture.png ...>
# Numbers are the first and last place on that side that is not see-through, from 0 to 1.
import sys
import bpy, numpy as np

for path in sys.argv[sys.argv.index("--") + 1:]:
    im = bpy.data.images.load(path)
    w, h = im.size
    x = np.empty(w * h * 4, dtype=np.float32)
    im.pixels.foreach_get(x)
    a = x.reshape(h, w, 4)[::-1][..., 3]
    seen = lambda v: [round(float(i) / len(v), 3) for i in np.nonzero(v > .3)[0][[0, -1]]] if (v > .3).any() else None
    print("RIM", path.split("/")[-1], w, h, "top", seen(a[0]), "left", seen(a[:, 0]), "right", seen(a[:, -1]))
