-- Every Kaiju that exists as models and animations. A new species is a new row here plus its assets; the
-- generator, the save and the screens read this table. A row without its models is left out of generation.
-- The numbers in Origins and Elements are weights between them. Weight: against other species.
local F = require(script.Parent.Parent.FeedingConfig)
local rarities = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical", "Titan"}
local Species = {}
-- What the eight species of the redesign share. They are as strong as Voltide and as likely as Mantyx: which one hatches
-- is luck, and luck must not decide a fight. Their storm is lightning in their own colour; another element needs moves of
-- its own first. Their egg is that of Voltide in their colours.
local function beast(row)
    row.Weight, row.Enabled = 60, true
    row.SupportedElements = {Electric = 1}
    row.SupportedRarities = rarities
    row.SupportedCategories = {1, 2, 3, 4, 5}
    row.SupportedMutations = {"None", "Golden", "Crystal", "Shadow", "Radioactive", "Magma", "Frost", "Cosmic", "Prismatic"}
    row.Models, row.AnimationSet = row.Id .. "Forms", "BeastMotion"
    row.AbilitySet = {"Claw Rift", "Quake Slam", "Storm Break"}
    row.BaseStats = {Health = 1, Attack = 1, Element = 1, Defense = 1, Speed = 1, Mass = row.Mass}
    row.Mass = nil
    return row
