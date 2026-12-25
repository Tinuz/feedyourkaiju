-- A street that reacts. One stage per world: on a normal day it moves the people, the pigeons and the wind; in an attack
-- it directs the panic. Everything is drawn on the client of the player and nothing here decides about damage or loot, so
-- the game can drive it with what it already knows:
--   local stage = Panic.new(world, data, life, tokens, judged)     judged: the buildings wait for the server, see Wreck:Judge
--   stage:Begin(now)                               the attack starts, the alarm follows a moment later
--   stage:SetKaiju(x, y, z, yaw, radius, speed)    every frame
--   stage:Impact(1..3, from, dir, reach, damage)   when a blow lands: Claw Rift, Quake Slam, Storm Break
--   stage:Stomp(x, z, height) / stage:Roar(at)     a foot lands / a roar
--   stage:Step(dt, camera)                         every frame, before the picture is drawn
--   stage:Reset()                                  the whole street as it was
local GuiService = game:GetService("GuiService")

local Crowd = require(script.Crowd)
local Dolls = require(script.Dolls)
local Ground = require(script.Ground)
local Traffic = require(script.Traffic)
local Wreck = require(script.Wreck)
local Wind = require(script.Wind)
local Birds = require(script.Birds)
local Noise = require(script.Noise)
local Fx = require(script.Fx)

local Panic = {}
Panic.__index = Panic
Panic.Cars = Traffic.Cars

local rng = Random.new()
local sqrt, max, min = math.sqrt, math.max, math.min

-- What differs per world. People: how many bodies there are to go round. Cars: spare ones for an attack. Drift: what the
-- wind carries through the street: kind, colour, size.
local WORLD = {
    Village = {People = 46, Bodies = 116, Cars = {"Pickup", "Van", "CarBlue", "CarRed"}, Extra = 11, Dust = "Sand", Flags = {"Barn", "Porch", "Rail"}, Pennants = 0, Flocks = 2, Wind = .35, Kites = {On = {"^FenceRail"}, Colors = {"Barn", "Rail", "Paper"}, Count = 3, Apart = 80, Long = 24, Size = 1.3}, Drift = {{"leaf", "Leaf", 1}, {"leaf", "Wheat", .8}, {"leaf", "Sunleaf", .9}}},
    Town = {People = 60, Bodies = 144, Cars = {"CarBlue", "CarRed", "Van", "CarWhite", "Taxi", "Pickup", "CarGreen", "Bus"}, Extra = 15, Dust = "Ceramic", Flags = {"Barn", "Porch", "River", "Rail"}, Pennants = 5, Flocks = 3, Wind = 2.5, Banners = 12, Kites = {On = {"^PicketFence", "^Hedge", "^Bench"}, Colors = {"Barn", "Rail", "Paper"}, Count = 5, Apart = 45, Long = 23, Size = 1.3}, Drift = {{"leaf", "Leaf", 1}, {"leaf", "Sunleaf", .9}, {"leaf", "Peach", .8}}},
    Palmshore = {People = 64, Bodies = 148, Cars = {"CarWhite", "Taxi", "CarBlue", "CarRed", "Van", "Bus", "CarGreen"}, Extra = 15, Dust = "Sand", Flags = {"Peach", "Mint", "Lilac", "Paper"}, Pennants = 3, Flocks = 3, Wind = .5, Banners = 16, Kites = {On = {"^Railing"}, Colors = {"Bloom", "Rail", "Barn"}, Count = 5, Apart = 50, Long = 26, Size = 1.4}, Drift = {{"leaf", "Bloom", .7}, {"leaf", "Sunleaf", 1}, {"leaf", "Peach", .7}}},
    Ironhaven = {People = 64, Bodies = 148, Cars = {"Taxi", "CarWhite", "Van", "CarBlue", "Truck", "Taxi", "CarRed", "Bus"}, Extra = 15, Dust = "Haze", Flags = {"Bridge", "Paper", "Rail"}, Pennants = 3, Long = 45, Flocks = 3, Wind = 2.4, Banners = 20, Steam = true, Drift = {{"paper", "Paper"}, {"leaf", "Leaf", 1}, {"paper", "Ceramic"}}},
    NovaPrime = {People = 60, Bodies = 144, Cars = {"NovaPod"}, Extra = 13, Dust = "Lilac", Flags = {"Charge", "Bloom", "Paper"}, Bands = {"Paper", "Rail", "Bloom"}, Pennants = 0, Flocks = 2, Wind = .35, Banners = 24, Ribbons = 14, Kites = {On = {"^NovaMast"}, Colors = {"Charge", "Bloom", "Paper"}, Count = 5, Apart = 55, Long = 34, Size = 1.9, Light = true}, Steam = true, Drift = {{"light", "Ice"}, {"light", "Bloom"}, {"leaf", "Bloom", .8}}},
}

