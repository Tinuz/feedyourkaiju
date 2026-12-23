-- Automatic checks for the first minutes: the first bite at the nest, the Turbo Press and their numbers.
-- Run on the server of a playtest, next to design/P-D04/Checks.luau. Never touches a data store or a real player.
local src = game.ServerScriptService.FeedYourKaijuServer
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local F, P, L = require(shared.FeedingConfig), require(shared.Progression), require(shared.Lineage)
local Config, Layout = require(shared.FacilityConfig), require(shared.Layout)
local Profile, Dynasty, Milestones = require(src.Profile), require(src.Dynasty), require(src.Milestones)
local Stats = require(shared.Kaiju.StatCalculator)
local think = require(src.Behaviour)
local report, failures = {}, 0
local function check(name, fn)
    local ok, message = pcall(fn)
    if not ok then failures += 1 end
    table.insert(report, (ok and "PASS  " or "FAIL  ") .. name .. (message and "  |  " .. tostring(message) or ""))
end

-- A session on a save in memory, with a place that only remembers what was published. at: where the player stands.
local function open(raw, at)
    local memory = {value = raw}
    function memory:UpdateAsync(_, fn)
        local updated = fn(self.value)
        if updated then self.value = updated end
        return updated
    end
    local root = {Position = at or Layout.Pads.Hatch}
    local character = {FindFirstChild = function() return root end}
    local player = {UserId = 78, Character = character, SetAttribute = function() end, GetAttribute = function() end}
    local s = assert(Profile.open(player, memory))
    local shown = {}
    s.place = {set = function(k, v) shown[k] = v end, get = function(k) return shown[k] end, tell = function() end,
        point = function(p) return p end, feed = Layout.FeedFrame}
    s.joined, s.playtime, s.marks = os.clock(), 0, {}
    return s, memory, shown, root
end

