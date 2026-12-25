-- The training mech: the first fight of every young Kaiju. It drops onto the lawn beside the station, takes every blow with
-- a wobble and loses a plate now and then. The last blow sends it over the hedge. It never hits back.
-- The number of blows is the attribute Duel of a plot: nil no mech, 0 waiting, Hits beaten.
local Run = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local C = require(shared:WaitForChild("FeedingConfig"))
local Layout = require(shared:WaitForChild("Layout"))
local Art = require(shared:WaitForChild("ArtTokens")).Color
local MyPlot = require(script.Parent.MyPlot)
local FX = require(script.Parent.KaijuFX)
local v, cf, rot = Vector3.new, CFrame.new, CFrame.Angles
local Mech = {}
local folder = Instance.new("Folder")
folder.Name = "Mechs"
folder.Parent = workspace
local play = FX.soundBank(folder, {
    Land = {82235785832022, .3, .7},
    Hit = {82235785832022, .28, 1.7},
    Gone = {77174423806230, .4, 1.5},
})
local VIEW, HEIGHT, DROP = 320, 9, .42
-- Seconds after the start of a blow at which it lands, the same as in FeedingMotion.
local LAND = .13

-- A stand-in made of plain parts, used while the place has no FacilityStation.Mech. Same joints and same size.
local function block()
    local model = Instance.new("Model")
    local function piece(joint, name, size, at, color, glow, ball)
        local p = Instance.new("Part")
        p.Name = name
        p.Size = size
        p.CFrame = at
        p.Color = color
        p.Material = glow and Enum.Material.Neon or Enum.Material.SmoothPlastic
        if ball then p.Shape = Enum.PartType.Ball end
        p:SetAttribute("Joint", joint)
        p.Parent = model
    end
    piece("Chest", "Body", v(4.6, 3.6, 3.2), cf(0, 5, 0), Art.Build)
    piece("Chest", "Belt", v(3.6, .8, 2.7), cf(0, 2.9, 0), Art.Hull)
    piece("Chest", "Core", v(1.7, 1.7, 1.7), cf(0, 5.1, 1.5), Art.Charge, true, true)
    piece("Head", "Skull", v(2.4, 1.7, 2), cf(0, 7.7, .2), Art.Ceramic)
    piece("Head", "Visor", v(1.9, .6, .3), cf(0, 7.8, 1.25), Art.Hull)
    piece("Head", "Antenna", v(.2, 1.2, .2), cf(.7, 9, 0), Art.Hull)
    for _, side in {-1, 1} do
        piece("Leg", "Leg", v(1.2, 2.2, 1.4), cf(side * 1.1, 1.6, 0), Art.Hull)
        piece("Leg", "Foot", v(1.7, .7, 2.5), cf(side * 1.1, .35, .3), Art.Hull)
        local arm = side < 0 and "ArmL" or "ArmR"
        piece(arm, "Shoulder", v(1.5, 1.5, 1.5), cf(side * 2.9, 6.1, 0), Art.Ceramic, false, true)
        piece(arm, "Glove", v(2.3, 2.3, 2.3), cf(side * 2.5, 5.2, 2.5), Art.Ocean, false, true)
    end
    return model
end
local PIVOTS = {Chest = v(0, 2.6, 0), Head = v(0, 6.8, 0), Leg = v(0, 0, 0), ArmL = v(-2.6, 6.1, 0), ArmR = v(2.6, 6.1, 0)}

local function build()
    local art = game.ReplicatedStorage:FindFirstChild("FacilityStation")
    local source = art and art:FindFirstChild("Mech")
    local model = source and source:Clone() or block()
    model.Name = "Mech"
    local parts = {}
    for _, p in model:GetDescendants() do
        if not p:IsA("BasePart") then continue end
        p.Anchored = true
        p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
        p.CastShadow = p.Size.Magnitude > 3
        table.insert(parts, {part = p, rest = p.CFrame, joint = p:GetAttribute("Joint") or "Chest"})
    end
    return model, parts
end

