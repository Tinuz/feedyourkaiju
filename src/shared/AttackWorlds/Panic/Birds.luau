-- Pigeons on the pavement. They peck, hop and turn; when the Kaiju comes near they burst into the air.
local Birds = {}
Birds.__index = Birds

local sin, cos, sqrt = math.sin, math.cos, math.sqrt
local rng = Random.new()
local PARK = CFrame.new(0, -470, 0)

function Birds.new(stage, flocks: number)
    local self = setmetatable({Stage = stage, List = {}, Time = 0}, Birds)
    local folder = Instance.new("Folder")
    folder.Name = "Birds"
    local o, data = stage.Origin.Position, stage.Data
    local spots = {}
    local s = data.Square
    for i = 1, 60 do
        if #spots >= flocks then break end
        local x, z
        if #spots == 0 then
            local a = i * 2.4
            x, z = o.X + s[1] + cos(a) * (6 + i), o.Z + s[2] + sin(a) * (6 + i)
        else
            local pts = data.Routes[1].Points
            local k = rng:NextInteger(2, #pts // 2 - 1)
            local dx, dz = pts[k * 2 + 1] - pts[k * 2 - 1], pts[k * 2 + 2] - pts[k * 2]
            local m, side = sqrt(dx * dx + dz * dz), stage.Pavement * (if rng:NextNumber() < .5 then 1 else -1)
            x, z = o.X + pts[k * 2 - 1] + dz / m * side, o.Z + pts[k * 2] - dx / m * side
        end
        if stage.Ground:Free(x, z) then table.insert(spots, Vector3.new(x, stage:Step0(x, z), z)) end
    end
    local pieces = stage.Cast.Pieces
    for _, spot in spots do
        for _ = 1, 9 do
            local parts = {pieces.PigeonBody:Clone(), pieces.PigeonWing:Clone(), pieces.PigeonWing:Clone()}
            for _, p in parts do p.CastShadow, p.Parent = false, folder end
            local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(.4, 3.4)
            table.insert(self.List, {Parts = parts, Home = spot + Vector3.new(cos(a) * r, 0, sin(a) * r), H = rng:NextNumber(0, 6), Seed = rng:NextNumber(0, 9), Up = nil})
        end
    end
    self.Body, self.Wing = pieces.PigeonBody:GetAttribute("Offset"), pieces.PigeonWing:GetAttribute("Offset")
    folder.Parent = stage.Folder
    return self
end

function Birds:Step(dt: number)
    self.Time += dt
    local stage, t = self.Stage, self.Time
    local k = stage.Kaiju
    local parts, frames = {}, {}
    for _, b in self.List do
        if b.Gone or (b.Home - stage.Eye).Magnitude > 240 then continue end
        local at
        local flap, fold = 0, 1.35
        if not b.Up then
            if stage.Attack and (b.Home.X - k.X) ^ 2 + (b.Home.Z - k.Z) ^ 2 < 85 ^ 2 then b.Up, b.Late = 0, rng:NextNumber(0, .5) end
            local peck = math.max(0, sin(t * 5 + b.Seed * 3)) * (if sin(t * .7 + b.Seed) > 0 then 1 else 0)
            b.H += (if sin(t * 1.3 + b.Seed * 2) > .95 then dt * 4 else 0)
            local go = sin(t * .4 + b.Seed) * .6
            at = CFrame.new(b.Home + Vector3.new(sin(b.H) * go, .2, cos(b.H) * go)) * CFrame.Angles(0, b.H, 0) * CFrame.Angles(peck * .7, 0, 0)
        else
            b.Up += dt
            local u = math.max(0, b.Up - b.Late)
            local dx, dz = b.Home.X - k.X, b.Home.Z - k.Z
            local m = math.max(1, sqrt(dx * dx + dz * dz))
            b.OX, b.OZ = b.OX or dx / m, b.OZ or dz / m
            local out = u * 15 + u * u * 3
            local bend = sin(b.Seed * 4) * u * 6
            local p = b.Home + Vector3.new(b.OX * out + b.OZ * bend, math.min(46, u * 9 + u * u * 2.4) + sin(u * 7 + b.Seed) * .5, b.OZ * out - b.OX * bend)
            at = CFrame.lookAlong(p, -Vector3.new(b.OX * 15 + b.OZ * 6 * sin(b.Seed * 4), 7, b.OZ * 15 - b.OX * 6 * sin(b.Seed * 4)))
            flap, fold = sin(t * 34 + b.Seed) * 1.05, 0
            if u > 6 then b.Gone = true end
        end
        if b.Gone then
            for _, p in b.Parts do table.insert(parts, p); table.insert(frames, PARK) end
            continue
        end
        table.insert(parts, b.Parts[1]); table.insert(frames, at * self.Body)
        local side = CFrame.new(.12, .1, .02) * CFrame.Angles(0, fold, flap)
        table.insert(parts, b.Parts[2]); table.insert(frames, at * side * self.Wing)
        -- The other wing is the same wing turned over.
        table.insert(parts, b.Parts[3]); table.insert(frames, at * CFrame.new(-.12, .1, .02) * CFrame.Angles(0, -fold, -flap) * CFrame.Angles(0, 0, math.pi) * self.Wing)
    end
    if #parts > 0 then workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged) end
end

function Birds:Reset()
    for _, b in self.List do b.Up, b.Gone, b.OX, b.OZ = nil, nil, nil, nil end
end

return Birds
