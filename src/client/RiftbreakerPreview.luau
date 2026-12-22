local Players = game:GetService("Players")
local Moves = require(script.Parent.RiftbreakerMoves)
local createEffects = require(script.Parent.RiftbreakerFX)

return function(rig)
    local updateEffects, effects = createEffects(rig)
    local motors = {}
    for _, pivot in rig:GetChildren() do
        if pivot:FindFirstChild("Motor") then
            motors[pivot.Name] = pivot.Motor
        end
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "RiftbreakerPreview"
    gui.ResetOnSpawn = false
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    local bar = Instance.new("Frame")
    bar.AnchorPoint = Vector2.new(0.5, 1)
    bar.Position = UDim2.new(0.5, 0, 1, -24)
    bar.Size = UDim2.new(0.92, 0, 0, 54)
    bar.BackgroundTransparency = 1
    bar.Parent = gui
    local limit = Instance.new("UISizeConstraint")
    limit.MaxSize = Vector2.new(656, 54)
    limit.Parent = bar
    local context = Instance.new("InputContext")
    context.Parent = gui
    local active, start, previous
    local createShowcase = require(script.Parent.VoltideShowcase)
    local closeShowcase, viewingStages = createShowcase(gui, bar, rig.Parent, function()
        return active ~= nil
    end)
    local buttons = {}
    local keys = {Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four}

    local function selectMove(index)
        if active or viewingStages() then return end
        active = index
        start = os.clock()
        previous = -1
        for i, button in buttons do
            button.TextTransparency = if i == index then 0 else 0.53
            button.BackgroundColor3 = if i == index then Color3.fromRGB(0, 112, 163) else Color3.fromRGB(12, 21, 42)
        end
    end

    for index, move in Moves.moves do
        local button = Instance.new("TextButton")
        button.Name = "Move" .. index
        button.Position = UDim2.fromScale((index - 1) / 4, 0)
        button.Size = UDim2.new(0.25, -6, 1, 0)
        button.BackgroundColor3 = Color3.fromRGB(12, 21, 42)
        button.TextColor3 = if index == 4 then Color3.fromRGB(100, 247, 255) else Color3.new(1, 1, 1)
        button.Text = index .. "   " .. move.name
        button.Font = Enum.Font.GothamBold
        button.TextScaled = true
        button.Parent = bar
        local size = Instance.new("UITextSizeConstraint")
        size.MaxTextSize = 17
        size.Parent = button
        local padding = Instance.new("UIPadding")
        padding.PaddingLeft = UDim.new(0, 6)
        padding.PaddingRight = UDim.new(0, 6)
        padding.Parent = button
        Instance.new("UICorner").Parent = button
        local stroke = Instance.new("UIStroke")
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Color = if index == 4 then Color3.fromRGB(63, 234, 255) else Color3.fromRGB(87, 118, 157)
        stroke.Parent = button
        buttons[index] = button
        local action = Instance.new("InputAction")
        action.Name = button.Name
        action.Type = Enum.InputActionType.Bool
        action.Parent = context
        local binding = Instance.new("InputBinding")
        binding.KeyCode = keys[index]
        binding.Parent = action
        action.Pressed:Connect(function() selectMove(index) end)
        button.Activated:Connect(function() selectMove(index) end)
    end

    local function animate()
        if not active then return end
        local time = os.clock() - start
        Moves.apply(Moves.moves[active], motors, time)
    end

    local function render()
        if not active then return end
        local move = Moves.moves[active]
        local time = os.clock() - start
        updateEffects(active, previous, time, move.impact)
        previous = time
        if time >= move.duration then
            active = nil
            for _, button in buttons do
                button.TextTransparency = 0
                button.BackgroundColor3 = Color3.fromRGB(12, 21, 42)
            end
        end
    end

    local function destroy()
        closeShowcase()
        gui:Destroy()
        effects:Destroy()
    end
    return animate, render, destroy
end
