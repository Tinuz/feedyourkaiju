-- Everything that outlives one Kaiju: the Titans and their log, research, threat levels, the luck of the next
-- egg, the Harvest Drone and the Night Kitchen. Works on a session (see Feeding) and publishes what clients need.
-- s.kaiju is the one being raised, s.titans are the full-grown ones. A Titan never loses anything: a new egg only
-- ever adds one.
local Http = game:GetService("HttpService")
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local C = require(shared.FeedingConfig)
local L = require(shared.Lineage)
local P = require(shared.Progression)
local S = require(shared.Research)
local T = require(shared.Threat)
local Stats = require(shared.Kaiju.StatCalculator)
local Rarity = require(shared.Kaiju.RarityConfig)
local Discovery = require(shared.Kaiju.Discovery)
local Generation = require(script.Parent.Kaiju.GenerationService)
local Persistence = require(script.Parent.Kaiju.Persistence)
local Kaiju = require(script.Parent.Kaiju.DiscoveryService)
local Dynasty = {}

-- The strain a Kaiju shows now: plain while young, then what it eats most, then fixed for good.
function Dynasty.strain(s)
    if s.strain then return s.strain end
    if s.stage ~= 3 then return "Tide" end
    local total = 0
    for _, n in s.diet do total += n end
    if total < L.DietShows then return "Tide" end
    return (L.strain(s.diet))
end
-- What is drawn. An egg keeps its mutation to itself, except one that was already showing it before genetics.
function Dynasty.look(s)
    local finish = L.finish(s.kaiju)
    if s.kaiju.dna.version > 0 and not Discovery.known("Mutation", s.stage) then finish = "Wild" end
    return L.look(Dynasty.strain(s), finish)
end
function Dynasty.ready(s) return s.stage == 4 and s.xp >= L.TitanXP end

local function boost(s, traits, copies)
    return P.boost(traits, copies, s.research.Might, s.research.Armor)
end
local function copies(s, strain, rarity)
    local entry = s.log[L.cell(strain, rarity)]
    return entry and entry.n or 0
end
-- The Titans this server can show and count.
local function each(s)
    local list = {}
    for _, titan in s.titans do
        if L.Strain[titan.strain] and Persistence.known(titan) then table.insert(list, titan) end
    end
    return list
end
local function strength(s, titan)
    return P.stats(titan.xp, 4, boost(s, Stats.traits(titan.dna, titan.xp), copies(s, titan.strain, titan.dna.rarity)), titan.dna.species)
end
function Dynasty.titan(s, id)
    if type(id) ~= "string" then return end
    for _, titan in s.titans do
        if titan.id == id and titan.owner == s.player.UserId and L.Strain[titan.strain] and Persistence.known(titan) then return titan end
    end
end
-- Who fights: "Current" or the id of a Titan. Without a choice the Kaiju at home, or else the strongest Titan.
function Dynasty.fighter(s, choice)
    if choice == nil then
        if s.stage >= 3 then choice = "Current"
        else
            local best = 0
            for _, titan in each(s) do
                local score = strength(s, titan).Score
                if score > best then best, choice = score, titan.id end
            end
        end
    end
    if choice == "Current" then
        if s.stage < 3 then return end
        local traits = Stats.traits(s.kaiju.dna, s.xp)
        local raised = copies(s, Dynasty.strain(s), s.kaiju.dna.rarity) + 1
        return P.stats(s.xp, s.stage, boost(s, traits, raised), s.kaiju.dna.species), Dynasty.look(s), s.stage - 2, choice, s.kaiju.dna.species
    end
    local titan = Dynasty.titan(s, choice)
    if titan then return strength(s, titan), L.look(titan.strain, L.finish(titan)), 2, choice, titan.dna.species end
end
-- The strongest Kaiju this player can send. Decides which zones are open.
function Dynasty.power(s)
    local best = 0
    local current = Dynasty.fighter(s, "Current")
    if current then best = current.Score end
    for _, titan in each(s) do best = math.max(best, strength(s, titan).Score) end
    local open = best >= P.TownPower
    local first = open and not s.town
    s.town = open
    s.place.set("Power", best)
    return first
