-- The first seconds on the island: the researcher stands left of the egg and the sea stays open on
-- the right. Only the framing shifts; control and camera stay with the player, and the shift
-- eases away as soon as they walk or turn the camera.
local Run = game:GetService("RunService")
local player = game.Players.LocalPlayer
local MyPlot = require(script.Parent.MyPlot)
local Now = require(script.Parent.Reveal.Now)
local GuiService, Input = game:GetService("GuiService"), game:GetService("UserInputService")
local OFFSET, FOV, PITCH = Vector3.new(4.6, 1.2, 0), 62, math.rad(-9)

-- After the first bite the hatchling runs off, and the view turns to where the player goes next: the field, with
-- the Feeding Deck in the same direction. A tap on the screen or on a button changes nothing. Walking, dragging
-- the view or the right stick hands the camera back at once, facing the same way.
-- Roblox's camera ignores a direction set from outside, but adopts it when it takes over again.
local LIMIT, TURN, CLOSE, DRAG = 4, 2.6, math.rad(4), 36
local LOOKS = {[Enum.KeyCode.Left] = true, [Enum.KeyCode.Right] = true}
local function follow(humanoid, target)
    local camera, root = workspace.CurrentCamera, humanoid.RootPart
    if GuiService.ReducedMotionEnabled or not root or camera.CameraType ~= Enum.CameraType.Custom then return end
    local function shift() return root.CFrame:VectorToWorldSpace(humanoid.CameraOffset) end
    local base = camera.Focus.Position - shift()
    local zoom = (camera.CFrame.Position - camera.Focus.Position).Magnitude
    local pitch, yaw = camera.CFrame:ToOrientation()
    local begun, taken, settled, touches = os.clock(), false, 0, {}
    camera.CameraType = Enum.CameraType.Scriptable
    local inputs = {
        Input.InputBegan:Connect(function(input)
            touches[input] = input.Position
            if input.UserInputType == Enum.UserInputType.MouseButton2 or LOOKS[input.KeyCode] then taken = true end
        end),
        Input.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch then
                -- A finger that rolls a little while it taps is no drag.
                touches[input] = touches[input] or input.Position
                taken = taken or (input.Position - touches[input]).Magnitude > DRAG
            elseif input.KeyCode == Enum.KeyCode.Thumbstick2 and input.Position.Magnitude > .2 then taken = true end
        end),
    }
    Run:BindToRenderStep("FollowHatchling", Enum.RenderPriority.Camera.Value + 1, function(dt)
        local at = target()
        if taken or settled > .25 or not root.Parent or humanoid.MoveDirection.Magnitude > .1 or os.clock() - begun > LIMIT
            or camera.CameraType ~= Enum.CameraType.Scriptable or player:GetAttribute("Deployed") then
            Run:UnbindFromRenderStep("FollowHatchling")
            for _, c in inputs do c:Disconnect() end
            if not player:GetAttribute("Deployed") then camera.CameraType = Enum.CameraType.Custom end
            return
        end
        if at then
            local way = at - root.Position
            local diff = math.atan2(-way.X, -way.Z) - yaw
            diff = math.atan2(math.sin(diff), math.cos(diff))
            yaw += math.clamp(diff * (1 - math.exp(-5 * dt)), -TURN * dt, TURN * dt)
            settled = math.abs(diff) < CLOSE and settled + dt or 0
        end
        local focus = base + shift()
        camera.Focus = CFrame.new(focus)
        camera.CFrame = CFrame.new(focus) * CFrame.fromOrientation(pitch, yaw, 0) * CFrame.new(0, 0, zoom)
    end)
end

-- target: the place the arrows lead to at this moment, or nil.
return function(plot, target)
    local camera = workspace.CurrentCamera
    camera.FieldOfView = FOV
    -- Only the very first egg. Everybody who comes back starts with the normal view.
    if (plot:GetAttribute("Stage") or 1) > 1 or (MyPlot.value("Generation") or 1) > 1 then return end
    local character = player.Character or player.CharacterAdded:Wait()
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not humanoid then return end
    plot:GetAttributeChangedSignal("Stage"):Once(function()
        -- First its birth and its first bite, then the way to the field.
        while Now.hold(plot) or plot:GetAttribute("Nest") do task.wait() end
        if plot:GetAttribute("Stage") == 2 and humanoid.Parent then follow(humanoid, target) end
    end)
    humanoid.CameraOffset = OFFSET
    -- A flatter look than Roblox's default brings the horizon and the peaks into view.
    task.delay(.1, function()
        local _, yaw = character:GetPivot():ToOrientation()
        camera.CFrame = CFrame.new(camera.CFrame.Position) * CFrame.fromOrientation(PITCH, yaw, 0)
        -- The very first egg shows itself in under three seconds and ends in exactly this view. One step ends it.
        task.wait(.15)
        local limit = os.clock() + 2
        while not Now.first and os.clock() < limit do task.wait() end
        if Now.first and humanoid.MoveDirection.Magnitude < .1 and plot:GetAttribute("Stage") == 1 then Now.first() end
    end)
    local weight, look, leaving = 1, nil, false
    local born = os.clock()
    local connection
    connection = Run.PreRender:Connect(function(dt)
        if not humanoid.Parent then connection:Disconnect() return end
        -- The film moves the camera itself; that is not the player looking away.
        if Now.Plot == plot then born, look = os.clock(), nil return end
        local now = camera.CFrame.LookVector
        if os.clock() - born > .6 then
            look = look or now
            leaving = leaving or humanoid.MoveDirection.Magnitude > .1 or look:Dot(now) < .97
        end
        if not leaving then return end
        weight *= math.exp(-2.4 * dt)
        humanoid.CameraOffset = OFFSET * weight
        if weight < .01 then
            humanoid.CameraOffset = Vector3.zero
            connection:Disconnect()
        end
    end)
end
