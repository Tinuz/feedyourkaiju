-- The charging station of every island: energy runs through the pipe as a ball of light in the colour of what it carries,
-- jumps from the pylons to the Kaiju and disappears into its chest. The server says when, everything here is only light.
-- Colours: green is plain energy, straight from the plants. Every element has its own, see Resources in FeedingConfig.
local Run = game:GetService("RunService")
local Tween, GuiService = game:GetService("TweenService"), game:GetService("GuiService")
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local C = require(shared:WaitForChild("FeedingConfig"))
local Layout = require(shared:WaitForChild("Layout"))
local Art = require(shared:WaitForChild("ArtTokens")).Color
local MyPlot = require(script.Parent.MyPlot)
local Views = require(script.Parent.KaijuViews)
local Now = require(script.Parent.Reveal.Now)
local FX = require(script.Parent.KaijuFX)
local v = Vector3.new
local Station = {}
-- Further away than this nobody sees the light. PIPE: the part of the way that is pipe, then the pylons take over.
local VIEW, PIPE, ARC = 260, .62, .62
local folder = Instance.new("Folder")
folder.Name = "StationLight"
folder.Parent = workspace

local line, lengths, total = Layout.Pipe, {}, 0
for i = 1, #line - 1 do
    lengths[i] = (line[i + 1] - line[i]).Magnitude
    total += lengths[i]
end
local function along(u)
    local left = math.clamp(u, 0, 1) * total
    for i, long in lengths do
        if left <= long or i == #lengths then return line[i]:Lerp(line[i + 1], math.min(1, left / long)) end
        left -= long
    end
    return line[#line]
end

function Station.color(kind)
    if kind == "First" then return Art.Charge end
    local element = C.Resources[kind]
    return if element then Color3.fromHex(element.Color) else Art.Bio
end

local function arc(width, color, at, target)
    local beam = Instance.new("Beam")
    beam.Attachment0, beam.Attachment1 = at, target
    beam.Width0, beam.Width1 = width * .55, width
    beam.LightEmission, beam.LightInfluence = 1, 0
    beam.FaceCamera = true
    beam.Segments = 14
    beam.Color = ColorSequence.new(color)
    beam.Transparency = NumberSequence.new(.05)
    beam.Parent = at
    return beam
end

local running = {}
local function run(state, kind, start)
    local origin = state:GetAttribute("Origin")
    local color = Station.color(kind)
    local element = kind ~= "" and kind ~= nil
    local balls = {}
    for i = 1, element and 4 or 3 do
        local ball = FX.makePart(folder, i == 1 and color:Lerp(Color3.new(1, 1, 1), .45) or color)
        ball.Shape = Enum.PartType.Ball
        ball.Size = Vector3.one * (element and 1.5 or 1.05) * (1.12 - .2 * i)
        balls[i] = ball
    end
    table.insert(running, {state = state, origin = origin, start = start, color = color, element = element, balls = balls, first = kind == "First"})
    -- The light of the station takes the colour of what is on its way, and goes back to green when nothing follows.
    local modules = MyPlot.folder(state, "Modules")
    local model = modules and modules:FindFirstChild("Station")
    for _, part in model and model:GetChildren() or {} do
        if part:IsA("BasePart") and part:HasTag("StationGlow") then
            Tween:Create(part, TweenInfo.new(.25), {Color = color}):Play()
        end
    end
end

local function finish(item)
    for _, ball in item.balls do ball:Destroy() end
    for _, one in item.anchors or {} do one:Destroy() end
end
local function step()
    local now = workspace:GetServerTimeNow()
    for i = #running, 1, -1 do
        local item = running[i]
        local t = now - item.start
        local pipe = C.Flow * PIPE
        if t > pipe + ARC or not item.state.Parent then
            finish(item)
            table.remove(running, i)
            continue
        end
        for k, ball in item.balls do
            local u = (t - (k - 1) * .028) / pipe
            ball.Transparency = if u < 0 or u > 1 then 1 else 0
            ball.Position = item.origin:PointToWorldSpace(along(u))
        end
        if t < pipe then continue end
        local height, at = Views.height(item.state)
        if not at then continue end
        local chest = at + v(0, height * .5, 0)
        if not item.anchors then
            local modules = MyPlot.folder(item.state, "Modules")
            local model = modules and modules:FindFirstChild("Station")
            item.target = Instance.new("Attachment")
            item.target.Name = "ChargeTarget"
            item.target.Parent = workspace.Terrain
            item.anchors, item.beams = {item.target}, {}
            for _, name in {"TipNorth", "TipSouth"} do
                local tip = model and model:FindFirstChild(name)
                if not tip then continue end
                local from = Instance.new("Attachment")
                from.Name = "ChargeTip"
                from.Parent = workspace.Terrain
                from.WorldPosition = tip.Position
                table.insert(item.anchors, from)
                local wide = (item.first and 2 or item.element and 1.3 or .6) * math.clamp(height / 12, .8, 2)
                table.insert(item.beams, {beam = arc(wide, item.color, from, item.target), wide = wide})
                table.insert(item.beams, {beam = arc(wide * .4, Color3.new(1, 1, 1), from, item.target), wide = wide * .4})
            end
            if item.element and not GuiService.ReducedMotionEnabled and not (item.first or MyPlot.value("Soft")) then
                FX.shockwave(folder, at + v(0, .3, 0), height * .8, item.color)
            end
        end
        item.target.WorldPosition = chest
        local fade = math.clamp((t - pipe) / ARC, 0, 1)
        for k, one in item.beams do
            local wild = GuiService.ReducedMotionEnabled and 0 or 3.2
            one.beam.CurveSize0 = wild * math.sin(now * 31 + k * 2.1)
            one.beam.CurveSize1 = wild * math.sin(now * 43 + k * 1.3)
            one.beam.Width1 = one.wide * (1 - fade)
            one.beam.Transparency = NumberSequence.new(math.clamp(fade * fade, .05, 1))
        end
    end
end

local function watch(state)
    state:WaitForChild("Interaction").OnClientEvent:Connect(function(event, kind, time)
        if event ~= "Charge" or Now.Plot == state then return end
        local origin, camera = state:GetAttribute("Origin"), workspace.CurrentCamera
        if not origin or not camera or (camera.CFrame.Position - origin.Position).Magnitude > VIEW then return end
        run(state, kind, time)
    end)
end

function Station.start()
    MyPlot.states.ChildAdded:Connect(watch)
    for _, state in MyPlot.states:GetChildren() do task.spawn(watch, state) end
    Run.PreRender:Connect(step)
end

return Station
