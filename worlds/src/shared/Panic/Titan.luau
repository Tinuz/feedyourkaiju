-- The body of Voltide, moved with the poses of the game itself: the same walk, the same three attacks. The legs have no
-- joints of their own, so weight comes from the stride: every step lands, sinks and shakes the street.
local Shared = script.Parent.Parent
local Idle = require(Shared:WaitForChild("VoltideMotion"))
local Moves = require(Shared:WaitForChild("RiftbreakerMoves"))

local Titan = {}
Titan.__index = Titan

local sin, cos, pi = math.sin, math.cos, math.pi
local function rot(x, y, z) return CFrame.Angles(x, y, z) end

-- The values of the game: RampageConfig.Forms and RampageConfig.Attacks.
Titan.Forms = {
    Adult = {Stage = 3, Height = 21, Reach = 1, Speed = 26, Radius = 4.8, Damage = 1, Size = Vector3.new(18.3, 25.6, 35.4)},
    Evolved = {Stage = 4, Height = 36, Reach = 1.38, Speed = 29, Radius = 7.1, Damage = 1.65, Size = Vector3.new(28.3, 40.6, 48.6)},
}
Titan.Attacks = {
    {Name = "Claw Rift", Move = 1, Damage = 25, Range = 14, Width = 5, Wind = .18, Duration = .48, Cool = .49, Slow = .65},
    {Name = "Quake Slam", Move = 3, Damage = 60, Range = 6, Width = 21, Wind = .46, Duration = .97, Cool = 2.3, Slow = .18},
    {Name = "Stormbreuk", Move = 4, Damage = 100, Range = 68, Width = 3.3, Wind = .54, Duration = 1.19, Cool = 5, Slow = .25},
}

function Titan.new(cast: Instance, form: string, parent: Instance)
    local source = cast:WaitForChild("Titans"):WaitForChild(form)
    local model = source:Clone()
    local self = setmetatable({Form = Titan.Forms[form], Model = model, Parts = {}, Offsets = {}, Joint = {}, Joints = {}, Order = {}, Frames = {},
        X = 0, Y = 0, Z = 0, Yaw = 0, Stride = 0, Walk = 0, Clock = 0, Attack = nil, Roar = 0}, Titan)
    for _, j in model:GetChildren() do
        if j:IsA("Configuration") then
            self.Joints[j.Name] = {Transform = CFrame.identity, Parent = j:GetAttribute("Parent"), C0 = j:GetAttribute("C0") or CFrame.identity, C1 = (j:GetAttribute("C1") or CFrame.identity):Inverse(), Bind = j:GetAttribute("Frame")}
        end
    end
    -- Parents before their children.
    local done = {}
    local function add(name: string)
        local j = self.Joints[name]
        if done[name] or not j then return end
        if j.Parent ~= "" then add(j.Parent) end
        done[name] = true
        table.insert(self.Order, name)
    end
    for name in self.Joints do add(name) end
    for _, p in model:GetChildren() do
        if p:IsA("BasePart") then
            local j = self.Joints[p.Name]
            table.insert(self.Parts, p)
            table.insert(self.Joint, p.Name)
            table.insert(self.Offsets, j.Bind:ToObjectSpace(p.CFrame))
            p.CastShadow = p.Size.Magnitude > 3
        end
    end
    -- Only what the moves may turn: the base stays the ground.
    self.Motors = table.clone(self.Joints)
    self.Motors.Base = nil
    model.Name = "Voltide"
    model.Parent = parent
    return self
end

function Titan:Swing(index: number)
    self.Attack = {Index = index, T = 0, Hit = false}
end

-- moved: how far it walked this step. turn: how much it turned. Returns true at the moment a foot lands.
function Titan:Step(dt: number, moved: number, turn: number): (boolean, number)
    local f = self.Form
    local h = f.Height
    self.Clock += dt
    self.Walk += (math.min(1, moved / (dt * f.Speed + .001)) - self.Walk) * math.min(1, dt * 11)
    local before = self.Stride // pi
    self.Stride += moved * pi / (h * .32)
    local landed = self.Stride // pi ~= before and self.Walk > .25
    local swing, shift = sin(self.Stride) * self.Walk, cos(self.Stride) * self.Walk
    self.Roar = math.max(0, self.Roar - dt)
    local roar = math.min(1, self.Roar * 1.6, 1)
    local pose = Idle.pose(f.Stage, self.Clock, 0, roar)
    pose.Chest *= rot(.16 * self.Walk + .04 * math.abs(swing), -.17 * swing, .05 * swing)
    pose.Neck *= rot(-.11 * self.Walk, -.12 * swing, 0)
    pose.Tail *= rot(.05 * self.Walk, .34 * shift + math.clamp(turn * 4, -.48, .48), 0)
    pose.ArmL *= rot(.49 * swing, 0, -.1 * self.Walk)
    pose.ArmR *= rot(-.49 * swing, 0, .1 * self.Walk)
    for name, j in self.Motors do j.Transform = pose[name] or CFrame.identity end
    local hit = 0
    local a = self.Attack
    if a then
        a.T += dt
        local def = Titan.Attacks[a.Index]
        local anim = Moves.moves[def.Move]
        if not a.Hit and a.T >= def.Wind then a.Hit = true; hit = a.Index end
        if a.T >= def.Duration then
            self.Attack = nil
        else
            local phase = if a.T < def.Wind then anim.impact * a.T / def.Wind else anim.impact + (anim.duration - anim.impact) * (a.T - def.Wind) / (def.Duration - def.Wind)
            Moves.apply(anim, self.Motors, phase)
        end
    end
    local root = CFrame.new(self.X, self.Y + h * .014 * math.abs(shift), self.Z) * rot(0, pi - self.Yaw, .047 * shift)
    local world = {}
    for _, name in self.Order do
        local j = self.Joints[name]
        world[name] = (if j.Parent == "" then root else world[j.Parent]) * j.C0 * j.Transform * j.C1
    end
    self.World = world
    local frames = self.Frames
    for i, name in self.Joint do frames[i] = world[name] * self.Offsets[i] end
    workspace:BulkMoveTo(self.Parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
    return landed, hit
end

function Titan:Ahead(): Vector3
    return Vector3.new(sin(self.Yaw), 0, -cos(self.Yaw))
end

function Titan:Mouth(): Vector3
    return self.World.Head * Vector3.new(0, -.05 * self.Form.Height, .15 * self.Form.Height)
end

function Titan:Destroy()
    self.Model:Destroy()
end

return Titan
