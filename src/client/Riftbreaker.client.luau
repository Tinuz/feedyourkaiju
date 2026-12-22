--!strict
-- Riftbreaker.blend, frames 1–240 at 30 fps. The feet stay planted.
local RunService = game:GetService("RunService")

-- Convert Blender XYZ rotations into Roblox axes (X, Z, -Y).
local function rotation(x: number, y: number, z: number): CFrame
    return CFrame.Angles(0, z, 0) * CFrame.Angles(0, 0, -y) * CFrame.Angles(x, 0, 0)
end

local function moveArm(arm: Motor6D, claw: Motor6D, side: number, phase: number, roar: number)
    local swing = 0.077 * math.sin(phase + side * 0.4) + 0.15 * roar
    local spread = 0.035 * math.sin(phase) + 0.32 * roar
    arm.Transform = rotation(swing, -side * spread, 0)
    claw.Transform = rotation(-0.07 * math.sin(phase - 0.5) - 0.32 * roar, 0, side * 0.065 * math.sin(phase))
end

local function animate(model: Instance)
    local rig = model:WaitForChild("Rig")
    local function joint(name: string): Motor6D
        return rig:WaitForChild(name):WaitForChild("Motor") :: Motor6D
    end

    local chest = joint("Chest")
    local neck = joint("Neck")
    local head = joint("Head")
    local jaw = joint("Jaw")
    local tail = joint("Tail")
    local leftArm, rightArm = joint("ArmL"), joint("ArmR")
    local leftClaw, rightClaw = joint("ClawL"), joint("ClawR")
    local animateMove, renderEffects, cleanup
    if RunService:IsStudio() then
        local preview = require(script.Parent.RiftbreakerPreview)
        animateMove, renderEffects, cleanup = preview(rig)
    end
    local renderConnection = if renderEffects then RunService.PostSimulation:Connect(renderEffects) else nil

    local connection = RunService.PreSimulation:Connect(function()
        local t = workspace:GetServerTimeNow() % 8 * math.pi / 4
        local roar = (0.5 - 0.5 * math.cos(t)) ^ 10
        local breath = math.sin(2 * t)
        chest.Transform = rotation(-0.035 * breath - 0.17 * roar, 0, 0.048 * math.sin(t))
        neck.Transform = rotation(-0.052 * breath - 0.32 * roar, 0, 0.14 * math.sin(t))
        head.Transform = rotation(0.035 * math.sin(2 * t - 0.5) - 0.16 * roar, 0, 0.11 * math.sin(t + 0.3))
        jaw.Transform = rotation(0.055 + 0.05 * breath + 0.47 * roar, 0, 0)
        tail.Transform = rotation(0.061 * math.sin(2 * t - 0.3), 0, 0.29 * math.sin(t - 0.7))
        moveArm(leftArm, leftClaw, -1, 2 * t, roar)
        moveArm(rightArm, rightClaw, 1, 2 * t, roar)
        if animateMove then animateMove() end
    end)

    model.AncestryChanged:Once(function()
        connection:Disconnect()
        if renderConnection then renderConnection:Disconnect() end
        if cleanup then cleanup() end
    end)
end

local function onAdded(model: Instance)
    if model.Name == "Riftbreaker" and model:IsA("Model") and model:FindFirstChild("Rig") then
        animate(model)
    end
end

workspace.ChildAdded:Connect(onAdded)
for _, model in workspace:GetChildren() do
    onAdded(model)
end
