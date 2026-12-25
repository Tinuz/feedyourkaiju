-- The larger screens: the elements of the charging station, the laboratory, the Titan Log at the Hatchery and the Kaiju
-- Profile. The first three only open when the player asks for them on the pad, and close with the same button, B on a
-- controller, or by walking off. The profile opens anywhere, from the growth card.
local player = game.Players.LocalPlayer
local Input = game:GetService("UserInputService")
local Gui = game:GetService("GuiService")
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local C = require(shared:WaitForChild("FeedingConfig"))
local L = require(shared:WaitForChild("Lineage"))
local S = require(shared:WaitForChild("Research"))
local kaiju = shared:WaitForChild("Kaiju")
local Rarity = require(kaiju:WaitForChild("RarityConfig"))
local Category = require(kaiju:WaitForChild("CategoryConfig"))
local Mutation = require(kaiju:WaitForChild("MutationRegistry"))
local Discovery = require(kaiju:WaitForChild("Discovery"))
local Profiles = require(kaiju:WaitForChild("GenerationProfiles"))
local Generator = require(kaiju:WaitForChild("Generator"))
local Art = require(shared:WaitForChild("ArtTokens")).Color
local Zones = require(shared:WaitForChild("Zones"))
local P = require(shared:WaitForChild("Progression"))
local model = require(shared:WaitForChild("Biomass"))
local Looks = require(script.Parent.Looks)
local Bodies = require(script.Parent.Bodies)
local Roster = require(script.Parent.Roster)
local get = require(script.Parent.MyPlot).value
local ink, paper, mist, lab, build, bio = Art.Ink, Art.Paper, Art.Mist, Art.Lab, Art.Build, Art.Bio
local WIDTH, HEIGHT = 690, 340

