-- A tour of the five attack worlds: walk around, look from the fixed viewpoints, follow a Kaiju of a known size along the
-- attack routes with the game's own camera, or attack the street yourself with Voltide.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("AttackWorlds")
local Tokens = require(Shared:WaitForChild("ArtTokens"))
local Worlds = require(Shared:WaitForChild("Worlds"))
local Life = require(Shared:WaitForChild("Life"))
local Look = require(Shared:WaitForChild("Look"))
local Sight = require(Shared:WaitForChild("Sight"))
local Paint = require(Shared:WaitForChild("Paint"))
local Panic = require(Shared:WaitForChild("Panic"))
local Attack = require(script:WaitForChild("Attack"))

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local all = workspace:WaitForChild("AttackWorlds")

-- The bodies of KAIJU_SCALE.md: height x width x length.
local SIZES = {
    {Name = "Hunter 15", Size = Vector3.new(8, 15, 16)},
    {Name = "Adult 26", Size = Vector3.new(18.3, 25.6, 35.4)},
    {Name = "Tall 42", Size = Vector3.new(18, 42, 30)},
    {Name = "Long 56", Size = Vector3.new(22, 20, 56)},
    {Name = "Broad 30", Size = Vector3.new(30, 28, 40)},
    {Name = "Evolved 41", Size = Vector3.new(28.3, 40.6, 48.6)},
}
local FOV, PITCH, ZOOM = 62, .76, 2.42 -- RampageConfig

local worlds, lives, glows, sights, stages = {}, {}, {}, {}, {}
local current = nil
local mode, view, size, route, glow = "walk", 0, 0, 1, true
local walked = 0
local body: Part? = nil

for _, id in Worlds.Order do
    worlds[id] = all:WaitForChild(id)
    sights[id] = Sight.new(worlds[id])
end

local function origin(): CFrame
    local o = Worlds[current].Origin
    return CFrame.new(o[1], o[2], o[3])
end

local function standAt(id: string)
    local character = player.Character or player.CharacterAdded:Wait()
    local root = character:WaitForChild("HumanoidRootPart", 10)
    if root then character:PivotTo(worlds[id]:GetPivot()) end
end

-- Interface -----------------------------------------------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.ScreenInsets = "WorldTour", false, Enum.ScreenInsets.CoreUISafeInsets
gui.Parent = player:WaitForChild("PlayerGui")

local function label(parent: Instance, text: string, height: number): TextLabel
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency, l.Text, l.TextSize = 1, text, height
    l.FontFace = Font.fromEnum(Enum.Font.BuilderSansExtraBold)
    l.TextColor3 = Tokens.Color.Paper
    l.TextStrokeColor3, l.TextStrokeTransparency = Tokens.Color.Ink, .35
    l.Parent = parent
    return l
end

local function button(parent: Instance, text: string, width: number, pressed: () -> ()): TextButton
    local b = Instance.new("TextButton")
    b.Name, b.Text, b.TextSize = text, text, 16
    b.Size = UDim2.fromOffset(width, 44)
    b.FontFace = Font.fromEnum(Enum.Font.BuilderSansExtraBold)
    b.BackgroundColor3, b.TextColor3, b.AutoButtonColor = Tokens.Color.Hull, Tokens.Color.Paper, true
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = b
    b.Parent = parent
    b.Activated:Connect(pressed)
    return b
end

local title = label(gui, "", 26)
title.Size, title.Position, title.AnchorPoint = UDim2.new(1, 0, 0, 30), UDim2.new(.5, 0, 0, 8), Vector2.new(.5, 0)
local note = label(gui, "", 16)
note.Size, note.Position, note.AnchorPoint = UDim2.new(1, 0, 0, 20), UDim2.new(.5, 0, 0, 38), Vector2.new(.5, 0)

local function list(name: string, direction: Enum.FillDirection, position: UDim2, anchor: Vector2): Frame
    local f = Instance.new("Frame")
    f.Name, f.BackgroundTransparency, f.AutomaticSize = name, 1, Enum.AutomaticSize.XY
    f.Position, f.AnchorPoint = position, anchor
    local layout = Instance.new("UIListLayout")
    layout.FillDirection, layout.Padding = direction, UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = f
    f.Parent = gui
    return f
end
local places = list("Places", Enum.FillDirection.Horizontal, UDim2.new(.5, 0, 1, -8), Vector2.new(.5, 1))
local tools = list("Tools", Enum.FillDirection.Vertical, UDim2.new(1, -8, 0, 8), Vector2.new(1, 0))

local attack = Attack.new(gui, player, camera, button)
local FORMS = {"Adult", "Evolved"}
local form = 0

