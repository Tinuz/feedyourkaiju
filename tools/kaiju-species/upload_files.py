# Where the build of every Kaiju stands that upload.py uploads and install.py puts in the place: a .glb and a .json.
import os
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
FILES = {"Voltide": "design/Voltide/Voltide-Kaiju"}
FILES.update({n: "design/Kaiju-Redesign/%s/%s" % (n, n) for n in ("Mammalian", "Insectoid", "Aquatic", "Avian", "Crustacean", "Botanical", "Alien", "Biomechanical")})
FILES = {n: os.path.join(ROOT, p) for n, p in FILES.items()}  # without .glb or .json
