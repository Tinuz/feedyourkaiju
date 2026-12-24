-- Cars. On a normal day they follow their lane. In a panic the drivers brake, skid, swerve and bolt, and they hit each
-- other, lamps and walls. Until the crash the clock steers them; from the crash on real physics takes over with the
-- speed they had. A foot of the Kaiju kicks a car away or flattens it.
local Traffic = {}
Traffic.__index = Traffic

local sin, cos, sqrt, atan2, abs, min, max = math.sin, math.cos, math.sqrt, math.atan2, math.abs, math.min, math.max
local rng = Random.new()
local PARK = CFrame.new(0, -440, 0)
local AWAKE = 9 -- cars in the hands of physics at the same time

Traffic.Cars = {Bus = true, CarRed = true, CarBlue = true, CarWhite = true, CarGreen = true, Taxi = true, Van = true, Pickup = true, Truck = true, NovaPod = true, Tractor = true}

local function turned(a: number, b: number): number
    return (b - a + math.pi) % (2 * math.pi) - math.pi
end

local function lane(points: {number}, y: number)
    local line = {X = {}, Z = {}, L = {0}, Y = y, Total = 0}
    for i = 1, #points // 2 do
        line.X[i], line.Z[i] = points[i * 2 - 1], points[i * 2]
        if i > 1 then
            line.Total += sqrt((line.X[i] - line.X[i - 1]) ^ 2 + (line.Z[i] - line.Z[i - 1]) ^ 2)
            line.L[i] = line.Total
        end
    end
    return line
end

-- Place and direction at a distance along a lane.
local function along(line, d: number): (number, number, number)
    d = math.clamp(d, 0, line.Total)
    local lo, hi = 1, #line.L
    while hi - lo > 1 do
        local mid = (lo + hi) // 2
        if line.L[mid] <= d then lo = mid else hi = mid end
    end
    local t = (d - line.L[lo]) / max(1e-3, line.L[hi] - line.L[lo])
    local dx, dz = line.X[hi] - line.X[lo], line.Z[hi] - line.Z[lo]
    return line.X[lo] + dx * t, line.Z[lo] + dz * t, atan2(dx, dz)
end

local function nearest(line, x: number, z: number): (number, number)
    local best, at = math.huge, 0
    for i = 1, #line.X - 1 do
        local dx, dz = line.X[i + 1] - line.X[i], line.Z[i + 1] - line.Z[i]
        local m = dx * dx + dz * dz
        local t = math.clamp(((x - line.X[i]) * dx + (z - line.Z[i]) * dz) / max(m, 1e-3), 0, 1)
        local ox, oz = line.X[i] + dx * t - x, line.Z[i] + dz * t - z
        local d = ox * ox + oz * oz
        if d < best then best, at = d, line.L[i] + t * sqrt(m) end
    end
    return at, sqrt(best)
end

