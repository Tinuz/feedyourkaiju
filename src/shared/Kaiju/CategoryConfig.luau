-- Threat classes 1 to 5. Always a number in code and in a save: "Titan" is also a rarity and the name of a
-- full-grown Kaiju. A Kaiju is born with a potential category and reaches it by growing.
-- Strength: health and attack when full-grown. Size: height when full-grown, next to the largest form of its
-- species. Appetite: food it needs. Score: power of its own, without research, at which the class is reached.
local Category = {}
Category.List = {
    {Numeral = "I", Name = "Minor", Threat = "A local threat", Strength = 1, Size = .88, Appetite = 1, Score = 0},
    {Numeral = "II", Name = "Destroyer", Threat = "Can level a district", Strength = 1.08, Size = .905, Appetite = 1.03, Score = 640},
    {Numeral = "III", Name = "Titan", Threat = "Can level a city", Strength = 1.18, Size = .93, Appetite = 1.07, Score = 760},
    {Numeral = "IV", Name = "Colossus", Threat = "Can level a metropolis", Strength = 1.3, Size = .955, Appetite = 1.12, Score = 880},
    {Numeral = "V", Name = "Cataclysm", Threat = "Threatens a whole region", Strength = 1.5, Size = .98, Appetite = 1.2, Score = 1000},
}
for id, category in Category.List do category.Id = id end

-- Chance of each potential category, in percent, per rarity.
Category.Odds = {
    Common = {45, 40, 13, 1.9, .1},
    Uncommon = {30, 40, 25, 4.5, .5},
    Rare = {15, 30, 40, 13, 2},
    Epic = {5, 20, 45, 25, 5},
    Legendary = {2, 8, 30, 45, 15},
    Mythical = {0, 5, 20, 45, 30},
    Titan = {0, 0, 10, 40, 50},
}
function Category.label(id) return "Category " .. Category.List[id].Numeral end

return Category
