-- Which facility modules exist, which tier a player owns and what comes next.
-- A tier is always derived from progress that is already saved (best growth ever, purchases, recovered loot).
-- There is no separate facility level. A new egg starts small, but the base around it never shrinks.
local F = require(script.Parent.FeedingConfig)
local L = require(script.Parent.Lineage)
local P = require(script.Parent.Progression)
local R = require(script.Parent.Research)
local Config = {}

-- Growth moments that extend the base before any purchase or fight.
Config.HabitatXP = F.GrowthMilestone
Config.DeckXP = 260
-- Halfway between the last field tier and Evolved, so the base also grows in that stretch.
Config.IntakeXP = 1400

-- When: every entry must hold. Numbers are minimums, booleans must match.
-- Site: the marked foundation shown before tier 1, only once it is relevant.
-- Pads: interaction pads the module brings with it.
-- Text: the line shown when this tier is built. Tiers without one appear silently with the rest.
Config.Modules = {
    {Id = "Grounds", Name = "Facility Grounds", Tiers = {
        {Name = "Outpost Platform"},
        {Name = "Operations Platform", When = {Stage = 3}},
        {Name = "Research Complex", When = {Stage = 4}},
    }},
    {Id = "Habitat", Name = "Kaiju Habitat", Tiers = {
        {Name = "Starter Habitat"},
        {Name = "Grown Habitat", Text = "New ground for Voltide to roam", When = {Stage = 2, XP = Config.HabitatXP}},
        {Name = "Full Habitat", When = {Stage = 3}},
        {Name = "Waterfall Habitat", Text = "A worthy home for an evolved Kaiju", When = {Stage = 4}},
    }},
    {Id = "Hatchery", Name = "Hatchery", Pads = {"Hatch"}, Tiers = {
        {Name = "Incubation Pedestal"},
        {Name = "Hatchery Bay", When = {Stage = 3}},
        {Name = "Titan Hatchery", Text = "Raises a new egg once Voltide is fully grown", When = {Stage = 4}},
    }},
    {Id = "Field", Name = "Biomass Field", Tiers = {
        {Name = "Organic Beds"},
        {Name = "Mutated Greenhouse", Text = "Mutated plants make richer food", When = {Field = 2}},
        {Name = "Thermal Garden", Text = "Thermal plants make the best food", When = {Field = 3}},
    }},
    {Id = "Processor", Name = "Food Processor", Pads = {"Supply", "Collect", "Console"}, Tiers = {
        {Name = "Basic Processor"},
        {Name = "Advanced Processor", Text = "Now cooks Mutated plants", When = {Tier = 2}},
        {Name = "Thermal Processor", Text = "Now cooks Thermal plants", When = {Tier = 3}},
    }},
    {Id = "Storage", Name = "Bulk Storage", Tiers = {
        {Name = "Bulk Storage", Text = "Load and store twice as much", When = {Storage = true}},
    }},
    {Id = "Turbo", Name = "Turbo Press", Tiers = {
        {Name = "Turbo Press", Text = "The press and the belt run much faster", When = {Speed = true}},
    }},
    {Id = "Deck", Name = "Feeding Deck", Pads = {"Feed"}, Tiers = {
        {Name = "Feeding Platform"},
        {Name = "Powered Feeding Deck", Text = "Voltide is growing fast", When = {Stage = 2, XP = Config.DeckXP}},
    }},
    {Id = "Gate", Name = "Deployment Gate", Pads = {"Deploy"},
        Site = {When = {Stage = 2, XP = Config.HabitatXP}, Text = "Opens when Voltide is an Adult"},
        Tiers = {
            {Name = "Deployment Gate", Text = "Send Voltide to an attack zone", When = {Stage = 3}},
            {Name = "Willow Creek Gate", Text = "The town of Willow Creek is in reach", When = {Stage = 3, Access = 2}},
        }},
    {Id = "Intake", Name = "Loot Intake", Tiers = {
        {Name = "Loot Intake", Text = "Loot from attacks arrives here", When = {Stage = 3}},
        {Name = "Automated Intake", Text = "A crane now unloads the crates", When = {Stage = 3, XP = Config.IntakeXP}},
    }},
    {Id = "Workshop", Name = "Facility Workshop", Pads = {"Upgrade"}, Tiers = {
        {Name = "Facility Workshop", Text = "Turn loot into field and processor upgrades", When = {Stage = 3}},
        {Name = "Machine Workshop", When = {Stage = 3, Upgrades = 1}},
        {Name = "Master Workshop", When = {Stage = 3, Upgrades = 3}},
    }},
    {Id = "Lab", Name = "Research Laboratory", Pads = {"Research"},
        Site = {When = {Stage = 3}, Text = "Opens after two Workshop upgrades"},
        Tiers = {
            {Name = "Research Laboratory", Text = "Research makes every Kaiju stronger", When = {Stage = 3, Lab = true}},
            {Name = "Advanced Laboratory", When = {Stage = 4, Lab = true, Field = 3, Tier = 3}},
        }},
}
Config.ById = {}
for order, module in Config.Modules do
    module.Order = order
    Config.ById[module.Id] = module
