#!/usr/bin/env python3
"""Puts the uploaded units together in the open place (Edit): one model per unit, with its joints, muzzles and lights.

  STUDIO_ID=... python3 tools/army/install.py [unit ...]       without units: all fifteen

Needs the numbers of upload.py, and Rojo connected (the rig data comes from src/shared/Army). Units that a raid uses go to
ReplicatedStorage.ArmyModels, the others wait in ServerStorage.ArmyModels, where they cost a player nothing. Saves nothing:
use "studio.py save" for that. Can be run again: a unit takes the place of its older self.
"""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "studio"))
import studio
BOOK = os.path.join(HERE, "..", "..", "assets", "upload", "army", "assets.json")
WAITING = ("Drone", "Elite", "Guardian3", "Gunship", "SiegeTank")  # for a metropolis, which the game does not have yet

BUILD = r'''
local NAME, ID, WAITS = "%s", %s, %s
local storage = game:GetService("ReplicatedStorage")
local shared = storage.FeedYourKaijuShared
local Ragdoll, Art = require(shared.Ragdoll), require(shared.ArtTokens).Color
local data = require(shared.Army[NAME])
local function v3(t) return Vector3.new(t[1], t[2], t[3]) end
local half = CFrame.Angles(0, math.pi, 0)
local loose, found = {}, 0
local import = game:GetObjects("rbxassetid://" .. ID)
for _, root in import do
    for _, x in root:GetDescendants() do
        if x:IsA("LuaSourceContainer") then error("a script in the asset") end
        if x:IsA("MeshPart") then loose[x.Name] = x found += 1 end
    end
end
assert(found == #data.Meshes, ("%%d meshes in the asset, %%d in the data"):format(found, #data.Meshes))
-- A soldier gets the boxes his ragdoll needs; the others a small invisible part per joint.
local model, rig
if data.Ragdoll then
    model = Ragdoll.build(data, nil, CFrame.identity)
    rig = model.Rig
    for _, part in rig:GetChildren() do part.CanQuery, part.CastShadow = false, false end
else
    model, rig = Instance.new("Model"), Instance.new("Folder")
    model.Name, rig.Name, rig.Parent = NAME, "Rig", model
    for _, joint in data.Joints do
        local part = Instance.new("Part")
        part.Name, part.Size, part.Transparency, part.CFrame = joint.Name, Vector3.one * .2, 1, CFrame.new(v3(joint.At))
        part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow, part.Massless = false, false, false, false, true
        part.Anchored = joint.Parent == nil
        if joint.Parent then
            local motor = Instance.new("Motor6D")
            motor.Name, motor.Part0, motor.Part1 = "Motor", rig[joint.Parent], part
            motor.C0 = CFrame.new(v3(joint.At) - rig[joint.Parent].Position)
            motor.Parent = part
        end
        part.Parent = rig
    end
end
local body = Instance.new("Folder")
body.Name, body.Parent = "Body", model
local worst = 0
for _, plan in data.Meshes do
    local mesh = assert(loose[plan.Name], plan.Name .. " is not in the asset")
    -- The data never goes below .05, the thinnest a part should be.
    worst = math.max(worst, (mesh.Size:Max(Vector3.one * .05) - v3(plan.Size)).Magnitude)
    mesh.CFrame = CFrame.new(v3(plan.Center)) * half
    mesh.CollisionFidelity, mesh.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic
    mesh.Anchored, mesh.CanCollide, mesh.CanTouch, mesh.CanQuery, mesh.Massless = false, false, false, false, true
    mesh.Material, mesh.Color = Enum.Material.SmoothPlastic, Art.Hull
    if plan.Light then
        -- Without a picture a lamp takes the colour the game gives it.
        mesh:ClearAllChildren()
        mesh.TextureID, mesh.Material, mesh.CastShadow = "", Enum.Material.Neon, false
        mesh.Color = if NAME == "Relay" and plan.Joint ~= "Base" then Art.Lab:Lerp(Art.Ink, .25) else Art.Feed:Lerp(Art.LavaCore, .3)
    end
    local weld = Instance.new("WeldConstraint")
    weld.Part0, weld.Part1, weld.Parent = rig[plan.Joint], mesh, mesh
    mesh.Parent = body
end
assert(worst < .02, ("asset and data are of different builds: %%.3f"):format(worst))
for name, mark in data.Marks do
    local at = Instance.new("Attachment")
    at.Name, at.Parent = name, rig[mark.Joint]
    at.WorldPosition = v3(mark.At)
end
-- The shapes look along +Z, an enemy in the game along -Z: its pivot stands on the ground and looks out over its nose.
model.PrimaryPart = rig.Base
rig.Base.PivotOffset = rig.Base.CFrame:Inverse() * half
for _, root in import do root:Destroy() end
for _, place in {storage, game:GetService("ServerStorage")} do
    local old = place:FindFirstChild("ArmyModels")
    if old and old:FindFirstChild(NAME) then old[NAME]:Destroy() end
end
local place = if WAITS then game:GetService("ServerStorage") else storage
local folder = place:FindFirstChild("ArmyModels") or Instance.new("Folder")
folder.Name, folder.Parent = "ArmyModels", place
model.Parent = folder
local joints = 0
for _ in rig:GetChildren() do joints += 1 end
return ("%%s: %%d meshes, %%d joints, %%.4f off, in %%s"):format(NAME, found, joints, worst, place.Name)'''


def main(a):
    book = json.load(open(BOOK))
    names = a or sorted(book)
    for n in names:
        if "asset" not in book.get(n, {}): raise SystemExit("Error: %s has no number, run upload.py first" % n)
    s = studio.Studio(True)
    try:
        for n in names: print(s.lua(BUILD % (n, book[n]["asset"], "true" if n in WAITING else "false"), "Edit"), flush=True)
        s.lua('game:GetService("ChangeHistoryService"):SetWaypoint("Install the army") return "ok"', "Edit")
    finally:
        s.p.terminate()


if __name__ == "__main__":
    if set(sys.argv[1:]) & {"-h", "--help"}: raise SystemExit(__doc__)
    main(sys.argv[1:])
