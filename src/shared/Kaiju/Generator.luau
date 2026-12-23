-- Turns a seed into the genetics of one Kaiju. Pure arithmetic: no services, no state, the same answer for the
-- same seed, version and context on every machine. The server alone makes seeds (server/Kaiju/GenerationService).
-- Every step draws from its own stream, seed + name of the step, so new content in one step never shifts the
-- others. Impossible outcomes are taken out before the roll; the remaining weights count as the new whole.
local folder = script.Parent
local Generator = {}
Generator.World = {
    Rarity = require(folder.RarityConfig), Category = require(folder.CategoryConfig), Mutation = require(folder.MutationRegistry),
    Species = require(folder.SpeciesRegistry), Archetype = require(folder.ArchetypeRegistry), Traits = require(folder.Traits),
}
local Profiles = require(folder.GenerationProfiles)
local bxor, rshift = bit32.bxor, bit32.rshift
local WORD = 2 ^ 32
Generator.MaxSeed = 2 ^ 53 - 1

-- 32-bit multiplication without losing the low bits.
local function mul(a, b)
    local high = rshift(a, 16)
    return ((high * b) % 65536 * 65536 + (a - high * 65536) * b) % WORD
end
local function scramble(h)
    h = mul(bxor(h, rshift(h, 16)), 0x85EBCA6B)
    h = mul(bxor(h, rshift(h, 13)), 0xC2B2AE35)
    return bxor(h, rshift(h, 16))
end
local salts = {}
local function salt(step)
    local h = salts[step]
    if not h then
        h = 0x811C9DC5
        for i = 1, #step do h = mul(bxor(h, step:byte(i)), 0x01000193) end
        salts[step] = h
    end
    return h
end
-- A number from 0 up to 1 for one step of one seed.
function Generator.random(seed, step)
    local h = scramble(bxor(seed % WORD, salt(step)))
    return scramble(bxor(h, math.floor(seed / WORD), 0x9E3779B9)) / WORD
end

local function pick(list, u, weight)
    local total = 0
    for _, item in list do total += weight and weight(item) or item.Weight end
    local x = u * total
    local last
    for _, item in list do
        local w = weight and weight(item) or item.Weight
        if w > 0 then
            last = item
            x -= w
            if x < 0 then return item end
        end
    end
    return last
end

-- Weight of an id in a pool of a profile, or nil when the profile leaves it out.
local function allowed(pool, id, weight)
    if pool == nil then return weight end
    local value = pool[id]
    if value == nil or value == false then return end
    return if value == true then weight else value
end
local function add(list, id, weight)
    if weight and weight > 0 then table.insert(list, {Id = id, Weight = weight}) end
end
-- A stable order for pools written as {Id = weight}.
local function sorted(pool)
    local ids = {}
    for id in pool or {} do table.insert(ids, id) end
    table.sort(ids)
    return ids
end