check("turbo: every machine is clearly faster, and the next machine is faster still", function()
    local text = {}
    for tier, machine in F.Machines do
        local plain, turbo = F.machine(tier, false, false), F.machine(tier, true, false)
        assert(turbo.Interval <= plain.Interval * .75 and turbo.Belt < plain.Belt, machine.Name)
        assert(turbo.Interval - turbo.Belt > .5, machine.Name .. " leaves no time to see the press")
        if tier > 1 then assert(turbo.Interval < F.machine(tier - 1, true, false).Interval) end
        table.insert(text, ("%.2f to %.2f s"):format(plain.Interval, turbo.Interval))
    end
    assert(F.SpeedCost.Credits < F.StorageCost.Credits and F.SpeedCost.Credits + F.StorageCost.Credits == 300)
    return table.concat(text, ", ")
end)
check("turbo: first goal after the habitat, and its text holds for every machine", function()
    for tier, machine in F.Machines do
        local info = Config.describe("Speed", {Tier = tier, Field = 1})
        local factor = tonumber(info.Benefit:match("([%d%.]+)x"))
        assert(factor and factor <= machine.Interval / machine.Turbo and factor > machine.Interval / machine.Turbo - .1, info.Benefit)
    end
    local facts = Config.facts(function(k) return ({Stage = 2, XP = 120})[k] end)
    assert(Config.goal(facts, function(k) return k == "Credits" and 35 or 0 end).Which == "Speed")
    facts.Speed = true
    assert(Config.goal(facts, function(k) return k == "Credits" and 150 or 0 end).Which == "Storage")
end)
check("first bite: a tenth of the way to Adult, once, whatever the appetite", function()
    for _, category in {1, 3, 5} do
        local s = open(nil)
        s.kaiju.dna.category = category
        local eats = L.appetite(s.gen) * Stats.appetite(s.kaiju.dna)
        assert(s.gen == 1 and s.xp == 0 and Dynasty.first(s))
        local shown, pay = Dynasty.meal(s, "Raw")
        assert(s.xp == 48 and s.xp == F.FirstBite and F.stage(s.xp) == 2, "category " .. category .. " gives " .. s.xp)
        assert(math.abs(shown - 48 * eats) <= .5 and pay == F.Food.Raw.Credits)
        assert(not Dynasty.first(s) and Dynasty.meal(s, "Raw") == 10)
    end
    local s = open(nil)
    s.gen = 2
    assert(not Dynasty.first(s) and Dynasty.meal(s, "Raw") == 10, "a later Kaiju grows as before")
end)
check("nest: the hatchling waits for its bite, cheers, and then runs", function()
    local s, _, shown = open(nil)
    s.stage, s.bag, s.nest, shown.Nest, shown.Stage = 2, {"Raw"}, true, true, 2
    for t = 0, 30 do think(s, 1000 + t) end
    assert(s.nest and shown.Nest and shown.Mood == "Anticipation" and shown.Goal == Vector3.zero, "it waits as long as it takes")
    s.busy = true
    think(s, 1031)
    assert(shown.Mood == "Eating" and shown.Nest)
    s.busy, s.xp, s.bag, s.cheer, s.happy = false, 48, {}, 1031 + F.Behaviour.Cheer, 1032
    think(s, 1031.2)
    assert(shown.Mood == "Roaring" and shown.Nest)
    think(s, 1031 + F.Behaviour.Cheer + .1)
    assert(shown.Nest == false and not s.nest and shown.Mood ~= "Roaring")
end)
check("nest: walking off with the meal ends it, and the first bite waits at the deck", function()
    local s, _, shown, root = open(nil)
    s.stage, s.bag, s.nest, shown.Nest, shown.Stage = 2, {"Raw"}, true, true, 2
    root.Position = Layout.Egg.Position + Vector3.new(-F.Behaviour.Nest + 1, 0, 0)
    think(s, 2000)
    assert(shown.Nest)
    root.Position = Layout.Pads.Feed
    think(s, 2001)
    assert(shown.Nest == false and #s.bag == 1 and Dynasty.first(s))
    Dynasty.meal(s, "Raw")
    assert(s.xp == 48)
end)
check("nest: the pad at the egg is open for the bite only, and closes again", function()
    local state = {Stage = 2, XP = 0, ModuleDeck = 1, ModuleHatchery = 1, Nest = true}
    local function pads() return Config.pads(function(k) return state[k] end) end
    assert(pads().Hatch and pads().Feed)
    state.Nest = false
    assert(not pads().Hatch and pads().Feed)
    state.Stage = 1
    assert(pads().Hatch and not pads().Feed)
end)
check("nest: leaving before the bite loses nothing", function()
    local s, memory = open(nil)
    s.stage, s.bag, s.nest, s.input, s.stock = 2, {"Raw"}, true, {}, {}
    assert(Profile.save(s, true))
    local b = open(memory.value)
    assert(b.stage == 2 and b.xp == 0 and b.bag[1] == "Raw" and not b.nest and Dynasty.first(b))
end)
check("funnel: the bite comes before the first plant, and old saves stay done", function()
    local order = table.concat(Milestones.Funnels.Onboarding, " ")
    assert(order:find("FirstHatch FirstFeeding FirstResource", 1, true), order)
    local function marks(raw) local s = {xp = raw.xp, stage = 2, field = 1, tier = 1} Milestones.start(s, raw) return s.marks end
    -- Left right after the bite at the nest: the first plant is still to come.
    local new = marks({xp = 48, marks = {FirstHatch = 12, FirstFeeding = 14}})
    assert(new.FirstFeeding == 14 and new.FirstResource == nil and new.FirstFood == nil)
    -- From before the first bite was moved, and from before there were marks at all.
    local middle = marks({xp = 60, marks = {FirstHatch = 12, FirstResource = 20, FirstProcessorInput = 24, FirstFood = 27, FirstFeeding = 30}})
    assert(middle.FirstResource == 20 and middle.FirstFeeding == 30)
    local old = marks({xp = 700})
    assert(old.FirstFeeding == 0 and old.FirstResource == 0 and old.FirstFood == 0)
end)
table.insert(report, failures == 0 and "ALL PASS" or failures .. " FAILED")
return table.concat(report, "\n")
