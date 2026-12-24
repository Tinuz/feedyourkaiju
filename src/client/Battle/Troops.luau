-- The soldiers. They jump out beside a vehicle, take up their places and fire along. They are there to be seen: their
-- fire does no damage, they have no health and the server does not know them. When the Kaiju steps near, strikes or a wreck
-- blows up beside them, the physics takes over (shared/Ragdoll): they fly, tumble, get up again and run for it.
local Input = game:GetService("UserInputService")
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local C = require(shared.RampageConfig)
local Ragdoll = require(shared.Ragdoll)
local Army = require(script.Parent.Parent.Army)
local v, up = Vector3.new, Vector3.yAxis
local flat = v(1, 0, 1)
local rng = Random.new()
local Troops = {}
Troops.__index = Troops
-- Who jumps out: in the metropolis the army wears another uniform.
local ELITE = {NovaPrime = "Elite"}

function Troops.new(s, folder)
    local few = Input.TouchEnabled and not Input.MouseEnabled
    return setmetatable({s = s, folder = folder, list = {}, most = if few then 5 else 12, squad = if few then 2 else 4, thrown = 0}, Troops)
end
function Troops:free(p, pad) return self.s.stage:Free(p, pad) end
function Troops:path(a, b)
    for i = 1, 6 do if not self:free(a:Lerp(b, i / 6), .8) then return false end end
    return true
end
-- The height of the ground under a place in the round.
function Troops:ground(p) return self.s.stage:Floor(C.Origin + p) end
-- A squad gets out beside its vehicle.
function Troops:land(u)
    local s = self.s
    for i = 1, self.squad do
        if #self.list >= self.most then return end
        local from, goal
        for _ = 1, 12 do
            local turn = rng:NextNumber(0, math.pi * 2)
            local at = u.pos + C.forward(turn) * rng:NextNumber(3.5, 5)
            local to = u.pos + C.forward(turn + rng:NextNumber(-.5, .5)) * rng:NextNumber(7, 13)
            if (to - s.pos).Magnitude > s.form.Radius + 11 and self:free(at, .8) and self:path(at, to) then
                from, goal = at, to
                break
            end
        end
        if not from then continue end
        local man = Army.make(ELITE[s.key] or i == 4 and "Rocketeer" or "Soldier")
        if not man then return end
        man.pos, man.goal, man.state, man.clock, man.wait = from, goal, "Run", 0, rng:NextNumber(.2, 1.6)
        man.yaw = 0
        man.m:PivotTo(CFrame.new(C.Origin + s.arena:Lift(from)))
        man.m.Parent = self.folder
        man.player:play("Run")
        man.player.Time = rng:NextNumber()
        table.insert(self.list, man)
    end
end
-- push: studs a second, away from `at` and up.
function Troops:throw(man, at, push)
    if man.state == "Down" or man.state == "Up" then return end
    man.state, man.clock = "Down", 0
    self.thrown += 1
    local way = (C.Origin + man.pos - at) * flat
    way = if way.Magnitude > .1 then way.Unit else C.forward(rng:NextNumber(0, 6))
    Ragdoll.fall(man.m, man.data, way * push * rng:NextNumber(.7, 1.1) + up * push * rng:NextNumber(.7, 1.15), 1)
end
-- An explosion, or whatever else sweeps everybody near it off his feet.
function Troops:blow(at, radius, push)
    for _, man in self.list do
        local far = ((C.Origin + man.pos - at) * flat).Magnitude
        if far < radius then self:throw(man, at, push * (1.15 - far / radius * .5)) end
    end
end
-- An attack of the Kaiju, with the reach it has for enemies.
function Troops:strike(index, at)
    local s = self.s
    local def, ahead = C.Attacks[index], C.forward(s.yaw)
    local reach, wide = def.Range * s.form.Reach, def.Width * s.form.Reach
    if index == 2 then
        self:blow(at + ahead * reach, wide, 40)
        return
    end
    for _, man in self.list do
        local d = (C.Origin + man.pos - at) * flat
        local along = d:Dot(ahead)
        if along > -2 and along < reach + 2 and (d - ahead * along).Magnitude < wide + 1.5 then self:throw(man, at, 34) end
    end
