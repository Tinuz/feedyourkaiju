-- Endless improvements in the Research Laboratory, paid with dollars and alloy from attacks. Elements are never asked:
-- those are for the Kaiju. Income grows with threat and never doubles by itself, so prices follow a power of the level
-- instead of a fixed factor: there is always a next level within reach.
-- design/Core-Loop/Simulate.luau plays hundreds of hours on these numbers.
local Converter = require(script.Parent.FeedingConfig).Converter
local Research = {}

-- Cost: {first price, power}. Per: what one level adds. Max only where the machine has a limit.
Research.Tracks = {
    {Id = "Growth", Name = "Stronger Charge", Per = .08, Cost = {Credits = {180, 2.5}}},
    {Id = "Rest", Name = "Quick Rest", Per = .12, Max = 8, Cost = {Credits = {200, 2.8}}},
    {Id = "Convert", Name = "Better Converter", Max = 2, Cost = {Credits = {600, 6}, Scrap = {10, 4}}},
    {Id = "Might", Name = "Sharper Claws", Per = .06, Cost = {Credits = {140, 2.5}, Scrap = {5, 3.5}}},
    {Id = "Armor", Name = "Thicker Scales", Per = .06, Cost = {Credits = {140, 2.5}, Scrap = {5, 3.5}}},
    {Id = "Salvage", Name = "Salvage Crew", Per = .08, Cost = {Credits = {220, 2.5}, Scrap = {4, 3.4}}},
    {Id = "Luck", Name = "Egg Incubator", Per = .04, Cost = {Credits = {220, 2.5}}},
    {Id = "Drone", Name = "Harvest Drone", Max = 6, Cost = {Credits = {300, 3.4}, Scrap = {5, 3}}},
    {Id = "Night", Name = "Night Charger", Per = 10, Max = 8, Cost = {Credits = {200, 3}}},
}
Research.ById = {}
for i, track in Research.Tracks do track.Order = i Research.ById[track.Id] = track end

-- Seconds between two plants the drone brings to the press, per level.
Research.DroneTime = {14, 10, 7.5, 5.5, 4, 3}
-- Energy the station can store while the player is away, and how long one takes.
Research.NightMeals, Research.NightTime = 20, 6 * 60

local function round(n)
    local step = if n < 20 then 1 elseif n < 200 then 5 elseif n < 2000 then 10 else 10 ^ (math.floor(math.log10(n)) - 1)
    return math.floor(n / step + .5) * step
end
-- Price of the level after this one, or nil when the track is complete.
function Research.cost(id, level)
    local track = Research.ById[id]
    if not track or track.Max and level >= track.Max then return end
    local cost = {}
    for key, rule in track.Cost do cost[key] = math.max(1, round(rule[1] * (1 + level / 4) ^ rule[2])) end
    return cost
end
function Research.bonus(id, level) return 1 + Research.ById[id].Per * (level or 0) end
function Research.nights(level) return Research.NightMeals + Research.ById.Night.Per * (level or 0) end

-- One line for the player: what this level does.
function Research.effect(id, level)
    if id == "Growth" then return ("+%d%% growth from every charge"):format(level * 8)
    elseif id == "Rest" then return ("Rest after an attack is %d%% shorter"):format(100 - 100 / Research.bonus("Rest", level) + .5)
    elseif id == "Convert" then return ("Makes %d from %d"):format(Converter[level + 1][2], Converter[level + 1][1])
    elseif id == "Might" then return ("+%d%% attack for all Kaiju"):format(level * 6)
    elseif id == "Armor" then return ("+%d%% health for all Kaiju"):format(level * 6)
    elseif id == "Salvage" then return ("+%d%% dollars and alloy when you extract"):format(level * 8)
    elseif id == "Luck" then return ("+%d%% luck for every new egg"):format(level * 4)
    elseif id == "Drone" then return level == 0 and "Brings plants to the press" or ("Brings a plant every %gs"):format(Research.DroneTime[level])
    elseif id == "Night" then return ("%d energy while you are away"):format(Research.nights(level)) end
end

return Research
