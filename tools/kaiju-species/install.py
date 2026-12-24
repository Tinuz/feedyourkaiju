#!/usr/bin/env python3
"""Puts the uploaded Kaiju together in the open place (Edit): per species a folder in ReplicatedStorage with its growth stages.

  STUDIO_ID=... python3 tools/kaiju-species/install.py [name ...]      without names: Voltide and the eight archetypes

Needs the numbers of upload.py, and Rojo connected (names and folders come from SpeciesRegistry). The egg of every species
is a copy of the egg of Voltide. The first time, the older Voltide is kept in ServerStorage.VoltideFormsOld. Every mesh
is compared with the .json of the build. Saves nothing: use "studio.py save" for that. Can be run again.
"""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, os.path.join(HERE, "..", "studio"))
import studio
sys.path.insert(0, HERE)
BOOK = os.path.join(ROOT, "assets", "upload", "kaiju", "assets.json")
NAMES = ("Voltide", "Mammalian", "Insectoid", "Aquatic", "Avian", "Crustacean", "Botanical", "Alien", "Biomechanical")

BUILD = r'''
local NAME, ID, PLAN = "%s", %s, game:GetService("HttpService"):JSONDecode(%s)
local replicated, server = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local Bases = require(game.ServerScriptService.FeedYourKaijuServer.Kaiju.Bases)
local species
-- Studio remembers what a module gave the first time. A copy gives the table as it is now.
local registry = replicated.FeedYourKaijuShared.Kaiju.SpeciesRegistry
local fresh = registry:Clone()
fresh.Parent = registry.Parent
local ok, list = pcall(require, fresh)
fresh:Destroy()
assert(ok, list)
for _, one in list.List do
    if one.Id == NAME or one.Clips == NAME then species = one end
end
assert(species, NAME .. " has no row in SpeciesRegistry")
local import = game:GetObjects("rbxassetid://" .. ID)
local loose, found = {}, 0
for _, root in import do
    for _, x in root:GetDescendants() do
        if x:IsA("LuaSourceContainer") then error("a script in the asset") end
        if x:IsA("MeshPart") then loose[x.Name] = x found += 1 end
    end
end
local old = replicated.VoltideForms
if not server:FindFirstChild("VoltideFormsOld") then
    local copy = old:Clone()
    copy.Name, copy.Parent = "VoltideFormsOld", server
end
local folder = Instance.new("Folder")
folder.Name = species.Models
local egg = server.VoltideFormsOld.Egg:Clone()
egg.Parent = folder
local count, worst = 0, 0
for i = 2, 4 do
    local stage = species.Stages[i]
    local plan = assert(PLAN[stage.Label], stage.Label)
    for _, plate in plan.Meshes do
        local mesh = assert(loose[plate.Name], plate.Name .. " is not in the asset")
        -- The data never goes below .05, the thinnest a part should be.
        worst = math.max(worst, (mesh.Size:Max(Vector3.one * .05) - Vector3.new(table.unpack(plate.Size))).Magnitude)
        mesh.CollisionFidelity, mesh.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic
        count += 1
    end
    local model = Bases.assemble(stage.Model, function(id) return loose[id] end, plan)
    for _, point in plan.Points or {} do
        assert(not model.Rig:FindFirstChild(point.Name), point.Name)
        local part = Instance.new("Part")
        part.Name, part.Size, part.Transparency = point.Name, Vector3.one * .4, 1
        part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow, part.Massless = false, false, false, false, true
        part.CFrame = CFrame.new(table.unpack(point.At))
        local weld = Instance.new("WeldConstraint")
        weld.Part0, weld.Part1, weld.Parent = model.Rig[point.Joint], part, part
        part.Parent = model.Rig
    end
    for _, name in {"Base", "Chest", "Neck", "Head", "Tail", "ArmL", "ArmR", "ClawL", "ClawR", "Mouth", "Crown"} do
        assert(model.Rig:FindFirstChild(name), stage.Label .. " has no " .. name)
    end
    model.Parent = folder
end
assert(count == found, ("%%d meshes in the asset, %%d in the plan"):format(found, count))
assert(worst < .02, ("asset and plan are of different builds: %%.3f"):format(worst))
for _, model in folder:GetChildren() do
    model:SetAttribute("Archetype", species.Archetype)
    model:SetAttribute("Species", species.Id)
end
for _, root in import do root:Destroy() end
local before = replicated:FindFirstChild(species.Models)
if before then before:Destroy() end
folder.Parent = replicated
-- Species from before this script do not say yet whose colours they have.
if replicated:FindFirstChild("MantyxForms") then
    for _, model in replicated.MantyxForms:GetChildren() do model:SetAttribute("Species", "Mantyx") end
end
return ("%%s -> %%s: %%d stages, %%d meshes, %%.4f off"):format(NAME, species.Id, #folder:GetChildren(), count, worst)'''


def plan(name):
    from upload_files import FILES
    data, body = json.load(open(FILES[name] + ".json")), {}
    if name != "Voltide":
        body = json.load(open(os.path.join(ROOT, "src", "shared", "Kaiju", "Motion", name, "Body.json")))
    keep = ("Joints", "Meshes", "Scale")
    return {s: {**{k: data[s][k] for k in keep}, "Points": body.get(s, {}).get("Points", [])} for s in ("Hatchling", "Adult", "Evolved")}


def main(names):
    book = json.load(open(BOOK))
    for n in names:
        if "asset" not in book.get(n, {}): raise SystemExit("Error: %s has no number, run upload.py first" % n)
    s = studio.Studio(True)
    try:
        for n in names: print(s.lua(BUILD % (n, book[n]["asset"], studio.quote(json.dumps(plan(n), separators=(",", ":")))), "Edit"), flush=True)
        s.lua('game:GetService("ChangeHistoryService"):SetWaypoint("Install the Kaiju") return "ok"', "Edit")
    finally:
        s.p.terminate()


if __name__ == "__main__":
    if set(sys.argv[1:]) & {"-h", "--help"}: raise SystemExit(__doc__)
    main(sys.argv[1:] or NAMES)
