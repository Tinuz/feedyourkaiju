-- Automatic checks for the endless loop. The genetics have their own: design/Kaiju-DNA/tests/Checks.luau. Run on the server of a playtest, next to design/P-D04/Checks.luau.
-- Never touches a data store and never a real player.
local src = game.ServerScriptService.FeedYourKaijuServer
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local F, P, L = require(shared.FeedingConfig), require(shared.Progression), require(shared.Lineage)
local S, T, Z, Config = require(shared.Research), require(shared.Threat), require(shared.Zones), require(shared.FacilityConfig)
local Profile, Dynasty, Field = require(src.Profile), require(src.Dynasty), require(src.Field)
local Rarity = require(shared.Kaiju.RarityConfig)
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
local function feed(s, kind, until_)
    local n = 0
    while s.xp < until_ and n < 5000 do
        n += 1
        Dynasty.meal(s, kind)
        s.stage = F.stage(s.xp)
        Dynasty.grown(s)
    end
    return n
end

check("a save from before the Titan Log becomes the first Kaiju, nothing lost", function()
    local s = open(table.clone(full))
    assert(s.gen == 1 and s.kaiju.dna.rarity == "Common" and s.kaiju.dna.version == 0 and s.strain == "Tide" and s.xp == 3000 and s.peak == 3000)
    assert(next(s.log) == nil and s.research.Might == 0 and s.threat.Town == 1 and s.hunt == 0 and s.pantry == 0)
    assert(s.balance == 900 and s.cargo.Scrap == 12 and s.field == 3 and s.tier == 3 and #s.materials == 1 and #s.bag == 1)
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
    assert(b.research.Growth == 5 and b.threat.Town == 9 and b.hunt == 11 and b.pity == 4 and b.guard == b.titans[1].id and b.seed == "Mix" and b.pantry == 12 and b.diet.Raw == 40.5)
    assert(b.data.left and math.abs(b.data.left - os.time()) < 5)
end)
check("a damaged save is refused instead of repaired", function()
    for _, wrong in {{gene = "Nope"}, {research = {Growth = -1}}, {threat = {Town = 0}}, {log = {["Tide/Wild"] = {n = 0}}}, {gen = 0}, {pity = .5}, {research = {Drone = 99}}} do
        local raw = table.clone(full)
        for k, v in wrong do raw[k] = v end
        assert(not pcall(Profile.normalize, raw), next(wrong))
    end
end)
check("a new egg only ever adds: base, loot, credits, research and Titans stay", function()
    local s, _, shown = open(table.clone(full))
    s.research.Might, s.threat.Village = 3, 4
    assert(Dynasty.release(s) == nil and s.gen == 1, "not before it is fully grown")
    feed(s, "ThermalMeal", L.TitanXP)
    assert(s.xp == L.TitanXP and Dynasty.ready(s))
    assert(Dynasty.meal(s, "Raw") == 0 and s.xp == L.TitanXP, "never larger than the largest form")
    s.hunt = 6
    local titan, new = Dynasty.release(s)
    local cell, id = "Tide/Common", titan.id
    assert(new and s.titans[1] == titan and Rarity.ById[s.kaiju.dna.rarity].Order >= 2, "the second egg is never a plain one")
    assert(s.gen == 2 and s.xp == 0 and s.strain == nil and s.hunt == 0 and s.peak == L.TitanXP and s.guard == id)
    assert(s.log[cell].n == 1 and s.balance == 900 and s.cargo.Scrap == 12 and s.field == 3 and s.tier == 3 and s.speed and s.storage)
    assert(s.research.Might == 3 and s.threat.Village == 4 and #s.materials == 1 and #s.bag == 1)
    assert(Dynasty.release(s) == nil and s.gen == 2, "one Kaiju gives one Titan")
    s.stage = 1
    Dynasty.publish(s)
    assert(shown.Power > 0 and s.town, "Breakwater stays open while the next Kaiju is small")
    local stats, look, index, who = Dynasty.fighter(s)
    assert(stats and look == "Tide/Wild" and index == 2 and who == id, "the Titan fights while the egg waits")
    -- The same strain and rarity again makes the first Titan stronger too.
    local before = Dynasty.fighter(s, id).Score
    s.kaiju.dna.rarity, s.stage = "Common", 2
    feed(s, "Raw", L.TitanXP)
    assert(s.strain == "Tide" and select(2, Dynasty.release(s)) == false and s.log[cell].n == 2 and #s.titans == 2 and Dynasty.fighter(s, id).Score > before)
end)
check("the diet decides the strain, and only as an Adult", function()
    for _, case in {{"Raw", "Tide"}, {"Enhanced", "Rift"}, {"ThermalMeal", "Magma"}} do
        local s = open(table.clone(full))
        s.gen, s.xp, s.stage, s.strain = 2, 0, 2, nil
        feed(s, "Raw", 470)
        assert(Dynasty.strain(s) == "Tide" and s.diet.Raw == 0, "young food does not count")
        while s.stage < 4 do Dynasty.meal(s, case[1]) s.stage = F.stage(s.xp) Dynasty.grown(s) end
        assert(s.strain == case[2], case[2])
        feed(s, "Raw", L.TitanXP)
        assert(s.strain == case[2], "final after evolving")
    end
    assert(L.strain({Raw = 40, Enhanced = 33, ThermalMeal = 27}) == "Aurora" and L.strain({Raw = 60, Enhanced = 20, ThermalMeal = 20}) == "Tide")
    assert(L.strain({}) == "Tide")
end)
check("there is always a next goal, and it can be reached", function()
    local states = 0
    for _, generation in {1, 2, 9, 400} do
        for stage = 1, 4 do
            if generation == 1 and stage == 1 then continue end
            for _, share in {0, .3, .99, 1} do
                local form = F.Forms[stage]
                local xp = stage == 1 and 0 or math.floor(form.From + (form.Goal - form.From) * share)
                if stage > 1 and xp > 0 and F.stage(xp) ~= stage then continue end
                for field = 1, 3 do for tier = 1, 3 do for _, bought in {false, true} do for _, rich in {0, 1e9} do for _, hunt in {0, 8} do
                    if (field > 1 or tier > 1) and stage < 3 and generation == 1 then continue end
                    local value = {Stage = stage, XP = xp, Peak = generation > 1 and 3200 or xp, FieldTier = field, Tier = tier, Speed = bought, Storage = bought, Generation = generation, Hunt = hunt, Power = generation > 1 and 760 or 0}
                    local facts = Config.facts(function(k) return value[k] end, false)
                    local goal = Config.goal(facts, function() return rich end, function(id) return rich > 0 and S.ById[id].Max or 3 end)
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
check("research: prices rise, limits hold, never paid with food", function()
    for _, track in S.Tracks do
        local last = 0
        for level = 0, track.Max and track.Max - 1 or 300 do
            local cost = S.cost(track.Id, level)
            assert(cost.Credits >= last, track.Id)
            last = cost.Credits
            for key, n in cost do assert((key == "Credits" or table.find(F.Cargo, key)) and n >= 1 and n % 1 == 0) end
            assert(type(S.effect(track.Id, level)) == "string")
        end
        assert(not track.Max or S.cost(track.Id, track.Max) == nil)
    end
    assert(#S.DroneTime == S.ById.Drone.Max and S.cost("Nope", 0) == nil)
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
    local Loot = require(src.RaidLoot)
    local function settle(threat, reason, salvage)
        local s = open(table.clone(full))
        s.threat.Town, s.research.Salvage = threat, salvage
        local r = {zone = Z.ById.Town, key = "Town", threat = threat, level = 1, dead = 3, kills = 2, guardian = true, ticket = "t" .. threat .. reason .. salvage, profile = s, bag = {Cell = 10, Core = 1}}
        local before = s.cargo.Cell
        local result = Loot.settle(r, reason)
        assert(s.cargo.Cell - before == result.total.Cell and Loot.settle(r, reason) == nil)
        return result, s
    end
    local lost, a = settle(6, "Defeated", 5)
    assert(lost.total.Cell == 10 and lost.opened == nil and a.threat.Town == 6)
    local won, b = settle(6, "Extracted", 5)
    assert(won.total.Cell > 10 * 2 and won.opened == 7 and b.threat.Town == 7 and b.hunt == T.rank("Town", 6))
end)
check("night kitchen: stops at its limit and never on the first egg", function()
    local s = open(table.clone(full))
    local now = 1e6
    assert(Dynasty.night(s, now - 3 * S.NightTime - 5, now) == 3 and s.pantry == 3)
    assert(Dynasty.night(s, now - 1e6, now) == S.nights(0) - 3 and s.pantry == S.nights(0))
    assert(Dynasty.night(s, now - 1e6, now) == 0 and Dynasty.night(s, now + 500, now) == 0 and Dynasty.night(s, nil, now) == 0)
    local new = open(nil)
    assert(Dynasty.night(new, now - 1e6, now) == 0 and new.pantry == 0)
    assert(F.Food[Dynasty.recipe(s)] and F.Food[Dynasty.recipe(new)])
end)
check("seeds: every bed grows the chosen plant, the mix is even", function()
    for field = 1, 3 do for tier = 1, 3 do
        local list, spec = F.seeds(field, tier), F.Fields[field]
        assert(#list >= 1)
        for _, seed in list do
            local s, seen = {field = field, tier = tier, seed = seed, materials = {}, crops = {}}, {}
            if seed == list[1] then continue end
            for slot = 1, spec.Count do local kind = Field.pick(s, slot, spec) seen[kind] = (seen[kind] or 0) + 1 assert(F.recipe(kind, tier)) end
            if seed == "Mix" then assert(seen.Organic >= 3 and seen.Mutated >= 3 and seen.Thermal >= 3) else assert(seen[seed] == spec.Count) end
        end
    end end
end)
check("every later egg eats more, slowly", function()
    -- Rich Recipes and the log speed the player up; the appetite of later Kaiju keeps up.
    local first = L.TitanXP / F.meal("ThermalMeal", 3).XP
    local list = {}
    for _, g in {2, 5, 21, 100, 1000} do table.insert(list, math.floor(first * L.appetite(g))) end
    for i = 2, #list do assert(list[i] > list[i - 1]) end
    return "meals without research at egg 2, 5, 21, 100, 1000: " .. table.concat(list, ", ")
end)
table.insert(report, failures == 0 and "ALL PASS" or failures .. " FAILED")
return table.concat(report, "\n")
