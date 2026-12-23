local shared = game.ReplicatedStorage.FeedYourKaijuShared
local C = require(shared.FeedingConfig)
local Layout = require(shared.Layout)
local resource = require(shared.Biomass)
local Kit = require(script.Parent.Facility.Kit)
local v = Vector3.new
local rng = Random.new()
local Field = {}

function Field.apply(s, tier)
    local spec = C.Fields[tier]
    s.field = tier
    s.place.set("FieldTier", tier)
    -- Refresh unharvested growth only. Inventory and the processor are independent.
    for _, item in s.crops do item:Destroy() end
    s.crops, s.respawn = {}, {}
    s.first = not s.seed and spec.Unlock or nil
end

-- The plant the owner chose, or nothing for the field's own mix (its best plant most of the time).
local function chosen(s)
    local list = C.seeds(s.field, s.tier)
    if s.seed and s.seed ~= list[1] and table.find(list, s.seed) then return s.seed, list end
end

local function sample(spec)
    local total = 0
    for _, w in spec.Weights do total += w end
    local roll = rng:NextInteger(1, total)
    for kind, w in spec.Weights do
        roll -= w
        if roll <= 0 then return kind end
    end
end

-- What grows on a bed. A field ahead of the processor may show its new plant, but only a few:
-- hands full of plants that cannot be cooked yet would make the upgrade a step back.
function Field.pick(s, slot, spec)
    local seed, list = chosen(s)
    if seed then
        return if seed == "Mix" then list[(slot - 1) % (#list - 1) + 1] else seed
    end
    local kind = s.first or (slot == 1 and "Organic" or slot == 2 and s.field == 3 and "Mutated" or sample(spec))
    if C.recipe(kind, s.tier) then return kind end
    local waiting = 0
    for _, held in s.materials do if not C.recipe(held, s.tier) then waiting += 1 end end
    for _, item in s.crops do if not C.recipe(item.Name, s.tier) then waiting += 1 end end
    if waiting < C.WaitingPlants then return kind end
    for tier = s.field, 1, -1 do
        local usable = C.Fields[tier].Name
        if C.recipe(usable, s.tier) then return usable end
    end
end

-- The plant around the harvestable core, so each material has its own silhouette. {mesh, scale}
local foliage = {Organic = {"Bush", .74}, Mutated = {"Agave", .86}, Thermal = {"PlantThermal", 1.9}}
local function spawnResource(s, slot, spec)
    local kind = Field.pick(s, slot, spec)
    s.first = nil
    local item = resource(kind)
    local j = Layout.CropJitter
    local at = Layout.Crops[slot] + v(rng:NextNumber(-j, j), 0, rng:NextNumber(-j, j))
    local leaves = Kit.place(foliage[kind][1], CFrame.new(0, -.55, 0) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), foliage[kind][2])
    leaves.CanCollide, leaves.CanTouch, leaves.CanQuery, leaves.CastShadow = false, false, false, false
    leaves.Name = "Leaves"
    leaves.Parent = item
    item:PivotTo(s.place.origin * CFrame.new(at))
    item.Parent = s.place.cropsFolder
    return item
end

-- Another plant from now on. Ripe beds change at once and empty beds keep their time, so nothing is won.
function Field.sow(s, seed)
    s.seed = seed
    s.first = nil
    s.place.set("Seed", seed)
    for slot, item in s.crops do
        item:Destroy()
        s.crops[slot] = spawnResource(s, slot, C.Fields[s.field])
    end
end
-- Takes one ripe plant the processor can cook, for the Harvest Drone.
function Field.harvest(s, t)
    for slot, item in s.crops do
        if C.recipe(item.Name, s.tier) then
            s.crops[slot] = nil
            s.respawn[slot] = t + C.Fields[s.field].Respawn
            return item
        end
    end
end

function Field.update(s, t, collect)
    -- A new player looks at the egg first. Later eggs do not stop the field.
    if s.stage == 1 and s.gen == 1 then return end
    local spec = C.Fields[s.field]
    local char = s.player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    for slot = 1, spec.Count do
        local item = s.crops[slot]
        if not item and t >= (s.respawn[slot] or 0) then
            s.crops[slot] = spawnResource(s, slot, spec)
        elseif item and not s.busy and root and hum and hum.Health > 0 and
            (root.Position - item:GetPivot().Position).Magnitude < C.Field.Radius and collect(s, char, item) then
            s.crops[slot] = nil
            s.respawn[slot] = t + spec.Respawn
        end
    end
end
return Field