end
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
        AbilitySet = {"Claw Rift", "Quake Slam", "Storm Break"},
        BaseStats = {Health = 1, Attack = 1, Element = 1, Defense = 1, Speed = 1, Mass = 9000},
        -- Of the largest form at rest: 35.9 x 24.9 x 45.3 studs at scale 1. Factors on that are kept within Min and Max.
        SizeProfile = {Height = 35.9, Width = 24.88, Length = 45.27, Min = .82, Max = 1.03},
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
        AbilitySet = {"Claw Rift", "Quake Slam", "Storm Break"},
        -- As strong as Voltide: which one hatches is luck, and luck must not decide a fight.
        BaseStats = {Health = 1, Attack = 1, Element = 1, Defense = 1, Speed = 1, Mass = 5200},
        SizeProfile = {Height = 28.94, Width = 24.13, Length = 37.37, Min = .82, Max = 1.03},
    },
    beast({
        -- A horned ape with basalt on its back.
        Id = "Basalgor", Name = "Basalgor", Archetype = "Mammalian", Clips = "Mammalian",
        SupportedOrigins = {Primordial = 60, Elemental = 40},
        Stages = {
            {Model = "Egg", Label = "Egg", Height = 6.38, Min = 1, Max = 1},
            {Model = "Hatchling", Label = "Hatchling", Height = 7.2, Min = 0.8, Max = 1.65, From = F.Forms[2].From, Goal = F.Forms[2].Goal},
            {Model = "Adult", Label = "Adult", Height = 18.5, Min = 0.86, Max = 1.22, From = F.Forms[3].From, Goal = F.Forms[3].Goal},
            {Model = "Evolved", Label = "Evolved", Height = 31.5, Min = 0.81, Max = 1.13, From = F.Forms[4].From, Goal = F.Forms[4].Goal},
        },
        Mass = 11000, SizeProfile = {Height = 31.5, Width = 24.29, Length = 25.04, Min = .82, Max = 1.03},
    }),
    beast({
        -- A scarab with two scythes.
        Id = "Scarabrax", Name = "Scarabrax", Archetype = "Insectoid", Clips = "Insectoid",
        SupportedOrigins = {Primordial = 60, Elemental = 40},
        Stages = {
            {Model = "Egg", Label = "Egg", Height = 6.38, Min = 1, Max = 1},
            {Model = "Hatchling", Label = "Hatchling", Height = 5.8, Min = 1, Max = 2.1, From = F.Forms[2].From, Goal = F.Forms[2].Goal},
            {Model = "Adult", Label = "Adult", Height = 18.6, Min = 0.87, Max = 1.25, From = F.Forms[3].From, Goal = F.Forms[3].Goal},
            {Model = "Evolved", Label = "Evolved", Height = 32.5, Min = 0.85, Max = 1.13, From = F.Forms[4].From, Goal = F.Forms[4].Goal},
        },
        Mass = 6200, SizeProfile = {Height = 32.5, Width = 24.03, Length = 42.73, Min = .82, Max = 1.03},
    }),
    beast({
        -- A long hunter from the deep with a lamp.
        Id = "Lanthorn", Name = "Lanthorn", Archetype = "Aquatic", Clips = "Aquatic",
        SupportedOrigins = {Abyssal = 70, Primordial = 30},
        Stages = {
            {Model = "Egg", Label = "Egg", Height = 6.38, Min = 1, Max = 1},
            {Model = "Hatchling", Label = "Hatchling", Height = 5.6, Min = 1, Max = 2.1, From = F.Forms[2].From, Goal = F.Forms[2].Goal},
            {Model = "Adult", Label = "Adult", Height = 14.4, Min = 0.87, Max = 1.25, From = F.Forms[3].From, Goal = F.Forms[3].Goal},
            {Model = "Evolved", Label = "Evolved", Height = 27, Min = 0.85, Max = 1.13, From = F.Forms[4].From, Goal = F.Forms[4].Goal},
        },
        Mass = 9800, SizeProfile = {Height = 27, Width = 25.48, Length = 47.77, Min = .82, Max = 1.03},
    }),
    beast({
        -- A bird of prey with a coat of blades.
        Id = "Razorok", Name = "Razorok", Archetype = "Avian", Clips = "Avian",
        SupportedOrigins = {Elemental = 60, Primordial = 40},
        Stages = {
            {Model = "Egg", Label = "Egg", Height = 6.38, Min = 1, Max = 1},
            {Model = "Hatchling", Label = "Hatchling", Height = 7.4, Min = 0.8, Max = 1.65, From = F.Forms[2].From, Goal = F.Forms[2].Goal},
            {Model = "Adult", Label = "Adult", Height = 22, Min = 0.75, Max = 1.22, From = F.Forms[3].From, Goal = F.Forms[3].Goal},
            {Model = "Evolved", Label = "Evolved", Height = 35.4, Min = 0.81, Max = 1.13, From = F.Forms[4].From, Goal = F.Forms[4].Goal},
        },
        Mass = 4800, SizeProfile = {Height = 35.4, Width = 22.81, Length = 36.8, Min = .82, Max = 1.03},
    }),
    beast({
        -- A crab with vents on its shell.
        Id = "Krakshell", Name = "Krakshell", Archetype = "Crustacean", Clips = "Crustacean",
        SupportedOrigins = {Abyssal = 70, Primordial = 30},
        Stages = {
            {Model = "Egg", Label = "Egg", Height = 6.38, Min = 1, Max = 1},
            {Model = "Hatchling", Label = "Hatchling", Height = 5.6, Min = 1, Max = 2.1, From = F.Forms[2].From, Goal = F.Forms[2].Goal},
            {Model = "Adult", Label = "Adult", Height = 15.6, Min = 0.97, Max = 1.23, From = F.Forms[3].From, Goal = F.Forms[3].Goal},
            {Model = "Evolved", Label = "Evolved", Height = 28, Min = 0.92, Max = 1.13, From = F.Forms[4].From, Goal = F.Forms[4].Goal},
        },
        Mass = 12000, SizeProfile = {Height = 28, Width = 25.37, Length = 46.59, Min = .82, Max = 1.03},
    }),
    beast({
        -- An old tree that walks.
        Id = "Eldroot", Name = "Eldroot", Archetype = "Botanical", Clips = "Botanical",
        SupportedOrigins = {Primordial = 70, Elemental = 30},
        Stages = {
            {Model = "Egg", Label = "Egg", Height = 6.38, Min = 1, Max = 1},
            {Model = "Hatchling", Label = "Hatchling", Height = 7.2, Min = 0.8, Max = 1.65, From = F.Forms[2].From, Goal = F.Forms[2].Goal},
            {Model = "Adult", Label = "Adult", Height = 20.6, Min = 0.85, Max = 1.22, From = F.Forms[3].From, Goal = F.Forms[3].Goal},
            {Model = "Evolved", Label = "Evolved", Height = 35.6, Min = 0.81, Max = 1.13, From = F.Forms[4].From, Goal = F.Forms[4].Goal},
        },
        Mass = 10500, SizeProfile = {Height = 35.6, Width = 25.26, Length = 25.89, Min = .82, Max = 1.03},
    }),
    beast({
        -- One eye on three legs.
        Id = "Oculon", Name = "Oculon", Archetype = "Alien", Clips = "Alien",
        SupportedOrigins = {Extraterrestrial = 60, Cosmic = 40},
        Stages = {
            {Model = "Egg", Label = "Egg", Height = 6.38, Min = 1, Max = 1},
            {Model = "Hatchling", Label = "Hatchling", Height = 6.9, Min = 0.8, Max = 1.65, From = F.Forms[2].From, Goal = F.Forms[2].Goal},
            {Model = "Adult", Label = "Adult", Height = 21.4, Min = 0.85, Max = 1.22, From = F.Forms[3].From, Goal = F.Forms[3].Goal},
            {Model = "Evolved", Label = "Evolved", Height = 34.4, Min = 0.81, Max = 1.13, From = F.Forms[4].From, Goal = F.Forms[4].Goal},
        },
        Mass = 7000, SizeProfile = {Height = 34.4, Width = 23.98, Length = 32.45, Min = .82, Max = 1.03},
    }),
    beast({
        -- Bones and muscle in a machine that carries two cannons.
        Id = "Cyberox", Name = "Cyberox", Archetype = "Biomechanical", Clips = "Biomechanical",
        SupportedOrigins = {Bioengineered = 50, Mechanical = 50},
        Stages = {
            {Model = "Egg", Label = "Egg", Height = 6.38, Min = 1, Max = 1},
            {Model = "Hatchling", Label = "Hatchling", Height = 7, Min = 0.8, Max = 1.65, From = F.Forms[2].From, Goal = F.Forms[2].Goal},
            {Model = "Adult", Label = "Adult", Height = 20.6, Min = 0.86, Max = 1.22, From = F.Forms[3].From, Goal = F.Forms[3].Goal},
            {Model = "Evolved", Label = "Evolved", Height = 35, Min = 0.81, Max = 1.13, From = F.Forms[4].From, Goal = F.Forms[4].Goal},
        },
        Mass = 12500, SizeProfile = {Height = 35, Width = 25.32, Length = 30.78, Min = .82, Max = 1.03},
    }),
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