function Panic.new(world: Model, data, life, tokens, judged: boolean?)
    local W = WORLD[data.Id]
    local self = setmetatable({World = world, Data = table.clone(data), Life = life, Tokens = tokens, Cast = game:GetService("ReplicatedStorage"):WaitForChild("WorldCast"), Judged = judged,
        Origin = CFrame.new(data.Origin[1], data.Origin[2], data.Origin[3]), Attack = false, Alarm = false, Reach = 0, Time = 0, Quake = 0,
        Eye = Vector3.new(data.Origin[1], 20, data.Origin[3]), Ahead = -Vector3.zAxis, People = W.People, Set = W, CarNames = W.Cars, Pennants = W.Pennants, Calls = 0, Beat = 0, Next = 0, Tally = {Thrown = 0, Crashes = 0}}, Panic)
    self.Data.Wind = W.Wind
    self.DustColor = tokens.Color[W.Dust]
    self.FlagColors = {}
    for i, name in W.Flags do self.FlagColors[i] = tokens.Color[name] end
    if W.Bands then
        self.Bands = {}
        for i, name in W.Bands do self.Bands[i] = tokens.Color[name] end
    end
    self.Path = function(m) m.Loose = true; return life.Path(m) end
    self.Kaiju = {X = 0, Y = 0, Z = 1e5, DX = 0, DZ = -1, Radius = 5, Speed = 0, VX = 0, VZ = 0}
    self.Folder = Instance.new("Folder")
    self.Folder.Name = "Panic"
    self.Ground = Ground.new(world)
    -- The streets as loose pieces, to know which way one runs at any place.
    self.Lines = {}
    for _, route in data.Routes do
        for i = 1, #route.Points - 3, 2 do
            local x, z = route.Points[i] + data.Origin[1], route.Points[i + 1] + data.Origin[3]
            local dx, dz = route.Points[i + 2] - route.Points[i], route.Points[i + 3] - route.Points[i + 1]
            local m = sqrt(dx * dx + dz * dz)
            if m > .5 then table.insert(self.Lines, {x, z, dx / m, dz / m, m}) end
        end
    end
    -- How far from the middle of the street the pavements lie: where the people of the plan walk.
    self.Pavement = self:Curb()
    self.Wind = Wind.new(self)
    self.Fx = Fx.new(self)
    self.Dolls = Dolls.new(14, self.Folder)
    self.Wreck = Wreck.new(self)
    self.Traffic = Traffic.new(self)
    self.Crowd = Crowd.new(self, W.Bodies)
    self.Birds = Birds.new(self, W.Flocks)
    self.Noise = Noise.new(self)
    self.Extra = W.Extra
    self.Doors = self:Entrances()
    self:Beacons()
    self.Look = RaycastParams.new()
    self.Look.FilterType = Enum.RaycastFilterType.Include
    self.Look.FilterDescendantsInstances = {world.Collision}
    return self
end

function Panic:Curb(): number
    local o, best = self.Origin.Position, {}
    local pts = self.Data.Routes[1].Points
    for _, w in self.Life.Walkers do
        local p = (w.Where(0, w.Car)).Position
        local close = math.huge
        for i = 1, #pts, 2 do close = min(close, sqrt((pts[i] - p.X) ^ 2 + (pts[i + 1] - p.Z) ^ 2)) end
        if close > 7 and close < 26 then table.insert(best, close) end
    end
    table.sort(best)
    return if #best > 1 then best[(#best + 1) // 2] else 8
end

-- Height of the floor in the world.
function Panic:Step0(x: number, z: number): number
    return self.Ground:Height(x, z) or self.Origin.Y
end

