-- The Kaiju of this player, live on its card. While they pick plants the station is out of the picture, so this is where
-- every charge shows: the plate flashes in the colour of the energy, its head comes closer and the gain slides out.
-- Every model looks at +Z. It stands still in between: a ViewportFrame that does not change is not drawn again.
local Tween, GuiService = game:GetService("TweenService"), game:GetService("GuiService")
local Bodies = require(script.Parent.Bodies)
local Looks = require(script.Parent.Looks)
local Art = require(game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared"):WaitForChild("ArtTokens")).Color
local FOV, CLOSE = 30, 23

return function(parent)
    local plate = Instance.new("ViewportFrame")
    plate.Name = "Portrait"
    plate.BackgroundColor3, plate.BorderSizePixel = Art.Hull, 0
    plate.Ambient, plate.LightColor = Color3.fromRGB(215, 220, 230), Color3.new(1, 1, 1)
    plate.LightDirection = Vector3.new(-.6, -.8, -.7)
    Instance.new("UICorner", plate).CornerRadius = UDim.new(0, 10)
    local edge = Instance.new("UIStroke")
    edge.Thickness, edge.Color = 2, Art.Steel
    edge.Parent = plate
    local camera = Instance.new("Camera")
    camera.FieldOfView = FOV
    camera.Parent = plate
    plate.CurrentCamera = camera
    plate.Parent = parent
    -- Beside the card, so it covers neither the face nor what the player carries.
    local gain = Instance.new("TextLabel")
    gain.Name = "Gain"
    gain.BackgroundTransparency, gain.TextTransparency = 1, 1
    gain.Font, gain.TextSize = Enum.Font.GothamBlack, 26
    gain.TextXAlignment = Enum.TextXAlignment.Left
    gain.Size = UDim2.fromOffset(90, 30)
    gain.ZIndex = 5
    gain.Parent = parent
    local line = Instance.new("UIStroke")
    line.Color, line.Thickness, line.Transparency = Art.Ink, 3, 1
    line.Parent = gain

    local model, key, look = nil, nil, nil
    local portrait = {}
    function portrait.place(x, y, side)
        plate.Position, plate.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(side, side)
    end
    function portrait.show(species, stage, wanted)
        local body = Bodies.of(species)
        local now = body.Id .. stage
        if now ~= key then
            key, look = now, nil
            if model then model:Destroy() end
            model = body.Models[body.Stages[stage].Model]:Clone()
            model:PivotTo(CFrame.identity)
            model.Parent = plate
            local box, size = model:GetBoundingBox()
            local head = model:FindFirstChild("Rig") and model.Rig:FindFirstChild("Head")
            local at, far = box.Position, size.Y * 2.1
            if stage > 1 and head then
                at = head.Position - Vector3.new(0, size.Y * .06, 0)
                far = size.Y * (stage == 2 and 1.5 or 1.15) + size.Z * .3
            end
            camera.CFrame = CFrame.lookAt(at + CFrame.Angles(0, .6, 0) * Vector3.new(0, .1, 1).Unit * far, at)
        end
        if wanted and wanted ~= look then
            look = wanted
            Looks.apply(model, wanted)
        end
    end
    local tweens = {}
    local function play(what, seconds, goal, delay)
        local t = Tween:Create(what, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, delay or 0), goal)
        table.insert(tweens, t)
        t:Play()
    end
    function portrait.charge(amount, color)
        for _, t in tweens do t:Cancel() end
        table.clear(tweens)
        plate.BackgroundColor3, edge.Color, edge.Thickness = color, color, 4
        play(plate, .7, {BackgroundColor3 = Art.Hull}, .1)
        play(edge, .7, {Color = Art.Steel, Thickness = 2}, .1)
        local still = GuiService.ReducedMotionEnabled
        if not still then
            camera.FieldOfView = CLOSE
            play(camera, .45, {FieldOfView = FOV})
        end
        local x, y = parent.Size.X.Offset + 8, plate.Position.Y.Offset + plate.Size.Y.Offset / 2 - 15
        -- On a phone the attack button stands right beside the card.
        if parent.Size.X.Offset < 300 then x, y = parent.Size.X.Offset - 64, parent.Size.Y.Offset + 2 end
        gain.Text, gain.TextColor3 = "+" .. amount, color
        gain.TextTransparency, line.Transparency = 0, 0
        gain.Position = UDim2.fromOffset(x, y)
        if not still then
            gain.Position = UDim2.fromOffset(x - 14, y)
            play(gain, .3, {Position = UDim2.fromOffset(x, y)})
        end
        play(gain, .3, {TextTransparency = 1}, .75)
        play(line, .3, {Transparency = 1}, .75)
    end
    return portrait
end
