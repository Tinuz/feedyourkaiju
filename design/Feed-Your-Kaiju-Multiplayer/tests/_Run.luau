-- TEMPORARY: with a locked screen Studio fires no render events, so this runs the drawing steps on Heartbeat.
-- Roblox's own camera does not run either; a plain follow camera stands in for it.
local Run = game:GetService("RunService")
local player = game.Players.LocalPlayer
local bound = {}
local list = {}
Run.Heartbeat:Connect(function(dt)
    table.clear(list)
    for name, b in bound do table.insert(list, b) end
    table.sort(list, function(a, b) return a.at < b.at end)
    for _, b in list do b.fn(dt) end
end)
bound.StandIn = {at = 200, fn = function()
    local camera = workspace.CurrentCamera
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if camera.CameraType ~= Enum.CameraType.Custom or not root or not humanoid then return end
    local focus = root.Position + Vector3.new(0, 1.5, 0) + root.CFrame:VectorToWorldSpace(humanoid.CameraOffset)
    camera.Focus = CFrame.new(focus)
    camera.CFrame = CFrame.new(focus) * camera.CFrame.Rotation * CFrame.new(0, 0, 12.5)
end}
local proxy = {}
local pre = {}
function pre:Connect(fn) return Run.Heartbeat:Connect(fn) end
proxy.PreRender, proxy.RenderStepped = pre, pre
function proxy:BindToRenderStep(name, at, fn) bound[name] = {at = typeof(at) == "EnumItem" and at.Value or at, fn = fn} end
function proxy:UnbindFromRenderStep(name) bound[name] = nil end
return setmetatable(proxy, {__index = function(_, k)
    local value = (Run :: any)[k]
    if type(value) == "function" then return function(_, ...) return value(Run, ...) end end
    return value
end})
