-- TEMPORARY scenes for the four-client tests.
local v = Vector3.new
local Scenes = {}
local four = {"Player1", "Player2", "Player3", "Player4"}
local function home(q, ...)
    local names, busy, how = {...}, 0, {}
    for _, name in names do
        busy += 1
        task.spawn(function() how[name] = q.escape(name, 70) busy -= 1 end)
    end
    q.wait(75, function() return busy == 0 end)
    task.wait(.6)
    local all = true
    for _, name in names do q.say(name .. " " .. tostring(how[name])) if game.Players[name]:GetAttribute("Deployed") then all = false end end
    return all
end

-- The station charges by itself. This waits until everything that was on its way has arrived.
local function quiet(q)
    local last, since = nil, os.clock()
    return q.wait(60, function()
        local now = {}
        for _, p in game.Players:GetPlayers() do table.insert(now, q.Profile.active[p] and q.session(p.Name) or "") end
        local text = table.concat(now, "\n")
        if text ~= last then last, since = text, os.clock() end
        task.wait(.2)
        return os.clock() - since > 3
    end)
end
-- After an attack a Kaiju rests. These tests are not about waiting.
local function rested(q, ...)
    for _, name in {...} do table.clear(q.Profile.active[game.Players[name]].rest) end
end
-- The young one beats its training mech and grows up at the station.
local function grown(q, name)
    local s = q.Profile.active[game.Players[name]]
    q.at(name, "Charge")
    for _ = 1, 14 do
        if s.fought then break end
        q.fire(name, nil, "Charge", false, "Hit")
        task.wait(.3)
    end
    q.expect(s.fought == true, name .. " knocked the training mech out")
    task.wait(1.5)
    q.fire(name, nil, "Charge", false, "Grow")
    return q.wait(10, function() return s.stage == 3 end)
end
-- Picks plants and loads the press.
local function harvest(q, name)
    for i = 1, 4 do q.at(name, q.Layout.Crops[i] - v(0, 2, 0)) task.wait(.5) end
    q.use(name, "Supply", true)
end

function Scenes.bots(q)
    q.say("\n" .. q.dump())
    for _, name in four do q.bot(name, 720, 11) end
    local limit = os.clock() + 12 * 60
    local all = {}
    while os.clock() < limit do
        task.wait(20)
        local n = 0
        for _, name in four do
            local log = q.botlog(name)
            all[name] = log
            if log:sub(1, 4) == "true" then n += 1 end
        end
        if n == 4 then break end
    end
    for _, name in four do q.say(name .. " " .. tostring(all[name])) end
    q.say("\n" .. q.dump())
    for _, name in four do q.say(name .. " heard " .. q.heard(name)) end
end