end

-- One flat description of a player's progress. get(key) reads a plot attribute.
-- Stage, XP and Access are the best this player ever reached; Now and Growth belong to the Kaiju at home.
-- Access follows the strongest Kaiju they can send, which never gets weaker.
function Config.facts(get, chip)
    local now, growth = get("Stage") or 1, get("XP") or 0
    local xp = math.max(get("Peak") or 0, growth)
    local stage = math.max(now, xp > 0 and F.stage(xp) or 1)
    local field, tier = get("FieldTier") or 1, get("Tier") or 1
    local generation = get("Generation") or 1
    local power = get("Power") or P.stats(xp, stage).Score
    return {
        Stage = stage, XP = xp, Field = field, Tier = tier,
        Speed = get("Speed") == true, Storage = get("Storage") == true,
        Access = power >= P.TownPower and 2 or 1,
        -- Combat-funded steps on the two independent upgrade paths together.
        Upgrades = field + tier - 2,
        Lab = chip == true or field + tier >= 4 or generation > 1,
        Now = now, Growth = growth, Generation = generation, Hunt = get("Hunt") or 0,
        -- Food per point of growth: every next Kaiju eats more, and so does a higher category.
        Eats = get("Appetite") or L.appetite(generation),
    }
end

function Config.holds(when, facts)
    for key, need in when or {} do
        local value = facts[key]
        if type(need) == "number" then
            if (value or 0) < need then return false end
        elseif value ~= need then
            return false
        end
    end
    return true
end

-- Highest tier whose requirements hold; 0 when the module is not built yet.
function Config.tier(id, facts)
    local tiers = Config.ById[id].Tiers
    for tier = #tiers, 1, -1 do
        if Config.holds(tiers[tier].When, facts) then return tier end
    end
    return 0
end

function Config.site(id, facts)
    local site = Config.ById[id].Site
    return site ~= nil and Config.tier(id, facts) == 0 and Config.holds(site.When, facts)
end

-- Interaction pads that exist right now. get(key) reads a plot attribute.
function Config.pads(get)
    local stage, first = get("Stage") or 1, (get("Generation") or 1) == 1
    if stage == 1 and first then return {Hatch = true} end
    local active = {}
    for _, module in Config.Modules do
        if module.Pads and (get("Module" .. module.Id) or 0) > 0 then
            for _, pad in module.Pads do active[pad] = true end
        end
    end
    -- The pedestal hatches an egg, starts the next one, and holds the Titan Log from the first Titan on.
    -- The very first hatchling also gets its first meal there.
    active.Hatch = stage == 1 or not first or get("Nest") == true or (get("XP") or 0) >= L.TitanXP or nil
    if stage == 1 then active.Feed = nil end
    active.Seeds = #F.seeds(get("FieldTier") or 1, get("Tier") or 1) > 1 or nil
    return active
end

-- What the player gets, in plain words. Used by the HUD and the upgrade cards.
Config.Offers = {
    Storage = {Name = "Bulk Storage", Pad = "Console", Benefit = "+" .. F.StorageBonus .. " input and output space"},
    Speed = {Name = "Turbo Press", Pad = "Console"},
    Field = {Pad = "Upgrade"},
    Processor = {Pad = "Upgrade"},
}
function Config.describe(which, facts)
    local info = Config.Offers[which]
    if which == "Field" then
        local spec = F.Fields[facts.Field + 1]
        if not spec then return end
        local meal = F.Food[F.Recipes[spec.Name]]
        return {Name = Config.ById.Field.Tiers[facts.Field + 1].Name, Pad = info.Pad,
            Benefit = ("%s plants, +%d XP a meal"):format(spec.Name, meal.XP),
            Needs = facts.Field + 1 > facts.Tier and ("Needs Processor " .. ("I"):rep(facts.Field + 1)) or nil}
    elseif which == "Processor" then
        local spec = F.Machines[facts.Tier + 1]
        if not spec then return end
        return {Name = spec.Name, Pad = info.Pad,
            Benefit = ("Cooks %s plants, %.3gs a meal"):format(F.Fields[facts.Tier + 1].Name, F.machine(facts.Tier + 1, facts.Speed).Interval)}
    elseif which == "Speed" then
        local spec = F.Machines[facts.Tier]
        return {Name = info.Name, Pad = info.Pad, Benefit = ("Cooks %.1fx as fast"):format(math.floor(spec.Interval / spec.Turbo * 10) / 10)}
    end
    return {Name = info.Name, Pad = info.Pad, Benefit = info.Benefit}
