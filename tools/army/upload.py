#!/usr/bin/env python3
"""Uploads the units of assets/upload/army as private Models on the account of the place, one asset per unit.

  STUDIO_ID=... python3 tools/army/upload.py [unit ...]        without units: all that have no number yet
  --again   upload a unit that already has a number (after rebuilding it)

The numbers are kept in assets/upload/army/assets.json, which stays out of git like the models. See tools/studio/upload.py.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "studio"))
sys.path = [p for p in sys.path if os.path.abspath(p or ".") != HERE]  # this file has the same name as the shared one
from upload import upload
OUT = os.path.abspath(os.path.join(HERE, "..", "..", "assets", "upload", "army"))

if __name__ == "__main__":
    names = [x for x in sys.argv[1:] if x != "--again"] or sorted(f[:-4] for f in os.listdir(OUT) if f.endswith(".glb"))
    upload({n: os.path.join(OUT, n + ".glb") for n in names}, os.path.join(OUT, "assets.json"), "Army ", "Raid unit", "--again" in sys.argv)
