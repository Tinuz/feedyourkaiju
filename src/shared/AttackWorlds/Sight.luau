-- Keeps the Kaiju in sight. Whatever stands between the camera and the Kaiju, its feet or the ground in front of it
-- turns see-through for as long as it is in the way: palm crowns, the viaduct, the high track, a passing train.
-- A building behind the Kaiju, seen from the camera, stays solid: that is what it is attacking.
-- Client only. Give it the size of the Kaiju; it never changes the Kaiju, the camera or the collisions.
local Sight = {}
Sight.__index = Sight

local FADE = .84 -- how see-through something in the way becomes
local EVERY = .1 -- seconds between two looks
local MARGIN = 1.5
local UNDERFOOT = 3.5 -- a bridge, a quay or an exit plate that stays under this height carries the Kaiju: never fades

-- ground: height of the floor the Kaiju walks on.
function Sight.new(world: Instance, ground: number?)
    local floor = (ground or 0) + UNDERFOOT
    local self = setmetatable({}, Sight)
    self.items, self.active, self.blocked, self.hidden, self.clock, self.houses = {}, {}, {}, {}, EVERY, {}
    for _, name in {"Buildings", "Props", "Life"} do
        local folder = world:FindFirstChild(name)
        for _, thing in folder and folder:GetChildren() or {} do
            local parts, tall = {}, false
            if thing:IsA("BasePart") then table.insert(parts, thing) end
            for _, d in thing:GetDescendants() do
                if d:IsA("BasePart") then table.insert(parts, d) end
            end
            for _, part in parts do
                tall = tall or (part.Size.Y > 4 or part.Size.Magnitude > 18) and part.Position.Y + part.Size.Y / 2 > floor
            end
            if tall then
                table.insert(self.items, parts)
                if name == "Buildings" then self.houses[parts] = true end
            end
        end
    end
    return self
end

-- Does the line from eye along ray pass through the box of this part? Where it goes in is the second answer, 0 to 1.
local function crosses(part: BasePart, eye: Vector3, ray: Vector3): (boolean, number)
    local frame, half = part.CFrame, part.Size / 2 * Vector3.new(.9, 1, .9) + Vector3.one * MARGIN
    local p, v = frame:PointToObjectSpace(eye), frame:VectorToObjectSpace(ray)
    local near, far = 0, 1
    for _, axis in {"X", "Y", "Z"} do
        local a, b, h = p[axis], v[axis], half[axis]
        if math.abs(b) < 1e-4 then
            if math.abs(a) > h then return false, 0 end
        else
            local s, t = (-h - a) / b, (h - a) / b
            near, far = math.max(near, math.min(s, t)), math.min(far, math.max(s, t))
            if near > far then return false, 0 end
        end
    end
    return true, near
end

function Sight:Look(eye: Vector3, frame: CFrame, size: Vector3)
    local floor, ahead, up = frame.Position - Vector3.yAxis * size.Y / 2, frame.LookVector, Vector3.yAxis
    local rays = {
        floor + up * 1.5 + ahead * size.Z * .3 - eye, -- front feet
        floor + up * 1.5 - ahead * size.Z * .3 - eye, -- back feet
        floor + up * size.Y * .85 + ahead * size.Z * .4 - eye, -- head
        floor + up * 2 + ahead * (size.Z * .5 + size.Y * .9) - eye, -- the ground where the next attack lands
    }
    local middle = eye:Lerp(floor + ahead * size.Z * .5, .5)
    local reach = (eye - middle).Magnitude + size.Z
    local view = (floor - eye) * Vector3.new(1, 0, 1)
    view = if view.Magnitude > .1 then view.Unit else ahead
    table.clear(self.blocked)
    for _, parts in self.items do
        for _, part in parts do
            if (part.Position - middle).Magnitude > reach + part.Size.Magnitude / 2 then continue end
            local hit = false
            for _, ray in rays do
                local yes, at = crosses(part, eye, ray)
                if yes and self.houses[parts] and (eye + ray * at - floor):Dot(view) > -size.X * .3 then yes = false end
                if yes then hit = true break end
            end
            if hit then
                self.blocked[parts] = true
                self.active[parts] = self.active[parts] or 0
                break
            end
        end
    end
end

function Sight:Paint(parts: {BasePart}, amount: number)
    for _, part in parts do part.LocalTransparencyModifier = if self.hidden[part] then 1 else amount end
end

-- eye: position of the camera. frame: middle of the Kaiju. size: width, height, length.
function Sight:Step(dt: number, eye: Vector3, frame: CFrame, size: Vector3)
    self.clock += dt
    if self.clock >= EVERY then
        self.clock = 0
        self:Look(eye, frame, size)
    end
    for parts, now in self.active do
        local goal = if self.blocked[parts] then FADE else 0
        now = if goal > now then math.min(goal, now + dt * 6) else math.max(goal, now - dt * 3)
        self:Paint(parts, now)
        self.active[parts] = if now > 0 or goal > 0 then now else nil
    end
end

function Sight:Clear()
    for parts in self.active do self:Paint(parts, 0) end
    table.clear(self.active)
    table.clear(self.blocked)
end

return Sight
