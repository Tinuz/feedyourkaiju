-- Plays from an empty save with the normal controls only: walking, and the same pad requests
-- the HUD sends. No granted XP, credits or loot. Run in the Studio client on a fresh
-- ProgressTest name. Settings: player attributes BotUntil (XP) and BotMinutes.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local player = game.Players.LocalPlayer
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local C, P = require(shared.FeedingConfig), require(shared.Progression)
local Config, Layout = require(shared.FacilityConfig), require(shared.Layout)
local RC, Z = require(shared.RampageConfig), require(shared.Zones)
local plot = game.ReplicatedStorage.FacilityPlots:WaitForChild("Plot_" .. player:GetAttribute("Slot"))
local model = workspace.Facilities:WaitForChild(plot.Name)
local origin, remote = plot:GetAttribute("Origin"), plot.Interaction
local raid = game.ReplicatedStorage.Rampage
local begin = os.clock()
local log, spent, mode, since = {}, {}, "Walk", os.clock()
local function get(k) return plot:GetAttribute(k) end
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
local function have(k) return k == "Credits" and get("Credits") or player:GetAttribute("Cargo" .. k) or 0 end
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
    local facts = Config.facts(get, player:GetAttribute("SeenModule"))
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
    return player:GetAttribute("SeenModule") ~= true
end

