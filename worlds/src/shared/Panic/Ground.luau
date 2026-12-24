-- Where can you stand, and which way is away from the Kaiju? A grid over the invisible boxes of a world.
local Ground = {}
Ground.__index = Ground

local CELL = 4
local NONE = -1000
local STEP = 1.6 -- a box that ends this low above the floor is a deck you walk on, not a wall
local REACH = 38 -- cells the flood looks around the Kaiju

local floorOf, sqrt = math.floor, math.sqrt

function Ground.new(world: Instance)
    local self = setmetatable({}, Ground)
    local boxes = world:WaitForChild("Collision"):GetChildren()
    local x1, z1, x2, z2 = math.huge, math.huge, -math.huge, -math.huge
    for _, b in boxes do
        if b.Name ~= "Floor" then continue end
        x1, z1 = math.min(x1, b.Position.X - b.Size.X / 2), math.min(z1, b.Position.Z - b.Size.Z / 2)
        x2, z2 = math.max(x2, b.Position.X + b.Size.X / 2), math.max(z2, b.Position.Z + b.Size.Z / 2)
    end
    self.X, self.Z = x1, z1
    self.W, self.D = math.ceil((x2 - x1) / CELL), math.ceil((z2 - z1) / CELL)
    self.High = table.create(self.W * self.D, NONE) -- height of the floor, NONE = water or outside
    self.Wall = table.create(self.W * self.D, 0) -- how many boxes stand in the way
    self.Walls = {}
    for _, b in boxes do
        if b.Name == "Floor" then
            local top = b.Position.Y + b.Size.Y / 2
            self:Cells(b, 0, function(i) if top > self.High[i] then self.High[i] = top end end)
        end
    end
    for _, b in boxes do
        if b.Name == "Floor" then continue end
        local top, low = b.Position.Y + b.Size.Y / 2, b.Position.Y - b.Size.Y / 2
        local floor = self:Height(b.Position.X, b.Position.Z) or 0
        if b.Name == "Wall" and top < floor + STEP + (if floor == 0 then 1 else 0) then
            self:Cells(b, 0, function(i) if top > self.High[i] then self.High[i] = top end end)
        elseif low < floor + 6 then
            self:Cells(b, .9, function(i) self.Wall[i] += 1 end)
            local frame = b.CFrame
            table.insert(self.Walls, {Part = b, X = b.Position.X, Z = b.Position.Z, Frame = frame, Half = b.Size / 2, Top = top, Reach = sqrt(b.Size.X ^ 2 + b.Size.Z ^ 2) / 2})
        end
    end
    self.Dist, self.Mark = {}, {}
    self.Round, self.Queue = 0, {}
    return self
end

-- Every cell whose middle lies in the footprint of a box, grown by margin.
function Ground:Cells(box: BasePart, margin: number, fn: (number) -> ())
    local frame, half = box.CFrame, box.Size / 2
    local r = sqrt(half.X ^ 2 + half.Z ^ 2) + margin
    local p = frame.Position
    local right, back = frame.RightVector, frame.LookVector
    for cx = math.max(0, floorOf((p.X - r - self.X) / CELL)), math.min(self.W - 1, floorOf((p.X + r - self.X) / CELL)) do
        for cz = math.max(0, floorOf((p.Z - r - self.Z) / CELL)), math.min(self.D - 1, floorOf((p.Z + r - self.Z) / CELL)) do
            local dx, dz = self.X + (cx + .5) * CELL - p.X, self.Z + (cz + .5) * CELL - p.Z
            if math.abs(dx * right.X + dz * right.Z) <= half.X + margin and math.abs(dx * back.X + dz * back.Z) <= half.Z + margin then
                fn(cz * self.W + cx + 1)
            end
        end
    end
end

function Ground:Index(x: number, z: number): number?
    local cx, cz = floorOf((x - self.X) / CELL), floorOf((z - self.Z) / CELL)
    if cx < 0 or cz < 0 or cx >= self.W or cz >= self.D then return nil end
    return cz * self.W + cx + 1
end

function Ground:Height(x: number, z: number): number?
    local i = self:Index(x, z)
    local h = i and self.High[i]
    return if h and h > NONE then h else nil
end

function Ground:Free(x: number, z: number): boolean
    local i = self:Index(x, z)
    return i ~= nil and self.High[i] > NONE and self.Wall[i] == 0
end

