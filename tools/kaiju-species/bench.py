#!/usr/bin/env python3
"""Every species next to each other in a running playtest, drawn by the code of the game: its colours, its motion, its size.
Only on this screen and high above the island; nothing is saved.

  STUDIO_ID=... python3 tools/kaiju-species/bench.py OUT.jpg STAGE LOOK ACT [species ...]
  STAGE 1-4, LOOK such as Tide/Wild or Magma/Golden, ACT idle, walk, roar, 1, 2 or 3 (an attack at its blow) or 1u, 2u, 3u (raised)
  python3 tools/kaiju-species/bench.py away
"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "studio"))
import studio

LUA = r'''
local old = workspace:FindFirstChild("KaijuBench") if old then old:Destroy() end
if STAGE == 0 then return "gone" end
local client, shared = game.ReplicatedStorage.FeedYourKaijuClient, game.ReplicatedStorage.FeedYourKaijuShared
local Bodies, Looks, Moves = require(client.Bodies), require(client.Looks), require(client.RiftbreakerMoves)
local RC, Species = require(shared.RampageConfig), require(shared.Kaiju.SpeciesRegistry)
local folder = Instance.new("Folder") folder.Name = "KaijuBench" folder.Parent = workspace
local floor = Instance.new("Part") floor.Anchored = true floor.Size = Vector3.new(700, 1, 220) floor.Position = Vector3.new(0, 899.5, 0) floor.Color = Color3.fromHex("9AA48C") floor.Parent = folder
local only = {ONLY}
local list = {}
for _, one in Species.List do if #only == 0 or table.find(only, one.Id) then table.insert(list, one) end end
local gap, out = ({9, 16, 46, 56})[STAGE], {}
for i, one in list do
    local body = Bodies.of(one.Id)
    local spec = body.Stages[STAGE]
    local model = body.Models[spec.Model]:Clone()
    local scale = if STAGE == 1 then 1 else spec.Max
    model:ScaleTo(scale)
    Looks.apply(model, LOOK)
    model:PivotTo(CFrame.new((i - (#list + 1) / 2) * gap, 900, 0))
    local motors = {}
    for _, p in model.Rig:GetChildren() do motors[p.Name] = p:FindFirstChild("Motor") end
    model.Parent = folder
    local m = body.Motion
    local pose = m.pose(STAGE, 1.1, 0, ACT == "roar" and 1 or 0)
    local index = tonumber(ACT:match("^%d"))
    if ACT == "walk" and m.walk then m.walk(pose, STAGE, 5, 1, scale) end
    local strike
    if index and STAGE > 2 then
        local def = RC.Attacks[index]
        local t = def.Wind * (if ACT:find("u") then .72 else 1.02)
        if m.attack then m.attack(pose, STAGE, index, t, def, 0) else strike = {Moves.of(STAGE)[def.Move], t / def.Wind} end
    end
    -- Again and again, because the game itself clears what is not animated.
    task.spawn(function() while model.Parent do
        Bodies.apply(motors, pose, scale)
        if strike then Moves.apply(strike[1], motors, strike[1].impact * strike[2]) end
        game:GetService("RunService").PreSimulation:Wait() end end)
    task.wait()
end
task.wait(.6)
for _, model in folder:GetChildren() do
    if model:IsA("Model") then
        local low = math.huge
        for _, p in model:GetDescendants() do if p:IsA("MeshPart") then
            for _, x in {-1, 1} do for _, y in {-1, 1} do for _, z in {-1, 1} do low = math.min(low, (p.CFrame * (p.Size / 2 * Vector3.new(x, y, z))).Y - 900) end end end end end
        table.insert(out, ("%s %s low %.1f"):format(model:GetAttribute("Species"), model.Name, low))
    end
end
return table.concat(out, "\n")'''


def main(a):
    if a[:1] == ["away"]: a = ["", "0", "", ""]
    if len(a) < 4: raise SystemExit(__doc__)
    s = studio.Studio(True)
    try:
        code = LUA.replace("STAGE", a[1]).replace("LOOK", '"%s"' % a[2]).replace("ACT", '("%s")' % a[3]).replace("ONLY", ",".join('"%s"' % x for x in a[4:]))
        # The loop that holds the pose must outlive this command: a script of its own.
        print(s.lua('local x=Instance.new("LocalScript") x.Name="Bench" x.Source=%s local v=Instance.new("StringValue") v.Name="Out" v.Parent=x x.Parent=game.Players.LocalPlayer.PlayerScripts '
                    'local t=os.clock() while v.Value=="" and os.clock()-t<20 do task.wait(.1) end return v.Value'
                    % studio.quote("script.Out.Value=(function() local ok,r=xpcall(function() " + code + "\nend,debug.traceback) return tostring(r) end)()"), "Client"))
        if a[0]:
            n = len(a) - 4 or 10
            half = {1: 5, 2: 9, 3: 25, 4: 30}[int(a[1])] * n
            far = half * 1.02 + 20
            s.shot(a[0], "Client", "%g,%g,%g" % (far * .28, 900 + far * .3, far), "0,%g,0" % (900 + half * .1))
    finally:
        s.p.terminate()


if __name__ == "__main__":
    main(sys.argv[1:])
