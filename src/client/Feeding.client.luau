-- The screen on the island. Shows only what is relevant at this moment: a new player sees the egg and one
-- hint, growth appears with the first charge, dollars with the first ones earned, materials after the first attack.
local player = game.Players.LocalPlayer
local Input = game:GetService("UserInputService")
local Tween, Text = game:GetService("TweenService"), game:GetService("TextService")
local GuiService = game:GetService("GuiService")
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local C = require(shared:WaitForChild("FeedingConfig"))
local L = require(shared:WaitForChild("Lineage"))
local P = require(shared:WaitForChild("Progression"))
local Research = require(shared:WaitForChild("Research"))
local Zones = require(shared:WaitForChild("Zones"))
local genetics = shared:WaitForChild("Kaiju")
local Rarity = require(genetics:WaitForChild("RarityConfig"))
local Category = require(genetics:WaitForChild("CategoryConfig"))
local Mutation = require(genetics:WaitForChild("MutationRegistry"))
local Config = require(shared:WaitForChild("FacilityConfig"))
local Layout = require(shared:WaitForChild("Layout"))
local MyPlot = require(script.Parent.MyPlot)
local Views = require(script.Parent.KaijuViews)
local FX = require(script.Parent.FacilityFX)
local KaijuFX = require(script.Parent.KaijuFX)
local Roster = require(script.Parent.Roster)
local Station = require(script.Parent.Station)
local Bodies = require(script.Parent.Bodies)
local Portrait = require(script.Parent.Portrait)
local Reveal = require(script.Parent.Reveal)
local Now = require(script.Parent.Reveal.Now)

-- Every island on the server shows its own Kaiju; input, camera and HUD follow the own plot only.
local plot = MyPlot.get()
Bodies.preload(plot:GetAttribute("Species"))
Views.start()
Station.start()
require(script.Parent.Mech).start()
require(script.Parent.Titans).start()
local function height() return Views.height(plot) end
local announce
local origin = plot:GetAttribute("Origin")
local remote = plot:WaitForChild("Interaction")
require(script.Parent.FeedingCamera)(plot, height, C)
task.spawn(function() Reveal.start(plot, require(script.Parent.Island)(plot, height)) end)
local guide, guided = require(script.Parent.Guide)(origin)
task.spawn(require(script.Parent.FirstLook), plot, guided)
local promise = require(script.Parent.Promise)(plot)
local readouts = require(script.Parent.Readouts)(plot)
require(script.Parent.Signs)()
local get = MyPlot.value

local gui = Instance.new("ScreenGui")
gui.Name = "Research"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
-- One meaning per colour, everywhere in the game: see Role in ArtTokens.
local Art = require(shared:WaitForChild("ArtTokens")).Color
local ink, paper, mist = Art.Ink:ToHex(), Art.Paper:ToHex(), Art.Mist:ToHex()
local charge, build, bio, lab, cash = Art.Charge:ToHex(), Art.Build:ToHex(), Art.Bio:ToHex(), Art.Lab:ToHex(), Art.Safe:ToHex()

local function label(parent, name, x, y, w, h, color, size, align)
    local l = Instance.new("TextLabel")
    l.Name = name
    l.BackgroundTransparency = 1
    l.TextColor3 = Color3.fromHex(color)
    l.Font = Enum.Font.GothamBold
    l.TextSize = size
    l.Text = ""
    l.TextXAlignment = align or Enum.TextXAlignment.Left
    l.TextTruncate = Enum.TextTruncate.AtEnd
    l.Position = UDim2.fromOffset(x, y)
    l.Size = UDim2.fromOffset(w, h)
    l.Parent = parent
    return l
end
local function card(parent, name, w, h, color, order, class)
    local f = Instance.new(class or "Frame")
    f.Name = name
    f.BackgroundColor3 = Color3.fromHex(color)
    f.BorderSizePixel = 0
    f.Size = UDim2.fromOffset(w, h)
    f.LayoutOrder = order or 0
    f.Parent = parent
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 12)
    return f
end
local function bar(parent, x, y, w, color)
    local track = card(parent, "Track", w, 10, "34507C")
    track.Position = UDim2.fromOffset(x, y)
    local fill = card(track, "Fill", 0, 10, color)
    local shown = 0
    -- It always shows the real ratio, and moves there where the player can see it.
    return function(ratio)
        ratio = math.clamp(ratio, 0, 1)
        if ratio == shown then return end
        shown = ratio
        Tween:Create(fill, TweenInfo.new(.35, Enum.EasingStyle.Quad), {Size = UDim2.fromScale(ratio, 1)}):Play()
    end, fill, track
end
-- Writes a text in the largest size that fits, never below least.
local function fit(l, text, size, least)
    local key = size .. "/" .. l.Size.X.Offset
    if l.Text == text and l:GetAttribute("Fitted") == key then return end
    l.Text = text
    l:SetAttribute("Fitted", key)
    local wide = Text:GetTextSize(text, size, l.Font, Vector2.new(4000, 100)).X
    l.TextSize = math.clamp(math.floor(size * (l.Size.X.Offset - 2) / math.max(1, wide) * 2) / 2, least, size)
