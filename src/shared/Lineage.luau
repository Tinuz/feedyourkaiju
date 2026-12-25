-- What a player raises, and what stays theirs. Every Kaiju has genetics, fixed when its egg appears (see Kaiju/),
-- and a strain, decided by the elements it is charged with until it evolves. Fully grown it becomes a Titan: it keeps its place in the
-- Titan Log, can stand guard at the island and can still be sent into attacks. Then the next egg starts.
-- A look ("Magma/Golden") is what a body is drawn from: strain and finish. A cell ("Magma/Rare") is a place in
-- the Titan Log: strain and rarity. Neither ever changes its meaning.
local F = require(script.Parent.FeedingConfig)
local Rarity = require(script.Parent.Kaiju.RarityConfig)
local Mutation = require(script.Parent.Kaiju.MutationRegistry)
local Profiles = require(script.Parent.Kaiju.GenerationProfiles)
local Species = require(script.Parent.Kaiju.SpeciesRegistry)
local Lineage = {}

-- Element: the material from a city that leads to this strain. Kind is the word for it, Trait what it does in a fight;
-- both are shown to the player as they stand here. Order is the order of the Titan Log and never changes.
Lineage.Strains = {
    {Id = "Tide", Element = "Cell", Kind = "Electric", Color = "28E4F2", Trait = "Lightning recharges 40% faster"},
    {Id = "Rift", Element = "Module", Kind = "Mutant", Color = "D36BFF", Trait = "Claw hits everything in front of it"},
    {Id = "Magma", Element = "Core", Kind = "Volcanic", Color = "FF7A2A", Trait = "Slam leaves burning ground"},
    {Id = "Aurora", Kind = "Mixed", Color = "7DFFB4", Trait = "Heals with every building destroyed"},
}
-- How a body can be finished: one for every mutation that has a look, plus the one from before genetics.
Lineage.Finishes = {
    {Id = "Wild", Color = "C2D4E1"},
    {Id = "Glowing", Color = "9BF8FF"},
    {Id = "Golden", Color = "FFD14B"},
    {Id = "Crystal", Color = "BFE3FF"},
    {Id = "Cosmic", Color = "B981FF"},
}
Lineage.Strain, Lineage.Finish = {}, {}
for i, strain in Lineage.Strains do strain.Order = i Lineage.Strain[strain.Id] = strain end
for i, finish in Lineage.Finishes do finish.Order = i Lineage.Finish[finish.Id] = finish end
-- The strain an element leads to. "Mix" is the choice for all three.
Lineage.ByElement = {Mix = Lineage.Strain.Aurora}
for _, strain in Lineage.Strains do if strain.Element then Lineage.ByElement[strain.Element] = strain end end
-- What the diet of a save from before the charging station was called.
Lineage.OldDiet = {Raw = "Cell", Enhanced = "Module", ThermalMeal = "Core"}
Lineage.Total = #Lineage.Strains * #Rarity.List
-- What a gene from before genetics (save version 3) became. The finish keeps every old Kaiju looking the same.
Lineage.Legacy = {
    Wild = {Rarity = "Common", Category = 1, Mutation = "None"},
    Glowing = {Rarity = "Uncommon", Category = 2, Mutation = "None", Finish = "Glowing"},
    Golden = {Rarity = "Rare", Category = 3, Mutation = "Golden"},
    Crystal = {Rarity = "Epic", Category = 4, Mutation = "Crystal"},
    Cosmic = {Rarity = "Legendary", Category = 5, Mutation = "Cosmic"},
}

-- Growth a Titan needs, on the same curve that decides size and level.
Lineage.TitanXP = F.Forms[4].Goal
-- The second egg is never Common, and no more than Pity eggs pass without an Epic or better.
Lineage.Pity = Profiles.ById.Standard.Pity
Lineage.Promise = Rarity.ById[Profiles.ById.Standard.Promise].Order
Lineage.LuckStep, Lineage.LuckLimit = .15, 5
Lineage.LogGrowth = .03
Lineage.CopyStrength, Lineage.CopyLimit = .04, 10

