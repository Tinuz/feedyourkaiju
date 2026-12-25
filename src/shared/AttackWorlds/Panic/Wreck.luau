-- Everything that breaks. Tall things topple around their foot, light things fly, bushes get flattened and buildings
-- shake, lose pieces, lean and at last sink into their own dust. Every change is written down, so Reset gives the
-- street back exactly as it was.
local Wreck = {}
Wreck.__index = Wreck

local sin, cos, sqrt, max, min = math.sin, math.cos, math.sqrt, math.max, math.min
local new, turn = CFrame.new, CFrame.fromAxisAngle
local rng = Random.new()
local GRID = 8
local PIECES = 46
local LOW, HIGH = 46, 130 -- up to HIGH a building can come down, but above LOW it takes ever more blows; the tallest only lose pieces
local STAYS = {crane = true, wheel = true} -- landmarks that move by themselves
local PARK = CFrame.new(0, -460, 0)

local TALL = {"^Lamp", "^Tree", "^Palm", "^Cypress", "^PowerPole", "^TrafficLight", "^TaxiSign", "^AppleTree", "^NovaMast", "^BusStop", "^RadioMast", "^Ladder", "^LifeTower"}
local LIGHT = {"Table", "Parasol", "Bench", "^Bin$", "Crate", "Barrel", "Mailbox", "Bicycle", "BikeRack", "Planter", "Fence", "Railing", "QuayRail", "Lounger", "BeachSpot", "SurfRack", "Bollard", "NovaPot",
    "Hydrant", "HayBale", "HayPile", "Guard", "Swing", "Slide", "Hoop", "Washing", "VegGarden", "Trailer", "Forklift", "^Kiosk$", "TreeGrate", "Flag"}
local SOFT = {"^Bush", "^Flowers", "^Hedge", "Patch$", "^Sunflowers", "^VegRows", "^Fern", "^Agave", "^Tuft", "^Bougain", "^MedianBed"}
local MADE = { -- what flies off a building
    house = {"ChunkPlank", "ChunkRoof", "ChunkWall", "ChunkPlank"}, barn = {"ChunkPlank", "ChunkPlank", "ChunkRoof"}, shop = {"ChunkWall", "ChunkPlank", "ChunkBrick", "ChunkGlass"},
    hotel = {"ChunkWall", "ChunkSlab", "ChunkGlass", "ChunkStone"}, brick = {"ChunkBrick", "ChunkBrick", "ChunkWall", "ChunkSlab"}, office = {"ChunkSlab", "ChunkGlass", "ChunkBrick", "ChunkWall"},
    tower = {"ChunkSlab", "ChunkGlass", "ChunkStone"}, nova = {"ChunkNova", "ChunkGlass", "ChunkNova", "ChunkSlab"}, other = {"ChunkWall", "ChunkStone", "ChunkPlank"},
}
local STRENGTH = {house = 70, shop = 85, shed = 40, barn = 130, greenhouse = 40, kiosk = 40, mill = 160, silo = 120, hotel = 210, brick = 190, hall = 230, warehouse = 200, tower = 220, office = 260}

local function matches(name: string, list: {string}): boolean
    for _, p in list do if name:find(p) then return true end end
    return false
end

local function partsOf(thing: Instance): {BasePart}
    if thing:IsA("BasePart") then return {thing} end
    local out = {}
    for _, d in thing:GetDescendants() do if d:IsA("BasePart") then table.insert(out, d) end end
    return out
end