-- Direction of the nearest street, the way to its middle, and how far that is.
function Panic:Street(x: number, z: number): (number, number, number, number, number)
    local best, line, ox, oz = math.huge, nil, 0, 0
    for _, l in self.Lines do
        local dx, dz = x - l[1], z - l[2]
        local t = math.clamp(dx * l[3] + dz * l[4], 0, l[5])
        local px, pz = l[1] + l[3] * t - x, l[2] + l[4] * t - z
        local d = px * px + pz * pz
        if d < best then best, line, ox, oz = d, l, px, pz end
    end
    local d = sqrt(best)
    return line[3], line[4], ox / max(d, .1), oz / max(d, .1), d
end

function Panic:Behind(x: number, z: number): boolean
    return (x - self.Eye.X) * self.Ahead.X + (z - self.Eye.Z) * self.Ahead.Z < -4
end

function Panic:Gone(p: Vector3): boolean
    local hit = workspace:Raycast(self.Eye, p - self.Eye, self.Look)
    return hit ~= nil and hit.Instance.Name == "Wall"
end

-- Can something appear here without the player seeing it happen?
function Panic:Hidden(p: Vector3): boolean
    return self:Behind(p.X, p.Z) or self:Gone(p)
end

-- Places in front of buildings where people come out.
function Panic:Entrances()
    local out = {}
    for _, b in self.Wreck.Buildings do
        if b.Kind == "container" or b.Kind == "crane" or b.Kind == "tank" or b.Kind == "silo" then continue end
        local right, back = b.Base.RightVector, b.Base.LookVector
        local sides = {}
        for _, s in {{right, b.W / 2}, {-right, b.W / 2}, {back, b.D / 2}, {-back, b.D / 2}} do
            local at = b.Base.Position + s[1] * (s[2] + 2.4)
            local far = b.Base.Position + s[1] * (s[2] + 7)
            if self.Ground:Free(at.X, at.Z) and self.Ground:Free(far.X, far.Z) then
                table.insert(sides, {X = b.Base.X + s[1].X * (s[2] - .3), Z = b.Base.Z + s[1].Z * (s[2] - .3), H = math.atan2(s[1].X, s[1].Z), Across = Vector3.new(s[1].Z, 0, -s[1].X)})
            end
        end
        if #sides > 0 then
            b.Doors = sides
            table.insert(out, b)
        end
    end
    return out
end

-- People pour out of a building, one after the other.
function Panic:Pour(b, count: number)
    if not b.Doors then return end
    local best, close = nil, math.huge
    for _, door in b.Doors do
        -- Out through the side that the player sees, towards the street.
        local d = (door.X - self.Eye.X) ^ 2 + (door.Z - self.Eye.Z) ^ 2 + rng:NextNumber(0, 400)
        if d < close then close, best = d, door end
    end
    local round = self.Calls
    task.spawn(function()
        for _ = 1, count do
            if not self.Attack or self.Calls ~= round then return end
            local s = rng:NextNumber(-1, 1)
            self.Crowd:Appear(best.X + best.Across.X * s, best.Z + best.Across.Z * s, best.H + rng:NextNumber(-.5, .5))
            task.wait(rng:NextNumber(.08, .3))
        end
    end)
end

-- Red lamps on the façades: the sign that goes with the siren.
function Panic:Beacons()
    self.Alarms = {}
    local o, pts = self.Origin.Position, self.Data.Routes[1].Points
    for _, b in self.Doors do
        if #self.Alarms >= 9 or b.H < 6 then continue end
        for _, door in b.Doors do
            local close = math.huge
            for i = 1, #pts, 2 do close = min(close, (pts[i] + o.X - door.X) ^ 2 + (pts[i + 1] + o.Z - door.Z) ^ 2) end
            if close > 24 ^ 2 or rng:NextNumber() < .4 then continue end
            local lamp = Instance.new("Part")
            lamp.Name, lamp.Shape = "Alarm", Enum.PartType.Ball
            lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.CanTouch, lamp.CastShadow = true, false, false, false, false
            lamp.Material, lamp.Color, lamp.Size, lamp.Transparency = Enum.Material.Neon, self.Tokens.Color.Danger, Vector3.one * .9, 1
            lamp.CFrame = CFrame.new(door.X, b.Base.Y + min(5.4, b.H * .6), door.Z) * CFrame.Angles(0, door.H, 0) * CFrame.new(1.8, 0, .35)
            lamp.Parent = self.Folder
            table.insert(self.Alarms, {Lamp = lamp, B = b})
            break
        end
    end
end