-- Every next Kaiju needs more than the last. The first one uses the plain curve. The rest rises without an end, about as
-- fast as the station and the loot of a player who keeps going: raising one Kaiju always stays a session of its own.
Lineage.Appetite = {From = 1.2, Step = 1.5, Until = 21, Rise = .82}
function Lineage.appetite(generation)
    local a = Lineage.Appetite
    if generation <= 1 then return 1 end
    if generation <= a.Until then return a.From + a.Step * generation end
    return (a.From + a.Step * a.Until) * (generation / a.Until) ^ a.Rise
end

function Lineage.look(strain, finish) return strain .. "/" .. finish end
function Lineage.read(look)
    local strain, finish = string.match(type(look) == "string" and look or "", "^(%a+)/(%a+)$")
    if strain and Lineage.Strain[strain] and Lineage.Finish[finish] then return strain, finish end
end
function Lineage.name(look)
    local strain, finish = Lineage.read(look)
    if not strain then return "Voltide" end
    return if finish == "Wild" then strain else finish .. " " .. strain
end
-- The same with the species, where a player owns more than one kind. Voltide keeps the short name it always had.
function Lineage.title(look, species)
    local kind = Species.ById[species] or Species.List[1]
    if not Lineage.read(look) then return kind.Name end
    return if kind == Species.List[1] then Lineage.name(look) else Lineage.name(look) .. " " .. kind.Name
end
-- The finish of a Kaiju. A mutation without a look of its own is drawn plain.
function Lineage.finish(kaiju)
    if kaiju.finish and Lineage.Finish[kaiju.finish] then return kaiju.finish end
    local mutation = Mutation.ById[kaiju.dna.mutation]
    local finish = mutation and mutation.VisualProfile
    return if finish and Lineage.Finish[finish] then finish else "Wild"
end
-- The guard of an island as everybody may read it: what it looks like, how rare it is, its size and species.
function Lineage.guard(text)
    local look, rarity, size, species = string.match(type(text) == "string" and text or "", "^(%a+/%a+)/(%a+)/([%d%.]+)/(%w+)$")
    if look and Lineage.read(look) and Rarity.ById[rarity] then return {Look = look, Rarity = rarity, Size = tonumber(size) or 1, Species = species} end
end
function Lineage.cell(strain, rarity) return strain .. "/" .. rarity end
function Lineage.place(cell)
    local strain, rarity = string.match(type(cell) == "string" and cell or "", "^(%a+)/(%a+)$")
    if strain and Lineage.Strain[strain] and Rarity.ById[rarity] then return strain, rarity end
end

-- Growth from elements it needs before the colours of an Adult follow. The final strain is set when it evolves.
Lineage.DietShows = 120

-- Which strain a diet leads to, and the share of its largest element. Diet: growth per element. Plain energy leads nowhere.
function Lineage.strain(diet)
    local total, best, most, least = 0, Lineage.Strains[1], 0, math.huge
    for _, strain in Lineage.Strains do
        if not strain.Element then continue end
        local n = diet[strain.Element] or 0
        total += n
        least = math.min(least, n)
        if n > most then best, most = strain, n end
    end
    if total <= 0 then return "Tide", 0 end
    -- A real mix: no element is more than half, and all three count.
    if most / total < .5 and least / total >= .2 then return "Aurora", most / total end
    return best.Id, most / total
end

-- The luck of the next egg follows the highest threat beaten since the last one, times the Egg Incubator.
function Lineage.luck(hunt, incubator)
    return math.min(Lineage.LuckLimit, 1 + Lineage.LuckStep * (hunt or 0)) * (incubator or 1)
end
-- The lowest rarity this egg can have. pity: eggs since the last Epic or better.
function Lineage.floor(generation, pity)
    if (pity or 0) + 1 >= Lineage.Pity then return Lineage.Promise end
    return if generation == 2 then Rarity.ById[Profiles.ById.Standard.Second].Order else 1
end

-- What raising the same strain and rarity again adds to all of them. copies: how often it was raised.
function Lineage.copies(copies)
    return 1 + Lineage.CopyStrength * math.clamp((copies or 1) - 1, 0, Lineage.CopyLimit)
end

-- The cells of a log that this version of the game knows.
function Lineage.known(log)
    local list = {}
    for cell, entry in log do if Lineage.place(cell) then list[cell] = entry end end
    return list
end
function Lineage.entries(log)
    local n = 0
    for _ in Lineage.known(log) do n += 1 end
    return n
end

return Lineage
