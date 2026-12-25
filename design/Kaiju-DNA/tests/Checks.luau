-- Automatic checks for the genetics. Copy to src/server as _DNA.luau, run on the server of a playtest:
--   print(require(game.ServerScriptService.FeedYourKaijuServer._DNA)(1000000))
-- The number is how many Kaiju are generated for the distributions; no model is ever made. Never touches a data
-- store and never a real player.
local src = game.ServerScriptService.FeedYourKaijuServer
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local kaiju = shared.Kaiju
local G, Rarity, Category = require(kaiju.Generator), require(kaiju.RarityConfig), require(kaiju.CategoryConfig)
local Mutation, Species, Traits = require(kaiju.MutationRegistry), require(kaiju.SpeciesRegistry), require(kaiju.Traits)
local Archetype, Profiles, Stats = require(kaiju.ArchetypeRegistry), require(kaiju.GenerationProfiles), require(kaiju.StatCalculator)
local Discovery = require(kaiju.Discovery)
local F, P, L, S = require(shared.FeedingConfig), require(shared.Progression), require(shared.Lineage), require(shared.Research)
local Profile, Dynasty = require(src.Profile), require(src.Dynasty)
local Service, Persistence, Events = require(src.Kaiju.GenerationService), require(src.Kaiju.Persistence), require(src.Kaiju.DiscoveryService)

local function open(raw, id)
    local memory = {value = raw}
    function memory:UpdateAsync(_, fn)
        if self.fail and self.fail > 0 then self.fail -= 1 error("injected save fault") end
        local updated = fn(self.value)
        if updated then self.value = updated end
        return updated
    end
    local s, err = Profile.open({UserId = id or 77, SetAttribute = function() end, GetAttribute = function() end}, memory)
    if not s then return nil, memory, err end
    local shown, told = {}, {}
    s.place = {set = function(k, x) shown[k] = x end, get = function(k) return shown[k] end, tell = function(...) table.insert(told, {...}) end}
    s.joined, s.playtime, s.marks = os.clock(), 0, {}
    return s, memory, shown, told
end
local function clone(x)
    if type(x) ~= "table" then return x end
    local new = {}
    for k, item in x do new[k] = clone(item) end
    return new
