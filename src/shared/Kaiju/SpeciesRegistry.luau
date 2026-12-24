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
    {
        -- A storm mantis. Its models and clips come from tools/kaiju-species/mantyx.py.
        Id = "Mantyx", Name = "Mantyx", Archetype = "Insectoid", Weight = 60, Enabled = true,
        SupportedOrigins = {Primordial = 45, Elemental = 35, Bioengineered = 20},
        -- Its storm and its cuts are the same lightning. Another element needs moves of its own first.
        SupportedElements = {Electric = 1},
        SupportedRarities = rarities,
        SupportedCategories = {1, 2, 3, 4, 5},
        SupportedMutations = {"None", "Golden", "Crystal", "Shadow", "Radioactive", "Magma", "Frost", "Cosmic", "Prismatic"},
        Models = "MantyxForms", Stages = {
            {Model = "Egg", Label = "Egg", Height = 6.38, Min = 1, Max = 1},
            {Model = "Hatchling", Label = "Hatchling", Height = 8.15, Min = .8, Max = 1.65, From = F.Forms[2].From, Goal = F.Forms[2].Goal},
            {Model = "Adult", Label = "Adult", Height = 20, Min = .77, Max = 1.22, From = F.Forms[3].From, Goal = F.Forms[3].Goal},
            {Model = "Evolved", Label = "Evolved", Height = 28.94, Min = 1, Max = 1.15, From = F.Forms[4].From, Goal = F.Forms[4].Goal},
        },
        AnimationSet = "MantyxMotion",
        AbilitySet = {"Claw Rift", "Quake Slam", "Stormbreuk"},
        -- As strong as Voltide: which one hatches is luck, and luck must not decide a fight.
        BaseStats = {Health = 1, Attack = 1, Element = 1, Defense = 1, Speed = 1, Mass = 5200},
        SizeProfile = {Height = 28.94, Width = 24.13, Length = 37.37, Min = .82, Max = 1.03},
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
