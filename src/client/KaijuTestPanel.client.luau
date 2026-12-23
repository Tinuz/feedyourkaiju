-- Developer test panel, client half: key ] in a Studio playtest. The server half does the work and does not exist
-- outside Studio, so this script stops there too.
if not game:GetService("RunService"):IsStudio() then return end
local storage = game:GetService("ReplicatedStorage")
local remote = storage:WaitForChild("KaijuTestPanel", 20)
if not remote then return end
local shared = storage:WaitForChild("FeedYourKaijuShared")
local folder = shared:WaitForChild("Kaiju")
local Generator = require(folder:WaitForChild("Generator"))
local Discovery = require(folder:WaitForChild("Discovery"))
local Art = require(shared:WaitForChild("ArtTokens")).Color
local World = Generator.World
local ink, paper, mist = Art.Ink, Art.Paper, Art.Mist

local gui = Instance.new("ScreenGui")
gui.Name = "KaijuTestPanel"
gui.DisplayOrder = 50
gui.ResetOnSpawn = false
gui.Enabled = false
gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local function make(class, parent, x, y, w, h, color)
    local o = Instance.new(class)
    o.Position, o.Size, o.BorderSizePixel = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), 0
    if color then o.BackgroundColor3 = color else o.BackgroundTransparency = 1 end
    if color then Instance.new("UICorner", o).CornerRadius = UDim.new(0, 8) end
    if class:find("^Text") then
        o.Font, o.TextSize, o.TextColor3, o.TextXAlignment = Enum.Font.GothamBold, 14, paper, Enum.TextXAlignment.Left
        o.Text = ""
    end
    o.Parent = parent
    return o
end
local frame = make("Frame", gui, 0, 0, 900, 520, ink)
frame.AnchorPoint, frame.Position = Vector2.new(.5, .5), UDim2.fromScale(.5, .5)
make("TextLabel", frame, 16, 8, 868, 24).Text = "KAIJU TEST PANEL   •   Studio only, nothing here is saved or given to a player"

local function ids(list) local out = {} for id in list do table.insert(out, id) end table.sort(out) return out end
local function order(list) local out = {} for i, item in list do out[i] = item.Id end return out end
local profiles = ids(require(folder:WaitForChild("GenerationProfiles")).ById)
local choice = {profile = table.find(profiles, "Standard") or 1, luck = 1}
-- Every row steps through its values; 0 is Any: leave it to the roll.
local rows = {
    {"profile", "Profile", profiles}, {"luck", "Luck", {1, 1.5, 2, 3, 5}},
    {"species", "Species", order(World.Species.List)}, {"rarity", "Rarity", order(World.Rarity.List)},
    {"category", "Category", {1, 2, 3, 4, 5}}, {"element", "Element", ids(World.Traits.Elements)},
    {"origin", "Origin", ids(World.Traits.Origins)}, {"mutation", "Mutation", order(World.Mutation.List)},
}
for i, row in rows do
    local key, name, values = row[1], row[2], row[3]
    local fixed = key == "profile" or key == "luck"
    local b = make("TextButton", frame, 16, 40 + (i - 1) * 40, 270, 36, Art.Hull)
    local function draw() b.Text = ("   %s: %s"):format(name, tostring(values[choice[key] or 0] or "Any")) end
    b.Activated:Connect(function()
        choice[key] = (choice[key] or 0) + 1
        if choice[key] > #values then choice[key] = fixed and 1 or nil end
        draw()
    end)
    draw()
end
local seed = make("TextBox", frame, 16, 364, 270, 36, Art.Steel)
seed.PlaceholderText, seed.PlaceholderColor3, seed.ClearTextOnFocus = "   Seed: empty is a new one", mist, false

local out = make("ScrollingFrame", frame, 300, 40, 584, 424)
out.AutomaticCanvasSize, out.CanvasSize, out.ScrollBarThickness = Enum.AutomaticSize.Y, UDim2.new(), 6
local result = make("TextLabel", out, 0, 0, 568, 20)
result.Name, result.Font, result.TextWrapped, result.RichText = "Result", Enum.Font.RobotoMono, true, true
result.AutomaticSize, result.TextYAlignment = Enum.AutomaticSize.Y, Enum.TextYAlignment.Top