end

local function diet(s)
    local list, total = {}, 0
    for _, strain in L.Strains do
        if strain.Food then table.insert(list, s.diet[strain.Food]) total += s.diet[strain.Food] end
    end
    for i, n in list do list[i] = total > 0 and math.floor(n / total * 100 + .5) or 0 end
    s.place.set("Diet", table.concat(list, "/"))
    s.place.set("DietKnown", total >= L.DietShows)
end
local function short(traits)
    local list = {}
    for _, key in P.Traits do table.insert(list, math.floor(traits[key] * 1e5 + .5) / 1e5) end
    return list
end
-- Size reaches everybody, so every client draws this body as large as it is. What its genetics do to a fight
-- and to its food is for the owner.
local function body(s)
    local traits = Stats.traits(s.kaiju.dna, s.xp)
    s.place.set("Size", if s.stage >= 3 then math.floor(traits.Size * 1000 + .5) / 1000 else 1)
    s.place.set("Species", s.kaiju.dna.species)
    s.place.set("Traits", if s.stage >= 3 then table.concat(short(traits), "/") else "")
end
-- The Titan Log: how often each cell was raised, and the Titans to choose from there. Strongest first, and
-- never without the mutated ones.
Dynasty.Shown = 6
local function titans(s)
    local cells = {}
    for cell, entry in L.known(s.log) do cells[cell] = {n = entry.n, list = {}} end
    for _, titan in each(s) do
        local cell = cells[L.cell(titan.strain, titan.dna.rarity)]
        if not cell then continue end
        local traits = Stats.traits(titan.dna, titan.xp)
        table.insert(cell.list, {id = titan.id, look = L.look(titan.strain, L.finish(titan)), xp = titan.xp, gen = titan.gen, t = short(traits),
            class = Stats.class(titan.dna, 4, P.stats(titan.xp, 4, traits, titan.dna.species).Score), pot = titan.dna.category, mut = titan.dna.mutation, sp = titan.dna.species,
            score = strength(s, titan).Score})
    end
    for _, cell in cells do
        table.sort(cell.list, function(a, b) return if a.score ~= b.score then a.score > b.score else a.id < b.id end)
        local spare = #cell.list - Dynasty.Shown
        for i = #cell.list, 2, -1 do
            local one = cell.list[i]
            if spare > 0 and one.mut == "None" and one.id ~= s.guard then table.remove(cell.list, i) spare -= 1 end
        end
        for _, one in cell.list do one.score = nil end
    end
    s.place.set("Titans", Http:JSONEncode(cells))
end
-- Public: the body of the guard and how rare it is. Its id is only the owner's.
local function guard(s)
    local titan = Dynasty.titan(s, s.guard)
    s.place.set("Guard", titan and ("%s/%s/%.3f/%s"):format(L.look(titan.strain, L.finish(titan)), titan.dna.rarity, Stats.size(titan.dna), titan.dna.species) or "")
    s.place.set("GuardId", titan and titan.id or "")
end
function Dynasty.publish(s)
    local set = s.place.set
    set("Generation", s.gen)
    set("Peak", s.peak)
    set("Look", Dynasty.look(s))
    set("Hunt", s.hunt)
    set("Pity", s.pity)
    set("Seed", s.seed or "")
    set("Pantry", s.pantry)
    set("Film", s.film)
    set("Soft", s.soft)
    set("Appetite", L.appetite(s.gen) * Stats.appetite(s.kaiju.dna))
    for id, level in s.research do set("Research" .. id, level) end
    for zone, level in s.threat do set("Threat" .. zone, level) end
    body(s)
    titans(s)
    guard(s)
    diet(s)
    Kaiju.publish(s)
    Dynasty.power(s)
end

-- The first bite of a new player's first Kaiju is still to come.
function Dynasty.first(s) return s.gen == 1 and s.xp == 0 end

