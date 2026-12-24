-- Builds the attack worlds from the uploaded model sets. Runs in Studio (Edit), not in the game:
--   local Build = require(game.ServerStorage.WorldBuild)
--   Build.prepare()          once, after inserting the sets in ServerStorage under their file names
--   Build.cast()             the loose pieces of an attack: people, cars, rubble and Voltide, for the client
--   Build.world("Village")   makes workspace.AttackWorlds.Village again from its plan
--   Build.all()              all of it in one go: brings the sets of Assets in, builds and cleans up
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Shared = ReplicatedStorage:WaitForChild("AttackWorlds")
local Tokens = require(Shared.ArtTokens)
local Worlds = require(Shared.Worlds)
local Manifest = require(script.Manifest)
local Assets = require(script.Assets)

local Build = {}
-- Roblox brings a .glb in with every mesh turned half round.
local IMPORT_TURN = CFrame.Angles(0, math.pi, 0)
-- Neon lights a colour up: the window colour of the palette would turn white.
local GLOW = {Window = Color3.new(.74, .575, .325)}
local SETS = {"common", "harborfields", "willow", "palmshore", "ironhaven", "novaprime", "grounds", "panic"}
local BUILDINGS = {house = true, barn = true, shop = true, brick = true, tower = true, church = true, kiosk = true, hotel = true, warehouse = true}

local function folder(name: string, parent: Instance?): Folder
    local f = Instance.new("Folder")
    f.Name = name
    f.Parent = parent
    return f
end

local function kit()
    return assert(ServerStorage:FindFirstChild("WorldKit"), "Run Build.prepare() first")
end

function Build.prepare()
    local found = {}
    for _, name in SETS do
        local set = ServerStorage:FindFirstChild(name)
        assert(set or name == "panic", "Missing set " .. name)
        for _, part in set and set:GetDescendants() or {} do
            if part:IsA("MeshPart") then found[part.Name] = part end
        end
    end
    local old = ServerStorage:FindFirstChild("WorldKit")
    if old then old:Destroy() end
    local folder = Instance.new("Folder")
    folder.Name = "WorldKit"
    local wrong, count = {}, 0
    for name, info in Manifest do
        for _, row in info.Parts do
            local source = found[row[1]]
            if not source and info.File == "panic" then
                -- Not uploaded yet: a plain block of the same size, turned like an import.
                source = Instance.new("Part")
                source.Name, source.Size = row[1], Vector3.new(row[3], row[4], row[5])
                source:SetAttribute("StandIn", true)
            elseif not source then
                table.insert(wrong, "missing " .. row[1])
                continue
            end
            local want = Vector3.new(row[3], row[4], row[5])
            if (source.Size - want).Magnitude > .05 + want.Magnitude * .002 then
                table.insert(wrong, ("size %s %s instead of %s"):format(row[1], tostring(source.Size), tostring(want)))
            end
            local part = source:Clone()
            part.Anchored = true
            part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
            part.Massless = true
            part.CastShadow = info.File ~= "grounds" and row[2] == ""
            part.Color = Color3.new(1, 1, 1)
            part.Material, part.MaterialVariant = Enum.Material.SmoothPlastic, "Matte" -- no white glare against a low sun
            if part:IsA("MeshPart") then
                part.DoubleSided = true
                local size = math.max(row[3], row[4], row[5])
                part.RenderFidelity = if size > 9 then Enum.RenderFidelity.Precise else Enum.RenderFidelity.Automatic
            end
            if row[2] ~= "" then
                part.Material, part.MaterialVariant = Enum.Material.Neon, ""
                part.Color = GLOW[row[2]] or Tokens.Color[row[2]]
                part:SetAttribute("Glow", row[2])
            end
            part.Parent = folder
            count += 1
            if count % 60 == 0 then task.wait() end
        end
    end
    folder.Parent = ServerStorage
    return count, wrong
end

-- One placed model. A model of one mesh is that mesh, so a village does not double its instance count.
function Build.place(name: string, frame: CFrame, scale: number, grouped: boolean?): (Instance, {BasePart})
    local info = assert(Manifest[name], "Unknown model " .. name)
    local templates = kit()
    local parts = {}
    for _, row in info.Parts do
        local part = templates[row[1]]:Clone()
        part.Size *= scale
        part.CFrame = frame * CFrame.new(row[6] * scale, row[7] * scale, row[8] * scale) * IMPORT_TURN
        table.insert(parts, part)
    end
    if #parts == 1 and not grouped then return parts[1], parts end
    local model = Instance.new("Model")
    model.Name = name
    for _, part in parts do part.Parent = model end
    model.WorldPivot = frame
    return model, parts
end

-- Trees whose crown moves apart from the trunk, once the set with the loose crowns is there.
local function split(name: string): boolean
    local crown = Manifest[name .. "_Crown"]
    local part = crown and kit():FindFirstChild(crown.Parts[1][1])
    return part ~= nil and part:IsA("MeshPart")
