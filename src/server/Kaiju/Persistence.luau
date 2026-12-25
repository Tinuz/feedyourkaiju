-- The Kaiju part of a save: the one that is being raised, every Titan, and how often each cell of the Titan
-- Log was raised. Reads version 4 and later strictly and turns version 3, from before genetics, into it.
-- A value that is there but wrong stops the load, and the save stays as it is.
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local L = require(shared.Lineage)
local Generator = require(shared.Kaiju.Generator)
local Species = require(shared.Kaiju.SpeciesRegistry)
local Rarity = require(shared.Kaiju.RarityConfig)
local Traits = require(shared.Kaiju.Traits)
local Persistence = {}
-- Bodies kept one by one. Beyond this the weakest double without a mutation gives up its own entry; the count
-- of its cell stays. That is hundreds of hours, and keeps a save far below what a DataStore can hold.
Persistence.Limit = 500

local function whole(n, low, high) return type(n) == "number" and n == n and n % 1 == 0 and n >= low and n <= high end

-- One individual: whose it is and what it was born with. known: this server can show and count it.
local function individual(raw, owner, extra)
    assert(type(raw) == "table" and type(raw.id) == "string" and #raw.id > 0 and #raw.id <= 64, "Kaiju id")
    assert(whole(raw.owner, -1e15, 1e15) and (owner == nil or raw.owner == owner), "Kaiju owner")
    assert(whole(raw.created, 0, 1e12) and type(raw.dna) == "table", "Kaiju record")
    assert(raw.finish == nil or type(raw.finish) == "string", "Kaiju finish")
    local problems = Generator.check(raw.dna, true)
    local new = {id = raw.id, owner = raw.owner, created = raw.created, dna = table.clone(raw.dna), finish = raw.finish}
    if type(raw.dna.potential) == "table" then new.dna.potential = table.clone(raw.dna.potential) end
    for key, value in extra or {} do new[key] = value end
    return new, problems
end
function Persistence.known(kaiju) return #Generator.check(kaiju.dna, true) == 0 end

-- A gene from before genetics, as DNA of version 0: nothing was measured then, so every trait is ordinary.
local function legacy(gene, owner, id)
    local old = assert(L.Legacy[gene], "gene")
    local species = Species.ById.Voltide
    local potential = {}
    for _, trait in Traits.Potential do potential[trait.Id] = 1000 end
    return {id = id, owner = owner, created = 0, finish = old.Finish, dna = {
        version = 0, profile = "Legacy", seed = 0, luck = 1, floor = 1, species = species.Id, origin = "Elemental", element = "Electric",
        rarity = old.Rarity, category = old.Category, mutation = old.Mutation, potential = potential,
    }}
end

-- Reads raw into d: kaiju, titans, log, guard. fresh: the first egg for an owner who has none yet.
-- d.gen, d.xp and d.stage are known already.
function Persistence.read(raw, d, owner, fresh)
    d.titans, d.log = {}, {}
    if (raw.version or 1) >= 4 then
        local kaiju, problems = individual(raw.kaiju, owner)
        assert(#problems == 0, "Kaiju " .. table.concat(problems, ", "))
        d.kaiju = kaiju
        for cell, entry in raw.log or {} do
            assert(type(cell) == "string" and type(entry) == "table" and whole(entry.n, 1, 1e9) and whole(entry.xp, 0, 1e11), "Titan Log")
            d.log[cell] = {n = entry.n, xp = entry.xp}
        end
        local seen = {[kaiju.id] = true}
        for _, titan in raw.titans or {} do
            assert(type(titan.strain) == "string" and whole(titan.xp, 0, 1e11) and whole(titan.gen, 0, 1e9), "Titan")
            local one = individual(titan, owner, {strain = titan.strain, xp = titan.xp, gen = titan.gen})
            assert(not seen[one.id], "Titan twice")
            seen[one.id] = true
            table.insert(d.titans, one)
        end
        d.guard = if type(raw.guard) == "string" and seen[raw.guard] and raw.guard ~= kaiju.id then raw.guard else nil
        return
    end
    -- Version 3 and older. An egg nobody touched yet is simply a first egg.
    local gene = raw.gene or "Wild"
    assert(L.Legacy[gene], "gene")
    if d.gen == 1 and d.xp == 0 and d.stage == 1 and gene == "Wild" then
        d.kaiju = fresh
        assert(d.kaiju, "no first egg")
    else
        d.kaiju = legacy(gene, owner or 0, ("L-%s-%d"):format(tostring(owner or 0), d.gen))
    end
    for look, entry in raw.log or {} do
        assert(type(look) == "string" and type(entry) == "table", "Titan Log")
        local n = entry.n == nil and 1 or entry.n
        local xp = entry.xp == nil and L.TitanXP or entry.xp
        assert(whole(n, 1, 1e9) and whole(xp, 0, 1e11), "Titan Log")
        local strain, old = look:match("^(%a+)/(%a+)$")
        if strain and L.Strain[strain] and L.Legacy[old] then
            local id = ("L-%s-T-%s-%s"):format(tostring(owner or 0), strain, old)
            local titan = legacy(old, owner or 0, id)
            titan.strain, titan.xp, titan.gen = strain, xp, 0
            table.insert(d.titans, titan)
            d.log[L.cell(strain, L.Legacy[old].Rarity)] = {n = n, xp = xp}
            if raw.guard == look then d.guard = id end
        else
            -- A look this server does not know stays in the save; Lineage.known leaves it out of the game.
            d.log[look] = {n = n, xp = xp}
        end
    end
    table.sort(d.titans, function(a, b) return a.id < b.id end)
end

-- Makes room before one more Titan is added. Returns the id that gave up its entry, if any.
function Persistence.room(titans, guard)
    if #titans < Persistence.Limit then return end
    local count, best, weakest = {}, {}, nil
    for _, titan in titans do
        local cell = L.cell(titan.strain, titan.dna.rarity)
        count[cell] = (count[cell] or 0) + 1
        if not best[cell] or titan.dna.category > best[cell].dna.category then best[cell] = titan end
    end
    for _, titan in titans do
        local cell = L.cell(titan.strain, titan.dna.rarity)
        local rarity = Rarity.ById[titan.dna.rarity]
        if not rarity or titan.id == guard or titan == best[cell] or titan.dna.mutation ~= "None" or titan.finish or count[cell] < 2 then continue end
        local value = rarity.Order * 10 + titan.dna.category
        if not weakest or value < weakest[1] then weakest = {value, titan} end
    end
    if not weakest then return end
    table.remove(titans, table.find(titans, weakest[2]))
    return weakest[2].id
end

return Persistence
