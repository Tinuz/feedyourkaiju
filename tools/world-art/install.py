#!/usr/bin/env python3
"""Builds the attack worlds in the open game place (Edit): the models come from the uploaded sets, the layout from the plans.

  export STUDIO_ID=<id>            the window, see tools/studio/studio.py
  install.py                       everything: loose pieces, the people of the island, the five worlds
  install.py cast lab              only those steps
  install.py Village NovaPrime     only those worlds

The builder (worlds/src/build) stands in ServerStorage while this runs and goes out again. Nothing is saved or published.
Stop a playtest first: what is built while one runs is not in that playtest.
"""
import os, sys, time
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, "tools", "studio"))
from studio import Studio, quote  # noqa: E402

BUILD = os.path.join(ROOT, "worlds", "src", "build")
WORLDS = ["Village", "Town", "Palmshore", "Ironhaven", "NovaPrime"]
SETS = ["common", "panic", "grounds", "harborfields", "willow", "palmshore", "ironhaven", "novaprime"]
B = "local B=require(game.ServerStorage.WorldBuild) "


def read(path):
    return open(os.path.join(BUILD, path), encoding="utf-8").read()


def modules(studio):
    studio.lua("""local S=game.ServerStorage local old=S:FindFirstChild("WorldBuild") if old then old:Destroy() end
local m=Instance.new("ModuleScript") m.Name="WorldBuild" m.Source=%s local p=Instance.new("Folder") p.Name="Plans" p.Parent=m m.Parent=S""" % quote(read("init.luau")))
    for path in ["Manifest", "Assets"] + ["Plans/" + w for w in WORLDS]:
        name = path.split("/")[-1]
        studio.lua("""local m=Instance.new("ModuleScript") m.Name="%s" m.Source=%s m.Parent=game.ServerStorage.WorldBuild%s""" % (name, quote(read(path + ".luau")), ".Plans" if "/" in path else ""))


def main(wanted):
    steps = [w for w in ["cast", "lab"] + WORLDS if not wanted or w in wanted]
    unknown = set(wanted) - set(steps)
    if unknown:
        raise SystemExit("Unknown step: " + ", ".join(unknown))
    studio = Studio()

    def run(what, code):
        start = time.time()
        print("%-14s %s  (%.0f s)" % (what, studio.lua(code).strip()[:600], time.time() - start), flush=True)

    modules(studio)
    try:
        for name in SETS:
            run(name, B + 'B.fetch("%s") return "in"' % name)
        run("prepare", B + 'local n,wrong=B.prepare() return n.." models, "..#wrong.." wrong "..table.concat(wrong,"; ")')
        for step in steps:
            run(step, B + ("return B.%s()" % step if step in ("cast", "lab") else 'return B.world("%s")' % step))
        run("finish", B + "B.finish() return 'done'")
    finally:
        studio.lua('for _,n in {"WorldBuild","WorldKit"} do local x=game.ServerStorage:FindFirstChild(n) if x then x:Destroy() end end')


if __name__ == "__main__":
    main(sys.argv[1:])
