-- Plays the endless loop with the normal controls only: walking, and the same requests the HUD sends.
-- No granted XP, credits or loot. Run in the Studio client on a fresh ProgressTest name, with Fight.luau next
-- to it: tools/studio/bot.py does that. Settings: player attributes BotLaps (Titans to raise), BotMinutes, BotSkill,
-- BotRest (seconds between two attacks), BotUntil (growth of the first Kaiju at which it stops) and BotSeeds (one plant per later egg, "Thermal,Organic").
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local player = game.Players.LocalPlayer
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local C, P = require(shared.FeedingConfig), require(shared.Progression)
local Config, Layout = require(shared.FacilityConfig), require(shared.Layout)
local RC, Z = require(shared.RampageConfig), require(shared.Zones)
local L, S, T = require(shared.Lineage), require(shared.Research), require(shared.Threat)
local Arena = require(shared.AttackWorlds.Arena)
local Fight = require(script.Parent._Fight)
local plot = game.ReplicatedStorage.FacilityPlots:WaitForChild("Plot_" .. player:GetAttribute("Slot"))
local model = workspace.Facilities:WaitForChild(plot.Name)
local origin, remote = plot:GetAttribute("Origin"), plot.Interaction
local raid = game.ReplicatedStorage.Rampage
local begin = os.clock()
local log, spent, mode, since = {}, {}, "Walk", os.clock()
local own = player.PlayerGui:WaitForChild("FacilityState")
local function get(k)
    local value = own:GetAttribute(k)
    if value == nil then value = plot:GetAttribute(k) end
    return value
end
local function publish() player:SetAttribute("BotLog", table.concat(log, "\n")) end
local function note(text) table.insert(log, ("%6.1f  %s"):format(os.clock() - begin, text)) publish() end
local function phase(name)
    spent[mode] = (spent[mode] or 0) + os.clock() - since
    since, mode = os.clock(), name
