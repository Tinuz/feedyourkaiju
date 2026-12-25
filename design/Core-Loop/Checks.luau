-- Automatic checks for the endless loop. The genetics have their own: design/Kaiju-DNA/tests/Checks.luau. Run on the server of a playtest, next to design/P-D04/Checks.luau.
-- Never touches a data store and never a real player.
local src = game.ServerScriptService.FeedYourKaijuServer
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local F, P, L = require(shared.FeedingConfig), require(shared.Progression), require(shared.Lineage)
local S, T, Z, Config = require(shared.Research), require(shared.Threat), require(shared.Zones), require(shared.FacilityConfig)
local Profile, Dynasty = require(src.Profile), require(src.Dynasty)
local Rarity = require(shared.Kaiju.RarityConfig)
local Loot = require(src.RaidLoot)
local report, failures = {}, 0
local function check(name, fn)
    local ok, message = pcall(fn)
    if not ok then failures += 1 end
    table.insert(report, (ok and "PASS  " or "FAIL  ") .. name .. (message and "  |  " .. tostring(message) or ""))
end

-- A session on a save in memory, with a place that only remembers what was published.
local function open(raw)
    local memory = {value = raw}
    function memory:UpdateAsync(_, fn)
        local updated = fn(self.value)
        if updated then self.value = updated end
        return updated
    end
    local player = {UserId = 77, SetAttribute = function() end, GetAttribute = function() end}
    local s = assert(Profile.open(player, memory))
    local shown = {}
    s.place = {set = function(k, v) shown[k] = v end, get = function(k) return shown[k] end, tell = function() end}
    s.joined, s.playtime, s.marks = os.clock(), 0, {}
    return s, memory, shown
end
local full = {version = 3, species = "Voltide", xp = 3000, stage = 4, field = 3, tier = 3, credits = 900, speed = true, storage = true,
    cargo = {Scrap = 12, Cell = 4, Module = 2, Core = 1}, materials = {"Organic"}, bag = {"Raw"}, input = {"Thermal"}, stock = {"ThermalMeal"}, SeenModule = true, guardian = true}
-- Charges until the Kaiju has this much growth. It grows up on the way, like a player lets it.
local function feed(s, element, until_)
    local n = 0
    while s.xp < until_ and n < 5000 do
        n += 1
        Dynasty.charge(s, element)
        if s.xp < until_ and Dynasty.full(s) then Dynasty.advance(s) end
        Dynasty.grown(s)
    end
    return n
end
local function count(list, kind) local n = 0 for _, k in list do if k == kind then n += 1 end end return n end

