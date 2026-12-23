-- When the player gets to see what. Everything is decided when the egg appears; this only says from which growth
-- stage a trait is shown (1 Egg, 2 Hatchling, 3 Adult, 4 Evolved). Change a number to move the moment.
-- The egg model itself is made for one species, so an attentive player can recognise that earlier.
local folder = script.Parent
local Rarity = require(folder.RarityConfig)
local Category = require(folder.CategoryConfig)
local Mutation = require(folder.MutationRegistry)
local Species = require(folder.SpeciesRegistry)
local Archetype = require(folder.ArchetypeRegistry)
local Traits = require(folder.Traits)
local Discovery = {}
Discovery.At = {Rarity = 1, Element = 1, Species = 2, Archetype = 2, Origin = 2, Mutation = 2, Class = 3, Potential = 3, Genes = 4}

-- The rows of the Kaiju Profile, top to bottom.
Discovery.Rows = {
    {Id = "Species", Name = "Species"}, {Id = "Archetype", Name = "Archetype"}, {Id = "Origin", Name = "Origin"},
    {Id = "Element", Name = "Element"}, {Id = "Rarity", Name = "Rarity"}, {Id = "Class", Name = "Current Category"},
    {Id = "Potential", Name = "Potential Category"}, {Id = "Mutation", Name = "Mutation"},
}
-- The moments other systems can listen for, see server/Kaiju/DiscoveryService.
Discovery.Events = {"EggAcquired", "EggHatched", "SpeciesDiscovered", "RarityRevealed", "MutationRevealed", "Matured", "Evolved", "CategoryIncreased"}

function Discovery.known(trait, stage) return stage >= Discovery.At[trait] end

-- What may be shown of this Kaiju at this stage, by id. class: the category it has reached.
function Discovery.view(dna, stage, class)
    local all = {
        Rarity = dna.rarity, Element = dna.element, Species = dna.species, Archetype = Species.ById[dna.species].Archetype,
        Origin = dna.origin, Mutation = dna.mutation, Class = class, Potential = dna.category,
    }
    local view = {}
    for trait, value in all do if Discovery.known(trait, stage) then view[trait] = value end end
    if Discovery.known("Genes", stage) then
        view.Genes = {}
        for i, trait in Traits.Potential do view.Genes[i] = dna.potential[trait.Id] end
    end
    return view
end

-- One row in words, and its colour when it has one. Unknown rows say when they will be known.
local names = {"Egg", "Hatchling", "Adult", "Evolved"}
function Discovery.describe(view, trait)
    local value = view[trait]
    if value == nil then return "Shown as " .. names[Discovery.At[trait]], nil, false end
    if trait == "Rarity" then
        local rarity = Rarity.ById[value]
        return Rarity.marks(value) .. " " .. value, rarity.Color, true
    elseif trait == "Class" or trait == "Potential" then
        return Category.label(value) .. " • " .. Category.List[value].Threat, nil, true
    elseif trait == "Mutation" then
        local mutation = Mutation.ById[value]
        return mutation.Name, mutation.Color, true
    elseif trait == "Species" then return Species.ById[value].Name, nil, true
    elseif trait == "Archetype" then return Archetype.ById[value].Name, nil, true
    elseif trait == "Origin" then return Traits.Origins[value].Name .. " • " .. Traits.Origins[value].Text, nil, true
    elseif trait == "Element" then return Traits.Elements[value].Name, nil, true end
    return tostring(value), nil, true
end
-- The two traits this Kaiju is born best at, such as "Strength +6%, Speed +4%".
function Discovery.best(genes)
    local list = {}
    for i, trait in Traits.Potential do table.insert(list, {trait.Name, (genes[i] - 1000) / 10, i}) end
    table.sort(list, function(a, b) return if a[2] ~= b[2] then a[2] > b[2] else a[3] < b[3] end)
    local words = {}
    for i = 1, 2 do if list[i][2] >= .5 then table.insert(words, ("%s +%d%%"):format(list[i][1], math.round(list[i][2]))) end end
    return if #words > 0 then table.concat(words, ", ") else "Well balanced"
end

return Discovery
