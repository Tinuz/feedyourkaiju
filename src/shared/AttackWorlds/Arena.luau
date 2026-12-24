-- The field of a raid, for the server and for the client: how high the floor lies, what stands in the way and which
-- buildings are targets. All of it comes from the plan of the world (Fields), so both sides agree without a model.
-- Places are studs from the middle of the world, as in every message of a raid.
local Fields = script.Parent:WaitForChild("Fields")

local Arena = {}
Arena.__index = Arena

local CELL, HALF = 2.5, 420 -- the floor is known per cell; further out than HALF nobody can walk
local WIDE = 2 * HALF / CELL
local LOW, STEP = -8, .1 -- one byte per cell: 0 is water, a hill or the end of the map

export type Box = {x: number, z: number, c: number, s: number, hx: number, hz: number, height: number, reach: number}

-- turn in degrees, as CFrame.Angles(0, turn, 0). reach: from the middle to a corner.
function Arena.box(x: number, z: number, turn: number, w: number, d: number, h: number): Box
    local a = math.rad(turn)
    return {x = x, z = z, c = math.cos(a), s = math.sin(a), hx = w / 2, hz = d / 2, height = h, reach = math.sqrt(w * w + d * d) / 2}
end

-- The nearest point of a box to x, z, and how far away that is: 0 inside.
function Arena.nearest(b: Box, x: number, z: number): (number, number, number)
    local dx, dz = x - b.x, z - b.z
    local lx, lz = dx * b.c - dz * b.s, dx * b.s + dz * b.c
    local nx, nz = math.clamp(lx, -b.hx, b.hx), math.clamp(lz, -b.hz, b.hz)
    return b.x + nx * b.c + nz * b.s, b.z - nx * b.s + nz * b.c, math.sqrt((lx - nx) ^ 2 + (lz - nz) ^ 2)
end

-- Pushes a circle out of a box, through the nearest side when it stands inside.
function Arena.push(b: Box, x: number, z: number, r: number): (number, number)
    local dx, dz = x - b.x, z - b.z
    local reach = b.reach + r
    if dx * dx + dz * dz >= reach * reach then return x, z end
    local lx, lz = dx * b.c - dz * b.s, dx * b.s + dz * b.c
    local nx, nz = math.clamp(lx, -b.hx, b.hx), math.clamp(lz, -b.hz, b.hz)
    local ox, oz = lx - nx, lz - nz
    local far = math.sqrt(ox * ox + oz * oz)
    if far >= r then return x, z end
    if far > 1e-3 then
        lx, lz = nx + ox / far * r, nz + oz / far * r
    elseif b.hx - math.abs(lx) < b.hz - math.abs(lz) then
        lx = (if lx < 0 then -1 else 1) * (b.hx + r)
    else
        lz = (if lz < 0 then -1 else 1) * (b.hz + r)
    end
    return b.x + lx * b.c + lz * b.s, b.z - lx * b.s + lz * b.c
end

-- Does the line from a to b stay out of a box that is pad wider on every side?
function Arena.misses(b: Box, ax: number, az: number, bx: number, bz: number, pad: number): boolean
    local px, pz = ax - b.x, az - b.z
    local x, z = px * b.c - pz * b.s, px * b.s + pz * b.c
    local vx, vz = bx - ax, bz - az
    local dx, dz = vx * b.c - vz * b.s, vx * b.s + vz * b.c
    if math.abs(dx) < 1e-5 then dx = 1e-5 end
    if math.abs(dz) < 1e-5 then dz = 1e-5 end
    local w, d = b.hx + pad, b.hz + pad
    local x1, x2, z1, z2 = (-w - x) / dx, (w - x) / dx, (-d - z) / dz, (d - z) / dz
    return math.max(0, math.min(x1, x2), math.min(z1, z2)) > math.min(1, math.max(x1, x2), math.max(z1, z2))
end

local made = {}
function Arena.of(key: string)
    if made[key] then return made[key] end
    local data = require(Fields:WaitForChild(key)) :: any
    local self = setmetatable({Start = Vector3.new(data.Start[1], 0, data.Start[2]), Yaw = math.rad(data.Yaw), Floor = buffer.create(WIDE * WIDE), Blocks = {}, Sites = {}}, Arena)
    local function fill(b: Box, top: number)
        local code = math.clamp(math.round((top - LOW) / STEP), 1, 255)
        for i = math.max(0, (b.x - b.reach + HALF) // CELL), math.min(WIDE - 1, (b.x + b.reach + HALF) // CELL) do
            for j = math.max(0, (b.z - b.reach + HALF) // CELL), math.min(WIDE - 1, (b.z + b.reach + HALF) // CELL) do
                local _, _, far = Arena.nearest(b, (i + .5) * CELL - HALF, (j + .5) * CELL - HALF)
                if far == 0 and buffer.readu8(self.Floor, j * WIDE + i) < code then buffer.writeu8(self.Floor, j * WIDE + i, code) end
            end
        end
    end
    for _, r in data.Floor do fill(Arena.box((r[1] + r[3]) / 2, (r[2] + r[4]) / 2, 0, r[3] - r[1], r[4] - r[2], 0), r[5]) end
    for _, r in data.Deck do fill(Arena.box(r[1], r[2], r[3], r[4], r[5], 0), r[6]) end
    for i, r in data.Block do self.Blocks[i] = Arena.box(r[1], r[2], r[3], r[4], r[5], r[6]) end
    for i, r in data.Sites do
        local b = Arena.box(r[2], r[3], r[4], r[5], r[6], r[7]) :: any
        -- Object: the name of the building in the world. Guard: the site of the generator that shields it.
        b.id, b.class, b.object, b.guard = i, r[1], r[8], r[9]
        b.w, b.d, b.pos = r[5], r[6], Vector3.new(r[2], 0, r[3])
        self.Sites[i] = b
    end
    made[key] = self
    return self
end

-- Height of the floor, or nil where nobody can stand.
function Arena:Height(x: number, z: number): number?
    local i, j = (x + HALF) // CELL, (z + HALF) // CELL
    if i < 0 or j < 0 or i >= WIDE or j >= WIDE then return nil end
    local code = buffer.readu8(self.Floor, j * WIDE + i)
    return if code > 0 then code * STEP + LOW else nil
end

-- A point of a message, which is always flat, on the ground.
function Arena:Lift(p: Vector3): Vector3
    return Vector3.new(p.X, self:Height(p.X, p.Z) or 0, p.Z)
end

return Arena
