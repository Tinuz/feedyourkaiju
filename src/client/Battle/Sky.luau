-- What flies over the town once the alarm has gone up: a helicopter that hangs round the Kaiju and jets that pass over it.
-- Like the soldiers they are only to be seen: no health, no damage, and the server does not know them.
-- Neither flies through a building: the helicopter turns back before a tower, a jet comes in over the lowest roofs.
local C = require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local Art = require(game.ReplicatedStorage.FeedYourKaijuShared.ArtTokens).Color
local Army = require(script.Parent.Parent.Army)
local v, up = Vector3.new, Vector3.yAxis
local rng = Random.new()
local Sky = {}
Sky.__index = Sky
-- Which places have an air force: the machine that stays, and the level of alarm that brings it and the jets.
local FORCE = {
    Town = {Copter = "Helicopter", Stay = 2, Jet = 3},
    Palmshore = {Copter = "Helicopter", Stay = 2, Jet = 3},
    Ironhaven = {Copter = "Helicopter", Stay = 2, Jet = 4},
    NovaPrime = {Copter = "Gunship", Stay = 2, Jet = 4},
}
local HIGH, WIDE, FAST, ROOM = 34, 58, 150, 10

function Sky.new(s, folder) return setmetatable({s = s, folder = folder, force = FORCE[s.key], jets = {}, middle = s.pos}, Sky) end
-- The straight line over the Kaiju with the lowest roofs under it, and how high those are.
function Sky:lane(): (number, number)
    local start, best, roof = rng:NextInteger(0, 7), 0, math.huge
    for i = 0, 7 do
        local yaw = (start + i) * math.pi / 8
        local way, high = CFrame.Angles(0, yaw, 0).LookVector, 0
        for far = -180, 180, 30 do high = math.max(high, self.s.stage:Tallest(self.s.pos + way * far, 24)) end
        if high < roof then best, roof = yaw, high end
    end
    return best + (if rng:NextNumber() < .5 then math.pi else 0), roof
end
function Sky:alarm(level)
    local force = self.force
    if not force then return end
    if level >= force.Stay and not self.heli then
        local heli = Army.make(force.Copter)
        if heli then
            heli.turn, heli.clock, heli.shot, heli.way, heli.high, heli.look, heli.turned = rng:NextNumber(0, 6), 0, 0, 1, HIGH, 0, -9
            heli.goal = HIGH
            heli.player:play("Idle")
            heli.m:PivotTo(CFrame.new(C.Origin + up * 300))
            heli.m.Parent = self.folder
            self.heli = heli
        end
    end
    if level >= force.Jet then
        local yaw, roof = self:lane()
        for i = 1, 2 do
            local jet = Army.make("Jet")
            if not jet then return end
            jet.yaw, jet.way = yaw, CFrame.Angles(0, yaw, 0).LookVector
            local side = jet.way:Cross(up)
            jet.at = -210 - i * 26
            jet.line = self.s.pos + side * (i * 24 - 36) + up * (math.max(HIGH + 14, roof + 12) + i * 3)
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
        heli.look -= dt
        if heli.look <= 0 then
            heli.look = .2
            local function roof(turn) return s.stage:Tallest(self.middle + C.forward(turn) * WIDE, ROOM) end
            local here, ahead = roof(heli.turn), roof(heli.turn + heli.way * .4)
            if ahead > HIGH - 8 and ahead > here + 3 and heli.clock - heli.turned > 1.2 then
                heli.way, heli.turned = -heli.way, heli.clock
                ahead = 0
            end
            heli.goal = math.max(HIGH, here + ROOM, ahead + ROOM)
        end
        heli.high += math.clamp(heli.goal - heli.high, -14 * dt, 48 * dt)
        heli.pace = (heli.pace or heli.way) + (heli.way - (heli.pace or heli.way)) * math.min(1, dt * 1.6)
        heli.turn += dt * .32 * heli.pace
        self.middle = self.middle:Lerp(s.pos, math.min(1, dt * .8))
        -- It comes in from far and high and settles round the Kaiju.
        local far = math.max(0, 1 - heli.clock / 4) ^ 2
        local at = C.Origin + self.middle + C.forward(heli.turn) * (WIDE + far * 170) + up * (heli.high + far * 90 + math.sin(heli.clock * 1.3) * 1.5)
        local look = C.Origin + s.pos + up * s.form.Height * .5
        heli.m:PivotTo(CFrame.lookAt(at, v(look.X, at.Y - 7, look.Z)) * CFrame.Angles(0, 0, -.16 * heli.pace))
        heli.player:step(dt)
        heli.shot += dt
        if heli.shot > 4.6 and far == 0 then
            heli.shot = 0
            local rockets = heli.Name == "Gunship"
            for i = 0, if rockets then 3 else 5 do
                self.after(b, i * (if rockets then .16 else .07), function()
                    if heli.m.Parent then self.fire(s, heli.muzzles[i % #heli.muzzles + 1].WorldPosition, rockets, i == 0) end
                end)
            end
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