end
local pathing = game:GetService("PathfindingService")
local walked, stuck, waits = 0, 0, 0
local function go(point, reach)
    phase("Walk")
    local goal = origin:PointToWorldSpace(point)
    local limit = os.clock() + 25
    while os.clock() < limit do
        local root, hum = player.Character.HumanoidRootPart, player.Character.Humanoid
        local flat = (root.Position - goal) * Vector3.new(1, 0, 1)
        if flat.Magnitude < (reach or 2.2) then break end
        local path = pathing:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 8})
        path:ComputeAsync(root.Position, goal)
        -- No route starts right against a wall: step aside first, like a player does.
        for _, step in {Vector3.new(-2.5, 0, 0), Vector3.new(2.5, 0, 0), Vector3.new(0, 0, 2.5), Vector3.new(0, 0, -2.5)} do
            if path.Status == Enum.PathStatus.Success then break end
            path:ComputeAsync(root.Position + step, goal)
            if path.Status == Enum.PathStatus.Success then hum:MoveTo(root.Position + step) task.wait(.3) end
        end
        local points = path.Status == Enum.PathStatus.Success and path:GetWaypoints() or {{Position = goal}}
        if path.Status ~= Enum.PathStatus.Success then
            waits += 1
            local at = origin:PointToObjectSpace(root.Position)
            note(("NO PATH from %.0f,%.0f,%.0f to %.0f,%.0f"):format(at.X, at.Y, at.Z, point.X, point.Z))
            if waits < 6 then task.wait(.7) continue end
            stuck += 1
        else waits = 0 end
        for i = math.min(2, #points), #points do
            local before = root.Position
            hum:MoveTo(points[i].Position)
            local patience = os.clock() + 2.5
            repeat task.wait() until ((root.Position - points[i].Position) * Vector3.new(1, 0, 1)).Magnitude < 1.6 or os.clock() > patience
                or ((root.Position - goal) * Vector3.new(1, 0, 1)).Magnitude < (reach or 2.2)
            walked += (root.Position - before).Magnitude
            if os.clock() > patience then stuck += 1 hum.Jump = true break end
        end
    end
end
local function use(pad, batch, which, expected)
    go(Layout.Pads[pad])
    task.wait(.18)
    remote:FireServer(pad, batch, which, expected)
    task.wait(.3)
end
local function have(k) return k == "Credits" and get("Credits") or get("Cargo" .. k) or 0 end
local function gather(want)
    for _ = 1, 14 do
        if get("Materials") >= want then return end
        local best, distance
        for _, crop in model.Crops:GetChildren() do
            local d = (crop:GetPivot().Position - player.Character:GetPivot().Position).Magnitude
            if not distance or d < distance then best, distance = crop, d end
        end
        if best then go(origin:PointToObjectSpace(best:GetPivot().Position), 2.4) phase("Gather") task.wait(.12)
        else phase("Wait field") task.wait(.3) end
    end
end
local function buy()
    local facts = Config.facts(get, get("SeenModule"))
    -- Alternate the two paths, processor first: a better press is needed for better plants.
    for _, which in facts.Field < facts.Tier and {"Speed", "Storage", "Field", "Processor"} or {"Speed", "Storage", "Processor", "Field"} do
        local offer = P.offer(which, facts.Field, facts.Tier, facts.Speed, facts.Storage)
        local pad = Config.Offers[which].Pad
        if offer and (pad == "Console" or facts.Stage >= 3) then
            local ok = true
            for k, n in offer.Cost do if have(k) < n then ok = false end end
            if ok then
                use(pad, false, which, which == "Field" and facts.Field or facts.Tier)
                task.wait(.4)
                note("BOUGHT " .. which .. "  XP " .. get("XP"))
                return true
            end
        end
    end
end
local function needsLoot()
    if get("Stage") < 3 then return false end
    for _, which in {"Field", "Processor"} do
        if P.offer(which, get("FieldTier"), get("Tier"), true, true) then return true end
    end
    return get("SeenModule") ~= true
end

-- One attack with the behaviour of Fight.luau.
local round
local connection = raid.OnClientEvent:Connect(function(op, id, a, b, c, d, e, f, species)
    if op == "Begin" then
        local form, field = RC.profile(a, b, species), Arena.of(d)
        round = {id = id, pos = field.Start, yaw = field.Yaw, reach = form.Reach, body = form.Radius, hp = c, max = c, key = d, trait = L.read(e), threat = f,
            down = {}, drops = {}, units = {}, started = os.clock()}
    elseif round and id == round.id then
        if op == "Pose" then
            -- The clock starts with the first step: before that the world is still being built.
            if not round.moved then round.moved, round.started = true, os.clock() end
            round.pos, round.yaw = a, b
        elseif op == "Defense" then
            local boss = false
            for _, unit in a do boss = boss or unit.kind == "Guardian" end
            if round.boss and not boss then round.guardian = true end
            round.boss = round.boss or boss
            round.units, round.hp = a, b
        elseif op == "Heal" then round.healed = (round.healed or 0) + a
        elseif op == "Drop" then round.drops[a] = c
        elseif op == "Pickup" then round.drops[a] = nil
        elseif op == "Impact" then for _, h in b do if h.hp <= 0 then round.down[h.id] = true end end
        elseif op == "Scorch" then
            round.burned = (round.burned or 0) + 1
            for _, h in a do if h.hp <= 0 then round.down[h.id] = true end end
        elseif op == "End" then round.result = a end
    end
end)
local lastRaid = os.clock()
local opened = {}
local function attack()
    use("Deploy", false)
    local power = get("Power")
    -- The last place that is open and not too hard, and there the highest level this Kaiju can take.
    local zone, threat = "Village", 1
    for _, key in Z.Order do
        if Z.open(key, power >= P.TownPower, function(k) return get("Threat" .. k) end) and power >= T.power(key, 1) * .85 then zone = key end
    end
    if not opened[zone] then opened[zone] = true note("FIRST TIME " .. zone) end
    for level = get("Threat" .. zone) or 1, 2, -1 do if power >= T.power(zone, level) then threat = level break end end
    phase("Combat")
    round = nil
    raid:FireServer("Deploy", 0, zone, {threat = threat})
    local limit = os.clock() + 5
    while not round and os.clock() < limit do task.wait(.05) end
    if not round then note("DEPLOY FAILED " .. zone .. " " .. threat) return end
    local s = round
    local skill = Fight.Skills[player:GetAttribute("BotSkill") or "typical"]
    while not s.result and os.clock() - s.started < 260 do
        Fight.act(s, os.clock(), function(op, ...) raid:FireServer(op, s.id, ...) end, skill, "win")
        task.wait(.066)
    end
    local r, parts = s.result, {}
    for k, n in r and r.total or {} do if n > 0 then table.insert(parts, k .. " " .. n) end end
    note(("RAID %s T%d power %d %s %.0fs%s%s%s%s  %s"):format(zone, threat, power, r and r.reason or "timeout", os.clock() - s.started,
        r and r.guardian and " GUARDIAN" or "", r and r.opened and " OPENED " .. r.opened or "", s.healed and " healed " .. s.healed or "",
        s.burned and " burns " .. s.burned or "", table.concat(parts, ", ")))
    lastRaid = os.clock()
    task.wait(1)
end
local function research()
    if not Config.pads(get).Research then return end
    local best, least
    for _, track in S.Tracks do
        local cost = S.cost(track.Id, get("Research" .. track.Id) or 0)
        local ok = cost ~= nil
        for k, n in cost or {} do if have(k) < n then ok = false end end
        if ok and (not least or cost.Credits < least) then best, least = track.Id, cost.Credits end
    end
    if not best then return end
    local before = get("Research" .. best) or 0
    use("Research", false, best, before)
    task.wait(.3)
    note(("RESEARCH %s %d%s"):format(best, before + 1, get("Research" .. best) == before + 1 and "" or "  REFUSED"))
    return true
end
-- The plant of this egg, set on the seeds pad like a player does.
local seeds = string.split(player:GetAttribute("BotSeeds") or "Thermal,Organic,Mutated,Mix", ",")
local function sow()
    local generation = get("Generation")
    if generation < 2 or not Config.pads(get).Seeds then return end
    local want = seeds[(generation - 2) % #seeds + 1]
    local list = C.seeds(get("FieldTier"), get("Tier"))
    if not table.find(list, want) then return end
    for _ = 1, #list do
        if (get("Seed") ~= "" and get("Seed") or list[1]) == want then return end
        use("Seeds", false)
        task.wait(.25)
        note("SEEDS " .. tostring(get("Seed")))
    end
end

task.spawn(function()
    local laps = player:GetAttribute("BotLaps") or 1
    local minutes = player:GetAttribute("BotMinutes") or 12
    local done, stage, goals = 0, 0, {}
    local lastTier = {}
    local ok, err = xpcall(function()
        local stop = player:GetAttribute("BotUntil") or math.huge
        while done < laps and os.clock() - begin < minutes * 60 and not (get("Generation") == 1 and get("XP") >= stop) do
            if get("Stage") == 1 then
                use("Hatch", false)
                note("HATCH kaiju " .. get("Generation") .. " look " .. get("Look"))
                task.wait(.5)
            end
            if get("XP") >= L.TitanXP and get("Carried") == 0 then
                local old = get("Generation")
                use("Hatch", false, "Next")
                task.wait(1)
                note(("TITAN %d -> %d  log %s  next egg %s, pity %d"):format(old, get("Generation"), get("Titans"), get("Look"), get("Pity")))
                if get("Generation") > old then done += 1 lastRaid = os.clock() end
                continue
            end
            if get("Stage") ~= stage then
                stage = get("Stage")
                note(("STAGE %d  XP %d  look %s  power %d"):format(stage, get("XP"), get("Look"), get("Power")))
            end
            -- There must always be something to work on.
            local facts = Config.facts(get, get("SeenModule"))
            local goal = Config.goal(facts, have, function(id) return get("Research" .. id) or 0 end)
            if not goal then note("NO GOAL") elseif goals[#goals] ~= goal.Name then table.insert(goals, goal.Name) end
            for _, def in Config.Modules do
                local tier = get("Module" .. def.Id) or 0
                if lastTier[def.Id] ~= tier then
                    if lastTier[def.Id] then note(("BUILT %s T%d  XP %d"):format(def.Id, tier, get("XP"))) end
                    lastTier[def.Id] = tier
                end
            end
            local acted = false
            if get("ReadyPlants") + get("Carried") == 0 and buy() then acted = true end
            if get("ReadyPlants") + get("Carried") == 0 then
                for _ = 1, 4 do if research() then acted = true else break end end
                sow()
                -- An attack for what the workshop needs, and otherwise one after every few minutes of feeding.
                local fighter = get("Stage") >= 3 or get("Titans") ~= "[]"
                if not acted and fighter and (needsLoot() or os.clock() - lastRaid > (player:GetAttribute("BotRest") or 330)) then attack() acted = true end
            end
            local spec = C.machine(get("Tier"), get("Speed"), get("Storage"))
            local first = get("XP") == 0 and get("Generation") == 1
            if get("Carried") == 0 and get("Input") <= spec.Input - 6 then
                gather(first and 4 or math.min(C.ResourceLimit, spec.Input - get("Input")))
                if get("ReadyPlants") > 0 then use("Supply", true) end
            end
            if get("Carried") == 0 then
                local want = first and 1 or math.min(C.CarryLimit, get("Stored") + get("Input"))
                go(Layout.Pads.Collect)
                phase("Wait food")
                local patience = os.clock() + (first and 12 or 9)
                while get("Stored") < want and os.clock() < patience do task.wait(.1) end
                if get("Stored") > 0 then use("Collect", true) end
            end
            if get("Carried") > 0 then
                use("Feed", true)
                phase("Feed")
                task.wait(.2)
                while get("Busy") do task.wait(.05) end
            end
        end
    end, debug.traceback)
    phase("Done")
    if not ok then note("ERROR " .. tostring(err)) end
    connection:Disconnect()
    local split = {}
    for k, t in spent do table.insert(split, ("%s %.0fs"):format(k, t)) end
    table.sort(split)
    note("GOALS " .. table.concat(goals, " > "))
    note(("END kaiju %d XP %d  walked %.0f studs  stuck %d  |  %s"):format(get("Generation"), get("XP"), walked, stuck, table.concat(split, ", ")))
    player:SetAttribute("BotDone", true)
end)
return "running"
