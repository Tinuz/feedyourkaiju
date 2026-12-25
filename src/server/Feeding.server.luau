-- One session per player: their own plot, Kaiju, machine and inventory. The server decides
-- everything; clients only ask for an action on the pad they stand on.
-- The player keeps the press supplied. Its energy flows to the charging station by itself, together with the element
-- the player chose there, and that is how the Kaiju grows.
local Players = game:GetService("Players")
local Tween = game:GetService("TweenService")
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local C = require(shared.FeedingConfig)
local Config = require(shared.FacilityConfig)
local Layout = require(shared.Layout)
local build = require(shared.Biomass)
local Progress = require(shared.Progression)
local Research = require(shared.Research)
local Lineage = require(shared.Lineage)
local Plots = require(script.Parent.Plots)
local Facility = require(script.Parent.Facility)
local Processor = require(script.Parent.Processor)
local Field = require(script.Parent.Field)
local Dynasty = require(script.Parent.Dynasty)
local Kaiju = require(script.Parent.Kaiju.DiscoveryService)
local Profiles = require(script.Parent.Profile)
local Milestones = require(script.Parent.Milestones)
local think = require(script.Parent.Behaviour)

local events = {}
for stage, name in {[2] = "Hatched", [3] = "Matured", [4] = "Evolved"} do
    local event = Instance.new("BindableEvent")
    event.Name, event.Parent = name, script
    events[stage] = event
end
-- The character is loaded once the player's device is ready, see join().
Players.CharacterAutoLoads = false

local now = function() return workspace:GetServerTimeNow() end
local sessions = {}
local opening = 0
local shutdown = false

local function machine(s)
    s.spec = C.machine(s.tier, s.speed, s.storage)
    s.place.set("Speed", s.speed)
    s.place.set("Storage", s.storage)
    s.place.set("Tier", s.tier)
end
local function stage(s, nextStage)
    s.stage = nextStage
    s.place.set("Stage", nextStage)
    if events[nextStage] then events[nextStage]:Fire(s.player, s.place.state, s.xp) end
end

