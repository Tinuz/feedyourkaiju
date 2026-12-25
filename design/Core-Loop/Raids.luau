-- Plays attacks with the real server code (Rampage, Defense, Destruction, RaidLoot, Dynasty) on a virtual clock:
-- hundreds of fights in seconds. Only the network, the save and the world around it are stand-ins.
-- Run in Edit from a clone inside FeedYourKaijuServer; needs Script.Source, so never in a live game.
local server = game.ServerScriptService.FeedYourKaijuServer
-- A fresh copy: Edit keeps modules in memory from before the last change.
local shared = game.ReplicatedStorage.FeedYourKaijuShared:Clone()
shared.Name = "Shared"
shared.Parent = script
local P, T, Z, F = require(shared.Progression), require(shared.Threat), require(shared.Zones), require(shared.FeedingConfig)
local RC, Arena = require(shared.RampageConfig), require(shared.AttackWorlds.Arena)
local Generator, Stats = require(shared.Kaiju.Generator), require(shared.Kaiju.StatCalculator)
local Raids = {}
-- An ordinary Kaiju, and one of a given category with ordinary traits: who.dna. species: Voltide without one.
function Raids.dna(category, species)
    local dna = Generator.roll(Generator.compile(require(shared.Kaiju.GenerationProfiles).ById.Starter), 1, 1, 1)
    dna.category, dna.species = category, species or dna.species
    for id in dna.potential do dna.potential[id] = 1000 end
    return dna
end
Raids.plain = Raids.dna(1)

local function build()
    local box = Instance.new("Folder")
    shared.Parent = box
    local function module(name, source)
        local m = Instance.new("ModuleScript")
        m.Name, m.Source, m.Parent = name, source, box
        return m
    end
    local Stub = require(module("Stub", [[
        local Stub = {t = 0, handler = nil, beat = nil, inbox = nil}
        Stub.remote = {FireClient = function(_, player, ...) Stub.inbox(player, ...) end}
        Stub.remote.OnServerEvent = {Connect = function(_, fn) Stub.handler = fn end}
        function Stub.clock() return Stub.t end
        function Stub.step(fn) Stub.beat = fn end
        function Stub.skip() end
        return Stub]]))
    module("Profile", [[
        local P = {active = {}}
        function P.discover(s, k) local new = not s.known[k] s.known[k] = true return new end
        function P.cargo(s, k, n) s.cargo[k] += n end
        function P.money(s, n) s.balance += n return true end
        return P]])
    module("Facility", "return {sync = function() end}")
    module("Milestones", "return {mark = function() end, count = function() end}")
    module("Battlefield", "local function none() end return {has = function() return true end, enter = none, follow = none, leave = none}")
    local function source(name)
        local text = server[name].Source:gsub("os%.clock%(%)", "Stub.clock()")
            :gsub("game%.ReplicatedStorage%.FeedYourKaijuShared", "script.Parent.Shared"):gsub("storage%.FeedYourKaijuShared", "script.Parent.Shared")
        return "local Stub=require(script.Parent.Stub)\n" .. text
    end
    -- The genetics of the server, as they are: one folder deeper than the rest.
    local nest = Instance.new("Folder")
    nest.Name, nest.Parent = "Kaiju", box
    for _, name in {"GenerationService", "Persistence", "DiscoveryService"} do
        local m = module(name, (server.Kaiju[name].Source:gsub("game%.ReplicatedStorage%.FeedYourKaijuShared", "script.Parent.Parent.Shared"):gsub("storage%.FeedYourKaijuShared", "script.Parent.Parent.Shared")))
        m.Parent = nest
    end
    for _, name in {"Destruction", "Defense", "RaidLoot", "Dynasty"} do module(name, source(name)) end
    local round = source("Rampage")
    local function swap(from, to)
        local a, b = round:find(from, 1, true)
        assert(a, from)
        round = round:sub(1, a - 1) .. to .. round:sub(b + 1)
    end
    swap('Instance.new("RemoteEvent")', "Stub.remote")
    swap("Players.PlayerRemoving:Connect(", "Stub.skip(")
    swap('game:GetService("RunService").Heartbeat:Connect(', "Stub.step(")
    module("Rampage", round .. "\nreturn true")
    box.Parent = server
    require(box.Rampage)
    return Stub, require(box.Profile), box
