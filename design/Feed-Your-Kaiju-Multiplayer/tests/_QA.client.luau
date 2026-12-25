-- TEMPORARY test agent, never saved with the game: sends requests from this client and remembers what it receives.
if not game:GetService("RunService"):IsStudio() or not workspace:GetAttribute("ProgressTest") then return end
local storage = game.ReplicatedStorage
local cams, begun = {}, os.clock()
do
    local last
    local function log(what)
        local c = workspace.CurrentCamera
        local x, y = c.CFrame:ToOrientation()
        local text = ("%s %.0f/%.0f %s"):format(what, math.deg(x), math.deg(y), c.CameraType.Name)
        if text ~= last and #cams < 60 then last = text table.insert(cams, ("%.2f %s"):format(os.clock() - begun, text)) end
    end
    log("start")
    workspace.CurrentCamera:GetPropertyChangedSignal("CFrame"):Connect(function() log("set") end)
    workspace.CurrentCamera:GetPropertyChangedSignal("CameraType"):Connect(function() log("type") end)
    game.Players.LocalPlayer.CharacterAdded:Connect(function() log("character") end)
    game.Players.LocalPlayer:GetAttributeChangedSignal("Slot"):Connect(function() log("slot") end)
end
local agent = storage:WaitForChild("QAAgent", 20)
if not agent then return end
local plots, raid = storage:WaitForChild("FacilityPlots"), storage:WaitForChild("Rampage")
local heard = {}
local function note(text) heard[text] = (heard[text] or 0) + 1 end
for n = 1, 4 do
    plots:WaitForChild("Plot_" .. n):WaitForChild("Interaction").OnClientEvent:Connect(function(op, a) note(("plot%d:%s:%s"):format(n, tostring(op), type(a) == "string" and a or "")) end)
end
local shared = storage.FeedYourKaijuShared
local RC, Arena = require(shared.RampageConfig), require(shared.AttackWorlds.Arena)
local round
raid.OnClientEvent:Connect(function(op, id, a, b, c, d, _, _, species)
    note("raid:" .. op)
    if op == "Begin" then
        local arena = Arena.of(d)
        round = {id = id, pos = arena.Start, yaw = arena.Yaw, reach = RC.profile(a, b, species).Reach, hp = c, arena = arena, down = {}, first = {}, drops = {}, bag = {}, foreign = 0}
    elseif round then
        if id ~= round.id then round.foreign += 1 return end
        if op == "Pose" then round.pos, round.yaw = a, b
        elseif op == "Defense" then round.hp, round.units = b, a
        elseif op == "Drop" then round.drops[a] = c
        elseif op == "Pickup" then round.drops[a] = nil round.bag[b] = c
        elseif op == "Impact" then for _, h in b do round.first[h.id] = round.first[h.id] or h.hp if h.hp <= 0 then round.down[h.id] = true end end
        elseif op == "End" then round.result = a end
    end
end)
-- Claws the nearest standing buildings until count are down and their drops are picked up. site: only that one.
local function fight(count, site, seconds)
    local s, swing, limit = round, 0, os.clock() + (seconds or 60)
    if not s then return "no round" end
    local function downed() local n = 0 for _ in s.down do n += 1 end return n end
    while not s.result and os.clock() < limit do
        local target, best, drop = nil, math.huge, false
        for _, pos in s.drops do local d = (pos - s.pos).Magnitude if d < best then target, best, drop = pos, d, true end end
        if not target and downed() < count then
            for i, e in s.arena.Sites do
                local x, z, d = Arena.nearest(e, s.pos.X, s.pos.Z)
                if not s.down[i] and (not e.guard or s.down[e.guard]) and (not site or i == site) and d < best then target, best = Vector3.new(x, 0, z), d end
            end
        end
        if not target then break end
        local to = (target - s.pos) * Vector3.new(1, 0, 1)
        local dir = to.Magnitude > .1 and to.Unit or Vector3.zAxis
        raid:FireServer("Move", s.id, (not drop and to.Magnitude < 9 * s.reach) and Vector3.zero or dir, dir)
        if not drop and os.clock() > swing and to.Magnitude < 15 * s.reach and RC.forward(s.yaw):Dot(dir) > .94 then
            raid:FireServer("Attack", s.id, 1)
            swing = os.clock() + RC.Attacks[1].Duration + .06
        end
        task.wait(.06)
    end
    raid:FireServer("Move", s.id, Vector3.zero, Vector3.zero)
    local down, first, bag = {}, {}, {}
    for i in s.down do table.insert(down, i) end
    for i, hp in s.first do table.insert(first, i .. ":" .. math.round(hp)) end
    for k, n in s.bag do table.insert(bag, k .. n) end
    return ("round %d down {%s} first hits {%s} bag {%s} hp %d foreign %d result %s"):format(s.id, table.concat(down, ","), table.concat(first, ","), table.concat(bag, ","), s.hp, s.foreign, s.result and s.result.reason or "-")
