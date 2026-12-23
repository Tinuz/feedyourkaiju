-- Fixed route through a list of plot-local points {x, y, z}, walked by distance.
local Path = {}
Path.__index = Path
local STEP = 8

local function spline(a, b, c, d, u)
    return .5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u * u * u)
end

function Path.new(points, closed)
    local p = {}
    for i, e in points do p[i] = Vector3.new(e[1], e[2], e[3]) end
    local n = #p
    local function pick(i)
        if closed then return p[(i - 1) % n + 1] end
        return p[math.clamp(i, 1, n)]
    end
    local marks, length = {{0, p[1]}}, 0
    for i = 1, closed and n or n - 1 do
        for k = 1, STEP do
            local at = spline(pick(i - 1), pick(i), pick(i + 1), pick(i + 2), k / STEP)
            length += (at - marks[#marks][2]).Magnitude
            table.insert(marks, {length, at})
        end
    end
    return setmetatable({marks = marks, length = length, closed = closed}, Path)
end

function Path:point(s)
    if self.closed then s %= self.length else s = math.clamp(s, 0, self.length) end
    local marks, low, high = self.marks, 1, #self.marks
    while high - low > 1 do
        local mid = (low + high) // 2
        if marks[mid][1] <= s then low = mid else high = mid end
    end
    local a, b = marks[low], marks[high]
    return a[2]:Lerp(b[2], if b[1] > a[1] then (s - a[1]) / (b[1] - a[1]) else 0)
end

-- Position and level heading (a mesh's nose is its -Z) at distance s.
function Path:at(s)
    local here = self:point(s)
    local way = (self:point(s + 1.5) - self:point(s - 1.5)) * Vector3.new(1, 0, 1)
    return here, if way.Magnitude > .01 then way.Unit else Vector3.zAxis
end

return Path
