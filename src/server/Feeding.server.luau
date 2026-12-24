-- One session per player: their own plot, Kaiju, machine and inventory. The server decides
-- everything; clients only ask for an action on the pad they stand on.
local Players = game:GetService("Players")
local Tween = game:GetService("TweenService")
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local C = require(shared.FeedingConfig)
local Config = require(shared.FacilityConfig)
local Layout = require(shared.Layout)
local food = require(shared.Biomass)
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

local function ready(s)
    local n = 0
    for _, k in s.materials do if C.recipe(k, s.tier) then n += 1 end end
    s.place.set("ReadyPlants", n)
end
local function machine(s)
    ready(s)
    s.spec = C.machine(s.tier, s.speed, s.storage)
    s.place.set("Speed", s.speed)
    s.place.set("Storage", s.storage)
    s.place.set("Tier", s.tier)
end
local function credits(s, delta)
    if s.balance + delta < 0 then return false end
    s.balance += delta
    s.place.set("Credits", s.balance)
    return true
end
local function stage(s, nextStage)
    s.stage = nextStage
    s.place.set("Stage", nextStage)
    if events[nextStage] then events[nextStage]:Fire(s.player, s.place.state, s.xp) end
end

local function carry(s, character, from, raw)
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local name = raw and "ResourceStack" or "CarryStack"
    local stack = character:FindFirstChild(name) or Instance.new("Folder")
    stack.Name = name
    for i, kind in raw and s.materials or s.bag do
        if stack:FindFirstChild(tostring(i)) then continue end
        local item = food(kind)
        item:ScaleTo(item:GetScale() * .61)
        local offset = CFrame.new((i % 2 == 1 and -1 or 1) * 1.68, -1.12 + math.floor((i - 1) / 2) * 1.01, .92)
        if raw then
            item:ScaleTo(.47)
            offset = CFrame.new(((i - 1) % 3 - 1) * .84, -1 + math.floor((i - 1) / 3) * .95, 1.35)
        end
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
    ready(s)
    local set = s.place.set
    set("Materials", #s.materials)
    local mutated = 0
    for _, kind in s.materials do if kind == "Mutated" then mutated += 1 end end
    set("Mutated", mutated)
    set("Carried", #s.bag)
end

local function gather(s, char, item)
    local kind = item.Name
    if C.Resources[kind] then
        if #s.materials >= C.ResourceLimit or not C.Recipes[kind] then return false end
        if not C.recipe(kind, s.tier) and #s.materials >= C.ResourceLimit - 2 then return false end
        table.insert(s.materials, kind)
        carry(s, char, item:GetPivot().Position, true)
        item:Destroy()
        Milestones.mark(s, "FirstResource")
        if not s.seen[kind] then
            s.place.tell("Resource", kind)
            s.seen[kind] = true
        end
        return true
    end
    if item.Parent ~= s.place.stockFolder or not C.Food[kind] or #s.bag >= C.CarryLimit then return false end
    table.insert(s.bag, kind)
    s.place.set("NextFood", kind)
    s.place.tell(if s.seen[kind] then "Pickup" else "Discovery", kind)
    s.seen[kind] = true
    carry(s, char, item:GetPivot().Position)
    item:Destroy()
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

local function feed(s, count)
    local place = s.place
    s.busy = true
    place.set("Busy", true)
    for i = 1, count do
        if s.gone then return end
        local pad, char = location(s)
        if pad ~= (s.nest and "Hatch" or "Feed") or s.stage == 1 then break end
        local stack = char:FindFirstChild("CarryStack")
        local item = stack and stack:FindFirstChild(tostring(#s.bag))
        if not item then break end
        local kind = table.remove(s.bag)
        s.bite = kind
        place.set("NextFood", s.bag[#s.bag] or "")
        local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
        local first = Dynasty.first(s)
        place.show("Throw", kind, hand and hand.Position or item:GetPivot().Position, now(), first)
        item:Destroy()
        place.set("Carried", #s.bag)
        task.wait(C.Bite)
        if s.gone then return end
        s.bite = nil
        local before = Progress.stats(s.xp, s.stage)
        local young = not Dynasty.ready(s)
        local gain, pay = Dynasty.meal(s, kind)
        place.set("XP", s.xp)
        if first then s.cheer = now() + C.Behaviour.Cheer end
        credits(s, pay)
        Milestones.mark(s, "FirstFeeding")
        local nextStage = C.stage(s.xp)
        local entered = nextStage ~= s.stage
        if entered then
            stage(s, nextStage)
            if nextStage >= 3 then Milestones.mark(s, "FirstAdult") end
            if nextStage >= 4 then Milestones.mark(s, "FirstEvolved") end
        end
        local after = Progress.stats(s.xp, s.stage)
        if after.Level > before.Level then place.tell("Level", after.Level, before.Level) end
        if Dynasty.grown(s) then place.tell("Unlock") end
        if entered then Kaiju.entered(s) end
        Facility.sync(s)
        s.dirty = true
        place.tell("Reward", kind, gain, pay)
        -- Fully grown: the rest of the food stays in hand for the next one.
        if young and Dynasty.ready(s) then place.tell("Grown") break end
        if i < count then task.wait(C.FeedInterval - C.Bite) end
    end
    if not s.gone then
        s.happy = now() + C.Behaviour.Satisfaction
        s.busy = false
        place.set("Busy", false)
    end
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
        if k == "Credits" then credits(s, -n) else Profiles.cargo(s, k, -n) end
    end
    if upgrade == "Field" then
        s.seed = nil
        s.place.set("Seed", "")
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
        if k == "Credits" then credits(s, -n) else Profiles.cargo(s, k, -n) end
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
    s.happy, s.untilTime, s.intent = 0, 0, nil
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
    if player:GetAttribute("Deployed") or not s.open or s.closing or s.lost or s.busy or now() - s.last < .14 then return end
    s.last = now()
    local pad, char = location(s)
    if not pad or pad ~= action or typeof(batch) ~= "boolean" then return end
    if pad == "Hatch" and upgrade == "Next" then
        release(s)
    elseif pad == "Hatch" and upgrade == "Guard" then
        if Dynasty.guard(s, expected) then s.dirty = true end
    elseif pad == "Hatch" and upgrade == "Feed" then
        -- The first bite. Asked for by name, so a double tap on the egg can never spend it during the film.
        if s.nest and s.stage == 2 and #s.bag > 0 then feed(s, 1) end
    elseif pad == "Hatch" and s.stage == 1 then
        Milestones.mark(s, "FirstEggInteraction")
        -- The first Kaiju of all brings its first meal along: the player feeds it before they learn to make food.
        if Dynasty.first(s) and #s.bag == 0 then
            s.bag[1] = "Raw"
            s.place.set("NextFood", "Raw")
            carry(s, char, s.place.world(Layout.Egg.Position))
            s.nest = true
            s.place.set("Nest", true)
        end
        -- Its look comes first: from now on it may show a mutation.
        s.stage = 2
        Dynasty.grown(s)
        stage(s, 2)
        Kaiju.entered(s)
        s.dirty = true
        Milestones.mark(s, if s.gen > 1 then "SecondHatch" else "FirstHatch")
    elseif pad == "Seeds" then
        local list = C.seeds(s.field, s.tier)
        local index = table.find(list, s.seed or list[1]) or 1
        Field.sow(s, list[index % #list + 1])
        s.dirty = true
        s.place.tell("Seeds", s.seed)
    elseif pad == "Research" and type(upgrade) == "string" then
        improve(s, upgrade, expected)
    elseif pad == "Supply" then
        local n = Processor.deposit(s, batch)
        if n > 0 then
            local stack = char:FindFirstChild("ResourceStack")
            if stack then stack:Destroy() end
            carry(s, char, nil, true)
            Processor.refresh(s)
            Milestones.mark(s, "FirstProcessorInput")
            s.place.tell("Supply", n)
        end
    elseif pad == "Collect" then
        local count = math.min(batch and C.CarryLimit or 1, #s.stock, C.CarryLimit - #s.bag)
        if count <= 0 then return end
        for _ = 1, count do gather(s, char, table.remove(s.stock)) end
        s.place.set("Stored", #s.stock)
        Processor.refresh(s)
    elseif pad == "Feed" and #s.bag > 0 then
        feed(s, batch and #s.bag or 1)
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
local function build(s, place)
    s.place = place
    Plots.open(place)
    Milestones.start(s, s.data)
    for k, v in {XP = s.xp, Materials = #s.materials, Mutated = 0, NextFood = s.bag[#s.bag] or "", Stored = 0,
        Carried = #s.bag, Busy = false, NextAt = 0, Mood = "Idle", Goal = Vector3.zero} do place.set(k, v) end
    credits(s, 0)
    Profiles.publish(s)
    s.cooked = Dynasty.night(s, s.data.left, os.time())
    Dynasty.publish(s)
    Field.apply(s, s.field)
    place.set("Stage", s.stage)
    machine(s)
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
    local ok, message = xpcall(build, debug.traceback, s, place)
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
    -- The Night Kitchen fills the rack, the Harvest Drone the hopper. Both also work during an attack.
    task.spawn(function()
        local due = 0
        while not s.gone do
            task.wait(.5)
            if s.gone then break end
            if s.pantry > 0 and Processor.serve(s, Dynasty.recipe(s)) then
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
        carry(s, char, nil, true)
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
    if s.cooked > 0 then place.tell("Night", s.cooked, Dynasty.recipe(s)) end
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
