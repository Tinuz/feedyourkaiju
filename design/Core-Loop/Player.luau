-- Plays the endless loop with the normal controls only: walking, and the same requests the HUD sends.
-- No granted XP, credits or loot. Run in the Studio client on a fresh ProgressTest name, with Fight.luau next
-- to it: tools/studio/bot.py does that. Settings: player attributes BotLaps (Titans to raise), BotMinutes, BotSkill,
-- BotUntil (growth of the first Kaiju at which it stops) and BotElements (one choice per egg, "Core,Cell,Module,Mix").
-- BotPeek: seconds it stands still after a step that a person would look at (default 0).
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
        local path = pathing:CreatePath({AgentRadius = 1.4, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 8})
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
-- The mech in front of the young Kaiju, or a form that waits: both ask for the player at the station.
local function called()
    local duel = get("Duel")
    if duel and duel < C.Duel.Hits then return "Hit" end
    local stage = get("Stage")
    if stage > 1 and stage < 4 and get("XP") >= C.limit(stage) then return "Grow" end
end
local function gather(want)
    for _ = 1, 14 do
        if get("Materials") >= want or called() then return end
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
    local facts = Config.facts(get)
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
local opened = {}
-- The strongest one that has slept enough, by id; nil when nobody can go.
local Http = game:GetService("HttpService")
local function rests(id) return (Http:JSONDecode(get("Rests") or "[]")[id] or 0) - workspace:GetServerTimeNow() > 0 end
local function fighter()
    if get("Stage") >= 3 and not rests("Current") then return "Current" end
    for _, entry in Http:JSONDecode(get("Titans") or "[]") do
        for _, titan in entry.list or {} do if not rests(titan.id) then return titan.id end end
    end
end
local function attack(who)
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
    raid:FireServer("Deploy", 0, zone, {threat = threat, fighter = who})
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
    note(("RAID %s T%d power %d %s %.0fs%s%s%s%s  $%d  %s"):format(zone, threat, power, r and r.reason or "timeout", os.clock() - s.started,
        r and r.guardian and " GUARDIAN" or "", r and r.opened and " OPENED " .. r.opened or "", s.healed and " healed " .. s.healed or "",
        s.burned and " burns " .. s.burned or "", r and r.cash + r.extraCash or 0, table.concat(parts, ", ")))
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
-- The element of this egg, chosen at the station like a player does, and the converter when it has run out.
local wishes = string.split(player:GetAttribute("BotElements") or "Core,Cell,Module,Mix", ",")
local function choose()
    if get("Raids") == 0 and get("Generation") == 1 or get("Stage") < 2 then return end
    local want = wishes[(get("Generation") - 1) % #wishes + 1]
    if get("Element") ~= want then
        use("Charge", false, want)
        note("ELEMENT " .. want .. (get("Element") == want and "" or "  REFUSED"))
        return true
    end
    if want == "Mix" or have(want) > 0 or C.limit(get("Stage")) <= get("XP") then return end
    local from = C.convert(have, want, get("ResearchConvert") or 0)
    if not from then return end
    local before = have(want)
    use("Charge", false, "Convert", want)
    task.wait(.2)
    note(("CONVERT %s to %s: %d"):format(from, want, have(want) - before))
    return true
end
local peek = player:GetAttribute("BotPeek") or 0
local function look() if peek > 0 then phase("Look") task.wait(peek) end end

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
            local call = called()
            if call == "Hit" then
                note(("MECH  XP %d"):format(get("XP")))
                go(Layout.Pads.Charge)
                phase("Mech")
                local start = os.clock()
                while called() == "Hit" and os.clock() - start < 30 do remote:FireServer("Charge", false, "Hit") task.wait(.45) end
                task.wait(.3)
                note(("KNOCK-OUT in %.1fs  $%d"):format(os.clock() - start, get("Credits")))
                look()
                continue
            elseif call == "Grow" then
                use("Charge", false, "Grow")
                task.wait(.5)
                note(("GREW UP to stage %d"):format(get("Stage")))
                look()
            end
            if Config.facts(get).Egg then
                local old = get("Generation")
                use("Hatch", false, "Next")
                task.wait(1)
                note(("TITAN %d -> %d  log %s  next egg %s, pity %d"):format(old, get("Generation"), get("Titans"), get("Look"), get("Pity")))
                if get("Generation") > old then done += 1 end
                continue
            end
            if get("Stage") ~= stage then
                stage = get("Stage")
                note(("STAGE %d  XP %d  look %s  power %d"):format(stage, get("XP"), get("Look"), get("Power")))
            end
            -- There must always be something to work on.
            local facts = Config.facts(get)
            local goal = Config.goal(facts, have, function(id) return get("Research" .. id) or 0 end)
            if not goal then note("NO GOAL") elseif goals[#goals] ~= goal.Name then table.insert(goals, goal.Name) end
            for _, def in Config.Modules do
                local tier = get("Module" .. def.Id) or 0
                if lastTier[def.Id] ~= tier then
                    if lastTier[def.Id] then note(("BUILT %s T%d  XP %d"):format(def.Id, tier, get("XP"))) end
                    lastTier[def.Id] = tier
                end
            end
            if get("Stage") > 1 and get("XP") == 0 then
                -- The young one runs to the station. Its first charge comes when it stands there.
                go(Layout.Pads.Charge)
                phase("First charge")
                local limit = os.clock() + 35
                while get("XP") == 0 and os.clock() < limit do task.wait(.05) end
                note("FIRST CHARGE  XP " .. get("XP"))
                look()
            end
            if get("Materials") == 0 then
                if buy() then continue end
                if choose() then continue end
                for _ = 1, 4 do if not research() then break end end
                local who = fighter()
                if who then attack(who) continue end
            end
            local spec = C.machine(get("Tier"), get("Speed"), get("Storage"))
            local room = spec.Input - get("Input")
            if room >= 5 then
                gather(math.min(C.ResourceLimit, room, get("Generation") == 1 and get("XP") < 100 and 4 or 99))
                if get("Materials") > 0 and not called() then use("Supply", true) end
            else
                phase("Wait")
                task.wait(.3)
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
