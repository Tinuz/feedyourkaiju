#!/usr/bin/env python3
"""Uploads the redesigned Kaiju as private Models on the account of the place, one asset per species with all its stages.

  STUDIO_ID=... python3 tools/kaiju-species/upload.py [name ...]      without names: Voltide and the eight archetypes
  --again   upload one that already has a number (after rebuilding it)

The numbers are kept in assets/upload/kaiju/assets.json (not in git). See tools/studio/upload.py. install.py puts them in the place.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "studio"))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
from upload_files import FILES
BOOK = os.path.join(ROOT, "assets", "upload", "kaiju", "assets.json")
if __name__ == "__main__":
    sys.path.remove(HERE) if HERE in sys.path else None  # this file has the same name as the shared one
    from upload import upload
    names = [x for x in sys.argv[1:] if x != "--again"] or list(FILES)
    for n in names:
        if n not in FILES: raise SystemExit("Error: no Kaiju %s. There are: %s" % (n, ", ".join(FILES)))
    upload({n: FILES[n] + ".glb" for n in names}, BOOK, "Kaiju ", "Game creature", "--again" in sys.argv)
