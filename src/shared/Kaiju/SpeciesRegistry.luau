-- Every Kaiju that exists as models and animations. A new species is a new row here plus its assets; the
-- generator, the save and the screens read this table. A row without its models is left out of generation.
-- The numbers in Origins and Elements are weights between them. Weight: against other species.
local F = require(script.Parent.Parent.FeedingConfig)
local rarities = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical", "Titan"}
local Species = {}
Species.List = {
    {
        Id = "Voltide", Name = "Voltide", Archetype = "Reptilian", Weight = 100, Enabled = true,
        SupportedOrigins = {Elemental = 50, Abyssal = 30, Primordial = 20},
        SupportedElements = {Electric = 1},
        SupportedRarities = rarities,
        SupportedCategories = {1, 2, 3, 4, 5},
        SupportedMutations = {"None", "Golden", "Crystal", "Shadow", "Radioactive", "Magma", "Frost", "Cosmic", "Prismatic"},
        -- Folder in ReplicatedStorage with one model per growth stage; Stages gives name, height and growth.
        Models = "VoltideForms", Stages = F.Forms,
        AnimationSet = "VoltideMotion",
        AbilitySet = {"Claw Rift", "Quake Slam", "Stormbreuk"},
        BaseStats = {Health = 1, Attack = 1, Element = 1, Defense = 1, Speed = 1, Mass = 9000},
        -- Of the largest form at rest: 36.0 x 25.2 x 42.9 studs at scale 1. Factors on that are kept within Min and Max.
        SizeProfile = {Height = 36.03, Width = 25.21, Length = 42.95, Min = .82, Max = 1.03},
    },
}
Species.ById = {}
for order, species in Species.List do
    species.Order = order
    Species.ById[species.Id] = species
end
-- Names of the stage models this species still misses in `storage`.
function Species.missing(species, storage)
    local folder = species.Models and storage:FindFirstChild(species.Models)
    local list = {}
    for _, stage in species.Stages or {} do
        if not folder or not folder:FindFirstChild(stage.Model) then table.insert(list, stage.Model) end
    end
    if #list == 0 and #(species.Stages or {}) < 4 then table.insert(list, "growth stages") end
    return list
end

return Species