end
-- Goes home the way a player does: first the defenders close by, then stand still and extract.
-- stay: keeps fighting and does not leave; the server can end that with the attribute QAStop.
local function escape(seconds, stay)
    local s, swing, limit = round, 0, os.clock() + seconds
    if not s then return "no round" end
    while not s.result and os.clock() < limit do
        local target, best = nil, 60
        for _, unit in s.units or {} do local d = (unit.pos - s.pos).Magnitude if d < best then target, best = unit.pos, d end end
        if target then
            local to = (target - s.pos) * Vector3.new(1, 0, 1)
            local dir = to.Magnitude > .1 and to.Unit or Vector3.zAxis
            raid:FireServer("Move", s.id, best < 9 * s.reach and Vector3.zero or dir, dir)
            if os.clock() > swing and best < 21 * s.reach and RC.forward(s.yaw):Dot(dir) > .94 then
                local index = best < 15 * s.reach and 1 or 2
                raid:FireServer("Attack", s.id, index)
                swing = os.clock() + RC.Attacks[index].Duration + .06
            end
            task.wait(.06)
        elseif stay then
            if workspace:GetAttribute("QAStop") then return "done waiting" end
            task.wait(.1)
        else
            raid:FireServer("Return", s.id)
            task.wait(.2)
        end
    end
    return s.result and s.result.reason or "still there"
