-- Installs the four stages of a species. Run in Studio (Edit) after inserting design/Kaiju-Species/<Name>/<Name>.glb as
-- ServerStorage.SpeciesImport, with its Manifest.json beside it as a ModuleScript or StringValue named Manifest, and
-- with Rojo connected. Builds ReplicatedStorage.<Models> with one model per stage, as SpeciesRegistry names them.
local SPECIES = "Mantyx"
local storage, replicated = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local Bases = require(game.ServerScriptService.FeedYourKaijuServer.Kaiju.Bases)
local species = require(replicated.FeedYourKaijuShared.Kaiju.SpeciesRegistry).ById[SPECIES]
local import = assert(storage:FindFirstChild("SpeciesImport"), "Insert the asset as ServerStorage.SpeciesImport first")
local source = import.Manifest
local manifest = if source:IsA("StringValue") then game:GetService("HttpService"):JSONDecode(source.Value) else require(source)
local meshes, wrong, count = {}, {}, 0
for _, part in import:GetDescendants() do if part:IsA("MeshPart") then meshes[part.Name] = part end end
local folder = Instance.new("Folder")
folder.Name = species.Models
for _, stage in species.Stages do
    local plan = assert(manifest[stage.Model], stage.Model)
    for _, plate in plan.Meshes do
        local mesh = assert(meshes[plate.Name], plate.Name .. " is not in the asset")
        -- A different size means that the asset and the manifest come from different builds.
        local gap = (mesh.Size - Vector3.new(table.unpack(plate.Size))).Magnitude
        if gap > .1 then table.insert(wrong, ("%s differs %.2f"):format(plate.Name, gap)) end
        mesh.CollisionFidelity, mesh.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic
        count += 1
    end
    local model = Bases.assemble(stage.Model, function(id) return meshes[id] end, plan)
    model:SetAttribute("Archetype", species.Archetype)
    model.Parent = folder
end
assert(#wrong == 0, "Asset and manifest do not match: " .. table.concat(wrong, ", "))
local old = replicated:FindFirstChild(species.Models)
if old then old:Destroy() end
folder.Parent = replicated
import:Destroy()
game:GetService("ChangeHistoryService"):SetWaypoint("Install " .. SPECIES)
return ("%d models, %d meshes"):format(#folder:GetChildren(), count)
