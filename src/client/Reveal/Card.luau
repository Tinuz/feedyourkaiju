-- What lies over the picture: two film bars, the Skip button and the card with who this Kaiju is now.
-- The card says only what is true for this Kaiju, and comes after the picture has had its moment.
local Input = game:GetService("UserInputService")
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local Art = require(shared:WaitForChild("ArtTokens")).Color
local Ease = require(script.Parent.Ease)
local Card = {}

local function text(parent, size, color, font)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Font = font or Enum.Font.GothamBold
    l.TextSize = size
    l.TextColor3 = color
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.AutomaticSize = Enum.AutomaticSize.XY
    l.Parent = parent
    return l
end
local function round(o, r) Instance.new("UICorner", o).CornerRadius = UDim.new(0, r) return o end
local function pad(o, x, y)
    local p = Instance.new("UIPadding")
    p.PaddingLeft, p.PaddingRight, p.PaddingTop, p.PaddingBottom = UDim.new(0, x), UDim.new(0, x), UDim.new(0, y), UDim.new(0, y)
    p.Parent = o
end

-- A colour as text on the dark plate: lightened until it can be read (contrast 4.5 to 1).
local function readable(color)
    local function part(x) return x <= .04045 and x / 12.92 or ((x + .055) / 1.055) ^ 2.4 end
    local function light(c) return .2126 * part(c.R) + .7152 * part(c.G) + .0722 * part(c.B) end
    local floor = (light(Art.Ink) + .05) * 5.2 - .05
    local k = 0
    while light(color:Lerp(Color3.new(1, 1, 1), k)) < floor and k < 1 do k += .04 end
    return color:Lerp(Color3.new(1, 1, 1), k)
end