-- One attack: walk to the nearest standing building or drop, claw it, leave below half health.
local round
local connection = raid.OnClientEvent:Connect(function(op, id, a, b, c, d)
    if op == "Begin" then round = {id = id, pos = RC.Start, yaw = 0, reach = RC.profile(a, b).Reach, hp = c, max = c, zone = Z[d], down = {}, drops = {}, units = {}, started = os.clock()}
    elseif round and id == round.id then
        if op == "Pose" then round.pos, round.yaw = a, b
        elseif op == "Defense" then round.units, round.hp = a, b
        elseif op == "Drop" then round.drops[a] = c
        elseif op == "Pickup" then round.drops[a] = nil
        elseif op == "Impact" then for _, h in b do if h.hp <= 0 then round.down[h.id] = true end end
        elseif op == "End" then round.result = a end
    end
end)
local function attack()
    use("Deploy", false)
    local zone = P.stats(get("XP"), get("Stage")).Category >= 2 and "Town" or "Village"
    phase("Combat")
    round = nil
    raid:FireServer("Deploy", 0, zone)
    local limit = os.clock() + 5
    while not round and os.clock() < limit do task.wait(.05) end
    if not round then note("DEPLOY FAILED") return end
    local s, swing, cool = round, 0, {0, 0, 0}
    -- Breakwater before the first Research Module: one shield grid, then the lab behind it.
    local lab
    if zone == "Town" and player:GetAttribute("SeenModule") ~= true then
        local least = math.huge
        for i, site in s.zone.Sites do
            local grid = site[1] == "Lab" and site[4] and s.zone.Sites[site[4]]
            if grid then
                local a, b = Vector3.new(grid[2], 0, grid[3]), Vector3.new(site[2], 0, site[3])
                local d = (a - s.pos).Magnitude + (b - a).Magnitude
                if d < least then lab, least = i, d end
            end
        end
    end
    local leaving = false
    while not s.result and os.clock() - s.started < 150 do
        local target, best, kind = nil, math.huge, nil
        for _, pos in s.drops do
            local d = (pos - s.pos).Magnitude
            if d * .6 < best then target, best, kind = pos, d * .6, "drop" end
        end
        for i, site in s.zone.Sites do
            local pos = Vector3.new(site[2], 0, site[3])
            local open = not site[4] or s.down[site[4]]
            local value = RC.Classes[site[1]][1] >= 60
            if not s.down[i] and open and value then
                local d = (pos - s.pos).Magnitude
                if d < best then target, best, kind = pos, d, "site" end
            end
        end
        if lab and not s.down[lab] and kind ~= "drop" then
            local site = s.zone.Sites[s.down[s.zone.Sites[lab][4]] and lab or s.zone.Sites[lab][4]]
            target, kind = Vector3.new(site[2], 0, site[3]), "site"
            -- Buildings in the way go first.
            local way, near = (target - s.pos).Unit, 20
            for i, other in s.zone.Sites do
                local to = Vector3.new(other[2], 0, other[3]) - s.pos
                if not s.down[i] and (not other[4] or s.down[other[4]]) and to.Magnitude < near and to.Unit:Dot(way) > .5 then
                    target, near = s.pos + to, to.Magnitude
                end
            end
        end
        -- Defenders close by go before buildings, like a player who wants to survive.
        local threat = kind == "drop" and 24 or 45
        for _, unit in s.units do
            local d = (unit.pos - s.pos).Magnitude
            if d < threat then target, threat, kind = unit.pos, d, "unit" end
        end
        local hunting = lab and not (s.down[lab] and next(s.drops) == nil)
        leaving = leaving or not hunting and s.hp < s.max * .42 or not target or os.clock() - s.started > (hunting and 140 or 85)
        if leaving then
            raid:FireServer("Return", s.id)
            task.wait(.3)
        else
            local to = (target - s.pos) * Vector3.new(1, 0, 1)
            local dir = to.Magnitude > .1 and to.Unit or Vector3.zAxis
            local distance, face = to.Magnitude, dir
            local move = kind ~= "drop" and distance < 9 * s.reach and Vector3.zero or dir
            -- Step out of a marked impact zone.
            for _, unit in s.units do
                if unit.state == "Aim" and (s.pos - unit.target).Magnitude < unit.radius + 1 then move = Vector3.new(-dir.Z, 0, dir.X) end
            end
            raid:FireServer("Move", s.id, move, face)
            local t = os.clock()
            if kind ~= "drop" and t > swing and RC.forward(s.yaw):Dot(dir) > .94 then
                local index = if kind == "site" and distance < 16 * s.reach and t > cool[2] then 2
                    elseif distance < 60 * s.reach and t > cool[3] then 3
                    elseif distance < 15 * s.reach then 1
                    elseif distance < 21 * s.reach and t > cool[2] then 2 else nil
                if index then
                    raid:FireServer("Attack", s.id, index)
                    swing, cool[index] = t + RC.Attacks[index].Duration + .06, t + RC.Attacks[index].Cool + .1
                end
            end
            task.wait(.06)
        end
    end
    local r = s.result
    local parts = {}
    for k, n in r and r.total or {} do if n > 0 then table.insert(parts, k .. " " .. n) end end
    note(("RAID %s %s %.0fs  %s"):format(zone, r and r.reason or "timeout", os.clock() - s.started, table.concat(parts, ", ")))
    task.wait(1)
end

task.spawn(function()
    local untilXP = player:GetAttribute("BotUntil") or 480
    local minutes = player:GetAttribute("BotMinutes") or 12
    if get("Stage") == 1 then use("Hatch", false) note("HATCH") end
    local lastTier = {}
    local ok, err = xpcall(function()
        while get("XP") < untilXP and os.clock() - begin < minutes * 60 do
            for _, def in Config.Modules do
                local tier = get("Module" .. def.Id) or 0
                if lastTier[def.Id] ~= tier then
                    if lastTier[def.Id] then note(("BUILT %s T%d  XP %d"):format(def.Id, tier, get("XP"))) end
                    lastTier[def.Id] = tier
                end
            end
            local acted = false
            if get("ReadyPlants") + get("Carried") == 0 and buy() then acted = true end
            if not acted and needsLoot() and get("ReadyPlants") + get("Carried") == 0 then attack() acted = true end
            local spec = C.machine(get("Tier"), get("Speed"), get("Storage"))
            local first = get("XP") == 0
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
    note(("END XP %d  walked %.0f studs  stuck %d  |  %s"):format(get("XP"), walked, stuck, table.concat(split, ", ")))
    player:SetAttribute("BotDone", true)
end)
return "running"