local function force()
    local list = {}
    for _, row in rows do if row[1] ~= "profile" and row[1] ~= "luck" then list[row[1]] = row[3][choice[row[1]] or 0] end end
    return list
end
local function ask(action, extra)
    result.Text = "Working..."
    extra.profile, extra.luck = profiles[choice.profile], rows[2][3][choice.luck]
    local answer = remote:InvokeServer(action, extra)
    if answer.error then result.Text = answer.error return end
    return answer
end
local function generate()
    local a = ask("Generate", {seed = tonumber((seed.Text:gsub("%s", ""))), force = force()})
    if not a then return end
    local dna, lines = a.dna, {}
    local function add(name, value) table.insert(lines, ("%-20s %s"):format(name, tostring(value))) end
    if #a.problems > 0 then
        table.insert(lines, '<font color="#FF6A4A">TEST ONLY: ordinary generation never makes this</font>')
        for _, problem in a.problems do table.insert(lines, '<font color="#FF6A4A">  - ' .. problem .. "</font>") end
    else
        table.insert(lines, '<font color="#7CF08A">Valid: ordinary generation can make this</font>')
    end
    table.insert(lines, "")
    add("KaijuId", a.id) add("OwnerId", a.owner .. " (nobody)") add("GeneticSeed", ("%d"):format(dna.seed)) add("GenerationVersion", dna.version)
    add("Profile, luck", dna.profile .. ", " .. dna.luck) add("Forced", #a.forced > 0 and table.concat(a.forced, ", ") or "nothing")
    table.insert(lines, "")
    local view = Discovery.view(dna, 4, a.class)
    for _, row in Discovery.Rows do add(row.Name, (Discovery.describe(view, row.Id))) end
    table.insert(lines, "")
    for _, trait in World.Traits.Potential do add(trait.Name, ("%+.1f%%"):format((dna.potential[trait.Id] - 1000) / 10)) end
    table.insert(lines, "")
    add("Full-grown height", ("%.1f studs (size %.3f)"):format(a.height, a.size)) add("Mass", a.mass .. " t")
    add("Power, health", a.power .. ", " .. a.hp) add("Appetite", ("%.3f"):format(a.appetite))
    result.Text = table.concat(lines, "\n")
    seed.Text = ("%d"):format(dna.seed)
end
local function simulate(count)
    local a = ask("Simulate", {count = count})
    if not a then return end
    local lines = {("%d Kaiju in %.1f s, %d invalid"):format(a.count, a.seconds, a.invalid)}
    for _, problem in a.problems do table.insert(lines, "Left out: " .. problem) end
    for _, group in {{"Rarity", World.Rarity.List}, {"Category", World.Category.List}, {"Mutation", World.Mutation.List}} do
        table.insert(lines, ("\n%-14s %10s %10s %7s"):format(group[1], "theory", "measured", "sigma"))
        for i, item in group[2] do
            local id = if group[1] == "Category" then i else item.Id
            local p, n = a.odds[group[1]][id] or 0, a.seen[group[1]][id] or 0
            local spread = math.sqrt(a.count * p * (1 - p))
            table.insert(lines, ("%-14s %9.3f%% %9.3f%% %7s"):format(item.Numeral or item.Id, p * 100, n / a.count * 100,
                if p == 0 then "off" else ("%+.1f"):format((n - a.count * p) / math.max(spread, 1e-9))))
        end
    end
    result.Text = table.concat(lines, "\n")
end
local function button(x, y, w, text, color, callback)
    local b = make("TextButton", frame, x, y, w, 36, color)
    b.Text, b.TextColor3, b.TextXAlignment = text, ink, Enum.TextXAlignment.Center
    b.Activated:Connect(callback)
    return b
end
button(16, 410, 131, "Generate", Art.Charge, generate)
button(155, 410, 131, "New seed", mist, function() seed.Text = "" generate() end)
button(16, 456, 131, "100,000", Art.Lab, function() simulate(100000) end)
button(155, 456, 131, "1,000,000", Art.Lab, function() simulate(1000000) end)

-- Base models: one at a time, in the world around you and only on this screen. In Walk it circles at its own speed.
local Clips = require(folder:WaitForChild("Clips"))
local Archetype = require(folder:WaitForChild("ArchetypeRegistry"))
local Looks = require(script.Parent:WaitForChild("Looks"))
local looks = {"Tide/Wild", "Rift/Glowing", "Magma/Golden", "Aurora/Crystal", "Tide/Cosmic"}
local view = {base = 0, clip = 1, size = 1, look = 0}
local actor, player, stepping, spot
local function hide()
    if stepping then stepping:Disconnect() end
    if actor then actor:Destroy() end
    actor, player, stepping = nil, nil, nil
end
local function show()
    hide()
    local kind = Archetype.List[view.base]
    local root = kind and game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local old = storage:FindFirstChild("KaijuTestBase")
    local answer = remote:InvokeServer("Base", {name = kind.Id})
    if answer.error then result.Text = answer.error return end
    local limit, source = os.clock() + 5, nil
    repeat source = storage:FindFirstChild("KaijuTestBase") task.wait() until (source and source ~= old and #source:GetDescendants() >= answer.parts) or os.clock() > limit
    if not source or source == old then result.Text = "The model did not arrive" return end
    actor = source:Clone()
    local scale = kind.Scale[view.size]
    actor:ScaleTo(scale)
    if looks[view.look] then Looks.apply(actor, looks[view.look]) end
    player = Clips.player(actor, Clips.load(answer.clips))
    player:play(kind.Clips[view.clip])
    -- On the ground in front of you, nose towards you.
    local ahead = root.CFrame.LookVector * Vector3.new(1, 0, 1)
    ahead = if ahead.Magnitude > .1 then ahead.Unit else Vector3.zAxis
    local far = kind.Rest[3] * scale * .6 + 22
    spot = CFrame.lookAlong(root.Position - Vector3.yAxis * 3 + ahead * far, ahead)
    actor:PivotTo(spot)
    actor.Parent = workspace
    local gone = 0
    stepping = game:GetService("RunService").PreSimulation:Connect(function(dt)
        if player:step(dt) then player:play(player.Clip.Name) end
        if player.Clip.Speed > 0 then
            gone += dt * player.Clip.Speed * scale / far
            actor.PrimaryPart.CFrame = spot * CFrame.new(0, 0, far) * CFrame.Angles(0, gone, 0) * CFrame.new(0, 0, -far) * CFrame.Angles(0, -math.pi / 2, 0)
        end
    end)
    result.Text = ("%s\n%s\n\nScale %.2f: %.1f high, %.1f wide, %.1f long\nClip %s: %.1f s%s%s\n\nPress ] to look at it"):format(kind.Name, kind.Body, scale,
        kind.Rest[1] * scale, kind.Rest[2] * scale, kind.Rest[3] * scale, player.Clip.Name, player.Clip.Length,
        player.Clip.Hit and (", lands at %.2f s"):format(player.Clip.Hit) or "", player.Clip.Speed > 0 and (", %.1f studs a second"):format(player.Clip.Speed * scale) or "")
end
for i, item in {
    {"base", 9, function(n) return n == 0 and "No base model" or Archetype.List[n].Name end},
    {"clip", 3, function(n) return Archetype.List[1].Clips[n] end},
    {"size", 2, function(n) return n == 1 and "First size" or "Full size" end},
    {"look", #looks, function(n) return n == 0 and "Own colours" or looks[n] end},
} do
    local key, last, name = item[1], item[2], item[3]
    local b = make("TextButton", frame, 300 + (i - 1) * 147, 472, 141, 36, Art.Hull)
    b.Name, b.TextXAlignment, b.Text = "Base" .. key, Enum.TextXAlignment.Center, name(view[key])
    b.Activated:Connect(function()
        view[key] += 1
        if view[key] > last then view[key] = if key == "base" or key == "look" then 0 else 1 end
        b.Text = name(view[key])
        -- Another clip fades over, as it will in the game. Anything else needs a fresh copy.
        if key == "clip" and player then player:play(name(view.clip), .25) if player.Clip.Speed == 0 then actor.PrimaryPart.CFrame = spot end else show() end
    end)
end

local context = Instance.new("InputContext")
local toggle = Instance.new("InputAction")
local key = Instance.new("InputBinding")
key.KeyCode = Enum.KeyCode.RightBracket
key.Parent, toggle.Parent, context.Parent = toggle, context, gui
toggle.Pressed:Connect(function() gui.Enabled = not gui.Enabled end)
