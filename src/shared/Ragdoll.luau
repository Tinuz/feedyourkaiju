-- Soldiers that the physics can take over. A standing soldier is a rig of Motor6Ds, played by Clips like every Kaiju.
-- Ragdoll.fall lets go of the motors and puts ball sockets and hinges in their place, so a stomp, a blast or a tail throws
-- him around. Ragdoll.rise picks him up again from wherever he lies. Nobody is hurt in sight: no wounds, no blood.
--   local soldier = Ragdoll.build(data, workspace, CFrame.new(...))     data: the module Army.<Unit>
--   Ragdoll.fall(soldier, data, Vector3.new(0, 40, 60))                 push: studs a second
--   Ragdoll.rise(soldier, data, .6)
-- model.Rig holds one part per joint, named after it, with its Motor6D called Motor: what Clips.player expects.
-- The models look along +Z, as the Kaiju do.
local PhysicsService = game:GetService("PhysicsService")
local RunService = game:GetService("RunService")
-- Pull: the gravity a thrown soldier feels, whatever the place or a raid has set. Roblox pulls for bodies of five studs, at
-- 196: a man of two studs would be down again before anyone has seen him fly.
local Ragdoll = {Group = "Ragdoll", Pull = 78.5}

local function v3(t) return Vector3.new(t[1], t[2], t[3]) end

-- Soldiers do not bump into themselves or into each other: cheaper, and a squad never explodes out of a heap.
-- Only a server may make a collision group: a server script calls Ragdoll.prepare() once, also when clients draw the army.
function Ragdoll.prepare()
    if not RunService:IsServer() then
        if not PhysicsService:IsCollisionGroupRegistered(Ragdoll.Group) then error("Call Ragdoll.prepare() on the server first") end
        return
    end
    if not PhysicsService:IsCollisionGroupRegistered(Ragdoll.Group) then PhysicsService:RegisterCollisionGroup(Ragdoll.Group) end
    PhysicsService:CollisionGroupSetCollidable(Ragdoll.Group, Ragdoll.Group, false)
end

function Ragdoll.build(data, parent, at)
    Ragdoll.prepare()
    local model, rig = Instance.new("Model"), Instance.new("Folder")
    model.Name, rig.Name, rig.Parent = data.Name, "Rig", model
    local places = {}
    for _, joint in data.Joints do
        local fold = data.Ragdoll and data.Ragdoll[joint.Name]
        local box = fold and fold.Box or data.Parts[joint.Name] or {Center = joint.At, Size = {.2, .2, .2}}
        local part = Instance.new("Part")
        part.Name, part.Size, part.CFrame = joint.Name, v3(box.Size), at * CFrame.new(v3(box.Center))
        part.Anchored, part.CanCollide, part.CanTouch, part.Transparency = joint.Parent == nil, false, false, 1
        part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
        part.CollisionGroup = Ragdoll.Group
        if fold then
            local size = part.Size
            part.CustomPhysicalProperties = PhysicalProperties.new(math.clamp(fold.Mass / (size.X * size.Y * size.Z), .01, 100), .7, .1)
        end
        part.Parent = rig
        places[joint.Name] = at * CFrame.new(v3(joint.At))
        if joint.Parent then
            local motor, up = Instance.new("Motor6D"), rig[joint.Parent]
            motor.Name, motor.Part0, motor.Part1 = "Motor", up, part
            motor.C0, motor.C1 = up.CFrame:ToObjectSpace(places[joint.Name]), part.CFrame:ToObjectSpace(places[joint.Name])
            motor.Parent = part
        end
    end
    model.PrimaryPart, model.Parent = rig.Base, parent
    return model
end

local function along(axis)
    local x = axis.Unit
    local y = x:Cross(if math.abs(x.Y) < .9 then Vector3.yAxis else Vector3.zAxis).Unit
    return CFrame.fromMatrix(Vector3.zero, x, y)
end

