-- Limp bodies with real physics. Each doll is ten invisible blocks on joints; the picture of a person is laid over them.
-- A pool, because only the people in the air need one: nobody pays for a doll while walking.
local Figure = require(script.Parent.Figure)

local Dolls = {}
Dolls.__index = Dolls

local new, angles = CFrame.new, CFrame.Angles
local PARK = new(0, -420, 0)

-- Block, its middle on the bone, the bone it hangs on, where, and the kind of joint.
local LIMBS = {
    {Size = Vector3.new(.4, .62, .28), Mid = Vector3.new(0, .28, 0)},
    {Size = Vector3.new(.25, .33, .25), Mid = Vector3.new(0, .16, .02), On = 1, At = Vector3.new(0, .586, 0), Axis = Vector3.new(0, 1, 0), Cone = 42},
    {Size = Vector3.new(.14, .36, .16), Mid = Vector3.new(0, -.13, 0), On = 1, At = Vector3.new(-.181, .53, 0), Axis = Vector3.new(-.75, -.25, .55), Cone = 100},
    {Size = Vector3.new(.11, .42, .14), Mid = Vector3.new(0, -.21, 0), On = 3, At = Vector3.new(0, -.321, 0), Bend = -1},
    {Size = Vector3.new(.14, .36, .16), Mid = Vector3.new(0, -.13, 0), On = 1, At = Vector3.new(.181, .53, 0), Axis = Vector3.new(.75, -.25, .55), Cone = 100},
    {Size = Vector3.new(.11, .42, .14), Mid = Vector3.new(0, -.21, 0), On = 5, At = Vector3.new(0, -.321, 0), Bend = -1},
    {Size = Vector3.new(.17, .4, .2), Mid = Vector3.new(0, -.17, 0), On = 1, At = Vector3.new(-.1, 0, 0), Axis = Vector3.new(-.25, -.8, .5), Cone = 62},
    {Size = Vector3.new(.13, .42, .23), Mid = Vector3.new(0, -.2, .03), On = 7, At = Vector3.new(0, -.38, 0), Bend = 1},
    {Size = Vector3.new(.17, .4, .2), Mid = Vector3.new(0, -.17, 0), On = 1, At = Vector3.new(.1, 0, 0), Axis = Vector3.new(.25, -.8, .5), Cone = 62},
    {Size = Vector3.new(.13, .42, .23), Mid = Vector3.new(0, -.2, .03), On = 9, At = Vector3.new(0, -.38, 0), Bend = 1},
}

-- An attachment whose first axis points along dir.
local function along(at: Vector3, dir: Vector3): CFrame
    local x = dir.Unit
    local y = (if math.abs(x.Z) < .9 then Vector3.zAxis else Vector3.yAxis):Cross(x).Unit
    return CFrame.fromMatrix(at, x, y)
end

local function attach(part: BasePart, frame: CFrame): Attachment
    local a = Instance.new("Attachment")
    a.CFrame = frame
    a.Parent = part
    return a
end

local function build(parent: Instance)
    local doll = {Parts = {}, Owner = nil, Time = 0}
    local folder = Instance.new("Folder")
    folder.Name = "Doll"
    for i, limb in LIMBS do
        local part = Instance.new("Part")
        part.Name = Figure.Bones[i]
        part.Size, part.CFrame = limb.Size, PARK
        part.Anchored, part.CanTouch, part.CanQuery, part.Transparency, part.CastShadow = true, false, false, 1, false
        part.CollisionGroup = if i <= 2 then "Body" else "Limb"
        part.CustomPhysicalProperties = PhysicalProperties.new(if i == 1 then 1.4 else .8, .7, .32, 1, 1)
        part.Parent = folder
        doll.Parts[i] = part
        if not limb.On then continue end
        local host = LIMBS[limb.On]
        local a, b
        local joint: any
        if limb.Bend then
            a, b = attach(doll.Parts[limb.On], new(limb.At - host.Mid)), attach(part, new(-limb.Mid))
            joint = Instance.new("HingeConstraint")
            joint.LimitsEnabled = true
            joint.LowerAngle, joint.UpperAngle = if limb.Bend > 0 then -5 else -140, if limb.Bend > 0 then 140 else 5
        else
            -- The limb itself points down from its joint, the head up.
            a = attach(doll.Parts[limb.On], along(limb.At - host.Mid, limb.Axis))
            b = attach(part, along(-limb.Mid, if i == 2 then Vector3.yAxis else -Vector3.yAxis))
            joint = Instance.new("BallSocketConstraint")
            joint.LimitsEnabled, joint.UpperAngle = true, limb.Cone
            joint.MaxFrictionTorque = .4
        end
        joint.Restitution = .1
        joint.Attachment0, joint.Attachment1 = a, b
        joint.Parent = part
    end
    folder.Parent = parent
    return doll
end

function Dolls.new(count: number, parent: Instance)
    local self = setmetatable({List = {}, Mids = {}, Backs = {}}, Dolls)
    for i, limb in LIMBS do self.Mids[i], self.Backs[i] = new(limb.Mid), new(-limb.Mid) end
    for i = 1, count do self.List[i] = build(parent) end
    return self
end

-- Drops a person into a free doll. bones are the joints as they are now. Returns nil when all dolls are in the air.
function Dolls:Take(owner, bones: {CFrame}, velocity: Vector3, spin: Vector3)
    local doll = nil
    for _, d in self.List do
        if not d.Owner then doll = d break end
    end
    if not doll then return nil end
    doll.Owner, doll.Time, doll.Still = owner, 0, 0
    local middle = bones[1].Position
    for i, part in doll.Parts do part.CFrame = bones[i] * self.Mids[i] end
    for i, part in doll.Parts do
        part.Anchored, part.CanCollide = false, true
        part.AssemblyLinearVelocity = velocity + spin:Cross(part.Position - middle)
        part.AssemblyAngularVelocity = spin
    end
    return doll
end

function Dolls:Push(doll, velocity: Vector3)
    for _, part in doll.Parts do part.AssemblyLinearVelocity += velocity end
    doll.Time, doll.Still = 0, 0
end

-- The joints as physics has them now.
function Dolls:Read(doll, bones: {CFrame})
    for i, part in doll.Parts do bones[i] = part.CFrame * self.Backs[i] end
end

function Dolls:Free(doll)
    for _, part in doll.Parts do
        part.Anchored, part.CanCollide = true, false
        part.CFrame = PARK
    end
    doll.Owner = nil
end

function Dolls:Clear()
    for _, doll in self.List do if doll.Owner then self:Free(doll) end end
end

return Dolls
