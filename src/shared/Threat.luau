-- Attack zones without an end. Defeat the Guardian and extract to open the next threat level of that zone.
-- Every level is a little harder and pays more; from level 2 on it also has a twist with its own prize.
local Threat = {Limit = 999}

-- Fields other than Name, Text, Prize and Weight are read by the server's Defense module.
-- Weight: how much more power the twist asks for.
Threat.Twists = {
    {Name = "Reinforced", Text = "More vehicles at once", Prize = "Scrap", Cap = 1, Delay = .75},
    {Name = "Big Guns", Text = "Shots hit a wider area", Prize = "Cell", Radius = 1.3},
    {Name = "Red Alert", Text = "The response rises faster", Prize = "Core", Rate = 1.6},
    {Name = "Plated", Text = "Vehicles take more hits", Prize = "Scrap", HP = 1.3, Weight = 1.1},
    {Name = "Escort", Text = "Relays protect the vehicles", Prize = "Module", Escort = "Relay", Weight = 1.2},
}
-- What a zone adds to the luck of the next egg, on top of how strong its army is.
Threat.Rank = {Village = 0, Town = 2, Palmshore = 3, Ironhaven = 3, NovaPrime = 3}

-- How much tougher the army of a place is than that of the first two, at every level.
Threat.Tough = {Village = 1, Town = 1, Palmshore = 1.5, Ironhaven = 2.1, NovaPrime = 2.8}

-- Power at which a careful beginner beats the Guardian about two times in three: against an army of toughness 1, and how
-- much every level adds. Measured with tools/studio/raids.py. A guide for the player, never a lock.
Threat.Power = {Village = {320, 29}, Town = {560, 31}, Palmshore = {560, 31}, Ironhaven = {560, 31}, NovaPrime = {660, 31}}

function Threat.twist(level)
    return if level >= 2 then Threat.Twists[(level - 2) % #Threat.Twists + 1] else nil
end
-- The level of an army of toughness 1 that is just as strong. Loot and luck follow this and not the number on the button,
-- so a fight pays for how hard it is and the last city is never worse than a high level of the first town.
function Threat.even(zone, level)
    return ((1 + .35 * (level - 1)) * (Threat.Tough[zone] or 1) - 1) / .35 + 1
end
function Threat.rules(level, zone)
    local n = level - 1
    -- Health and damage rise together, so a fight against an even match always takes about as long.
    local tough = (1 + .35 * n) * (Threat.Tough[zone] or 1)
    return {Level = level, HP = tough, Damage = tough, Building = 1 + .1 * n, Loot = 1 + .2 * (Threat.even(zone, level) - 1), Twist = Threat.twist(level)}
end
function Threat.power(zone, level)
    local guide, twist = Threat.Power[zone], Threat.twist(level)
    return math.floor((guide[1] + guide[2] * (Threat.even(zone, level) - 1) ^ 1.3) * (twist and twist.Weight or 1) / 10 + .5) * 10
end
-- The same guide in one word, for this Kaiju.
function Threat.feel(zone, level, power)
    local ratio = power / Threat.power(zone, level)
    return if ratio >= 1.45 then "Easy" elseif ratio >= .98 then "Fair" elseif ratio >= .75 then "Hard" else "Brutal"
end
function Threat.rank(zone, level) return (Threat.Rank[zone] or 0) + math.floor(Threat.even(zone, level) + .5) end
-- How much of a material one recovered piece is worth after a successful extraction. Dollars and alloy pay for things
-- without an end, so they rise fully with the threat. Elements rise half as fast: what they do also grows in the station.
local element = {Cell = true, Core = true, Module = true}
function Threat.value(level, kind, zone)
    local twist = Threat.twist(level)
    return 1 + (if element[kind] then .1 else .2) * (Threat.even(zone, level) - 1) + (if twist and twist.Prize == kind then .5 else 0)
end

return Threat
