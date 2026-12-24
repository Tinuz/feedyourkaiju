-- Moves everything that lives in one world: cars, trains, people, boats, birds, wheels and clouds.
-- Every position follows from the clock alone, so all players see the same street and nothing has to be sent.
local Life = {}
Life.__index = Life

local SMOOTH = 1 -- seconds to get up to speed after a stop
local HIDDEN = CFrame.new(0, -600, 0)

local function track(m)
    local points, lengths, total = {}, {0}, 0
    for i = 1, #m.pts, 2 do table.insert(points, Vector3.new(m.pts[i], 0, m.pts[i + 1])) end
    for i = 2, #points do
        total += (points[i] - points[i - 1]).Magnitude
        lengths[i] = total
    end
    return {Points = points, Lengths = lengths, Total = total}
end

local function heading(a: Vector3, b: Vector3): number
    return math.atan2(b.X - a.X, b.Z - a.Z)
end

local function turned(a: number, b: number, t: number): number
    return a + ((b - a + math.pi) % (2 * math.pi) - math.pi) * t
end

-- Point and direction at a distance along the track. Directions blend, so nothing snaps round in a bend.
local function sample(line, d: number): (Vector3, number)
    local lengths, points = line.Lengths, line.Points
    d = math.clamp(d, 0, line.Total)
    local lo, hi = 1, #lengths
    while hi - lo > 1 do
        local mid = (lo + hi) // 2
        if lengths[mid] <= d then lo = mid else hi = mid end
    end
    local span = math.max(lengths[hi] - lengths[lo], 1e-4)
    local t = (d - lengths[lo]) / span
    local here = heading(points[lo], points[hi])
    if t > .5 and hi < #points then
        here = turned(here, heading(points[hi], points[hi + 1]), t - .5)
    elseif t < .5 and lo > 1 then
        here = turned(here, heading(points[lo - 1], points[lo]), .5 - t)
    end
    return points[lo]:Lerp(points[hi], t), here
end

-- The legs between stops, each with a soft start and end.
local function timetable(m, total: number)
    local legs, clock, from = {}, 0, 0
    local stops = {}
    for _, stop in m.stops or {} do table.insert(stops, stop) end
    table.sort(stops, function(a, b) return a.at < b.at end)
    local function leg(to: number, wait: number)
        local length = to - from
        if length > .1 then
            local soft = if m.stops then math.min(SMOOTH, length / m.speed) else 0
            local time = length / m.speed + soft
            table.insert(legs, {Start = clock, Time = time, From = from, Length = length, Soft = soft})
            clock += time
        end
        if wait > 0 then
            table.insert(legs, {Start = clock, Time = wait, From = to, Length = 0, Soft = 0})
            clock += wait
        end
        from = to
    end
    for _, stop in stops do leg(stop.at * total, stop.wait or 3) end
    leg(total, 0)
    return legs, clock
end