function Scenes.mixed(q)
    local function all() local t = {} for _, name in four do t[name] = q.session(name) end return t end
    local function same(a, b, but) for _, name in four do if name ~= but and a[name] ~= b[name] then return false, name .. "\n   " .. a[name] .. "\n   " .. b[name] end end return true, "" end
    q.say("\n" .. q.dump())
    -- Spawns
    local slots = {}
    for _, name in four do
        local player = game.Players[name]
        local place = q.Plots.of(player)
        local root = player.Character.HumanoidRootPart
        local at = place.point(root.Position)
        local look = place.origin:VectorToObjectSpace(root.CFrame.LookVector)
        local egg = q.entry(place).LookVector
        q.expect(not slots[place.slot] and math.abs(at.X) < 60 and math.abs(at.Z) < 90 and look:Dot(egg) > .8, ("%s spawns on own slot %d at %d,%d facing as designed (%.2f)"):format(name, place.slot, at.X, at.Z, look:Dot(egg)))
        slots[place.slot] = true
        q.say(q.look(name))
    end
    -- Wrong owner
    local one, two = q.Plots.of(game.Players.Player1).slot, q.Plots.of(game.Players.Player2).slot
    q.expect(quiet(q), "every rack is empty and nothing moves any more")
    local before = all()
    q.say("before foreign actions:\n   " .. table.concat({before.Player1, before.Player2, before.Player3, before.Player4}, "\n   "))
    local function crops(slot) local n = 0 for _ in q.Plots.slots[slot].place.cropsFolder:GetChildren() do n += 1 end return n end
    local ripe = crops(two)
    for i = 1, 3 do q.at("Player1", q.Layout.Crops[i] - v(0, 2, 0), two) task.wait(.8) end
    q.expect(ripe > 0 and crops(two) == ripe, ("harvest: %d plants of the neighbour stay"):format(ripe))
    for _, slot in {two, one} do
        for _, call in {{"Supply", true}, {"Charge", false, "Hit"}, {"Charge", false, "Grow"}, {"Charge", false, "Core"}, {"Charge", false, "Convert", "Cell"}, {"Console", false, "Storage", 1}, {"Console", false, "Speed", 1}, {"Upgrade", false, "Processor", 1}, {"Upgrade", false, "Field", 1}, {"Hatch", false}, {"Deploy", false}} do
            q.at("Player1", call[1], two)
            q.fire("Player1", slot, table.unpack(call))
            -- The one with a full purse tries to buy at the neighbour as well.
            q.at("Player4", call[1], two)
            q.fire("Player4", slot, table.unpack(call))
        end
    end
    local after = all()
    local ok, what = same(before, after)
    q.expect(ok, "nothing changed for anyone by acting on a foreign base " .. what)
    for _, name in {"Player1", "Player4"} do q.at(name, "Hatch") end
    -- Charging together: Player3 grows into an Adult, Player1 brings plants to the press.
    for _, name in four do q.heard(name) end
    before = all()
    local xp1 = q.Profile.active[game.Players.Player1].xp
    task.spawn(harvest, q, "Player1")
    grown(q, "Player3")
    q.expect(q.wait(20, function() return q.Profile.active[game.Players.Player1].xp > xp1 end), "the plants of Player1 charged the own Kaiju")
    quiet(q)
    after = all()
    q.say("after charging:\n   " .. after.Player1 .. "\n   " .. after.Player3)
    q.expect(q.Profile.active[game.Players.Player3].stage == 3, "Player3 grew into an Adult")
    q.expect(before.Player2 == after.Player2 and before.Player4 == after.Player4, "the other two kept their own state")
    for _, name in four do q.say(name .. " heard " .. q.heard(name)) end
    for _, name in four do q.say(q.look(name)) end

    -- Main scene: A and B attack the same village, C charges, D buys.
    before = all()
    q.at("Player1", "Deploy") q.at("Player2", "Deploy")
    task.spawn(q.raid, "Player1", "Deploy", "Village")
    q.raid("Player2", "Deploy", "Village")
    task.wait(1)
    q.expect(game.Players.Player1:GetAttribute("Deployed") and game.Players.Player2:GetAttribute("Deployed"), "A and B are both on attack")
    q.expect(not game.Players.Player3:GetAttribute("Deployed") and not game.Players.Player4:GetAttribute("Deployed"), "C and D are not")
    q.say("rounds " .. q.round("Player1") .. " | " .. q.round("Player2"))
    q.say(q.look("Player1"))
    q.say(q.look("Player3"))
    local arena = require(game.ReplicatedStorage.FeedYourKaijuShared.AttackWorlds.Arena).of("Village")
    local start = arena.Start
    local nearest, least = 1, math.huge
    for i, s in arena.Sites do local d = (v(s.x, 0, s.z) - start).Magnitude if d < least and s.class == "House" then nearest, least = i, d end end
    local fought
    task.spawn(function() fought = q.fight("Player1", 1, nearest, 25) end)
    -- Meanwhile C charges and D buys.
    local d = q.Profile.active[game.Players.Player4]
    local tier, scrap = d.tier, d.cargo.Scrap
    q.use("Player4", "Upgrade", false, "Processor", tier)
    q.expect(d.tier == tier + 1 and d.cargo.Scrap < scrap, "D bought the next processor: " .. q.session("Player4"))
    -- C picks plants and loads his own press, while A and B are fighting.
    local c = q.Profile.active[game.Players.Player3]
    local xp, credits = c.xp, c.balance
    q.heard("Player3") q.heard("Player4")
    harvest(q, "Player3")
    q.say("C harvested: " .. q.session("Player3"))
    q.wait(20, function() return c.xp > xp end)
    local both = game.Players.Player1:GetAttribute("Deployed") == true and game.Players.Player2:GetAttribute("Deployed") == true
    q.expect(both and c.xp > xp and c.balance == credits, ("C charged during both attacks: XP %d to %d, and that gives no money: %d to %d"):format(xp, c.xp, credits, c.balance))
    q.say("C heard " .. q.heard("Player3"))
    q.say("D heard " .. q.heard("Player4"))
    q.wait(30, function() return fought end)
    q.say("A " .. tostring(fought) .. " (site " .. nearest .. ")")
    local second = q.fight("Player2", 1, nearest, 25)
    q.say("B, same building afterwards: " .. second)
    -- A keeps a few more drops, goes home, B plays on.
    q.say("A " .. q.fight("Player1", 5, nil, 45))
    local mid = all()
    q.expect(mid.Player1:match("cargo (.-) mat") == before.Player1:match("cargo (.-) mat"), "A's balance does not change during the attack")
    q.expect(home(q, "Player1"), "A is back home")
    q.say("A back: " .. q.round("Player1"))
    q.say("   before " .. before.Player1 .. "\n   after  " .. q.session("Player1"))
    q.expect(game.Players.Player2:GetAttribute("Deployed") == true, "B is still fighting")
    local old = q.session("Player1")
    local id, theirs = tonumber(q.round("Player1"):match("round (%d+)")), tonumber(q.round("Player2"):match("round (%d+)"))
    q.say("round of A " .. id .. ", round of B " .. theirs)
    -- Old messages of the finished round, and messages about the round of B.
    for _ = 1, 3 do
        for _, n in {id, theirs} do
            q.raid("Player1", "Old", "Return", n)
            q.raid("Player1", "Old", "Attack", n, 1)
            q.raid("Player1", "Old", "Move", n, Vector3.xAxis, Vector3.xAxis)
        end
        task.wait(.2)
    end
    task.wait(5)
    q.expect(game.Players.Player2:GetAttribute("Deployed") == true and q.session("Player1") == old, "old and foreign round messages do nothing")
    q.say("B " .. q.fight("Player2", 6, nil, 40))
    before.Player2 = q.session("Player2")
    q.expect(home(q, "Player2"), "B is back home")
    q.say("B back: " .. q.round("Player2") .. "\n   before " .. before.Player2 .. "\n   after  " .. q.session("Player2"))
    for _, name in four do q.say(q.look(name)) end

    -- Whoever just fought rests first.
    for _, name in {"Player1", "Player2"} do q.at(name, "Deploy") q.raid(name, "Deploy", "Village") end
    task.wait(1)
    q.expect(not game.Players.Player1:GetAttribute("Deployed") and not game.Players.Player2:GetAttribute("Deployed"), "A and B cannot attack again: their Kaiju rest")
    rested(q, "Player1", "Player2")
    -- Four attacks at once.
    task.wait(1)
    for _, name in four do q.at(name, "Deploy") end
    for _, name in four do task.spawn(q.raid, name, "Deploy", "Village") end
    task.wait(1.5)
    local n = 0
    for _, name in four do if game.Players[name]:GetAttribute("Deployed") then n += 1 end end
    q.expect(n == 4, n .. " of four attacks started together")
    q.raid("Player3", "Deploy", "Village")
    local ids = {}
    for _, name in four do table.insert(ids, q.round(name)) end
    q.say(table.concat(ids, " | "))
    local results, left = {}, 4
    for i, name in four do task.spawn(function() results[name] = q.fight(name, i + 2, nil, 45) left -= 1 end) end
    q.wait(60, function() return left == 0 end)
    for _, name in four do q.say(name .. " " .. tostring(results[name])) end
    before = all()
    -- One loses (he stands still until the defenders win), one leaves the game, two play on.
    q.leave("Player2")
    q.wait(15, function() return not game.Players:FindFirstChild("Player2") end)
    local fights = 0
    for _, name in {"Player3", "Player4"} do task.spawn(function() results[name] = q.escape(name, 150, true) fights += 1 end) end
    q.wait(120, function() return not game.Players.Player1:GetAttribute("Deployed") end)
    task.wait(1)
    q.say("Player1 " .. q.round("Player1") .. "\n   before " .. before.Player1 .. "\n   after  " .. q.session("Player1"))
    q.expect(not game.Players:FindFirstChild("Player2"), "Player2 left")
    q.expect(q.Plots.slots[two].place == nil and q.Plots.slots[two].wild.Parent ~= nil, "the island of the one who left is wild again")
    q.expect(not game.Players.Player1:GetAttribute("Deployed"), "Player1 lost: the defenders beat his Kaiju")
    q.say("still fighting: Player3 " .. tostring(game.Players.Player3:GetAttribute("Deployed")) .. " " .. q.round("Player3") .. ", Player4 " .. tostring(game.Players.Player4:GetAttribute("Deployed")) .. " " .. q.round("Player4"))
    q.expect(game.Players.Player3:GetAttribute("Deployed") or game.Players.Player4:GetAttribute("Deployed"), "others play on after that")
    q.say("Player2 before leaving " .. before.Player2)
    workspace:SetAttribute("QAStop", true)
    q.wait(40, function() return fights == 2 end)
    q.expect(home(q, "Player3", "Player4"), "the two who played on come home by themselves")
    task.wait(8)
    q.say("Player3 " .. q.round("Player3") .. "\n   before " .. before.Player3 .. "\n   after  " .. q.session("Player3"))
    q.say("Player4 " .. q.round("Player4") .. "\n   before " .. before.Player4 .. "\n   after  " .. q.session("Player4"))
    q.expect(game.Players.Player1.Character.Humanoid.Health > 0, "Player1 respawned: " .. tostring(q.Plots.of(game.Players.Player1).point(game.Players.Player1.Character:GetPivot().Position)))
    q.say("\n" .. q.dump())