end

local function tree(name: string, frame: CFrame, scale: number): (Instance, {BasePart})
    local model = Instance.new("Model")
    model.Name = name
    local parts = {}
    for _, half in {"_Trunk", "_Crown"} do
        local part = Build.place(name .. half, frame, scale) :: BasePart
        part.Name = half:sub(2)
        part.Parent = model
        table.insert(parts, part)
    end
    model.WorldPivot = frame
    return model, parts
end

local CARS = {"CarRed", "CarBlue", "CarWhite", "CarGreen", "Taxi", "Van", "Pickup", "Bus", "Truck", "NovaPod"}

local function numbers(list: {number}): CFrame
    return CFrame.new(table.unpack(list))
end

-- Voltide from the numbers of the game place: one part per mesh, the joints as attributes on folders.
local function voltide(stage: string, data): Model
    local InsertService = game:GetService("InsertService")
    local model = Instance.new("Model")
    model.Name = stage
    for _, j in data.Joints do
        local joint = Instance.new("Configuration")
        joint.Name = j[1]
        joint:SetAttribute("Parent", j[2])
        joint:SetAttribute("Frame", numbers(j[3]))
        if type(j[4]) == "table" then
            joint:SetAttribute("C0", numbers(j[4]))
            joint:SetAttribute("C1", numbers(j[5]))
        end
        joint.Parent = model
    end
    for _, p in data.Parts do
        local part = InsertService:CreateMeshPartAsync("rbxassetid://" .. p[2], Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic)
        part.Name = p[1]
        part.Size, part.CFrame = Vector3.new(table.unpack(p[5])), numbers(p[6])
        part.Color = Color3.fromHex(p[3])
        part.Material = if p[4] == 1 then Enum.Material.Neon else Enum.Material.SmoothPlastic
        part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
        part.Parent = model
    end
    return model
end

function Build.cast()
    local PhysicsService = game:GetService("PhysicsService")
    -- Limbs lie over each other instead of pushing each other away; bodies, cars and walls do bump.
    for _, name in {"Limb", "Body", "Car"} do
        if not PhysicsService:IsCollisionGroupRegistered(name) then PhysicsService:RegisterCollisionGroup(name) end
    end
    PhysicsService:CollisionGroupSetCollidable("Limb", "Limb", false)
    PhysicsService:CollisionGroupSetCollidable("Limb", "Body", false)
    local old = Shared:FindFirstChild("Cast")
    local titans = old and old:FindFirstChild("Titans")
    if titans then titans.Parent = nil end
    if old then old:Destroy() end
    local cast = folder("Cast", nil)
    local people, pieces, cars = folder("People", cast), folder("Pieces", cast), folder("Cars", cast)
    for name, info in Manifest do
        if info.File ~= "panic" or name:find("_Trunk") or name:find("_Crown") then continue end
        local _, parts = Build.place(name, CFrame.identity, 1)
        local part = parts[1] -- a loose piece is one mesh; a lit strip on it stays behind
        part:SetAttribute("Offset", part.CFrame)
        part.CastShadow = not name:find("^P%d") or name:find("Torso") ~= nil or name:find("Thigh") ~= nil
        part.Name = name
        part.Parent = if name:find("^P%d") or name == "Mouth" then people else pieces
    end
    for _, name in CARS do
        local model = Build.place(name, CFrame.identity, 1, true)
        model.Parent = cars
    end
    if not titans then
        titans = folder("Titans", nil)
        for stage, data in require(script.Voltide) do voltide(stage, data).Parent = titans end
    end
    titans.Parent = cast
    cast.Parent = Shared
    return #cast:GetDescendants()
end

