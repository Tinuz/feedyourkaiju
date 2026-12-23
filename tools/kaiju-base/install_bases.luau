-- Installs the uploaded base models. Run in Studio (Edit) after inserting design/Kaiju-Base/KaijuBases.glb as
-- ServerStorage.KaijuBasesImport, with Rojo connected. Builds one model per archetype in ServerStorage.KaijuBases.
-- After uploading a new version of the file, Studio may still insert the previous one. This gets the newest:
--   local id = game:GetService("InsertService"):GetLatestAssetVersionAsync(assetId)
--   local model = game:GetService("InsertService"):LoadAssetVersion(id)
local storage = game:GetService("ServerStorage")
local Bases = require(game.ServerScriptService.FeedYourKaijuServer.Kaiju.Bases)
local import = assert(storage:FindFirstChild("KaijuBasesImport"), "Insert the asset as ServerStorage.KaijuBasesImport first")
local meshes, count = {}, 0
for _, part in import:GetDescendants() do
    if part:IsA("MeshPart") then meshes[part.Name] = part end
end
local folder = Instance.new("Folder")
folder.Name = "KaijuBases"
local wrong = {}
for name, plan in Bases.Manifest do
    for _, plate in plan.Meshes do
        local mesh = assert(meshes[plate.Name], plate.Name .. " is not in the asset")
        -- A different size means that the asset and the manifest come from different builds.
        local gap = (mesh.Size - Vector3.new(table.unpack(plate.Size))).Magnitude
        if gap > .1 then table.insert(wrong, ("%s differs %.2f"):format(plate.Name, gap)) end
        mesh.CollisionFidelity, mesh.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic
        count += 1
    end
end
assert(#wrong == 0, "Asset and manifest do not match: " .. table.concat(wrong, ", "))
for name in Bases.Manifest do Bases.assemble(name, function(id) return meshes[id] end).Parent = folder end
local old = storage:FindFirstChild("KaijuBases")
if old then old:Destroy() end
folder.Parent = storage
import:Destroy()
game:GetService("ChangeHistoryService"):SetWaypoint("Install Kaiju base models")
return ("%d models, %d meshes"):format(#folder:GetChildren(), count)