-- onSoft: called when the player asks for softer light, or nil when that is not on offer.
function Card.new(onSkip, onSoft)
    local player = game.Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "Reveal"
    gui.DisplayOrder = 60
    gui.ResetOnSpawn = false
    gui.ScreenInsets = Enum.ScreenInsets.None
    gui.Parent = player:WaitForChild("PlayerGui")
    local function bar(y)
        local f = Instance.new("Frame")
        f.Name = "Bar"
        f.BorderSizePixel = 0
        f.BackgroundColor3 = Color3.new()
        f.AnchorPoint, f.Position = Vector2.new(0, y), UDim2.new(0, -20, y, 0)
        f.Size = UDim2.new(1, 40, 0, 0)
        f.Parent = gui
        return f
    end
    local top, bottom = bar(0), bar(1)
    local cover = Instance.new("Frame")
    cover.Name = "Cover"
    cover.BorderSizePixel = 0
    cover.BackgroundColor3 = Color3.new()
    cover.Position, cover.Size = UDim2.fromOffset(-20, -20), UDim2.new(1, 40, 1, 40)
    cover.BackgroundTransparency = 1
    cover.ZIndex = 0
    cover.Parent = gui

    -- Everything that must be read or pressed stays inside the safe area of a phone.
    local safe = Instance.new("ScreenGui")
    safe.Name = "RevealCard"
    safe.DisplayOrder = 61
    safe.ResetOnSpawn = false
    safe.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
    safe.Parent = player.PlayerGui
    local skip = round(Instance.new("TextButton"), 14)
    skip.Name = "Skip"
    skip.AnchorPoint, skip.Position = Vector2.new(1, 0), UDim2.new(1, -16, 0, 16)
    skip.Size = UDim2.fromOffset(112, 48)
    skip.BackgroundColor3, skip.BackgroundTransparency = Art.Ink, .2
    skip.Font, skip.TextSize, skip.TextColor3 = Enum.Font.GothamBold, 17, Art.Paper
    skip.Visible = false
    skip.Parent = safe
    skip.Activated:Connect(onSkip)
    local gentle
    if onSoft then
        gentle = skip:Clone()
        gentle.Name = "SoftLight"
        gentle.Position = UDim2.new(1, -140, 0, 16)
        gentle.Size = UDim2.fromOffset(124, 48)
        gentle.TextSize = 15
        gentle.Text = "Softer light"
        gentle.Parent = safe
        gentle.Activated:Connect(function()
            if not gentle.Active then return end
            gentle.Active, gentle.AutoButtonColor, gentle.Text = false, false, "Light is soft"
            onSoft()
        end)
    end

    local plate = round(Instance.new("Frame"), 16)
    plate.Name = "Card"
    plate.BackgroundColor3, plate.BackgroundTransparency = Art.Ink, .12
    plate.BorderSizePixel = 0
    plate.AnchorPoint = Vector2.new(0, 1)
    plate.AutomaticSize = Enum.AutomaticSize.XY
    plate.Visible = false
    plate.Parent = safe
    pad(plate, 22, 13)
    local scale = Instance.new("UIScale")
    scale.Parent = plate
    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 3)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = plate
    local edge = Instance.new("UIStroke")
    edge.Thickness = 2
    edge.Transparency = .15
    edge.Parent = plate
    local lines, title = {}, nil

    local card = {gui = gui}
    -- info: {Over, Name, Rarity, Tint, Accent, Facts = {{label, value}, ...}, Note}
    function card.fill(info)
        edge.Color = info.Accent
        local over = text(plate, 18, readable(info.Accent))
        over.Text = info.Over
        local head = Instance.new("Frame")
        head.BackgroundTransparency = 1
        head.AutomaticSize = Enum.AutomaticSize.XY
        local row = Instance.new("UIListLayout")
        row.FillDirection = Enum.FillDirection.Horizontal
        row.VerticalAlignment = Enum.VerticalAlignment.Center
        row.Padding = UDim.new(0, 12)
        row.Parent = head
        head.Parent = plate
        local name = text(head, 38, Art.Paper, Enum.Font.GothamBlack)
        name.Text = info.Name
        title = name
        local pill = round(Instance.new("Frame"), 10)
        pill.BackgroundColor3 = info.Tint
        pill.AutomaticSize = Enum.AutomaticSize.XY
        pill.Parent = head
        pad(pill, 10, 4)
        text(pill, 18, Art.Ink).Text = info.Rarity
        lines = {over, head}
        if info.Facts and #info.Facts > 0 then
            local facts = Instance.new("Frame")
            facts.BackgroundTransparency = 1
            facts.AutomaticSize = Enum.AutomaticSize.XY
            local r = row:Clone()
            r.Padding = UDim.new(0, 20)
            r.Parent = facts
            facts.Parent = plate
            for _, fact in info.Facts do
                local cell = Instance.new("Frame")
                cell.BackgroundTransparency = 1
                cell.AutomaticSize = Enum.AutomaticSize.XY
                local c = Instance.new("UIListLayout")
                c.Parent = cell
                cell.Parent = facts
                text(cell, 18, Art.Mist).Text = fact[1]
                text(cell, 22, Art.Paper).Text = fact[2]
            end
            table.insert(lines, facts)
        end
        if info.Note then
            local note = text(plate, 18, readable(info.Accent))
            note.Text = info.Note
            table.insert(lines, note)
        end
        for i, line in lines do line.LayoutOrder = i end
    end
    -- bars, card, button: 0 to 1.
    function card.step(bars, shown, button)
        local size = safe.AbsoluteSize
        local tall = math.floor(gui.AbsoluteSize.Y * .085 * bars)
        top.Size, bottom.Size = UDim2.new(1, 40, 0, tall), UDim2.new(1, 40, 0, tall)
        skip.Visible = button
        if gentle then gentle.Visible = button end
        local kind = Input.PreferredInput
        skip.Text = if kind == Enum.PreferredInput.KeyboardAndMouse then "Skip  [X]" elseif kind == Enum.PreferredInput.Gamepad then "Skip  (B)" else "Skip"
        plate.Visible = shown > 0
        if shown > 0 then
            -- Never smaller than 14 pixels for the smallest words.
            scale.Scale = math.clamp(math.min(size.X / 1050, size.Y / 560), .78, 1.3)
            local k = Ease.out(shown)
            if title then title.TextSize = size.Y < 430 and 28 or 38 end
            -- On a low screen it may lie over the black bar, so more of the picture stays free.
            plate.Position = UDim2.new(if size.Y < 430 then .02 else .05, -70 * (1 - k), 1, if size.Y < 430 then -8 else -tall - 22)
            plate.BackgroundTransparency = 1 - .88 * k
        end
    end
    -- A black frame between two moments. alpha: 0 nothing, 1 black.
    function card.cover(alpha) cover.BackgroundTransparency = 1 - alpha end
    function card.destroy(fade)
        safe:Destroy()
        top:Destroy()
        bottom:Destroy()
        if not fade then gui:Destroy() return end
        task.spawn(function()
            local began = os.clock()
            while os.clock() - began < fade do
                cover.BackgroundTransparency = (os.clock() - began) / fade
                task.wait()
            end
            gui:Destroy()
        end)
    end
    return card
end

return Card