end
local function same(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for k, item in a do if not same(item, b[k]) then return false end end
    for k in b do if a[k] == nil then return false end end
    return true
end
local function base(more)
    local d = {version = 3, species = "Voltide", xp = 3000, stage = 4, field = 3, tier = 3, credits = 900, speed = true, storage = true,
        cargo = {Scrap = 12, Cell = 4, Module = 2, Core = 1}, materials = {"Organic"}, bag = {"Raw"}, input = {"Thermal"}, stock = {"ThermalMeal"}, SeenModule = true}
    for k, x in more or {} do d[k] = x end
    return d
end
-- Raises the Kaiju of a session to `goal` the way the charging station does.
local function raise(s, goal, kind)
    local n = 0
    while s.xp < goal and n < 9000 do
        n += 1
        if s.stage == 1 then s.stage = 2 Dynasty.grown(s) Events.entered(s) end
        Dynasty.charge(s, kind or "Core")
        local entered = s.xp < goal and Dynasty.advance(s)
        Dynasty.grown(s)
        if entered then Events.entered(s) end
    end
end
-- A world with a second, invented species, to test the engine without touching the real tables.
local function world(change)
    local w = {}
    for key, value in G.World do w[key] = value end
    local second = clone(Species.List[1])
    second.Id, second.Name, second.Archetype, second.Weight = "Testling", "Testling", "Insectoid", 50
    second.SupportedOrigins, second.SupportedElements = {Abyssal = 1}, {Toxic = 1, Seismic = 3}
    second.SupportedCategories, second.SupportedMutations = {1, 2, 3}, {"None", "Golden"}
    second.SupportedRarities = {"Common", "Rare"}
    second.Models = "TestlingForms"
    if change then change(second) end
    w.Species = {List = {Species.List[1], second}, ById = {Voltide = Species.List[1], Testling = second}, missing = Species.missing}
    return w
end

return function(count)
    count = count or 100000
    local report, failures = {}, 0
    local function check(name, fn)
        local ok, message = xpcall(fn, function(m) return tostring(m) .. " " .. debug.traceback(nil, 2):gsub("\n", " < "):sub(1, 260) end)
        if not ok then failures += 1 end
        table.insert(report, (ok and "PASS  " or "FAIL  ") .. name .. (message and "  |  " .. tostring(message) or ""))
    end
    local standard = Service.pool("Standard")

    check("tables: weights and percentages add up, nothing is left out", function()
        local problems = G.audit()
        assert(#problems == 0, table.concat(problems, "; "))
        assert(#standard.Problems == 0 and #Service.pool("Starter").Problems == 0)
        assert(#Archetype.List == 9 and #Rarity.List == 7 and #Mutation.List == 9 and #Category.List == 5)
        local origins, elements = 0, 0
        for _ in Traits.Origins do origins += 1 end
        for _ in Traits.Elements do elements += 1 end
        assert(origins == 10 and elements == 12)
    end)

    check(("distribution of %d Kaiju"):format(count), function()
        local lines = {}
        for _, case in {{1, 1, count}, {5, 1, math.floor(count / 4)}, {1, 4, math.floor(count / 10)}} do
            local luck, floor, n = case[1], case[2], case[3]
            local r = G.simulate(standard, n, 271828, luck, floor, function() task.wait() end)
            assert(r.Invalid == 0, r.Invalid .. " invalid")
            local odds = G.odds(standard, luck, floor)
            table.insert(lines, ("\n  luck %g, at least %s, %d Kaiju"):format(luck, Rarity.List[floor].Id, n))
            for _, key in {"Rarity", "Category", "Mutation", "Species", "Archetype", "Origin", "Element"} do
                local ids = {}
                for id in odds[key] do table.insert(ids, id) end
                table.sort(ids, function(a, b) return odds[key][a] > odds[key][b] end)
                local words, worst, chi = {}, 0, 0
                for _, id in ids do
                    local p, seen = odds[key][id], (r.Seen[key][id] or 0)
                    local spread = math.sqrt(n * p * (1 - p))
                    local z = spread > 0 and (seen - n * p) / spread or 0
                    if n * p >= 5 then chi += (seen - n * p) ^ 2 / (n * p) end
                    if n * p >= 5 then worst = math.max(worst, math.abs(z)) end
                    table.insert(words, ("%s %.4f%% / %.4f%%"):format(tostring(id), p * 100, seen / n * 100))
                end
                for id in r.Seen[key] do assert((odds[key][id] or 0) > 0, key .. " " .. tostring(id) .. " should be impossible") end
                -- 4.5 standard deviations: a sound generator fails this once in about 150,000 looks.
                assert(worst < 4.5, ("%s is %.1f sigma off"):format(key, worst))
                table.insert(lines, ("  %-9s chi2 %.1f, worst %.1f sigma: %s"):format(key, chi, worst, table.concat(words, ", ")))
            end
            -- Category within each rarity, the table of the design itself.
            local worst = 0
            for _, rarity in Rarity.List do
                local total = r.Seen.Rarity[rarity.Id] or 0
                for id, percent in Category.Odds[rarity.Id] do
                    local seen, p = r.Seen.Joint[rarity.Id .. "/" .. id] or 0, percent / 100
                    assert(p > 0 or seen == 0, rarity.Id .. " made category " .. id)
                    if total * p >= 5 and p < 1 then worst = math.max(worst, math.abs(seen - total * p) / math.sqrt(total * p * (1 - p))) end
                end
            end
            assert(worst < 4.5, ("category per rarity is %.1f sigma off"):format(worst))
            table.insert(lines, ("  category within each rarity: worst %.1f sigma"):format(worst))
            if luck == 1 and floor == 1 then
                local words = {}
                for _, trait in Traits.Potential do
                    local x = r.Range[trait.Id]
                    assert(x[1] >= 1000 - trait.Band * 1000 - .5 and x[2] <= 1000 + trait.Band * 1000 + .5, trait.Id)
                    table.insert(words, ("%s %d-%d avg %.1f"):format(trait.Id, x[1], x[2], x[3]))
                end
                table.insert(lines, "  potential (1000 = normal): " .. table.concat(words, ", "))
            end
        end
        return table.concat(lines, "\n")
    end)

    check("every Kaiju is an individual", function()
        local seen, twins, ids = {}, 0, {}
        for i = 1, 20000 do
            local dna = G.roll(standard, Service.seed(), 1, 1)
            local list = {dna.rarity, dna.category, dna.mutation, dna.origin}
            for _, trait in Traits.Potential do table.insert(list, dna.potential[trait.Id]) end
            local key = table.concat(list, "/")
            if seen[key] then twins += 1 end
            seen[key] = true
            if i % 4000 == 0 then task.wait() end
        end
        for _ = 1, 3000 do local one = Service.create("Standard", 5) assert(not ids[one.id]) ids[one.id] = true end
        assert(twins <= 1, twins .. " twins")
        return twins .. " twins in 20000"
    end)

    check("the same seed gives the same Kaiju, and one step never moves another", function()
        for i = 1, 500 do
            local seed = Service.seed()
            assert(seed >= 0 and seed <= G.MaxSeed and seed % 1 == 0)
            assert(same(G.roll(standard, seed, 1.45, 2), G.roll(standard, seed, 1.45, 2)))
        end
        -- Known results, written down once: a change here means every stored seed has changed its meaning.
        local a, b = G.roll(standard, 123456789012345, 1, 1), G.roll(standard, 42, 1, 1)
        assert(a.rarity == "Legendary" and a.category == 4 and a.mutation == "None" and a.potential.Mass == 1045 and a.potential.Defense == 998, "golden seed 1")
        -- The species, and with it the origin, may change when a species is added. The version of the tables goes up then.
        assert(a.version == 3 and a.species == "Razorok" and a.origin == "Primordial", "species of golden seed 1")
        -- A new mutation or origin does not change the rarity, category or potential of an old seed.
        local w = world()
        w.Mutation = clone(Mutation)
        w.Mutation.List[4].Enabled, w.Mutation.List[4].VisualProfile = true, "Wild"
        w.Species = G.World.Species
        local other = G.compile(Profiles.ById.Standard, w)
        for seed = 1, 400 do
            local x, y = G.roll(standard, seed, 1, 1), G.roll(other, seed, 1, 1)
            assert(x.rarity == y.rarity and x.category == y.category and x.origin == y.origin and same(x.potential, y.potential))
        end
        return ("seed 42: %s, category %d, %s, %s"):format(b.rarity, b.category, b.mutation, b.origin)
    end)

    check("rare combinations exist and hold up", function()
        -- The first Titan of category V and the first Cosmic, found by looking, then checked from the seed alone.
        local wanted, seed = {TitanV = false, Cosmic = false, CosmicCommon = false}, 0
        while not (wanted.TitanV and wanted.Cosmic and wanted.CosmicCommon) and seed < 400000 do
            seed += 1
            local dna = G.roll(standard, seed, 1, 1)
            if dna.rarity == "Titan" and dna.category == 5 then wanted.TitanV = wanted.TitanV or seed end
            if dna.mutation == "Cosmic" then wanted.Cosmic = wanted.Cosmic or seed end
            if dna.mutation == "Cosmic" and dna.rarity == "Common" then wanted.CosmicCommon = wanted.CosmicCommon or seed end
            if seed % 20000 == 0 then task.wait() end
        end
        for name, at in wanted do
            assert(at, name .. " never came")
            local dna = G.roll(standard, at, 1, 1)
            assert(#G.check(dna) == 0 and #G.check(dna, true) == 0)
        end
        return ("Titan V at seed %d, Cosmic at %d, Cosmic Common at %d"):format(wanted.TitanV, wanted.Cosmic, wanted.CosmicCommon)
    end)

    check("the first egg always fits the introduction", function()
        local pool = Service.pool("Starter")
        for i = 1, 4000 do
            local dna = G.roll(pool, i * 104729, 1, 1)
            assert(dna.species == "Voltide" and dna.rarity == "Common" and dna.category == 2 and dna.mutation == "None")
            for _, trait in Traits.Potential do assert(dna.potential[trait.Id] >= 1000) end
        end
        -- The town may never come later than for a plain Kaiju.
        local function opens(t) for xp = 1700, 3200, 5 do if P.stats(xp, 4, t and Stats.traits(t, xp) or nil).Score >= P.TownPower then return xp end end end
        local plain, latest = opens(), 0
        for i = 1, 300 do latest = math.max(latest, opens(G.roll(pool, i * 7, 1, 1)) or 9999) end
        assert(latest <= plain, ("town at %d instead of %d"):format(latest, plain))
        return ("town opens at %d XP at the latest, a plain Kaiju at %d"):format(latest, plain)
    end)

    check("luck and the promises: second egg, ten eggs", function()
        assert(L.floor(2, 0) == 2 and L.floor(30, L.Pity - 1) == Rarity.ById.Epic.Order and L.floor(30, 3) == 1)
        assert(L.luck(0, 1) == 1 and L.luck(500, 1) == L.LuckLimit)
        local one, five = G.odds(standard, 1, 1).Rarity, G.odds(standard, 5, 1).Rarity
        assert(five.Legendary > 2 * one.Legendary and five.Common < one.Common and five.Titan > one.Titan)
        for _, floor in {1, 2, 4} do
            local total = 0
            for id, p in G.odds(standard, 3, floor).Rarity do total += p assert(Rarity.ById[id].Order >= floor or p == 0) end
            assert(math.abs(total - 1) < 1e-9)
        end
        local pity, worst = 0, 0
        for g = 3, 4000 do
            local dna = G.roll(standard, g * 6151, 1, L.floor(g, pity))
            pity = if Rarity.ById[dna.rarity].Order >= L.Promise then 0 else pity + 1
            worst = math.max(worst, pity)
        end
        assert(worst < L.Pity)
        return ("longest wait for an Epic: %d eggs"):format(worst)
    end)

    check("content that is not ready is left out, and the rest adds up again", function()
        local function pool(change, profile, available) return G.compile(profile or Profiles.ById.Standard, world(change), available) end
        -- No models: never generated, and reported.
        local missing = pool(nil, nil, function(species) return species.Id ~= "Testling" end)
        assert(#missing.Problems == 1 and missing.Problems[1]:find("models"))
        assert(G.odds(missing).Species.Testling == nil and math.abs(G.odds(missing).Species.Voltide - 1) < 1e-9)
        -- With models: both, each only with what it supports.
        local both = pool()
        local r = G.simulate(both, 30000, 5, 1, 1)
        assert(r.Invalid == 0 and r.Seen.Species.Testling > 0 and r.Seen.Element.Toxic > 0 and r.Seen.Archetype.Insectoid == r.Seen.Species.Testling)
        for i = 1, 3000 do
            local dna = G.roll(both, i * 31, 1, 1)
            if dna.species == "Testling" then assert(dna.category <= 3 and (dna.rarity == "Common" or dna.rarity == "Rare") and dna.element ~= "Electric") else assert(dna.element == "Electric") end
        end
        -- Unknown archetype, no elements, an empty profile.
        assert(#pool(function(s) s.Archetype = "Dragon" end).Problems > 0 and G.odds(pool(function(s) s.Archetype = "Dragon" end)).Species.Testling == nil)
        assert(#pool(function(s) s.SupportedElements = {} end).Problems > 0)
        local empty = pool(nil, {Id = "Empty", Species = {Nobody = true}})
        assert(#empty.Problems > 0 and G.roll(empty, 1) == nil, "nothing instead of something broken")
        -- A promise that cannot be kept becomes the best there is.
        assert(G.roll(pool(nil, {Id = "Low", Rarities = {Common = true}}), 9, 1, 6).rarity == "Common")
        -- Profiles can narrow every pool.
        local narrow = G.odds(pool(nil, {Id = "N", Archetypes = {Insectoid = true}, Elements = {Toxic = true}, Categories = {[3] = 1}, Mutations = {Golden = 1}, Origins = {Abyssal = true}}))
        assert(narrow.Element.Toxic > .999 and narrow.Category[3] > .999 and narrow.Mutation.Golden > .999 and narrow.Archetype.Insectoid > .999)
        return missing.Problems[1]
    end)

    check("broken tables are found before anybody gets an egg", function()
        local function audit(change)
            local w = {}
            for key, value in G.World do w[key] = clone(value) end
            change(w)
            return #G.audit(w)
        end
        assert(audit(function() end) == 0)
        for i, change in {
            function(w) w.Rarity.List[1].Weight = 4000 end, function(w) w.Category.Odds.Epic[2] = 90 end, function(w) w.Category.Odds.Rare = nil end,
            function(w) w.Mutation.List[4].Enabled = true end, function(w) w.Species.List[1].Archetype = "Dragon" end,
            function(w) w.Species.List[1].SupportedOrigins.Moon = 3 end, function(w) w.Species.List[1].SizeProfile.Max = 1.4 end,
            function(w) w.Mutation.List[1].Weight = 0 / 0 end, function(w) table.insert(w.Species.List, w.Species.List[1]) end,
        } do assert(audit(change) > 0, "mistake " .. i .. " was not found") end
    end)

    check("a save is checked, and only a wrong one is refused", function()
        local good = G.roll(standard, 11, 1, 1)
        for i, change in {
            function(d) d.species = "Nope" end, function(d) d.rarity = "Ultra" end, function(d) d.category = 6 end, function(d) d.category = 2.5 end,
            function(d) d.mutation = "None2" end, function(d) d.seed = -1 end, function(d) d.seed = 0 / 0 end, function(d) d.potential.Height = 9000 end,
            function(d) d.potential.Speed = nil end, function(d) d.potential = nil end, function(d) d.element = 5 end, function(d) d.version = "1" end,
        } do
            local d = clone(good)
            change(d)
            assert(#G.check(d, true) > 0, "mistake " .. i)
        end
        -- Turned off since: still valid in a save, not in a new egg.
        local old = clone(good)
        old.mutation = "Magma"
        assert(#G.check(old, true) == 0 and #G.check(old) > 0)
        local s, memory = open(base())
        assert(Profile.save(s, true))
        for i, change in {
            function(d) d.kaiju.owner = 78 end, function(d) d.kaiju.id = "" end, function(d) d.kaiju = nil end, function(d) d.kaiju.dna.rarity = "Ultra" end,
            function(d) d.titans = {{id = "a", owner = 5, created = 1, dna = clone(good), strain = "Tide", xp = 3200, gen = 1}} end,
            function(d) d.titans = {{id = "a", owner = 77, created = 1, dna = clone(good), strain = "Tide", xp = 1, gen = 1}, {id = "a", owner = 77, created = 1, dna = clone(good), strain = "Tide", xp = 1, gen = 2}} end,
            function(d) d.version = Profile.Version + 1 end, function(d) d.log = {["Tide/Rare"] = {n = 0, xp = 3200}} end, function(d) d.nextEgg = -4 end,
        } do
            local d = clone(memory.value)
            change(d)
            assert(not pcall(Profile.normalize, d, 77), "save mistake " .. i)
        end
        assert(pcall(Profile.normalize, clone(memory.value), 77))
    end)

    check("saves from before genetics: nothing lost, exactly as strong, always the same result", function()
        local raw = base({gen = 7, gene = "Golden", strain = "Aurora", part = .25, peak = 3200, hunt = 11, pity = 4, seed = "Mix", pantry = 12, guard = "Magma/Cosmic", soft = true, film = "Short",
            research = {Growth = 5, Might = 3, Armor = 2}, threat = {Town = 9},
            log = {["Magma/Wild"] = {n = 3, xp = 3200}, ["Magma/Cosmic"] = {n = 1, xp = 3100}, ["Tide/Glowing"] = {n = 14, xp = 3200}, ["Rift/Crystal"] = {n = 2, xp = 3200}, ["Frost/Prismatic"] = {n = 1, xp = 3200}}})
        local a, b = Profile.normalize(clone(raw), 77), Profile.normalize(clone(raw), 77)
        a.left, b.left = nil, nil
        assert(same(a, b), "the same twice")
        assert(same(Profile.normalize(clone(a), 77), a), "stable once migrated")
        local s, _, shown = open(clone(raw))
        Dynasty.publish(s)
        assert(s.gen == 7 and s.xp == 3000 and s.strain == "Aurora" and s.part == .25 and s.peak == 3200 and s.hunt == 11 and s.pity == 4 and s.seed == nil and s.pantry == 12 and s.soft and s.film == "Short")
        assert(s.balance == 900 and s.cargo.Scrap == 12 and s.field == 3 and s.tier == 3 and s.research.Growth == 5 and s.threat.Town == 9 and #s.materials == 1 and #s.data.stock == 4)
        assert(s.kaiju.dna.rarity == "Rare" and s.kaiju.dna.mutation == "Golden" and s.kaiju.dna.category == 3 and s.kaiju.dna.version == 0 and s.kaiju.owner == 77)
        assert(Dynasty.look(s) == "Aurora/Golden" and #s.titans == 4 and L.entries(s.log) == 4 and s.log["Frost/Prismatic"].n == 1)
        assert(shown.Guard:find("Magma/Cosmic/Legendary/1.000", 1, true) and s.log["Tide/Uncommon"].n == 14)
        -- The old rule: strength of the gene, copies and research on a plain Kaiju.
        local strength = {Wild = 1, Glowing = 1.08, Golden = 1.18, Crystal = 1.3, Cosmic = 1.5}
        local function before(xp, stage, gene, n)
            local k = strength[gene] * (1 + .04 * math.clamp(n - 1, 0, 10))
            return P.stats(xp, stage, {HP = k * S.bonus("Armor", 2), Attack = k * S.bonus("Might", 3), Arc = k * S.bonus("Might", 3), Defense = 1, Speed = 1, Size = 1})
        end
        for look, entry in raw.log do
            local strain, gene = look:match("(%a+)/(%a+)")
            if not strength[gene] or strain == "Frost" then continue end
            local id
            for _, titan in s.titans do if L.look(titan.strain, L.finish(titan)) == look then id = titan.id end end
            local now, old = Dynasty.fighter(s, id), before(entry.xp, 4, gene, entry.n)
            assert(now and math.abs(now.Score - old.Score) <= 1 and math.abs(now.HP - old.HP) <= 1 and math.abs(now.Scale - old.Scale) < 1e-9, look)
        end
        local now, old = Dynasty.fighter(s, "Current"), before(3000, 4, "Golden", 1)
        assert(math.abs(now.Score - old.Score) <= 1 and now.Scale == old.Scale and shown.Appetite == L.appetite(7), "the one at home")
        -- Versions 1 and 2, and an egg nobody touched.
        assert(Profile.normalize({version = 2, xp = 700, field = 1, tier = 1}, 77).kaiju.dna.profile == "Legacy")
        assert(Profile.normalize(base({xp = 0, stage = 1, gen = 1, gene = "Wild"}), 77).kaiju.dna.profile == "Starter")
        assert(not pcall(Profile.normalize, base({gene = "Nope"}), 77))
    end)

    check("one roll for one egg: hatching, growing, leaving and coming back change nothing", function()
        local s, memory = open(nil)
        local born = clone(s.kaiju)
        assert(born.dna.profile == "Starter" and born.owner == 77 and born.created > 0)
        raise(s, 300)
        assert(Profile.save(s, true))
        for _ = 1, 5 do
            local again = open(memory.value)
            assert(same(again.kaiju, born), "came back as another Kaiju")
            memory.value.owner = nil
        end
        local t = open(memory.value)
        assert(t.xp == s.xp and t.stage == 2)
        raise(t, L.TitanXP)
        assert(same(t.kaiju, born) and t.stage == 4)
    end)

    check("a double request, a crash and a failing store never make two", function()
        local s, memory = open(nil)
        raise(s, L.TitanXP)
        s.nextEgg, s.hunt = 987654321, 1
        assert(Profile.save(s, true))
        local function release()
            local x, m = open(clone(memory.value))
            local titan = assert(Dynasty.release(x))
            assert(Dynasty.release(x) == nil and Dynasty.release(x) == nil, "a second request")
            assert(#x.titans == 1 and x.titans[1].id == titan.id and x.kaiju.id ~= titan.id and x.gen == 2)
            return x, m
        end
        local a, b = release(), release()
        -- The server went down before it saved: the same egg comes back.
        assert(same(a.kaiju.dna, b.kaiju.dna) and a.kaiju.dna.seed == 987654321, "another egg after a crash")
        assert(a.nextEgg and a.nextEgg ~= 987654321)
        -- Two failed writes, then a good one. Nothing doubled.
        local c, m = release()
        m.fail = 2
        assert(Profile.save(c, true) and #m.value.titans == 1 and m.value.gen == 2 and m.fail == 0)
        local d = open(m.value)
        assert(#d.titans == 1 and same(d.kaiju.dna, a.kaiju.dna) and L.entries(d.log) == 1)
        -- No next egg to give: the Kaiju stays as it is.
        local e = open(clone(memory.value))
        local real = Service.create
        Service.create = function() end
        local titan = Dynasty.release(e)
        Service.create = real
        assert(titan == nil and e.stage == 4 and e.xp == L.TitanXP and #e.titans == 0 and e.gen == 1)
    end)

    check("every Kaiju has one owner, and nobody uses somebody else's", function()
        local mine, theirs = open(nil, 77), open(nil, 78)
        raise(mine, L.TitanXP) raise(theirs, L.TitanXP)
        mine.hunt, theirs.hunt = 1, 1
        local a, b = Dynasty.release(mine), Dynasty.release(theirs)
        assert(a.owner == 77 and b.owner == 78 and a.id ~= b.id)
        assert(Dynasty.fighter(mine, a.id) and Dynasty.fighter(mine, b.id) == nil and not Dynasty.guard(theirs, a.id))
        for _, wrong in {"Tide/Wild", "x", 5, {}, true, "", "Current/Wild"} do assert(Dynasty.fighter(mine, wrong) == nil and not Dynasty.guard(mine, wrong)) end
        assert(not same(mine.kaiju, theirs.kaiju) and mine.titans ~= theirs.titans)
        -- A save of one player under the key of another does not load.
        local s, m = open(nil, 77)
        raise(s, 100)
        assert(Profile.save(s, true))
        assert(open(m.value, 78) == nil)
    end)

    check("size, strength and appetite stay within what the game was built for", function()
        local species = Species.List[1]
        local full = species.Stages[4].Max
        local low, high = {math.huge, math.huge}, {0, 0}
        local worst = {}
        for i = 1, 30000 do
            local dna = G.roll(standard, i * 15485863 % G.MaxSeed, 5, 1)
            local size = Stats.size(dna)
            assert(not Archetype.outside(species.SizeProfile.Height * full * size, species.SizeProfile.Width * full * size, species.SizeProfile.Length * full * size), "size " .. size)
            low[1], high[1] = math.min(low[1], size), math.max(high[1], size)
            local score = P.stats(L.TitanXP, 4, Stats.traits(dna, L.TitanXP)).Score
            low[2], high[2] = math.min(low[2], score), math.max(high[2], score)
            local w = worst[dna.category] or {math.huge, 0}
            w[1], w[2] = math.min(w[1], score), math.max(w[2], score)
            worst[dna.category] = w
            assert(Stats.class(dna, 4, score) == dna.category, ("category %d only reaches %d with %d"):format(dna.category, Stats.class(dna, 4, score), score))
            assert(score >= P.TownPower * .9, "useless")
            assert(Stats.traits(dna, 0).HP == 1 and Stats.traits(dna, 480).Size == 1 and Stats.class(dna, 2, 0) == 1, "a hatchling has no full power")
        end
        local words = {}
        for id, w in worst do table.insert(words, ("%s %d-%d"):format(Category.List[id].Numeral, w[1], w[2])) end
        return ("size %.3f-%.3f, power by category: %s"):format(low[1], high[1], table.concat(words, ", "))
    end)

    check("traits show when they should, and the eight events come once each", function()
        local s, _, shown, told = open(nil)
        s.gen, s.pity, s.nextEgg = 3, 0, nil
        -- A Voltide with a mutation, found by seed.
        local seed, found = 0, nil
        repeat seed += 1 found = G.roll(standard, seed, 1, 1) until found.mutation == "Golden" and found.species == "Voltide"
        s.kaiju = Service.create("Standard", 77, seed, 1, 1)
        local heard = {}
        local links = {}
        for name, event in Events.Events do table.insert(links, event.Event:Connect(function(_, id, info) table.insert(heard, {name, id, info}) end)) end
        Dynasty.publish(s)
        Events.entered(s)
        local function view() return game.HttpService:JSONDecode(shown.Kaiju) end
        assert(view().Rarity and view().Element and not view().Mutation and not view().Species and not view().Potential and shown.Look == "Tide/Wild", "an egg tells too much")
        s.stage = 2
        Dynasty.grown(s)
        Events.entered(s)
        assert(view().Mutation == "Golden" and view().Species == "Voltide" and view().Archetype == "Reptilian" and view().Origin and not view().Potential and shown.Look == "Tide/Golden")
        raise(s, 481)
        assert(view().Potential and view().Class == 1 and not view().Genes)
        raise(s, L.TitanXP)
        assert(#view().Genes == #Traits.Potential and view().Class == s.kaiju.dna.category)
        task.wait(.1)
        local names = {}
        for _, x in heard do assert(x[2] == s.kaiju.id) names[x[1]] = (names[x[1]] or 0) + 1 end
        for _, link in links do link:Disconnect() end
        for _, name in {"EggAcquired", "EggHatched", "SpeciesDiscovered", "RarityRevealed", "MutationRevealed", "Matured", "Evolved"} do assert(names[name] == 1, name .. " " .. tostring(names[name])) end
        assert((names.CategoryIncreased or 0) >= math.min(1, s.kaiju.dna.category - 1) and (names.CategoryIncreased or 0) <= 4)
        for _, row in Discovery.Rows do
            for stage = 1, 4 do assert(#Discovery.describe(Discovery.view(s.kaiju.dna, stage, 1), row.Id) > 0) end
        end
        return "category went up " .. (names.CategoryIncreased or 0) .. " time(s)"
    end)

    check("a full collection stays small and keeps what matters", function()
        local s, memory, shown = open(nil)
        for i = 1, Persistence.Limit + 40 do
            local one = Service.create("Standard", 77, i * 7717, 3, 1)
            one.strain, one.xp, one.gen = L.Strains[i % 4 + 1].Id, L.TitanXP, i
            local cell = L.cell(one.strain, one.dna.rarity)
            s.log[cell] = {n = (s.log[cell] and s.log[cell].n or 0) + 1, xp = one.xp}
            Persistence.room(s.titans, s.guard)
            table.insert(s.titans, one)
            if i == 1 then s.guard = one.id end
        end
        local mutated, all = 0, 0
        for i = 1, Persistence.Limit + 40 do if G.roll(standard, i * 7717, 3, 1).mutation ~= "None" then all += 1 end end
        for _, titan in s.titans do if titan.dna.mutation ~= "None" then mutated += 1 end end
        assert(#s.titans == Persistence.Limit and Dynasty.titan(s, s.guard) and mutated == all, "a mutated Titan was given up")
        local clock = os.clock()
        Dynasty.publish(s)
        local published = os.clock() - clock
        clock = os.clock()
        assert(Profile.save(s, true))
        local saved = os.clock() - clock
        local bytes = #game.HttpService:JSONEncode(memory.value)
        assert(bytes < 1e6, bytes)
        local b = open(memory.value)
        assert(#b.titans == Persistence.Limit and L.entries(b.log) == L.entries(s.log))
        return ("%d Titans: save %.0f kB, publish %.1f ms, save %.1f ms, log to the owner %.0f kB"):format(#s.titans, bytes / 1000, published * 1000, saved * 1000, #shown.Titans / 1000)
    end)

    table.insert(report, failures == 0 and "ALL PASS" or failures .. " FAILED")
    return table.concat(report, "\n")
end
