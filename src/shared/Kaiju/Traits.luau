-- The fixed lists a species chooses from. Listed here does not mean in the game: an element or origin only
-- appears when a species with models and moves for it supports it.
local Traits = {}

-- Moves: what a species needs before it may support the element.
Traits.Elements = {
    Thermal = {Name = "Thermal", Moves = {"Fire", "Plasma", "Heat wave"}},
    Nuclear = {Name = "Nuclear", Moves = {"Atomic breath", "Radiation pulse"}},
    Electric = {Name = "Electric", Moves = {"Lightning", "EMP", "Discharge"}},
    Cryogenic = {Name = "Cryogenic", Moves = {"Freeze", "Ice storm"}},
    Seismic = {Name = "Seismic", Moves = {"Earthquake", "Shockwave"}},
    Toxic = {Name = "Toxic", Moves = {"Acid", "Poison cloud"}},
    Aquatic = {Name = "Aquatic", Moves = {"Water jet", "Whirlpool"}},
    Sonic = {Name = "Sonic", Moves = {"Roar", "Sound wave"}},
    Gravitational = {Name = "Gravitational", Moves = {"Gravity well"}},
    Biological = {Name = "Biological", Moves = {"Regeneration", "Armour growth"}},
    Cosmic = {Name = "Cosmic", Moves = {"Warp", "Energy field"}},
    Mechanical = {Name = "Mechanical", Moves = {"Projectile", "Laser", "Energy shield"}},
}
Traits.Origins = {
    Primordial = {Name = "Primordial", Text = "A creature from before history"},
    Nuclear = {Name = "Nuclear", Text = "Born from radioactive energy"},
    Extraterrestrial = {Name = "Extraterrestrial", Text = "Came from another planet"},
    Interdimensional = {Name = "Interdimensional", Text = "Slipped in from another dimension"},
    Bioengineered = {Name = "Bioengineered", Text = "Made in a laboratory"},
    Elemental = {Name = "Elemental", Text = "Bound to a force of nature"},
    Mechanical = {Name = "Mechanical", Text = "A monster that was built"},
    Hybrid = {Name = "Hybrid", Text = "Part one thing, part another"},
    Cosmic = {Name = "Cosmic", Text = "Touched by the forces of space"},
    Abyssal = {Name = "Abyssal", Text = "Rose from the deepest ocean"},
}

-- What differs between two Kaiju that share everything else. Stored in thousandths of the normal value.
-- Band: the most it can differ, up or down. Height is narrow on purpose: Voltide is close to the 42 studs
-- that KAIJU_SCALE.md allows, and nothing may be scaled down to fit.
Traits.Potential = {
    {Id = "Height", Name = "Height", Band = .05},
    {Id = "Mass", Name = "Mass", Band = .1},
    {Id = "Strength", Name = "Strength", Band = .08},
    {Id = "Health", Name = "Health", Band = .08},
    {Id = "Defense", Name = "Defense", Band = .1},
    {Id = "Speed", Name = "Speed", Band = .06},
    {Id = "Elemental", Name = "Element", Band = .08},
    {Id = "Growth", Name = "Growth", Band = .08},
}

return Traits