-- One meal: what the player reads, and how much of it counts on the growth curve.
function Dynasty.meal(s, kind)
    local meal = C.meal(kind, s.tier)
    local eats = L.appetite(s.gen) * Stats.appetite(s.kaiju.dna)
    local shown = meal.XP * S.bonus("Growth", s.research.Growth) * (1 + L.LogGrowth * L.entries(s.log))
    if Dynasty.first(s) then shown = math.max(shown, C.FirstBite * eats) end
    local grow = shown / eats
    local room = L.TitanXP - s.xp
    if room <= 0 then return 0, meal.Credits end
    if s.stage == 3 and s.diet[kind] then
        s.diet[kind] += grow
        diet(s)
    end
    s.part += grow
    local whole = math.floor(s.part + 1e-6)
    s.part = math.max(0, s.part - whole)
    if whole >= room then whole, s.part = room, 0 end
    s.xp += whole
    s.peak = math.max(s.peak, s.xp)
    s.place.set("Peak", s.peak)
    return math.floor(shown + .5), meal.Credits
end
-- Call after every meal, when the stage may have changed.
function Dynasty.grown(s)
    if s.stage == 4 and not s.strain then s.strain = L.strain(s.diet) end
    s.place.set("Look", Dynasty.look(s))
    body(s)
    Kaiju.grown(s)
    return Dynasty.power(s)
end

-- The full-grown Kaiju becomes a Titan and its egg appears. Returns the new Titan and whether its cell is new.
-- Everything about the next Kaiju is decided here, once. Without a next egg nothing changes at all.
function Dynasty.release(s)
    if not Dynasty.ready(s) then return end
    local luck = L.luck(s.hunt, S.bonus("Luck", s.research.Luck))
    local egg = Generation.create("Standard", s.player.UserId, s.nextEgg, luck, L.floor(s.gen + 1, s.pity))
    if not egg then return end
    local titan = s.kaiju
    titan.strain, titan.xp, titan.gen = s.strain, s.xp, s.gen
    Persistence.room(s.titans, s.guard)
    table.insert(s.titans, titan)
    local rarity = titan.dna.rarity
    local cell = L.cell(titan.strain, rarity)
    local entry = s.log[cell]
    s.log[cell] = {n = (entry and entry.n or 0) + 1, xp = math.max(entry and entry.xp or 0, titan.xp)}
    -- The rarest Titan stands guard until the player chooses another one.
    local shown = Dynasty.titan(s, s.guard)
    if not shown or Rarity.ById[rarity].Order >= Rarity.ById[shown.dna.rarity].Order then s.guard = titan.id end
    s.kaiju, s.nextEgg = egg, Generation.seed()
    s.gen += 1
    s.pity = if Rarity.ById[egg.dna.rarity].Order >= L.Promise then 0 else s.pity + 1
    s.stage, s.strain, s.hunt = 1, nil, 0
    s.xp, s.part = 0, 0
    for food in s.diet do s.diet[food] = 0 end
    return titan, entry == nil
end
function Dynasty.guard(s, id)
    if s.guard == id or not Dynasty.titan(s, id) then return false end
    s.guard = id
    guard(s)
    return true
end

-- A zone is beaten when its Guardian fell and the Kaiju came home. Returns the level that opened.
function Dynasty.victory(s, zone, level)
    local rank = T.rank(zone, level)
    if rank > s.hunt then
        s.hunt = rank
        s.place.set("Hunt", rank)
    end
    if level == s.threat[zone] and level < T.Limit then
        s.threat[zone] += 1
        s.place.set("Threat" .. zone, s.threat[zone])
        return s.threat[zone]
    end
end

function Dynasty.improve(s, id)
    s.research[id] += 1
    s.place.set("Research" .. id, s.research[id])
    return Dynasty.power(s)
end

-- Meals cooked since the last visit, in the recipe of the plant this base grows.
function Dynasty.recipe(s)
    local seed = s.seed
    if not seed or seed == "Mix" or not C.recipe(seed, s.tier) then seed = C.seeds(s.field, s.tier)[1] end
    return C.Recipes[seed]
end
function Dynasty.night(s, left, now)
    if s.gen == 1 and s.stage == 1 or not left then return 0 end
    local room = S.nights(s.research.Night) - s.pantry
    local made = math.clamp(math.floor((now - left) / S.NightTime), 0, math.max(0, room))
    s.pantry += made
    return made
end

return Dynasty
