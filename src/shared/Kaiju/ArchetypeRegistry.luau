-- The nine body plans. A species has one, and it decides anatomy, rig, clips and how large a body may be.
-- Base: the model that a new species of this kind starts from, see design/Kaiju-Base/BASE_MODELS.md and
-- src/server/Kaiju/Bases. It is a building block, not a species: a species needs its own four growth stages first.
-- Clips: animations that exist for the base model.
-- Rest: height, width and length of the base model in studs. Scale: one factor on that for a first deployment and
-- one for a full-grown Kaiju; both stay within KAIJU_SCALE.md chapter 3.
local clips = {"Idle", "Walk", "Attack"}
local Archetype = {}
Archetype.List = {
    {Id = "Reptilian", Name = "Reptilian", Body = "Upright, heavy tail", Rest = {25, 12.46, 28.41}, Scale = {1, 1.65}},
    {Id = "Mammalian", Name = "Mammalian", Body = "Knuckle walker, broad shoulders", Rest = {17.6, 16.8, 17.66}, Scale = {1, 1.7}},
    {Id = "Insectoid", Name = "Insectoid", Body = "Six legs, scythes", Rest = {20, 18, 27.2}, Scale = {0.95, 1.45}},
    {Id = "Aquatic", Name = "Aquatic", Body = "Long and low, fins", Rest = {13.37, 18.96, 36.91}, Scale = {1, 1.5}},
    {Id = "Avian", Name = "Avian", Body = "Two legs, folding wings", Rest = {26.52, 17.48, 29.53}, Scale = {0.9, 1.15}},
    {Id = "Crustacean", Name = "Crustacean", Body = "Wide shell, two claws", Rest = {15.2, 20, 32.92}, Scale = {1, 1.4}},
    {Id = "Botanical", Name = "Botanical", Body = "Root legs, vine arms", Rest = {27.03, 18, 18.08}, Scale = {0.95, 1.55}},
    {Id = "Alien", Name = "Alien", Body = "Tripod, tentacles", Rest = {24.77, 21.69, 25.3}, Scale = {0.95, 1.36}},
    {Id = "Biomechanical", Name = "Biomechanical", Body = "Armour plates, cannons", Rest = {20.6, 15.6, 22}, Scale = {1, 1.65}},
}
Archetype.ById = {}
for order, archetype in Archetype.List do
    archetype.Order = order
    archetype.Base = archetype.Id
    archetype.Clips = clips
    Archetype.ById[archetype.Id] = archetype
end
-- Bounds for any walking Kaiju, KAIJU_SCALE.md chapter 3. Returns the axis that is wrong, or nil.
Archetype.Bounds = {Height = {12, 42}, Width = {8, 30}, Length = {16, 60}}
function Archetype.outside(height, width, length)
    for axis, value in {Height = height, Width = width, Length = length} do
        local bound = Archetype.Bounds[axis]
        if value < bound[1] or value > bound[2] then return axis end
    end
    if height < 15 and length < 32 then return "Presence" end
end

return Archetype
