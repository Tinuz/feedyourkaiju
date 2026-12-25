local shared = game.ReplicatedStorage.FeedYourKaijuShared
local C = require(shared.FeedingConfig)
local Layout = require(shared.Layout)
local resource = require(shared.Biomass)
local Kit = require(script.Parent.Facility.Kit)
local v = Vector3.new
local rng = Random.new()
local Field = {}
-- The one plant: it always grows back, so nobody ever stands still for lack of energy.
Field.Plant = "Organic"

function Field.apply(s, tier)
    s.field = tier
    s.place.set("FieldTier", tier)
    -- Refresh unharvested growth only. Inventory and the press are independent.
    for _, item in s.crops do item:Destroy() end
    s.crops, s.respawn = {}, {}
end

-- The leaves around the harvestable core.
local function plant(s, slot)
    local item = resource(Field.Plant)
    local j = Layout.CropJitter
    local at = Layout.Crops[slot] + v(rng:NextNumber(-j, j), 0, rng:NextNumber(-j, j))
    local leaves = Kit.place("Bush", CFrame.new(0, -.55, 0) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), .74)
    leaves.CanCollide, leaves.CanTouch, leaves.CanQuery, leaves.CastShadow = false, false, false, false
    leaves.Name = "Leaves"
    leaves.Parent = item
    item:PivotTo(s.place.origin * CFrame.new(at))
    item.Parent = s.place.cropsFolder
    return item
end

-- Takes one ripe plant for the Harvest Drone.
function Field.harvest(s, t)
    for slot, item in s.crops do
        s.crops[slot] = nil
        s.respawn[slot] = t + C.Fields[s.field].Respawn
        return item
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
            s.crops[slot] = plant(s, slot)
        elseif item and root and hum and hum.Health > 0 and
            (root.Position - item:GetPivot().Position).Magnitude < C.Field.Radius and collect(s, char, item) then
            s.crops[slot] = nil
            s.respawn[slot] = t + spec.Respawn
        end
    end
end
return Field