end

-- The next improvement this player can really work towards now.
-- have(key) returns the owned amount of "Credits" or a combat material, level(id) a research level.
-- Only a new player with the first egg has no goal: the egg says enough.
function Config.goal(facts, have, level)
    if facts.Now == 1 then
        if facts.Generation == 1 then return end
        return {Name = "Hatch your new egg", Benefit = "A new Kaiju is waiting", Pad = "Hatch", Ratio = 1, Ready = true, Progress = "Kaiju " .. facts.Generation}
    end
    if facts.Growth >= L.TitanXP then
        return {Name = "Start the next egg", Benefit = "This Kaiju stays with you as a Titan", Pad = "Hatch", Ratio = 1, Ready = true, Progress = "Fully grown"}
    end
    local best
    local function consider(goal)
        goal.Ratio = math.clamp(goal.Ratio, 0, 1)
        if not best or goal.Ratio > best.Ratio then best = goal end
    end
    local function growth(xp, name, benefit)
        if facts.XP < xp then
            consider({Name = name, Benefit = benefit, Ratio = facts.XP / xp, Progress = facts.XP .. " / " .. xp .. " XP"})
        end
    end
    if facts.XP < Config.HabitatXP then
        growth(Config.HabitatXP, "Bigger Habitat", "Room for Voltide to roam")
        return best
    end
    for _, which in {"Speed", "Storage", "Field", "Processor"} do
        local offer = P.offer(which, facts.Field, facts.Tier, facts.Speed, facts.Storage)
        local combat = which == "Field" or which == "Processor"
        -- Better plants are no goal while the processor cannot cook them.
        local useless = which == "Field" and facts.Field + 1 > facts.Tier
        if offer and not useless and (not combat or facts.Stage >= 3) then
            local got, need, text = 0, 0, {}
            for _, key in {"Credits", table.unpack(F.Cargo)} do
                local n = offer.Cost[key]
                if n then
                    got += math.min(have(key), n) / n
                    need += 1
                    table.insert(text, have(key) .. " / " .. n .. " " .. (key == "Credits" and "RC" or F.Resources[key].Short))
                end
            end
            local info = Config.describe(which, facts)
            consider({Which = which, Name = info.Name, Benefit = info.Benefit, Pad = info.Pad,
                Ratio = got / need, Ready = got >= need,
                Progress = table.concat(text, "   ") .. (combat and got == 0 and "   from attacks" or "")})
        end
    end
    -- The laboratory is a goal when something can be bought there; the growth bar shows the rest.
    if facts.Lab and facts.Stage >= 3 and level and not (best and best.Ready) then
        for _, track in R.Tracks do
            local cost = R.cost(track.Id, level(track.Id))
            local ready = cost ~= nil
            for key, n in cost or {} do ready = ready and have(key) >= n end
            if ready then
                consider({Name = track.Name .. " " .. level(track.Id) + 1, Benefit = R.effect(track.Id, level(track.Id) + 1), Pad = "Research",
                    Ratio = 1, Ready = true, Progress = "Ready in the laboratory"})
                break
            end
        end
    end
    local eats = facts.Eats
    local function grow(from, to, name, benefit)
        local n = facts.Growth
        consider({Name = name, Benefit = benefit, Ratio = (n - from) / (to - from),
            Progress = math.floor(n * eats) .. " / " .. math.floor(to * eats) .. " XP"})
    end
    local adult, evolved = F.Forms[3].From, F.Forms[4].From
    if facts.Now == 2 then
        grow(0, adult, "Adult Kaiju", facts.Generation == 1 and "Opens the operations wing" or "Its food now decides its strain")
    elseif facts.Now == 3 and (facts.Upgrades > 0 or facts.Generation > 1) then
        -- Before the first Workshop upgrade that upgrade is the goal: it needs one attack.
        if facts.XP < Config.IntakeXP then grow(adult, Config.IntakeXP, "Automated Intake", "A crane for the Loot Intake") end
        grow(adult, evolved, "Evolved Kaiju", facts.Generation == 1 and "Completes the research complex" or "Its strain becomes final")
    elseif facts.Now == 4 then
        local ratio = (facts.Growth - evolved) / (L.TitanXP - evolved)
        if facts.Hunt == 0 and ratio < .5 then
            consider({Name = "Hunt for a rarer egg", Benefit = "Beat a Guardian and extract", Pad = "Deploy", Ratio = ratio, Progress = "Luck x1 now"})
        end
        grow(evolved, L.TitanXP, "Raise a Titan", "Then the next egg appears")
    end
    return best
end

return Config