-- Everything that can come out of a profile. available(species): whether its models are there.
-- Problems lists what was left out because it is not complete, in words.
function Generator.compile(profile, world, available)
    world = world or Generator.World
    local pool = {Profile = profile, World = world, Rarities = {}, Problems = {}}
    local function problem(text) if not table.find(pool.Problems, text) then table.insert(pool.Problems, text) end end
    for _, rarity in world.Rarity.List do
        local weight = allowed(profile.Rarities, rarity.Id, rarity.Weight)
        if not weight or weight <= 0 then continue end
        local species = {}
        for _, kind in world.Species.List do
            if not kind.Enabled or not table.find(kind.SupportedRarities, rarity.Id) then continue end
            if not world.Archetype.ById[kind.Archetype] then problem(kind.Id .. ": unknown archetype " .. tostring(kind.Archetype)) continue end
            if profile.Archetypes and not profile.Archetypes[kind.Archetype] then continue end
            local share = allowed(profile.Species, kind.Id, kind.Weight)
            if not share or share <= 0 then continue end
            if available and not available(kind) then problem(kind.Id .. ": models are missing") continue end
            local entry = {Id = kind.Id, Weight = share, Origins = {}, Elements = {}, Categories = {}, Mutations = {}}
            for _, id in sorted(kind.SupportedOrigins) do
                if world.Traits.Origins[id] then add(entry.Origins, id, allowed(profile.Origins, id, kind.SupportedOrigins[id])) else problem(kind.Id .. ": unknown origin " .. id) end
            end
            for _, id in sorted(kind.SupportedElements) do
                if world.Traits.Elements[id] then add(entry.Elements, id, allowed(profile.Elements, id, kind.SupportedElements[id])) else problem(kind.Id .. ": unknown element " .. id) end
            end
            for id, odds in world.Category.Odds[rarity.Id] or {} do
                if table.find(kind.SupportedCategories, id) then add(entry.Categories, id, allowed(profile.Categories, id, odds)) end
            end
            for _, mutation in world.Mutation.List do
                if not mutation.Enabled or not table.find(kind.SupportedMutations, mutation.Id) then continue end
                if mutation.CompatibleSpecies and not table.find(mutation.CompatibleSpecies, kind.Id) then continue end
                if not mutation.VisualProfile then problem(mutation.Id .. ": enabled without a visual profile") continue end
                add(entry.Mutations, mutation.Id, allowed(profile.Mutations, mutation.Id, mutation.Weight))
            end
            local empty
            for _, key in {"Origins", "Elements", "Categories", "Mutations"} do if #entry[key] == 0 then empty = key end end
            if empty then problem(("%s %s: no %s left"):format(rarity.Id, kind.Id, empty:lower())) else table.insert(species, entry) end
        end
        if #species > 0 then table.insert(pool.Rarities, {Id = rarity.Id, Order = rarity.Order, Weight = weight, Bend = rarity.Bend, Low = rarity.Low, Species = species}) end
    end
    if #pool.Rarities == 0 then problem(profile.Id .. ": nothing can come out of this profile") end
    return pool
end

-- luck and floor are part of the outcome, so they are rounded and stored with it.
local function context(luck, floor)
    return math.floor((luck or 1) * 1000 + .5) / 1000, floor or 1