function Wreck.new(stage)
    local self = setmetatable({Stage = stage, Cells = {}, Items = {}, Moving = {}, Buildings = {}, Rubble = {}, Pool = {}, Next = 0}, Wreck)
    for _, thing in stage.World.Props:GetChildren() do
        local name = thing.Name
        local class = if stage.Cast.Cars:FindFirstChild(name) then nil elseif matches(name, TALL) then "tall" elseif matches(name, LIGHT) then "light" elseif matches(name, SOFT) then "soft" else nil
        if class then self:Item(thing, class) end
    end
    for _, thing in stage.World.Buildings:GetChildren() do
        local parts = partsOf(thing)
        if #parts == 0 then continue end
        local base = thing:GetPivot()
        local w, h, d = thing:GetAttribute("Width") or 10, thing:GetAttribute("Height") or 10, thing:GetAttribute("Depth") or 10
        local kind = thing:GetAttribute("Kind") or ""
        local entry = {Object = thing, Parts = parts, Frames = {}, Base = base, W = w, H = h, D = d, Kind = kind, Falls = h <= HIGH and not STAYS[kind], HP = STRENGTH[kind] or 120, Hits = 0, Lean = 0, Goal = 0, Sink = 0, Shake = 0, Axis = Vector3.xAxis}
        entry.HP *= if entry.Falls then math.clamp(1 + (h - LOW) / 50, 1, 3) else 9
        entry.Full = entry.HP
        entry.Glow = {}
        for i, p in parts do
            entry.Frames[i] = p.CFrame
            if p.Material == Enum.Material.Neon or p.Name:find("Glow") then table.insert(entry.Glow, p) end
        end
        table.insert(self.Buildings, entry)
    end
    -- The invisible walls of a building, and whatever stands on its roof, belong to it.
    for _, b in self.Buildings do
        b.Walls = {}
        local right, back = b.Base.RightVector, b.Base.LookVector
        local function within(p: Vector3, margin: number): boolean
            local x, z = p.X - b.Base.X, p.Z - b.Base.Z
            return math.abs(x * right.X + z * right.Z) < b.W / 2 + margin and math.abs(x * back.X + z * back.Z) < b.D / 2 + margin
        end
        for _, wall in stage.Ground.Walls do
            if wall.Part.Name == "Wall" and within(wall.Part.Position, -1) then table.insert(b.Walls, wall.Part) end
        end
        if b.Falls and b.H > 8 then
            for _, thing in stage.World.Props:GetChildren() do
                if thing:IsA("BasePart") and thing.Position.Y > b.H * .7 and within(thing.Position, -.5) then
                    table.insert(b.Parts, thing)
                    table.insert(b.Frames, thing.CFrame)
                end
            end
        end
    end
    self.Folder = Instance.new("Folder")
    self.Folder.Name = "Pieces"
    self.Folder.Parent = stage.Folder
    return self
end

function Wreck:Item(thing: Instance, class: string)
    local parts = partsOf(thing)
    if #parts == 0 then return end
    local low, high = Vector3.one * 1e5, Vector3.one * -1e5
    for _, p in parts do low = low:Min(p.Position - p.Size / 2); high = high:Max(p.Position + p.Size / 2) end
    local at = (low + high) / 2
    if thing:IsA("Model") then at = Vector3.new(thing:GetPivot().X, at.Y, thing:GetPivot().Z) end
    local item = {Object = thing, Name = thing.Name, Class = class, Parts = parts, Frames = {}, Sizes = {}, X = at.X, Z = at.Z, Y = low.Y, High = high.Y - low.Y, Wide = math.min(high.X - low.X, high.Z - low.Z) / 2}
    for i, p in parts do item.Frames[i], item.Sizes[i] = p.CFrame, p.Size end
    local key = (item.X // GRID) * 65536 + item.Z // GRID
    self.Cells[key] = self.Cells[key] or {}
    table.insert(self.Cells[key], item)
    table.insert(self.Items, item)
    return item
end

function Wreck:Near(x: number, z: number, r: number, fn)
    for cx = (x - r) // GRID, (x + r) // GRID do
        for cz = (z - r) // GRID, (z + r) // GRID do
            for _, item in self.Cells[cx * 65536 + cz] or {} do
                if not item.Done then
                    local dx, dz = item.X - x, item.Z - z
                    fn(item, dx, dz, sqrt(dx * dx + dz * dz))
                end
            end
        end
    end
end

-- Falls over around its foot, in the direction x, z.
function Wreck:Topple(item, x: number, z: number, power: number)
    if item.Done then return end
    item.Done = true
    self.Stage.Wind:Drop(item.Object)
    local m = max(.01, sqrt(x * x + z * z))
    x, z = x / m, z / m
    table.insert(self.Moving, {Item = item, Kind = "topple", Axis = Vector3.new(z, 0, -x), Foot = Vector3.new(item.X, item.Y, item.Z), Angle = 0, Speed = .5 + power, Pull = 26 / sqrt(max(4, item.High)), X = x, Z = z,
        Stop = if item.Name:find("Tree") or item.Name:find("Cypress") then 1.36 else 1.5, Bounces = 0})
    local at = Vector3.new(item.X, item.Y, item.Z)
    self.Stage.Fx:Dust(at, 1.6, 3)
    if item.High > 6 then self.Stage.Noise:Play("Wood", at, .45) end
    if item.Name:find("Tree") or item.Name:find("Palm") or item.Name:find("Cypress") then self.Stage.Fx:Leaves(at + Vector3.yAxis * item.High * .7, 7, item.High * .25) end
    if item.Name:find("Lamp") or item.Name:find("Light") or item.Name:find("Pole") then self.Stage.Fx:Sparks(at + Vector3.yAxis * item.High * .9, 14) end
end

-- Throws a light thing through the air.
function Wreck:Launch(item, velocity: Vector3)
    if item.Done then return end
    item.Done = true
    self.Stage.Wind:Drop(item.Object)
    local middle = Vector3.zero
    for _, f in item.Frames do middle += f.Position end
    middle /= #item.Frames
    local offsets = {}
    for i, f in item.Frames do offsets[i] = f - middle end
    table.insert(self.Moving, {Item = item, Kind = "fly", Parts = item.Parts, Offsets = offsets, P = middle, V = velocity, R = CFrame.identity,
        Turn = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-.5, .5), rng:NextNumber(-1, 1)).Unit * rng:NextNumber(4, 11), Low = max(.3, min(item.High, item.Wide * 2) * .4), Hops = 0})
    if item.Name:find("Hydrant") then self.Stage.Fx:Fountain(Vector3.new(item.X, item.Y, item.Z)) end