-- The plants on the back of the player.
local function carry(s, character, from)
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local stack = character:FindFirstChild("ResourceStack") or Instance.new("Folder")
    stack.Name = "ResourceStack"
    for i, kind in s.materials do
        if stack:FindFirstChild(tostring(i)) then continue end
        local item = build(kind)
        item:ScaleTo(.47)
        local offset = CFrame.new(((i - 1) % 3 - 1) * .84, -1 + math.floor((i - 1) / 3) * .95, 1.35)
        local initial = from and root.CFrame:ToObjectSpace(CFrame.new(from)) or offset
        item:PivotTo(root.CFrame * initial)
        local weld = Instance.new("Weld")
        weld.Part0, weld.Part1, weld.C0 = root, item.PrimaryPart, initial
        weld.Parent = item
        item.PrimaryPart.Anchored = false
        item.Name = tostring(i)
        item.Parent = stack
        if from then
            Tween:Create(weld, TweenInfo.new(.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {C0 = offset}):Play()
        end
    end
    stack.Parent = character
    s.place.set("Materials", #s.materials)
end

local function gather(s, char, item)
    if #s.materials >= C.ResourceLimit then return false end
    table.insert(s.materials, item.Name)
    carry(s, char, item:GetPivot().Position)
    item:Destroy()
    Milestones.mark(s, "FirstResource")
    return true
end

local function location(s)
    local char = s.player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    if root and humanoid and humanoid.Health > 0 then
        return Layout.nearest(s.place.point(root.Position), C.Radius, Config.pads(s.place.get)), char
    end
end

-- The training mech comes once the young Kaiju is strong enough, and stays until it is beaten.
local function mech(s)
    if s.stage ~= 2 or s.fought or s.mech or s.xp < C.Duel.XP then return end
    s.mech = {hits = 0, last = 0}
    s.place.set("Duel", 0)
end
-- After every change of growth. before: its numbers until now.
local function grew(s, before)
    local place = s.place
    place.set("XP", s.xp)
    local after = Progress.stats(s.xp, s.stage)
    if after.Level > before.Level then place.tell("Level", after.Level, before.Level) end
    if Dynasty.grown(s) then place.tell("Unlock") end
    mech(s)
    Facility.sync(s)
end
-- One turn of the station. Everybody sees the pulse through the pipe; the growth comes when it arrives.
local function charge(s, first)
    local place, element = s.place, nil
    if not first then
        if not Processor.draw(s) then return end
        element = C.next(s.element, function(k) return s.cargo[k] end, s.diet, s.stage == 4)
        if element then Profiles.cargo(s, element, -1) end
        s.flow = element or "Raw"
    end
    s.charged = now()
    place.show("Charge", first and "First" or element or "", now())
    task.wait(C.Flow)
    if s.gone or s.closing then return end
    s.flow = nil
    local before = Progress.stats(s.xp, s.stage)
    local gain, own
    if first then
        gain = math.floor(C.FirstCharge * (place.get("Appetite") or 1) + .5)
        Dynasty.grow(s, C.FirstCharge)
        s.cheer = now() + C.Behaviour.Cheer
        Milestones.mark(s, "FirstFeeding")
        s.dirty = true
    else
        gain, own = Dynasty.charge(s, element)
        if element then
            Milestones.mark(s, "FirstElement")
            s.dirty = true
        end
    end
    grew(s, before)
    place.tell("Charged", gain, element or "", own == true)
    if Dynasty.full(s) then
        s.dirty = true
        place.tell("Full")
    end
end
-- Nothing flows while the Kaiju at home is out, or while its growth has no room.
local function charging(s)
    return s.stage > 1 and not Dynasty.full(s) and #s.stock > 0 and s.player:GetAttribute("Fighter") ~= "Current"
end

-- One blow against the mech. It never hits back, so nobody can lose their first fight.
local function hit(s)
    local fight = s.mech
    if not fight or now() - fight.last < C.Duel.Swing * .8 then return end
    fight.last = now()
    fight.hits += 1
    s.place.set("Duel", fight.hits)
    if fight.hits < C.Duel.Hits then return end
    s.fought = true
    s.cheer = now() + C.Behaviour.Cheer
    local before = Progress.stats(s.xp, s.stage)
    if s.gen == 1 then Profiles.money(s, C.Duel.Prize) else Dynasty.grow(s, C.FirstCharge) end
    s.mech = nil
    grew(s, before)
    s.place.set("Fought", true)
    s.place.tell("Fight", s.gen == 1 and C.Duel.Prize or 0)
    s.dirty = true
    Milestones.mark(s, "FirstFight")
    task.delay(4, function() if not s.gone and not s.mech then s.place.set("Duel", nil) end end)
end

-- The player lets the Kaiju grow up. Asked for at the station, so the great moment never comes during something else.
local function grow(s)
    if s.stage == 2 and not s.fought or not Dynasty.advance(s) then return end
    s.dirty = true
    s.place.set("XP", s.xp)
    local open = Dynasty.grown(s)
    stage(s, s.stage)
    if open then s.place.tell("Unlock") end
    Milestones.mark(s, if s.stage >= 4 then "FirstEvolved" else "FirstAdult")
    Kaiju.entered(s)
    Facility.sync(s)
end

-- The converter makes the element the player wants out of the one there is most of.
local function convert(s, wanted)
    local from, take, give = C.convert(function(k) return s.cargo[k] end, wanted, s.research.Convert)
    if not from then return end
    Profiles.cargo(s, from, -take)
    Profiles.cargo(s, wanted, give)
    Profiles.discover(s, wanted)
    s.dirty = true
    Milestones.mark(s, "FirstConvert")
    s.place.tell("Converted", from, take, wanted, give)
end

local function owned(s, key)
    return if key == "Credits" then s.balance else s.cargo[key] or 0
end
-- Purchase: validate, pay, persist, then let the facility follow the new state.
local function purchase(s, pad, upgrade, expected)
    local info = Config.Offers[upgrade]
    if not info or info.Pad ~= pad then return end
    local offer = Progress.offer(upgrade, s.field, s.tier, s.speed, s.storage)
    -- expected is the tier the player saw, so a double tap can never buy the next one.
    if not offer or expected ~= (upgrade == "Field" and s.field or s.tier) then return end
    for k, n in offer.Cost do if owned(s, k) < n then return end end
    for k, n in offer.Cost do
        if k == "Credits" then Profiles.money(s, -n) else Profiles.cargo(s, k, -n) end
    end
    if upgrade == "Field" then
        Field.apply(s, s.field + 1)
    else
        if upgrade == "Speed" then s.speed = true elseif upgrade == "Storage" then s.storage = true else s.tier += 1 end
        machine(s)
        Processor.refresh(s)
    end
    s.dirty = true
    Milestones.mark(s, "FirstFacilityUpgrade")
    if pad == "Upgrade" then Milestones.mark(s, "FirstCombatExpansion") end
    Facility.sync(s)
    s.place.tell("Upgrade", upgrade)
end

-- The next level of a research track. Endless, so expected is the level the player saw.
local function improve(s, id, expected)
    local track = Research.ById[id]
    if not track or expected ~= s.research[id] then return end
    local cost = Research.cost(id, expected)
    if not cost then return end
    for k, n in cost do if owned(s, k) < n then return end end
    for k, n in cost do
        if k == "Credits" then Profiles.money(s, -n) else Profiles.cargo(s, k, -n) end
    end
    if Dynasty.improve(s, id) then s.place.tell("Unlock") end
    s.dirty = true
    Milestones.mark(s, "FirstResearch")
    Milestones.count(s, "Research", s.research[id], id)
    Facility.sync(s)
    s.place.tell("Researched", id, s.research[id])
end

-- A full-grown Kaiju takes its place in the Titan Log and the next egg appears on the pedestal.
local function release(s)
    local titan, new = Dynasty.release(s)
    if not titan then return end
    local place = s.place
    s.untilTime, s.intent, s.charged, s.mech = 0, nil, nil, nil
    place.set("Duel", nil)
    place.set("Mood", "Idle")
    place.set("Goal", Vector3.zero)
    place.set("XP", s.xp)
    Dynasty.publish(s)
    stage(s, 1)
    s.dirty = true
    Milestones.mark(s, "FirstTitan")
    Milestones.count(s, "Titan", s.gen - 1, titan.strain .. "/" .. titan.dna.rarity)
    Facility.sync(s)
    place.tell("Titan", {look = Lineage.look(titan.strain, Lineage.finish(titan)), rarity = titan.dna.rarity, new = new, next = s.kaiju.dna.rarity, species = titan.dna.species})
    Kaiju.entered(s)
end

-- How the owner sees a new egg, a hatching and an evolution. Works anywhere and changes nothing in the game itself.
local function film(s, choice)
    if not s.open or s.closing or s.lost or now() - (s.filmed or 0) < .14 then return end
    s.filmed = now()
    if choice == "Full" or choice == "Short" or choice == "Off" then s.film = choice
    elseif typeof(choice) == "boolean" then s.soft = choice
    else return end
    s.place.set("Film", s.film)
    s.place.set("Soft", s.soft)
    s.dirty = true
end

local function request(s, action, batch, upgrade, expected)
    if action == "Film" then film(s, expected) return end
    local player = s.player
    if player:GetAttribute("Deployed") or not s.open or s.closing or s.lost then return end
    -- The young Kaiju reached the station on the screen of its owner: its first charge is free.
    if action == "Arrive" then s.arrived = s.hatched ~= nil and now() - s.hatched > 1 return end
    if now() - s.last < .14 then return end
    s.last = now()
    local pad, char = location(s)
    if not pad or pad ~= action or typeof(batch) ~= "boolean" then return end
    if pad == "Hatch" and upgrade == "Next" then
        release(s)
    elseif pad == "Hatch" and upgrade == "Guard" then
        if Dynasty.guard(s, expected) then s.dirty = true end
    elseif pad == "Hatch" and s.stage == 1 then
        Milestones.mark(s, "FirstEggInteraction")
        -- Its look comes first: from now on it may show a mutation.
        s.stage = 2
        s.hatched, s.arrived = now(), false
        Dynasty.grown(s)
        stage(s, 2)
        Kaiju.entered(s)
        s.dirty = true
        Milestones.mark(s, if s.gen > 1 then "SecondHatch" else "FirstHatch")
    elseif pad == "Research" and type(upgrade) == "string" then
        improve(s, upgrade, expected)
    elseif pad == "Supply" then
        local n = Processor.deposit(s, batch)
        if n > 0 then
            local stack = char:FindFirstChild("ResourceStack")
            if stack then stack:Destroy() end
            carry(s, char)
            Processor.refresh(s)
            Milestones.mark(s, "FirstProcessorInput")
            s.place.tell("Supply", n)
        end
    elseif pad == "Charge" and upgrade == "Hit" then
        hit(s)
    elseif pad == "Charge" and upgrade == "Grow" then
        grow(s)
    elseif pad == "Charge" and upgrade == "Convert" then
        convert(s, expected)
    elseif pad == "Charge" and (upgrade == "Mix" or C.element(upgrade)) then
        s.element = upgrade
        s.place.set("Element", upgrade)
        s.dirty = true
        -- The first element of all shows at once what it does, also when the rack is empty after the attack. Once only.
        if not s.primed and s.marks and s.marks.FirstElement == nil and #s.stock == 0
            and C.next(upgrade, function(k) return s.cargo[k] end, s.diet, s.stage == 4) then
            s.primed = true
            for _ = 1, C.Primer do Processor.serve(s) end
        end
    elseif (pad == "Console" or pad == "Upgrade") and type(upgrade) == "string" then
        purchase(s, pad, upgrade, expected)
    end
end

-- Requests carry no target: the island is always the sender's own. A request on a neighbour's remote is ignored.
for _, slot in Plots.slots do
    slot.remote.OnServerEvent:Connect(function(player, ...)
        local s = sessions[player]
        if s and not s.gone and s.place.slot == slot.index then request(s, ...) end
    end)
end

-- Builds the base from the loaded profile. Nothing in here waits.
local function furnish(s, place)
    s.place = place
    Plots.open(place)
    Milestones.start(s, s.data)
    for k, v in {XP = s.xp, Materials = #s.materials, Stored = 0, NextAt = 0, Mood = "Idle", Goal = Vector3.zero} do place.set(k, v) end
    Profiles.money(s, 0)
    Profiles.publish(s)
    s.cooked = Dynasty.night(s, s.data.left, os.time())
    Dynasty.publish(s)
    Field.apply(s, s.field)
    place.set("Stage", s.stage)
    machine(s)
    if s.stage == 2 and s.xp == 0 then s.hatched = now() end
    mech(s)
    Facility.foundation(place)
    Facility.sync(s, true)
    Processor.restore(s, s.data)
    s.onFood = function() Milestones.mark(s, "FirstFood") end
    s.onModule = function(id)
        if id == "Processor" then Processor.refresh(s) end
        Milestones.module(s, id, place.tiers[id])
    end
end

local function start(player, place)
    opening += 1
    local s, err = Profiles.open(player)
    opening -= 1
    if not s then
        Plots.release(place)
        player:Kick(err == "locked" and "Profile still active. Retry shortly." or "Save unavailable. Your data was not reset.")
        return
    end
    -- Left while loading: the slot is free already and may have a new owner.
    if place.closed or not player.Parent then
        Profiles.abandon(s)
        Plots.release(place)
        return
    end
    local ok, message = xpcall(furnish, debug.traceback, s, place)
    if not ok then
        warn("Facility failed to open", message)
        Profiles.abandon(s)
        Plots.release(place)
        player:Kick("Your facility could not be opened. Your data was not changed.")
        return
    end
    Profiles.activate(s)
    s.open = true
    sessions[player] = s
    Plots.announce(place)
    return s
end

local function stop(s)
    if s.gone then return end
    s.gone = true
    sessions[s.player] = nil
    Profiles.close(s)
    if s.job then s.job.model:Destroy() end
    Plots.release(s.place)
end

local function run(s)
    local player, place = s.player, s.place
    task.spawn(function()
        while not s.gone do
            think(s, now())
            if not player:GetAttribute("Deployed") then
                Field.update(s, now(), gather)
                -- Fell into the water: back to the entrance with everything still in hand.
                local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                if root and place.point(root.Position).Y < -9 then
                    root.AssemblyLinearVelocity = Vector3.zero
                    player.Character:PivotTo(place.origin * Facility.entry(place) * CFrame.new(0, 3.2, 0))
                end
            end
            task.wait(C.Behaviour.Tick)
        end
    end)
    task.spawn(function()
        while not s.gone do
            Processor.tick(s)
            task.wait(.035)
        end
    end)
    task.spawn(function()
        while not s.gone do
            -- Without an answer from its owner's screen the first charge comes by itself.
            if s.stage == 2 and s.xp == 0 then
                if s.arrived or now() - s.hatched > 30 then charge(s, true) end
                task.wait(.1)
            elseif charging(s) then
                charge(s)
                task.wait(C.Charge - C.Flow)
            else
                task.wait(.15)
            end
        end
    end)
    -- The Night Charger fills the rack, the Harvest Drone the hopper. Both also work during an attack.
    task.spawn(function()
        local due = 0
        while not s.gone do
            task.wait(.5)
            if s.gone then break end
            if s.pantry > 0 and Processor.serve(s) then
                s.pantry -= 1
                place.set("Pantry", s.pantry)
            end
            local level = s.research.Drone
            if level > 0 and os.clock() >= due and #s.input < s.spec.Input - 1 then
                local item = Field.harvest(s, now())
                if item then
                    due = os.clock() + Research.DroneTime[level]
                    place.show("Harvest", item.Name, item:GetPivot().Position)
                    local kind = item.Name
                    item:Destroy()
                    task.delay(1.9, function() if not s.gone then Processor.receive(s, kind) end end)
                end
            end
        end
    end)
end

local function join(player)
    local place = Plots.claim(player)
    if not place then player:Kick("This server is full.") return end
    local s
    local function character(char)
        local root = char:WaitForChild("HumanoidRootPart", 10)
        local humanoid = char:WaitForChild("Humanoid", 10)
        if not root or not s or s.gone then return end
        char:PivotTo(place.origin * Facility.entry(place) * CFrame.new(0, 3.2, 0))
        carry(s, char)
        humanoid.Died:Once(function()
            task.wait(Players.RespawnTime)
            if player.Parent and not s.gone then player:LoadCharacterAsync() end
        end)
    end
    player.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
    player.CharacterAdded:Connect(character)
    s = start(player, place)
    if not s then return end
    if shutdown or not player.Parent then stop(s) return end
    run(s)
    -- A pre-roll ad or a slow device delays the start, not the player's first seconds.
    while player.Parent and player.Presence ~= Enum.PlayerPresence.Connected do
        player:GetPropertyChangedSignal("Presence"):Wait()
    end
    if not player.Parent or s.gone then return end
    player.RespawnLocation = place.spawn
    pcall(player.RequestStreamAroundAsync, player, place.world(Layout.Egg.Position), 5)
    if player.Character then character(player.Character) else player:LoadCharacterAsync() end
    -- Play time starts when the player can act.
    s.joined = os.clock()
    Milestones.mark(s, "PlayerReady")
    if s.cooked > 0 then place.tell("Night", s.cooked) end
end

Players.PlayerRemoving:Connect(function(player)
    local s = sessions[player]
    -- Without a session the profile is still loading: give the slot back now, start() returns the save.
    if s then stop(s) else Plots.release(Plots.of(player)) end
end)
game:BindToClose(function()
    shutdown = true
    while opening > 0 do task.wait(.1) end
    for _, s in table.clone(sessions) do stop(s) end
    while next(Profiles.active) do task.wait(.1) end
end)
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do task.spawn(join, player) end
