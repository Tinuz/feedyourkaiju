-- Plays the long game on paper with the rules of the game itself: charging, elements, rest, dollars. Run in the Edit
-- command bar of Studio, or with tools/studio/studio.py lua.
-- Assumptions, not game rules: how many plants a player brings to the press per minute at home, how long an attack takes
-- with everything around it, and what share of a typical test player's loot they find. Measured where it says so.
-- It proves pacing and that nothing runs out. It cannot prove that people enjoy it.
local home = Instance.new("Folder")
for _, name in {"FeedingConfig", "RampageConfig", "DefenseConfig", "Lineage", "Research", "Threat", "Progression", "Zones", "Kaiju"} do
    game.ReplicatedStorage.FeedYourKaijuShared[name]:Clone().Parent = home
end
local F, P = require(home.FeedingConfig), require(home.Progression)
local L, S, T, Z = require(home.Lineage), require(home.Research), require(home.Threat), require(home.Zones)
local D = require(home.DefenseConfig)
local Generator, Profiles = require(home.Kaiju.Generator), require(home.Kaiju.GenerationProfiles)
local Stats, Rarity = require(home.Kaiju.StatCalculator), require(home.Kaiju.RarityConfig)
local Starter, Standard = Generator.compile(Profiles.ById.Starter), Generator.compile(Profiles.ById.Standard)

local Players = {
    -- Plants a minute at home, minutes for one attack with choosing, travel and results, share of the loot, minutes a day,
    -- and power compared with the guide (Raids.luau: a good player wins far above it).
    casual = {Plants = 11, Raid = 3, Find = .65, Day = 25, Skill = .9, Shop = .6},
    typical = {Plants = 18, Raid = 2.5, Find = .85, Day = 45, Skill = 1.1, Shop = .4},
    keen = {Plants = 28, Raid = 2, Find = 1, Day = 90, Skill = 1.25, Shop = .25},
}
-- What a typical test player picks up in one won attack at level 1, before the safe return (tools/studio/raids.py).
-- Cash is after the safe return at level 1 without Salvage Crew, so before what the level adds.
local Found = {
    Village = {Scrap = 2.6, Element = 14.6, Cash = 500}, Town = {Scrap = 10.9, Element = 14.9, Cash = 915},
    Palmshore = {Scrap = 9.2, Element = 14.4, Cash = 1177}, Ironhaven = {Scrap = 12, Element = 14.5, Cash = 1500},
    NovaPrime = {Scrap = 12, Element = 14.5, Cash = 1900},
}
local STEP = 1 / 12 -- minutes