-- send(which, expected) asks the server for something on the pad of the open screen.
-- choose(value) sets how the great moments are shown.
return function(send, choose)
    local gui = Instance.new("ScreenGui")
    gui.Name = "Laboratory"
    gui.DisplayOrder = 4
    gui.ResetOnSpawn = false
    -- May use the full height of a phone, so every button stays large enough for a thumb.
    gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
    gui.ClipToDeviceSafeArea = false
    gui.Enabled = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local function make(class, parent, x, y, w, h, color)
        local o = Instance.new(class)
        o.Position, o.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
        o.BorderSizePixel = 0
        if color then o.BackgroundColor3 = color else o.BackgroundTransparency = 1 end
        o.Parent = parent
        return o
    end
    local function round(o, r) Instance.new("UICorner", o).CornerRadius = UDim.new(0, r or 10) return o end
    local function text(parent, x, y, w, h, size, color, align)
        local l = make("TextLabel", parent, x, y, w, h)
        l.Font = Enum.Font.GothamBold
        l.TextSize = size
        l.TextColor3 = color
        l.TextXAlignment = align or Enum.TextXAlignment.Left
        l.TextTruncate = Enum.TextTruncate.AtEnd
        l.Text = ""
        return l
    end
    local function button(parent, x, y, w, h, color, callback)
        local b = round(make("TextButton", parent, x, y, w, h, color))
        b.Font = Enum.Font.GothamBold
        b.TextSize = 16
        b.TextColor3 = ink
        b.Text = ""
        b.Activated:Connect(callback)
        return b
    end

    local shade = make("Frame", gui, 0, 0, 0, 0, Color3.fromHex("091931"))
    shade.BackgroundTransparency = .35
    shade.AnchorPoint, shade.Position, shade.Size = Vector2.new(.5, .5), UDim2.fromScale(.5, .5), UDim2.new(1, 800, 1, 800)
    local frame = round(make("Frame", gui, 0, 0, WIDTH, HEIGHT, ink), 14)
    frame.AnchorPoint, frame.Position = Vector2.new(.5, .5), UDim2.fromScale(.5, .5)
    local scale = Instance.new("UIScale", frame)
    local heading = text(frame, 18, 8, 330, 30, 20, lab)
    local balance = text(frame, 250, 8, WIDTH - 268, 30, 14, paper, Enum.TextXAlignment.Right)
    local current
    local Panels = {}
    local function hide()
        current = nil
        gui.Enabled = false
        Gui.SelectedObject = nil
    end
    Panels.close = hide
    local shut = button(frame, WIDTH - 148, HEIGHT - 58, 134, 50, mist, hide)
    shut.Text = "Close"

    -- Research: one row per track, the price on its button.
    local tracks = make("ScrollingFrame", frame, 12, 42, WIDTH - 24, HEIGHT - 106)
    tracks.CanvasSize = UDim2.fromOffset(0, #S.Tracks * 60)
    tracks.ScrollBarThickness = 6
    tracks.ScrollBarImageColor3 = lab
    tracks.ScrollingDirection = Enum.ScrollingDirection.Y
    local rows = {}
    for i, track in S.Tracks do
        local row = round(make("Frame", tracks, 0, (i - 1) * 60, WIDTH - 38, 56, Art.Hull))
        local name = text(row, 14, 5, 400, 24, 17, paper)
        local effect = text(row, 14, 29, 400, 20, 14, mist)
        local buy = button(row, WIDTH - 38 - 226, 3, 222, 50, lab, function() send(track.Id, get("Research" .. track.Id) or 0) end)
        buy.TextSize = 15
        rows[track.Id] = {name = name, effect = effect, buy = buy}
    end
    local note = text(frame, 18, HEIGHT - 58, WIDTH - 180, 48, 14, mist)
    note.TextWrapped = true

    -- Titan Log: strains down, rarities across. A cell shows its strongest Titan; tapping it opens the Titans in it.
    local book = make("Frame", frame, 12, 42, WIDTH - 24, HEIGHT - 106)
    local CELL, GAP, LEFT, TALL = 50, 3, 100, 50
    for i, rarity in Rarity.List do
        text(book, LEFT + (i - 1) * (CELL + GAP), 0, CELL, 20, 14, Rarity.ink(rarity.Id), Enum.TextXAlignment.Center).Text = i .. "★"
    end
    local cells, chosen, turn = {}, nil, 1
    for j, strain in L.Strains do
        local y = 22 + (j - 1) * (TALL + 2)
        text(book, 4, y + 3, LEFT - 6, 22, 16, Color3.fromHex(strain.Color)).Text = strain.Id
        local how = text(book, 4, y + 24, LEFT - 6, 18, 14, mist)
        -- The name of the element, because that is what the player chooses.
        how.Text = strain.Element and C.Resources[strain.Element].Name or "Even mix"
        for i, rarity in Rarity.List do
            local id = L.cell(strain.Id, rarity.Id)
            local cell = button(book, LEFT + (i - 1) * (CELL + GAP), y, CELL, TALL, Art.Hull, function()
                if not Roster.log()[id] then return end
                chosen, turn = if chosen == id then nil else id, 1
            end)
            cell.TextSize = 14
            local edge = Instance.new("UIStroke")
            edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            edge.Thickness = 2
            edge.Parent = cell
            cells[id] = {button = cell, edge = edge, rarity = rarity, strain = strain}
        end
    end
    -- Charging station: one card for every element and one for the mix. The whole card chooses it, the button below makes
    -- more of it out of another element.
    local CARD = (WIDTH - 24 - 30) / 4
    local station = make("Frame", frame, 12, 42, WIDTH - 24, HEIGHT - 106)
    local choices = {}
    for i, id in {C.Elements[1], C.Elements[2], C.Elements[3], "Mix"} do
        local strain, resource = L.ByElement[id], C.Resources[id]
        local tint = Color3.fromHex(resource and resource.Color or strain.Color)
        local plate = round(make("TextButton", station, (i - 1) * (CARD + 10), 0, CARD, 176, Art.Hull), 14)
        plate.Text, plate.AutoButtonColor = "", true
        plate.Activated:Connect(function() send(id) end)
        local edge = Instance.new("UIStroke")
        edge.ApplyStrokeMode, edge.Thickness, edge.Color = Enum.ApplyStrokeMode.Border, 3, tint
        edge.Parent = plate
        -- The real thing, the same model that falls out of a building.
        local window = make("ViewportFrame", plate, 0, 6, CARD, 82)
        window.Ambient, window.LightColor = Color3.fromRGB(190, 200, 215), Color3.new(1, 1, 1)
        local eye = Instance.new("Camera")
        eye.FieldOfView = 30
        eye.CFrame = CFrame.lookAt(Vector3.new(0, 1, 5.4), Vector3.zero)
        eye.Parent, window.CurrentCamera = window, eye
        for k, kind in resource and {id} or C.Elements do
            local item = model(kind)
            item:ScaleTo(resource and 1.15 or .62)
            item:PivotTo(CFrame.new(resource and 0 or (k - 2) * 1.05, resource and 0 or (k == 2 and .35 or -.2), 0) * CFrame.Angles(.15, .5, 0))
            item.Parent = window
        end
        local name = text(plate, 6, 88, CARD - 12, 26, 21, tint, Enum.TextXAlignment.Center)
        name.Text = resource and resource.Name:upper() or "MIX"
        local count = text(plate, 6, 112, CARD - 12, 24, 19, paper, Enum.TextXAlignment.Center)
        local gives = text(plate, 6, 138, CARD - 12, 32, 14, mist, Enum.TextXAlignment.Center)
        gives.TextWrapped = true
        local convert = resource and button(station, (i - 1) * (CARD + 10), 182, CARD, 50, tint, function() send("Convert", id) end)
        if convert then convert.TextSize, convert.LineHeight = 15, 1 end
        choices[id] = {plate = plate, edge = edge, count = count, gives = gives, make = convert, strain = strain, tint = tint}
    end
    local advice = text(station, 3 * (CARD + 10), 182, CARD, 50, 14, mist, Enum.TextXAlignment.Center)
    advice.TextWrapped = true
    -- Beside it: the next egg with its luck and its real odds, or the Titan that was tapped.
    local SIDE = LEFT + 7 * (CELL + GAP) + 5
    local WIDE = WIDTH - 24 - SIDE
    local side = round(make("Frame", book, SIDE, 0, WIDE, 232, Art.Hull))
    text(side, 10, 4, 90, 20, 15, build).Text = "NEXT EGG"
    local luck = text(side, 100, 4, WIDE - 110, 20, 14, paper, Enum.TextXAlignment.Right)
    local odds = {}
    for i, rarity in Rarity.List do
        text(side, 10, 26 + (i - 1) * 18, 110, 18, 14, Rarity.ink(rarity.Id)).Text = i .. "★ " .. rarity.Id
        odds[i] = text(side, 118, 26 + (i - 1) * 18, WIDE - 128, 18, 14, Rarity.ink(rarity.Id), Enum.TextXAlignment.Right)
    end
    local hint = text(side, 10, 154, WIDE - 18, 74, 14, mist)
    hint.TextWrapped = true
    hint.TextYAlignment = Enum.TextYAlignment.Top
    local card = round(make("Frame", book, SIDE, 0, WIDE, 232, Art.Hull))
    local titan = {
        name = text(card, 10, 6, WIDE - 18, 22, 16, paper), rarity = text(card, 10, 30, WIDE - 18, 18, 14, paper),
        class = text(card, 10, 52, WIDE - 18, 18, 14, paper), power = text(card, 10, 74, WIDE - 18, 18, 14, paper),
        mutation = text(card, 10, 96, WIDE - 18, 18, 14, paper), copies = text(card, 10, 118, WIDE - 18, 36, 14, mist),
    }
    titan.copies.TextWrapped = true
    local function shown()
        local entry = chosen and Roster.log()[chosen]
        return entry and entry.list[math.min(turn, #entry.list)], entry
    end
    local post = button(card, 8, 176, 0, 50, build, function()
        local one = shown()
        if one and one.id ~= get("GuardId") then send("Guard", one.id) end
    end)
    local other = button(card, WIDE - 74, 176, 66, 50, mist, function()
        local _, entry = shown()
        if entry then turn = turn % #entry.list + 1 end
    end)
    post.TextSize, other.TextSize, other.Text = 15, 15, "Next"

    -- Kaiju Profile: what is known about the one at home, and when the rest will be.
    local sheet = make("Frame", frame, 12, 46, WIDTH - 24, HEIGHT - 108)
    local lines = {}
    for i, row in Discovery.Rows do
        local y = (i - 1) * 29
        local back = round(make("Frame", sheet, 0, y, 452, 27, Art.Hull), 6)
        text(back, 10, 0, 140, 27, 14, mist).Text = row.Name
        lines[row.Id] = text(back, 152, 0, 294, 27, 14, paper)
    end
    local grow = round(make("Frame", sheet, 460, 0, WIDTH - 24 - 460, 230, Art.Hull))
    local ROOM = WIDTH - 24 - 460 - 24
    text(grow, 12, 8, ROOM, 18, 14, mist).Text = "Growth Stage"
    local form = text(grow, 12, 28, ROOM, 24, 18, paper)
    local steps = {}
    for i in C.Forms do
        steps[i] = round(make("Frame", grow, 12 + (i - 1) * (ROOM + 6) / 4, 58, (ROOM + 6) / 4 - 6, 8, Art.Steel), 4)
    end
    text(grow, 12, 78, ROOM, 18, 14, mist).Text = "Growth Progress"
    local progress = text(grow, 12, 98, ROOM, 20, 15, paper)
    local track = round(make("Frame", grow, 12, 124, ROOM, 10, Art.Steel), 5)
    local fill = round(make("Frame", track, 0, 0, 0, 10, Art.Charge), 5)
    text(grow, 12, 148, ROOM, 18, 14, mist).Text = "Born strongest in"
    local best = text(grow, 12, 168, ROOM, 54, 14, paper)
    best.TextWrapped = true
    best.TextYAlignment = Enum.TextYAlignment.Top
    local go = button(frame, 14, HEIGHT - 58, 244, 50, build, function() send("Next") end)
    go.TextSize = 15
    -- How the great moments are shown: the whole film, the short one or none, and how bright the flashes are.
    local FILM = {Full = "Short", Short = "Off", Off = "Full"}
    local film = button(frame, 266, HEIGHT - 58, 132, 50, Art.Steel, function() choose(FILM[get("Film") or "Full"]) end)
    local flashes = button(frame, 404, HEIGHT - 58, 132, 50, Art.Steel, function() choose(get("Soft") ~= true) end)
    film.TextSize, flashes.TextSize, film.TextColor3, flashes.TextColor3 = 14, 14, paper, paper

    local function percent(p) return if p <= 0 then "-" elseif p < .01 then ("%.2f%%"):format(p * 100) elseif p < .1 then ("%.1f%%"):format(p * 100) else ("%d%%"):format(p * 100 + .5) end
    -- The same pool the server rolls from, so the odds on the wall are the real ones.
    local pool = Generator.compile(Profiles.ById.Standard)
    local function owned(k) return get(k == "Credits" and k or "Cargo" .. k) or 0 end
    -- The places this player can attack now.
    local function open(key) return Zones.open(key, (get("Power") or 0) >= P.TownPower, function(k) return get("Threat" .. k) or 1 end) end
    local drawers = {}
    function drawers.Charge()
        heading.Text = heading.Position.X.Offset > 60 and "ELEMENTS" or "CHOOSE AN ELEMENT"
        local stage, element = get("Stage") or 1, get("Element")
        local shares = (get("Diet") or ""):split("/")
        local strain = L.read(get("Look"))
        note.Text = if stage == 4 then "Its own element charges " .. C.Own .. "x as strong. The others " .. C.Boost .. "x."
            else "A charge with an element is " .. C.Boost .. "x as strong. What it gets most decides what it becomes when it evolves."
        balance.Text = "Energy " .. (get("Stored") or 0)
        for id, choice in choices do
            local using = element == id
            choice.edge.Enabled = using
            choice.plate.BackgroundColor3 = using and Art.Ocean or Art.Hull
            if id == "Mix" then
                choice.count.Text = "1 of each"
            else
                choice.count.Text = "×" .. owned(id)
                local from, take, give = C.convert(owned, id, get("ResearchConvert") or 0)
                choice.make.Text = if from then ("Make %d\nfrom %d %s"):format(give, take, C.Resources[from].Short) else ("Make %d\nneeds %d others"):format(give, take)
                choice.make.BackgroundColor3 = if from then choice.tint else Art.Steel
                choice.make.TextColor3 = if from then ink else paper
                choice.make.AutoButtonColor = from ~= nil
            end
            local place = id ~= "Mix" and Zones.source(id, open)
            choice.gives.Text = if using then "CHARGING NOW" elseif place and owned(id) == 0 then "Find it in\n" .. Zones.ById[place].Name else (choice.strain.Kind:find("^[AEIOU]") and "Makes an " or "Makes a ") .. choice.strain.Kind:lower() .. " Kaiju"
            choice.gives.TextColor3 = using and choice.tint or mist
        end
        local most = 0
        for _, share in shares do most = math.max(most, tonumber(share) or 0) end
        advice.Text = if stage == 4 then L.Strain[strain].Id .. "\n" .. L.Strain[strain].Kind elseif stage == 3 and get("DietKnown") then ("Turning %s\n%s"):format(strain, strain == "Aurora" and "an even mix" or most .. "%") else ""
        advice.TextColor3 = strain and stage >= 3 and Color3.fromHex(L.Strain[strain].Color) or mist
    end
    function drawers.Research()
        heading.Text = heading.Position.X.Offset > 18 and "RESEARCH" or "LABORATORY"
        balance.Text = C.money(owned("Credits")) .. "    " .. C.Resources.Scrap.Short .. " " .. owned("Scrap")
        note.Text = "Counts for every Kaiju you raise and every Titan you own. Paid with dollars and alloy from cities."
        for _, track in S.Tracks do
            local level = get("Research" .. track.Id) or 0
            local row, cost = rows[track.Id], S.cost(track.Id, level)
            row.name.Text = track.Name .. "   " .. (level > 0 and "Lv " .. level or "")
            row.effect.Text = if not cost then S.effect(track.Id, level) elseif level == 0 then S.effect(track.Id, 1)
                else S.effect(track.Id, level) .. "   >   " .. S.effect(track.Id, level + 1):match("^%S+ ?%S*")
            local ready = cost ~= nil
            for k, n in cost or {} do ready = ready and owned(k) >= n end
            row.buy.Text = cost and C.price(cost) or "Complete"
            row.buy.BackgroundColor3 = if ready then lab else Art.Steel
            row.buy.TextColor3 = if ready then ink else paper
            row.buy.AutoButtonColor = ready
        end
    end
    function drawers.Titans()
        local log = Roster.log()
        local n, guard = L.entries(log), get("GuardId")
        heading.Text = ("TITAN LOG   %d / %d"):format(n, L.Total)
        -- With the title moved aside there is only room for the short form.
        local tight = heading.Position.X.Offset > 60
        balance.Text = (if tight then ("Growth +%d%%"):format(L.LogGrowth * 100 * n) else ("Each new cell: +%d%% growth, now +%d%%"):format(L.LogGrowth * 100, L.LogGrowth * 100 * n))
            .. (n > 0 and "   •   Tap one" or "")
        film.Text = "Cinematics\n" .. (get("Film") or "Full")
        flashes.Text = "Flashes\n" .. (get("Soft") == true and "Soft" or "Full")
        for id, cell in cells do
            local entry = log[id]
            local top = entry and entry.list[1]
            local guards = false
            for _, one in entry and entry.list or {} do guards = guards or one.id == guard end
            cell.button.BackgroundColor3 = if top then Looks.plate(top.look, top.sp) else Art.Shadow
            cell.button.Text = if not entry then "?" elseif guards then "×" .. entry.n .. "\n♦" else "×" .. entry.n
            local plate = cell.button.BackgroundColor3
            cell.button.TextColor3 = if not entry then Art.Steel elseif plate.R * .3 + plate.G * .6 + plate.B * .1 > .55 then ink else Color3.new(1, 1, 1)
            cell.edge.Color = if chosen == id then Color3.new(1, 1, 1) else Color3.fromHex(cell.rarity.Color)
            cell.edge.Thickness = if chosen == id then 3 else 2
            cell.edge.Transparency = if entry then 0 else .72
            cell.button.AutoButtonColor = entry ~= nil
        end
        local one, entry = shown()
        side.Visible, card.Visible = one == nil, one ~= nil
        if one then
            local _, rarity = L.place(chosen)
            titan.name.Text = Roster.name(one)
            titan.rarity.Text = Rarity.marks(rarity) .. " " .. rarity
            titan.rarity.TextColor3 = Rarity.ink(rarity)
            titan.class.Text = Category.label(one.class)
            titan.power.Text = "Power " .. Roster.stats(one, entry.n).Score
            local mutation = Mutation.ById[one.mut]
            titan.mutation.Text = if mutation and one.mut ~= "None" then mutation.Name .. " mutation" else "No mutation"
            titan.mutation.TextColor3 = if mutation and mutation.Color then Color3.fromHex(mutation.Color) else mist
            titan.copies.Text = ("Raised %d×"):format(entry.n) .. (#entry.list > 1 and (", this is %d of %d"):format(math.min(turn, #entry.list), #entry.list) or "")
            local standing = one.id == guard
            other.Visible = #entry.list > 1
            post.Size = UDim2.fromOffset(#entry.list > 1 and WIDE - 88 or WIDE - 16, 50)
            post.Text = standing and "On guard" or "Guard here"
            post.BackgroundColor3, post.TextColor3 = if standing then Art.Steel else build, if standing then paper else ink
            post.AutoButtonColor = not standing
        end
        local generation, pity, hunt = get("Generation") or 1, get("Pity") or 0, get("Hunt") or 0
        local value = L.luck(hunt, S.bonus("Luck", get("ResearchLuck") or 0))
        local list = Generator.odds(pool, value, L.floor(generation + 1, pity)).Rarity
        luck.Text = ("Luck ×%.2f"):format(value)
        for i, rarity in Rarity.List do odds[i].Text = percent(list[rarity.Id] or 0) end
        local left = L.Pity - pity
        hint.Text = (if hunt == 0 then "Beat a Guardian to raise your luck." else "Beat a higher threat for more luck.")
            .. "\n" .. (if left <= 1 then "This egg is Epic or better." else ("Epic or better within %d eggs."):format(left))
        local xp = get("XP") or 0
        local ready = xp >= L.TitanXP and hunt > 0
        go.Text = if ready then "Start the next egg" elseif xp >= L.TitanXP then "Win an attack first" else ("Next egg: %d%% grown"):format(math.floor(xp / L.TitanXP * 100))
        go.BackgroundColor3 = ready and build or Art.Steel
        go.TextColor3 = ready and ink or paper
        go.AutoButtonColor = ready
    end
    function drawers.Kaiju()
        local view = Roster.kaiju()
        heading.Text = heading.Position.X.Offset > 60 and "PROFILE" or "KAIJU PROFILE"
        balance.Text = view.Id and "No. " .. view.Id:sub(-8):upper() or ""
        for id, line in lines do
            local words, color, known = Discovery.describe(view, id)
            line.Text = words
            line.TextColor3 = if not known then Art.Rim elseif id == "Rarity" then Rarity.ink(view.Rarity) elseif color then Color3.fromHex(color) else paper
        end
        local stage, xp = get("Stage") or 1, get("XP") or 0
        local spec = C.Forms[stage]
        form.Text = spec.Label
        for i, bar in steps do bar.BackgroundColor3 = if i <= stage then Art.Charge else Art.Steel end
        local ratio = if stage == 1 then 0 else math.clamp((xp - spec.From) / (spec.Goal - spec.From), 0, 1)
        fill.Size = UDim2.fromScale(ratio, 1)
        progress.Text = if stage == 1 then "Ready to hatch" elseif xp >= L.TitanXP then "Fully grown"
            else ("%.1f m   •   %d%%"):format(Bodies.height(Bodies.of(get("Species")), stage, xp, get("Size")), math.floor(ratio * 100))
        best.Text = view.Genes and Discovery.best(view.Genes) or "Shown as Evolved"
        best.TextColor3 = view.Genes and paper or Art.Rim
    end

    function Panels.open(name)
        if current == name then hide() return end
        current, chosen = name, nil
        gui.Enabled = true
        tracks.Visible, note.Visible = name == "Research", name == "Research" or name == "Charge"
        station.Visible = name == "Charge"
        sheet.Visible = name == "Kaiju"
        for _, part in {book, go, film, flashes} do part.Visible = name == "Titans" end
        drawers[name]()
        if Input.PreferredInput == Enum.PreferredInput.Gamepad then
            Gui.SelectedObject = if name == "Research" then rows.Growth.buy elseif name == "Kaiju" then shut elseif name == "Charge" then choices[C.Elements[1]].plate else go
        end
    end
    -- pad: the pad the player stands on. Every screen but the profile belongs to one.
    function Panels.step(pad)
        if not current then return end
        if player:GetAttribute("Deployed") or current ~= "Kaiju" and pad ~= (current == "Titans" and "Hatch" or current) then hide() return end
        local size = gui.AbsoluteSize
        scale.Scale = math.clamp(math.min((size.X - 12) / WIDTH, (size.Y - 8) / HEIGHT), .5, 1.25)
        -- On a low screen the title moves aside for the Roblox buttons in the corner.
        local corner = Gui.TopbarInset.Min.X - (size.X - WIDTH * scale.Scale) / 2
        heading.Position = UDim2.fromOffset(if size.Y < 430 then math.max(18, corner / scale.Scale + 8) else 18, 8)
        drawers[current]()
    end
    function Panels.shown() return current end
    return Panels
end
