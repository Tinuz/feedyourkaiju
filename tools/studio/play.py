#!/usr/bin/env python3
"""Plays raids by itself in the running game, takes pictures on the way and measures: how fast the world appears, frame rate,
slowest frame, people thrown, crashes, soldiers, and whether everything is back in place at home.

  export STUDIO_ID=<id from list_roblox_studios>
  In Edit, before play start: workspace:SetAttribute("ProgressTest", "a new name")      so no real save is touched
  python tools/studio/studio.py play start
  python tools/studio/play.py "round('Town',1,40)" [out.jpg [pictures [seconds between [seconds before the first]]]]

The plan is Luau. What it can use:
  round(zone, threat, seconds, standStill)   zone: Village Town Palmshore Ironhaven NovaPrime; it returns home by itself
  body('Mantyx 2 1.16', hp)                  species, 1 Adult or 2 Evolved, scale; body(nil) is the own Kaiju again
  foes('Heavy,Relay,Guardian')               only these enemies come, once per round; foes(nil) is the normal round
  scale(zone, 'Voltide 2 1.185', seconds)    scale test: walks to the furthest building, turns round on the way, and measures
                                             how deep visible parts stand in buildings (see play/scale.luau)
  feet(zone, 'Voltide 1 1', seconds)          do its feet slide? straight on, aside, back and while it attacks (play/feet.luau)
  home(3, 1699, seconds)                     the same at home: 2 Hatchling, 3 Adult, 4 Evolved, on the egg of a new save
  @edges                                     losing, dying and leaving while the world loads (play/edges.luau)
All places are open while the plan runs. The save gets its own levels back afterwards. Environment: LONG = longest wait (45 s).
"""
import os, sys, time
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import studio

HOOK = r'''
if not workspace:GetAttribute("ProgressTest") then return "set the workspace attribute ProgressTest first" end
local x = game.ServerScriptService:FindFirstChild("PlayHook")
if not x then
    x = Instance.new("Script")
    x.Name = "PlayHook"
    x.Source = %s
    x.Parent = game.ServerScriptService
end
local limit = os.clock() + 25
while not x:GetAttribute("State") and os.clock() < limit do task.wait(.1) end
return x:GetAttribute("State") or "the hook does not answer"
'''
START = r'''
local p = game.Players.LocalPlayer
local old, told = p.PlayerScripts:FindFirstChild("Tester"), p:FindFirstChild("Told")
if old then old:Destroy() end
if told then told.Value = "" end
local x = Instance.new("LocalScript")
x.Name = "Tester"
x.Source = %s
x.Parent = p.PlayerScripts
return "in"
'''
TOLD = 'local t = game.Players.LocalPlayer:FindFirstChild("Told") return t and t.Value or ""'


def read(name):
    with open(os.path.join(HERE, "play", name), encoding="utf-8") as f: return f.read()


def sheet(files, out, w=900):
    from PIL import Image
    ims = [Image.open(f).convert("RGB") for f in files]
    h, cols = int(w * ims[0].height / ims[0].width), 2 if len(ims) <= 4 else 3
    page = Image.new("RGB", (w * cols, h * ((len(ims) + cols - 1) // cols)))
    for i, im in enumerate(ims): page.paste(im.resize((w, h)), (i % cols * w, i // cols * h))
    page.save(out, quality=88)


def main(a):
    if not a or a[0] in ("-h", "--help"): return print(__doc__)
    plan = read(a[0][1:] + ".luau") if a[0].startswith("@") else a[0]
    out = a[1] if len(a) > 1 else None
    count, gap, first = [float(a[i]) if len(a) > i else d for i, d in ((2, 0), (3, 3), (4, 0))]
    s = studio.Studio(True)
    hooked = s.lua(HOOK % studio.quote(read("hook.luau")), "Server")
    if "hooked" not in str(hooked): raise SystemExit(hooked)
    s.lua(START % studio.quote(read("player.luau").replace("SCALE\nPLAN", read("scale.luau") + (read("feet.luau") if "feet(" in plan or "home(" in plan else "") + plan)), "Client")
    time.sleep(first)
    files = []
    for i in range(int(count)):
        t = time.time()
        files.append("%s_%d.jpg" % (os.path.splitext(out)[0], i))
        s.shot(files[-1], "Client")
        time.sleep(max(0, gap - (time.time() - t)))
    end, told = time.time() + float(os.environ.get("LONG", "45")), ""
    while "DONE" not in told and time.time() < end:
        time.sleep(1.5)
        told = str(s.lua(TOLD, "Client"))
    print(told)
    if files: sheet(files, out)
    if "DONE" not in told: raise SystemExit("still running; raise LONG")


if __name__ == "__main__": main(sys.argv[1:])