end

-- Somebody leaves while producing, while loading and while attacking; somebody else gets the same island.
function Scenes.reuse(q)
    local Players = game.Players
    local Service = game:GetService("StudioTestService")
    local function newcomer(known)
        local found
        q.wait(60, function()
            for _, p in Players:GetPlayers() do if not known[p.Name] and q.Profile.active[p] and p.Character then found = p return true end end
        end)
        return found
    end
    local function present() local t = {} for _, p in Players:GetPlayers() do t[p.Name] = true end return t end
    local function wild(n) local s = q.Plots.slots[n]
        local keys = {}
        for k in s.state:GetAttributes() do table.insert(keys, k) end
        table.sort(keys)
        return s.place == nil and s.wild.Parent ~= nil and workspace.Facilities:FindFirstChild("Plot_" .. n) == nil and #keys == 4, table.concat(keys, ",") end

    -- 1. Producing
    local slot = q.Plots.of(Players.Player1).slot
    q.use("Player1", "Supply", true)
    q.say("producing: " .. q.session("Player1") .. " job " .. tostring(q.Profile.active[Players.Player1].job ~= nil))
    q.expect(q.Profile.active[Players.Player1].job ~= nil, "the machine is running")
    local occupancy = q.Plots.slots[slot].place.id
    q.leave("Player1")
    q.wait(15, function() return not Players:FindFirstChild("Player1") end)
    task.wait(.2)
    local ok, keys = wild(slot)
    q.expect(ok, "producing: island is wild again (" .. keys .. ")")
    local known = present()
    Service:AddPlayers(1)
    local p = newcomer(known)
    q.say("newcomer " .. tostring(p and p.Name) .. " " .. tostring(p and p.UserId))
    q.expect(p and q.Plots.of(p).slot == slot and q.Plots.of(p).id ~= occupancy, "gets the same island as a new stay")
    task.wait(8)
    q.say(q.session(p.Name))
    local s = q.Profile.active[p]
    q.expect(#s.stock == 0 and #s.input == 0 and s.job == nil and #s.materials == 0 and #q.Plots.of(p).stockFolder:GetChildren() == 0, "nothing of the old production arrives")
    q.say(q.look(p.Name))

    -- 2. Attacking
    slot = q.Plots.of(Players.Player2).slot
    q.raid("Player2", "Deploy", "Village")
    task.wait(1)
    q.say("attacking: " .. q.fight("Player2", 3, nil, 30) .. "\n   " .. q.session("Player2"))
    q.leave("Player2")
    q.wait(15, function() return not Players:FindFirstChild("Player2") end)
    task.wait(.2)
    ok, keys = wild(slot)
    q.expect(ok, "attacking: island is wild again (" .. keys .. ")")
    known = present()
    Service:AddPlayers(1)
    p = newcomer(known)
    q.say("newcomer " .. tostring(p and p.Name) .. " " .. tostring(p and p.UserId))
    task.wait(5)
    q.expect(p and q.Plots.of(p).slot == slot and not p:GetAttribute("Deployed") and p.Character.HumanoidRootPart.Anchored == false, "gets the same island, is not in an attack")
    q.say(q.session(p.Name) .. "\n" .. q.heard(p.Name))

    -- 3. Loading
    slot = q.Plots.of(Players.Player3).slot
    q.leave("Player3")
    q.wait(15, function() return not Players:FindFirstChild("Player3") end)
    task.wait(1)
    local story = {}
    local c1 = Players.PlayerAdded:Connect(function(x) story[1] = x.Name story[4] = tostring(x.UserId) x:Kick("left while loading") end)
    local c2 = Players.PlayerRemoving:Connect(function(x) story[2] = "session at leaving: " .. tostring(q.Profile.active[x] ~= nil) story[3] = "slot held: " .. tostring(q.Plots.of(x) ~= nil) end)
    Service:AddPlayers(1)
    q.wait(60, function() return story[2] end)
    c1:Disconnect() c2:Disconnect()
    task.wait(4)
    ok, keys = wild(slot)
    q.say("loading: " .. table.concat(story, " | "))
    q.expect(story[2] ~= nil and ok, "loading: island is free and wild (" .. keys .. ")")
    known = present()
    Service:AddPlayers(1)
    p = newcomer(known)
    q.expect(p and q.Plots.of(p).slot == slot, "the next one gets it: " .. tostring(p and p.Name) .. " " .. tostring(p and p.UserId))
    task.wait(3)
    q.say("\n" .. q.dump())
end

-- Respawn, a save that cannot be read, a fifth player, and closing the server with four players.
function Scenes.storage(q)
    local Players = game.Players
    local Service = game:GetService("StudioTestService")
    local old, place = q.session("Player1"), q.Plots.of(Players.Player1)
    Players.Player1.Character.Humanoid.Health = 0
    task.wait(Players.RespawnTime + 3)
    local at = place.point(Players.Player1.Character:GetPivot().Position)
    q.expect(q.Plots.of(Players.Player1) == place and not place.closed and q.session("Player1") == old, "respawn: same island, same stay, same state")
    q.expect(math.abs(at.X) < 60 and math.abs(at.Z) < 90, ("respawn at %d,%d of the own island"):format(at.X, at.Z))
    local stack = Players.Player1.Character:FindFirstChild("ResourceStack")
    q.say("carried plants after respawn " .. tostring(stack and #stack:GetChildren()))
    -- A fifth client while all four islands are taken.
    local reason
    local c = Players.PlayerAdded:Connect(function(x) x.AncestryChanged:Connect(function() reason = reason or "gone" end) end)
    local before = q.dump()
    Service:AddPlayers(1)
    q.wait(40, function() return reason end)
    c:Disconnect()
    task.wait(1)
    q.expect(reason ~= nil and #Players:GetPlayers() == 4 and q.dump() == before, "a fifth client is refused and changes nothing")
    q.say("\n" .. q.dump())
    -- The same save on another island: Player1 and Player2 leave, the save of Player2 comes back first.
    local store = game:GetService("DataStoreService"):GetDataStore(q.Profile.namespace)
    local http = game:GetService("HttpService")
    local function values(text) return text:gsub("slot %d+ occ %d+ ", "") end
    local was = values(q.session("Player2"))
    local slot2 = q.Plots.of(Players.Player2).slot
    q.leave("Player1") q.leave("Player2")
    q.wait(15, function() return #Players:GetPlayers() == 2 and q.active() == 2 end)
    task.wait(1)
    -- Every Kaiju belongs to one player: the save of somebody else does not open.
    local theirs = store:GetAsync("User_-2")
    q.expect(not pcall(q.Profile.normalize, theirs, -6), "a save with the Kaiju of somebody else is refused")
    theirs.kaiju.owner = -6
    for _, titan in theirs.titans or {} do titan.owner = -6 end
    store:SetAsync("User_-6", theirs)
    Service:AddPlayers(1)
    q.wait(60, function() local p = Players:FindFirstChild("Player6") return p and q.Profile.active[p] and p.Character end)
    task.wait(1)
    q.say("Player2 had " .. was .. "\n   on another island " .. q.session("Player6"))
    q.expect(values(q.session("Player6")) == was and q.Plots.of(Players.Player6).slot ~= slot2, "the save opens unchanged on another island")

    -- A save that cannot be read.
    local odd = {version = q.Profile.Version + 1, xp = 5, keep = "me"}
    store:SetAsync("User_-7", odd)
    local seen
    c = Players.PlayerRemoving:Connect(function(x) if x.Name == "Player7" then seen = true end end)
    Service:AddPlayers(1)
    q.wait(60, function() return seen end)
    c:Disconnect()
    task.wait(1)
    q.expect(http:JSONEncode((store:GetAsync("User_-7"))) == http:JSONEncode(odd), "failed load: the stored data is untouched")
    q.expect(seen and q.Plots.slots[slot2].place == nil and q.Plots.slots[slot2].wild.Parent ~= nil and q.Plots.slots[slot2].state:GetAttribute("OwnerId") == 0, "failed load: the player is sent away and the island is free")

    -- Leaving while the save is still on its way. The load is slowed down here, in the test only.
    local real = q.Profile.open
    local record = {version = 3, species = "Voltide", xp = 640, stage = 3, field = 2, tier = 2, credits = 77, speed = true, storage = true, cargo = {Scrap = 7}, materials = {"Organic"}, input = {"Organic"}, stock = {"Raw"}, bag = {"Raw"}}
    store:SetAsync("User_-8", record)
    local story = {}
    q.Profile.open = function(player, ...)
        local s, err = real(player, ...)
        if player.Name == "Player8" then
            table.insert(story, "loaded, lease taken")
            task.wait(6)
            table.insert(story, "handed over with the player " .. (player.Parent and "present" or "gone"))
        end
        return s, err
    end
    c = Players.PlayerAdded:Connect(function(x) if x.Name == "Player8" then task.wait(2) table.insert(story, "leaves, session " .. tostring(q.Profile.active[x] ~= nil) .. ", island held " .. tostring(q.Plots.of(x) ~= nil)) x:Kick("left while loading") end end)
    Service:AddPlayers(1)
    q.wait(60, function() return #story >= 2 and not Players:FindFirstChild("Player8") end)
    task.wait(.1)
    q.expect(#story == 2, "the load is still on its way")
    q.expect(q.Plots.slots[slot2].place == nil and q.Plots.slots[slot2].state:GetAttribute("OwnerId") == 0, "leaving while loading frees the island at once")
    Service:AddPlayers(1)
    q.wait(60, function() local p = Players:FindFirstChild("Player9") return p and q.Profile.active[p] and p.Character end)
    q.wait(20, function() return #story >= 3 end)
    task.wait(3)
    c:Disconnect()
    q.Profile.open = real
    q.say("loading: " .. table.concat(story, " | "))
    local now = store:GetAsync("User_-8")
    q.say("saved after leaving: " .. http:JSONEncode(now))
    q.expect(now.owner == nil and now.expires == 0 and now.xp == 640 and now.credits == 77 and now.cargo.Scrap == 7 and #now.materials == 1 and #now.input == 1 and #now.stock == 2 and now.bag == nil, "leaving while loading loses nothing and gives the lease back")
    q.expect(q.Plots.of(Players.Player9).slot == slot2 and #q.Profile.active[Players.Player9].stock == 0 and q.Profile.active[Players.Player9].xp == 0, "the next owner of that island is not touched by the late load: " .. q.session("Player9"))
    q.expect(#Players:GetPlayers() == 4, "four players again")

    -- Two of the four are on attack when the server closes.
    q.raid("Player3", "Deploy", "Village") q.raid("Player4", "Deploy", "Village")
    task.wait(1)
    q.say(q.fight("Player4", 2, nil, 20))
    q.say("at closing:\n" .. q.dump())
end
-- Walking routes between the pads, on an island of every stage. Radius 1 is what the arrows of the game use.
function Scenes.paths(q)
    local service = game:GetService("PathfindingService")
    local pads = q.Layout.Pads
    local crop = q.Layout.Crops[2]
    -- {name, from, to, the stage from which both ends are open}
    local routes = {{"spawn>supply", q.Layout.Spawn.Position, pads.Supply, 1}, {"field>supply", crop, pads.Supply, 1}, {"supply>charge", pads.Supply, pads.Charge, 1}, {"charge>field", pads.Charge, crop, 1},
        {"charge>console", pads.Charge, pads.Console, 1}, {"charge>hatch", pads.Charge, pads.Hatch, 1}, {"charge>deploy", pads.Charge, pads.Deploy, 3}, {"deploy>charge", pads.Deploy, pads.Charge, 3},
        {"deploy>upgrade", pads.Deploy, pads.Upgrade, 3}, {"upgrade>field", pads.Upgrade, crop, 3}, {"charge>research", pads.Charge, pads.Research, 4}}
    for n = 1, 4 do
        local place = q.Plots.of(game.Players["Player" .. n])
        local stage = place.get("Stage") or 1
        for _, radius in {1, 1.4, 2} do
            local origin, out, closed = q.Layout.slot(place.slot), {}, {}
            for _, r in routes do
                local path = service:CreatePath({AgentRadius = radius, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4})
                path:ComputeAsync(origin:PointToWorldSpace(r[2] + v(0, 2, 0)), origin:PointToWorldSpace(r[3] + v(0, 2, 0)))
                local far, points = 0, path:GetWaypoints()
                for i = 2, #points do far += (points[i].Position - points[i - 1].Position).Magnitude end
                local found = path.Status == Enum.PathStatus.Success
                if stage >= r[4] and not found then table.insert(closed, r[1]) end
                table.insert(out, ("%s %s"):format(r[1], if found then ("%.0f"):format(far) elseif stage >= r[4] then "NONE" else "closed"))
            end
            q.say(("stage %d  radius %.1f  slot %d  %s"):format(stage, radius, place.slot, table.concat(out, "  ")))
            if radius < 2 then q.expect(#closed == 0, ("stage %d, radius %.1f: every open pad can be reached %s"):format(stage, radius, table.concat(closed, ", "))) end
        end
    end
end
-- Three times: a neighbour leaves the game and somebody comes back, and another goes on attack and returns.
function Scenes.cycles(q)
    local Players = game.Players
    local Service = game:GetService("StudioTestService")
    q.say("\n" .. q.checks())
    q.say("start  " .. q.count("Player3"))
    local leaver = "Player2"
    for round = 1, 3 do
        local slot = q.Plots.of(Players[leaver]).slot
        rested(q, "Player1")
        q.raid("Player1", "Deploy", "Village")
        task.wait(1)
        q.leave(leaver)
        q.wait(15, function() return not Players:FindFirstChild(leaver) end)
        task.wait(1)
        q.say(round .. " away  " .. q.count("Player3"))
        q.say("       " .. q.look("Player3"):match("| kaiju[^|]+"))
        local known = {}
        for _, p in Players:GetPlayers() do known[p.Name] = true end
        Service:AddPlayers(1)
        local found
        q.wait(60, function() for _, p in Players:GetPlayers() do if not known[p.Name] and q.Profile.active[p] and p.Character then found = p return true end end end)
        leaver = found.Name
        q.expect(q.Plots.of(found).slot == slot, leaver .. " takes the free island")
        home(q, "Player1")
        task.wait(3)
        q.say(round .. " back  " .. q.count("Player3"))
        local look = q.look("Player3"):match("| kaiju[^|]+")
        q.say("       " .. look)
        q.expect(look:find("kaiju 4 at plots 1,2,3,4", 1, true) ~= nil, "exactly one Kaiju per island")
        q.say("       Player1 " .. q.count("Player1"))
    end
end
-- Runs all drawing code in four clients at once: every moment on the island, an attack with its camera, and home.
function Scenes.drawn(q)
    local left = 0
    for _, name in four do q.say(name .. " " .. q.camera(name)) end
    for _, name in four do
        left += 1
        task.spawn(function() q.say(name .. " " .. q.drawn(name, 150)) left -= 1 end)
    end
    q.expect(q.wait(180, function() return left == 0 end), "every client drew the island")
    for _, name in four do q.raid(name, "Deploy", "Village") end
    task.wait(3)
    for _, name in four do q.say(name .. " on attack: " .. q.camera(name)) q.say("   " .. q.count(name)) end
    for _, name in four do task.spawn(function() q.fight(name, 1, nil, 20) end) end
    task.wait(12)
    q.expect(home(q, table.unpack(four)), "all four are home")
    task.wait(4)
    for _, name in four do q.say(name .. " home: " .. q.camera(name)) q.say("   " .. q.count(name)) end
    for _, name in four do q.say(name .. " CLIENT LOG: " .. q.problems(name)) end
end
-- Four new players on four islands that are turned differently: what they see from their own island must be the same.
function Scenes.fresh(q)
    local function show(p) return p and ("%.1f,%.1f,%.1f"):format(p.X, p.Y, p.Z) or "-" end
    local function compare(text, list, far, turn, body)
        local first = list.Player1
        local worst, angle, goals, arrows, same = 0, 0, 0, 0, true
        for _, name in four do
            local s = list[name]
            if not s then q.expect(false, text .. " " .. name .. " has no sample") return end
            worst = math.max(worst, (s.eye - first.eye).Magnitude)
            local h = math.deg(math.atan2(s.look.X, s.look.Z) - math.atan2(first.look.X, first.look.Z))
            angle = math.max(angle, math.abs((h + 180) % 360 - 180))
            if (s.goal == nil) ~= (first.goal == nil) or s.kind ~= first.kind then same = false end
            if s.goal and first.goal then goals = math.max(goals, (s.goal - first.goal).Magnitude) end
            if s.arrow and first.arrow then arrows = math.max(arrows, (s.arrow - first.arrow).Magnitude) end
        end
        q.expect(worst < far and angle < turn and same, ("%s: eye differs %.2f, heading %.1f degrees, goal %.2f, first arrow %.1f"):format(text, worst, angle, goals, arrows))
        for _, name in four do local s = list[name] q.say(("     %s %s eye %s look %s goal %s arrows %d first %s offset %s"):format(name, s.kind, show(s.eye), show(s.look), show(s.goal), s.arrows, show(s.arrow), show(s.offset))) end
    end
    local function all() local t = {} for _, name in four do t[name] = q.sample(name) end return t end
    -- A window that opened later may still show its film of the egg.
    q.wait(8, function() for _, s in all() do if s.kind ~= Enum.CameraType.Custom.Name then return false end end return true end)
    compare("opening view", all(), 1.5, 1)
    for _, name in four do task.spawn(q.fire, name, nil, "Hatch", false) end
    task.wait(.5)
    q.expect(q.wait(10, function() for _, name in four do if q.Profile.active[game.Players[name]].stage ~= 2 then return false end end return true end), "four eggs hatched")
    task.wait(10.5)
    local traces = {}
    for _, name in four do traces[name] = q.trace(name) end
    for i = 1, 10 do
        local list = {}
        -- While the picture swings round, a few frames between the windows are many studs: then only the goals count.
        local swings = false
        for _, name in four do
            local here, before = traces[name][i], traces[name][i - 1]
            list[name] = here
            swings = swings or here ~= nil and before ~= nil and here.kind == "Scriptable" and (here.eye - before.eye).Magnitude > 6
        end
        compare(("%d s after hatching%s"):format(i - 1, swings and ", swinging" or ""), list, swings and 40 or 1.5, swings and 40 or 6)
    end
    -- The first charge comes by itself. Then one loop with the guide: plant, press, energy, Kaiju.
    q.expect(q.wait(40, function() for _, name in four do if q.Profile.active[game.Players[name]].xp < q.F.FirstCharge then return false end end return true end), "everybody got the first charge")
    local function sessions(test) return function() for _, name in four do if not test(q.Profile.active[game.Players[name]]) then return false end end return true end end
    for _, name in four do task.spawn(q.at, name, q.Layout.Crops[1] - v(0, 2, 0)) end
    q.wait(20, sessions(function(s) return #s.materials > 0 end))
    q.expect(sessions(function(s) return #s.materials > 0 end)(), "everybody picked a plant")
    task.wait(2)
    compare("with a plant", all(), 1.5, 6)
    for _, name in four do task.spawn(q.use, name, "Supply", true) end
    q.wait(40, sessions(function(s) return s.xp > q.F.FirstCharge end))
    q.expect(sessions(function(s) return s.xp > q.F.FirstCharge end)(), "the plants of everybody charged the hatchling")
    task.wait(2)
    compare("after the charge", all(), 1.5, 6)
    for _, name in four do task.spawn(q.at, name, "Charge") end
    task.wait(3)
    compare("view at the station", all(), 1.5, 6)
    for _, name in four do q.say(name .. " CLIENT LOG: " .. q.problems(name)) end
end

-- Every client must show the right form in the right size on every island.
function Scenes.views(q)
    local Players = game.Players
    local function check(text, without)
        for _, seer in Players:GetPlayers() do
            local seen, out, good = {}, {}, true
            for _, e in q.forms(seer.Name) do seen[e.slot] = seen[e.slot] and "double" or e end
            for n = 1, 4 do
                local place = q.Plots.slots[n].place
                local s = place and q.Profile.active[place.player]
                local e = seen[n]
                if not s or place.player.Name == without then
                    if e then good = false end
                    table.insert(out, n .. " empty")
                else
                    local spec = q.F.Forms[s.stage]
                    local _, scale = q.F.growth(s.stage, s.xp)
                    local ok = type(e) == "table" and e.form == spec.Model and math.abs(e.scale / scale - 1) < .01 and e.away < 90
                    good = good and ok
                    table.insert(out, type(e) == "table" and ("%d %s %.1f high (should be %s %.1f)"):format(n, e.form, spec.Height * e.scale, spec.Model, spec.Height * scale) or n .. " missing")
                end
            end
            q.expect(good, text .. ", seen by " .. seer.Name .. ": " .. table.concat(out, ", "))
        end
    end
    check("start")
    q.expect(grown(q, "Player3"), "Player3 grew up")
    -- The owner sees a film first. The Kaiju stands on the own island again when it is over.
    local grew = os.clock()
    q.wait(30, function() task.wait(.5) return #q.forms("Player3") == 4 end)
    q.say(("the film of Player3 took %.0f s"):format(os.clock() - grew))
    task.wait(2)
    check("Player3 became Adult")
    q.raid("Player4", "Deploy", "Village")
    task.wait(2)
    -- The one on attack is far away and draws no islands.
    local found = 0
    for _, seer in {"Player1", "Player2", "Player3"} do for _, e in q.forms(seer) do if e.slot == q.Plots.of(Players.Player4).slot then found += 1 end end end
    q.expect(found == 0, "Player4 on attack: that Kaiju is gone from its island for the others")
    q.expect(#q.forms("Player1") == 3, "and only that one")
    home(q, "Player4")
    task.wait(2)
    check("Player4 came back")
    q.leave("Player2")
    q.wait(15, function() return not Players:FindFirstChild("Player2") end)
    task.wait(1)
    check("Player2 left")
    game:GetService("StudioTestService"):AddPlayers(1)
    q.wait(60, function() local p = Players:FindFirstChild("Player5") return p and q.Profile.active[p] and p.Character end)
    task.wait(6)
    check("Player5 joined later")
end
-- The endless loop with neighbours: guards on every screen, a Titan sent out while the egg waits at home, a
-- full-grown Kaiju that makes room for the next egg. Player1 egg with one Titan, Player2 Adult on a mixed diet,
-- Player3 full grown, Player4 Evolved.
function Scenes.lineage(q)
    local Players = game.Players
    local function of(name) return q.Profile.active[Players[name]] end
    local function slot(name) return q.Plots.of(Players[name]).slot end
    local L = require(game.ReplicatedStorage.FeedYourKaijuShared.Lineage)
    local Dynasty = require(script.Parent.Dynasty)
    -- The id of a Titan of this player, by strain and rarity.
    local function titan(name, strain, rarity)
        for _, one in of(name).titans do if one.strain == strain and one.dna.rarity == rarity then return one.id end end
        error(name .. " has no " .. strain .. "/" .. rarity)
    end
    -- Every screen shows the same, and it is what the sessions say. hidden: a fighter that is away.
    local function check(text, hidden)
        local want = {}
        for n = 1, 4 do
            local place = q.Plots.slots[n].place
            local s = place and q.Profile.active[place.player]
            if not s then continue end
            local away = place.player:GetAttribute("Deployed") and place.player:GetAttribute("Fighter")
            if away ~= "Current" then table.insert(want, n .. " home " .. place.get("Look")) end
            local titan = Dynasty.titan(s, s.guard)
            if titan and away ~= "Guard" then table.insert(want, n .. " guard " .. L.look(titan.strain, L.finish(titan))) end
        end
        table.sort(want)
        local all = table.concat(want, ", ")
        for _, seer in Players:GetPlayers() do
            if seer:GetAttribute("Deployed") then continue end
            local seen
            q.wait(6, function() seen = q.looks(seer.Name) return seen == all end)
            q.expect(seen == all, ("%s, on the screen of %s: %s%s"):format(text, seer.Name, seen, seen == all and "" or "  SHOULD BE  " .. all))
        end
    end
    check("start")
    for _, name in {"Player2", "Player4"} do
        local other = q.look(name)
        q.expect(other:find("Titans=", 1, true) ~= nil and select(2, other:gsub("Titans=", "")) == 1, name .. " knows only the own Titans")
    end
    -- Nobody releases or borrows what belongs to a neighbour.
    local before = {}
    for name in {Player1 = 1, Player2 = 1, Player4 = 1} do before[name] = q.session(name) .. of(name).gen end
    q.at("Player1", "Hatch", slot("Player3"))
    q.fire("Player1", slot("Player3"), "Hatch", false, "Next")
    q.expect(of("Player3").gen == 2 and of("Player3").stage == 4, "a neighbour cannot release the Kaiju of Player3")
    q.at("Player2", "Hatch")
    q.fire("Player2", nil, "Hatch", false, "Next")
    q.expect(of("Player2").gen == 5 and of("Player2").stage == 3, "an Adult that is not full grown cannot be released")
    q.at("Player1", "Hatch")
    q.raid("Player1", "Deploy", "Village", {fighter = titan("Player4", "Magma", "Rare"), threat = 1})
    task.wait(1)
    q.expect(not Players.Player1:GetAttribute("Deployed"), "a Titan of somebody else cannot be sent out")
    q.raid("Player1", "Deploy", "Village", {fighter = titan("Player1", "Tide", "Common"), threat = 5})
    task.wait(1)
    q.expect(not Players.Player1:GetAttribute("Deployed"), "a threat that is not open cannot be chosen")
    -- The Titan goes while the egg stays at home.
    q.raid("Player1", "Deploy", "Village", {fighter = titan("Player1", "Tide", "Common"), threat = 1})
    task.wait(1)
    q.expect(Players.Player1:GetAttribute("Deployed") == true and of("Player1").stage == 1, "the Titan of Player1 is on attack, the egg stays")
    check("Titan of Player1 away")
    -- Two requests at once: one Titan, one new egg.
    local s = of("Player3")
    local rc, cargo, field, tier, research = s.balance, s.cargo.Scrap, s.field, s.tier, s.research.Growth
    q.at("Player3", "Hatch")
    task.spawn(q.fire, "Player3", nil, "Hatch", false, "Next")
    q.fire("Player3", nil, "Hatch", false, "Next")
    task.wait(.5)
    q.fire("Player3", nil, "Hatch", false, "Next")
    q.expect(s.gen == 3 and s.stage <= 2 and s.xp == 0 and s.log["Aurora/Legendary"] and s.log["Aurora/Legendary"].n == 1 and #s.titans == 2 and s.guard == titan("Player3", "Aurora", "Legendary"), "Player3 raised one Cosmic Aurora Titan and got one new egg: " .. s.kaiju.dna.rarity)
    q.expect(s.kaiju.id ~= s.titans[1].id and s.kaiju.id ~= s.titans[2].id and s.titans[1].id ~= s.titans[2].id and s.kaiju.owner == Players.Player3.UserId, "three Kaiju of Player3, three ids, one owner")
    for _, key in {"Kaiju", "Titans", "GuardId", "Traits", "Appetite"} do
        q.expect(q.sees("Player1", slot("Player3"), key) == "nil" and q.sees("Player3", slot("Player3"), key) ~= "nil", key .. " reaches only the owner")
    end
    q.expect(s.balance == rc and s.cargo.Scrap == cargo and s.field == field and s.tier == tier and s.research.Growth == research, "base, credits, loot and research of Player3 stay")
    check("Player3 has a new guard")
    q.say("Player1 fights: " .. q.fight("Player1", 3, nil, 40))
    q.expect(home(q, "Player1"), "the Titan of Player1 is home")
    check("everybody home")
    for name, was in before do if name ~= "Player1" then q.expect(q.session(name) .. of(name).gen == was, name .. " noticed nothing") end end
    -- Another guard, and somebody leaves.
    q.at("Player4", "Hatch")
    q.fire("Player4", nil, "Hatch", false, "Guard", titan("Player4", "Tide", "Common"))
    q.expect(of("Player4").guard == titan("Player4", "Tide", "Common"), "Player4 chose another guard")
    check("another guard")
    q.leave("Player2")
    q.wait(15, function() return not Players:FindFirstChild("Player2") end)
    check("Player2 left")
end
function Scenes.opening(q)
    for _, name in four do q.say(name .. " slot " .. q.Plots.of(game.Players[name]).slot .. ": " .. q.cams(name)) end
end
return Scenes
