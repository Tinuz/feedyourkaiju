-- How rare a Kaiju is. Rolled once, when its egg appears, and never changed by growing or evolving.
-- Weight: out of 10,000 at luck 1. Bend: how strongly luck raises it (weight * luck ^ Bend).
-- Low: the worst roll of a genetic trait, from -1 (the full band down) to 1. So a rare Kaiju is born with
--      better traits on average, and a Common one can still have the very best.
-- Film: which set of effects the reveals use. The names are those of Reveal.Genes.
local Rarity = {}
Rarity.List = {
    {Id = "Common", Weight = 4500, Bend = 0, Low = -1, Color = "9CA3AF", Film = "Wild"},
    {Id = "Uncommon", Weight = 3000, Bend = .25, Low = -.8, Color = "22C55E", Film = "Glowing"},
    {Id = "Rare", Weight = 1500, Bend = .6, Low = -.6, Color = "3B82F6", Film = "Golden"},
    {Id = "Epic", Weight = 700, Bend = .9, Low = -.4, Color = "A855F7", Film = "Crystal"},
    {Id = "Legendary", Weight = 250, Bend = 1.1, Low = -.2, Color = "F59E0B", Film = "Cosmic"},
    {Id = "Mythical", Weight = 45, Bend = 1.2, Low = 0, Color = "EF4444", Film = "Cosmic"},
    -- Not the same as a Titan, the name of every full-grown Kaiju, nor as Category III.
    {Id = "Titan", Weight = 5, Bend = 1.3, Low = .2, Color = "EC4899", Film = "Cosmic", Prismatic = true},
}
Rarity.ById = {}
for order, rarity in Rarity.List do
    rarity.Order = order
    Rarity.ById[rarity.Id] = rarity
end
-- The colour for words on a dark plate: the plain one is too dark to read there.
function Rarity.ink(id) return Color3.fromHex(Rarity.ById[id].Color):Lerp(Color3.new(1, 1, 1), .4) end
-- Never by colour alone: the number of marks says the same.
function Rarity.marks(id) return ("★"):rep(Rarity.ById[id].Order) end

return Rarity
