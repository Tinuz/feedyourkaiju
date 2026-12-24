-- What the genetics of one Kaiju do to its body and its numbers. The only place that knows; feeding, combat and
-- the screens read the result. Nothing counts at once: size and strength come with growth, from none at the
-- first Adult moment to all at full growth. So a Category V Hatchling is a small Kaiju with a future.
local folder = script.Parent
local F = require(folder.Parent.FeedingConfig)
local Category = require(folder.CategoryConfig)
local Species = require(folder.SpeciesRegistry)
local Stats = {}

-- How much of its genetics a Kaiju of this growth has reached, 0 to 1. Slow at first: most of it comes after
-- it has evolved, so the town of Willow Creek stays a moment of its own.
function Stats.reached(xp)
    local from, full = F.Forms[3].From, F.Forms[4].Goal
    return math.clamp((xp - from) / (full - from), 0, 1) ^ 2
end
-- Version 0 is a Kaiju from before genetics. It keeps the size, the appetite and the strength it always had.
local function legacy(dna) return dna.version == 0 end

-- Height of the full-grown body next to the largest form of the species.
function Stats.size(dna)
    if legacy(dna) then return 1 end
    local limits = Species.ById[dna.species].SizeProfile
    return math.clamp(Category.List[dna.category].Size * dna.potential.Height / 1000, limits.Min, limits.Max)
end
-- Factors on the plain Kaiju of this growth, see Progression.stats.
function Stats.traits(dna, xp)
    local k = legacy(dna) and 1 or Stats.reached(xp)
    local base = Species.ById[dna.species].BaseStats
    local strength = 1 + (Category.List[dna.category].Strength - 1) * k
    local function part(id) return 1 + (dna.potential[id] / 1000 - 1) * k end
    return {
        HP = base.Health * strength * part("Health"),
        Attack = base.Attack * strength * part("Strength"),
        Arc = base.Element * strength * part("Elemental"),
        Defense = base.Defense * part("Defense"),
        Speed = base.Speed * part("Speed"),
        Size = 1 + (Stats.size(dna) - 1) * k,
    }
end
-- Food per point of growth next to a plain Kaiju: a higher category eats more, a good grower less.
function Stats.appetite(dna)
    if legacy(dna) then return 1 end
    return Category.List[dna.category].Appetite * 1000 / dna.potential.Growth
end
-- Tonnes: volume follows height, density its own trait.
function Stats.mass(dna, height)
    local species = Species.ById[dna.species]
    local full = species.SizeProfile.Height * species.Stages[4].Max
    return math.floor(species.BaseStats.Mass * (height / full) ^ 3 * dna.potential.Mass / 1000 / 5 + .5) * 5
end
-- The class it has reached: by its own power, and never above what it was born with.
function Stats.class(dna, stage, score)
    if stage < 3 then return 1 end
    local reached = 1
    for id, category in Category.List do
        if id <= dna.category and score >= category.Score then reached = id end
    end
    return reached
end

return Stats
