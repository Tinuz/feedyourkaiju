#!/usr/bin/env python3
"""Measures in an open Studio window (Edit) whether the feet of Voltide slide, at home and in a raid, in every direction.

  STUDIO_ID=... python3 tools/kaiju-species/walk_check.py

Puts the modules of src/ and the joints of design/Voltide/Voltide-Kaiju.json in one script that only calculates, so Rojo need
not be connected and the place does not change. Ends with code 1 when a check fails. The checks: design/Voltide/tests/Walk.luau
"""
import json, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, os.path.join(HERE, "..", "studio"))
import studio
read = lambda *p: open(os.path.join(ROOT, *p), encoding="utf-8").read()
module = lambda name, text: "local %s = (function()\n%s\nend)()\n" % (name, text)
table = lambda name, data: "local %s = game:GetService('HttpService'):JSONDecode(%s)\n" % (name, studio.quote(json.dumps(data, separators=(",", ":"))))


def script():
    motion = read("src", "client", "VoltideMotion.luau")
    folder = os.path.join("src", "shared", "Kaiju", "Motion", "Voltide")
    # Its requires at the top, by the names they have here.
    for old, new in (('local kaiju = game:GetService("ReplicatedStorage"):WaitForChild("FeedYourKaijuShared"):WaitForChild("Kaiju")\n', ""),
                     ('local Clips = require(kaiju:WaitForChild("Clips"))\n', ""), ('local Strides = require(script.Parent:WaitForChild("Strides"))\n', ""),
                     ('local folder = kaiju:WaitForChild("Motion"):WaitForChild("Voltide")\n', ""), ('local Body = require(folder:WaitForChild("Body"))\n', ""),
                     ("require(folder:WaitForChild(names[stage]))", "Raw[names[stage]]")):
        if motion.count(old) != 1: raise SystemExit("Error: VoltideMotion no longer has: " + old.strip())
        motion = motion.replace(old, new)
    # Only the line that chooses between steps and swaying: the rest of Bodies needs the models in the place.
    chooser = re.search(r"^function Bodies\.walk\(.*\bend$", read("src", "client", "Bodies.luau"), re.M)
    if not chooser: raise SystemExit("Error: Bodies.walk is no longer one line in Bodies.luau")
    chooser = chooser.group(0)
    raw = {s: json.loads(read(folder, s + ".json")) for s in ("Hatchling", "Adult", "Evolved")}
    model = {s: {"Joints": m["Joints"]} for s, m in json.loads(read("design", "Voltide", "Voltide-Kaiju.json")).items()}
    return (table("Body", json.loads(read(folder, "Body.json"))) + table("Raw", raw) + table("Model", model)
            + module("Clips", read("src", "shared", "Kaiju", "Clips.luau")) + module("Strides", read("src", "client", "Strides.luau"))
            + module("Motion", motion) + "local Bodies = {}\n" + chooser + "\n" + read("design", "Voltide", "tests", "Walk.luau"))


if __name__ == "__main__":
    if set(sys.argv[1:]) & {"-h", "--help"}: raise SystemExit(__doc__)
    s = studio.Studio(True)
    try: answer = s.lua(script(), "Edit")
    finally: s.p.terminate()
    print(answer)
    raise SystemExit(0 if "ALL PASS" in answer else 1)
