-- Points at the next reachable step: arrows along a walkable path and one marker above the goal. While the goal
-- is out of the picture the marker sticks to the edge of the screen, on the side to turn to. It disappears as
-- soon as the step is done. Feeding.client decides what the next step is.
local Pathfinding = game:GetService("PathfindingService")
local Run = game:GetService("RunService")
local player = game.Players.LocalPlayer
local GuiService = game:GetService("GuiService")
local v, v2 = Vector3.new, Vector2.new
local COUNT, GAP, FIRST = 12, 5, 4
local DIRECT = 24
-- Edge marker: its size, how far inside the picture a goal has to be before it counts as seen, and the height on
-- the screen: below the cards in the corners, above the stick and the jump button.
local PLATE, SEEN, LEVEL = 52, 22, .44
local CARDS = {"Growth", "Facility"}
local Ink = require(game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared"):WaitForChild("ArtTokens")).Color.Ink

return function(origin)
    local folder = Instance.new("Folder")
    folder.Name = "Guide"
    folder.Parent = workspace
    local arrows = {}
    for i = 1, COUNT do
        local pair = {}
        for side = -1, 1, 2 do
            local p = Instance.new("Part")
            p.Name = "Arrow"
            p.Anchored = true
            p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
            p.Material = Enum.Material.Neon
            p.Size = v(1.9, .1, .5)
            p.Transparency = 1
            p.Parent = folder
            pair[side] = p
        end
        arrows[i] = pair
    end
    local anchor = Instance.new("Attachment")
    anchor.Name = "GuideTarget"
    anchor.Parent = workspace.Terrain
    local board = Instance.new("BillboardGui")
    board.Name = "GuideMarker"
    board.Adornee = anchor
    board.Size = UDim2.fromOffset(54, 54)
    board.AlwaysOnTop = true
    board.Enabled = false
    board.ResetOnSpawn = false
    board.Parent = player:WaitForChild("PlayerGui")
    local mark = Instance.new("TextLabel")
    mark.BackgroundTransparency = 1
    mark.Size = UDim2.fromScale(1, 1)
    mark.Text = "▼"
    mark.TextSize = 44
    mark.Font = Enum.Font.GothamBlack
    mark.TextStrokeTransparency = .2
    mark.Parent = board

    local edge = Instance.new("ScreenGui")
    edge.Name = "GuideEdge"
    edge.ResetOnSpawn = false
    edge.Enabled = false
    edge.Parent = player.PlayerGui
    local plate = Instance.new("Frame")
    plate.Name = "Plate"
    plate.AnchorPoint = v2(.5, .5)
    plate.Size = UDim2.fromOffset(PLATE, PLATE)
    plate.BackgroundColor3 = Ink
    plate.BorderSizePixel = 0
    Instance.new("UICorner", plate).CornerRadius = UDim.new(.5, 0)
    plate.Parent = edge
    -- The marker itself, turned towards the goal: two bars that meet in a point.
    local pointer = Instance.new("Frame")
    pointer.Name = "Pointer"
    pointer.AnchorPoint, pointer.Position, pointer.Size = v2(.5, .5), UDim2.fromScale(.5, .5), UDim2.fromOffset(PLATE, PLATE)
    pointer.BackgroundTransparency = 1
    pointer.Parent = plate
    local bars = {}
    for side = -1, 1, 2 do
        local bar = Instance.new("Frame")
        bar.AnchorPoint = v2(.5, .5)
        bar.Position = UDim2.new(.5, 2, .5, side * 7)
        bar.Size = UDim2.fromOffset(26, 9)
        bar.Rotation = side * -45
        bar.BorderSizePixel = 0
        Instance.new("UICorner", bar).CornerRadius = UDim.new(.5, 0)
        bar.Parent = pointer
        table.insert(bars, bar)
    end
    -- The card of the screen within reach of this point, if any. Cards are drawn over the marker above the goal.
    local function card(x, y, reach)
        local hud = player.PlayerGui:FindFirstChild("Research")
        for _, name in CARDS do
            local group = hud and hud.Enabled and hud:FindFirstChild(name)
            for _, one in group and group.Visible and group:GetChildren() or {} do
                if one:IsA("GuiObject") and one.Visible then
                    local at, size = one.AbsolutePosition, one.AbsoluteSize
                    if x > at.X - reach and x < at.X + size.X + reach and y > at.Y - reach and y < at.Y + size.Y + reach then return one end
                end
            end
        end
    end
    -- point: what the player has to see. Places the edge marker, or hides it when the point is in the picture.
    local function lead(point, color)
        local camera = workspace.CurrentCamera
        local size, view = edge.AbsoluteSize, camera.ViewportSize
        local at = camera:WorldToViewportPoint(point)
        local ahead = at.Z > 0 and at.X > SEEN and at.X < view.X - SEEN
        local seen = ahead and at.Y > SEEN and at.Y < view.Y - SEEN
        if seen and card(at.X / view.X * size.X, at.Y - (view.Y - size.Y), 8) then seen, ahead = false, false end
        edge.Enabled, mark.Visible = not seen, seen
        if seen then return end
        local way = camera.CFrame:PointToObjectSpace(point)
        local beat = GuiService.ReducedMotionEnabled and 0 or 5 * math.abs(math.sin(time() * 4))
        local x = if way.X < 0 then PLATE / 2 + 6 else size.X - PLATE / 2 - 6
        -- A taller stack of cards reaches down to this height: then it stands beside them.
        local block = card(x, size.Y * LEVEL, PLATE / 2)
        if block then x = if way.X < 0 then block.AbsolutePosition.X + block.AbsoluteSize.X + PLATE / 2 + 6 else block.AbsolutePosition.X - PLATE / 2 - 6 end
        x += way.X < 0 and beat or -beat
        -- Straight ahead, but above or below the picture: the marker goes to the middle of that side.
        local above = at.Y < view.Y / 2
        plate.Position = if ahead then UDim2.fromOffset(math.clamp(at.X / view.X, .34, .66) * size.X, size.Y * (above and .3 or .6)) else UDim2.fromOffset(x, size.Y * LEVEL)
        pointer.Rotation = if ahead then (above and -90 or 90) elseif way.X < 0 then 180 else 0
        for _, bar in bars do bar.BackgroundColor3 = color end
    end

    local goal, color, line, computedAt, computedFrom, busy = nil, Color3.new(1, 1, 1), nil, 0, nil, false
    -- Radius 1 is the real width of a character. A wider agent misses the aisle beside the press
    -- on some plots and walks around the whole machine.
    local path = Pathfinding:CreatePath({AgentRadius = 1, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 6})
    -- A route cannot start right against a wall. Then it starts from a free step beside it, square to the
    -- walls of this island.
    local turn = origin.Rotation
    local steps = {v(0, 0, 0), turn * v(-2.5, 0, 0), turn * v(2.5, 0, 0), turn * v(0, 0, 2.5), turn * v(0, 0, -2.5)}
    -- A goal in plain sight needs no search, and the search sometimes detours around nothing.
    local function open(from, to)
        local way = (to - from) * v(1, 0, 1)
        if way.Magnitude > DIRECT then return false end
        local params = RaycastParams.new()
        params.RespectCanCollide = true
        params.FilterDescendantsInstances = {player.Character}
        return not workspace:Blockcast(turn + from + v(0, 3.2, 0), v(2, 4, 2), way, params)
    end
    local function compute(from)
        busy = true
        computedAt, computedFrom = time(), from
        local wanted = goal
        if open(from, wanted) then
            line, busy = {from, wanted}, false
            return
        end
        local points
        for _, step in steps do
            local ok = pcall(path.ComputeAsync, path, from + step, wanted)
            if ok and path.Status == Enum.PathStatus.Success then
                points = {}
                for _, w in path:GetWaypoints() do table.insert(points, w.Position) end
                break
            end
        end
        -- Without a route only the marker shows: never arrows through a wall.
        if wanted == goal and goal then line = points end
        busy = false
    end
    local function hide()
        for _, pair in arrows do for _, p in pair do p.Transparency = 1 end end
        board.Enabled, edge.Enabled = false, false
    end
    Run.PreRender:Connect(function()
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not goal or not root or player:GetAttribute("Deployed") then hide() return end
        local feet = root.Position - v(0, 2.8, 0)
        local moved = not computedFrom or (feet - computedFrom).Magnitude > 5
        local wait = line and .45 or .8
        if not busy and (not line or moved) and (not computedFrom or time() - computedAt > wait) then task.spawn(compute, feet) end
        anchor.WorldPosition = goal + v(0, 8 + .8 * math.sin(time() * 4), 0)
        board.Enabled = true
        mark.TextColor3 = color
        -- Without the bobbing, or the two markers take turns while the goal is right at the edge.
        lead(goal + v(0, 8, 0), color)
        if not line then
            for _, pair in arrows do for _, p in pair do p.Transparency = 1 end end
            return
        end
        -- Start at the point of the path closest to the player, then walk along it.
        local nearest, index = math.huge, 1
        for i, p in line do
            local d = (p - feet).Magnitude
            if d < nearest then nearest, index = d, i end
        end
        -- This close the marker is enough. The row has room for less than one arrow here, which would only flash.
        local left, corner = 0, feet
        for i = math.min(index + 1, #line), #line do
            left += (line[i] - corner).Magnitude
            corner = line[i]
        end
        local most = left < FIRST + GAP and 0 or COUNT
        local travelled, nextAt, shown = 0, FIRST + (time() * 5) % GAP, 0
        local previous = feet
        for i = math.min(index + 1, #line), #line do
            local p = line[i]
            local segment = p - previous
            local length = segment.Magnitude
            while length > .1 and nextAt <= travelled + length and shown < most do
                shown += 1
                local at = previous + segment * ((nextAt - travelled) / length)
                local flat = v(segment.X, 0, segment.Z)
                local face = CFrame.lookAlong(v(at.X, math.max(at.Y, origin.Y) + .45, at.Z), flat.Magnitude > .01 and flat.Unit or v(0, 0, -1))
                local fade = math.clamp((shown - 1) / COUNT, 0, 1)
                for side, part in arrows[shown] do
                    part.CFrame = face * CFrame.new(side * .58, 0, .3) * CFrame.Angles(0, side * -.8, 0)
                    part.Color = color
                    part.Transparency = .1 + fade * .6
                end
                nextAt += GAP
            end
            travelled += length
            previous = p
        end
        for i = shown + 1, COUNT do for _, p in arrows[i] do p.Transparency = 1 end end
    end)
    -- set: point is plot-local, or nil when there is nothing to point at. get: the same place in the world.
    return function(point, hex)
        local world = point and origin:PointToWorldSpace(point * v(1, 0, 1) + v(0, .3, 0))
        if world ~= goal then
            goal, line, computedFrom = world, nil, nil
        end
        if hex then color = Color3.fromHex(hex) end
    end, function() return goal end
end
