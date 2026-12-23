-- The ways to get an egg. A profile may narrow or reweigh each pool: {Id = weight}, or {Id = true} to keep the
-- ordinary weight. Pools: Species, Archetypes, Origins, Elements, Rarities, Categories, Mutations.
-- A later egg (Advanced, Ancient, Abyssal, Cosmic, Event) is one more row; the generator does not change.
local Profiles = {}
-- Goes up whenever a weight, band or list changes. A Kaiju keeps the number it was made with, and its stored
-- result is what counts: nothing is ever rolled again.
Profiles.Version = 1

Profiles.ById = {
    -- The first Kaiju of a player: always the one the introduction is made for, and never below average, so
    -- luck cannot make the first hours harder. Still unique.
    Starter = {
        Id = "Starter",
        Species = {Voltide = true},
        Rarities = {Common = true},
        Categories = {[2] = 1},
        Mutations = {None = true},
        Low = 0,
    },
    -- Every egg after a Titan. Luck from attacks and the Egg Incubator bends the rarities.
    -- Second: the lowest rarity of a player's second egg. After Pity eggs without a Promise one is certain.
    Standard = {Id = "Standard", Second = "Uncommon", Pity = 10, Promise = "Epic"},
}

return Profiles
