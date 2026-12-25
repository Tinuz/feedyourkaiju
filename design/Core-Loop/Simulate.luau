-- Plays the long game on paper with the rules of the game itself. Run in the Edit command bar of Studio.
-- Assumptions, not game rules: how many meals a player gets into the Kaiju per minute, how long an attack
-- takes and what it brings home. The first two rows come from the bot measurements in P-D03.1 and P-D04.
-- 999 h in the table of 60 players means: not within the 250 hours it looked at.
-- It proves pacing and that nothing runs out. It cannot prove that people enjoy it.
local home = Instance.new("Folder")
for _, name in {"FeedingConfig", "RampageConfig", "DefenseConfig", "Lineage", "Research", "Threat", "Progression", "Zones", "Kaiju"} do
    game.ReplicatedStorage.FeedYourKaijuShared[name]:Clone().Parent = home
end
local F, P = require(home.FeedingConfig), require(home.Progression)
local L, S, T, Z = require(home.Lineage), require(home.Research), require(home.Threat), require(home.Zones)
local Generator, Profiles = require(home.Kaiju.Generator), require(home.Kaiju.GenerationProfiles)
local Stats, Rarity = require(home.Kaiju.StatCalculator), require(home.Kaiju.RarityConfig)
local Starter, Standard = Generator.compile(Profiles.ById.Starter), Generator.compile(Profiles.ById.Standard)

local Players = {
    -- meals per minute at home, minutes for one full attack with travel, share of its loot found, minutes a day,
    -- and power compared with the guide (measured in Raids.luau: a good player wins far above it)
    casual = {Meals = 9, Raid = 4.2, Find = .5, Day = 25, Skill = .9},
    typical = {Meals = 13, Raid = 3.8, Find = .7, Day = 45, Skill = 1.1},
    keen = {Meals = 19, Raid = 3.4, Find = .9, Day = 90, Skill = 1.25},
}
-- Everything that lies in the streets after one full attack: what a typical test player brings home (raids.py), divided
-- by the share it finds.
local Full = {
    Village = {Scrap = 7, Cell = 10, Module = 0, Core = 1}, Town = {Scrap = 15, Cell = 10.6, Module = 7, Core = 1},
    Palmshore = {Scrap = 20, Cell = 12, Module = 5, Core = 1}, Ironhaven = {Scrap = 23, Cell = 12, Module = 5.4, Core = 1},
    NovaPrime = {Scrap = 21.6, Cell = 11.3, Module = 6.4, Core = 1},
}