-- Modes ---------------------------------------------------------------------------------------------------------------
local tabs = {}
local function describe()
    title.Text = Worlds[current].Name
    if mode == "view" then note.Text = "View " .. view .. " of " .. #Worlds[current].Views
    elseif mode == "kaiju" then note.Text = SIZES[size].Name .. " on " .. Worlds[current].Routes[route].Name
    elseif mode == "attack" then note.Text = "Voltide " .. FORMS[form]
    else note.Text = "" end
    -- During an attack only what the attack needs: the rest would lie over the Kaiju on a phone.
    local busy = mode == "attack"
    places.Visible = not busy
    for _, b in tools:GetChildren() do
        if b:IsA("TextButton") then b.Visible = not busy or b.Name == "WALK" or b.Name == "ATTACK" end
    end
    tools.WALK.Text = if busy then "STOP" else "WALK"
    tools.ATTACK.Text = if busy then FORMS[form % #FORMS + 1]:upper() else "ATTACK"
    for id, tab in tabs do tab.BackgroundColor3 = if id == current then Tokens.Color.Steel else Tokens.Color.Hull end
end

-- The visitor does not stand in the picture of a viewpoint or a Kaiju.
local function hideVisitor(hidden: boolean)
    for _, d in player.Character and player.Character:GetDescendants() or {} do
        if d:IsA("BasePart") then d.LocalTransparencyModifier = if hidden then 1 else 0 end
    end
end

local function setMode(new: string)
    if mode == "attack" then
        attack:Stop()
        standAt(current)
    end
    mode = new
    if body then body:Destroy(); body = nil end
    sights[current]:Clear()
    if new == "walk" then
        -- Behind the player and level, whatever the last view looked at.
        local root = player.Character and player.Character.PrimaryPart
        camera.CameraType, camera.FieldOfView = Enum.CameraType.Scriptable, 70
        if root then camera.CFrame = CFrame.lookAt((root.CFrame * CFrame.new(0, 5, 13)).Position, root.Position + Vector3.yAxis * 2) end
        camera.CameraType = Enum.CameraType.Custom
        hideVisitor(false)
    else
        camera.CameraType = Enum.CameraType.Scriptable
    end
    if new == "view" then
        local v = Worlds[current].Views[view]
        camera.FieldOfView = v.Fov
        camera.CFrame = origin() * CFrame.lookAt(Vector3.new(table.unpack(v.Pos)), Vector3.new(table.unpack(v.Look)))
    elseif new == "kaiju" then
        camera.FieldOfView, walked = FOV, 0
        local part = Instance.new("Part")
        part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = "SizeBody", true, false, false, false
        part.Size, part.Color, part.Material, part.Transparency = SIZES[size].Size, Tokens.Color.Scale, Enum.Material.SmoothPlastic, .35
        local edge = Instance.new("SelectionBox")
        edge.Adornee, edge.LineThickness, edge.Color3 = part, .12, Tokens.Color.Ice
        edge.Parent = part
        part.Parent = workspace
        body = part
    elseif new == "attack" then
        attack:Start(stages[current], sights[current], FORMS[form], workspace:GetServerTimeNow() % 86400)
    end
    describe()
end

local function show(id: string)
    if current == id then return end
    if current then
        if mode == "attack" then attack:Stop(); mode = "walk" end
        sights[current]:Clear()
        stages[current]:Show(false)
    end
    current = id
    for other, world in worlds do world.Parent = if other == id then all else nil end
    if not lives[id] then
        lives[id] = Life.new(worlds[id], Worlds[id], Panic.Cars)
        stages[id] = Panic.new(worlds[id], Worlds[id], lives[id], Tokens)
    end
    stages[id]:Show(true)
    Look.apply(id)
    route = 1
    standAt(id)
    setMode("walk")
    -- The ground and the buildings first: they are what the player stands on and walks towards.
    note.Text = "Loading..."
    task.spawn(function()
        ContentProvider:PreloadAsync({worlds[id].Ground, worlds[id].Buildings})
        if current == id then describe() end
    end)
end

-- Judges a world without its glow and its advertising.
local function setGlow(on: boolean)
    glow = on
    for id, world in worlds do
        if not glows[id] then
            glows[id] = {}
            for _, d in world:GetDescendants() do
                if d:IsA("BasePart") and (d:GetAttribute("Glow") or d:GetAttribute("Kind") == "ad" or d.Parent:GetAttribute("Kind") == "ad") then table.insert(glows[id], d) end
            end
        end
        table.clear(sights[id].hidden)
        for _, part in glows[id] do
            part.LocalTransparencyModifier = if on then 0 else 1
            sights[id].hidden[part] = not on
        end
    end
end

for i, id in Worlds.Order do
    local b = button(places, Worlds[id].Name:split(" ")[1], 112, function() show(id) end)
    b.LayoutOrder = i
    tabs[id] = b
end
button(tools, "WALK", 84, function() setMode("walk") end)
button(tools, "VIEW", 84, function()
    view = if mode == "view" then view % #Worlds[current].Views + 1 else 1
    setMode("view")
end)
button(tools, "KAIJU", 84, function()
    size = if mode == "kaiju" then size % #SIZES + 1 else math.max(size, 1)
    setMode("kaiju")
end)
button(tools, "ROUTE", 84, function()
    route = route % #Worlds[current].Routes + 1
    if size == 0 then size = 1 end
    setMode("kaiju")
end)
button(tools, "GLOW", 84, function() setGlow(not glow) end)
button(tools, "ATTACK", 84, function()
    form = if mode == "attack" then form % #FORMS + 1 else math.max(form, 1)
    setMode("attack")
end).BackgroundColor3 = Tokens.Color.Danger

-- A phone has the stick and the jump button at the bottom: there both rows go to the top, the name to their left.
local function fit()
    local low = gui.AbsoluteSize.Y < 500
    places.Position, places.AnchorPoint = if low then UDim2.new(1, -8, 0, 8) else UDim2.new(.5, 0, 1, -8), if low then Vector2.new(1, 0) else Vector2.new(.5, 1)
    for frame, width in {[places] = if low then 96 else 112, [tools] = if low then 72 else 84} do
        local layout = frame:FindFirstChildOfClass("UIListLayout")
        layout.Padding = UDim.new(0, if low then 6 else 8)
        if frame == tools then layout.FillDirection = if low then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical end
        for _, b in frame:GetChildren() do
            if b:IsA("TextButton") then b.Size = UDim2.fromOffset(width, 44) end
        end
    end
    title.TextSize = if low then 20 else 26
    tools.Position = UDim2.new(1, -8, 0, if low and mode ~= "attack" then 60 else 8)
    title.Position, note.Position = UDim2.new(.5, if low then 8 else 0, 0, if low then 58 else 8), UDim2.new(.5, if low then 8 else 0, 0, if low then 84 else 38)
    title.TextXAlignment = if low then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
    note.TextXAlignment = title.TextXAlignment
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
places:GetPropertyChangedSignal("Visible"):Connect(fit)
fit()

-- Every frame ---------------------------------------------------------------------------------------------------------
local function follow(dt: number)
    local s, r = SIZES[size].Size, Worlds[current].Routes[route]
    local pts, total = r.Points, 0
    for i = 3, #pts, 2 do total += Vector2.new(pts[i] - pts[i - 2], pts[i + 1] - pts[i - 1]).Magnitude end
    walked = (walked + dt * math.max(14, s.Y * .8)) % total
    local left = walked
    for i = 3, #pts, 2 do
        local a, b = Vector3.new(pts[i - 2], 0, pts[i - 1]), Vector3.new(pts[i], 0, pts[i + 1])
        local step = (b - a).Magnitude
        if left <= step or i >= #pts - 1 then
            local at = origin() * a:Lerp(b, math.clamp(left / step, 0, 1))
            local ahead = (b - a).Unit
            local facing = (body :: Part).CFrame.LookVector
            if walked > dt * 30 and facing.Magnitude > 0 then ahead = facing:Lerp(ahead, 1 - math.exp(-dt * 4)).Unit end
            local frame = CFrame.lookAlong(at + Vector3.yAxis * s.Y / 2, ahead)
            ;(body :: Part).CFrame = frame
            local right = frame.RightVector
            local focus = at + Vector3.yAxis * s.Y * .42 + ahead * s.Y * .33
            local eye = focus + (Vector3.yAxis * math.sin(PITCH) - ahead * math.cos(PITCH)) * s.Y * ZOOM
            camera.CFrame = CFrame.lookAt(eye + right * s.Y * .66, focus + right * s.Y * .29)
            sights[current]:Step(dt, camera.CFrame.Position, frame, s)
            return
        end
        left -= step
    end
end

RunService.PreRender:Connect(function(dt)
    if not current then return end
    local now = workspace:GetServerTimeNow() % 86400
    lives[current]:Step(now)
    if mode == "kaiju" then follow(dt) elseif mode == "attack" then attack:Step(dt) end
    stages[current]:Step(dt, camera.CFrame, now)
    if mode ~= "walk" then hideVisitor(true) end
    local root = player.Character and player.Character.PrimaryPart
    if root and root.Position.Y < -14 then standAt(current) end
end)

show(player:GetAttribute("World") or Worlds.Order[1])
task.spawn(Paint.guard, worlds, function()
    local loose = {Shared.Cast}
    for _, stage in stages do table.insert(loose, stage.Folder) end
    return loose
end)
-- Voltide ready before the first attack, with horns and glow.
task.spawn(function() ContentProvider:PreloadAsync({Shared:WaitForChild("Cast"):WaitForChild("Titans")}) end)
player:GetAttributeChangedSignal("World"):Connect(function()
    local id = player:GetAttribute("World")
    if worlds[id] then show(id) end
end)
-- For tests: "Adult" or "Evolved" starts an attack, "" ends it.
player:GetAttributeChangedSignal("Attack"):Connect(function()
    local wanted = table.find(FORMS, player:GetAttribute("Attack"))
    if wanted then
        form = wanted
        setMode("attack")
    elseif mode == "attack" then
        setMode("walk")
    end
end)
player.CharacterAdded:Connect(function() task.wait(); standAt(current); if mode == "walk" then setMode("walk") end end)
