-- Short construction moment for a new or upgraded module: parts drop into place, an energy
-- ring sweeps the site, one sound. It never blocks input and skips itself when far away.
-- Later reveals can listen to FacilityFX.Built(moduleId, tier, tierName, unlocked, model).
local Run = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.FeedYourKaijuShared.FacilityConfig)
local MyPlot = require(script.Parent.MyPlot)
local KaijuFX = require(script.Parent.KaijuFX)
local Now = require(script.Parent.Reveal.Now)
local FX = {}
local built = Instance.new("BindableEvent")
FX.Built = built.Event
local Role = require(game.ReplicatedStorage.FeedYourKaijuShared.ArtTokens).Role
local tint = {Field = Role.Harvest, Processor = Role.Power, Storage = Role.Upgrade, Turbo = Role.Power, Station = Role.Power, Habitat = Role.Harvest,
    Hatchery = Role.Research, Gate = Role.Upgrade, Intake = Role.Upgrade, Workshop = Role.Upgrade, Lab = Role.Research, Grounds = Role.Power}

local folder = Instance.new("Folder")
folder.Name = "ConstructionFX"
folder.Parent = workspace
local play = KaijuFX.soundBank(folder, {
    Build = {82235785832022, .22, 1.35},
    Power = {77174423806230, .3, 1.3},
})

local DROP, RISE, SPREAD = 6, .34, .75
local function assemble(model)
    local parts, low, high = {}, math.huge, -math.huge
    for _, part in model:GetDescendants() do
        if part:IsA("BasePart") and part.Transparency < 1 and not part:GetAttribute("Floor") then
            table.insert(parts, part)
            low, high = math.min(low, part.Position.Y), math.max(high, part.Position.Y)
        end
    end
    local center = model:GetPivot().Position
    local items = {}
    for _, part in parts do
        local away = Vector3.new(part.Position.X - center.X, 0, part.Position.Z - center.Z).Magnitude
        table.insert(items, {part = part, final = part.CFrame, solid = part.CanCollide, still = part:GetAttribute("Spin") ~= nil or part:GetAttribute("Hinge") ~= nil,
            at = SPREAD * math.clamp(.6 * (part.Position.Y - low) / math.max(1, high - low) + .4 * away / 45, 0, 1)})
        -- The invisible colliders keep working; falling bricks must not push the player.
        part.CanCollide = false
        part.LocalTransparencyModifier = 1
    end
    local start = os.clock()
    local connection
    connection = Run.Heartbeat:Connect(function()
        local t = os.clock() - start
        local moved, frames = {}, {}
        local finished = t > SPREAD + RISE
        for _, item in items do
            local part = item.part
            if item.done or not part.Parent then continue end
            local u = math.clamp((t - item.at) / RISE, 0, 1)
            if u <= 0 then continue end
            part.LocalTransparencyModifier = 1 - math.min(1, u * 2)
            if not item.still then
                local e = 1 - (1 - u) ^ 3
                table.insert(moved, part)
                table.insert(frames, item.final + Vector3.new(0, DROP * (1 - e), 0))
            end
            if u >= 1 then
                item.done = true
                part.CanCollide = item.solid
            end
        end
        if #moved > 0 then workspace:BulkMoveTo(moved, frames, Enum.BulkMoveMode.FireCFrameChanged) end
        if finished then connection:Disconnect() end
    end)
end

local function sweep(position, radius, color)
    for i = 0, 1 do
        task.delay(i * .3, function()
            KaijuFX.shockwave(folder, position + Vector3.new(0, .8 + i * 1.5, 0), radius, color)
        end)
    end
end

-- Watches one plot. announce(tierName, text, unlocked) is only passed for the player's own plot.
function FX.watch(state, announce)
    local waiting = 0
    -- A building that arrives during a reveal waits for the end of it, and then has its own moment.
    local function wait(id, tier, unlocked)
        if Now.Plot ~= state then return end
        waiting += 1
        local turn = waiting
        local covered = {}
        while Now.Plot == state do
            local modules = unlocked and not next(covered) and MyPlot.folder(state, "Modules")
            for _, child in modules and modules:GetChildren() or {} do
                if child.Name ~= id or child:GetAttribute("Tier") ~= tier then continue end
                for _, part in child:GetDescendants() do if part:IsA("BasePart") then covered[part] = part.LocalTransparencyModifier part.LocalTransparencyModifier = 1 end end
            end
            task.wait()
        end
        task.wait(.35 + .42 * (turn - 1))
        waiting -= 1
        for part, old in covered do part.LocalTransparencyModifier = old end
    end
    local function present(event, id, tier, name)
        local unlocked = event == "FacilityModuleUnlocked"
        local spec = Config.ById[id].Tiers[tier]
        wait(id, tier, unlocked)
        if announce and spec.Text then announce(name, spec.Text, unlocked) end
        local camera = workspace.CurrentCamera
        local origin = state:GetAttribute("Origin")
        if (camera.CFrame.Position - origin.Position).Magnitude > 260 then return end
        local modules = MyPlot.folder(state, "Modules")
        local model
        local limit = os.clock() + 3
        while modules and os.clock() < limit do
            for _, child in modules:GetChildren() do
                if child.Name == id and child:GetAttribute("Tier") == tier then model = child end
            end
            if model then break end
            task.wait()
        end
        if not model then return end
        assemble(model)
        local size = model:GetExtentsSize()
        if id ~= "Grounds" then sweep(model:GetPivot().Position, math.clamp(math.max(size.X, size.Z) * .5, 7, 34), tint[id] or Role.Power) end
        if announce then
            play("Build")
            task.delay(.7, play, "Power")
        end
        built:Fire(id, tier, name, unlocked, model)
    end
    state:WaitForChild("Interaction").OnClientEvent:Connect(function(event, ...)
        if event == "FacilityModuleUnlocked" or event == "FacilityModuleUpgraded" then task.spawn(present, event, ...) end
    end)
end

return FX
