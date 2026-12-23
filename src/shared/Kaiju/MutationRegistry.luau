-- One visible change on top of the species, or none. Independent of rarity: a Common can be Prismatic.
-- Weight: out of 10,000. VisualProfile: a finish in client/Looks.luau; without one it cannot be shown.
-- Enabled: takes part in ordinary generation. Turning one off never harms a Kaiju that already has it.
-- CompatibleSpecies: nil for all. Modifiers: room for later, nothing reads it yet.
local Mutation = {}
Mutation.List = {
    {Id = "None", Name = "No mutation", Weight = 9000, VisualProfile = "Wild", Enabled = true},
    {Id = "Golden", Name = "Golden", Weight = 300, VisualProfile = "Golden", Color = "FFD14B", Text = "Golden skin and energy", Enabled = true},
    {Id = "Crystal", Name = "Crystal", Weight = 250, VisualProfile = "Crystal", Color = "BFE3FF", Text = "Armour of clear crystal", Enabled = true},
    {Id = "Shadow", Name = "Shadow", Weight = 180, Color = "8B5CF6", Text = "Dark skin, violet energy", Enabled = false},
    {Id = "Radioactive", Name = "Radioactive", Weight = 120, Color = "A3E635", Text = "Glows green in the dark", Enabled = false},
    {Id = "Magma", Name = "Magma", Weight = 80, Color = "FF6B2C", Text = "Veins of glowing lava", Enabled = false},
    {Id = "Frost", Name = "Frost", Weight = 50, Color = "9BE7FF", Text = "Ice crystals and cold mist", Enabled = false},
    {Id = "Cosmic", Name = "Cosmic", Weight = 15, VisualProfile = "Cosmic", Color = "B981FF", Text = "Skin like the night sky", Enabled = true},
    {Id = "Prismatic", Name = "Prismatic", Weight = 5, Color = "FFFFFF", Text = "Colours that never stand still", Enabled = false},
}
Mutation.ById = {}
for order, mutation in Mutation.List do
    mutation.Order = order
    Mutation.ById[mutation.Id] = mutation
end

return Mutation