end
local function chance(pool, luck, floor)
    local top = pool.Rarities[#pool.Rarities]
    -- A promise nothing can keep becomes the best this pool has.
    if top and top.Order < floor then floor = top.Order end
    return function(rarity) return if rarity.Order < floor then 0 else rarity.Weight * luck ^ rarity.Bend end
end

-- The genetics of one egg. Returns nil when the pool is empty: then there is no egg, instead of a broken one.
function Generator.roll(pool, seed, luck, floor)
    if #pool.Rarities == 0 then return end
    luck, floor = context(luck, floor)
    local random = Generator.random
    local rarity = pick(pool.Rarities, random(seed, "Rarity"), chance(pool, luck, floor))
    local species = pick(rarity.Species, random(seed, "Species"))
    local dna = {
        version = Profiles.Version, profile = pool.Profile.Id, seed = seed, luck = luck, floor = floor,
        rarity = rarity.Id, species = species.Id,
        origin = pick(species.Origins, random(seed, "Origin")).Id,
        element = pick(species.Elements, random(seed, "Element")).Id,
        category = pick(species.Categories, random(seed, "Category")).Id,
        mutation = pick(species.Mutations, random(seed, "Mutation")).Id,
        potential = {},
    }
    local low = math.max(pool.Profile.Low or -1, rarity.Low)
    for _, trait in pool.World.Traits.Potential do
        -- Two draws, so an ordinary value is common and an extreme one is special.
        local u = (random(seed, trait.Id .. "1") + random(seed, trait.Id .. "2")) / 2
        dna.potential[trait.Id] = 1000 + math.floor(trait.Band * (low + (1 - low) * u) * 1000 + .5)
    end
    return dna
end

-- The real chances of this pool, after everything impossible was taken out.
function Generator.odds(pool, luck, floor)
    luck, floor = context(luck, floor)
    local weigh = chance(pool, luck, floor)
    local out = {Rarity = {}, Species = {}, Archetype = {}, Origin = {}, Element = {}, Category = {}, Mutation = {}}
    local function share(list, target, part)
        local total = 0
        for _, item in list do total += item.Weight end
        for _, item in list do target[item.Id] = (target[item.Id] or 0) + part * item.Weight / total end
    end
    local total = 0
    for _, rarity in pool.Rarities do total += weigh(rarity) end
    for _, rarity in pool.Rarities do
        local p = weigh(rarity) / total
        out.Rarity[rarity.Id] = p
        local all = 0
        for _, species in rarity.Species do all += species.Weight end
        for _, species in rarity.Species do
            local part = p * species.Weight / all
            local kind = pool.World.Species.ById[species.Id]
            out.Species[species.Id] = (out.Species[species.Id] or 0) + part
            out.Archetype[kind.Archetype] = (out.Archetype[kind.Archetype] or 0) + part
            share(species.Origins, out.Origin, part)
            share(species.Elements, out.Element, part)
            share(species.Categories, out.Category, part)
            share(species.Mutations, out.Mutation, part)
        end
    end
    return out
end

-- What is wrong with these genetics, in words; empty when nothing is.
-- known: only ask whether this version can show and count them. That is the test for a save: content that was
-- turned off later must never lock a player out. Without it: could ordinary generation have made this?
function Generator.check(dna, known, world)
    world = world or Generator.World
    local list = {}
    local function need(ok, text) if not ok then table.insert(list, text) end return ok end
    if not need(type(dna) == "table", "no genetics") then return list end
    local function whole(n) return type(n) == "number" and n == n and n % 1 == 0 end
    need(whole(dna.version) and dna.version >= 0, "version")
    need(whole(dna.seed) and dna.seed >= 0 and dna.seed <= Generator.MaxSeed, "seed")
    need(type(dna.profile) == "string", "profile")
    local species = need(type(dna.species) == "string" and world.Species.ById[dna.species] ~= nil, "species " .. tostring(dna.species)) and world.Species.ById[dna.species]
    local rarity = need(type(dna.rarity) == "string" and world.Rarity.ById[dna.rarity] ~= nil, "rarity " .. tostring(dna.rarity))
    local category = need(whole(dna.category) and world.Category.List[dna.category] ~= nil, "category " .. tostring(dna.category))
    local mutation = need(type(dna.mutation) == "string" and world.Mutation.ById[dna.mutation] ~= nil, "mutation " .. tostring(dna.mutation)) and world.Mutation.ById[dna.mutation]
    local origin = need(type(dna.origin) == "string" and world.Traits.Origins[dna.origin] ~= nil, "origin " .. tostring(dna.origin))
    local element = need(type(dna.element) == "string" and world.Traits.Elements[dna.element] ~= nil, "element " .. tostring(dna.element))
    if need(type(dna.potential) == "table", "potential") then
        for _, trait in world.Traits.Potential do
            local n = dna.potential[trait.Id]
            -- Bands may change later: a save only has to be sane.
            local band = known and .5 or trait.Band + .0005
            need(whole(n) and math.abs(n / 1000 - 1) <= band, "potential " .. trait.Id)
        end
    end
    if known or not species then return list end
    need(species.Enabled, species.Id .. " is not enabled")
    if rarity then need(table.find(species.SupportedRarities, dna.rarity), species.Id .. " cannot be " .. dna.rarity) end
    if origin then need((species.SupportedOrigins[dna.origin] or 0) > 0, species.Id .. " has no origin " .. dna.origin) end
    if element then need((species.SupportedElements[dna.element] or 0) > 0, species.Id .. " has no moves for " .. dna.element) end
    if category then
        need(table.find(species.SupportedCategories, dna.category), species.Id .. " cannot reach category " .. dna.category)
        if rarity then need(world.Category.Odds[dna.rarity][dna.category] > 0, dna.rarity .. " is never category " .. dna.category) end
    end
    if mutation then
        need(mutation.Enabled and mutation.VisualProfile, mutation.Id .. " has no look yet")
        need(table.find(species.SupportedMutations, mutation.Id) and (not mutation.CompatibleSpecies or table.find(mutation.CompatibleSpecies, species.Id)), species.Id .. " cannot carry " .. mutation.Id)
    end
    return list
end

-- Mistakes in the tables themselves, in words. Checked when a server starts and by the tests.
function Generator.audit(world)
    world = world or Generator.World
    local list = {}
    local function need(ok, text) if not ok then table.insert(list, text) end return ok end
    local function positive(n) return type(n) == "number" and n == n and n >= 0 and n < math.huge end
    local total = 0
    for _, rarity in world.Rarity.List do
        need(positive(rarity.Weight), rarity.Id .. ": weight")
        total += positive(rarity.Weight) and rarity.Weight or 0
        need(positive(rarity.Bend) and type(rarity.Low) == "number" and math.abs(rarity.Low) <= 1, rarity.Id .. ": bend or low")
        local row, sum = world.Category.Odds[rarity.Id], 0
        if need(type(row) == "table" and #row == #world.Category.List, rarity.Id .. ": no category odds") then
            for _, n in row do
                need(positive(n), rarity.Id .. ": category odds")
                sum += positive(n) and n or 0
            end
            need(math.abs(sum - 100) < 1e-6, ("%s: category odds add up to %g"):format(rarity.Id, sum))
        end
    end
    need(total == 10000, "rarity weights add up to " .. total)
    total = 0
    for _, mutation in world.Mutation.List do
        need(positive(mutation.Weight), mutation.Id .. ": weight")
        total += positive(mutation.Weight) and mutation.Weight or 0
        need(not mutation.Enabled or mutation.VisualProfile ~= nil, mutation.Id .. ": enabled without a visual profile")
    end
    need(total == 10000, "mutation weights add up to " .. total)
    local seen = {}
    for _, species in world.Species.List do
        local id = tostring(species.Id)
        need(not seen[id], id .. ": twice")
        seen[id] = true
        need(world.Archetype.ById[species.Archetype] ~= nil, id .. ": archetype")
        for key, known in {SupportedOrigins = world.Traits.Origins, SupportedElements = world.Traits.Elements} do
            for name in species[key] or {} do need(known[name] ~= nil, ("%s: %s %s"):format(id, key, name)) end
            need(next(species[key] or {}) ~= nil, id .. ": no " .. key)
        end
        for _, name in species.SupportedMutations or {} do need(world.Mutation.ById[name] ~= nil, id .. ": mutation " .. name) end
        for _, name in species.SupportedRarities or {} do need(world.Rarity.ById[name] ~= nil, id .. ": rarity " .. name) end
        for _, name in species.SupportedCategories or {} do need(world.Category.List[name] ~= nil, id .. ": category " .. tostring(name)) end
        need(type(species.BaseStats) == "table" and type(species.SizeProfile) == "table", id .. ": stats or size")
        local size = species.SizeProfile
        if size and species.Stages and species.Stages[4] then
            local full = species.Stages[4].Max
            for _, k in {size.Min, size.Max} do
                local wrong = world.Archetype.outside(size.Height * full * k, size.Width * full * k, size.Length * full * k)
                need(not wrong, ("%s: %s out of bounds at size %g"):format(id, tostring(wrong), k))
            end
        end
    end
    return list
end

-- Counts of n Kaiju, without making any model. pause: called now and then, so a long run never blocks.
function Generator.simulate(pool, n, first, luck, floor, pause)
    local seen = {Rarity = {}, Species = {}, Archetype = {}, Origin = {}, Element = {}, Category = {}, Mutation = {}, Joint = {}}
    local range, invalid = {}, 0
    for _, trait in pool.World.Traits.Potential do range[trait.Id] = {math.huge, -math.huge, 0} end
    local function count(key, id) seen[key][id] = (seen[key][id] or 0) + 1 end
    for i = 1, n do
        local dna = Generator.roll(pool, (first + i * 7919) % Generator.MaxSeed, luck, floor)
        count("Rarity", dna.rarity) count("Species", dna.species) count("Origin", dna.origin) count("Element", dna.element)
        count("Category", dna.category) count("Mutation", dna.mutation) count("Joint", dna.rarity .. "/" .. dna.category)
        count("Archetype", pool.World.Species.ById[dna.species].Archetype)
        for id, r in range do
            local x = dna.potential[id]
            r[1], r[2], r[3] = math.min(r[1], x), math.max(r[2], x), r[3] + x
        end
        if #Generator.check(dna, false, pool.World) > 0 then invalid += 1 end
        if pause and i % 4000 == 0 then pause(i) end
    end
    for _, r in range do r[3] /= n end
    return {Seen = seen, Range = range, Invalid = invalid, Count = n}
end

return Generator