function Panic:Shake(amount: number, at: Vector3)
    local d = (at - self.Eye).Magnitude
    self.Quake = min(1.2, max(self.Quake, amount * math.clamp(1.25 - d / 170, .1, 1)))
end

function Panic:SetKaiju(x: number, y: number, z: number, yaw: number, radius: number, speed: number)
    local k = self.Kaiju
    k.X, k.Y, k.Z, k.Radius, k.Speed = x, y, z, radius, speed
    k.DX, k.DZ = math.sin(yaw), -math.cos(yaw)
    k.VX, k.VZ = k.DX * speed, k.DZ * speed
end

function Panic:Begin(now: number)
    self.Attack, self.Alarm, self.Time, self.Reach, self.Beat, self.Next, self.Flooded = true, false, 0, 0, 2.5, 0, 0
    self.Calls += 1
    self.Tally.Thrown, self.Tally.Crashes = 0, 0
    self.OldGravity = workspace.Gravity
    -- Bodies and cars fly in wide arcs: at normal gravity a person of 1.7 studs drops like a stone.
    workspace.Gravity = 88
    self.Life:Hold(true)
    self.Traffic:Begin(now, self.Extra)
end

-- The people see it. From here the panic runs through the streets like a wave.
function Panic:Sound()
    self.Alarm, self.Reach = true, 34
    self.Noise:Siren(26)
end

function Panic:Roar(at: Vector3)
    self.Noise:Play("Roar", at, 1)
    self.Wind:Gust(at, 1.5)
    -- The blast of air tears the pennants loose.
    for _, st in self.Wind.Strings do
        if not st.Off and ((st.Middle - at) * Vector3.new(1, 0, 1)).Magnitude < 80 then self.Wind:Snap(st) end
    end
    self:Shake(.45, at)
end

-- One foot comes down.
function Panic:Stomp(x: number, z: number, height: number)
    local at = Vector3.new(x, self:Step0(x, z), z)
    self.Fx:Ring(at, height * .17, 9, height * .1)
    self.Noise:Play("Step", at, .75)
    self:Shake(height * .009, at)
end

