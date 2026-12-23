-- Keeps every player's base equal to their saved progress. sync() compares the modules
-- that stand on the plot with FacilityConfig and builds, extends or replaces the difference.
local ServerStorage = game:GetService("ServerStorage")
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local Config = require(shared.FacilityConfig)
local Layout = require(shared.Layout)
local Build = require(script.Build)
local Modules = require(script.Modules)
local v = Vector3.new
local Facility = {}

-- Hooks for future reveals, sound and VFX: Event(player, moduleId, tier, tierName).
for _, name in {"FacilityModuleUnlocked", "FacilityModuleUpgraded", "FacilityExpansionCompleted"} do
    local event = Instance.new("BindableEvent")
    event.Name = name
    event.Parent = script
    Facility[name] = event.Event
end

local library = ServerStorage:FindFirstChild("FacilityModules") or Instance.new("Folder")
library.Name = "FacilityModules"
library.Parent = ServerStorage

-- Templates stay outside Workspace and are built the first time somebody needs them.
local function template(id, tier)
    local group = library:FindFirstChild(id)
    if not group then
        group = Instance.new("Folder")
        group.Name = id
        group.Parent = library
    end
    local name = tier == 0 and "Site" or "T" .. tier
    local model = group:FindFirstChild(name)
    if not model then
        local b = Build.new(name, tier)
        if tier == 0 then Modules.Site[id](b, Config.ById[id].Site.Text) else Modules[id](b, tier) end
        model = b.model
        model.WorldPivot = CFrame.new(Modules.Anchors[id])
        model.Parent = group
    end
    return model
end
Facility.template = template

local function put(place, id, tier)
    local model = template(id, tier):Clone()
    model.Name = tier == 0 and id .. "Site" or id
    model:PivotTo(place.origin * CFrame.new(Modules.Anchors[id]))
    model.Parent = place.modulesFolder
    return model
end

-- A new wall or machine must never enclose somebody. Move them to the nearest free path.
local refuges = {v(-44, 3.2, 0), v(0, 3.2, 35), v(-49, 3.2, 1), v(0, 3.2, 22), v(42, 3.2, 1), v(0, 3.2, -34)}
local function blocked(at, params)
    for _, part in workspace:GetPartBoundsInBox(at, v(2.6, 4.4, 1.8), params) do
        if part.CanCollide and not part:GetAttribute("Floor") then return true end
    end
    return false
end
local function rescue(place, model)
    local params = OverlapParams.new()
    params.FilterType = Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances = {place.model, place.coast}
    local only = OverlapParams.new()
    only.FilterType = Enum.RaycastFilterType.Include
    only.FilterDescendantsInstances = {model}
    for _, player in game.Players:GetPlayers() do
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not root or not blocked(root.CFrame, only) then continue end
        local here = place.point(root.Position)
        local spots = table.clone(refuges)
        table.sort(spots, function(a, b) return (a - here).Magnitude < (b - here).Magnitude end)
        for _, spot in spots do
            local at = place.origin * CFrame.new(spot)
            if not blocked(at, params) then
                player.Character:PivotTo(CFrame.new(at.Position) * root.CFrame.Rotation)
                break
            end
        end
    end
end

-- Where the owner appears: next to the egg until it hatches, at the entrance after that.
function Facility.entry(place)
    return (place.get("Stage") or 1) == 1 and (place.get("Generation") or 1) == 1 and Layout.FirstSpawn or Layout.Spawn
end

-- The natural island of one slot: a coast that always stands and wild growth for as long as nobody lives there.
-- Both are persistent, so the archipelago is complete on every device from the first second.
function Facility.coast(origin, landmark)
    local function build(name, draw, ...)
        local b = Build.new(name, 1)
        draw(b, ...)
        b.model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
        b.model.WorldPivot = CFrame.identity
        b.model:PivotTo(origin)
        return b.model
    end
    return build("Coast", Modules.coast, landmark), build("Wild", Modules.wild)
end

function Facility.foundation(place)
    local b = Build.new("Foundation", 1)
    Modules.foundation(b)
    b.model.WorldPivot = CFrame.identity
    b.model:PivotTo(place.origin)
    b.model.Parent = place.model
    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "Spawn"
    spawn.Anchored = true
    spawn.CanCollide, spawn.CanTouch, spawn.CanQuery = false, false, false
    spawn.Transparency = 1
    spawn.Neutral = true
    spawn.Duration = 0
    spawn.Size = v(6, .2, 5)
    spawn.CFrame = place.origin * Facility.entry(place)
    spawn.Parent = b.model
    place.spawn = spawn
end

local function facts(s)
    return Config.facts(s.place.get, s.place.get("SeenModule"))
end
Facility.facts = facts

-- silent: a returning player gets the finished base at once, without construction moments.
function Facility.sync(s, silent)
    local place = s.place
    local now = facts(s)
    local jobs = {}
    if place.spawn then place.spawn.CFrame = place.origin * Facility.entry(place) end
    for _, def in Config.Modules do
        local id = def.Id
        local have, want = place.tiers[id] or 0, Config.tier(id, now)
        if want > have then
            place.tiers[id] = want
            table.insert(jobs, {id = id, have = have, want = want, name = def.Tiers[want].Name})
        end
        if Config.site(id, now) and not place.sites[id] then place.sites[id] = put(place, id, 0) end
    end
    if #jobs == 0 then return jobs end
    local function run()
        for i, job in jobs do
            -- The owner may have left while the queue was waiting.
            if place.closed then return end
            local old, site = place.modules[job.id], place.sites[job.id]
            local model = put(place, job.id, job.want)
            place.modules[job.id] = model
            place.set("Module" .. job.id, job.want)
            place.sites[job.id] = nil
            for _, gone in {old or false, site or false} do
                if gone then
                    gone.Name = "Replaced"
                    if silent then gone:Destroy() else task.delay(.35, gone.Destroy, gone) end
                end
            end
            if s.onModule then s.onModule(job.id) end
            if silent then continue end
            rescue(place, model)
            local kind = job.have == 0 and "FacilityModuleUnlocked" or "FacilityModuleUpgraded"
            script[kind]:Fire(s.player, job.id, job.want, job.name)
            place.show(kind, job.id, job.want, job.name)
            if i < #jobs then task.wait(.4) end
        end
        if silent then return end
        script.FacilityExpansionCompleted:Fire(s.player, #jobs)
        place.show("FacilityExpansionCompleted", #jobs)
    end
    if silent then run() else task.spawn(run) end
    return jobs
end

return Facility