local function distance(m, legs, time: number): number
    for _, leg in legs do
        if time <= leg.Start + leg.Time then
            local t, soft = time - leg.Start, leg.Soft
            if leg.Length == 0 then return leg.From end
            if soft == 0 then return leg.From + m.speed * t end
            if t < soft then return leg.From + m.speed * t * t / (2 * soft) end
            if t > leg.Time - soft then return leg.From + leg.Length - m.speed * (leg.Time - t) ^ 2 / (2 * soft) end
            return leg.From + m.speed * (t - soft / 2)
        end
    end
    return legs[#legs].From + legs[#legs].Length
end

local Kinds = {}

function Kinds.path(m)
    local line = track(m)
    local legs, round = timetable(m, line.Total)
    local count = m.cars and #m.cars or 1
    local gap = m.gap or 0
    local tail = (count - 1) * gap
    local begin = (m.start or 0) * round
    local walks = m.Model:find("Person", 1, true) ~= nil
    local turn = if walks then .6 else 2.4
    return function(time: number, k: number): CFrame
        time += begin
        local back, spun = false, 0
        local d
        if m.loop then
            d = (distance(m, legs, time % round) - (k - 1) * gap) % line.Total
        elseif m.back == false then
            -- One way: the last car leaves the map before the first one comes back.
            d = distance(m, legs, time % round)
            if tail > 0 then
                local extra = tail / m.speed
                local now = time % (round + extra)
                d = if now <= round then distance(m, legs, now) else line.Total + (now - round) * m.speed
            end
            d -= (k - 1) * gap
            if d < 0 or d > line.Total then return HIDDEN end
        else
            local now = time % (2 * (round + turn))
            if now < round then
                d = distance(m, legs, now)
            elseif now < round + turn then
                d, spun = line.Total, (now - round) / turn
            elseif now < 2 * round + turn then
                d, back = line.Total - distance(m, legs, now - round - turn), true
            else
                d, back, spun = 0, true, (now - 2 * round - turn) / turn
            end
            d += if back then (k - 1) * gap else -(k - 1) * gap
        end
        local at, h = sample(line, d)
        if back then h += math.pi end
        if spun > 0 then h += math.pi * spun end
        local y = m.y or 0
        local tilt = CFrame.identity
        if walks and not m.Loose then
            y += math.abs(math.sin(d * 2.1)) * .09
            tilt = CFrame.Angles(0, 0, math.sin(d * 2.1) * .05)
        elseif m.wake then
            y += math.sin(time * 2.6) * .12
            tilt = CFrame.Angles(-.06, 0, 0)
        end
        return CFrame.new(at.X, y, at.Z) * CFrame.Angles(0, h, 0) * tilt
    end
end

-- The timetable of one mover, for whoever moves its picture instead of Life.
Life.Path = Kinds.path

local function rest(m): CFrame
    return CFrame.new(m.x, m.y or 0, m.z) * CFrame.Angles(0, math.rad(m.t or 0), 0)
end

function Kinds.spin(m)
    local base = rest(m)
    return function(time)
        local a = math.rad(time * m.speed % 360)
        return base * (if m.axis == "y" then CFrame.Angles(0, a, 0) elseif m.axis == "x" then CFrame.Angles(a, 0, 0) else CFrame.Angles(0, 0, a))
    end
end

function Kinds.wheel(m)
    local t = math.rad(m.t or 0)
    local hub, right = Vector3.new(m.hub[1], m.hub[2], m.hub[3]), Vector3.new(math.cos(t), 0, -math.sin(t))
    return function(time)
        local a = m.phase + math.rad(time * m.speed % 360)
        return CFrame.new(hub + right * math.cos(a) * m.r + Vector3.yAxis * math.sin(a) * m.r) * CFrame.Angles(0, t, 0)
    end
end

function Kinds.sway(m)
    local base, a = rest(m), math.rad(m.angle)
    return function(time)
        local w = time * m.speed * math.pi * 2
        return base * CFrame.Angles(math.sin(w) * a, 0, math.sin(w * .77 + 1) * a)
    end
end

function Kinds.bob(m)
    local base = rest(m)
    local w, shift = (m.speed or .22) * math.pi * 2, m.x * .13 + m.z * .07
    local high, roll = if m.spin then .9 else .22, if m.spin then 0 else .035
    return function(time)
        local a = time * w + shift
        return base * CFrame.new(0, math.sin(a) * high, 0) * CFrame.Angles(math.sin(a * .8) * roll, math.rad((m.spin or 0) * time % 360), math.cos(a) * roll)
    end
end

function Kinds.orbit(m)
    local centre = Vector3.new(m.x, m.y, m.z)
    local drone = m.Model == "Drone"
    return function(time)
        local a = m.phase + time * m.speed / m.r
        local at = centre + Vector3.new(math.cos(a) * m.r, math.sin(time * .7 + m.phase) * (if drone then .8 else 2), math.sin(a) * m.r)
        return CFrame.new(at) * CFrame.Angles(0, -a, 0) * CFrame.Angles(0, 0, if drone then -.05 else .22)
    end
end

function Kinds.drift(m)
    local base = rest(m)
    local smoke = m.Model == "Smoke"
    return function(time)
        if smoke then return base * CFrame.new(math.sin(time * .5 + m.x) * .5, math.sin(time * .35 + m.x) * .6, 0) end
        return base + Vector3.new(math.sin(time * m.speed / 140 + m.x) * 140, 0, 0)
    end
end

-- A container crane: out over the ship, down, up, back over the quay, down, up.
function Kinds.trolley(m)
    local a, b, t = Vector3.new(m.a[1], m.y, m.a[2]), Vector3.new(m.b[1], m.y, m.b[2]), math.rad(m.t or 0)
    local go, down, hold = (a - b).Magnitude / m.speed, m.low / 5, 1.4
    local half = go + down * 2 + hold
    local function soft(x) return x * x * (3 - 2 * x) end
    return function(time)
        local now = (time + m.phase * half * 2) % (half * 2)
        local from, to = a, b
        if now >= half then now -= half; from, to = b, a end
        local at, low = to, 0
        if now < go then at = from:Lerp(to, soft(now / go))
        elseif now < go + down then low = soft((now - go) / down)
        elseif now < go + down + hold then low = 1
        else low = 1 - soft((now - go - down - hold) / down) end
        return CFrame.new(at - Vector3.yAxis * low * m.low) * CFrame.Angles(0, t, 0), at + Vector3.yAxis * .5
    end
end

local function cable(parent: Instance): BasePart
    local part = Instance.new("Part")
    part.Name = "Cable"
    part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
    part.Material = Enum.Material.SmoothPlastic
    part.Color = require(script.Parent.Parent.ArtTokens).Color.Hull
    part.Size = Vector3.new(.5, 1, .5)
    part.Parent = parent
    return part
end

local function wake(boat: Model, made: {Instance})
    local hull = boat:FindFirstChildWhichIsA("BasePart")
    if not hull then return end
    local left, right = Instance.new("Attachment"), Instance.new("Attachment")
    left.Position, right.Position = Vector3.new(-1.1, -.55, -3.6), Vector3.new(1.1, -.55, -3.6)
    left.Parent, right.Parent = hull, hull
    table.insert(made, left)
    table.insert(made, right)
    local foam = Instance.new("Trail")
    foam.Attachment0, foam.Attachment1 = left, right
    foam.Color = ColorSequence.new(require(script.Parent.Parent.ArtTokens).Color.Foam)
    foam.Transparency = NumberSequence.new(.25, 1)
    foam.WidthScale = NumberSequence.new(1, 3.4)
    foam.Lifetime, foam.LightInfluence = 2.6, 1
    foam.Parent = hull
    table.insert(made, foam)
end

-- cars: the names of models that Panic drives in an attack. With cars given, the people are left to Panic as well: they
-- come back as Walkers (a timetable) and Standing (a place), and their stiff models leave the street.
function Life.new(world: Model, data, cars: {[string]: boolean}?)
    local self = setmetatable({Parts = {}, Offsets = {}, Movers = {}, Frames = {}, Walkers = {}, Standing = {}, Drivers = {}, Made = {}, Held = false}, Life)
    local origin = CFrame.new(data.Origin[1], data.Origin[2], data.Origin[3])
    local life = world:WaitForChild("Life")
    for i, m in data.Movers do
        local make = Kinds[m.Kind]
        if not make then continue end
        local name = m.Model or ""
        local person = cars ~= nil and m.Kind == "path" and name:find("^Person%d") ~= nil
        if person then m = table.clone(m); m.Loose = true end
        local where = make(m)
        for k = 1, m.cars and #m.cars or 1 do
            local object = life:FindFirstChild(("%d_%d"):format(i, k))
            if person then
                -- Out of sight and not destroyed: the next attack finds the world as the server sent it.
                for _, part in object and object:GetChildren() or {} do if part:IsA("BasePart") then part.Transparency = 1 end end
                table.insert(self.Walkers, {Where = where, Car = k})
                continue
            end
            if not object then continue end
            local first = #self.Parts + 1
            for _, part in object:GetChildren() do
                if part:IsA("BasePart") then
                    table.insert(self.Parts, part)
                    table.insert(self.Offsets, object.WorldPivot:ToObjectSpace(part.CFrame))
                end
            end
            local mover = {Where = where, Car = k, First = first, Last = #self.Parts}
            if m.Kind == "trolley" then mover.Cable = cable(object); table.insert(self.Made, mover.Cable) end
            if m.wake then wake(object, self.Made) end
            table.insert(self.Movers, mover)
            if cars and cars[name] and not m.cars then
                mover.Driven = true
                table.insert(self.Drivers, {Object = object, Name = name, Mover = m, Where = where, Car = k,
                    Parts = table.move(self.Parts, first, #self.Parts, 1, {}), Offsets = table.move(self.Offsets, first, #self.Parts, 1, {})})
            end
        end
    end
    for _, thing in if cars then world:WaitForChild("Props"):GetChildren() else {} do
        if thing.Name:find("^Person%d") and thing:IsA("BasePart") then
            table.insert(self.Standing, {CFrame = thing.CFrame, Position = thing.Position})
            thing.Transparency = 1
        end
    end
    self.Origin = origin
    return self
end

-- While held, the cars belong to the panic and Life leaves them alone.
function Life:Hold(on: boolean)
    self.Held = on
end

function Life:Step(time: number)
    local frames, offsets, origin = self.Frames, self.Offsets, self.Origin
    for _, mover in self.Movers do
        if self.Held and mover.Driven then
            for i = mover.First, mover.Last do frames[i] = self.Parts[i].CFrame end
            continue
        end
        local frame, hook = mover.Where(time, mover.Car)
        frame = origin * frame
        for i = mover.First, mover.Last do frames[i] = frame * offsets[i] end
        if mover.Cable then
            local top, bottom = origin * hook, frame.Position
            mover.Cable.Size = Vector3.new(.5, math.max(.1, top.Y - bottom.Y), .5)
            mover.Cable.Position = Vector3.new(bottom.X, (top.Y + bottom.Y) / 2, bottom.Z)
        end
    end
    workspace:BulkMoveTo(self.Parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

-- What it hung on the boats and the cranes goes. Where the parts stood before is for whoever opened the world.
function Life:Destroy()
    for _, thing in self.Made do thing:Destroy() end
    table.clear(self.Made)
end

return Life