-- A blow lands. from: under the Kaiju. dir: where it looks. reach: the size factor of the body.
function Panic:Impact(kind: number, from: Vector3, dir: Vector3, reach: number, damage: number, mouth: Vector3?): number
    local side = Vector3.new(-dir.Z, 0, dir.X)
    local hits = 0
    if kind == 1 then
        -- The right claw sweeps to the left: everything goes that way.
        local at = from + dir * 11 * reach
        local r = 9.5 * reach
        if not self.Judged then self.Noise:Play("Claw", at + Vector3.yAxis * 4, 1) end -- the game has a swing of its own
        self.Crowd:Blast(at, r, function(dx, dz, d)
            return Vector3.new(-side.X * 32 + dir.X * 16 + dx * 8, rng:NextNumber(24, 42), -side.Z * 32 + dir.Z * 16 + dz * 8)
        end)
        self.Traffic:Strike(at, r * .8, function(dx, dz)
            return Vector3.new(-side.X * 26 + dir.X * 15, rng:NextNumber(13, 24), -side.Z * 26 + dir.Z * 15) * min(1.35, reach), Vector3.new(dir.X * 4, rng:NextNumber(-5, 5), dir.Z * 4)
        end)
        self.Wreck:Blast(at, r, .9, -side.X * .8 + dir.X * .5, -side.Z * .8 + dir.Z * .5)
        if not self.Judged then hits = self.Wreck:Hit(at, 7 * reach, damage, 15 * reach) end
        self.Fx:Dust(at, 3, 4)
        self:Shake(.22, at)
    elseif kind == 2 then
        local at = from + dir * 6 * reach
        local r = 21 * reach
        self.Noise:Play("Slam", at, 1)
        self.Noise:Quiet(.35)
        self.Fx:Ring(at, r * .62, 26, 4.6 * reach)
        self.Fx:Ring(at, r * .3, 12, 3.4 * reach)
        for _ = 1, 17 do
            local a, far = rng:NextNumber(0, 6.28), rng:NextNumber(3, 9) * reach
            self.Wreck:Toss(if rng:NextNumber() < .6 then "ChunkStone" else "ChunkSlab", at + Vector3.new(math.cos(a) * far, .6, math.sin(a) * far),
                Vector3.new(math.cos(a) * rng:NextNumber(8, 30), rng:NextNumber(24, 58), math.sin(a) * rng:NextNumber(8, 30)), rng:NextNumber(.28, .8) * reach)
        end
        self.Crowd:Blast(at, r + 4, function(dx, dz, d)
            local k = 1 - d / (r + 4) * .6
            return Vector3.new(dx * 34 * k, rng:NextNumber(38, 58) * k, dz * 34 * k)
        end)
        self.Traffic:Strike(at, r, function(dx, dz, d)
            if d < 6 * reach then return "flat" end
            local k = 1 - d / r * .55
            return Vector3.new(dx * 27 * k, rng:NextNumber(24, 36) * k, dz * 27 * k), Vector3.new(dz * 5 * k, rng:NextNumber(-3, 3), -dx * 5 * k)
        end)
        self.Wreck:Blast(at, r, 1.1, 0, 0)
        if not self.Judged then hits = self.Wreck:Hit(at, r * .8, damage, 12 * reach) end
        self.Wind:Gust(at, 1.9)
        self:Shake(.95, at)
    else
        -- A bolt along the street.
        local long = 68 * reach
        self.Noise:Play("Arc", from + dir * long * .4 + Vector3.yAxis * 6, 1)
        self.Noise:Quiet(.4)
        for step = 6, long, 7 do
            local at = from + dir * step
            local r = (4.6 + step * .035) * reach
            self.Crowd:Blast(at, r, function(dx, dz) return Vector3.new(dx * 26 + dir.X * 15, rng:NextNumber(28, 48), dz * 26 + dir.Z * 15) end)
            self.Traffic:Strike(at, r * .8, function(dx, dz) return Vector3.new(dx * 14 + dir.X * 17, rng:NextNumber(18, 32), dz * 14 + dir.Z * 17), Vector3.new(rng:NextNumber(-5, 5), rng:NextNumber(-5, 5), rng:NextNumber(-5, 5)) end)
            self.Wreck:Blast(at, r, .9, dir.X * .4, dir.Z * .4)
            if step % 2 < 1 or step == 6 then self.Fx:Sparks(at + Vector3.yAxis * 1.5, 10) end
            self.Fx:Dust(at, 2.4, 2)
        end
        if not self.Judged then
            for step = long * .2, long, 14 * reach do hits += self.Wreck:Hit(from + dir * step, 8 * reach, damage, 20 * reach) end
        end
        self.Wind:Gust(from + dir * 14, 1.6)
        self:Shake(.7, from + dir * 20)
    end
    return hits
end

-- What the walking body touches.
function Panic:Contact(dt: number)
    local k = self.Kaiju
    if k.Speed < 3 then return end
    local at = Vector3.new(k.X, 0, k.Z)
    self.Crowd:Blast(at, k.Radius * 1.2 + 1.1, function(dx, dz, d, a)
        return Vector3.new(dx * rng:NextNumber(15, 27) + k.VX * .6, rng:NextNumber(20, 40), dz * rng:NextNumber(15, 27) + k.VZ * .6)
    end)
    self.Traffic:Strike(at, k.Radius * 1.05 + .6, function(dx, dz, d, car)
        if d < k.Radius * .62 then return "flat" end
        if car.Mode == "phys" and (car.Age or 0) < .5 then return nil end
        return Vector3.new(dx * 15 + k.VX * .75, rng:NextNumber(11, 21), dz * 15 + k.VZ * .75), Vector3.new(dz * 4, rng:NextNumber(-4, 4), -dx * 4)
    end)
    self.Wreck:Trample(k.X, k.Z, k.Radius, k.VX, k.VZ)
    for _, st in self.Wind.Strings do
        if not st.Off then
            local d = st.B - st.A
            local t = math.clamp(((k.X - st.A.X) * d.X + (k.Z - st.A.Z) * d.Z) / (d.X * d.X + d.Z * d.Z), 0, 1)
            if (st.A.X + d.X * t - k.X) ^ 2 + (st.A.Z + d.Z * t - k.Z) ^ 2 < (k.Radius + 3) ^ 2 then self.Wind:Snap(st) end
        end
    end
end