function Traffic.new(stage)
    local self = setmetatable({Stage = stage, List = {}, Lanes = {}, Calls = 0, Last = 0}, Traffic)
    local ox, oz, oy = stage.Origin.X, stage.Origin.Z, stage.Origin.Y
    local function world(points)
        local out = table.create(#points)
        for i = 1, #points, 2 do out[i], out[i + 1] = points[i] + ox, points[i + 1] + oz end
        return out
    end
    local seen = {}
    for _, w in stage.Life.Drivers do
        local key = w.Mover.pts
        if not seen[key] then
            seen[key] = lane(world(key), (w.Mover.y or .08) + oy)
            table.insert(self.Lanes, seen[key])
        end
        w.Lane = seen[key]
    end
    -- Streets on the routes that have no cars of their own get two lanes.
    for _, route in stage.Data.Routes do
        if route.Small then continue end
        local busy = false
        for _, l in self.Lanes do
            local n = #route.Points // 2
            local _, d = nearest(l, route.Points[(n // 2) * 2 - 1] + ox, route.Points[(n // 2) * 2] + oz)
            if d < 9 then busy = true end
        end
        if busy or route.Name == "Beach" then continue end
        for side = -1, 1, 2 do
            local pts, n = {}, #route.Points // 2
            for i = 1, n do
                local a, b = max(1, i - 1), min(n, i + 1)
                local dx, dz = route.Points[b * 2 - 1] - route.Points[a * 2 - 1], route.Points[b * 2] - route.Points[a * 2]
                local m = max(1e-3, sqrt(dx * dx + dz * dz))
                table.insert(pts, route.Points[i * 2 - 1] - dz / m * 4 * side)
                table.insert(pts, route.Points[i * 2] + dx / m * 4 * side)
            end
            if side == 1 then
                local back = {}
                for i = #pts - 1, 1, -2 do table.insert(back, pts[i]); table.insert(back, pts[i + 1]) end
                pts = back
            end
            table.insert(self.Lanes, lane(world(pts), stage:Step0(pts[1] + ox, pts[2] + oz) + .02))
        end
    end
    return self
end

function Traffic:Add(model: Instance, name: string, parts: {BasePart}, offsets: {CFrame}, kind: string)
    local main = parts[1]
    for _, p in parts do if p.Size.X * p.Size.Y * p.Size.Z > main.Size.X * main.Size.Y * main.Size.Z then main = p end end
    local car = {
        Object = model, Name = name, Parts = parts, Offsets = offsets, Main = main, Kind = kind, Mode = "off",
        Wide = main.Size.X, High = main.Size.Y, Long = main.Size.Z, Sizes = {}, Frames = {}, X = 0, Y = 0, Z = 0, H = 0, V = 0, VX = 0, VZ = 0, Seed = rng:NextNumber(0, 20),
        Crew = rng:NextInteger(1, 3), Welds = {}, Marks = nil,
    }
    for i, p in parts do car.Sizes[i], car.Frames[i] = p.Size, p.CFrame end
    car.Nose = car.Long * .5 - car.Wide * .5
    table.insert(self.List, car)
    return car
end

-- Takes over every car: those on the road from Life, the parked ones, and spare ones that come from out of sight.
function Traffic:Begin(now: number, extra: number)
    local stage = self.Stage
    self.Time = 0
    for _, w in stage.Life.Drivers do
        local car = self:Add(w.Object, w.Name, w.Parts, w.Offsets, "life")
        local frame = stage.Origin * w.Where(now, w.Car)
        car.Lane = w.Lane
        if frame.Y > -100 then
            car.D = nearest(car.Lane, frame.X, frame.Z)
            car.Mode, car.V = "lane", w.Mover.speed
        end
    end
    local shapes = stage.Cast.Cars
    for _, prop in stage.World.Props:GetChildren() do
        local shape = shapes:FindFirstChild(prop.Name)
        if not shape or not prop:IsA("BasePart") then continue end
        local offset = (shape:FindFirstChildWhichIsA("BasePart") :: BasePart).CFrame
        local car = self:Add(prop, prop.Name, {prop}, {offset}, "parked")
        local frame = prop.CFrame * offset:Inverse()
        local ahead = -frame.LookVector
        car.X, car.Y, car.Z, car.H, car.Mode, car.Crew = frame.X, frame.Y, frame.Z, atan2(ahead.X, ahead.Z), "rest", 0
    end
    local folder = Instance.new("Folder")
    folder.Name = "Cars"
    local names = stage.CarNames
    for i = 1, extra do
        local shape = shapes[names[(i - 1) % #names + 1]]
        local model = shape:Clone()
        local parts, offsets = {}, {}
        for _, p in model:GetChildren() do
            if p:IsA("BasePart") then table.insert(parts, p); table.insert(offsets, p.CFrame); p.CFrame = PARK end
        end
        model.Parent = folder
        self:Add(model, shape.Name, parts, offsets, "extra")
    end
    folder.Parent = stage.Folder
    self.Folder = folder
    for _, car in self.List do
        for _, p in car.Parts do p.CollisionGroup = "Car" end
        car.Main.CustomPhysicalProperties = PhysicalProperties.new(1.1, .42, .22, 1, 1)
        car.Main.CanCollide = car.Mode ~= "off"
    end
    -- A normal street before anything happens: cars both ways, well apart.
    for _ = 1, extra * 3 do self:Enter(20, 210, 11, true) end
end

-- Puts a spare car on a lane, out of sight unless open is set.
function Traffic:Enter(close: number, far: number, speed: number, open: boolean?): boolean
    local stage = self.Stage
    local car = nil
    for _, c in self.List do if c.Mode == "off" then car = c break end end
    if not car or #self.Lanes == 0 then return false end
    local k = stage.Kaiju
    for _ = 1, 22 do
        local line = self.Lanes[rng:NextInteger(1, #self.Lanes)]
        local d = rng:NextNumber(4, max(5, line.Total - 30))
        local x, z, h = along(line, d)
        local dx, dz = x - k.X, z - k.Z
        local away = sqrt(dx * dx + dz * dz)
        if away < close or away > far then continue end
        if not stage.Ground:Free(x, z) then continue end
        if not open then
            -- In front of the Kaiju, mostly driving towards it, and out of sight or far down the road.
            if (dx * k.DX + dz * k.DZ) / away < .2 then continue end
            if (x - stage.Eye.X) ^ 2 + (z - stage.Eye.Z) ^ 2 < 125 ^ 2 and not stage:Hidden(Vector3.new(x, 2.5, z)) then continue end
            if (sin(h) * dx + cos(h) * dz) / away > .2 and rng:NextNumber() < .7 then continue end
        end
        local room = true
        for _, c in self.List do
            if c.Mode ~= "off" and (c.X - x) ^ 2 + (c.Z - z) ^ 2 < 15 ^ 2 then room = false break end
        end
        if room then
            car.Lane, car.D, car.V, car.Mode = line, d, speed, "lane"
            car.X, car.Z, car.H, car.Y = x, z, h, line.Y
            car.Mad, car.Plan, car.Target, car.Wet, car.Crew = nil, nil, nil, nil, rng:NextInteger(1, 3)
            car.Main.CanCollide = true
            return true
        end
    end
    return false
end

-- Nothing drives through the camera of the opening, or fills its view. at: where the camera stands, it looks against way.
-- A car that would, starts somewhere else on its lane.
function Traffic:Part(at: Vector3, way: Vector3)
    local function blocks(car, from: number): boolean
        for i = 0, 11 do
            local x, z = along(car.Lane, from + car.V * i * .33)
            local dx, dz = x - at.X - way.X * i * .4, z - at.Z - way.Z * i * .4
            local ahead, side = -(dx * way.X + dz * way.Z), abs(dx * way.Z - dz * way.X)
            if ahead > -car.Long * .5 - 2 and ahead < 30 and side < car.Wide * .5 + 1.4 + max(0, ahead) * .12 then return true end
        end
        return false
    end
    local function free(car, d: number): boolean
        if d < 2 or d > car.Lane.Total - 20 then return false end
        for _, c in self.List do
            if c ~= car and c.Mode == "lane" and c.Lane == car.Lane and abs(c.D - d) < 13 then return false end
        end
        return not blocks(car, d)
    end
    for _, car in self.List do
        if car.Mode ~= "lane" or not blocks(car, car.D) then continue end
        local found = nil
        for step = 8, 160, 8 do
            if free(car, car.D + step) then found = car.D + step break end
            if free(car, car.D - step) then found = car.D - step break end
        end
        if found then
            car.D = found
        else
            car.Mode = "off"
            car.Main.CanCollide = false
            for _, p in car.Parts do p.CFrame = PARK end
        end
    end
end

-- The opening is over.
function Traffic:Free()
    self.Eye = nil
    for _, car in self.List do
        if car.Hidden then
            car.Hidden = false
            for _, p in car.Parts do p.LocalTransparencyModifier = 0 end
        end
    end
end

-- During the opening the drivers go round the camera, however hard they panic. Eye = {At, Way}, or nil when it is over.
function Traffic:Round(car, dt: number)
    local at, way = self.Eye.At, self.Eye.Way
    -- A wreck can still end up where the camera moves to: from then on it is not drawn, or it would stand right in front
    -- of the camera once that has moved through it.
    if not car.Hidden then
        local q, half = car.Main.CFrame:PointToObjectSpace(at), car.Main.Size / 2
        if abs(q.X) < half.X + 1 and abs(q.Y) < half.Y + 1 and abs(q.Z) < half.Z + 1 then
            car.Hidden = true
            for _, p in car.Parts do p.LocalTransparencyModifier = 1 end
        end
    end
    local dx, dz = car.X - at.X, car.Z - at.Z
    local ahead, side = -(dx * way.X + dz * way.Z), dz * way.X - dx * way.Z
    local room = car.Wide * .5 + 2.6 - abs(side)
    if room <= 0 or ahead < -car.Long * .5 - 1 or ahead > 30 then return end
    room *= (1 - max(0, ahead - 12) / 18) * (if side < 0 then -1 else 1)
    if car.Mode == "phys" then
        if ahead < 14 then car.Main.AssemblyLinearVelocity += Vector3.new(-way.Z, 0, way.X) * room * dt * 60 end
    elseif car.Mode ~= "rest" then
        car.X -= way.Z * room
        car.Z += way.X * room
    end
end

local function speedOf(car): (number, number, number)
    if car.Mode == "phys" then
        local v = car.Main.AssemblyLinearVelocity
        return v.X, v.Y, v.Z
    elseif car.Mode == "skid" then
        return car.VX, 0, car.VZ
    elseif car.Mode == "lane" or car.Mode == "veer" then
        return sin(car.H) * car.V, 0, cos(car.H) * car.V
    end
    return 0, 0, 0
end

-- Hands a car to physics, with the speed it has plus a push.
function Traffic:Wake(car, push: Vector3, spin: Vector3): boolean
    if car.Mode == "off" or car.Flat then return false end
    local vx, vy, vz = speedOf(car)
    if car.Mode ~= "phys" then
        local awake, oldest = 0, nil
        for _, c in self.List do
            if c.Mode == "phys" then
                awake += 1
                if not oldest or c.Age > oldest.Age then oldest = c end
            end
        end
        if awake >= AWAKE then
            if oldest.Age < 1.2 then return false end
            self:Sleep(oldest)
        end
        for i, p in car.Parts do
            if p ~= car.Main and not car.Welds[i] then
                local weld = Instance.new("WeldConstraint")
                weld.Part0, weld.Part1 = car.Main, p
                weld.Parent = car.Main
                car.Welds[i] = weld
            end
        end
        for _, p in car.Parts do p.Anchored = false end
        car.Main.CanCollide = true
        car.Mode, car.Age, car.Still = "phys", 0, 0
    end
    car.Main.AssemblyLinearVelocity = Vector3.new(vx, vy, vz) + push
    car.Main.AssemblyAngularVelocity += spin
    return true
end

function Traffic:Sleep(car)
    for _, p in car.Parts do p.Anchored = true end
    car.Mode, car.V = "rest", 0
end

-- The crew leaves the car and runs.
function Traffic:Empty(car)
    if car.Crew <= 0 or car.Gone then return end
    local n = car.Crew
    car.Crew = 0
    task.delay(rng:NextNumber(.25, .9), function()
        if not self.Stage.Attack then return end
        for i = 1, n do
            local side = if i % 2 == 0 then 1 else -1
            local x, z = car.X + cos(car.H) * side * (car.Wide * .5 + .8), car.Z - sin(car.H) * side * (car.Wide * .5 + .8)
            if self.Stage.Ground:Free(x, z) then self.Stage.Crowd:Appear(x, z, car.H + side * math.pi / 2) end
            task.wait(.18)
        end
    end)
end

local function blocks(car): (number, number, number, number, number)
    local s, c = sin(car.H) * car.Nose, cos(car.H) * car.Nose
    return car.X + s, car.Z + c, car.X - s, car.Z - c, car.Wide * .56
end

local function touching(a, b): boolean
    local ax, az, bx, bz, ar = blocks(a)
    local cx, cz, dx, dz, br = blocks(b)
    local r = (ar + br) ^ 2
    return (ax - cx) ^ 2 + (az - cz) ^ 2 < r or (ax - dx) ^ 2 + (az - dz) ^ 2 < r or (bx - cx) ^ 2 + (bz - cz) ^ 2 < r or (bx - dx) ^ 2 + (bz - dz) ^ 2 < r
        or (a.X - b.X) ^ 2 + (a.Z - b.Z) ^ 2 < r
end

function Traffic:Smash(car, at: Vector3, force: number)
    local stage = self.Stage
    stage.Fx:Sparks(at, min(26, 6 + force))
    stage.Fx:Glass(at, 5)
    stage.Fx:Dust(at, 2, 3)
    stage.Noise:Play("Crash", at, math.clamp(force / 26, .35, 1))
    stage:Shake(min(.35, force * .012), at)
    if force > 15 and rng:NextNumber() < .7 then
        stage.Wreck:Toss("Hood", at + Vector3.yAxis, Vector3.new(rng:NextNumber(-9, 9), rng:NextNumber(20, 32), rng:NextNumber(-9, 9)), 1)
    end
    if force > 13 and rng:NextNumber() < .6 then
        stage.Wreck:Toss("Wheel", at + Vector3.yAxis * .6, Vector3.new(rng:NextNumber(-16, 16), rng:NextNumber(10, 22), rng:NextNumber(-16, 16)), 1)
    end
    car.Smoke = max(car.Smoke or 0, rng:NextNumber(9, 18))
    car.Hazard = true
    if rng:NextNumber() < .35 then stage.Noise:Play("Horn", at, .5) end
    self.Last = self.Time
end

function Traffic:Crash(a, b)
    local ax, _, az = speedOf(a)
    local bx, _, bz = speedOf(b)
    local rel = sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
    if rel < 5 then return end
    if a.Hit and self.Time - a.Hit < .5 and b.Hit and self.Time - b.Hit < .5 then return end
    a.Hit, b.Hit = self.Time, self.Time
    local up = min(15, rel * .38)
    local dx, dz = b.X - a.X, b.Z - a.Z
    local m = max(.1, sqrt(dx * dx + dz * dz))
    dx, dz = dx / m, dz / m
    local at = Vector3.new((a.X + b.X) / 2, a.Y + 1, (a.Z + b.Z) / 2)
    -- Both keep their speed, give some of it to the other, and spin away.
    local gx, gz = (ax - bx) * .3, (az - bz) * .3
    local twist = rng:NextNumber(.08, .16) * rel * (if rng:NextNumber() < .5 then 1 else -1)
    self:Wake(b, Vector3.new(gx + dx * 3, up * .8, gz + dz * 3), Vector3.new(dz * rel * .05, twist, -dx * rel * .05))
    self:Wake(a, Vector3.new(-gx - dx * 3, up, -gz - dz * 3), Vector3.new(-dz * rel * .06, -twist * .8, dx * rel * .06))
    self:Smash(a, at, rel)
    self.Stage.Tally.Crashes += 1
    b.Smoke, b.Hazard = max(b.Smoke or 0, rng:NextNumber(5, 14)), true
    self:Empty(a)
    self:Empty(b)
end

-- The driver sees the Kaiju and does something stupid.
function Traffic:React(car, far: number, facing: number)
    local roll = rng:NextNumber()
    car.Mad = self.Time
    if facing > .15 then
        if roll < .52 then
            self:Skid(car, rng:NextNumber(1.1, 2.7) * (if rng:NextNumber() < .5 then 1 else -1))
        elseif roll < .84 then
            car.Mode, car.Veer = "veer", rng:NextNumber(.7, 1.3) * (if rng:NextNumber() < .5 then 1 else -1)
            car.Top = rng:NextNumber(17, 25)
        else
            car.Plan, car.Top = "back", -rng:NextNumber(15, 21)
        end
    else
        car.Plan, car.Top = "bolt", rng:NextNumber(23, 34)
        car.Lose = if rng:NextNumber() < .45 then rng:NextNumber(1.2, 3.6) else 99
    end
    self.Stage.Noise:Play(if rng:NextNumber() < .6 then "Skid" else "Horn", Vector3.new(car.X, 2, car.Z), .5)
end

function Traffic:Skid(car, spin: number)
    local vx, _, vz = speedOf(car)
    if car.Mode ~= "lane" and car.Mode ~= "veer" then return end
    car.Mode, car.VX, car.VZ, car.Spin = "skid", vx * 1.25, vz * 1.25, spin
    self:Mark(car, true)
end

-- Rubber on the road.
function Traffic:Mark(car, on: boolean)
    if on and not car.Marks then
        car.Marks = {}
        for side = -1, 1, 2 do
            local mark = Instance.new("Trail")
            local low = -car.High / 2 + .05
            for k = 0, 1 do
                local a = Instance.new("Attachment")
                a.Position = Vector3.new(side * (car.Wide * .36) + (k - .5) * .34, low, car.Long * .3)
                a.Parent = car.Main
                if k == 0 then mark.Attachment0 = a else mark.Attachment1 = a end
                table.insert(car.Marks, a)
            end
            -- The pods of the metropolis hover: they leave a streak of light, not rubber.
            local hover = car.Main.Name:find("^NovaPod") ~= nil
            mark.Color = ColorSequence.new(if hover then self.Stage.Tokens.Color.Charge else self.Stage.Tokens.Color.Ink)
            mark.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, .45), NumberSequenceKeypoint.new(.7, .5), NumberSequenceKeypoint.new(1, 1)})
            mark.Lifetime, mark.LightInfluence, mark.MinLength = if hover then .9 else 9, if hover then 0 else 1, .4
            mark.Parent = car.Main
            table.insert(car.Marks, mark)
        end
    end
    for _, m in car.Marks or {} do if m:IsA("Trail") then m.Enabled = on end end
end

-- A foot, a tail or a slam. fn(dx, dz, d, car) returns push, spin, or "flat".
function Traffic:Strike(at: Vector3, radius: number, fn)
    for _, car in self.List do
        if car.Mode == "off" or car.Flat then continue end
        local dx, dz = car.X - at.X, car.Z - at.Z
        local d = sqrt(dx * dx + dz * dz)
        if d > radius + car.Wide * .5 then continue end
        local push, spin = fn(dx / max(d, .1), dz / max(d, .1), d, car)
        if push == "flat" then self:Flatten(car)
        elseif push then
            local first = car.Mode ~= "phys"
            if self:Wake(car, push, spin) then
                if first or (car.Age or 0) > .8 then self:Smash(car, Vector3.new(car.X, car.Y + 1, car.Z), push.Magnitude * .5) end
                car.Age = 0
                self:Empty(car)
            end
        end
    end
end

function Traffic:Flatten(car)
    if car.Mode == "phys" then self:Sleep(car) end
    car.Mode, car.Flat, car.V = "rest", true, 0
    self:Empty(car)
    for i, p in car.Parts do
        local s = car.Sizes[i]
        p.Size = Vector3.new(s.X * 1.12, s.Y * .34, s.Z * 1.05)
        p.CFrame = CFrame.new(car.X, car.Y + car.High * .17, car.Z) * CFrame.Angles(0, car.H, 0) * (car.Offsets[i] - car.Offsets[i].Position + car.Offsets[i].Position * Vector3.new(1, 0, 1))
    end
    local at = Vector3.new(car.X, car.Y + .6, car.Z)
    self.Stage.Fx:Glass(at, 8)
    self.Stage.Fx:Dust(at, 2.6, 5)
    self.Stage.Noise:Play("Crash", at, .8)
    self.Last = self.Time
end

-- Someone loses control and heads for something that already stands there.
function Traffic:Aim(at: Vector3): boolean
    local best, score = nil, math.huge
    for _, car in self.List do
        if car.Mode ~= "lane" then continue end
        local d = sqrt((car.X - at.X) ^ 2 + (car.Z - at.Z) ^ 2)
        local face = (sin(car.H) * (at.X - car.X) + cos(car.H) * (at.Z - car.Z)) / max(d, .1)
        if d > 10 and d < 85 and face > .55 and d < score then best, score = car, d end
    end
    if not best then return false end
    best.Mode, best.Target, best.Top, best.Veer, best.Mad = "veer", at, rng:NextNumber(24, 31), 0, self.Time
    best.V = max(best.V, 15)
    self.Stage.Noise:Play("Skid", Vector3.new(best.X, 2, best.Z), .7)
    return true
end

function Traffic:Step(dt: number)
    local stage = self.Stage
    local k, ground = stage.Kaiju, stage.Ground
    self.Time += dt
    local parts, frames = {}, {}
    for index, car in self.List do
        local mode = car.Mode
        if mode == "off" then continue end
        local dx, dz = k.X - car.X, k.Z - car.Z
        local far = max(.1, sqrt(dx * dx + dz * dz))
        if mode == "lane" then
            local facing = (sin(car.H) * dx + cos(car.H) * dz) / far
            if stage.Alarm and not car.Mad and far < stage.Reach then
                car.Wait = (car.Wait or rng:NextNumber(.1, 1.1)) - dt
                if car.Wait <= 0 then self:React(car, far, facing) end
            end
            local want = if car.Plan then car.Top else 11
            if not car.Mad then
                for _, c in self.List do
                    if c ~= car and c.Mode ~= "off" then
                        local ax, az = c.X - car.X, c.Z - car.Z
                        local ahead, side = ax * sin(car.H) + az * cos(car.H), abs(ax * cos(car.H) - az * sin(car.H))
                        if ahead > 0 and ahead < 16 + car.V * .5 and side < 2.6 then want = min(want, max(0, (ahead - 8) * 1.2)) end
                    end
                end
            end
            car.V += math.clamp(want - car.V, -dt * 20, dt * (if car.Mad then 17 else 7))
            car.D += car.V * dt
            if car.D > car.Lane.Total - 1 or car.D < 1 or car.Mad and far > 230 then
                car.Mode = "off"
                car.Main.CanCollide = false
                for i, p in car.Parts do table.insert(parts, p); table.insert(frames, PARK) end
                continue
            end
            local x, z, h = along(car.Lane, car.D)
            local x2, z2 = along(car.Lane, car.D + 3)
            if x2 ~= x or z2 ~= z then h = atan2(x2 - x, z2 - z) end
            local weave = if car.Mad then sin(self.Time * 4.4 + car.Seed) * min(1, (self.Time - car.Mad)) else 0
            car.X, car.Z, car.Y = x + cos(h) * weave * 1.1, z - sin(h) * weave * 1.1, car.Lane.Y
            local goal = h + weave * .28
            car.H += turned(car.H, goal) * min(1, dt * 9)
            if car.Lose and car.Mad and self.Time - car.Mad > car.Lose then self:Skid(car, rng:NextNumber(1.6, 3) * (if rng:NextNumber() < .5 then 1 else -1)) end
        elseif mode == "veer" then
            if car.Target then
                local want = atan2(car.Target.X - car.X, car.Target.Z - car.Z)
                car.H += math.clamp(turned(car.H, want), -dt * 1.9, dt * 1.9) + sin(self.Time * 9 + car.Seed) * dt * .5
            else
                car.H += car.Veer * dt
                car.Veer *= math.exp(-dt * .9)
            end
            car.V += math.clamp(car.Top - car.V, -dt * 20, dt * 16)
            car.X += sin(car.H) * car.V * dt
            car.Z += cos(car.H) * car.V * dt
            if self.Time - car.Mad > 4.5 then self:Skid(car, 1.6) end
        elseif mode == "skid" then
            local v = sqrt(car.VX ^ 2 + car.VZ ^ 2)
            local slow = max(0, v - dt * 15) / max(v, .01)
            car.VX *= slow; car.VZ *= slow
            car.H += car.Spin * dt * min(1, v / 7)
            car.X += car.VX * dt
            car.Z += car.VZ * dt
            if rng:NextNumber() < dt * 14 then stage.Fx:Dust(Vector3.new(car.X - sin(car.H) * car.Long * .4, car.Y + .3, car.Z - cos(car.H) * car.Long * .4), .8, 1) end
            if v < .6 then
                car.Mode, car.V = "rest", 0
                car.Hazard = true
                self:Mark(car, false)
                self:Empty(car)
            end
        elseif mode == "phys" then
            car.Age += dt
            local frame = car.Main.CFrame * (car.Offsets[table.find(car.Parts, car.Main) or 1]:Inverse())
            local v = car.Main.AssemblyLinearVelocity
            local ahead = -frame.LookVector
            car.X, car.Y, car.Z = frame.X, frame.Y, frame.Z
            if abs(ahead.X) + abs(ahead.Z) > .3 then car.H = atan2(ahead.X, ahead.Z) end
            if car.Bump and v.Magnitude < car.Bump * .6 and car.Age > .15 then
                stage.Fx:Sparks(car.Main.Position, 8)
                stage.Fx:Dust(car.Main.Position - Vector3.yAxis, 1.8, 3)
                if car.Bump > 22 then stage.Noise:Play("Crash", car.Main.Position, .5) end
            end
            car.Bump = if v.Magnitude > 10 then v.Magnitude else nil
            car.Still = if v.Magnitude < 1.2 then car.Still + dt else 0
            if car.Still > .7 or car.Age > 9 then self:Sleep(car) end
            if car.Y < car.High * .2 and not car.Wet and not ground:Height(car.X, car.Z) then
                car.Wet, car.Smoke, car.Hazard = true, nil, nil
                stage.Fx:Splash(Vector3.new(car.X, car.Y, car.Z))
                stage.Fx:Splash(Vector3.new(car.X + 1, car.Y, car.Z + 1))
            end
            if car.Y < -40 then car.Mode = "rest"; self:Sleep(car); car.Mode = "off" end
        end
        if self.Eye then self:Round(car, dt) end
        local moving = car.Mode == "lane" or car.Mode == "veer" or car.Mode == "skid"
        local vx, vy, vz = speedOf(car)
        local v = sqrt(vx * vx + vz * vz)
        if v > 7 and (car.Mad or car.Mode == "phys") then
            local nx, nz = vx / v, vz / v
            local reach = car.Long * .42
            local fx, fz = car.X + nx * reach, car.Z + nz * reach
            -- People roll over the bonnet.
            stage.Crowd:Blast(Vector3.new(fx, 0, fz), car.Wide * .5 + .5, function(px, pz)
                return Vector3.new(vx * .75 + px * 6, 15 + v * .35, vz * .75 + pz * 6)
            end)
            stage.Wreck:Knock(fx, fz, car.Wide * .5, vx * .9, vz * .9, v)
            for j, other in self.List do
                if other ~= car and other.Mode ~= "off" and (j > index or other.Mode == "rest" or other.Mode == "phys") and not other.Flat and touching(car, other) then self:Crash(car, other) end
            end
            if moving and car.Mode ~= "off" then
                local _, _, wall = ground:Push(fx, fz, car.Wide * .4)
                if wall then
                    local at = Vector3.new(fx, car.Y + 1, fz)
                    self:Smash(car, at, v)
                    self:Wake(car, Vector3.new(-vx * 1.25, min(10, v * .3), -vz * 1.25), Vector3.new(-nz * v * .05, rng:NextNumber(-2, 2), nx * v * .05))
                    self:Empty(car)
                    stage.Wreck:Bump(wall.Part, at, v)
                end
            end
        end
        if car.Mode == "lane" or car.Mode == "veer" or car.Mode == "skid" then
            local dip = if car.Mode == "skid" then .05 else 0
            local base = CFrame.new(car.X, car.Y, car.Z) * CFrame.Angles(dip, car.H, if car.Mode == "skid" then car.Spin * .03 else 0)
            for i, p in car.Parts do table.insert(parts, p); table.insert(frames, base * car.Offsets[i]) end
        end
        if car.Smoke and car.Mode ~= "off" then
            car.Smoke -= dt
            if car.Smoke <= 0 then car.Smoke = nil
            elseif rng:NextNumber() < dt * 4.5 then
                stage.Fx:Smoke(Vector3.new(car.X + sin(car.H) * car.Long * .33, car.Y + car.High * (if car.Flat then .4 else .8), car.Z + cos(car.H) * car.Long * .33), .8)
            end
        end
    end
    if #parts > 0 then workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged) end
    stage.Fx:Blink(self.List)
end

function Traffic:Reset()
    for _, car in self.List do
        for _, w in car.Welds do w:Destroy() end
        for _, m in car.Marks or {} do m:Destroy() end
        for i, p in car.Parts do
            p.Anchored = true
            p.AssemblyLinearVelocity, p.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
            p.Size, p.CanCollide, p.CollisionGroup = car.Sizes[i], false, "Default"
            if car.Kind == "parked" then p.CFrame = car.Frames[i] end
        end
    end
    table.clear(self.List)
    if self.Folder then self.Folder:Destroy(); self.Folder = nil end
end

return Traffic