end

-- One Kaiju as a session: xp of the one at home, its look, and the research that counts in a fight.
local function session(who, player)
    local s = {player = player, token = "sim", place = {set = function() end}, known = {}, cargo = {}, data = {}, balance = 0, raids = who.raids or 1, rest = {},
        xp = who.xp, stage = F.stage(who.xp), gen = 1, kaiju = {id = "sim", owner = 1, created = 0, dna = who.dna or Raids.plain}, titans = {}, strain = who.strain or "Tide", diet = {}, log = {}, town = true,
        research = {Might = who.might or 0, Armor = who.armor or 0, Salvage = who.salvage or 0}, threat = {}, hunt = 0}
    for _, k in F.Cargo do s.cargo[k] = 0 end
    for _, zone in Z.Order do s.threat[zone] = 999 end
    return s
end

-- Returns a function fight(who, zone, threat, skill, goal) -> result, seconds, power.
function Raids.open(Fight)
    local Stub, Profile, box = build()
    local n = 0
    local function fight(who, zone, threat, skill, goal)
        n += 1
        local human = {Health = 100}
        local root = {Parent = nil, Anchored = false}
        local char = {Humanoid = human}
        function char:FindFirstChild() return root end
        function char:FindFirstChildOfClass() return human end
        root.Parent = char
        local player = {Parent = true, Character = char, UserId = 1}
        function player:SetAttribute() end
        local home = session(who, player)
        Profile.active[player] = home
        local view, result
        Stub.inbox = function(_, op, id, a, b, c, d, e, _, species)
            if op == "Begin" then
                local form, field = RC.profile(a, b, species), Arena.of(d)
                view = {id = id, pos = field.Start, yaw = field.Yaw, hp = c, max = c, reach = form.Reach, body = form.Radius, key = d, down = {}, drops = {}, units = {}, started = Stub.t, trait = home.strain}
            elseif op == "Pose" then view.pos, view.yaw = a, b
            elseif op == "Defense" then view.units, view.hp, view.level = a, b, c
            elseif op == "Heal" then view.hp += a
            elseif op == "Drop" then view.drops[a] = c
            elseif op == "Pickup" then view.drops[a] = nil
            elseif op == "Impact" then for _, h in b do if h.hp <= 0 then view.down[h.id] = true end end
            elseif op == "Scorch" then for _, h in a do if h.hp <= 0 then view.down[h.id] = true end end
            elseif op == "End" then result = a end
        end
        Stub.t += 10
        Stub.handler(player, "Deploy", 0, zone, {threat = threat, fighter = "Current"})
        assert(view, "not deployed")
        Stub.handler(player, "Ready", view.id)
        local begin, think = Stub.t, 0
        local function send(op, ...) Stub.handler(player, op, view.id, ...) end
        while not result and Stub.t - begin < 240 do
            Stub.t += 1 / 30
            local seen = {}
            for _, unit in view.units do seen[unit.id] = unit end
            if Stub.t >= think then
                think = Stub.t + .066
                -- The Guardian leaves the list when it falls.
                for _, unit in view.units do if unit.kind == "Guardian" then view.boss = true end end
                if view.boss and not view.guardian then
                    local alive = false
                    for _, unit in view.units do alive = alive or unit.kind == "Guardian" end
                    view.guardian = not alive
                end
                Fight.act(view, Stub.t, send, skill, goal)
            end
            Stub.beat(1 / 30)
        end
        Profile.active[player] = nil
        return result, Stub.t - begin, P.stats(who.xp, home.stage, P.boost(Stats.traits(home.kaiju.dna, who.xp), 1, who.might or 0, who.armor or 0), home.kaiju.dna.species).Score, view
    end
    return fight, function() box:Destroy() end
end

return Raids