end

function Wreck:Squash(item, x: number, z: number)
    item.Done = true
    self.Stage.Wind:Drop(item.Object)
    for i, p in item.Parts do
        local s = item.Sizes[i]
        p.Size = Vector3.new(s.X * 1.15, s.Y * .28, s.Z * 1.15)
        p.CFrame = item.Frames[i] - Vector3.yAxis * s.Y * .36
    end
    if item.High > 1.2 then self.Stage.Fx:Leaves(Vector3.new(item.X, item.Y + 1, item.Z), 4, 1.5) end
end

-- What the feet and the body of the Kaiju run over.
function Wreck:Trample(x: number, z: number, r: number, vx: number, vz: number)
    self:Near(x, z, r + 7, function(item, dx, dz, d)
        if item.Class == "tall" then
            if d < r + 1.6 then self:Topple(item, dx * .5 + vx * .4, dz * .5 + vz * .4, .7) end
        elseif item.Class == "light" then
            if d < r + min(3, item.Wide) then
                local k = 1 / max(d, .5)
                self:Launch(item, Vector3.new(dx * k * rng:NextNumber(9, 20) + vx * .7, rng:NextNumber(16, 34), dz * k * rng:NextNumber(9, 20) + vz * .7))
            end
        elseif d < r then
            self:Squash(item, vx, vz)
        end
    end)
end

-- A car runs into something: lamps and trees fall, tables fly.
function Wreck:Knock(x: number, z: number, r: number, vx: number, vz: number, speed: number)
    self:Near(x, z, r + 2, function(item, dx, dz, d)
        if d > r + min(1.6, max(.3, item.Wide * .5)) then return end
        if item.Class == "tall" then self:Topple(item, vx + dx * 4, vz + dz * 4, min(1.6, speed * .05))
        elseif item.Class == "light" then self:Launch(item, Vector3.new(vx * .8 + dx * 5, 8 + speed * .5, vz * .8 + dz * 5)) end
    end)
end