-- push: the speed everybody part gets. spin: how wild he tumbles, 0 to 1.
function Ragdoll.fall(model, data, push, spin)
    if model:GetAttribute("Down") then return end
    model:SetAttribute("Down", true)
    push = push or Vector3.zero
    local dice = Random.new()
    for name, fold in data.Ragdoll do
        local part = model.Rig[name]
        local motor = part.Motor
        if fold.Kind == "Ball" or fold.Kind == "Hinge" then
            -- Both sides carry the rest pose, so an angle of 0 is the pose in which the limits were measured.
            local turn = along(v3(fold.Axis))
            local a, b = Instance.new("Attachment"), Instance.new("Attachment")
            a.Name, b.Name, a.CFrame, b.CFrame = "Joint" .. name, "JointEnd", motor.C0 * turn, motor.C1 * turn
            a.Parent, b.Parent = motor.Part0, part
            local hold = Instance.new(if fold.Kind == "Ball" then "BallSocketConstraint" else "HingeConstraint")
            hold.Name, hold.Attachment0, hold.Attachment1, hold.LimitsEnabled = "Fold", a, b, true
            if fold.Kind == "Ball" then
                hold.UpperAngle, hold.TwistLimitsEnabled, hold.TwistLowerAngle, hold.TwistUpperAngle = fold.Swing, true, -fold.Twist, fold.Twist
            else
                hold.LowerAngle, hold.UpperAngle = fold.Low, fold.High
            end
            hold.Parent = part
        end
        local middle, lift = Instance.new("Attachment"), Instance.new("VectorForce")
        middle.Name, middle.Parent = "Middle", part
        lift.Name, lift.Attachment0, lift.ApplyAtCenterOfMass, lift.RelativeTo = "Lift", middle, true, Enum.ActuatorRelativeTo.World
        lift.Force, lift.Parent = Vector3.yAxis * part.Mass * (workspace.Gravity - Ragdoll.Pull), part
        motor.Enabled = false
        part.CanCollide = true
    end
    for name in data.Ragdoll do
        local part = model.Rig[name]
        part.AssemblyLinearVelocity = push
        part.AssemblyAngularVelocity = Vector3.zero
    end
    -- A push against the chest and not against the feet: he tumbles.
    local chest = model.Rig.Chest
    chest:ApplyImpulse(push * chest.Mass * .35)
    chest:ApplyAngularImpulse(dice:NextUnitVector() * chest.Mass * push.Magnitude * .06 * (spin or .5))
end

function Ragdoll.rise(model, data, seconds)
    if not model:GetAttribute("Down") then return end
    local rig, starts = model.Rig, {}
    local hips, base = rig.Hips, rig.Base
    -- He gets up where he lies, looking the way his hips point.
    local way = hips.CFrame.LookVector * -1
    way = if Vector3.new(way.X, 0, way.Z).Magnitude > .2 then Vector3.new(way.X, 0, way.Z).Unit else base.CFrame.LookVector * -1
    local low = math.huge
    for name in data.Ragdoll do
        local part = rig[name]
        local half = part.Size / 2
        local r = part.CFrame.Rotation
        low = math.min(low, part.Position.Y - math.abs(r.RightVector.Y) * half.X - math.abs(r.UpVector.Y) * half.Y - math.abs(r.LookVector.Y) * half.Z)
    end
    local floor = Vector3.new(hips.Position.X, low, hips.Position.Z)
    local rest = CFrame.lookAt(floor, floor - way)
    local box = data.Parts.Base
    base.CFrame = if box then rest * CFrame.new(v3(box.Center)) else rest
    for _, joint in data.Joints do
        if not joint.Parent then continue end
        local part = rig[joint.Name]
        local motor = part.Motor
        starts[motor] = motor.C0:Inverse() * motor.Part0.CFrame:Inverse() * part.CFrame * motor.C1
    end
    for motor, start in starts do
        motor.Transform = start
        local part = motor.Part1
        part.CanCollide = false
        for _, child in part:GetChildren() do if child:IsA("Constraint") or child:IsA("Attachment") then child:Destroy() end end
        part.AssemblyLinearVelocity, part.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
        motor.Enabled = true
    end
    local began, link = os.clock(), nil
    link = RunService.PreSimulation:Connect(function()
        local x = math.clamp((os.clock() - began) / (seconds or .6), 0, 1)
        x = x * x * (3 - 2 * x)
        for motor, start in starts do motor.Transform = start:Lerp(CFrame.identity, x) end
        if x >= 1 or not model.Parent then
            link:Disconnect()
            model:SetAttribute("Down", nil)
        end
    end)
end

return Ragdoll
