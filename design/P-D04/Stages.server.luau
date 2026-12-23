-- Test bench: puts facilities of chosen development stages on free plots next to the player.
-- It uses the real modules, field and processor, but no profile: nothing here is ever saved.
-- Copy to src/server/_QA.server.luau, set the Workspace attribute PreviewStages (for example
-- "1,2,3,6") and start a playtest. Remove the copy afterwards. See TEST-REPORT.md.
if not game:GetService("RunService"):IsStudio() then return end
local wanted = workspace:GetAttribute("PreviewStages")
if not wanted or wanted == "" then return end
local server = script.Parent
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local C, Layout = require(shared.FeedingConfig), require(shared.Layout)
local Plots, Facility = require(server.Plots), require(server.Facility)
local Field, Processor = require(server.Field), require(server.Processor)
local think = require(server.Behaviour)

-- One entry per moment in the progression. Every tier of every module occurs at least once.
local presets = {
    {name = "Research Outpost", xp = 0, stage = 1},
    {name = "First upgrades", xp = 300, storage = true},
    {name = "Operations", xp = 990, storage = true, speed = true, loot = {Scrap = 5, Cell = 2}},
    {name = "Operations II", xp = 1500, storage = true, speed = true, tier = 2, field = 2, loot = {Scrap = 7, Cell = 3}},
    {name = "Laboratory", xp = 2100, storage = true, speed = true, tier = 3, field = 2, chip = true, loot = {Scrap = 8, Cell = 5, Module = 2, Core = 1}},
    {name = "Complete complex", xp = 3200, storage = true, speed = true, tier = 3, field = 3, chip = true, loot = {Scrap = 8, Cell = 8, Module = 6, Core = 4}},
}

local function build(index)
    local p = presets[index]
    local values = {}
    local owner = {Name = p.name}
    function owner:SetAttribute(k, v) values[k] = v end
    function owner:GetAttribute(k) return values[k] end
    for k, n in p.loot or {} do values["Cargo" .. k] = n end
    values.SeenModule = p.chip
    local place = assert(Plots.claim(owner), "no free plot")
    local s = {player = owner, place = place, xp = p.xp, stage = p.stage or C.stage(p.xp), field = p.field or 1, tier = p.tier or 1,
        speed = p.speed == true, storage = p.storage == true, crops = {}, respawn = {}, input = {}, stock = {}, materials = {}, bag = {}, seen = {}}
    for k, v in {XP = s.xp, Materials = 0, ReadyPlants = 0, NextFood = "", Stored = 0, Carried = 0, Busy = false, NextAt = 0, Mood = "Idle",
        Goal = Vector3.zero, Credits = 0, Speed = s.speed, Storage = s.storage, Tier = s.tier} do place.set(k, v) end
    s.spec = C.machine(s.tier, s.speed, s.storage)
    Field.apply(s, s.field)
    place.set("Stage", s.stage)
    Facility.foundation(place)
    Facility.sync(s, true)
    local plant, meal = C.Fields[s.tier].Name, C.Recipes[C.Fields[s.tier].Name]
    local input, stock = {}, {}
    if s.stage > 1 then
        for _ = 1, 8 do table.insert(input, plant) end
        for _ = 1, math.min(6, s.spec.Capacity) do table.insert(stock, meal) end
    end
    Processor.restore(s, {input = input, stock = stock})
    Facility.cargo(s)
    Facility.screens(s)
    place.state:SetAttribute("Preview", index)
    -- The client only draws a Kaiju for a real player.
    place.set("OwnerId", game.Players:GetPlayers()[1].UserId)
    task.spawn(function()
        while true do
            think(s, workspace:GetServerTimeNow())
            Field.update(s, workspace:GetServerTimeNow(), function() return false end)
            Processor.tick(s)
            task.wait(C.Behaviour.Tick)
        end
    end)
    return place
end

-- Walks from every pad to every other pad that exists, with the reach a player has.
local function reachable(place)
    local paths = game:GetService("PathfindingService")
    local pads = require(shared.FacilityConfig).pads(place.get)
    pads.Spawn, pads.Field, pads.Habitat = true, true, true
    local extra = {Spawn = Layout.Spawn.Position, Field = Layout.Crops[2], Habitat = Vector3.new(-10, 0, 10)}
    local broken, length = {}, {}
    local function route(from, to)
        local path = paths:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 6})
        path:ComputeAsync(place.world(from * Vector3.new(1, 0, 1) + Vector3.new(0, 3, 0)), place.world(to * Vector3.new(1, 0, 1) + Vector3.new(0, 1, 0)))
        return path
    end
    for a in pads do
        for b in pads do
            if a >= b then continue end
            local from, to = extra[a] or Layout.Pads[a], extra[b] or Layout.Pads[b]
            local path = route(from, to)
            -- The search sometimes gives up in one direction only; a wall blocks both.
            if path.Status ~= Enum.PathStatus.Success then path = route(to, from) end
            if path.Status ~= Enum.PathStatus.Success then table.insert(broken, a .. ">" .. b) continue end
            local total, last = 0, nil
            for _, w in path:GetWaypoints() do
                if last then total += (w.Position - last).Magnitude end
                last = w.Position
            end
            length[a .. ">" .. b] = math.round(total)
        end
    end
    return broken, length
end

while not next(game.Players:GetPlayers()) or not Plots.of(game.Players:GetPlayers()[1]) do task.wait(.2) end
local built = {}
for text in wanted:gmatch("%d+") do
    built[#built + 1] = build(tonumber(text))
    task.wait(.1)
end
workspace:SetAttribute("PreviewReady", #built)
task.wait(4)
for i, place in built do
    local p = presets[place.state:GetAttribute("Preview")]
    local broken, length = reachable(place)
    print(("[Reach] %-18s %s   supply>collect %s, field>supply %s, collect>feed %s, spawn>feed %s, deploy>upgrade %s"):format(p.name,
        #broken == 0 and "ALL PADS OK" or "BLOCKED " .. table.concat(broken, " "), tostring(length["Collect>Supply"]), tostring(length["Field>Supply"]),
        tostring(length["Collect>Feed"]), tostring(length["Feed>Spawn"]), tostring(length["Deploy>Upgrade"])))
end
print("[Reach] done")
