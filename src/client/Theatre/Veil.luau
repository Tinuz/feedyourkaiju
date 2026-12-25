-- The dark cloth between the island and an attacked world. It carries the name of the place, so waiting has a meaning.
local TweenService = game:GetService("TweenService")
local Color = require(game.ReplicatedStorage.FeedYourKaijuShared.ArtTokens).Color
local Veil = {}
local gui, cloth, title, line, bar, running

local function text(size: number, color: Color3, y: number): TextLabel
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency, l.Font, l.TextSize, l.TextColor3 = 1, Enum.Font.GothamBlack, size, color
    l.AnchorPoint, l.Position, l.Size = Vector2.new(.5, .5), UDim2.new(.5, 0, .5, y), UDim2.new(1, -24, 0, size + 6)
    l.Parent = cloth
    return l
end
local function make()
    gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.ScreenInsets, gui.DisplayOrder, gui.Enabled = "RaidVeil", false, Enum.ScreenInsets.None, 60, false
    cloth = Instance.new("Frame")
    cloth.Name, cloth.BackgroundColor3, cloth.BorderSizePixel, cloth.Size = "Cloth", Color.Ink, 0, UDim2.fromScale(1, 1)
    cloth.Active = true -- nothing under it can be tapped
    cloth.Parent = gui
    title, line = text(44, Color.Paper, -20), text(20, Color.Build, 20)
    line.Font = Enum.Font.GothamBold
    bar = Instance.new("Frame")
    bar.Name, bar.BackgroundColor3, bar.BorderSizePixel = "Bar", Color.Charge, 0
    bar.AnchorPoint, bar.Position, bar.Size = Vector2.new(.5, .5), UDim2.new(.5, 0, .5, 52), UDim2.fromOffset(0, 5)
    Instance.new("UICorner", bar)
    bar.Parent = cloth
    gui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
end
local function paint(clear: number)
    cloth.BackgroundTransparency, title.TextTransparency, line.TextTransparency, bar.BackgroundTransparency = clear, clear, clear, clear
end

-- At once: what it hides may not be seen for a single frame.
function Veil.show(name: string, below: string)
    if not gui then make() end
    if running then running:Cancel() end
    paint(0)
    title.Text, line.Text = name:upper(), below
    title.TextSize = math.clamp(workspace.CurrentCamera.ViewportSize.X / 14, 26, 56)
    gui.Enabled = true
    bar.Size = UDim2.fromOffset(0, 5)
    running = TweenService:Create(bar, TweenInfo.new(6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.fromOffset(260, 5)})
    running:Play()
end
-- wait: seconds before it starts to lift, so the first picture is complete.
function Veil.lift(wait: number?)
    if not gui or not gui.Enabled then return end
    if running then running:Cancel() end
    local info = TweenInfo.new(.45, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, wait or 0)
    for _, l in {title, line} do TweenService:Create(l, info, {TextTransparency = 1}):Play() end
    TweenService:Create(bar, info, {BackgroundTransparency = 1}):Play()
    running = TweenService:Create(cloth, info, {BackgroundTransparency = 1})
    running.Completed:Once(function(state) if state == Enum.PlaybackState.Completed then gui.Enabled = false end end)
    running:Play()
end

return Veil