-- A slam or a sweep: everything loose within the radius.
function Wreck:Blast(at: Vector3, radius: number, power: number, fx: number, fz: number)
    self:Near(at.X, at.Z, radius, function(item, dx, dz, d)
        if d > radius + min(2, item.Wide) then return end
        local k, soft = 1 / max(d, .6), 1 - d / (radius + 3) * .6
        if item.Class == "tall" then self:Topple(item, dx * k + fx, dz * k + fz, 1.1 * power * soft)
        elseif item.Class == "light" then
            self:Launch(item, Vector3.new((dx * k + fx * 1.3) * 26 * soft * power, rng:NextNumber(24, 46) * soft * power, (dz * k + fz * 1.3) * 26 * soft * power))
        elseif d < radius * .7 then self:Squash(item, dx, dz) end
    end)
end

-- One loose piece from the box of pieces.
function Wreck:Toss(name: string, at: Vector3, velocity: Vector3, scale: number)
    local source = self.Stage.Cast.Pieces:FindFirstChild(name) :: BasePart?
    if not source then return end
    self.Next = self.Next % PIECES + 1
    local piece = self.Pool[self.Next]
    if not piece then
        piece = {}
        self.Pool[self.Next] = piece
    end
    if piece.Name ~= name then
        if piece.Part then piece.Part:Destroy() end
        piece.Part, piece.Name = source:Clone(), name
        piece.Part.Parent = self.Folder
    end
    for i, m in self.Moving do if m.Piece == piece then table.remove(self.Moving, i) break end end
    piece.Part.Size = source.Size * scale
    table.insert(self.Moving, {Piece = piece, Kind = "fly", Parts = {piece.Part}, Offsets = {(source:GetAttribute("Offset") :: CFrame).Rotation}, P = at, V = velocity, R = CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0),
        Turn = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1)).Unit * rng:NextNumber(3, 12), Low = max(.15, source.Size.Y * scale * .4), Hops = 0, Left = rng:NextNumber(7, 13), Scale = scale, Full = source.Size * scale})
end

local function chunksOf(b): {string}
    if b.Object.Name:find("^Nova") then return MADE.nova end
    return MADE[b.Kind] or MADE.other
end

-- The nearest point of a building, and how far it is.
local function edge(b, x: number, z: number): (number, number, number)
    local right, back = b.Base.RightVector, b.Base.LookVector
    local dx, dz = x - b.Base.X, z - b.Base.Z
    local lx, lz = math.clamp(dx * right.X + dz * right.Z, -b.W / 2, b.W / 2), math.clamp(dx * back.X + dz * back.Z, -b.D / 2, b.D / 2)
    local px, pz = b.Base.X + right.X * lx + back.X * lz, b.Base.Z + right.Z * lx + back.Z * lz
    return px, pz, sqrt((px - x) ^ 2 + (pz - z) ^ 2)
end

-- The game keeps the score: these buildings only change when it says so, and every one of them can come down.
-- full: health by the name of the building.
function Wreck:Judge(full: {[string]: number})
    local found = {}
    for _, b in self.Buildings do
        local hp = full[b.Object.Name]
        b.Falls = hp ~= nil
        if hp then
            b.HP, b.Full = hp, hp
            found[b.Object.Name] = b
        end
    end
    return found
end

