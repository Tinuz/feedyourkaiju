-- Client measurement for one playtest: frame time, draw calls, triangles and memory from fixed
-- viewpoints. Run in the Studio client after PreviewReady. Compare runs with and without the
-- Stages bench; absolute memory includes Studio itself. Plots n are slot numbers.
local Stats, Run = game:GetService("Stats"), game:GetService("RunService")
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local Layout = require(shared.Layout)
local camera = workspace.CurrentCamera
local out = {}
local function read(key)
    local ok, value = pcall(function() return Stats[key] end)
    return ok and value or -1
end
local function sample(name, eye, focus)
    camera.CameraType = Enum.CameraType.Scriptable
    camera.CFrame = CFrame.lookAt(eye, focus)
    task.wait(1.5)
    local times = {}
    local c = Run.RenderStepped:Connect(function(dt) table.insert(times, dt * 1000) end)
    task.wait(4)
    c:Disconnect()
    table.sort(times)
    local sum = 0
    for _, t in times do sum += t end
    table.insert(out, ("%-22s avg %.1f ms  p95 %.1f ms  cpu %.1f  gpu %.1f  draw %d  tris %d  shadow draw %d  shadow tris %d"):format(name,
        sum / #times, times[math.ceil(#times * .95)], read("RenderCPUFrameTime"), read("RenderGPUFrameTime"),
        read("SceneDrawcallCount"), read("SceneTriangleCount"), read("ShadowsDrawcallCount"), read("ShadowsTriangleCount")))
end
local slot = workspace:GetAttribute("MeasureSlot") or 1
local origin = Layout.slot(slot)
local function at(x, y, z) return origin:PointToWorldSpace(Vector3.new(x, y, z)) end
sample("spawn, looking north", at(7, 9, 54), at(7, 4, 0))
sample("feeding deck, east", at(-52, 12, 20), at(20, 6, 0))
sample("overview", at(0, 84, 96), at(0, 0, 4))
sample("whole server", at(0, 230, 330), at(0, 0, -60))
camera.CameraType = Enum.CameraType.Custom
local parts, meshes, plots = 0, 0, 0
for _, m in workspace.Facilities:GetChildren() do
    if m:IsA("Model") then plots += 1 end
    for _, d in m:GetDescendants() do
        if d:IsA("BasePart") then parts += 1 if d:IsA("MeshPart") then meshes += 1 end end
    end
end
local tags = {}
for _, tag in {"Instances", "PhysicsParts", "PhysicsCollision", "GraphicsMeshParts", "GraphicsParts", "GraphicsTexture", "GraphicsSolidModels", "LuaHeap"} do
    local ok, mb = pcall(function() return Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag[tag]) end)
    if ok then table.insert(tags, ("%s %.1f"):format(tag, mb)) end
end
table.insert(out, ("plots %d  parts %d  meshes %d  total %.0f MB  |  %s"):format(plots, parts, meshes, Stats:GetTotalMemoryUsageMb(), table.concat(tags, ", ")))
return table.concat(out, "\n")