end

local function walk(man, goal, speed, dt)
    local way = (goal - man.pos) * flat
    if way.Magnitude < .3 then return true end
    man.pos += way.Unit * math.min(way.Magnitude, speed * dt)
    man.yaw = math.atan2(-way.X, -way.Z)
    return false
end
function Troops:step(dt)
    local s = self.s
    if dt <= 0 then return end
    for i = #self.list, 1, -1 do
        local man = self.list[i]
        man.clock += dt
        local near = ((man.pos - s.pos) * flat).Magnitude
        if man.state ~= "Down" and man.state ~= "Up" and near < s.form.Radius + 1.5 then
            -- Under its feet: whoever stands there is kicked aside.
            self:throw(man, C.Origin + s.pos, 26 + s.form.Height * .35)
        end
        if man.state == "Down" then
            local hips = man.m.Rig.Hips.Position
            man.pos = (hips - C.Origin) * flat
            local floor = self:ground(man.pos)
            local lost = hips.Y < floor - 12
            if lost then
                man.m:Destroy()
                table.remove(self.list, i)
            elseif man.clock > 2.6 and hips.Y < floor + 3 and near > s.form.Radius + 4 then
                man.state, man.clock = "Up", 0
                Ragdoll.rise(man.m, man.data, .7)
            elseif man.clock > 8 then man.state, man.clock = "Gone", 0 end
            continue
        elseif man.state == "Up" then
            if man.clock > .8 then
                man.state, man.clock, man.turn = "Flee", 0, 0
                man.pos = (man.m:GetPivot().Position - C.Origin) * flat
                man.player:play("Run", .2)
                man.player.Rate = 1.5
            end
            continue
        elseif man.state == "Gone" then
            for _, mesh in man.m.Body:GetChildren() do mesh.Transparency = math.min(1, man.clock / .6) end
            if man.clock > .6 then
                man.m:Destroy()
                table.remove(self.list, i)
            end
            continue
        elseif man.state == "Run" then
            if walk(man, man.goal, man.clips.Run.Speed, dt) then
                man.state, man.clock = "Stand", 0
                man.player:play("Idle", .2)
            end
        elseif man.state == "Stand" then
            local way = s.pos - man.pos
            man.yaw = math.atan2(-way.X, -way.Z)
            if man.clock > man.wait and near < 75 then
                man.state, man.clock, man.fired = "Fire", 0, false
                man.player:play("Attack", .15)
            end
        elseif man.state == "Fire" then
            local clip = man.clips.Attack
            if not man.fired and man.clock >= clip.Hit then
                man.fired = true
                self.fire(s, man.muzzles[1].WorldPosition, man.Name == "Rocketeer")
            end
            if man.clock >= clip.Length then
                man.state, man.clock, man.wait = "Stand", 0, rng:NextNumber(.4, 2.2)
                man.player:play("Idle", .2)
            end
        elseif man.state == "Flee" then
            -- Away from it, and round what stands in the way.
            if man.clock > (man.turn or 0) then
                man.turn = man.clock + .35
                local way = (man.pos - s.pos) * flat
                local away = math.atan2(way.X, -way.Z)
                man.way = C.forward(away)
                for _, by in {0, .7, -.7, 1.4, -1.4, 2.2, -2.2} do
                    if self:path(man.pos, man.pos + C.forward(away + by) * 7) then
                        man.way = C.forward(away + by)
                        break
                    end
                end
            end
            walk(man, man.pos + man.way * 5, man.clips.Run.Speed * 1.5, dt)
            if man.clock > 3.4 then man.state, man.clock = "Gone", 0 end
        end
        man.m:PivotTo(CFrame.new(C.Origin + s.arena:Lift(man.pos)) * CFrame.Angles(0, man.yaw, 0))
        man.player:step(dt)
    end
end

return Troops