local views = {}
local function pose(view, now)
    local t, u = now - view.born, now - view.blow
    local still = GuiService.ReducedMotionEnabled
    local at = view.home
    -- It falls out of the sky and squashes a little when it lands.
    local fall = math.clamp(t / DROP, 0, 1)
    at += v(0, 60 * (1 - fall * fall), 0)
    if fall == 1 and not view.landed then
        view.landed = true
        if view.near() then
            FX.shockwave(folder, view.home.Position + v(0, .3, 0), 11, Art.Build)
            play("Land")
        end
    end
    local squash = math.exp(-6 * math.max(0, t - DROP)) * math.sin(math.max(0, t - DROP) * 22) * .12
    -- A blow lands: back on its heels, and up again.
    local hit = if u < LAND then 0 else math.exp(-7 * (u - LAND)) * math.sin(math.min(math.pi, (u - LAND) * 16) + .2)
    if view.gone then
        -- The last one: over the hedge, spinning.
        local f = math.max(0, u - LAND)
        at = at * cf(v(0, 34 * f - 11 * f * f, -46 * f)) * cf(0, 4.5, 0) * rot(-9 * f, 2 * f, 0) * cf(0, -4.5, 0)
        if f > 2.6 then return false end
    else
        at *= rot(-.5 * hit, 0, 0) * cf(0, squash * 3, -1.4 * hit)
    end
    local bob = still and 0 or math.sin(t * 5.2)
    local joints = {
        Leg = CFrame.identity,
        Chest = cf(0, .14 * bob, 0) * rot(-.35 * hit, .06 * bob, 0),
        Head = cf(0, .2 * bob, 0) * rot(-.7 * hit, .12 * math.sin(t * 2.3), 0),
        ArmL = cf(0, .3 * bob, .3 * math.max(0, bob)) * rot(-1.3 * hit, 0, -.5 * hit),
        ArmR = cf(0, -.3 * bob, .3 * math.max(0, -bob)) * rot(-1.3 * hit, 0, .5 * hit),
    }
    local list, frames = {}, {}
    for _, item in view.parts do
        local pivot = PIVOTS[item.joint] or PIVOTS.Chest
        table.insert(list, item.part)
        table.insert(frames, at * cf(pivot) * (joints[item.joint] or CFrame.identity) * cf(-pivot) * item.rest)
    end
    workspace:BulkMoveTo(list, frames, Enum.BulkMoveMode.FireCFrameChanged)
    return true
end

-- What is left of it, above its head. Read without words: nine blocks that go out one by one.
local function meter(view)
    local board = Instance.new("BillboardGui")
    board.Name = "MechMeter"
    board.Size = UDim2.fromOffset(150, 20)
    board.StudsOffsetWorldSpace = v(0, HEIGHT + 2.6, 0)
    board.AlwaysOnTop = true
    board.MaxDistance = 90
    board.Adornee = view.spot
    board.ResetOnSpawn = false
    board.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
    local back = Instance.new("Frame")
    back.BackgroundColor3, back.BorderSizePixel = Art.Ink, 0
    back.Size = UDim2.fromScale(1, 1)
    back.Parent = board
    Instance.new("UICorner", back).CornerRadius = UDim.new(0, 7)
    local pips = {}
    for i = 1, C.Duel.Hits do
        local pip = Instance.new("Frame")
        pip.BorderSizePixel = 0
        pip.BackgroundColor3 = Art.Danger
        pip.Size = UDim2.new(1 / C.Duel.Hits, -4, 1, -8)
        pip.Position = UDim2.new((i - 1) / C.Duel.Hits, 2, 0, 4)
        pip.Parent = back
        pips[i] = pip
    end
    view.board, view.pips = board, pips
end

local function remove(state)
    local view = views[state]
    if not view then return end
    views[state] = nil
    view.model:Destroy()
    view.spot:Destroy()
    if view.board then view.board:Destroy() end
end
local function struck(view, hits)
    view.blow = workspace:GetServerTimeNow()
    for i, pip in view.pips do pip.BackgroundColor3 = if i <= C.Duel.Hits - hits then Art.Danger else Art.Hull end
    local last = hits >= C.Duel.Hits
    view.gone = last
    if last then view.board.Enabled = false end
    task.delay(LAND, function()
        if not view.model.Parent or not view.near() then return end
        local at = view.home.Position + v(0, 5, 1.4)
        FX.burst(folder, at, last and 11 or 4.6, hits % 3 == 0 and Art.Build or Art.Charge)
        if last then FX.shockwave(folder, view.home.Position + v(0, .3, 0), 16, Art.Build) end
        play(last and "Gone" or "Hit")
    end)
end

local function watch(state)
    local function change()
        local hits = state:GetAttribute("Duel")
        local view = views[state]
        if hits == nil then
            -- Beaten: it is still on its way through the sky.
            if view and not view.gone then remove(state) end
            return
        end
        if not view then
            if hits >= C.Duel.Hits then return end
            local home = state:GetAttribute("Origin") * Layout.Mech
            local model, parts = build()
            local spot = Instance.new("Attachment")
            spot.Name = "MechSpot"
            spot.Parent = workspace.Terrain
            spot.WorldPosition = home.Position
            view = {model = model, parts = parts, home = home, spot = spot, born = workspace:GetServerTimeNow(), blow = -100, hits = hits}
            function view.near()
                local camera = workspace.CurrentCamera
                return camera ~= nil and (camera.CFrame.Position - home.Position).Magnitude < VIEW
            end
            views[state] = view
            meter(view)
            pose(view, view.born)
            model.Parent = folder
            for i, pip in view.pips do pip.BackgroundColor3 = if i <= C.Duel.Hits - hits then Art.Danger else Art.Hull end
        elseif hits > view.hits then
            view.hits = hits
            struck(view, hits)
        end
    end
    state:GetAttributeChangedSignal("Duel"):Connect(change)
    change()
end

function Mech.start()
    MyPlot.states.ChildAdded:Connect(watch)
    for _, state in MyPlot.states:GetChildren() do watch(state) end
    Run.PreRender:Connect(function()
        local now = workspace:GetServerTimeNow()
        for state, view in views do
            if view.near() and not pose(view, now) then remove(state) end
        end
    end)
end

return Mech