end
local function column(name, x, y, w, align)
    local f = Instance.new("Frame")
    f.Name = name
    f.AnchorPoint = Vector2.new(x, y)
    f.Position = UDim2.new(x, (.5 - x) * 24, y, y == 1 and -14 or 8)
    f.Size = UDim2.fromOffset(w, 0)
    f.AutomaticSize = Enum.AutomaticSize.Y
    f.BackgroundTransparency = 1
    f.Parent = gui
    Instance.new("UIScale", f)
    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 6)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.HorizontalAlignment = align
    list.Parent = f
    return f
end
local left = column("Growth", 0, 0, 280, Enum.HorizontalAlignment.Left)
local right = column("Facility", 1, 0, 280, Enum.HorizontalAlignment.Right)
local dock = column("Controls", .5, 1, 420, Enum.HorizontalAlignment.Center)

-- Growth of the Kaiju. The whole card opens its profile.
local growth = card(left, "Kaiju", 320, 84, ink, 1, "TextButton")
growth.Text = ""
local portrait = Portrait(growth)
local title = label(growth, "Title", 86, 6, 222, 22, charge, 18)
local detail = label(growth, "Detail", 86, 27, 140, 18, paper, 14)
local profile = label(growth, "Open", 228, 27, 80, 18, mist, 14, Enum.TextXAlignment.Right)
local setGrowth, growthFill, growthTrack = bar(growth, 86, 48, 222, charge)
-- What it is; while it is an Adult, the strain its elements lead to; and then what that strain does.
local strainText = label(growth, "Strain", 86, 60, 222, 20, mist, 14)
-- What the player carries.
local packs = Instance.new("Frame")
packs.Name = "Carrying"
packs.BackgroundTransparency = 1
packs.Size = UDim2.fromOffset(280, 34)
packs.LayoutOrder = 2
packs.Parent = left
local row = Instance.new("UIListLayout")
row.FillDirection = Enum.FillDirection.Horizontal
row.Padding = UDim.new(0, 6)
row.Parent = packs
local plants = label(card(packs, "Plants", 137, 34, ink, 1), "Text", 12, 0, 118, 34, bio, 16)
-- Dollars build the base. The materials from the cities have a card of their own, each in its own colour.
local wallet = card(right, "Dollars", 170, 36, ink, 1)
local dollars = label(wallet, "Text", 12, 0, 146, 36, cash, 19, Enum.TextXAlignment.Right)
local vault = card(right, "Loot", 280, 36, ink, 2)
local loot = label(vault, "Text", 8, 0, 264, 36, paper, 15, Enum.TextXAlignment.Center)
loot.RichText = true
-- The next improvement that is really within reach.
local goalCard = card(right, "Next", 280, 80, ink, 3)
local goalName = label(goalCard, "Name", 14, 6, 252, 20, build, 16)
local goalText = label(goalCard, "Benefit", 14, 26, 252, 18, paper, 14)
local setGoal, goalFill, goalTrack = bar(goalCard, 14, 47, 252, build)
local goalProgress = label(goalCard, "Progress", 14, 59, 252, 18, mist, 14)
-- Hint and up to two actions.
local hintCard = card(dock, "Hint", 420, 38, ink, 1)
local hint = label(hintCard, "Text", 12, 0, 396, 38, paper, 17, Enum.TextXAlignment.Center)
local buttons = Instance.new("Frame")
buttons.Name = "Actions"
buttons.BackgroundTransparency = 1
buttons.Size = UDim2.fromOffset(420, 60)
buttons.LayoutOrder = 2
buttons.Parent = dock
local function action(name, x, color)
    local b = card(buttons, name, 206, 60, color, 0, "TextButton")
    b.Position = UDim2.fromOffset(x, 0)
    b.Text = ""
    b.AutoButtonColor = true
    local main = label(b, "Main", 10, 0, 186, 60, ink, 18, Enum.TextXAlignment.Center)
    local sub = label(b, "Sub", 8, 32, 190, 22, ink, 14, Enum.TextXAlignment.Center)
    return {button = b, main = main, sub = sub, color = Color3.fromHex(color)}
end
local first, second = action("Primary", 0, charge), action("Secondary", 214, build)

