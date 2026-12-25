-- Server side of play.py. Only on a test save: opens every place for this session and lets the attributes FxBody
-- ("Voltide 2 1.16": species, 1 Adult or 2 Evolved, scale), FxHP, FxFoes ("Heavy,Relay") and FxQuiet of the player decide who fights.
-- Stays in the game as a script: connections of a script that is removed stop working.
local srv = game.ServerScriptService.FeedYourKaijuServer
local Dynasty, Defense, Profile = require(srv.Dynasty), require(srv.Defense), require(srv.Profile)
local RC = require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local p = game.Players:GetPlayers()[1]
local limit = os.clock() + 20
while not Profile.active[p] and os.clock() < limit do task.wait(.2) end
local profile = Profile.active[p]
if not profile then return script:SetAttribute("State", "no session") end
-- Kept out of the save: the levels go back as soon as the round has begun.
local own, town = table.clone(profile.threat), profile.town
local fighter, escalate = Dynasty.fighter, Defense.escalate
Dynasty.fighter = function(s, pick)
    local body = p:GetAttribute("FxBody")
    if not body then return fighter(s, pick) end
    local species, form, scale = body:match("(%a+) (%d) ([%d%.]+)")
    local f = RC.profile(tonumber(form), tonumber(scale), species)
    f.HP, f.Resist, f.Level, f.Score, f.Access, f.Next = p:GetAttribute("FxHP") or 4000, .1, 1, 0, 1, 1
    return f, "Tide/Wild", tonumber(form), "Current", species
end
-- Rounds follow each other at once: nobody rests here.
function Dynasty.rested() return true end
local met = {}
Defense.escalate = function(s, t)
    local list = p:GetAttribute("FxFoes")
    if list and not met[s] then
        met[s] = true
        s.level, s.pending = 5, string.split(list, ",")
        s.notify("Level", 5)
    end
    if p:GetAttribute("FxQuiet") then
        table.clear(s.units) table.clear(s.pending)
        s.nextSpawn = t + 9
        return
    end
    return escalate(s, t)
end
local remote = game.ReplicatedStorage.Rampage
remote.OnServerEvent:Connect(function(who, op, _, a, b)
    if op == "FxQuiet" then who:SetAttribute("FxQuiet", a)
    elseif op == "FxFoes" then who:SetAttribute("FxFoes", a)
    elseif op == "FxBody" then who:SetAttribute("FxBody", a) who:SetAttribute("FxHP", b)
    elseif op == "FxOpen" then
        profile.town = a or town
        for zone, level in own do profile.threat[zone] = if a then 5 else level end
    end
end)
script:SetAttribute("State", "hooked")
