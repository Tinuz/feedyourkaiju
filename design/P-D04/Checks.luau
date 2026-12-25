-- Automatic checks for the progressive facility. Run on the server of a playtest: in Edit, require
-- can return modules from before the last change. Never touches a data store.
local src = game.ServerScriptService.FeedYourKaijuServer
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local F, P = require(shared.FeedingConfig), require(shared.Progression)
local Config, Layout = require(shared.FacilityConfig), require(shared.Layout)
local Profile = require(src.Profile)
local Modules, Build = require(src.Facility.Modules), require(src.Facility.Build)
local v = Vector3.new
local report, failures = {}, 0
local function check(name, fn)
    local ok, message = pcall(fn)
    if not ok then failures += 1 end
    table.insert(report, (ok and "PASS  " or "FAIL  ") .. name .. (message and "  |  " .. tostring(message) or ""))
end
local function world(state)
    return Config.facts(function(k) return state[k] end)
end

check("save format: migration, optional marks, unknown version refused", function()
    local old = Profile.normalize({version = 2, xp = 3250, field = 2, tier = 2, credits = 85, cargo = {Dense = 3, Core = 1},
        input = {"Organic", "Crystal"}, job = {input = "Cell"}, stock = {"Raw", "Titan"}, bag = {"DenseMeal", "Energized", "Mutagen"}})
    assert(old.stage == 4 and old.cargo.Core == 2 and old.cargo.Scrap == 4 and next(old.marks) == nil and old.playtime == 0)
    old.marks = {FirstHatch = 4.5, Broken = "x"}
    old.playtime = 12.5
    local again = Profile.normalize(old)
    assert(again.marks.FirstHatch == 4.5 and again.marks.Broken == nil and again.playtime == 12.5 and again.version == Profile.Version)
    assert(not pcall(Profile.normalize, {version = Profile.Version + 1, xp = 0}) and not pcall(Profile.normalize, {version = Profile.Version, xp = 0}) and not pcall(Profile.normalize, {version = 3, xp = 0}))
end)
check("save: retry, lease, crash-safe charge and job, marks survive a rejoin", function()
    local memory = {}
    function memory:UpdateAsync(_, fn)
        if self.fail then self.fail = false error("injected save fault") end
        local updated = fn(self.value)
        if updated then self.value = updated end
        return updated
    end
    local fake = {UserId = 9, SetAttribute = function(self, k, x) self[k] = x end, GetAttribute = function(self, k) return self[k] end}
    local s = assert(Profile.open(fake, memory))
    assert(not Profile.open(fake, memory), "second session must be locked out")
    s.xp, s.stage, s.storage, s.balance = 200, 2, true, 30
    s.marks, s.playtime, s.joined = {FirstHatch = 3}, 40, os.clock()
    s.flow, s.job = "Raw", {input = "Organic"}
    memory.fail = true
    assert(Profile.save(s, true))
    local back = assert(Profile.open(fake, memory))
    assert(back.xp == 200 and back.storage and back.balance == 30 and back.data.stock[1] == "Raw" and back.data.input[1] == "Organic")
    assert(back.data.marks.FirstHatch == 3 and back.data.playtime >= 40)
    local stale = table.clone(s)
    stale.closed, stale.xp = false, 8888
    assert(not Profile.save(stale, false) and memory.value.xp == 200, "stale session must not write")
end)
check("save: leaving while loading gives the save back untouched", function()
    local memory = {value = {version = 2, xp = 700, field = 1, tier = 2, credits = 40, cargo = {Scrap = 3}, input = {"Organic"}, bag = {"Raw"}, stock = {"Raw", "Raw"}}}
    function memory:UpdateAsync(_, fn)
        local updated = fn(self.value)
        if updated then self.value = updated end
        return updated
    end
    local s = assert(Profile.open({UserId = 10}, memory))
    assert(memory.value.owner == s.token)
    Profile.abandon(s)
    local limit = os.clock() + 5
    while next(Profile.active) and Profile.active[s.player] and os.clock() < limit do task.wait() end
    local d = memory.value
    assert(d.owner == nil and d.expires == 0, "the lease must be free")
    assert(d.xp == 700 and d.credits == 40 and d.cargo.Scrap == 3 and #d.stock == 3 and #d.input == 1, "nothing may get lost")
    -- An unreadable save is refused and stays as it was.
    memory.value = {version = 5, xp = 5}
    assert(not pcall(Profile.normalize, memory.value) and memory.value.version == 5 and memory.value.xp == 5)
end)
check("resources stay separated: the press takes plants, building takes dollars and alloy", function()
    for _, k in F.Cargo do assert(not F.Recipes[k]) end
    for _, which in {"Speed", "Storage"} do
        for k in P.offer(which, 1, 1, false, false).Cost do assert(k == "Credits") end
    end
    for tier = 1, 2 do
        for _, which in {"Field", "Processor"} do for k in P.offer(which, tier, tier, true, true).Cost do assert(k == "Credits" or k == "Scrap") end end
    end
end)
check("the next goal is always something the player can work on", function()
    local none = function() return 0 end
    local function goal(state, have) return Config.goal(world(state), have or none) end
    assert(goal({Stage = 2, XP = 20}).Name == "Adult Kaiju")
    assert(goal({Stage = 2, XP = 150}, function(k) return k == "Credits" and 100 or 0 end).Which == "Speed", "the Turbo Press comes first")
    assert(goal({Stage = 2, XP = F.limit(2)}).Name == "Grow up!" and goal({Stage = 3, XP = F.limit(3), Raids = 3}).Name == "Evolve!")
    -- An Adult that never fought has one goal, and the Workshop comes after it.
    local base = {Stage = 3, XP = 990, FieldTier = 1, Tier = 1, Speed = true, Storage = true, Raids = 0}
    assert(goal(base).Name == "Attack a city" and goal(base).Pad == "Deploy")
    base.Raids, base.Element = 1, "Core"
    assert(goal(base, function(k) return k == "Credits" and 240 or k == "Scrap" and 2 or k == "Core" and 5 or 0 end).Which == "Field")
    base.FieldTier = 2
    assert(goal(base, function(k) return k == "Credits" and 240 or k == "Scrap" and 3 or k == "Core" and 5 or 0 end).Which == "Processor")
    -- What a city gave goes to the station first, then the base, and back to the city when it has run out.
    local lava = function(k) return k == "Core" and 12 or k == "Credits" and 500 or k == "Scrap" and 10 or 0 end
    local won = {Stage = 3, XP = 600, Raids = 1}
    assert(goal(won, lava).Name == "Charge with Lava" and goal(won, lava).Pad == "Charge" and goal(won, lava).Element == "Core")
    won.Element = "Core"
    assert(goal(won, lava).Ready and goal(won, lava).Which, "something can be bought")
    assert(goal(won, function(k) return k == "Core" and 1 or 0 end).Name ~= "Get more Lava")
    assert(goal(won).Name == "Get more Lava" and goal(won).Pad == "Deploy" and goal(won).Ready)
    won.Element = "Mix"
    assert(goal(won, function(k) return k == "Core" and 9 or 0 end).Name == "Get more elements")
    assert(goal({Stage = 2, XP = 60, Raids = 4, Generation = 2, Peak = 3200}, lava).Name == "Choose its element")
    -- There is always a next one, also when the whole base stands.
    local done = {Stage = 4, XP = 3000, FieldTier = 3, Tier = 3, Speed = true, Storage = true, Raids = 9, Hunt = 0, Element = "Core"}
    assert(goal(done, function(k) return k == "Core" and 5 or 0 end).Name == "Titan")
    done.XP = F.limit(4)
    assert(goal(done).Name == "Win an attack" and goal(done).Pad == "Deploy")
    done.Hunt = 1
    assert(goal(done).Name == "Start the next egg" and goal(done).Pad == "Hatch")
end)
check("module tiers never go down while a player progresses", function()
    local last = {}
    local function step(state)
        local facts = world(state)
        for _, def in Config.Modules do
            local tier = Config.tier(def.Id, facts)
            assert(tier >= (last[def.Id] or 0), def.Id)
            last[def.Id] = tier
        end
    end
    local state = {Stage = 1, XP = 0, FieldTier = 1, Tier = 1, Speed = false, Storage = false, Raids = 0}
    step(state)
    for xp = 10, 3200, 10 do
        state.XP, state.Stage = xp, F.stage(xp)
        if xp == 200 then state.Speed = true elseif xp == 420 then state.Storage = true
        elseif xp == 600 then state.Raids = 1 elseif xp == 620 then state.Tier = 2 elseif xp == 640 then state.FieldTier = 2
        elseif xp == 1500 then state.Raids = 6 elseif xp == 2700 then state.Tier = 3 elseif xp == 2800 then state.FieldTier = 3 end
        step(state)
    end
    for _, def in Config.Modules do assert(last[def.Id] == #def.Tiers, def.Id .. " never reaches its last tier") end
end)
check("a new player sees no combat, workshop or research", function()
    local facts = world({Stage = 1, XP = 0})
    for _, id in {"Gate", "Intake", "Workshop", "Lab", "Storage", "Turbo"} do
        assert(Config.tier(id, facts) == 0 and not Config.site(id, facts), id)
    end
    assert(Config.goal(facts, function() return 0 end) == nil)
    local adult = world({Stage = 3, XP = 480, FieldTier = 1, Tier = 1})
    assert(Config.tier("Gate", adult) == 1, "the first attack may not need loot")
    for _, id in {"Intake", "Workshop", "Lab"} do assert(Config.tier(id, adult) == 0, id .. " comes with the first attack") end
end)

-- Geometry: every tier is built once in an isolated WorldModel.
local room = Instance.new("WorldModel")
local templates, counts = {}, {}
for _, def in Config.Modules do
    templates[def.Id] = {}
    for tier = 1, #def.Tiers do
        local b = Build.new(def.Id, tier)
        Modules[def.Id](b, tier)
        templates[def.Id][tier] = b.model
        local parts = 0
        for _, d in b.model:GetDescendants() do if d:IsA("BasePart") then parts += 1 end end
        counts[def.Id .. tier] = parts
    end
    task.wait()
end
local function solids(model, at, size)
    model.Parent = room
    local found = {}
    for _, part in room:GetPartBoundsInBox(at, size) do
        if part.CanCollide and not part:GetAttribute("Floor") then table.insert(found, part.Name) end
    end
    model.Parent = nil
    return found
end
check("all pads stay free to stand on, at every tier of every module", function()
    for id, tiers in templates do
        for tier, model in tiers do
            for name, pad in Layout.Pads do
                local hit = solids(model, CFrame.new(pad + v(0, 3.4, 0)), v(3.6, 5, 3.6))
                assert(#hit == 0, ("%s T%d blocks %s: %s"):format(id, tier, name, table.concat(hit, ",")))
            end
        end
    end
end)
check("no solid part inside the Kaiju at the charging station", function()
    -- Body boxes measured from the rigs, per unit of height, in the feeding frame.
    local cases = {{2, 0}, {2, 100}, {2, 479}, {3, 480}, {3, 1699}, {4, 1700}, {4, 3200}}
    for _, case in cases do
        local stage, xp = table.unpack(case)
        local form = F.Forms[stage]
        local _, scale = F.growth(stage, xp)
        local h = form.Height * scale
        local wide, front, back = h * .34, h * (stage == 2 and .4 or .36), h * .6
        local base = Layout.FeedFrame * CFrame.new(F.CenterX, h * .5 + 1, -3.15 - h * .42 + (front - back) / 2)
        for _, id in {"Habitat", "Hatchery", "Station"} do
            local tier = math.max(1, stage - 1)
            local hit = solids(templates[id][tier], base, v(wide * 2, h * .9, front + back))
            assert(#hit == 0, ("%s T%d, stage %d, %d XP: %s"):format(id, tier, stage, xp, table.concat(hit, ",")))
        end
    end
end)
check("the loop at home stays compact", function()
    local pads = Layout.Pads
    local field, station = (Layout.Crops[2] - pads.Supply).Magnitude, (pads.Supply - pads.Charge).Magnitude
    assert(field < 24 and station < 40)
    return ("plants to press %.0f, press to station %.0f studs"):format(field, station)
end)
check("four islands, turned towards the lagoon and clear of each other", function()
    assert(Layout.Slots == 4 and Layout.slot(0) == nil and Layout.slot(5) == nil)
    -- Every solid piece as a box on the map; the widest gap over 18 directions never exceeds the real distance.
    local lists, turns = {}, {}
    for i = 0, 17 do turns[i + 1] = v(math.cos(i * math.pi / 18), 0, math.sin(i * math.pi / 18)) end
    local function reach(o, way) return math.abs(o.x:Dot(way)) + math.abs(o.y:Dot(way)) + math.abs(o.z:Dot(way)) end
    for n = 1, 4 do
        local origin = Layout.slot(n)
        assert(origin:VectorToWorldSpace(Vector3.zAxis):Dot((-origin.Position).Unit) > .999, "slot " .. n .. " looks away from the lagoon")
        local b = Build.new("Coast", 1)
        Modules.coast(b, Layout.Coasts[n])
        Modules.foundation(b)
        Modules.wild(b)
        lists[n] = {}
        for _, part in b.model:GetDescendants() do
            -- The shallows are a thin round sheet of water.
            if part:IsA("BasePart") and part.Name ~= "Shallows" then
                local at, half = origin * part.CFrame, part.Size / 2
                table.insert(lists[n], {at = at.Position * v(1, 0, 1), x = at.RightVector * half.X, y = at.UpVector * half.Y, z = at.LookVector * half.Z, r = half.Magnitude})
            end
        end
        b.model:Destroy()
    end
    local least = math.huge
    for a = 1, 4 do for b = a + 1, 4 do
        for _, one in lists[a] do for _, other in lists[b] do
            local to = other.at - one.at
            if to.Magnitude - one.r - other.r >= least then continue end
            local gap = -math.huge
            for _, way in turns do gap = math.max(gap, math.abs(to:Dot(way)) - reach(one, way) - reach(other, way)) end
            least = math.min(least, gap)
        end end
    end end
    assert(least > 20, ("only %.0f studs between two coasts"):format(least))
    return ("at least %.0f studs of open water"):format(least)
end)
check("nature leaves every pad and route free on every coast", function()
    for n = 1, 4 do
        local b = Build.new("Coast", 1)
        Modules.coast(b, Layout.Coasts[n])
        Modules.foundation(b)
        for name, pad in Layout.Pads do
            local hit = solids(b.model, CFrame.new(pad + v(0, 3.4, 0)), v(3.6, 5, 3.6))
            assert(#hit == 0, ("%s blocks %s: %s"):format(Layout.Coasts[n], name, table.concat(hit, ",")))
        end
        b.model:Destroy()
    end
end)
check("combat: shields, one receipt per raid, relay armor, no loot in the processor", function()
    local Z, D, L, A = require(shared.Zones), require(src.Destruction), require(src.RaidLoot), require(src.Defense)
    local arena = require(shared.AttackWorlds.Arena).of("Town")
    local s = {zone = Z.ById.Town, key = "Town", arena = arena, threat = 1, rules = require(shared.Threat).rules(1), twist = {}, sites = {}, pos = arena.Start, dead = 0, level = 5,
        profile = {data = {}, cargo = {Scrap = 0, Cell = 0, Core = 0, Module = 0}, known = {}, balance = 0, raids = 1, research = {Salvage = 0}, threat = {Village = 1, Town = 1}, hunt = 0}, cash = 40, ticket = "session_1", bag = {Scrap = 2, Module = 1}, player = Instance.new("Folder")}
    D.populate(s)
    -- A building behind a shield takes nothing until its grid is down.
    local hall
    for _, site in s.sites do if site.guard then hall = site break end end
    assert(hall and hall.max > 0 and D.hit(s, hall, 5000).shield == hall.guard and hall.hp == hall.max)
    assert(D.hit(s, s.sites[hall.guard], 5000).hp == 0 and D.hit(s, hall, 5000).hp == 0 and s.dead == 2)
    assert(not D.hit(s, hall, 5000), "a ruin takes nothing")
    assert(L.settle(s, "Defeated").total.Scrap == 2)
    s.settled = false
    assert(not L.settle(s, "Extracted") and s.profile.cargo.Module == 1)
    s.ticket = "session_2"
    assert(L.settle(s, "Extracted").total.Scrap >= 2 and not L.settle(s, "Extracted") and s.profile.balance == 80, s.profile.balance)
    s.player:Destroy()
    s.units, s.serial, s.pos, s.yaw, s.form = {}, 0, arena.Start, arena.Yaw, P.stats(2400, 4)
    local ahead = require(shared.RampageConfig).forward(s.yaw)
    s.notify, s.onKill, s.kills = function() end, function() end, 0
    for i, k in {"Heavy", "Relay"} do
        assert(A.spawn(s, k, 0))
        s.units[i].pos = s.pos + ahead * (i == 1 and 10 or 21)
    end
    A.step(s, 1, s.notify)
    assert(s.units[1].guarded)
    A.strike(s, 1, ahead)
    local reduced = 116 - s.units[1].hp
    s.units[2] = nil
    A.step(s, 1.1, s.notify)
    A.strike(s, 1, ahead)
    assert(not s.units[1].guarded and 116 - s.units[1].hp > 2 * reduced)
    local place = {set = function() end, get = function() end, origin = CFrame.identity, bufferFolder = Instance.new("Folder"), modules = {}}
    local fake = {place = place, materials = {"Organic", "Organic"}, tier = 3, field = 1, input = {}, stock = {}, spec = F.machine(3)}
    local Processor = require(src.Processor)
    for _, k in F.Cargo do assert(not Processor.receive(fake, k)) end
    assert(#fake.input == 0 and Processor.deposit(fake, true) == 2 and fake.input[1].Name == "Organic" and #fake.materials == 0)
end)
local function total(tiers)
    local n = 0
    for id, tier in tiers do n += counts[id .. tier] end
    return n
end
table.insert(report, ("INFO  parts: outpost %d, operations %d, complete %d"):format(
    total({Grounds = 1, Habitat = 1, Hatchery = 1, Field = 1, Processor = 1, Station = 1}),
    total({Grounds = 2, Habitat = 2, Hatchery = 2, Field = 1, Processor = 1, Station = 2, Storage = 1, Turbo = 1, Gate = 1, Intake = 1, Workshop = 1}),
    total({Grounds = 3, Habitat = 3, Hatchery = 3, Field = 3, Processor = 3, Station = 3, Storage = 1, Turbo = 1, Gate = 2, Intake = 2, Workshop = 3, Lab = 2})))
for _, tiers in templates do for _, model in tiers do model:Destroy() end end
room:Destroy()
table.insert(report, failures == 0 and "ALL PASS" or failures .. " FAILED")
return table.concat(report, "\n")