end
local problems = {}
game:GetService("LogService").MessageOut:Connect(function(text, kind)
    if kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning then problems[text:sub(1, 400)] = (problems[text:sub(1, 400)] or 0) + 1 end
end)
-- Flies the camera around while every moment of the island is started, and checks what is drawn.
local function drawn(seconds)
    local client = script.Parent
    local island = require(client.Island)()
    local ctx, due, cast = island.ctx, island.due, island.cast
    local folder = ctx.folder
    local World = require(client.Island.World)
    local camera = workspace.CurrentCamera
    local begun, seen, most, bad, worst = os.clock(), {}, 0, {}, 0
    local spots = {ctx.origin * Vector3.new(0, 14, 60), ctx.origin * Vector3.new(50, 9, 100), Vector3.new(0, 30, 0), Vector3.new(0, 420, 10), ctx.origin * Vector3.new(-60, 18, -40)}
    local first = #folder:GetDescendants()
    while os.clock() - begun < seconds do
        local u = os.clock() - begun
        local at = spots[1 + math.floor(u / seconds * #spots * 2) % #spots]
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = CFrame.new(at) * CFrame.Angles(0, u * 1.3, 0) * CFrame.Angles(math.sin(u) * .4 - .1, 0, 0)
        for k in due do if due[k] ~= math.huge and (k ~= "Crater" or u > seconds * .7) and (k ~= "Drone" or seen.skiff) then due[k] = math.min(due[k], ctx.t + 1) end end
        if ctx.sailor then
            local p = ctx.sailor
            seen.closest = math.min(seen.closest or math.huge, (p * Vector3.new(1, 0, 1)).Magnitude)
            if ctx.skiff.Transparency < 1 then seen.shown = true end
        end
        if cast.flying() then seen.drone = true end
        if cast.sailing() then seen.skiff = true end
        if cast.gliding() then seen.gulls = true end
        if ctx.pulse > 0 then seen.crater = true end
        game:GetService("RunService").Heartbeat:Wait()
        most = math.max(most, #folder:GetDescendants())
        for _, d in folder:GetDescendants() do
            if d:IsA("BasePart") then
                local p, s = d.Position, d.Size
                if p ~= p or s ~= s or p.Magnitude > 4000 then bad[d.Name] = true end
            end
        end
        -- Every far group keeps its own direction and stays behind the islands in front of it.
        for _, g in ctx.refs.far do
            for _, e in g.parts do
                local d = (e.part.Position - camera.CFrame.Position).Magnitude
                worst = math.max(worst, d)
            end
        end
    end
    local names, wrong = {}, {}
    for k, x in seen do table.insert(names, type(x) == "number" and k .. " " .. math.round(x) or k) end
    camera.CameraType = Enum.CameraType.Custom
    for k in bad do table.insert(wrong, k) end
    table.sort(names)
    return ("moments {%s} parts %d, most %d, now %d | wrong {%s} | farthest far part %.0f | level %d"):format(table.concat(names, ","), first, most, #folder:GetDescendants(), table.concat(wrong, ","), worst, ctx.level)
end
-- What this player sees, measured from the own island, so four turned islands must give the same numbers.
local function own() return plots["Plot_" .. game.Players.LocalPlayer:GetAttribute("Slot")] end
local function sample()
    local origin = own():GetAttribute("Origin")
    local camera = workspace.CurrentCamera
    local at = origin:PointToObjectSpace(camera.CFrame.Position)
    local look = origin:VectorToObjectSpace(camera.CFrame.LookVector)
    local out = {eye = at, look = look, kind = camera.CameraType.Name}
    local target = workspace.Terrain:FindFirstChild("GuideTarget")
    local board = game.Players.LocalPlayer.PlayerGui:FindFirstChild("GuideMarker")
    if target and board and board.Enabled then out.goal = origin:PointToObjectSpace(target.WorldPosition) * Vector3.new(1, 0, 1) end
    local first, count = nil, 0
    for _, p in workspace.Guide:GetChildren() do
        if p.Transparency < 1 then count += 1 if p.Transparency < .11 and not first then first = p end end
    end
    out.arrows = count / 2
    if first then out.arrow = origin:PointToObjectSpace(first.Position) end
    local root = game.Players.LocalPlayer.Character.HumanoidRootPart
    out.body = origin:PointToObjectSpace(root.Position)
    out.offset = game.Players.LocalPlayer.Character.Humanoid.CameraOffset
    return out
end
local trace = {}
task.spawn(function()
    while not game.Players.LocalPlayer:GetAttribute("Slot") do task.wait() end
    local state = own()
    state:GetAttributeChangedSignal("Stage"):Connect(function()
        if state:GetAttribute("Stage") ~= 2 then return end
        for i = 0, 9 do task.delay(i, function() trace[i + 1] = sample() end) end
    end)
end)
-- Which form stands on each island on this screen, and how big it is.
local prints = {}
for _, form in storage:WaitForChild("VoltideForms"):GetChildren() do
    local ids = {}
    for _, d in form:GetDescendants() do if d:IsA("MeshPart") then table.insert(ids, d.Name .. d.MeshId) elseif d:IsA("BasePart") then table.insert(ids, d.Name) end end
    table.sort(ids)
    prints[table.concat(ids, "|")] = form.Name
end
local function forms()
    local found = {}
    for _, m in workspace.Kaiju:GetChildren() do
        if m:IsA("Model") and m.Name == "Voltide" then
            local ids = {}
            for _, d in m:GetDescendants() do if d:IsA("MeshPart") then table.insert(ids, d.Name .. d.MeshId) elseif d:IsA("BasePart") then table.insert(ids, d.Name) end end
            table.sort(ids)
            local slot, best = 0, math.huge
            for n = 1, 4 do
                local d = (m:GetPivot().Position - plots["Plot_" .. n]:GetAttribute("Origin").Position).Magnitude
                if d < best then slot, best = n, d end
            end
            table.insert(found, {slot = slot, form = prints[table.concat(ids, "|")] or "?", scale = m:GetScale(), tall = m:GetExtentsSize().Y, away = best})
        end
    end
    return found
end
-- The colours on this screen: the Kaiju at home and the Titan on guard of every island.
local function looks()
    local list = {}
    for _, root in {workspace.Kaiju, workspace.Titans} do
        for _, m in root:GetChildren() do
            if not m:IsA("Model") or not m:GetAttribute("Look") then continue end
            local slot, best = 0, math.huge
            for n = 1, 4 do
                local d = (m:GetPivot().Position - plots["Plot_" .. n]:GetAttribute("Origin").Position).Magnitude
                if d < best then slot, best = n, d end
            end
            local key = slot .. (root.Name == "Titans" and " guard " or " home ")
            list[key] = (list[key] and "double " or "") .. m:GetAttribute("Look")
        end
    end
    local out = {}
    for k, look in list do table.insert(out, k .. look) end
    table.sort(out)
    return table.concat(out, ", ")
end
agent.OnClientInvoke = function(op, ...)
    if op == "sample" then return sample() end
    if op == "cams" then return table.concat(cams, " | ") end
    if op == "trace" then return trace end
    if op == "forms" then return forms() end
    if op == "drawn" then return drawn(...) end
    if op == "looks" then return looks() end
    if op == "sees" then
        local slot, key = ...
        local value = plots["Plot_" .. slot]:GetAttribute(key)
        if value == nil and slot == game.Players.LocalPlayer:GetAttribute("Slot") then value = game.Players.LocalPlayer.PlayerGui.FacilityState:GetAttribute(key) end
        return tostring(value)
    end
    if op == "camera" then
        local cam = workspace.CurrentCamera
        return ("camera %s subject %s fov %.0f mouse %s"):format(cam.CameraType.Name, tostring(cam.CameraSubject), cam.FieldOfView, game:GetService("UserInputService").MouseBehavior.Name)
    end
    if op == "problems" then local out = {} for k, n in problems do table.insert(out, n .. "x " .. k) end return table.concat(out, "\n") end
    if op == "fire" then
        local slot = ...
        plots["Plot_" .. slot].Interaction:FireServer(select(2, ...))
    elseif op == "raid" then
        local what = ...
        if what == "Deploy" then raid:FireServer("Deploy", 0, (select(2, ...)), (select(3, ...)))
        elseif what == "Old" then raid:FireServer(select(2, ...))
        else raid:FireServer(what, round and round.id or 0, select(2, ...)) end
    elseif op == "fight" then return fight(...)
    elseif op == "escape" then return escape(...)
    elseif op == "round" then
        if not round then return "no round" end
        local total = {}
        for k, n in round.result and round.result.total or {} do if n > 0 then table.insert(total, k .. n) end end
        table.sort(total)
        return ("round %d hp %d result %s total {%s} foreign %d"):format(round.id, round.hp, round.result and round.result.reason or "-", table.concat(total, ","), round.foreign)
    elseif op == "leave" then
        task.delay(.1, function() game:GetService("StudioTestService"):LeaveTest() end)
    elseif op == "bot" then
        local player = game.Players.LocalPlayer
        local xp, minutes = ...
        player:SetAttribute("BotUntil", xp)
        player:SetAttribute("BotMinutes", minutes)
        player:SetAttribute("BotDone", nil)
        local copy = script.Parent._Player:Clone()
        copy.Parent = script.Parent
        require(copy)
    elseif op == "botlog" then
        local player = game.Players.LocalPlayer
        return tostring(player:GetAttribute("BotDone")) .. "\n" .. tostring(player:GetAttribute("BotLog"))
    elseif op == "count" then
        local list = {}
        for _, c in workspace:GetChildren() do
            if c.Name ~= "Terrain" and c.Name ~= "Camera" and not game.Players:FindFirstChild(c.Name) then table.insert(list, c.Name .. " " .. #c:GetDescendants()) end
        end
        table.sort(list)
        local audio = 0
        for _, root in {workspace, game:GetService("SoundService"), game.Players.LocalPlayer.PlayerGui, storage} do for _, d in root:GetDescendants() do if d:IsA("AudioPlayer") or d:IsA("Sound") then audio += 1 end end end
        local plotsParts = {}
        for _, m in workspace.Facilities:GetChildren() do table.insert(plotsParts, m.Name .. ":" .. #m:GetDescendants()) end
        table.sort(plotsParts)
        return ("%s | %s | sounds %d | gui %d | lua %.1f MB"):format(table.concat(list, "  "), table.concat(plotsParts, " "), audio, #game.Players.LocalPlayer.PlayerGui:GetDescendants(), gcinfo() / 1024)
    elseif op == "heard" then
        local list = {}
        for k, n in heard do table.insert(list, k .. " x" .. n) end
        table.sort(list)
        heard = {}
        return table.concat(list, "  ")
    elseif op == "look" then
        local player = game.Players.LocalPlayer
        local out = {}
        for _, c in workspace:GetChildren() do if c.Name ~= "Terrain" and c.Name ~= "Camera" then table.insert(out, c.Name) end end
        table.sort(out)
        local kaiju, near = 0, {}
        if workspace:FindFirstChild("Kaiju") then
            for _, m in workspace.Kaiju:GetChildren() do
                if m:IsA("Model") then
                    kaiju += 1
                    for n = 1, 4 do
                        local at = plots["Plot_" .. n]:GetAttribute("Origin").Position
                        if (m:GetPivot().Position - at).Magnitude < 130 then table.insert(near, n) end
                    end
                end
            end
        end
        table.sort(near)
        local seen = {}
        for n = 1, 4 do
            local s = plots["Plot_" .. n]
            local keys = 0
            for k in s:GetAttributes() do keys += 1 end
            table.insert(seen, ("%d:%s/st%s/xp%s/%dkeys"):format(n, tostring(s:GetAttribute("OwnerId")), tostring(s:GetAttribute("Stage")), tostring(s:GetAttribute("XP")), keys))
        end
        table.insert(out, "| kaiju " .. kaiju .. " at plots " .. table.concat(near, ",") .. " | sees " .. table.concat(seen, " "))
        local gui = {}
        for _, g in player.PlayerGui:GetChildren() do if g:IsA("ScreenGui") then table.insert(gui, g.Name .. (g.Enabled and "+" or "-")) end end
        local attrs = {}
        local own = player.PlayerGui:FindFirstChild("FacilityState")
        if own then for k, v in own:GetAttributes() do table.insert(attrs, k .. "=" .. tostring(v)) end end
        table.sort(attrs)
        local cam = workspace.CurrentCamera
        return ("%s round %s cam %s\n  world: %s\n  gui: %s\n  private: %s"):format(player.Name, tostring(round and round.id), tostring(cam.CameraType), table.concat(out, " "), table.concat(gui, " "), table.concat(attrs, " "))
    end
end
