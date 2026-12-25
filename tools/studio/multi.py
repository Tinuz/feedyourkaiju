#!/usr/bin/env python3
"""Four players in one test, by itself: plays a scene of design/Feed-Your-Kaiju-Multiplayer/tests/_Scenes.luau and prints the
report. Puts the test scripts in the place, and takes them out again afterwards. No playtest may run.

  export STUDIO_ID=<id>
  python tools/studio/multi.py SCENE [save name]
  scenes: mixed (attack, feed and buy at the same time), lineage (Titans and new eggs), bots, reuse, storage, paths, cycles,
          views, fresh
The players start with the saves of tests/_Saves.luau, in a test store with a new name. Most scenes take two to eight
minutes, so run it in the background. The place is not saved.
"""
import os, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from studio import ROOT, Studio, quote  # noqa: E402

TESTS = "design/Feed-Your-Kaiju-Multiplayer/tests/"
SERVER, CLIENT = "game.ServerScriptService.FeedYourKaijuServer", "game.ReplicatedStorage.FeedYourKaijuClient"
# "Client": a Script with RunContext Client. A LocalScript does not run in ReplicatedStorage.
FILES = [
    ("Script", "_QA", SERVER, TESTS + "_QA.server.luau"), ("ModuleScript", "_Scenes", SERVER, TESTS + "_Scenes.luau"),
    ("ModuleScript", "_Checks", SERVER, "design/P-D04/Checks.luau"), ("Client", "_QAClient", CLIENT, TESTS + "_QA.client.luau"),
    ("ModuleScript", "_Player", CLIENT, "design/Core-Loop/Player.luau"), ("ModuleScript", "_Fight", CLIENT, "design/Core-Loop/Fight.luau"),
]
CLEAN = "\n".join('do local old=%s:FindFirstChild("%s") if old then old:Destroy() end end' % (place, name) for _, name, place, _ in FILES)


def main(a):
    if not a or a[0] in ("-h", "--help"): return print(__doc__)
    put = []
    for kind, name, place, path in FILES:
        with open(os.path.join(ROOT, path), encoding="utf-8") as f:
            put.append('do local s=Instance.new("%s") %s s.Name="%s" s.Source=%s s.Parent=%s end' % (
                "Script" if kind == "Client" else kind, "s.RunContext=Enum.RunContext.Client" if kind == "Client" else "", name, quote(f.read()), place))
    with open(os.path.join(ROOT, TESTS + "_Saves.luau"), encoding="utf-8") as f: saves = f.read()
    name = a[1] if len(a) > 1 else "MULTI_%s_%d" % (a[0], time.time())
    s = Studio()
    try:
        # With a word in front: an empty answer comes back as two quotes, and any text at all means a test save.
        old = s.lua('return "name:" .. (workspace:GetAttribute("ProgressTest") or "")', "Edit").strip()[5:]
        s.lua(CLEAN + "\n" + "\n".join(put) + '\nworkspace:SetAttribute("ProgressTest",%s) return "ready"' % quote(name), "Edit")
        s.lua("return (function()\n%s\nend)()(%s,%s)" % (saves, quote(a[0]), quote(name)), "Edit")
        try:
            report = s.lua('local ok,r=pcall(function() return game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(4,%s) end) return tostring(r)' % quote(a[0]), "Edit", 840)
        finally:
            s.lua(CLEAN + '\nworkspace:SetAttribute("ProgressTest",%s) return "clean"' % (quote(old) if old else "nil"), "Edit")
    finally:
        s.p.terminate()
    print(report)
    raise SystemExit(0 if "SCENE PASSED" in report else 1)


if __name__ == "__main__": main(sys.argv[1:])
