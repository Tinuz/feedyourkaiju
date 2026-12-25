-- Which facility modules exist, which tier a player owns and what comes next.
-- A tier is always derived from progress that is already saved (best growth ever, purchases, finished attacks).
-- There is no separate facility level. A new egg starts small, but the base around it never shrinks.
local F = require(script.Parent.FeedingConfig)
local L = require(script.Parent.Lineage)
local P = require(script.Parent.Progression)
local R = require(script.Parent.Research)
local Config = {}

-- When: every entry must hold. Numbers are minimums, booleans must match.
-- Site: the marked foundation shown before tier 1, only once it is relevant.
-- Pads: interaction pads the module brings with it.
-- Text: the line shown when this tier is built. Tiers without one appear silently with the rest.
-- Only the home of the Kaiju grows along with it. Everything else is bought, or comes from the first attacks.
Config.Modules = {
    {Id = "Grounds", Name = "Kaiju Base", Tiers = {
        {Name = "Outpost Platform"},
        {Name = "Operations Platform", When = {Stage = 3}},
        {Name = "Titan Complex", When = {Stage = 4}},
    }},
    {Id = "Habitat", Name = "Kaiju Habitat", Tiers = {
        {Name = "Starter Habitat"},
        {Name = "Full Habitat", When = {Stage = 3}},
        {Name = "Waterfall Habitat", Text = "A worthy home for an evolved Kaiju", When = {Stage = 4}},
    }},
    {Id = "Hatchery", Name = "Hatchery", Pads = {"Hatch"}, Tiers = {
        {Name = "Incubation Pedestal"},
        {Name = "Hatchery Bay", When = {Stage = 3}},
        {Name = "Titan Hatchery", Text = "Raises a new egg once your Kaiju is fully grown", When = {Stage = 4}},
    }},
    {Id = "Field", Name = "Plant Field", Tiers = {
        {Name = "Plant Field"},
        {Name = "Greenhouse", Text = "More plants, and they grow back faster", When = {Field = 2}},
        {Name = "Power Garden", Text = "The biggest garden of all", When = {Field = 3}},
    }},
    {Id = "Processor", Name = "Energy Press", Pads = {"Supply", "Console"}, Tiers = {
        {Name = "Basic Press"},
        {Name = "Strong Press", Text = "Every charge is stronger now", When = {Tier = 2}},
        {Name = "Power Press", Text = "The strongest energy there is", When = {Tier = 3}},
    }},
    {Id = "Storage", Name = "Bulk Storage", Tiers = {
        {Name = "Bulk Storage", Text = "Twice as much in store", When = {Storage = true}},
    }},
    {Id = "Turbo", Name = "Turbo Press", Tiers = {
        {Name = "Turbo Press", Text = "The press runs much faster", When = {Speed = true}},
    }},
    {Id = "Station", Name = "Charging Station", Pads = {"Charge"}, Tiers = {
        {Name = "Charging Station"},
        {Name = "Power Station", When = {Stage = 3}},
        {Name = "Titan Station", When = {Stage = 4}},
    }},
    {Id = "Gate", Name = "Attack Gate", Pads = {"Deploy"},
        Site = {When = {Stage = 2, XP = F.Duel.XP}, Text = "Opens when your Kaiju is an Adult"},
        Tiers = {
            {Name = "Attack Gate", Text = "Send your Kaiju to a city", When = {Stage = 3}},
            {Name = "Titan Gate", Text = "Wide enough for an evolved Kaiju", When = {Stage = 4}},
        }},
    {Id = "Intake", Name = "Loot Intake", Tiers = {
        {Name = "Loot Intake", Text = "Loot from attacks arrives here", When = {Raids = 1}},
        {Name = "Automated Intake", Text = "A crane now unloads the crates", When = {Raids = 6}},
    }},
    {Id = "Workshop", Name = "Workshop", Pads = {"Upgrade"}, Tiers = {
        {Name = "Workshop", Text = "Turns dollars and alloy into better machines", When = {Raids = 1}},
        {Name = "Machine Workshop", When = {Raids = 1, Upgrades = 1}},
        {Name = "Master Workshop", When = {Raids = 1, Upgrades = 3}},
    }},
    {Id = "Lab", Name = "Laboratory", Pads = {"Research"},
        Site = {When = {Raids = 1}, Text = "Opens after two Workshop upgrades"},
        Tiers = {
            {Name = "Laboratory", Text = "Research makes every Kaiju stronger", When = {Raids = 1, Lab = true}},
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
function Config.facts(get)
    local now, growth = get("Stage") or 1, get("XP") or 0
    local xp = math.max(get("Peak") or 0, growth)
    local stage = math.max(now, xp > 0 and F.stage(xp) or 1)
    local field, tier = get("FieldTier") or 1, get("Tier") or 1
    local generation = get("Generation") or 1
    local power = get("Power") or P.stats(xp, stage).Score
    local hunt = get("Hunt") or 0
    return {
        Stage = stage, XP = xp, Field = field, Tier = tier,
        Speed = get("Speed") == true, Storage = get("Storage") == true,
        Access = power >= P.TownPower and 2 or 1,
        -- Finished attacks, won or lost.
        Raids = get("Raids") or 0,
        -- Steps on the two independent upgrade paths together.
        Upgrades = field + tier - 2,
        Element = get("Element") or "",
        Lab = get("Lab") == true or field + tier >= 4 or generation > 1,
        Now = now, Growth = growth, Generation = generation, Hunt = hunt,
        -- This stage holds no more growth: the player lets it grow up. A Titan needs no more at all.
        Full = now > 1 and growth >= F.limit(now),
        -- The next egg asks for a full-grown Kaiju and a Guardian beaten with this egg.
        Egg = now == 4 and growth >= L.TitanXP and hunt > 0,
        -- Growth per point: every next Kaiju needs more, and so does a higher category.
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
    active.Hatch = stage == 1 or not first or (get("XP") or 0) >= L.TitanXP and (get("Hunt") or 0) > 0 or nil
    if stage == 1 then active.Charge = nil end
    return active
end

-- What the player gets, in plain words. Used by the HUD and the upgrade cards.
Config.Offers = {
    Storage = {Name = "Bulk Storage", Pad = "Console", Benefit = "+" .. F.StorageBonus .. " plants and energy in store"},
    Speed = {Name = "Turbo Press", Pad = "Console"},
    Field = {Pad = "Upgrade"},
    Processor = {Pad = "Upgrade"},
}
function Config.describe(which, facts)
    local info = Config.Offers[which]
    if which == "Field" then
        local spec = F.Fields[facts.Field + 1]
        if not spec then return end
        return {Name = spec.Name, Pad = info.Pad, Benefit = ("%d plants, back in %d seconds"):format(spec.Count, spec.Respawn)}
    elseif which == "Processor" then
        local spec, now = F.Machines[facts.Tier + 1], F.Machines[facts.Tier]
        if not spec then return end
        return {Name = spec.Name, Pad = info.Pad, Benefit = ("Every charge is %d%% stronger"):format((spec.Energy / now.Energy - 1) * 100 + .5)}
    elseif which == "Speed" then
        local spec = F.Machines[facts.Tier]
        return {Name = info.Name, Pad = info.Pad, Benefit = ("Energy %.1fx as fast"):format(math.floor(spec.Interval / spec.Turbo * 10) / 10)}
    end
    return {Name = info.Name, Pad = info.Pad, Benefit = info.Benefit}
end

-- The next improvement this player can really work towards now.
-- have(key) returns the owned amount of "Credits" (dollars) or a material, level(id) a research level.
-- Only a new player with the first egg has no goal: the egg says enough.
function Config.goal(facts, have, level)
    if facts.Now == 1 then
        if facts.Generation == 1 then return end
        return {Name = "Hatch your new egg", Benefit = "A new Kaiju is waiting", Pad = "Hatch", Ratio = 1, Ready = true, Progress = "Kaiju " .. facts.Generation}
    end
    if facts.Egg then
        return {Name = "Start the next egg", Benefit = "This Kaiju stays with you as a Titan", Pad = "Hatch", Ratio = 1, Ready = true, Progress = "Fully grown"}
    elseif facts.Full and facts.Now == 4 then
        return {Name = "Win an attack", Benefit = "Beat a Guardian for a new egg", Pad = "Deploy", Ratio = 1, Ready = true, Progress = "Fully grown"}
    elseif facts.Full then
        return {Name = facts.Now == 2 and "Grow up!" or "Evolve!", Benefit = "Your Kaiju is fully charged", Pad = "Charge", Ratio = 1, Ready = true, Progress = "100%"}
    end
    -- Something from a city lies in store and the station does not use it yet: the step that closes the loop.
    local found, name = facts.Raids > 0 or facts.Generation > 1, (F.Resources[facts.Element] or {Name = "elements"}).Name
    if found and facts.Element == "" then
        local most
        for _, k in F.Elements do if have(k) > (most and have(most) or 0) then most = k end end
        if most then
            local first = facts.Generation == 1
            name = F.Resources[most].Name
            return {Name = first and "Charge with " .. name or "Choose its element", Benefit = first and "It grows much faster" or "It decides what your Kaiju becomes",
                Pad = "Charge", Element = first and most or nil, Ratio = 1, Ready = true, Progress = have(most) .. " " .. name}
        end
    end
    local best
    local function consider(goal)
        goal.Ratio = math.clamp(goal.Ratio, 0, 1)
        if not best or goal.Ratio > best.Ratio then best = goal end
    end
    for _, which in {"Speed", "Storage", "Field", "Processor"} do
        local offer = P.offer(which, facts.Field, facts.Tier, facts.Speed, facts.Storage)
        local workshop = which == "Field" or which == "Processor"
        if offer and (not workshop or facts.Raids > 0) then
            local got, need, text = 0, 0, {}
            for _, key in {"Credits", table.unpack(F.Cargo)} do
                local n = offer.Cost[key]
                if n then
                    got += math.min(have(key), n) / n
                    need += 1
                    table.insert(text, if key == "Credits" then F.money(have(key)) .. " / " .. F.money(n) else have(key) .. " / " .. n .. " " .. F.Resources[key].Short)
                end
            end
            local info = Config.describe(which, facts)
            consider({Which = which, Name = info.Name, Benefit = info.Benefit, Pad = info.Pad,
                Ratio = got / need, Ready = got >= need, Progress = table.concat(text, "   ")})
        end
    end
    -- The laboratory is a goal when something can be bought there; the growth bar shows the rest.
    if facts.Lab and facts.Raids > 0 and level and not (best and best.Ready) then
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
    -- What it charges with has run out, and nothing can be bought: back to the city.
    if found and facts.Element ~= "" and not (best and best.Ready) then
        local out = false
        for _, k in facts.Element == "Mix" and F.Elements or {facts.Element} do out = out or have(k) <= 0 end
        if out then return {Name = "Get more " .. name, Benefit = "Attack a city", Pad = "Deploy", Ratio = 1, Ready = true, Progress = "0 " .. name} end
    end
    -- Growing comes from charging. The first attack is a goal of its own: it brings the first element. Whoever lost it and
    -- came home with nothing still has that goal.
    if facts.Now >= 3 and (facts.Raids == 0 or facts.Element == "" and not (best and best.Ready)) then
        return {Name = "Attack a city", Benefit = "Cities are full of " .. F.Resources.Core.Name, Pad = "Deploy", Ratio = 1, Ready = true, Progress = "Your Kaiju is ready"}
    end
    local form = F.Forms[facts.Now]
    local ratio = (facts.Growth - form.From) / (F.limit(facts.Now) - form.From)
    local text = {[2] = {"Adult Kaiju", "Then it can attack cities"}, [3] = {"Evolved Kaiju", "Its element becomes final"}, [4] = {"Titan", "Then a new egg can come"}}
    consider({Name = text[facts.Now][1], Benefit = text[facts.Now][2], Ratio = ratio, Progress = math.floor(ratio * 100) .. "%"})
    return best
end

return Config