local function run(who, seed, hours)
    local me, rng = Players[who], Random.new(seed)
    local clock, first = 0, {}
    local have = {Credits = 0, Scrap = 0, Cell = 0, Module = 0, Core = 0}
    local level, earned = {}, {Credits = 1500, Scrap = 12, Cell = 8, Module = 3, Core = 0}
    for _, t in S.Tracks do level[t.Id] = 0 end
    local function seed() return rng:NextInteger(0, 2 ^ 40) end
    local threat = {}
    for _, zone in Z.Order do threat[zone] = 1 end
    local log, gen, pity, dna = {}, 1, 0, Generator.roll(Starter, seed(), 1, 1)
    local shops = {}
    local laps, buys, last, longest, dry = {}, 0, 0, 0, 0
    local function mark(name)
        if not first[name] then first[name] = clock end
        longest = math.max(longest, clock - last)
        last = clock
    end
    local function growth() return S.bonus("Growth", level.Growth) * (1 + L.LogGrowth * L.entries(log)) end
    local function shop()
        while true do
            local best, least
            for _, t in S.Tracks do
                local cost = S.cost(t.Id, level[t.Id])
                if cost then
                    local ok = true
                    for k, n in cost do if have[k] < n then ok = false end end
                    if ok and (not least or cost.Credits < least) then best, least = t.Id, cost.Credits end
                end
            end
            if not best then return end
            for k, n in S.cost(best, level[best]) do have[k] -= n end
            level[best] += 1
            buys += 1
            table.insert(shops, clock)
            mark("Research")
        end
    end
    local function best(xp, stage)
        local top = stage < 3 and 0 or P.stats(xp, stage, P.boost(Stats.traits(dna, xp), 1, level.Might, level.Armor)).Score
        for _, entry in log do
            top = math.max(top, P.stats(3200, 4, P.boost(entry.traits, entry.n, level.Might, level.Armor)).Score)
        end
        return top * me.Skill
    end
    -- The first Kaiju follows the measured first round (25:45 for a bot, slower for a person).
    clock = 26 * 19 / me.Meals
    have.Credits, have.Scrap, have.Cell, have.Module = 1500, 12, 8, 3
    first.FirstTitan = clock
    last = clock
    local hunt, plan = 1, 0
    while clock < hours * 60 do
        -- Full grown: into the log, next egg.
        local strain = L.Strains[1 + plan % #L.Strains].Id
        plan += 1
        local key = L.cell(strain, dna.rarity)
        local known = log[key]
        local traits = Stats.traits(dna, 3200)
        -- The strongest of a cell fights.
        if known and known.traits.HP * known.traits.Attack > traits.HP * traits.Attack then traits = known.traits end
        log[key] = {n = (known and known.n or 0) + 1, traits = traits}
        if not known then mark("New " .. L.entries(log)) end
        gen += 1
        local lowest = L.floor(gen, pity)
        dna = Generator.roll(Standard, seed(), L.luck(hunt, S.bonus("Luck", level.Luck)), lowest)
        pity = if Rarity.ById[dna.rarity].Order >= L.Promise then 0 else pity + 1
        mark(dna.rarity)
        if dna.mutation ~= "None" then mark(dna.mutation) end
        if dna.category == 5 then mark("Category V") end
        shop()
        local begun, raids = clock, 0
        local eats = L.appetite(gen) * Stats.appetite(dna)
        local need, xp = L.TitanXP * eats, 0
        hunt = 0
        local meal = F.meal(strain == "Tide" and "Raw" or strain == "Rift" and "Enhanced" or "ThermalMeal", 3)
        local since = 0
        while xp < need and clock < hours * 60 do
            -- One minute at home, or an attack once in a while.
            if since >= 6 then
                since = 0
                local power = best(math.min(3200, xp / eats), F.stage(xp / eats))
                -- Of all places that are open: the level it can win that gives the best next egg.
                local zone, to = "Village", 1
                for _, key in Z.Order do
                    if not Z.open(key, power >= P.TownPower, function(k) return threat[k] end) then continue end
                    local n = 1
                    while n < threat[key] and power >= T.power(key, n + 1) do n += 1 end
                    if power >= T.power(key, n) and T.rank(key, n) >= T.rank(zone, to) then zone, to = key, n end
                end
                local clear = power >= T.power(zone, to) * rng:NextNumber(.9, 1.1)
                clock += me.Raid * (clear and 1 or .7)
                raids += 1
                for k, n in Full[zone] do
                    local got = math.floor(n * me.Find * (clear and 1 or .5) * rng:NextNumber(.8, 1.2) + .5)
                    if k == "Core" then got = clear and 1 or 0 end
                    got = math.floor(got * (clear and T.value(to, k, zone) * S.bonus("Salvage", level.Salvage) or 1) + .5)
                    have[k] += got
                    earned[k] += got
                end
                if clear then
                    hunt = math.max(hunt, T.rank(zone, to))
                    if to == threat[zone] then threat[zone] += 1 mark("Threat " .. zone .. threat[zone]) end
                    if not first["Won " .. zone] then first["Won " .. zone] = clock end
                end
                shop()
            else
                clock += 1
                since += 1
                local meals = me.Meals + (level.Drone > 0 and 60 / S.DroneTime[level.Drone] * .25 or 0)
                xp += meals * meal.XP * growth()
                have.Credits += math.floor(meals * meal.Credits)
                earned.Credits += math.floor(meals * meal.Credits)
                shop()
            end
        end
        table.insert(laps, {gen = gen, minutes = clock - begun, raids = raids, at = clock, rarity = dna.rarity, entries = L.entries(log), threat = table.clone(threat), growth = growth()})
        if gen % 20 == 0 then task.wait() end
    end
    return {laps = laps, first = first, level = level, log = log, threat = threat, longest = longest, have = have, earned = earned, buys = buys, day = me.Day, shops = shops}
end

-- What a player waits for: rarities, mutations and the highest category.
local Rare = {"Uncommon", "Rare", "Epic", "Legendary", "Mythical", "Titan", "Golden", "Crystal", "Cosmic", "Category V"}
local function levels(threat)
    local text = {}
    for _, zone in Z.Order do table.insert(text, threat[zone]) end
    return table.concat(text, "/")
end
local out = {}
for _, who in {"casual", "typical", "keen"} do
    local r = run(who, 7, 600)
    table.insert(out, ("== %s: first Titan %.0f min, %d Kaiju in 600 h, longest wait for anything new %.0f min"):format(who, r.first.FirstTitan, #r.laps, r.longest))
    for _, i in {1, 2, 3, 5, 8, 12, 20, 40, 80, 160, 320, #r.laps} do
        local lap = r.laps[i]
        if lap then
            table.insert(out, ("  Kaiju %4d  %5.1f min  %d attacks  at %6.1f h (day %d)  growth x%.2f  threat %s  log %d/%d"):format(
                lap.gen, lap.minutes, lap.raids, lap.at / 60, math.ceil(lap.at / r.day), lap.growth, levels(lap.threat), lap.entries, L.Total))
        end
    end
    local text = {}
    for _, t in S.Tracks do table.insert(text, t.Id .. " " .. r.level[t.Id]) end
    table.insert(out, "  research " .. table.concat(text, ", ") .. "  bought " .. r.buys)
    text = {}
    for _, h in {10, 50, 100, 300, 600} do
        local n = 0
        for _, at in r.shops do if at <= h * 60 and at > h * 60 * .8 then n += 1 end end
        table.insert(text, ("%d h: every %.1f h"):format(h, h * .2 / math.max(n, 1)))
    end
    table.insert(out, "  a new research level at " .. table.concat(text, ", "))
    text = {}
    for _, id in Rare do if r.first[id] then table.insert(text, ("%s %.1f h"):format(id, r.first[id] / 60)) end end
    table.insert(out, "  first " .. table.concat(text, ", "))
    text = {}
    for _, zone in Z.Order do if r.first["Won " .. zone] then table.insert(text, ("%s %.0f min"):format(zone, r.first["Won " .. zone])) end end
    table.insert(out, "  first Guardian beaten: " .. table.concat(text, ", "))
    text = {}
    for k, n in r.have do table.insert(text, ("%s %d of %d (%d%%)"):format(k, n, r.earned[k], n / r.earned[k] * 100)) end
    table.insert(out, "  left over " .. table.concat(text, ", "))
end
-- How long the rare ones take over many players.
for _, who in {"typical"} do
    local when = {}
    for seed = 1, 60 do
        local r = run(who, seed, 250)
        for _, id in Rare do
            when[id] = when[id] or {}
            table.insert(when[id], r.first[id] and r.first[id] / 60 or 999)
        end
        for _, n in {7, 14, 20, 24, L.Total} do
            local id = n .. " cells"
            when[id] = when[id] or {}
            table.insert(when[id], r.first["New " .. n] and r.first["New " .. n] / 60 or 999)
        end
        task.wait()
    end
    for name, list in when do
        table.sort(list)
        table.insert(out, ("  60 players, first %s: half by %.1f h, nine in ten by %.1f h"):format(name, list[30], list[54]))
    end
end
home:Destroy()
return table.concat(out, "\n")
