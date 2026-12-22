local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FX = require(script.Parent.KaijuFX)
local Motion = require(script.Parent.VoltideMotion)
local Events = require(script.Parent.VoltideEvents)
local smooth = Motion.smooth

local function label(parent, text, y, height, size)
    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.AnchorPoint = Vector2.new(0.5, 0)
    title.Position = UDim2.fromScale(0.5, y)
    title.Size = UDim2.fromScale(0.92, height)
    title.Font = Enum.Font.GothamBlack
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextStrokeTransparency = 0.22
    title.TextScaled = true
    title.Text = text
    local constraint = Instance.new("UITextSizeConstraint")
    constraint.MaxTextSize = size
    constraint.Parent = title
    title.Parent = parent
    return title
end

local function create(gui, combatBar, hero, combatActive)
    local templates = ReplicatedStorage:WaitForChild("VoltideForms")
    local sources = {templates.Egg, templates.Hatchling, templates.Adult, hero}
    local names = {"STORM EGG", "HATCHLING", "VOLTIDE", "RIFTBREAKER"}
    local heights = {6.38, 7.79, 20.96, 35.9}
    local title = label(gui, "", 0.055, 0.077, 44)
    local subtitle = label(gui, "", 0.022, 0.034, 17)
    local panel = Instance.new("Frame")
    panel.Name = "Growth"
    panel.BackgroundTransparency = 1
    panel.AnchorPoint = Vector2.new(0.5, 1)
    panel.Size = UDim2.new(0.92, 0, 0, 38)
    panel.Parent = gui
    local constraint = Instance.new("UISizeConstraint")
    constraint.MaxSize = Vector2.new(656, 38)
    constraint.Parent = panel

    local world = Instance.new("Folder")
    world.Name = "VoltideShowcase"
    world.Parent = workspace
    local play = FX.soundBank(world, Events.cues)
    local grade = Instance.new("ColorCorrectionEffect")
    grade.Name = "VoltideReveal"
    grade.Enabled = false
    grade.Parent = workspace.CurrentCamera
    local current, event, stage, automatic, actor, effects, emit
    local previous, start, stageStart, elapsed, cameraStart
    local savedCamera
    local hidden = {}
    local buttons = {}
    local base = hero:GetPivot()
    local function layout()
        combatBar.Visible = not current
        panel.Position = UDim2.new(0.5, 0, 1, if current then -26 else -88)
        title.Visible = current ~= nil
        subtitle.Visible = current ~= nil
        buttons[5].Visible = current ~= nil
        for i, button in buttons do
            local selected = current and (if automatic then i == 1 else i == event + 1)
            button.BackgroundColor3 = if selected then Color3.fromRGB(0, 111, 150) else Color3.fromRGB(16, 29, 49)
            local columns = if current then 5 else 4
            button.Size = UDim2.new(1 / columns, -6, 1, 0)
            button.Position = UDim2.fromScale((i - 1) / columns, 0)
        end
    end

    local function close()
        if not current then return end
        current = nil
        grade.Enabled = false
        if actor then actor:Destroy() end
        if effects then effects:Destroy() end
        for part, value in hidden do part.LocalTransparencyModifier = value end
        table.clear(hidden)
        for _, child in world:GetChildren() do
            if child:IsA("AudioPlayer") then child:Stop() end
        end
        local camera = workspace.CurrentCamera
        camera.CFrame = savedCamera.frame
        camera.Focus = savedCamera.focus
        camera.FieldOfView = savedCamera.fov
        camera.CameraType = savedCamera.kind
        layout()
    end

    local function show(index)
        if actor then actor:Destroy() end
        stage = index
        stageStart = os.clock()
        actor = sources[index]:Clone()
        actor.Name = names[index]
        for _, part in actor:GetDescendants() do
            if part:IsA("BasePart") then part.LocalTransparencyModifier = 0 end
        end
        actor:PivotTo(base)
        actor.Parent = world
        title.Text = names[index]
    end

    local function begin(index)
        if effects then effects:Destroy() end
        event = index
        start = os.clock()
        elapsed = 0
        previous = -1
        if not actor or not actor.Parent or stage ~= event then show(event) end
        emit, effects = Events.create(world, base.Position, play)
        subtitle.TextColor3 = Events.colors[index]
        layout()
    end

    local function open(index)
        if combatActive() then return end
        close()
        local camera = workspace.CurrentCamera
        savedCamera = {frame = camera.CFrame, focus = camera.Focus, fov = camera.FieldOfView, kind = camera.CameraType}
        camera.CameraType = Enum.CameraType.Scriptable
        camera.FieldOfView = 43
        base = hero:GetPivot()
        for _, part in hero:GetDescendants() do
            if part:IsA("MeshPart") then
                hidden[part] = part.LocalTransparencyModifier
                part.LocalTransparencyModifier = 1
            end
        end
        current = true
        grade.Enabled = true
        cameraStart = os.clock()
        automatic = index == 1
        begin(math.max(1, index - 1))
    end

    for i, text in {"▶  Alle fases", "Uitkomen", "Groeien", "Evolutie", "Terug"} do
        local button = Instance.new("TextButton")
        button.Name = "Stage" .. i
        button.Text = text
        button.TextColor3 = if i == 1 then Color3.fromRGB(102, 248, 255) else Color3.new(1, 1, 1)
        button.Font = Enum.Font.GothamBold
        button.TextScaled = true
        local limit = Instance.new("UITextSizeConstraint")
        limit.MaxTextSize = 15
        limit.Parent = button
        Instance.new("UICorner").Parent = button
        button.Parent = panel
        buttons[i] = button
        button.Activated:Connect(function()
            if i == 5 then close() else open(i) end
        end)
    end
    layout()

    local function simulate()
        if not current then return end
        local now = os.clock()
        local time = now - start
        elapsed = time
        local timing = Events.events[event]
        if automatic and time >= timing.duration and event < 3 then
            begin(event + 1)
            return
        end
        local delta = time - timing.hit
        if delta >= 0 and stage == event then show(event + 1) end
        local reveal = if delta < 0 then 0 else smooth(delta / 0.36) * (1 - smooth((delta - 0.6) / 1.14))
        local charge = if delta < 0 then smooth(time / timing.hit) else 0
        local rig = actor.Rig
        local poses = Motion.pose(stage, now - stageStart, charge, reveal)
        if delta >= 0 and previous < timing.hit + 0.82 then
            local factor = 1 - (1 - heights[event] / heights[stage] * 0.78) * (1 - smooth(delta / 0.43))
            actor:ScaleTo(if delta >= 0.8 then 1 else factor + 0.07 * math.exp(-((delta - 0.44) ^ 2) / 0.014))
        end
        local hop = if stage == 2 then 1.6 * math.sin(math.pi * math.clamp(delta / 0.68, 0, 1)) else 0
        if stage == 2 then actor:PivotTo(base + Vector3.yAxis * hop) end
        for name, pose in poses do rig[name].Motor.Transform = pose end
    end

    local function render()
        if not current then return end
        local time = elapsed
        local timing = Events.events[event]
        local delta = time - timing.hit
        local growth = smooth((delta + 0.24) / 0.73)
        local height = heights[event] + (heights[event + 1] - heights[event]) * growth
        if previous <= timing.duration then emit(event, previous, time, height, heights[event + 1]) end
        previous = time
        local camera = workspace.CurrentCamera
        local aspect = camera.ViewportSize.X / math.max(1, camera.ViewportSize.Y)
        local lift = math.sin(math.pi * math.clamp(delta / 1.65, 0, 1))
        local focus = base.Position + Vector3.yAxis * height * (0.53 + 0.075 * lift)
        local orbit = 0.82 + 0.22 * math.sin((os.clock() - cameraStart - 2) * 0.8)
        local kick = if delta >= 0 then math.exp(-6 * delta) else 0
        local distance = height * math.max(2.37, 2.25 / aspect)
        local direction = base:VectorToWorldSpace(Vector3.new(math.sin(orbit), 0.16, math.cos(orbit)))
        local shake = Vector3.new(math.sin(time * 61), math.cos(time * 54), 0) * kick * height * 0.044
        camera.CFrame = CFrame.lookAt(focus + direction * distance + shake, focus)
        camera.Focus = CFrame.new(focus)
        camera.FieldOfView = 43 - 4 * smooth(time / timing.hit) * (1 - growth) + 7 * kick
        local tension = smooth(time / timing.hit) * (1 - smooth(delta / 0.44))
        grade.Brightness = -0.15 * tension + 0.29 * kick
        grade.Contrast = 0.12 * tension
        grade.Saturation = 0.19 * tension
        grade.TintColor = Color3.new(1, 1, 1):Lerp(Events.colors[event], 0.24 * tension)
        subtitle.Text = if delta < 0 then ({"HATCH", "GROW", "EVOLVE"})[event] else "★  LEGENDARY  ★"
        subtitle.TextColor3 = if delta < 0 then Events.colors[event] else Color3.fromRGB(255, 213, 92)
    end
    local simulation = RunService.PreSimulation:Connect(simulate)
    local drawing = RunService.RenderStepped:Connect(render)
    return function()
        if current then close() end
        simulation:Disconnect()
        drawing:Disconnect()
        grade:Destroy()
        world:Destroy()
    end, function() return current ~= nil end
end

return create