function Build.world(id: string)
    local plan, data = require(script.Plans[id]), Worlds[id]
    local all = workspace:FindFirstChild("AttackWorlds") or folder("AttackWorlds", workspace)
    local old = all:FindFirstChild(id)
    if old then old:Destroy() end
    local origin = CFrame.new(data.Origin[1], data.Origin[2], data.Origin[3])
    local world = Instance.new("Model")
    world.Name = id
    world:SetAttribute("DisplayName", data.Name)
    world.Parent = all
    local ground, buildings, props, far, life, solid = folder("Ground", world), folder("Buildings", world), folder("Props", world), folder("Far", world), folder("Life", world), folder("Collision", world)
    for _, name in plan.Ground do
        local _, parts = Build.place(name, origin, 1)
        for _, part in parts do
            part.Parent = ground
        end
    end
    local made = 0
    for i, item in plan.Items do
        local name, kind, flags = item[1], item[7], item[8]
        local building = flags:find("s", 1, true) ~= nil or BUILDINGS[kind] == true
        local at = origin * CFrame.new(item[2], item[3], item[4]) * CFrame.Angles(0, math.rad(item[5]), 0)
        local object, parts
        if split(name) then object, parts = tree(name, at, item[6]) else object, parts = Build.place(name, at, item[6], building) end
        local isFar = flags:find("f", 1, true) ~= nil
        for _, part in parts do
            if isFar or math.max(part.Size.X, part.Size.Y, part.Size.Z) < 1.6 then part.CastShadow = false end
        end
        if kind ~= "" then object:SetAttribute("Kind", kind) end
        if building then
            -- Names stay unique, so a later damage version can point at one building.
            object.Name = ("%s_%03d"):format(name, i)
            local size = parts[1].Size
            object:SetAttribute("Width", math.round(size.X * 10) / 10)
            object:SetAttribute("Height", math.round(size.Y * 10) / 10)
            object:SetAttribute("Depth", math.round(size.Z * 10) / 10)
        end
        object.Parent = if building then buildings elseif isFar then far else props
        made += 1
        if made % 120 == 0 then task.wait() end
    end
    for i, m in data.Movers do
        local cars = m.cars or {m.Model}
        for k, name in cars do
            local x, y, z, t = m.x or m.pts[1], m.y or 0, m.z or m.pts[2], m.t or 0
            local object = Build.place(name, origin * CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(t), 0), m.s or 1, true)
            object.Name = ("%d_%d"):format(i, k)
            object:SetAttribute("Model", name)
            for _, part in object:GetChildren() do
                if name:find("Cloud", 1, true) or name == "Smoke" or name == "Gull" then part.CastShadow = false end
            end
            object.Parent = life
        end
    end
    local function block(name: string, size: Vector3, frame: CFrame)
        local part = Instance.new("Part")
        part.Name = name
        part.Anchored, part.Transparency, part.CastShadow, part.CanTouch = true, 1, false, false
        part.Size, part.CFrame = size, frame
        part.Parent = solid
    end
    for _, r in plan.Floor do
        block("Floor", Vector3.new(r[3] - r[1], 4, r[4] - r[2]), origin * CFrame.new((r[1] + r[3]) / 2, r[5] - 1.92, (r[2] + r[4]) / 2))
    end
    for _, r in plan.Edge do
        block("Edge", Vector3.new(math.max(1, r[3] - r[1]), 24, math.max(1, r[4] - r[2])), origin * CFrame.new((r[1] + r[3]) / 2, 11, (r[2] + r[4]) / 2))
    end
    for _, r in plan.Solid do
        block("Wall", Vector3.new(r[5], r[6], r[7]), origin * CFrame.new(r[1], r[2], r[3]) * CFrame.Angles(0, math.rad(r[4]), 0))
    end
    local spawnAt = Instance.new("Part")
    spawnAt.Name = "SpawnPoint"
    spawnAt.Anchored, spawnAt.Transparency, spawnAt.CanCollide, spawnAt.CanQuery, spawnAt.CanTouch, spawnAt.CastShadow = true, 1, false, false, false, false
    spawnAt.Size = Vector3.new(4, 1, 4)
    spawnAt.CFrame = CFrame.lookAt(origin * Vector3.new(data.Spawn[1], 4, data.Spawn[2]), origin * Vector3.new(data.Square[1], 4, data.Square[2]))
    spawnAt.Parent = world
    world.PrimaryPart = spawnAt
    if id == Worlds.Order[1] and workspace:FindFirstChild("Start") then
        workspace.Start.CFrame = spawnAt.CFrame - Vector3.yAxis * 3.4
        workspace.Start.Transparency, workspace.Start.CanCollide = 1, false
    end
    -- Only holds once the parts hang in the place. The meshes never collide: the boxes in Collision carry the player.
    for i, part in world:GetDescendants() do
        if part:IsA("MeshPart") then part.CollisionFidelity = Enum.CollisionFidelity.Box end
        if i % 800 == 0 then task.wait() end
    end
    return #world:GetDescendants()
end

function Build.all(): string
    local start, told = os.clock(), {}
    local raw = {}
    for name, id in Assets do
        if ServerStorage:FindFirstChild(name) then continue end
        local set = game:GetObjects("rbxassetid://" .. id)[1]
        set.Name = name
        set.Parent = ServerStorage
        table.insert(raw, set)
        task.wait()
    end
    local count, wrong = Build.prepare()
    table.insert(told, ("%d models, %d wrong %s"):format(count, #wrong, table.concat(wrong, "; "):sub(1, 400)))
    table.insert(told, "cast " .. Build.cast())
    for _, id in Worlds.Order do
        table.insert(told, id .. " " .. Build.world(id))
        task.wait()
    end
    for _, set in raw do set:Destroy() end
    require(Shared.Look).apply(Worlds.Order[1])
    table.insert(told, ("%.0f s"):format(os.clock() - start))
    return table.concat(told, "\n")
end

return Build