-- The director: keeps the street in view full, and makes sure something happens there.
function Panic:Direct(dt: number)
    local k = self.Kaiju
    self.Reach = min(118, self.Reach + dt * 62)
    for _, a in self.Crowd.List do
        if a.State ~= "life" then continue end
        local d = sqrt((a.X - k.X) ^ 2 + (a.Z - k.Z) ^ 2)
        if d < self.Reach then self.Crowd:See(a, if d < 60 then rng:NextNumber(.3, 1.6) else rng:NextNumber(1.5, 6)) end
    end
    self.Next -= dt
    if self.Next <= 0 then
        self.Next = .22
        -- The street ahead stays full: those who are left behind come back far down the road, where they are a few dots.
        -- A bigger body has its camera farther away: its street needs more people, over a longer stretch.
        local size = math.clamp(k.Radius / 4.8, 1, 1.5)
        local close, alive = 0, 0
        for _, a in self.Crowd.List do
            if a.State == "off" then continue end
            local dx, dz = a.X - k.X, a.Z - k.Z
            local along, off = dx * k.DX + dz * k.DZ, math.abs(dx * k.DZ - dz * k.DX)
            if along > -6 and along < 125 and off < 24 + along * .7 then
                alive += 1
                if along < 62 * size then close += 1 end
            end
        end
        self.Tally.Ahead, self.Tally.Close = alive, close
        local want = #self.Crowd.List * .8 * (self.Tally.Many or 1)
        for _ = 1, 5 do
            if alive >= want then break end
            local x, z = self:Down(98, 172)
            local a = x and self.Crowd:Idle()
            if not a then break end
            self.Crowd:Stand(a, x, z, rng:NextNumber(0, 6.28), rng:NextNumber() < .6)
            alive += 1
        end
        if close < 42 * size * (self.Tally.Many or 1) then
            local best, score = nil, -math.huge
            for _ = 1, 14 do
                local b = self.Doors[rng:NextInteger(1, #self.Doors)]
                if not b or b.Down then continue end
                local dx, dz = b.Base.X - k.X, b.Base.Z - k.Z
                local d = sqrt(dx * dx + dz * dz)
                if d < 16 or d > 90 * size then continue end
                local s = (dx * k.DX + dz * k.DZ) / d - math.abs(d - 42 * size) / 60 + rng:NextNumber(0, .5) - (if b.Poured and self.Time - b.Poured < 4 then 1.5 else 0)
                if s > score then score, best = s, b end
            end
            if best then best.Poured = self.Time; self:Pour(best, rng:NextInteger(4, 8)) end
        end
        local cars = 0
        for _, c in self.Traffic.List do if c.Mode ~= "off" and c.Mode ~= "rest" and (c.X - k.X) ^ 2 + (c.Z - k.Z) ^ 2 < 160 ^ 2 then cars += 1 end end
        if cars < 9 then
            if not self.Traffic:Enter(45, 185, 17) then self:Spare() end
        end
    end
    -- No crash for a while: a driver loses his head right in front of the Kaiju.
    self.Beat -= dt
    if self.Beat <= 0 then
        self.Beat = .5
        if self.Traffic.Time - self.Traffic.Last > 2.4 then
            local target, score = nil, -math.huge
            local function offer(x, z, bonus)
                local dx, dz = x - k.X, z - k.Z
                local d = sqrt(dx * dx + dz * dz)
                if d < 16 or d > 78 then return end
                local s = (dx * k.DX + dz * k.DZ) / d
                if s > .4 and s + bonus + rng:NextNumber(0, .3) > score then score, target = s + bonus, Vector3.new(x, 0, z) end
            end
            for _, c in self.Traffic.List do if c.Mode == "rest" and not c.Flat then offer(c.X, c.Z, .5) end end
            if not target then
                self.Wreck:Near(k.X + k.DX * 45, k.Z + k.DZ * 45, 30, function(item) if item.Class == "tall" and item.High < 9 then offer(item.X, item.Z, 0) end end)
            end
            if target and self.Traffic:Aim(target) then self.Beat = 1.4 end
        end
    end
end

-- A free place on or next to a street, between close and far in front of the Kaiju and a long way from the eye.
function Panic:Down(close: number, far: number): (number?, number?)
    local k = self.Kaiju
    for _ = 1, 16 do
        local l = self.Lines[rng:NextInteger(1, #self.Lines)]
        local t, s = rng:NextNumber(0, l[5]), rng:NextNumber(-1, 1)
        s *= self.Pavement * (if rng:NextNumber() < .6 then 1.1 else 2.1)
        local x, z = l[1] + l[3] * t + l[4] * s, l[2] + l[4] * t - l[3] * s
        local dx, dz = x - k.X, z - k.Z
        local d = sqrt(dx * dx + dz * dz)
        if d < close or d > far or (dx * k.DX + dz * k.DZ) / d < .45 or not self.Ground:Free(x, z) then continue end
        return x, z
    end
    return nil, nil
end

-- A wreck far behind the player becomes a fresh car again.
function Panic:Spare()
    local k = self.Kaiju
    for _, c in self.Traffic.List do
        if c.Mode == "rest" and c.Kind ~= "parked" and self:Behind(c.X, c.Z) and (c.X - k.X) ^ 2 + (c.Z - k.Z) ^ 2 > 50 ^ 2 then
            for i, p in c.Parts do p.Size = c.Sizes[i]; p.CFrame = CFrame.new(0, -440, 0) end
            c.Mode, c.Flat, c.Smoke, c.Hazard, c.Mad, c.Plan, c.Hit = "off", nil, nil, nil, nil, nil, nil
            c.Main.CanCollide = false
            return
        end
    end
end

-- How much of the crowd this device can carry, from .4 to 1. It holds for every world.
local many = 1

function Panic:Step(dt: number, camera: CFrame, now: number)
    local began = os.clock()
    dt = min(dt, .1)
    self.Eye = camera.Position
    local look = camera.LookVector * Vector3.new(1, 0, 1)
    self.Ahead = if look.Magnitude > .01 then look.Unit else -Vector3.zAxis
    self.Quake = max(0, self.Quake - dt * (.6 + self.Quake * 1.6))
    if self.Attack then
        self.Time += dt
        self.Flooded += dt
        if self.Flooded > .3 then
            self.Flooded = 0
            self.Ground:Flood(self.Kaiju.X, self.Kaiju.Z)
        end
        self:Contact(dt)
        if self.Alarm then
            self:Direct(dt)
            local on = os.clock() % .9 < .45
            local calm = GuiService.ReducedMotionEnabled -- then the lamps burn steadily
            for i, a in self.Alarms do a.Lamp.Transparency = if a.B.Down or not calm and on == (i % 2 == 0) or self.Noise.SirenLeft <= 0 then 1 else 0 end
        end
        self.Traffic:Step(dt)
    end
    self.Wreck:Step(dt)
    self.Crowd:Step(dt, now)
    self.Birds:Step(dt)
    self.Wind:Step(dt)
    self.Fx:Step(dt)
    self.Noise:Step(dt)
    -- For whoever tests the street: how full it is and what happened so far.
    if self.Attack and self.Time - (self.Told or 0) > .5 or (self.Told or 0) > self.Time then
        self.Told = self.Time
        -- A slow phone gets fewer people instead of a slow picture. Whoever runs out of sight is not replaced.
        local average = self.Tally.Cost or 0
        if average > 5 then many = max(.4, many - .08) elseif average < 3.2 then many = min(1, many + .04) end
        self.Tally.Many = many
        for name, n in self.Tally do self.Folder:SetAttribute(name, n) end
        self.Tally.Slowest = 0
    end
    local cost = (os.clock() - began) * 1000 * (self.Folder:GetAttribute("Slower") or 1) -- Slower: for tests, plays a slower device
    self.Tally.Cost = (self.Tally.Cost or cost) * .97 + cost * .03
    self.Tally.Slowest = max(self.Tally.Slowest or 0, cost)
end

function Panic:Reset()
    if not self.Attack then return end
    self.Attack, self.Alarm = false, false
    self.Calls += 1
    self.Kaiju.Z, self.Kaiju.Speed = 1e5, 0
    if self.OldGravity then workspace.Gravity = self.OldGravity; self.OldGravity = nil end
    self.Traffic:Reset()
    self.Life:Hold(false)
    self.Dolls:Clear()
    self.Crowd:Calm()
    self.Wreck:Reset()
    self.Wind:Reset()
    self.Fx:Reset()
    self.Birds:Reset()
    self.Noise:Reset()
    for _, a in self.Alarms do a.Lamp.Transparency = 1 end
    self.Quake = 0
end

-- Another world is shown: nothing of this one may stay behind, but the people keep their bodies for the next visit.
function Panic:Show(on: boolean)
    if not on then self:Reset() end
    self.Folder.Parent = if on then workspace else nil
end

return Panic
