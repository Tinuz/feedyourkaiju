-- Installs the uploaded meshes in ServerStorage. Run in Studio (Edit) after inserting an asset:
--   Facility Low Poly    74245763916715 -> ServerStorage.FacilityLowPolyImport    -> FacilityLowPoly
--   Facility Archipelago 80323955340006 -> ServerStorage.FacilityArchipelagoImport -> FacilityArchipelago
-- After uploading a new version of a file, Studio may still insert the previous one. This gets the newest:
--   local id = game:GetService("InsertService"):GetLatestAssetVersionAsync(80323955340006)
--   local model = game:GetService("InsertService"):LoadAssetVersion(id)
-- Everything a client draws itself (food, plants, clouds, far islands, reef, small life) is also copied
-- to ReplicatedStorage.FacilityArt. Installing one set replaces only the copies of that set.
-- ServerStorage.FacilityKit holds six plain shapes from two earlier uploads: Ring, TankGlass, Gear, Sign
-- and SignRim (Facility Bricks 130522474378065) and Coral01 (Facility Nature 78285946388655).
local storage = game:GetService("ServerStorage")
-- What clients draw, per set.
local client = {
    FacilityLowPoly = {"^Meal", "^Plant", "^Cloud", "^PalmFar$", "^Crag[BCD]$", "^Crate$", "^SeaTile$", "^Bollard$"},
    -- Not here: landscape and furniture that the server places.
    FacilityArchipelago = {"."},
}
local server = {Shallows = true, ReefWater = true, ReefFloor = true, SeaField = true, PalmTrunk = true, PalmCrown = true, PalmLeanTrunk = true,
    PalmLeanCrown = true, Bromelia = true, ObservatoryBase = true, DronePad = true, Pool = true}
local done = {}
for from, to in {FacilityLowPolyImport = "FacilityLowPoly", FacilityArchipelagoImport = "FacilityArchipelago"} do
    local import = storage:FindFirstChild(from)
    if not import then continue end
    local kit = Instance.new("Folder")
    kit.Name = to
    local count = 0
    for _, part in import:GetDescendants() do
        if not part:IsA("MeshPart") then continue end
        local mesh = part:Clone()
        mesh:ClearAllChildren()
        mesh.Anchored = true
        mesh.CanTouch = false
        -- Modules bring their own simple colliders. A hull tells the camera which large mesh hides the player.
        local size = mesh.Size
        mesh.CollisionFidelity = if to == "FacilityLowPoly" and math.max(size.X, size.Y, size.Z) > 6.4 then Enum.CollisionFidelity.Hull else Enum.CollisionFidelity.Box
        -- Landscape and horizon never swap to a coarser version: that shows as a jump in the silhouette.
        local whole = false
        for _, pattern in {"^City", "^Volcano$", "^Lava[BC]", "Isle$", "^Spire", "^BayRidge$", "^SeaField$", "^Shallows$"} do whole = whole or mesh.Name:find(pattern) ~= nil end
        mesh.RenderFidelity = if whole then Enum.RenderFidelity.Precise else Enum.RenderFidelity.Automatic
        mesh.Material = Enum.Material.SmoothPlastic
        mesh.Color = Color3.new(1, 1, 1)
        mesh.CFrame = CFrame.identity
        mesh.Parent = kit
        count += 1
    end
    local old = storage:FindFirstChild(to)
    if old then old:Destroy() end
    kit.Parent = storage
    local shared = game.ReplicatedStorage:FindFirstChild("FacilityArt") or Instance.new("Folder")
    shared.Name = "FacilityArt"
    for _, mesh in kit:GetChildren() do
        local copy = shared:FindFirstChild(mesh.Name)
        if copy then copy:Destroy() end
        if server[mesh.Name] then continue end
        for _, pattern in client[to] do
            if mesh.Name:find(pattern) then
                local part = mesh:Clone()
                part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
                part.Parent = shared
                break
            end
        end
    end
    shared.Parent = game.ReplicatedStorage
    import:Destroy()
    table.insert(done, to .. " " .. count)
end
game:GetService("ChangeHistoryService"):SetWaypoint("Install facility meshes")
return table.concat(done, ", ")