local toast = card(gui, "Announcement", 400, 66, ink)
toast.AnchorPoint = Vector2.new(.5, 0)
toast.Position = UDim2.new(.5, 0, 0, 58)
toast.Visible = false
Instance.new("UIScale", toast)
local toastTitle = label(toast, "Title", 16, 8, 368, 26, build, 20, Enum.TextXAlignment.Center)
local toastText = label(toast, "Text", 16, 34, 368, 22, paper, 16, Enum.TextXAlignment.Center)
-- A phone gets the same cards with less in them: only the name and the bar, large enough to read at arm's length.
-- Nothing on them is scaled down. The profile and the upgrade pads tell the rest.
local more = label(growth, "More", 212, 3, 14, 24, mist, 20)
more.Text = "›"
local compact
local function arrange(small)
    if small == compact then return end
    compact = small
    local function put(o, x, y, w, h, size)
        o.Position, o.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
        if size then o.TextSize = size end
    end
    for _, o in {detail, profile, goalText, goalProgress} do o.Visible = not small end
    more.Visible = small
    if small then
        portrait.place(4, 4, 40)
        put(title, 52, 5, 158, 20)
        put(growthTrack, 52, 30, 170, 10)
        put(strainText, 52, 43, 172, 18, 14)
        goalCard.Size = UDim2.fromOffset(188, 48)
        put(goalName, 12, 5, 164, 20)
        put(goalTrack, 12, 30, 164, 10)
        wallet.Size = UDim2.fromOffset(112, 30)
        put(dollars, 10, 0, 92, 30, 17)
        vault.Size = UDim2.fromOffset(188, 46)
        put(loot, 6, 0, 176, 46, 14)
    else
        portrait.place(8, 8, 68)
        put(title, 86, 6, 222, 22)
        put(growthTrack, 86, 48, 222, 10)
        put(strainText, 86, 60, 222, 20, 14)
        goalCard.Size = UDim2.fromOffset(280, 80)
        put(goalName, 14, 6, 252, 20)
        put(goalTrack, 14, 47, 252, 10)
        wallet.Size = UDim2.fromOffset(170, 36)
        put(dollars, 12, 0, 146, 36, 19)
        vault.Size = UDim2.fromOffset(280, 36)
        put(loot, 8, 0, 264, 36, 15)
    end
    packs.Size = UDim2.fromOffset(small and 230 or 280, small and 30 or 34)
    plants.Parent.Size = UDim2.fromOffset(small and 122 or 137, small and 30 or 34)
    put(plants, small and 10 or 12, 0, small and 108 or 118, small and 30 or 34, small and 15 or 16)
    -- The dock is drawn at .8 on a phone, so its letters are larger on paper.
    hintCard.Size = UDim2.fromOffset(small and 480 or 420, 38)
    hint.Size = UDim2.fromOffset(small and 460 or 396, 38)
    hint.Position = UDim2.fromOffset(small and 10 or 12, 0)
    toast.Size = UDim2.fromOffset(small and 262 or 400, 66)
    put(toastTitle, small and 8 or 16, 8, small and 246 or 368, small and 22 or 26)
    put(toastText, small and 8 or 16, small and 31 or 34, small and 246 or 368, small and 20 or 22, small and 14 or 16)
    toastText.TextWrapped = small