local function run(who, seed, hours)
    local me, rng = Players[who], Random.new(seed)
    local clock, first, last, longest = 0, {}, 0, 0
    local have = {Credits = 0, Scrap = 0, Cell = 0, Core = 0, Module = 0}
    local earned, spent = table.clone(have), table.clone(have)
    local level, threat = {}, {}
    for _, t in S.Tracks do level[t.Id] = 0 end
    for _, zone in Z.Order do threat[zone] = 1 end
    local function roll() return rng:NextInteger(0, 2 ^ 40) end
    local log, gen, pity, hunt, raids, fastest = {}, 1, 0, 0, 0, 0
    local dna = Generator.roll(Starter, roll(), 1, 1)
    local field, tier, speed, storage = 1, 1, false, false
    local input, energy, press = 0, 0, 0
    local rest, laps, buys, shops = {}, {}, 0, {}
    local idle, busy = 0, 0
    local function mark(name)
        if first[name] then return end
        first[name] = clock
        longest = math.max(longest, clock - last)
        last = clock
    end
    local function pay(cost)
        for k, n in cost do if have[k] < n then return false end end
        for k, n in cost do have[k] -= n spent[k] += n end
        return true
    end
    local function growth() return S.bonus("Growth", level.Growth) * (1 + L.LogGrowth * L.entries(log)) end
    -- Machines first, then the cheapest research. Returns whether something was bought.
    local function shop()
        for _, which in {"Speed", "Processor", "Field", "Storage"} do
            if (which == "Processor" or which == "Field") and raids == 0 then continue end
            local offer = P.offer(which, field, tier, speed, storage)
            if offer and pay(offer.Cost) then
                if which == "Speed" then speed = true elseif which == "Storage" then storage = true
                elseif which == "Field" then field += 1 else tier += 1 end
                mark(which .. (which == "Field" and field or which == "Processor" and tier or ""))
                return true
            end
        end
        if not (field + tier >= 4 or gen > 1) then return false end
        local best, least
        for _, t in S.Tracks do
            local cost = S.cost(t.Id, level[t.Id])
            local ok = cost ~= nil
            for k, n in cost or {} do if have[k] < n then ok = false end end
            if ok and (not least or cost.Credits < least) then best, least = t.Id, cost.Credits end
        end
        if not best then return false end
        pay(S.cost(best, level[best]))
        level[best] += 1
        buys += 1
        table.insert(shops, clock)
        mark("Research " .. buys)
        return true
    end
    local xp, stage, diet, goal, from, share
    local function begin()
        xp, stage, hunt, from = 0, 2, 0, clock
        diet, share = {Cell = 0, Core = 0, Module = 0}, {Energy = 0, Element = 0}
        goal = L.Strains[1 + (gen - 1) % #L.Strains]
    end
    local function score(traits, n, at, form) return P.stats(at, form, P.boost(traits, n, level.Might, level.Armor)).Score * me.Skill end
    -- Everybody who can fight: the Kaiju at home and the Titans, strongest first.
    local function fighters()
        local list = {}
        if stage >= 3 then table.insert(list, {id = "Current", power = score(Stats.traits(dna, xp), 1, xp, stage)}) end
        for cell, entry in log do table.insert(list, {id = cell, power = score(entry.traits, entry.n, 3200, 4)}) end
        table.sort(list, function(a, b) return a.power > b.power end)
        return list
    end
    local function want() return goal.Element or "Mix" end
    -- One stretch of time: the press, the pipe and, at home, the player with plants.
    local function live(minutes, away)
        local t = 0
        while t < minutes do
            t += STEP
            clock += STEP
            local spec = F.machine(tier, speed, storage)
            local plants = (away == true and 0 or math.min(me.Plants, F.Fields[field].Count * 60 / F.Fields[field].Respawn))
                + (level.Drone > 0 and 60 / S.DroneTime[level.Drone] or 0)
            input = math.min(spec.Input, input + plants * STEP)
            local made = math.min(input, spec.Capacity - energy, 60 / spec.Interval * STEP)
            input -= made
            energy += made
            if away == true and rest.Out == "Current" or stage < 2 then continue end
            local n = math.min(energy, 60 / F.Charge * STEP)
            local limit = if stage == 2 then 480 elseif stage == 3 then 1700 else L.TitanXP
            local eats = L.appetite(gen) * Stats.appetite(dna)
            while n > 0 and xp < limit do
                local one = math.min(1, n)
                local element = F.next(want(), function(k) return have[k] end, diet, stage == 4)
                local gain
                if element then
                    one = math.min(one, have[element])
                    have[element] -= one
                    spent[element] += one
                end
                local own = element ~= nil and stage == 4 and (goal.Id == "Aurora" or goal.Element == element)
                gain = one * F.charge(tier, element, own) * growth() / eats
                if element then diet[element] += gain end
                share[if element then "Element" else "Energy"] += gain
                xp = math.min(limit, xp + gain)
                energy -= one
                n -= one
            end
            if xp >= limit and stage < 4 then
                stage += 1
                mark(if stage == 3 then "Adult" else "Evolved")
            end
        end
    end
    -- Makes the wanted element from the others, as long as that is worth a turn.
    local function convert()
        local wanted = goal.Element
        if not wanted then
            -- A mix: whatever it has least of.
            for _, k in F.Elements do
                if have[k] < 4 and (not wanted or have[k] < have[wanted]) then wanted = k end
            end
            if not wanted or stage == 4 then return end
        end
        for _ = 1, 6 do
            if not goal.Element then
                for _, k in F.Elements do if have[k] < have[wanted] then wanted = k end end
            end
            local source, take, give = F.convert(function(k) return math.floor(have[k]) end, wanted, level.Convert)
            if not source then return end
            have[source] -= take
            have[wanted] += give
            mark("Convert")
        end
    end
    begin()
    -- Hatching, the first charge and the first fight.
    live(.25, true)
    xp, first.Hatch = F.FirstCharge, 0
    local fought = false
    local away = 0
    while clock < hours * 60 do
        if stage == 2 and not fought and xp >= F.Duel.XP then
            fought = true
            clock += .2
            if gen == 1 then have.Credits += F.Duel.Prize earned.Credits += F.Duel.Prize mark("Mech") else xp += F.FirstCharge end
        end
        if stage == 4 and xp >= L.TitanXP and hunt > 0 then
            local strain = L.strain(diet)
            local key = L.cell(strain, dna.rarity)
            local known, traits = log[key], Stats.traits(dna, 3200)
            if known and known.traits.HP * known.traits.Attack > traits.HP * traits.Attack then traits = known.traits end
            log[key] = {n = (known and known.n or 0) + 1, traits = traits}
            table.insert(laps, {gen = gen, minutes = clock - from, raids = away, at = clock, entries = L.entries(log), threat = table.clone(threat), growth = growth(),
                element = share.Element / math.max(1, share.Element + share.Energy), strain = strain, goal = goal.Id})
            mark("New " .. L.entries(log))
            local lowest = L.floor(gen + 1, pity)
            gen += 1
            dna = Generator.roll(Standard, roll(), L.luck(hunt, S.bonus("Luck", level.Luck)), lowest)
            pity = if Rarity.ById[dna.rarity].Order >= L.Promise then 0 else pity + 1
            mark(dna.rarity)
            if dna.mutation ~= "None" then mark(dna.mutation) end
            if dna.category == 5 then mark("Category V") end
            away, fought = 0, false
            begin()
            live(.3)
            if gen % 25 == 0 then task.wait() end
            continue
        end
        local list = fighters()
        local pick
        for _, one in list do if (rest[one.id] or 0) <= clock then pick = one break end end
        local waiting = #list > 0 and not pick
        -- An attack when somebody is rested and there is little left to charge with.
        local stock = if goal.Element then have[goal.Element] else math.min(have.Cell, have.Core, have.Module)
        local full = stage == 4 and xp >= L.TitanXP
        if pick and (stock < 3 or full) and (raids == 0 or energy < 4 or full or rng:NextNumber() < .5) then
            -- The city of the wanted element when it can win there, or else the best egg.
            local zone, to = "Village", 1
            for _, key in Z.Order do
                if not Z.open(key, list[1].power / me.Skill >= P.TownPower, function(k) return threat[k] end) then continue end
                local n = 1
                while n < threat[key] and pick.power >= T.power(key, n + 1) do n += 1 end
                if pick.power < T.power(key, n) then continue end
                local worth, now = T.rank(key, n), T.rank(zone, to)
                local fits, had = goal.Element and Z.ById[key].Main == goal.Element, goal.Element and Z.ById[zone].Main == goal.Element
                if fits and not had or worth >= now and (fits or not had) then zone, to = key, n end
            end
            local clear = pick.power >= T.power(zone, to) * rng:NextNumber(.9, 1.1)
            rest.Out = pick.id
            raids += 1
            away += 1
            live(me.Raid * (clear and 1 or .7), true)
            rest.Out = nil
            local got = me.Find * (clear and 1 or .5) * rng:NextNumber(.8, 1.2)
            local value = function(k) return clear and T.value(to, k, zone) * (if F.element(k) then 1 else S.bonus("Salvage", level.Salvage)) or 1 end
            local function add(k, n) n = math.floor(n + .5) have[k] += n earned[k] += n end
            add("Credits", Found[zone].Cash * got * (if clear then value("Credits") else .8))
            add("Scrap", Found[zone].Scrap * got * (if clear then 2 * value("Scrap") else 1))
            local deck = Z.ById[zone].Deck
            for _, k in F.Elements do
                local part = 0
                for _, card in deck do if card == k then part += 1 / #deck end end
                if raids == 1 then part = k == Z.ById[zone].Main and 1 or 0 end
                add(k, Found[zone].Element * part * got * value(k))
            end
            if clear then
                hunt = math.max(hunt, T.rank(zone, to))
                mark("Won " .. zone)
                if to == threat[zone] then threat[zone] += 1 end
            end
            rest[pick.id] = clock + F.rest(#fighters(), S.bonus("Rest", level.Rest)) / 60
            convert()
            live(me.Shop)
            while shop() do live(.05) end
        else
            if waiting then idle += STEP * 2 else busy += STEP * 2 end
            live(STEP * 2)
            if speed == false or storage == false then shop() end
        end
    end
    return {laps = laps, first = first, level = level, log = log, threat = threat, longest = longest, have = have, earned = earned, buys = buys, day = me.Day, shops = shops,
        idle = idle / math.max(1, clock), raids = raids}
end

local Rare = {"Uncommon", "Rare", "Epic", "Legendary", "Mythical", "Titan", "Golden", "Crystal", "Cosmic", "Category V"}
local function levels(threat)
    local text = {}
    for _, zone in Z.Order do table.insert(text, threat[zone]) end
    return table.concat(text, "/")
end
local out = {}
local HOURS = workspace:GetAttribute("SimulateHours") or 300
for _, who in {"casual", "typical", "keen"} do
    local r = run(who, 7, HOURS)
    table.insert(out, ("== %s: %d Kaiju and %d attacks in %d h, longest wait for anything new %.0f min, nobody ready to attack %.0f%% of the time"):format(who, #r.laps, r.raids, HOURS, r.longest, r.idle * 100))
    local text = {}
    for _, id in {"Mech", "Speed", "Adult", "Won Village", "Processor2", "Field2", "Storage", "Evolved", "Won Town", "Processor3", "Field3", "Convert", "Research 1", "New 1", "Won Palmshore", "Won Ironhaven", "Won NovaPrime"} do
        if r.first[id] then table.insert(text, ("%s %.1f"):format(id, r.first[id])) end
    end
    table.insert(out, "  first, in minutes: " .. table.concat(text, ", "))
    for _, i in {1, 2, 3, 4, 5, 8, 12, 20, 40, 80, 160, 320, #r.laps} do
        local lap = r.laps[i]
        if lap then
            table.insert(out, ("  Kaiju %4d  %5.1f min  %2d attacks  %3.0f%% from elements  at %6.1f h (day %d)  growth x%.2f  threat %s  log %d/%d  %s"):format(
                lap.gen, lap.minutes, lap.raids, lap.element * 100, lap.at / 60, math.ceil(lap.at / r.day), lap.growth, levels(lap.threat), lap.entries, L.Total, lap.strain == lap.goal and lap.strain or lap.strain .. " instead of " .. lap.goal))
        end
    end
    text = {}
    for _, t in S.Tracks do table.insert(text, t.Id .. " " .. r.level[t.Id]) end
    table.insert(out, "  research " .. table.concat(text, ", ") .. "  bought " .. r.buys)
    text = {}
    for _, h in {2, 10, 50, 100, 300} do
        local n = 0
        for _, at in r.shops do if at <= h * 60 and at > h * 60 * .8 then n += 1 end end
        if h <= HOURS then table.insert(text, ("%d h: every %.0f min"):format(h, h * 12 / math.max(n, 1))) end
    end
    table.insert(out, "  a new research level at " .. table.concat(text, ", "))
    text = {}
    for _, id in Rare do if r.first[id] then table.insert(text, ("%s %.1f h"):format(id, r.first[id] / 60)) end end
    table.insert(out, "  first " .. table.concat(text, ", "))
    text = {}
    for k, n in r.have do table.insert(text, ("%s %d of %d (%d%%)"):format(k, n, r.earned[k], n / math.max(1, r.earned[k]) * 100)) end
    table.insert(out, "  left over " .. table.concat(text, ", "))
end
home:Destroy()
return table.concat(out, "\n")