-- Distances from the Kaiju through the streets, over a window around it. Run it a few times a second.
function Ground:Flood(x: number, z: number)
    local w, d, high, wall, dist, mark, queue = self.W, self.D, self.High, self.Wall, self.Dist, self.Mark, self.Queue
    self.Round += 1
    local round = self.Round
    local cx, cz = floorOf((x - self.X) / CELL), floorOf((z - self.Z) / CELL)
    local head, tail = 1, 0
    for ax = cx - 2, cx + 2 do
        for az = cz - 2, cz + 2 do
            if ax >= 0 and az >= 0 and ax < w and az < d then
                local i = az * w + ax + 1
                if high[i] > NONE and wall[i] == 0 then
                    mark[i], dist[i] = round, 0
                    tail += 1
                    queue[tail] = i
                end
            end
        end
    end
    while head <= tail do
        local i = queue[head]
        head += 1
        local ax, az, next = (i - 1) % w, (i - 1) // w, dist[i] + 1
        if next > REACH + 8 then break end
        if ax > 0 then
            local n = i - 1
            if mark[n] ~= round and high[n] > NONE and wall[n] == 0 then mark[n], dist[n] = round, next; tail += 1; queue[tail] = n end
        end
        if ax < w - 1 then
            local n = i + 1
            if mark[n] ~= round and high[n] > NONE and wall[n] == 0 then mark[n], dist[n] = round, next; tail += 1; queue[tail] = n end
        end
        if az > 0 then
            local n = i - w
            if mark[n] ~= round and high[n] > NONE and wall[n] == 0 then mark[n], dist[n] = round, next; tail += 1; queue[tail] = n end
        end
        if az < d - 1 then
            local n = i + w
            if mark[n] ~= round and high[n] > NONE and wall[n] == 0 then mark[n], dist[n] = round, next; tail += 1; queue[tail] = n end
        end
    end
end

-- Direction in which the street leads away from the Kaiju. Zero when this is a dead end.
function Ground:Away(x: number, z: number): (number, number)
    local i = self:Index(x, z)
    if not i or self.Mark[i] ~= self.Round then return 0, 0 end
    local dist, mark, round, w = self.Dist, self.Mark, self.Round, self.W
    local here = dist[i]
    local function at(n) return if n and mark[n] == round then dist[n] - here else -.7 end
    local gx, gz = at(i + 1) - at(i - 1), at(i + w) - at(i - w)
    local m = sqrt(gx * gx + gz * gz)
    if m < .1 then return 0, 0 end
    return gx / m, gz / m
end

-- Pushes a circle out of the walls. Returns the new place and whether something was in the way.
function Ground:Push(x: number, z: number, r: number): (number, number, any)
    local hit = nil
    for _, wall in self.Walls do
        if wall.Gone then continue end
        local dx, dz = x - wall.X, z - wall.Z
        local reach = wall.Reach + r
        if dx * dx + dz * dz > reach * reach then continue end
        local frame, half = wall.Frame, wall.Half
        local right, back = frame.RightVector, -frame.LookVector
        local lx, lz = dx * right.X + dz * right.Z, dx * back.X + dz * back.Z
        local nx, nz = math.clamp(lx, -half.X, half.X), math.clamp(lz, -half.Z, half.Z)
        local ox, oz = lx - nx, lz - nz
        local m = sqrt(ox * ox + oz * oz)
        if m >= r then continue end
        if m < 1e-3 then
            -- Inside: out through the nearest side.
            local sx, sz = half.X - math.abs(lx), half.Z - math.abs(lz)
            if sx < sz then lx = (if lx < 0 then -1 else 1) * (half.X + r) else lz = (if lz < 0 then -1 else 1) * (half.Z + r) end
        else
            lx, lz = nx + ox / m * r, nz + oz / m * r
        end
        x, z = wall.X + right.X * lx + back.X * lz, wall.Z + right.Z * lx + back.Z * lz
        hit = wall
    end
    return x, z, hit
end

-- A fallen building opens its cells and its walls.
function Ground:Open(part: BasePart)
    for _, wall in self.Walls do
        if wall.Part == part and not wall.Gone then
            wall.Gone = true
            self:Cells(part, .9, function(i) self.Wall[i] -= 1 end)
        end
    end
end

function Ground:Close()
    for _, wall in self.Walls do
        if wall.Gone then
            wall.Gone = nil
            self:Cells(wall.Part, .9, function(i) self.Wall[i] += 1 end)
        end
    end
end

return Ground