end
local queue, telling = {}, false
announce = function(heading, text, color)
    table.insert(queue, {heading, text or "", color or build})
    if telling then return end
    telling = true
    task.spawn(function()
        while #queue > 0 do
            -- Messages wait until the player can read them.
            while Now.Plot do task.wait(.1) end
            toast.Visible = true
            local item = table.remove(queue, 1)
            fit(toastTitle, item[1], compact and 18 or 20, 14)
            toastText.Text = item[2]
            if compact then
                local rows = math.min(2, math.ceil(Text:GetTextSize(item[2], 14, toastText.Font, Vector2.new(4000, 100)).X / 238))
                toastText.Size = UDim2.fromOffset(246, 18 * rows)
                toast.Size = UDim2.fromOffset(262, 38 + 18 * rows)
            end
            toastTitle.TextColor3 = Color3.fromHex(item[3])
            task.wait(#queue > 0 and 1.9 or 2.8)
        end
        toast.Visible, telling = false, false
    end)
end
FX.watch(plot, function(name, text, unlocked) announce((unlocked and "NEW   •   " or "UPGRADED   •   ") .. name, text, unlocked and build or charge) end)
local function watchOther(state)
    if state ~= plot then FX.watch(state) end
end
MyPlot.states.ChildAdded:Connect(watchOther)
for _, state in MyPlot.states:GetChildren() do task.spawn(watchOther, state) end

-- Names above the pads that exist now.
local world = {}
local function tag(name, point, color, distance)
    local at = Instance.new("Attachment")
    at.Name = "Tag" .. name
    at.WorldPosition = origin:PointToWorldSpace(point)
    at.Parent = workspace.Terrain
    at.WorldPosition = origin:PointToWorldSpace(point)
    local board = Instance.new("BillboardGui")
    board.Name = "Tag" .. name
    board.Adornee = at
    board.Size = UDim2.fromOffset(150, 30)
    board.MaxDistance = distance
    board.ResetOnSpawn = false
    board.Enabled = false
    board.Parent = player.PlayerGui
    local plate = card(board, "Plate", 0, 28, ink)
    plate.AnchorPoint = Vector2.new(.5, .5)
    plate.Position = UDim2.fromScale(.5, .5)
    plate.AutomaticSize = Enum.AutomaticSize.X
    local text = label(plate, "Text", 0, 0, 0, 28, color, 15, Enum.TextXAlignment.Center)
    text.AutomaticSize = Enum.AutomaticSize.X
    text.TextTruncate = Enum.TextTruncate.None
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
    pad.Parent = plate
    world[name] = {board = board, text = text}
end
local above = Vector3.new(0, 3.4, 0)
for name, color in {Hatch = lab, Supply = bio, Charge = charge, Console = charge, Deploy = build, Upgrade = build, Research = lab} do
    tag(name, Layout.Pads[name] + above, color, 75)
end
tag("Press", Layout.PressIn + Vector3.new(4, 7.6, 0), paper, 48)

-- grewAt: when the very first charge arrived. That moment is for looking, not for the next task.
local notice, expiry, grewAt = "", 0, -100
local function flash(text) notice, expiry = text, time() + 1.5 end
local playUpgrade = KaijuFX.soundBank(gui, {Up = {77174423806230, .34, 1.3}})
-- What a charge does, above the head of the Kaiju: a number in the colour of what came in.
local pops, last = {}, 0
local function pop(text, color, big)
    local tall, at = height()
    if not at then return end
    local slot = pops[last % 4 + 1]
    last += 1
    if not slot then
        local anchor = Instance.new("Attachment")
        anchor.Name = "ChargeNumber"
        anchor.Parent = workspace.Terrain
        local board = Instance.new("BillboardGui")
        board.Name, board.Adornee = "ChargeNumber", anchor
        board.Size = UDim2.fromOffset(180, 54)
        board.AlwaysOnTop, board.ResetOnSpawn = true, false
        board.MaxDistance = 140
        board.Parent = player.PlayerGui
        local l = label(board, "Text", 0, 0, 180, 54, paper, 30, Enum.TextXAlignment.Center)
        l.Font = Enum.Font.GothamBlack
        local edge = Instance.new("UIStroke")
        edge.Color, edge.Thickness = Art.Ink, 3
        edge.Parent = l
        slot = {anchor = anchor, board = board, label = l, edge = edge}
        pops[(last - 1) % 4 + 1] = slot
    end
    for _, t in slot.tweens or {} do t:Cancel() end
    slot.anchor.WorldPosition = at + Vector3.new(0, tall + 1.5, 0)
    slot.board.StudsOffsetWorldSpace = Vector3.zero
    slot.label.Text, slot.label.TextColor3, slot.label.TextSize = text, color, big and 38 or 26
    slot.label.TextTransparency, slot.edge.Transparency = 0, 0
    local slow = TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local late = TweenInfo.new(.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, .7)
    slot.tweens = {Tween:Create(slot.label, late, {TextTransparency = 1}), Tween:Create(slot.edge, late, {Transparency = 1})}
    if not GuiService.ReducedMotionEnabled then table.insert(slot.tweens, Tween:Create(slot.board, slow, {StudsOffsetWorldSpace = Vector3.new(0, 3.4, 0)})) end
    for _, t in slot.tweens do t:Play() end
end
local function eggText()
    local view = Roster.kaiju()
    return ("%s %s%s"):format(Rarity.marks(view.Rarity), view.Rarity, view.Element and "   •   " .. view.Element or "")
end
local panels
remote.OnClientEvent:Connect(function(event, kind, extra, more, given)
    if event == "Upgrade" then playUpgrade("Up")
    elseif event == "Unlock" then announce(Zones.ById.Town.Name:upper() .. " IS OPEN", "You are strong enough for the next city")
    elseif event == "Charged" then
        -- kind = growth, extra = the element it carried or "", more = its own element
        if kind > 0 then
            local one = get("XP") == C.FirstCharge
            if one then grewAt = time() end
            pop("+" .. kind, Station.color(extra), extra ~= "" or one)
            portrait.charge(kind, Station.color(extra))
        end
    elseif event == "Full" then
        playUpgrade("Up")
        if get("Stage") == 4 then announce("FULLY GROWN!", get("Hunt") > 0 and "Start the next egg at the Hatchery" or "Win an attack to get a new egg", build) end
    elseif event == "Fight" then
        playUpgrade("Up")
        announce("KNOCK-OUT!", kind > 0 and "You won " .. C.money(kind) or "Your Kaiju grew from it", build)
    elseif event == "Converted" then
        flash(("%d %s  →  %d %s"):format(extra, C.Resources[kind].Short, given, C.Resources[more].Short))
    elseif event == "Researched" then
        playUpgrade("Up")
        flash(Research.ById[kind].Name .. " " .. extra)
    elseif event == "Night" then
        announce("WELCOME BACK", ("The Night Charger saved up %d energy"):format(kind), bio)
    elseif event == "Titan" then
        -- kind = {look, rarity, new: first in its cell of the log, next: rarity of the new egg}
        panels.close()
        announce(L.title(kind.look, kind.species):upper() .. " TITAN", kind.new and "New in your Titan Log: more growth for ever" or "All its kind just became stronger", Rarity.ink(kind.rarity):ToHex())
        -- The new egg shows itself. Only without a reveal it needs words.
        task.delay(.5, function()
            if Now.Plot then return end
            playUpgrade("Up")
            Now.missed(1)
        end)
    elseif event == "Kaiju" then
        -- The moments of Kaiju/Discovery. Most of them have a film or a message of their own already.
        if kind == "MutationRevealed" then
            local mutation = Mutation.ById[extra.Mutation]
            announce("MUTATION   •   " .. mutation.Name:upper(), mutation.Text, mutation.Color)
        elseif kind == "CategoryIncreased" then
            local category = Category.List[extra.Class]
            announce("THREAT " .. Category.label(extra.Class):upper(), category.Name .. "   •   " .. category.Threat, build)
        end
    elseif event == "Supply" then flash(kind .. (kind == 1 and " plant loaded" or " plants loaded")) end
end)
local previousStage = get("Stage")
plot:GetAttributeChangedSignal("Stage"):Connect(function()
    local stage = get("Stage")
    local previous = previousStage
    previousStage = stage
    if previous and stage == previous + 1 and not Now.hold(plot) then Now.missed(stage) end
end)
Now.missed = function(stage)
    if stage == 1 then
        announce("NEW EGG", eggText(), Rarity.ink(get("Rarity")):ToHex())
    else
        local new = get("Generation") == 1
        local text = ({[2] = {"IT HATCHED!", new and "Follow " .. Roster.species() .. " to the charging station" or "It runs to the charging station"},
            [3] = {"ADULT!", new and "Now it can attack cities" or "Its elements now decide what it becomes"},
            [4] = {"EVOLVED!", L.title(get("Look"), get("Species")) .. "   •   this strain is final"}})[stage]
        announce(text[1], text[2], charge)
    end
end
plot:GetAttributeChangedSignal("Look"):Connect(function()
    local strain = L.read(plot:GetAttribute("Look"))
    if get("Stage") ~= 3 or not strain or not get("DietKnown") then return end
    local spec = L.Strain[strain]
    announce("TURNING " .. strain:upper(), spec.Trait, spec.Color)
end)

local function owned(k)
    return get(k == "Credits" and k or "Cargo" .. k) or 0
end
local function price(cost)
    local list = {}
    for _, k in {"Credits", table.unpack(C.Cargo)} do
        if cost[k] then table.insert(list, if k == "Credits" then C.money(cost[k]) else math.min(owned(k), cost[k]) .. "/" .. cost[k] .. " " .. C.Resources[k].Short) end
    end
    return table.concat(list, "  ")
end
local function affordable(cost)
    for k, n in cost do if owned(k) < n then return false end end
    return true
end

local pad, primary, secondary
local function keyText(name)
    local kind = Input.PreferredInput
    if kind == Enum.PreferredInput.KeyboardAndMouse then return name == "Primary" and "[E]  " or "[F]  "
    elseif kind == Enum.PreferredInput.Gamepad then return name == "Primary" and "(X)  " or "(Y)  " end
    return ""
end
local function perform(choice)
    if not choice or player:GetAttribute("Deployed") or Now.Plot then return end
    if choice.blocked then flash(choice.blocked) return end
    if choice.open then choice.open() return end
    remote:FireServer(pad, choice.batch == true, choice.which, choice.expected)
end
local inputs = shared:WaitForChild("Inputs"):WaitForChild("Facility")
panels = require(script.Parent.Panels)(function(which, expected)
    if pad then remote:FireServer(pad, false, which, expected) end
end, function(value) remote:FireServer("Film", false, "Film", value) end)
inputs.Back.Pressed:Connect(function() panels.close() end)
local function openProfile() if growth.Visible and gui.Enabled then panels.open("Kaiju") end end
inputs.Profile.Pressed:Connect(openProfile)
growth.Activated:Connect(openProfile)
inputs.Primary.Pressed:Connect(function() perform(primary) end)
inputs.Secondary.Pressed:Connect(function() perform(secondary) end)
first.button.Activated:Connect(function() perform(primary) end)
second.button.Activated:Connect(function() perform(secondary) end)

local function offer(which, facts)
    local deal = P.offer(which, facts.Field, facts.Tier, facts.Speed, facts.Storage)
    if not deal then return end
    local info = Config.describe(which, facts)
    local ok = affordable(deal.Cost)
    return {text = info.Name, sub = price(deal.Cost), info = info, which = which, dim = not ok,
        expected = which == "Field" and facts.Field or facts.Tier,
        blocked = not ok and "Attack cities to earn this:  " .. price(deal.Cost) or nil}
end

local function paint(slot, choice, name, wide)
    slot.button.Visible = choice ~= nil
    if not choice then return end
    slot.button.Size = UDim2.fromOffset(wide and 420 or 206, choice.big and 78 or 60)
    slot.main.Size = UDim2.fromOffset(wide and 400 or 186, choice.sub and 34 or choice.big and 78 or 60)
    slot.button.BackgroundColor3 = if choice.big then Art.Build else slot.color
    slot.sub.Size = UDim2.fromOffset(wide and 404 or 190, 22)
    fit(slot.main, keyText(name) .. choice.text, choice.big and 34 or compact and 23 or 18, compact and 17.5 or 14)
    fit(slot.sub, choice.sub or "", compact and 18 or 14, compact and 17.5 or 14)
    slot.button.BackgroundTransparency = choice.dim and .45 or 0
end

-- Has the player stood still for a while, with nothing achieved? True until their next step in the game counts.
local WAIT = 5
local since, where, done, lost = time(), Vector3.zero, "", false
local function stuck(facts)
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local at = root and root.Position or where
    local now = table.concat({facts.Now, get("Materials") or 0, facts.Upgrades, tostring(facts.Speed), tostring(facts.Storage), get("Duel") or "", facts.Raids}, " ")
    if now ~= done then lost = false end
    if now ~= done or panels.shown() or (at - where).Magnitude > 1.5 then since, where, done = time(), at, now end
    lost = lost or time() - since > WAIT
    return lost
end
-- The next step of the loop on the island: plants, press. The rest goes by itself.
local function loop()
    local raw = get("Materials") or 0
    if raw >= 3 then return Layout.Pads.Supply, bio end
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local crops = MyPlot.folder(plot, "Crops")
    local best, distance
    for _, crop in crops and root and crops:GetChildren() or {} do
        local d = (crop:GetPivot().Position - root.Position).Magnitude
        if not distance or d < distance then best, distance = crop, d end
    end
    if best then return origin:PointToObjectSpace(best:GetPivot().Position), bio end
    return raw > 0 and Layout.Pads.Supply or Layout.Crops[2], bio
end
-- Something new that only asks for a visit.
local function visit(goal)
    if not goal or not goal.Ready or not goal.Pad then return end
    -- The laboratory gets arrows until the first research. After that it is part of the routine.
    if goal.Pad == "Research" then
        for _, track in Research.Tracks do if (get("Research" .. track.Id) or 0) > 0 then return end end
    end
    return Layout.Pads[goal.Pad], (goal.Pad == "Upgrade" or goal.Pad == "Deploy") and build or (goal.Pad == "Research" or goal.Pad == "Hatch") and lab or charge
end
-- Nobody of this player can fight now. Seconds until the first one can, or nil.
local function resting()
    local least
    for _, entry in Roster.list() do
        local left = Roster.rest(entry.id)
        if left <= 0 then return end
        least = math.min(least or left, left)
    end
    return least
end
-- The step the arrows point at. A new player is led through the whole loop until the first improvement of the
-- base stands. With their first Kaiju the arrows come back whenever they stand still without knowing what to do.
local function objective(facts, goal)
    local waiting = stuck(facts)
    if facts.Now == 1 then return Layout.Pads.Hatch, lab end
    -- The Kaiju waits for its player: its first charge, a mech in front of it, or a new form.
    if facts.Growth == 0 then return Layout.Pads.Charge, charge end
    local duel = get("Duel")
    if duel and duel < C.Duel.Hits then return Layout.Pads.Charge, build end
    if goal and goal.Pad == "Charge" then return Layout.Pads.Charge, build end
    local first = facts.Generation == 1
    if first and facts.Stage == 2 and not facts.Speed and not facts.Storage then
        local point, color = visit(goal)
        if point then return point, color end
        return loop()
    end
    -- Whoever knows the way to the gate only gets arrows when they stand still.
    if goal and goal.Pad == "Deploy" and facts.Raids > 2 and not waiting then goal = nil end
    if (get("Materials") or 0) == 0 or facts.Raids == 0 then
        local point, color = visit(goal)
        if point then return point, color end
    end
    if first and waiting then return loop() end
end

local function update()
    gui.Enabled = not player:GetAttribute("Deployed") and not Now.Plot
    local stage = get("Stage")
    if not stage or not get("Tier") or not get("FieldTier") then return end
    local deployed = not gui.Enabled
    local active = Config.pads(get)
    for name, item in world do
        item.board.Enabled = not deployed and name ~= pad and (active[name] == true or name == "Press" and stage > 1)
    end
    promise(not deployed)
    -- A key pressed during a film must not repeat what stood on the buttons before it.
    if deployed then primary, secondary = nil, nil guide(nil) return end
    local size = gui.AbsoluteSize
    local scale = math.clamp(math.min(size.X / 900, size.Y / 430), .7, 1)
    arrange(scale < .95)
    for _, f in {left, right, toast} do f.UIScale.Scale = compact and 1 or scale end
    dock.UIScale.Scale = math.min(math.max(scale, .8), size.X / 440)

    local facts = Config.facts(get)
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    pad = root and Layout.nearest(origin:PointToObjectSpace(root.Position), C.Radius, active)
    panels.step(pad)
    gui:SetAttribute("Pad", pad)
    local xp, stock, raw = facts.Growth, get("Stored") or 0, get("Materials") or 0
    local spec = C.machine(facts.Tier, facts.Speed, facts.Storage)
    local form = C.Forms[stage]
    local titans = L.entries(Roster.log())
    local look, species = get("Look"), Roster.species()
    local strain, finish = L.read(look)
    local early = facts.Generation == 1
    local who = early and species or "Your Kaiju"
    local rarity = get("Rarity") or ""
    if not Rarity.ById[rarity] then rarity = "Common" end
    -- The very first egg speaks for itself. Every later one tells what is inside.
    -- Its growth appears with the first charge, so the bar never stands empty.
    growth.Visible = not early or stage > 1 and xp > 0
    if growth.Visible then portrait.show(get("Species"), stage, stage > 1 and look or nil) end
    packs.Visible = raw > 0
    plants.Text = ("Plants  %d/%d"):format(raw, C.ResourceLimit)
    local name = if early and stage < 4 then species elseif stage < 3 then (finish == "Wild" and "" or finish .. " ") .. species else L.title(look, get("Species"))
    -- Its real size is what a player sees growing, so that is the number they get.
    local metres = stage > 1 and ("%.1f m"):format(Bodies.height(Bodies.of(get("Species")), stage, xp, get("Size"))) or ""
    if not compact then name ..= "  •  " .. form.Label end
    title.TextColor3 = if rarity ~= "Common" then Rarity.ink(rarity) elseif stage == 4 and strain then Color3.fromHex(L.Strain[strain].Color) else Color3.fromHex(charge)
    local kind = Input.PreferredInput
    profile.Text = (if kind == Enum.PreferredInput.KeyboardAndMouse then "[K] " elseif kind == Enum.PreferredInput.Gamepad then "(<) " else "") .. "Profile"
    if stage == 4 and xp >= L.TitanXP then
        detail.Text = metres .. "   •   Fully grown"
        setGrowth(1)
    elseif stage > 1 then
        local ratio = math.clamp((xp - form.From) / (C.limit(stage) - form.From), 0, 1)
        detail.Text = ("%s   •   %d%%"):format(metres, math.floor(ratio * 100))
        if compact then name = species .. "  " .. metres end
        setGrowth(ratio)
    elseif not early then
        name = rarity .. " egg"
        detail.Text = "Ready to hatch"
        setGrowth(0)
    end
    fit(title, name, compact and 17 or 18, 14)
    growthFill.BackgroundColor3 = Color3.fromHex(stage >= 3 and strain and L.Strain[strain].Color or charge)
    local turning = stage == 3 and get("DietKnown") == true
    if stage < 3 or stage == 3 and not turning then
        strainText.TextColor3 = if rarity == "Common" then Color3.fromHex(mist) else Rarity.ink(rarity)
        strainText.Text = eggText()
    else
        strainText.TextColor3 = Color3.fromHex(L.Strain[strain].Color)
        if turning then
            -- Shares in the order of the strains. Only the one that decides is shown.
            local most, element, i = 0, "", 0
            for share in (get("Diet") or ""):gmatch("%d+") do
                i += 1
                if tonumber(share) > most then most, element = tonumber(share), C.Resources[L.Strains[i].Element].Name end
            end
            strainText.Text = if compact then "Turning " .. strain else ("Turning %s   •   %s"):format(strain, strain == "Aurora" and "an even mix" or most .. "% " .. element)
        else strainText.Text = L.Strain[strain].Trait end
    end
    if compact then
        -- Only while its elements decide what it becomes.
        strainText.Visible = turning
        growth.Size = UDim2.fromOffset(232, turning and 66 or 48)
    else
        strainText.Visible = true
        growth.Size = UDim2.fromOffset(320, 84)
    end
    wallet.Visible = facts.Raids > 0 or owned("Credits") > 0 or facts.Speed
    dollars.Text = C.money(owned("Credits"))
    vault.Visible = facts.Raids > 0
    -- Below the attack button, or at the top while that does not exist yet.
    local top = if facts.Stage >= 3 then 58 elseif compact and size.X < 720 then 60 else 8
    local parts = {}
    for _, k in C.Cargo do table.insert(parts, ('<font color="#%s">%s %d</font>'):format(C.Resources[k].Color, C.Resources[k].Short, owned(k))) end
    loot.Text = if compact then parts[1] .. "   " .. parts[2] .. "\n" .. parts[3] .. "   " .. parts[4] else table.concat(parts, "   ")
    local goal = facts.XP > 0 and Config.goal(facts, owned, function(id) return get("Research" .. id) or 0 end) or nil
    local wait = facts.Stage >= 3 and resting() or nil
    if goal and goal.Pad == "Deploy" and wait then goal.Ready, goal.Progress = false, "Rests " .. Roster.clock(wait) end
    goalCard.Visible = goal ~= nil and size.Y * 1 / scale > 330
    if goal then
        fit(goalName, (if compact then "" elseif goal.Ready then "READY   •   " else "NEXT   •   ") .. goal.Name, 16, 14)
        goalName.TextColor3 = Color3.fromHex(compact and goal.Ready and bio or build)
        goalText.Text = goal.Benefit
        goalProgress.Text = goal.Progress
        goalFill.BackgroundColor3 = Color3.fromHex(goal.Ready and bio or build)
        setGoal(goal.Ratio)
    end

    local pressing = (get("Processing") or "") ~= ""
    local input = get("Input") or 0
    local duel = get("Duel")
    local fighting = duel ~= nil and duel < C.Duel.Hits
    -- Everything its stage can hold: the player lets it grow up here.
    local ripe = facts.Full and stage < 4
    local element = get("Element")
    local resource = element and element ~= "Mix" and C.Resources[element]
    -- Elements exist for this player from the first attack on.
    local elements = facts.Raids > 0 or facts.Generation > 1
    world.Press.text.Text = if pressing then "Making energy" elseif stock >= spec.Capacity then "Energy rack is full" else "Needs plants"
    world.Supply.text.Text = ("PLANTS  %d/%d"):format(input, spec.Input)
    world.Hatch.text.Text = stage == 1 and "HATCH" or facts.Egg and "NEXT EGG" or "TITAN LOG"
    world.Charge.text.Text = if fighting then "FIGHT!" elseif ripe then (stage == 2 and "GROW UP!" or "EVOLVE!") else ("ENERGY  %d/%d"):format(stock, spec.Capacity)
    world.Charge.text.TextColor3 = Color3.fromHex(if fighting or ripe then build else charge)
    world.Research.text.Text, world.Console.text.Text, world.Upgrade.text.Text = "RESEARCH", "MACHINE ADD-ONS", "UPGRADES"
    world.Deploy.text.Text = wait and "RESTING  " .. Roster.clock(wait) or "ATTACK A CITY"

    local growing = time() - grewAt < 2.4
    local tip
    primary, secondary = nil, nil
    if stage == 1 and (early or pad == "Hatch") then
        tip = pad == "Hatch" and "The egg is moving..." or "Walk to the glowing egg"
        if pad == "Hatch" then primary = {text = "Hatch the egg"} end
        if not early then
            tip = eggText()
            secondary = {text = "Titan Log", open = function() panels.open("Titans") end}
        end
    elseif pad == "Hatch" and (facts.Egg or not early) then
        tip = facts.Egg and "It stays with you as a Titan" or ("%d of %d kinds of Titan raised"):format(titans, L.Total)
        primary = {text = facts.Egg and "Start the next egg" or "Titan Log", open = function() panels.open("Titans") end}
    elseif pad == "Research" then
        tip = "Makes every Kaiju you raise stronger"
        primary = {text = "Open research", open = function() panels.open("Research") end}
    elseif pad == "Console" then
        primary, secondary = offer("Speed", facts), offer("Storage", facts)
        tip = if not primary and not secondary then "All machine add-ons installed" else "Makes the press better"
        if not primary then primary, secondary = secondary, nil end
    elseif pad == "Upgrade" then
        primary, secondary = offer("Field", facts), offer("Processor", facts)
        tip = (primary or secondary) and "Paid with dollars and alloy from cities" or "Field and press fully upgraded"
        if not primary then primary, secondary = secondary, nil end
    elseif pad == "Deploy" then
        tip = if wait then ("%s rests for %s. It charges on in the meantime"):format(titans > 0 and "Everybody" or who, Roster.clock(wait)) else "Break buildings to get dollars and elements"
        primary = {text = wait and "Resting  " .. Roster.clock(wait) or "Attack a city", dim = wait ~= nil, open = function() player.PlayerGui.RampageUI.Choose:Fire() end}
    elseif pad == "Charge" and fighting then
        tip = "Hit the training mech!"
        primary = {text = "HIT!", which = "Hit", big = true}
    elseif pad == "Charge" and ripe then
        tip = who .. " is fully charged!"
        primary = {text = stage == 2 and "GROW UP!" or "EVOLVE!", which = "Grow", big = true}
    elseif pad == "Supply" and raw > 0 and input < spec.Input then
        tip = "The press turns plants into energy"
        local n = math.min(raw, spec.Input - input)
        primary = {text = n > 1 and "Load " .. n .. " plants" or "Load plant", batch = true}
    elseif pad == "Charge" and goal and goal.Element then
        tip = "Its first element from a city!"
        primary = {text = goal.Name, which = goal.Element, big = true}
    elseif pad == "Charge" and elements then
        tip = if stage == 4 and facts.Full then "Fully grown" elseif stock + input == 0 and not pressing then "The station is empty. Bring plants to the press" elseif stage == 4 then "Its own element makes the strongest charge" else "The element decides what it becomes"
        primary = {text = "Choose element", sub = element == "Mix" and "Now: a mix of all three" or resource and ("Now: %s   %d left"):format(resource.Name, owned(element)) or "Now: plain energy",
            open = function() panels.open("Charge") end}
    elseif fighting then tip = "A training mech! Go to the station"
    elseif ripe then tip = who .. " is ready to " .. (stage == 2 and "grow up!" or "evolve!")
    elseif stage == 1 then tip = "Your new egg waits at the Hatchery"
    elseif xp == 0 then tip = "Follow " .. who .. "!"
    elseif growing then tip = "Look! " .. who .. " is growing!"
    elseif goal and goal.Ready then tip = goal.Name .. ((goal.Pad == "Deploy" or goal.Pad == "Charge") and "!" or " is ready")
    elseif raw >= C.ResourceLimit then tip = "Hands full. Load the press"
    elseif pad == "Supply" and raw > 0 then tip = "The press is full"
    elseif raw >= 3 and input < spec.Input then tip = "Bring the plants to the press"
    elseif wait and goal and goal.Pad == "Deploy" then tip = ("%s rests %s and charges on"):format(who, Roster.clock(wait))
    elseif stock + input > 0 or pressing then tip = pad == "Charge" and who .. " charges by itself" or "More plants make more energy"
    else tip = "Walk over the plants to collect them" end
    local news = get("SaveStatus") == "Retrying" and "Saving is delayed, retrying" or time() < expiry and notice or nil
    fit(hint, news or tip, compact and 18 or 17, compact and 17.5 or 14)
    -- A phone has no room to say it twice: one big button is enough.
    hintCard.Visible = news ~= nil or not (compact and primary and primary.big)
    paint(first, primary, "Primary", secondary == nil)
    paint(second, secondary, "Secondary")
    buttons.Visible = primary ~= nil
    buttons.Size = UDim2.fromOffset(420, primary and primary.big and 78 or 60)
    -- On a phone a message up there hides the head of the Kaiju on the station. There it takes the place of the tip.
    local low = compact and pad == "Charge"
    if low then
        if telling then hintCard.Visible = false end
        top = (if buttons.Visible then buttons.AbsolutePosition.Y - 5 else dock.AbsolutePosition.Y + dock.AbsoluteSize.Y) - gui.AbsolutePosition.Y
    end
    toast.AnchorPoint = Vector2.new(.5, low and 1 or 0)
    toast.Position = UDim2.new(.5, 0, 0, top)
    -- The attack zone and result screens own the lower half of a phone screen.
    local combat = player.PlayerGui:FindFirstChild("RampageUI")
    dock.Visible = not (combat and combat:GetAttribute("Modal")) and not panels.shown()
    if growing then guide(nil) else guide(objective(facts, goal)) end
end
local round = 0
while gui.Parent do
    update()
    round += 1
    if round % 4 == 0 then readouts() end
    task.wait(.075)
end
