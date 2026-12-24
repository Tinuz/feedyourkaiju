-- What flies over the town once the alarm has gone up: a helicopter that circles the Kaiju and jets that pass over it.
-- Like the soldiers they are only to be seen: no health, no damage, and the server does not know them.
local C = require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local Art = require(game.ReplicatedStorage.FeedYourKaijuShared.ArtTokens).Color
local Army = require(script.Parent.Parent.Army)
local v, up = Vector3.new, Vector3.yAxis
local rng = Random.new()
local Sky = {}
Sky.__index = Sky
-- Which areas have an air force, and from which level of alarm.
local FORCE = {Town = {Helicopter = 2, Jet = 3}}
local HIGH, WIDE, FAST = 34, 58, 150

function Sky.new(s, folder) return setmetatable({s = s, folder = folder, force = FORCE[s.key], jets = {}, middle = s.pos}, Sky) end
function Sky:alarm(level)
    local force = self.force
    if not force then return end
    if level >= force.Helicopter and not self.heli then
        local heli = Army.make("Helicopter")
        if heli then
            heli.turn, heli.clock, heli.shot = rng:NextNumber(0, 6), 0, 0
            heli.player:play("Idle")
            heli.m:PivotTo(CFrame.new(C.Origin + up * 300))
            heli.m.Parent = self.folder
            self.heli = heli
        end
    end
    if level >= force.Jet then
        for i = 1, 2 do
            local jet = Army.make("Jet")
            if not jet then return end
            local yaw = if i == 1 then rng:NextNumber(0, 6) else self.jets[#self.jets].yaw
            jet.yaw, jet.way = yaw, CFrame.Angles(0, yaw, 0).LookVector
            local side = jet.way:Cross(up)
            jet.at = -210 - i * 26
            jet.line = self.s.pos + side * (i * 24 - 36) + up * (HIGH + 14 + i * 3)
            jet.m:PivotTo(CFrame.new(C.Origin + up * 300))
            jet.m.Parent = self.folder
            table.insert(self.jets, jet)
        end
        self.boom = false
    end
end
function Sky:step(dt)
    local s, b = self.s, self.s.battle
    if dt <= 0 then return end
    local heli = self.heli
    if heli then
        heli.clock += dt
        heli.turn += dt * .32
        self.middle = self.middle:Lerp(s.pos, math.min(1, dt * .8))
        -- It comes in from far and high and settles in its circle.
        local far = math.max(0, 1 - heli.clock / 4) ^ 2
        local at = C.Origin + self.middle + C.forward(heli.turn) * (WIDE + far * 170) + up * (HIGH + far * 50 + math.sin(heli.clock * 1.3) * 1.5)
        local look = C.Origin + s.pos + up * s.form.Height * .5
        heli.m:PivotTo(CFrame.lookAt(at, v(look.X, at.Y - 7, look.Z)) * CFrame.Angles(0, 0, -.16))
        heli.player:step(dt)
        heli.shot += dt
        if heli.shot > 4.6 and far == 0 then
            heli.shot = 0
            for i = 0, 5 do self.after(b, i * .07, function() if heli.m.Parent then self.fire(s, heli.muzzles[1].WorldPosition, false, i == 0) end end) end
        end
    end
    for i = #self.jets, 1, -1 do
        local jet = self.jets[i]
        jet.at += dt * FAST
        local at = C.Origin + jet.line + jet.way * jet.at
        jet.m:PivotTo(CFrame.new(at) * CFrame.Angles(0, jet.yaw, 0))
        jet.puff = (jet.puff or 0) + dt
        if jet.puff > .03 / b.density and math.abs(jet.at) < 190 then
            jet.puff = 0
            for _, name in {"ExhaustL", "ExhaustR"} do
                b.pool.add("Puff", {at = jet.m.Rig.Base[name].WorldPosition, size = 1.1, grow = 2.4, life = .7, color = Art.Feed, cool = Art.Paper, hot = .12, clear = .25, stay = .2})
            end
        end
        if not self.boom and jet.at > -60 then
            self.boom = true
            b.sound.play("Launch", at, 1.3, .5)
        end
        if jet.at > 260 then
            jet.m:Destroy()
            table.remove(self.jets, i)
        end
    end
end

return Sky