-- left: the health it has after this blow, for a building that is judged.
function Wreck:Hurt(b, damage: number, x: number, z: number, px: number, pz: number, high: number, left: number?)
    if b.Down then return end
    local stage = self.Stage
    b.HP = left or b.HP - damage
    b.Hits += 1
    b.Shake = min(1, .35 + damage / 90)
    b.Moves = true
    local ox, oz = x - b.Base.X, z - b.Base.Z
    local m = max(.1, sqrt(ox * ox + oz * oz))
    ox, oz = ox / m, oz / m
    -- Leans away from the blow.
    b.Axis = Vector3.new(-oz, 0, ox)
    local worn = 1 - max(0, b.HP) / b.Full
    b.Goal = worn * (if not b.Falls then .02 elseif b.H > LOW then .045 else .085)
    local names = chunksOf(b)
    local reach = min(b.H * .85, high)
    for _ = 1, math.clamp(math.floor(damage / 12), 1, 7) do
        local y = b.Base.Y + rng:NextNumber(reach * .25, reach)
        local s = rng:NextNumber(-3.5, 3.5)
        self:Toss(names[rng:NextInteger(1, #names)], Vector3.new(px - oz * s + ox * .8, y, pz + ox * s + oz * .8),
            Vector3.new(ox * rng:NextNumber(5, 20) - oz * s * 2.5, rng:NextNumber(6, 26), oz * rng:NextNumber(5, 20) + ox * s * 2.5), rng:NextNumber(.7, if b.H > 20 then 1.7 else 1.25))
    end
    stage.Fx:Glass(Vector3.new(px + ox, b.Base.Y + reach * .6, pz + oz), 8)
    for _ = 1, 3 do stage.Fx:Dust(Vector3.new(px + ox * .6 - oz * rng:NextNumber(-4, 4), b.Base.Y + rng:NextNumber(1, reach), pz + oz * .6 + ox * rng:NextNumber(-4, 4)), 2.6, 2) end
    stage.Noise:Play("Crack", Vector3.new(px, b.Base.Y + 6, pz), .7)
    -- The people inside come out first.
    if b.Hits == 1 and b.H < 90 then stage:Pour(b, 5) end
    if b.HP <= 0 and b.Falls then self:Collapse(b, ox, oz) end
end

-- x, z: where the blow came from.
function Wreck:Collapse(b, x: number, z: number)
    if b.Down then return end
    local stage = self.Stage
    b.Down, b.Moves, b.Age, b.Last = true, true, 0, 0
    b.Goal = if b.H > LOW then rng:NextNumber(.07, .13) else rng:NextNumber(.14, .24)
    stage.Noise:Play("Fall", b.Base.Position, 1)
    stage.Noise:Play("Crack", b.Base.Position, 1)
    if b.Kind == "container" then
        -- A stack does not sink: it is thrown over and stays lying there.
        b.Moves = false
        self:Clear(b)
        local offsets = {}
        local middle = b.Base * new(0, b.H / 2, 0)
        for i, f in b.Frames do offsets[i] = middle:ToObjectSpace(f) end
        table.insert(self.Moving, {Kind = "fly", Parts = b.Parts, Offsets = offsets, P = middle.Position, V = Vector3.new(-x * rng:NextNumber(12, 22), rng:NextNumber(20, 32), -z * rng:NextNumber(12, 22)), R = middle.Rotation,
            Turn = (Vector3.new(-z, 0, x) + Vector3.yAxis * rng:NextNumber(-.4, .4)).Unit * rng:NextNumber(1.6, 2.6), Low = b.H * .46, Hops = 0, Flat = Vector3.new(b.W, b.H, b.D) / 2})
        return
    end
    -- The lights inside go out one after the other.
    b.Dark, b.Lit = {}, {}
    for i, p in b.Glow do b.Dark[i], b.Lit[i] = rng:NextNumber(0, .3), p.Transparency end
end

-- The place is open again: for the Kaiju, the cars and the people.
function Wreck:Clear(b)
    b.Open = true
    for _, wall in b.Walls do
        wall.CanCollide, wall.CanQuery = false, false
        self.Stage.Ground:Open(wall)
    end
end

-- Damage to all buildings that a blow reaches.
function Wreck:Hit(at: Vector3, radius: number, damage: number, high: number): number
    local n = 0
    for _, b in self.Buildings do
        if b.Down or (b.Base.X - at.X) ^ 2 + (b.Base.Z - at.Z) ^ 2 > (radius + b.W + b.D) ^ 2 then continue end
        local px, pz, d = edge(b, at.X, at.Z)
        if d < radius then
            self:Hurt(b, damage * (1 - d / radius * .4), at.X, at.Z, px, pz, high)
            n += 1
        end
    end
    return n
end

-- A car or a body bumps into a wall: a short shiver, no damage.
function Wreck:Bump(wall: BasePart, at: Vector3, force: number)
    for _, b in self.Buildings do
        if not b.Down and table.find(b.Walls, wall) then
            b.Shake, b.Moves = max(b.Shake, min(.3, force * .012)), true
            local names = chunksOf(b)
            for _ = 1, 2 do self:Toss(names[rng:NextInteger(1, #names)], at + Vector3.yAxis * 2, Vector3.new(rng:NextNumber(-8, 8), rng:NextNumber(8, 18), rng:NextNumber(-8, 8)), .5) end
            return
        end
    end
end

-- Rubble along the footprint. It grows out of the dust while the house sinks into it.
function Wreck:Heap(b)
    -- No bricks and beams in the metropolis: there the heap is low, and the slabs of the tower make it.
    local nova = b.Object.Name:find("^Nova") ~= nil
    local names = if nova then {"RubbleLow", "RubbleB"} else {"RubbleBig", "RubbleA", "RubbleB", "RubbleLow"}
    local across = math.clamp(math.floor(b.W * b.D / 70 + .5), 1, 5)
    for i = 1, across do
        local name = names[(i - 1) % #names + 1]
        local source = self.Stage.Cast.Pieces:FindFirstChild(name) :: BasePart?
        if not source then continue end
        local part = source:Clone()
        local offset = source:GetAttribute("Offset") :: CFrame
        local wide = max(source.Size.X, source.Size.Z)
        local s = min(if nova then 1.5 elseif b.H > LOW then 2.5 else 1.9, max(b.W, b.D) * .62 / wide)
        local size = Vector3.new(source.Size.X * s, source.Size.Y * s * math.clamp(b.H / 14, .8, if b.H > LOW then 2 else 1.5), source.Size.Z * s)
        local long = if b.W > b.D then 0 else math.pi / 2
        local at = b.Base * new(if b.W > b.D then ((i - .5) / across - .5) * b.W * .8 else rng:NextNumber(-.15, .15) * b.W, 0, if b.W > b.D then rng:NextNumber(-.15, .15) * b.D else ((i - .5) / across - .5) * b.D * .8)
            * CFrame.Angles(0, long + rng:NextNumber(-.5, .5), 0)
        part.Size = size
        local up = offset.Position * Vector3.new(s, 0, s) + Vector3.yAxis * size.Y / 2
        part.CFrame = at * new(up - Vector3.yAxis * size.Y) * offset.Rotation
        part.Parent = self.Folder
        table.insert(self.Rubble, {Part = part, From = part.CFrame, To = at * new(up) * offset.Rotation, B = b})
    end
    if b.H < 20 then return end
    -- Of a big building whole pieces of floor and wall stick out of the heap.
    local made = chunksOf(b)
    for i = 1, if nova then 18 else min(11, 4 + b.H // 14) do
        local source = self.Stage.Cast.Pieces:FindFirstChild(made[(i - 1) % #made + 1]) :: BasePart?
        if not source then continue end
        local part = source:Clone()
        part.Size *= rng:NextNumber(2.2, 3.4) * math.clamp(b.H / 45, .7, if nova then 2.3 else 1.7)
        local lie = b.Base * new(rng:NextNumber(-.42, .42) * b.W, part.Size.Magnitude * .16, rng:NextNumber(-.42, .42) * b.D) * CFrame.Angles(rng:NextNumber(-.7, .7), rng:NextNumber(0, 6.28), rng:NextNumber(-.7, .7))
        part.CFrame = lie - Vector3.yAxis * part.Size.Magnitude
        part.Parent = self.Folder
        table.insert(self.Rubble, {Part = part, From = part.CFrame, To = lie, B = b})
    end
end

function Wreck:Step(dt: number)
    local stage = self.Stage
    local parts, frames = {}, {}
    local gravity = Vector3.yAxis * workspace.Gravity
    for i = #self.Moving, 1, -1 do
        local m = self.Moving[i]
        if m.Kind == "topple" then
            m.Speed += sin(max(.09, m.Angle)) * m.Pull * dt * .55
            m.Angle += m.Speed * dt
            local item = m.Item
            if m.Angle >= m.Stop then
                m.Angle = m.Stop
                m.Bounces += 1
                if m.Bounces == 1 then
                    for k = .35, 1, .32 do stage.Fx:Dust(Vector3.new(item.X + m.X * item.High * k, item.Y + .3, item.Z + m.Z * item.High * k), 1.7, 2) end
                    if item.Name:find("Tree") or item.Name:find("Palm") then stage.Fx:Leaves(Vector3.new(item.X + m.X * item.High * .7, item.Y + 1.5, item.Z + m.Z * item.High * .7), 9, 3) end
                    if item.High > 7 then stage:Shake(.12, m.Foot) end
                end
                m.Speed *= -.24
                if m.Bounces >= 3 then table.remove(self.Moving, i) end
            end
            local swing = new(m.Foot) * turn(m.Axis, m.Angle) * new(-m.Foot)
            for k, p in item.Parts do table.insert(parts, p); table.insert(frames, swing * item.Frames[k]) end
        else
            if m.Rest then
                -- Loose pieces lie for a while and then shrink away; street furniture stays where it fell.
                if m.Left then
                    m.Left -= dt
                    if m.Left < 0 then
                        table.insert(parts, m.Parts[1]); table.insert(frames, PARK)
                        table.remove(self.Moving, i)
                    elseif m.Left < .6 then
                        m.Parts[1].Size = m.Full * max(.05, m.Left / .6)
                    end
                else
                    table.remove(self.Moving, i)
                end
                continue
            end
            m.V -= gravity * dt
            m.P += m.V * dt
            if m.Turn.Magnitude > 1e-3 then m.R = turn(m.Turn.Unit, m.Turn.Magnitude * dt) * m.R end
            local floor = stage.Ground:Height(m.P.X, m.P.Z) or -9
            if m.P.Y < floor + m.Low and m.V.Y < 0 then
                m.P = Vector3.new(m.P.X, floor + m.Low, m.P.Z)
                m.Hops += 1
                if floor < -8 then stage.Fx:Splash(Vector3.new(m.P.X, -2, m.P.Z)); m.Hops = 9 end
                if m.V.Y < -16 and m.Hops < 3 then stage.Fx:Dust(m.P, 1.2, 1) end
                m.V = Vector3.new(m.V.X * .55, -m.V.Y * .32, m.V.Z * .55)
                m.Turn *= .5
                if m.Flat then
                    -- A container comes down with a blow and lies flat on one of its sides.
                    m.Hops, m.V = 9, Vector3.zero
                    local best, up, half = -1, Vector3.yAxis, 1
                    for i, axis in {m.R.RightVector, m.R.UpVector, m.R.LookVector} do
                        if math.abs(axis.Y) > best then best, up, half = math.abs(axis.Y), axis * math.sign(axis.Y), if i == 1 then m.Flat.X elseif i == 2 then m.Flat.Y else m.Flat.Z end
                    end
                    m.P = Vector3.new(m.P.X, floor + half, m.P.Z)
                    local axis = up:Cross(Vector3.yAxis)
                    if axis.Magnitude > 1e-3 then m.R = turn(axis.Unit, math.acos(math.clamp(up.Y, -1, 1))) * m.R end
                    stage.Fx:Ring(m.P, 7, 12, 3)
                    stage.Noise:Play("Crash", m.P, 1)
                    stage:Shake(.35, m.P)
                end
                if m.Hops >= 4 or m.V.Magnitude < 4 then m.Rest = true end
            end
            local at = new(m.P) * m.R
            for k, p in m.Parts do table.insert(parts, p); table.insert(frames, at * m.Offsets[k]) end
        end
    end
    for _, b in self.Buildings do
        if not b.Moves then continue end
        b.Shake = max(0, b.Shake - dt * 1.7)
        b.Lean += (b.Goal - b.Lean) * min(1, dt * (if b.Down then 1.1 else 5))
        if b.Down then
            b.Age += dt
            local t = math.clamp(b.Age / (1.5 + b.H * .035), 0, 1)
            b.Sink = t * t * (b.H + 1.5)
            if not b.Heaped and t > .3 then b.Heaped = true; self:Heap(b) end
            b.Shake = max(b.Shake, .35 * (1 - t))
            for i, dark in b.Dark do if t > dark and b.Glow[i].Transparency < 1 then b.Glow[i].Transparency = 1 end end
            if t > .72 and not b.Open then self:Clear(b) end
            if b.Age > b.Last and t < 1 then
                b.Last = b.Age + .07
                for _ = 1, 3 do
                    local a = rng:NextNumber(0, 6.28)
                    local at = b.Base * Vector3.new(cos(a) * b.W * .55, rng:NextNumber(.5, 3), sin(a) * b.D * .55)
                    local out = (at - b.Base.Position) * Vector3.new(1, 0, 1)
                    stage.Fx:Billow(at, out.Unit * rng:NextNumber(8, 24) * (if b.H > LOW then 1.7 else 1) + Vector3.yAxis * rng:NextNumber(3, 12), rng:NextNumber(3, 6.5) * (if b.H > LOW then math.clamp(b.H / 40, 1.6, 2.6) else math.clamp(b.H / 14, .8, 1.6)))
                end
                local names = chunksOf(b)
                if rng:NextNumber() < .5 then
                    self:Toss(names[rng:NextInteger(1, #names)], b.Base * Vector3.new(rng:NextNumber(-.5, .5) * b.W, b.H * (1 - t) * .8, rng:NextNumber(-.5, .5) * b.D), Vector3.new(rng:NextNumber(-18, 18), rng:NextNumber(8, 24), rng:NextNumber(-18, 18)), rng:NextNumber(.8, 1.5))
                end
            end
            if b.Age > .15 and not b.Boomed and t > .55 then
                -- The blow of the fall: dust rolls down the street and whoever stands too close is swept off his feet.
                b.Boomed = true
                local at, wide = b.Base.Position, max(b.W, b.D) / 2
                stage:Shake(if b.H > LOW then .95 else .6, at)
                stage.Noise:Play("Slam", at, .8)
                stage.Wind:Gust(at, if b.H > LOW then 2 else 1.1)
                stage.Fx:Ring(at, wide * 1.6, 26, if b.H > LOW then 10 else 5)
                stage.Crowd:Blast(at, wide + 6, function(dx, dz) return Vector3.new(dx * 26, rng:NextNumber(20, 36), dz * 26) end)
            end
            for _, r in self.Rubble do
                if r.B == b then
                    local k = math.clamp((t - .3) / .7, 0, 1)
                    table.insert(parts, r.Part); table.insert(frames, r.From:Lerp(r.To, k * k * (3 - 2 * k)))
                end
            end
            if t >= 1 then
                -- Out of sight for good: what is under the floor must not be lit or drawn.
                b.Moves = false
                b.Sink = b.H + 60
            end
        elseif b.Shake <= 0 and math.abs(b.Goal - b.Lean) < 1e-3 then
            b.Moves = false
        end
        local s = b.Shake * b.Shake * .7
        local jig = new(rng:NextNumber(-s, s), 0, rng:NextNumber(-s, s))
        local foot = new(b.Base.Position)
        local swing = foot * new(0, -b.Sink, 0) * jig * turn(b.Axis, b.Lean) * foot:Inverse()
        for k, p in b.Parts do table.insert(parts, p); table.insert(frames, swing * b.Frames[k]) end
    end
    if #parts > 0 then workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged) end
end

function Wreck:Reset()
    for _, item in self.Items do
        if item.Done then
            item.Done = nil
            for i, p in item.Parts do p.Size, p.CFrame = item.Sizes[i], item.Frames[i] end
        end
    end
    for _, b in self.Buildings do
        if b.Hits > 0 or b.Shake > 0 or b.Lean > 0 then
            for i, p in b.Parts do p.CFrame = b.Frames[i] end
            for _, wall in b.Walls do wall.CanCollide, wall.CanQuery = true, true end
            for i, t in b.Lit or {} do b.Glow[i].Transparency = t end
        end
        b.HP, b.Hits, b.Lean, b.Goal, b.Sink, b.Shake = b.Full, 0, 0, 0, 0, 0
        b.Down, b.Moves, b.Heaped, b.Boomed, b.Open, b.Dark, b.Lit = nil, nil, nil, nil, nil, nil, nil
    end
    self.Stage.Ground:Close()
    for _, r in self.Rubble do r.Part:Destroy() end
    for _, piece in self.Pool do if piece.Part then piece.Part:Destroy() end end
    table.clear(self.Rubble)
    table.clear(self.Pool)
    table.clear(self.Moving)
end

return Wreck