check("a save from before the Titan Log becomes the first Kaiju, nothing lost", function()
    local s = open(table.clone(full))
    assert(s.gen == 1 and s.kaiju.dna.rarity == "Common" and s.kaiju.dna.version == 0 and s.strain == "Tide" and s.xp == 3000 and s.peak == 3000)
    assert(next(s.log) == nil and s.research.Might == 0 and s.threat.Town == 1 and s.hunt == 0 and s.pantry == 0)
    assert(s.balance == 900 and s.cargo.Scrap == 12 and s.cargo.Core == 1 and s.field == 3 and s.tier == 3)
    -- Every plant is the one plant now, and a cooked meal is worth its energy: one in the bag and three on the rack.
    assert(count(s.data.materials, "Organic") == 1 and count(s.data.input, "Organic") == 1 and count(s.data.stock, "Raw") == 4 and s.data.bag == nil)
    assert(s.raids == 6 and s.lab and s.fought and s.element == "Cell" and next(s.rest) == nil, "no building disappears")
    assert(P.stats(s.xp, 4).Score == Dynasty.fighter(s).Score, "an old Kaiju is as strong as before")
end)
check("the long game survives a rejoin, also a look this version does not know", function()
    local raw = table.clone(full)
    raw.gen, raw.gene, raw.strain, raw.part, raw.peak = 7, "Golden", "Aurora", .25, 3200
    raw.log = {["Magma/Wild"] = {n = 3, xp = 3200}, ["Frost/Prismatic"] = {n = 1, xp = 3200}}
    raw.research, raw.threat, raw.hunt, raw.pity, raw.guard, raw.seed, raw.pantry = {Growth = 5}, {Town = 9}, 11, 4, "Magma/Wild", "Mix", 12
    raw.diet = {Raw = 40.5}
    local s, memory = open(raw)
    s.input, s.stock = {}, {}
    assert(Profile.save(s, true))
    local b = open(memory.value)
    assert(b.gen == 7 and b.kaiju.id == s.kaiju.id and b.kaiju.dna.mutation == "Golden" and b.strain == "Aurora" and b.part == .25 and b.peak == 3200)
    assert(b.log["Magma/Common"].n == 3 and b.log["Frost/Prismatic"].n == 1 and L.entries(b.log) == 1 and #b.titans == 1)
    assert(b.research.Growth == 5 and b.threat.Town == 9 and b.hunt == 11 and b.pity == 4 and b.guard == b.titans[1].id and b.seed == nil and b.pantry == 12 and b.diet.Cell == 40.5)
    assert(b.data.left and math.abs(b.data.left - os.time()) < 5)
end)
check("a save from just before the charging station carries everything over", function()
    local s, memory = open(table.clone(full))
    s.input, s.stock = {}, {}
    assert(Profile.save(s, true))
    local raw = memory.value
    -- The same save as version 4 wrote it.
    raw.version, raw.owner = 4, nil
    for _, k in {"raids", "lab", "fought", "element", "rest"} do raw[k] = nil end
    raw.diet, raw.bag, raw.stock, raw.input, raw.seed = {Raw = 7, Enhanced = 8, ThermalMeal = 9}, {"Raw", "Charged"}, {"Enhanced"}, {"Mutated", "Thermal"}, "Thermal"
    raw.stage, raw.xp, raw.peak, raw.strain, raw.SeenModule = 3, 900, 900, nil, nil
    local b, store = open(raw)
    assert(b.kaiju.id == s.kaiju.id and b.stage == 3 and b.xp == 900 and b.diet.Cell == 7 and b.diet.Module == 8 and b.diet.Core == 9)
    assert(count(b.data.stock, "Raw") == 5 and count(b.data.input, "Organic") == 2 and b.raids == 1 and not b.lab and b.fought)
    -- And from here on it is a version 5 save: nothing is counted twice.
    b.element, b.raids, b.lab = "Mix", 3, true
    b.input, b.stock = {}, {}
    assert(Profile.save(b, true) and store.value.version == 5)
    local c = open(store.value)
    assert(c.element == "Mix" and c.raids == 3 and c.lab and c.diet.Cell == 7 and c.xp == 900)
end)
check("a new player starts from nothing, a young one meets its mech", function()
    local s = open(nil)
    assert(s.stage == 1 and s.xp == 0 and s.raids == 0 and not s.lab and not s.fought and s.balance == 0)
    local raw = table.clone(full)
    raw.xp, raw.stage, raw.field, raw.tier = 200, 2, 1, 1
    local young = open(raw)
    assert(young.stage == 2 and not young.fought and young.raids == 0)
end)
check("an evolved Kaiju from an old save starts with its own element, a younger one still chooses", function()
    for strain, element in {Magma = "Core", Tide = "Cell", Rift = "Module", Aurora = "Mix"} do
        local raw = table.clone(full)
        raw.version, raw.xp, raw.stage, raw.strain = 3, 2300, 4, strain
        assert(open(raw).element == element, strain)
    end
    local raw = table.clone(full)
    raw.version, raw.xp, raw.stage, raw.strain = 3, 900, 3, nil
    assert(open(raw).element == nil)
end)
check("a charge that is still in the pipe is not lost, and a rest goes on", function()
    local s, memory = open(table.clone(full))
    s.input, s.stock, s.flow = {}, {}, "Core"
    s.rest[s.kaiju.id], s.rest.old, s.rest.odd = os.time() + 50, os.time() - 5, os.time() + 1e6
    assert(Profile.save(s, true) and s.cargo.Core == 1)
    local b = open(memory.value)
    assert(b.cargo.Core == 2 and count(b.data.stock, "Raw") == 1 and not Dynasty.rested(b, "Current") and b.rest.old == nil and b.rest.odd == nil)
end)
check("a damaged save is refused instead of repaired", function()
    for _, wrong in {{gene = "Nope"}, {research = {Growth = -1}}, {threat = {Town = 0}}, {log = {["Tide/Wild"] = {n = 0}}}, {gen = 0}, {pity = .5}, {research = {Drone = 99}}, {raids = -1}, {version = 6}, {input = {"Rock"}}, {diet = {Raw = -1}}} do
        local raw = table.clone(full)
        for k, v in wrong do raw[k] = v end
        assert(not pcall(Profile.normalize, raw), next(wrong))
    end
end)
check("a new egg only ever adds: base, loot, credits, research and Titans stay", function()
    local s, _, shown = open(table.clone(full))
    s.research.Might, s.threat.Village = 3, 4
    assert(Dynasty.release(s) == nil and s.gen == 1, "not before it is fully grown")
    feed(s, "Core", L.TitanXP)
    assert(s.xp == L.TitanXP and Dynasty.ready(s))
    Dynasty.charge(s, "Core")
    assert(s.xp == L.TitanXP, "never larger than the largest form")
    assert(Dynasty.release(s) == nil and s.gen == 1, "not before it won an attack")
    s.hunt, s.element = 6, "Core"
    local titan, new = Dynasty.release(s)
    local cell, id = "Tide/Common", titan.id
    assert(new and s.titans[1] == titan and Rarity.ById[s.kaiju.dna.rarity].Order >= 2, "the second egg is never a plain one")
    assert(s.gen == 2 and s.xp == 0 and s.strain == nil and s.hunt == 0 and not s.fought and s.element == nil and s.peak == L.TitanXP and s.guard == id)
    assert(s.log[cell].n == 1 and s.balance == 900 and s.cargo.Scrap == 12 and s.field == 3 and s.tier == 3 and s.speed and s.storage)
    assert(s.research.Might == 3 and s.threat.Village == 4 and #s.materials == 1 and s.raids == 6 and s.lab)
    assert(Dynasty.release(s) == nil and s.gen == 2, "one Kaiju gives one Titan")
    s.stage = 1
    Dynasty.publish(s)
    assert(shown.Power > 0 and s.town, "Willow Creek stays open while the next Kaiju is small")
    local stats, look, index, who = Dynasty.fighter(s)
    assert(stats and look == "Tide/Wild" and index == 2 and who == id, "the Titan fights while the egg waits")
    -- The same strain and rarity again makes the first Titan stronger too.
    local before = Dynasty.fighter(s, id).Score
    s.kaiju.dna.rarity, s.stage, s.hunt = "Common", 2, 1
    feed(s, nil, L.TitanXP)
    assert(s.strain == "Tide" and select(2, Dynasty.release(s)) == false and s.log[cell].n == 2 and #s.titans == 2 and Dynasty.fighter(s, id).Score > before)
end)
check("the element decides what it becomes, plain energy never does", function()
    for _, case in {{"Cell", "Tide"}, {"Module", "Rift"}, {"Core", "Magma"}} do
        local s = open(table.clone(full))
        s.gen, s.xp, s.stage, s.strain = 2, 0, 2, nil
        feed(s, nil, F.limit(2))
        assert(Dynasty.strain(s) == "Tide" and s.stage == 2, "young ones have no strain yet")
        assert(Dynasty.advance(s) and s.xp == F.Forms[3].From and s.stage == 3)
        -- A few of its element against a lot of plain energy.
        for _ = 1, 40 do Dynasty.charge(s, nil) end
        assert(s.diet.Cell + s.diet.Module + s.diet.Core == 0 and Dynasty.strain(s) == "Tide")
        while s.diet[case[1]] < L.DietShows do Dynasty.charge(s, case[1]) end
        assert(Dynasty.strain(s) == case[2], case[2])
        feed(s, nil, F.limit(3))
        assert(Dynasty.advance(s) and Dynasty.grown(s) ~= nil and s.strain == case[2] and s.stage == 4)
        local other = case[1] == "Core" and "Cell" or "Core"
        local plain, own = Dynasty.charge(s, other), select(2, Dynasty.charge(s, case[1]))
        assert(own and plain < Dynasty.charge(s, case[1]), "its own element charges best")
        feed(s, other, L.TitanXP)
        assert(s.strain == case[2], "final after evolving")
    end
    assert(L.strain({Cell = 40, Module = 33, Core = 27}) == "Aurora" and L.strain({Cell = 60, Module = 20, Core = 20}) == "Tide")
    assert(L.strain({}) == "Tide")
end)
check("a mix stays a mix, also with much more of one element", function()
    for _, stock in {{Cell = 60, Core = 4, Module = 9}, {Cell = 5, Core = 5, Module = 5}, {Cell = 1, Core = 40, Module = 1}} do
        local have, diet, used = table.clone(stock), {Cell = 0, Core = 0, Module = 0}, 0
        for _ = 1, 200 do
            local k = F.next("Mix", function(e) return have[e] end, diet)
            if not k then break end
            have[k] -= 1 diet[k] += F.charge(1, k) used += 1
        end
        assert(used == math.min(stock.Cell, stock.Core, stock.Module) * 3 and L.strain(diet) == "Aurora", used)
    end
    local none = function() return 0 end
    assert(F.next("Core", none, {}) == nil and F.next(nil, function() return 9 end, {}) == nil and F.next("Scrap", function() return 9 end, {}) == nil)
end)
check("a stage holds its growth until the player lets it grow up", function()
    local s = open(table.clone(full))
    for stage = 2, 4 do
        s.stage, s.xp, s.part, s.strain = stage, F.Forms[stage].From, 0, stage == 4 and "Magma" or nil
        for _ = 1, 900 do Dynasty.charge(s, "Core") end
        assert(s.xp == F.limit(stage) and s.stage == stage and Dynasty.full(s) and F.stage(s.xp) == stage, stage)
    end
    assert(not Dynasty.advance(s) and s.stage == 4)
    s.stage, s.xp = 2, 100
    assert(not Dynasty.advance(s) and s.stage == 2 and s.xp == 100)
end)
check("the converter: from the largest stock, never more than there is, never something for nothing", function()
    for level = 0, #F.Converter - 1 do
        for _, stock in {{Cell = 2, Core = 0, Module = 0}, {Cell = 3, Core = 0, Module = 0}, {Cell = 40, Core = 7, Module = 90}, {Cell = 999, Core = 1, Module = 0}} do
            for _, wanted in F.Elements do
                local from, take, give = F.convert(function(k) return stock[k] end, wanted, level)
                if from then
                    assert(from ~= wanted and stock[from] >= take and give < take and give >= 1)
                    for _, k in F.Elements do assert(k == wanted or stock[k] <= stock[from]) end
                end
            end
        end
    end
    assert(F.convert(function() return 99 end, "Scrap", 0) == nil and F.convert(function() return 99 end, "Mix", 0) == nil and F.convert(function() return 99 end, nil, 0) == nil)
    assert(F.convert(function() return 2 end, "Core", 0) == nil)
end)
check("a city gives its own element most, and every element is found somewhere", function()
    local most = {}
    for _, key in Z.Order do
        local zone, n = Z.ById[key], {Cell = 0, Core = 0, Module = 0}
        for _, k in zone.Deck do n[k] += 1 end
        for _, k in F.Elements do assert(n[k] >= 1, key) if zone.Main and k ~= zone.Main then assert(n[zone.Main] > n[k], key) end end
        if zone.Main then most[zone.Main] = true end
        for class, rule in zone.Loot do assert(rule[1] == "Element" or rule[1] == "Main" or F.Resources[rule[1]], class) end
    end
    for _, k in F.Elements do assert(most[k], k) end
    -- A whole deck gives everybody the same: with 40 finds nobody is far from the average.
    local worst = 1
    for _ = 1, 200 do
        local s = {zone = Z.ById.Village, drops = {}, dropId = 5, notify = function() end, profile = {raids = 3}}
        for _ = 1, 40 do Loot.drop(s, "Silo", Vector3.zero) end
        local lava = 0
        for _, item in s.drops do if item.kind == "Core" then lava += 1 end end
        worst = math.min(worst, lava / 40)
    end
    assert(worst > .5, worst)
    local first = {zone = Z.ById.Village, drops = {}, dropId = 5, notify = function() end, profile = {raids = 0}}
    for _ = 1, 20 do Loot.drop(first, "Silo", Vector3.zero) end
    for _, item in first.drops do assert(item.kind == "Core", "the first attack shows one new thing") end
    return ("fewest lava in 40 finds: %d%%"):format(worst * 100)
end)
check("rest: only who fought, shorter with research, longer with more Kaiju", function()
    local s, _, shown = open(table.clone(full))
    Dynasty.publish(s)
    assert(Dynasty.rested(s, "Current") and shown.Rests == "[]")
    Dynasty.tire(s, "Current")
    local alone = s.rest[s.kaiju.id] - os.time()
    assert(not Dynasty.rested(s, "Current") and alone >= F.Rest[1] - 1 and alone <= F.Rest[1] and shown.Rests:find("Current"))
    s.research.Rest = S.ById.Rest.Max
    Dynasty.tire(s, "Current")
    assert(s.rest[s.kaiju.id] - os.time() < alone * .6)
    for i = 2, #F.Rest do assert(F.rest(i) > F.rest(i - 1)) end
    assert(F.rest(99) == F.Rest[#F.Rest] and F.rest(0) == F.Rest[1])
end)
check("there is always a next goal, and it can be reached", function()
    local states = 0
    for _, generation in {1, 2, 9, 400} do
        for stage = 1, 4 do
            if generation == 1 and stage == 1 then continue end
            for _, share in {0, .3, .99, 1} do
                local form = F.Forms[stage]
                local xp = stage == 1 and 0 or math.min(F.limit(stage), math.floor(form.From + (form.Goal - form.From) * share))
                if stage > 1 and xp > 0 and F.stage(xp) ~= stage then continue end
                for field = 1, 3 do for tier = 1, 3 do for _, bought in {false, true} do for _, rich in {0, 1e9} do for _, hunt in {0, 8} do
                    if (field > 1 or tier > 1) and stage < 3 and generation == 1 then continue end
                    local value = {Stage = stage, XP = xp, Peak = generation > 1 and 3200 or xp, FieldTier = field, Tier = tier, Speed = bought, Storage = bought, Generation = generation, Hunt = hunt, Power = generation > 1 and 760 or 0, Raids = generation > 1 and 9 or stage >= 3 and hunt or 0}
                    local facts = Config.facts(function(k) return value[k] end, false)
                    local goal = Config.goal(facts, function() return rich end, function(id) return math.min(rich > 0 and 1e3 or 3, S.ById[id].Max or 1e3) end)
                    local where = ("egg %d stage %d XP %d field %d tier %d"):format(generation, stage, xp, field, tier)
                    assert(goal and goal.Name and goal.Benefit and goal.Progress and goal.Ratio == goal.Ratio and goal.Ratio >= 0 and goal.Ratio <= 1, where)
                    if goal.Pad and goal.Ready then
                        for _, module in Config.Modules do value["Module" .. module.Id] = Config.tier(module.Id, facts) end
                        assert(Config.pads(function(k) return value[k] end)[goal.Pad], where .. " has no pad " .. goal.Pad)
                    end
                    states += 1
                end end end end end
            end
        end
    end
    return states .. " states"
end)
check("goal: whoever loses the first attack with empty hands is sent back to the city", function()
    local value = {Stage = 3, XP = 500, Peak = 500, FieldTier = 1, Tier = 1, Speed = true, Storage = false, Generation = 1, Hunt = 0, Power = 0, Raids = 1}
    local facts = Config.facts(function(k) return value[k] end, false)
    local have = {Credits = 60}
    local goal = Config.goal(facts, function(k) return have[k] or 0 end, function() return 0 end)
    assert(goal.Pad == "Deploy" and goal.Name == "Attack a city", goal.Name)
    have.Credits = 900
    assert(Config.goal(facts, function(k) return have[k] or 0 end, function() return 0 end).Which, "what can be bought comes first")
    have.Core = 1
    assert(Config.goal(facts, function(k) return have[k] or 0 end, function() return 0 end).Name == "Charge with Lava")
end)
check("research and building: prices rise, limits hold, never paid with an element", function()
    for _, track in S.Tracks do
        local last = 0
        for level = 0, track.Max and track.Max - 1 or 300 do
            local cost = S.cost(track.Id, level)
            assert(cost.Credits >= last, track.Id)
            last = cost.Credits
            for key, n in cost do assert((key == "Credits" or key == "Scrap") and n >= 1 and n % 1 == 0) end
            assert(type(S.effect(track.Id, level)) == "string")
        end
        assert(not track.Max or S.cost(track.Id, track.Max) == nil)
    end
    for _, list in {F.Machines, F.Fields, {{Cost = F.SpeedCost}, {Cost = F.StorageCost}}} do
        for _, spec in list do for key in spec.Cost or {} do assert(key == "Credits" or key == "Scrap") end end
    end
    assert(#S.DroneTime == S.ById.Drone.Max and #F.Converter == S.ById.Convert.Max + 1 and S.cost("Nope", 0) == nil)
end)
check("threat: harder and richer every level, only the top one opens the next", function()
    for _, zone in Z.Order do
        for level = 1, 200 do
            local a, b = T.rules(level, zone), T.rules(level + 1, zone)
            assert(b.HP > a.HP and b.Damage > a.Damage and b.Loot > a.Loot and T.power(zone, level) > 0)
        end
    end
    local s = open(table.clone(full))
    assert(Dynasty.victory(s, "Town", 1) == 2 and s.hunt == 3 and Dynasty.victory(s, "Town", 1) == nil and s.threat.Town == 2)
    assert(Dynasty.victory(s, "Village", 1) == 2 and s.hunt == 3, "the best hunt counts")
end)
check("zones: each opens after the first Guardian of the one before, and only for a strong Kaiju", function()
    local top = {}
    local function threat(zone) return top[zone] end
    local function list(strong)
        local open = {}
        for _, zone in Z.Order do if Z.open(zone, strong, threat) then table.insert(open, zone) end end
        return table.concat(open, " ")
    end
    assert(#Z.Order == 5 and not Z.open("Nowhere", true, threat) and not Z.open(5, true, threat))
    assert(list(false) == "Village" and list(true) == "Village Town")
    for i = 2, #Z.Order do
        assert(T.power(Z.Order[i], 1) > T.power(Z.Order[i - 1], 1), Z.Order[i])
        top[Z.Order[i]] = 2
        assert(list(true) == table.concat(Z.Order, " ", 1, math.min(i + 1, #Z.Order)))
    end
    assert(list(false) == "Village")
    -- A later victory without the ones before it opens nothing.
    top = {Palmshore = 5}
    assert(list(true) == "Village Town")
end)
check("only an owned fighter goes, whatever the client asks", function()
    local raw = table.clone(full)
    raw.log = {["Magma/Golden"] = {n = 2, xp = 3200}}
    local s = open(raw)
    local id = s.titans[1].id
    for _, wrong in {"Tide/Wild", "Magma/Golden", "x", 5, {}, true, "", "Current/Wild"} do assert(Dynasty.fighter(s, wrong) == nil, tostring(wrong)) end
    assert(Dynasty.fighter(s, id) and Dynasty.fighter(s, "Current"))
    s.stage, s.xp = 2, 50
    assert(Dynasty.fighter(s, "Current") == nil and select(4, Dynasty.fighter(s)) == id)
    for _, wrong in {"Tide/Wild", 5, "x"} do assert(not Dynasty.guard(s, wrong)) end
    s.guard = nil
    assert(Dynasty.guard(s, id) and not Dynasty.guard(s, id))
end)
check("loot: a safe return multiplies, a defeat keeps what was picked up", function()
    local function settle(threat, reason, salvage)
        local s = open(table.clone(full))
        s.threat.Town, s.research.Salvage = threat, salvage
        local r = {zone = Z.ById.Town, key = "Town", threat = threat, level = 1, dead = 3, kills = 2, guardian = true, ticket = "t" .. threat .. reason .. salvage, profile = s, cash = 100, bag = {Cell = 10, Core = 1, Scrap = 10}}
        local before, money = s.cargo.Cell, s.balance
        local result = Loot.settle(r, reason)
        assert(s.cargo.Cell - before == result.total.Cell and s.balance - money == result.cash + result.extraCash and Loot.settle(r, reason) == nil)
        return result, s
    end
    local lost, a = settle(6, "Defeated", 5)
    assert(lost.total.Cell == 10 and lost.cash == 100 and lost.extraCash == 0 and lost.opened == nil and a.threat.Town == 6)
    local won, b = settle(6, "Extracted", 5)
    assert(won.total.Cell > 10 and won.total.Scrap > 10 * 2 and won.total.Scrap > won.total.Cell and won.extraCash > 100 and won.opened == 7 and b.threat.Town == 7 and b.hunt == T.rank("Town", 6))
end)
check("night charger: stops at its limit and never before the first egg hatched", function()
    local s = open(table.clone(full))
    local now = 1e6
    assert(Dynasty.night(s, now - 3 * S.NightTime - 5, now) == 3 and s.pantry == 3)
    assert(Dynasty.night(s, now - 1e6, now) == S.nights(0) - 3 and s.pantry == S.nights(0))
    assert(Dynasty.night(s, now - 1e6, now) == 0 and Dynasty.night(s, now + 500, now) == 0 and Dynasty.night(s, nil, now) == 0)
    local new = open(nil)
    assert(Dynasty.night(new, now - 1e6, now) == 0 and new.pantry == 0)
end)
check("every later egg eats more, slowly", function()
    -- Research and the log speed the player up; the appetite of later Kaiju keeps up.
    local first = L.TitanXP / F.charge(3, "Core")
    local list = {}
    for _, g in {2, 5, 21, 100, 1000} do table.insert(list, math.floor(first * L.appetite(g))) end
    for i = 2, #list do assert(list[i] > list[i - 1]) end
    return "charges with an element, without research, at egg 2, 5, 21, 100, 1000: " .. table.concat(list, ", ")
end)
table.insert(report, failures == 0 and "ALL PASS" or failures .. " FAILED")
return table.concat(report, "\n")
