-- The four great moments of a Kaiju's life: Discovery (a new egg), Birth, Awakening (Adult) and Ascension
-- (Evolved). The server decides that they happen and what comes out; this only shows it, on this player's
-- screen. A reveal starts when the form of the own Kaiju changes while the player watches, never on joining.
--
-- A sequence is built once per showing and is a pure function of story time. The director owns the clock, the
-- camera, the light, the sound, the input and the character, and gives all of it back in finish(): at the
-- end, on Skip, when the player dies, leaves for an attack or changes form again, and when anything fails.
local Run = game:GetService("RunService")
local Gui = game:GetService("GuiService")
local Starter = game:GetService("StarterGui")
local player = game.Players.LocalPlayer
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local C = require(shared:WaitForChild("FeedingConfig"))
local L = require(shared:WaitForChild("Lineage"))
local Kaiju = shared:WaitForChild("Kaiju")
local Rarity = require(Kaiju:WaitForChild("RarityConfig"))
local Discovery = require(Kaiju:WaitForChild("Discovery"))
local Category = require(Kaiju:WaitForChild("CategoryConfig"))
local Layout = require(shared:WaitForChild("Layout"))
local MyPlot = require(script.Parent.MyPlot)
local Looks = require(script.Parent.Looks)
local Roster = require(script.Parent.Roster)
local Bodies = require(script.Parent.Bodies)
local Now = require(script.Now)
local Ease = require(script.Ease)
local Draw = require(script.Draw)
local Light = require(script.Light)
local Actor = require(script.Actor)
local Camera = require(script.Camera)
local Score = require(script.Score)
local Card = require(script.Card)
local v = Vector3.new

local Reveal = {
    -- For tests: a story moment at which the clock stands still, and the speed of the clock.
    Freeze = nil, Rate = 1,
}
local KINDS = {[1] = "Discovery", [2] = "Birth", [3] = "Awakening", [4] = "Ascension"}
local sequences = {}
for _, kind in KINDS do sequences[kind] = require(script:WaitForChild(kind)) end
-- How long the way back to the player takes, and the longest a reveal may ever live.
local RETURN, LIMIT = .8, 45

local plot, island
local active, last

-- The place of the Kaiju at the Feeding Deck, facing the pad, as FeedingMotion has it.
local function deck(origin, height, stage)
    return origin * Layout.FeedFrame * CFrame.new(C.centerX(height), .22, -3.15 - height * Bodies.room(Bodies.of(plot:GetAttribute("Species")), "Stand", stage))
end
local function heightNow(stage)
    return Bodies.height(Bodies.of(plot:GetAttribute("Species")), stage, plot:GetAttribute("XP") or 0, plot:GetAttribute("Size"))
end

-- The player's own choice, saved with the rest and changed in the Titan Log: "Full", "Short" or "Off", and
-- softer flashes.
local function mode() return MyPlot.value("Film") or "Full" end
local function soft() return MyPlot.value("Soft") == true end

-- Which version this moment deserves: the whole film for something new or rare, a short one for the rest.
local function brief(kind, s)
    if mode() == "Short" then return true end
    if s.order >= 3 or s.body >= 3 or kind == "Discovery" then return false end
    local generation = MyPlot.value("Generation") or 1
    if generation <= 2 then return false end
    return kind ~= "Ascension" or Roster.log()[L.cell(s.strain, s.rarity.Id)] ~= nil
end

-- What the card says. Only facts of this Kaiju that its owner may know by now, from the same tables the server uses.
local function card(s, kind)
    local strain, view = L.Strain[s.strain], Roster.kaiju()
    local tint = Color3.fromHex(s.rarity.Color)
    local species = Bodies.of(s.species).Name:upper()
    local mutated = s.finish ~= "Wild" and s.finish:upper() .. " " .. species or species
    local accent = s.finish == "Wild" and s.color or Color3.fromHex(L.Finish[s.finish].Color)
    local info = {Tint = tint, Accent = s.color, Rarity = Rarity.marks(s.rarity.Id) .. "  " .. s.rarity.Id:upper(), Name = L.name(s.look):upper() .. " " .. species, Facts = {}}
    local function known(trait, title)
        if view[trait] then table.insert(info.Facts, {title, (Discovery.describe(view, trait):gsub(" • .*", ""))}) end
    end
    -- The numbers of the attack zones: with genetics, copies and research.
    local function stats(stage)
        local f = Roster.current(stage)
        return {{"Health", tostring(f.HP)}, {"Power", tostring(f.Score)}}
    end
    if kind == "Discovery" then
        -- The rarity stands beside the name already.
        info.Over, info.Name, info.Accent = "NEW EGG", (if view.Element then Discovery.describe(view, "Element"):upper() .. " EGG" else "NEW EGG"), tint
        info.Note = "Ready to hatch"
    elseif kind == "Birth" then
        info.Over, info.Name, info.Accent = "IT HATCHED", mutated, accent
        known("Archetype", "Archetype")
        known("Origin", "Origin")
        if view.Mutation and view.Mutation ~= "None" then known("Mutation", "Mutation") end
        info.Note = "It runs to the charging station"
    elseif kind == "Awakening" then
        info.Over, info.Name, info.Accent = "ADULT", mutated, accent
        info.Facts = stats(3)
        table.insert(info.Facts, {"Size", ("%.1fx since birth"):format(s.height / Bodies.height(Bodies.of(s.species), 2, 0))})
        if view.Potential then table.insert(info.Facts, {"Can reach", Category.label(view.Potential)}) end
        info.Note = s.generation == 1 and "Now it can attack cities" or "Its elements now decide what it becomes"
    else
        info.Over, info.Facts = "EVOLVED", stats(4)
        -- What the new form alone is worth, at the same growth.
        local before = stats(3)
        for i, fact in info.Facts do
            local gain = tonumber(fact[2]) - tonumber(before[i][2])
            if gain > 0 then fact[2] ..= ("  +%d"):format(gain) end
        end
        if view.Class then table.insert(info.Facts, {"Threat class", Category.label(view.Class)}) end
        info.Note = strain.Trait
    end
    return info
end

local finish

-- The recordings a moment needs, and loading them while the player is still busy growing towards it.
local function sounds(stage, strain, film)
    local list = {stage == 4 and strain or KINDS[stage]}
    if stage > 1 and film ~= "Wild" then table.insert(list, film) end
    return list
end
local function rare(id) return Rarity.ById[id or plot:GetAttribute("Rarity")] or Rarity.List[1] end
local function ready()
    local stage = plot:GetAttribute("Stage")
    local strain = L.read(plot:GetAttribute("Look") or "Tide/Wild")
    if mode() == "Off" or not strain or not stage then return end
    Score.prepare(sounds(stage % 4 + 1, strain, rare().Film))
end

-- Hides what does not belong in a film. Returns what puts it back.
local function clearScreen()
    local undo = {}
    local function off(o, key)
        if not o[key] then return end
        o[key] = false
        table.insert(undo, function() if o.Parent then o[key] = true end end)
    end
    for _, o in player.PlayerGui:GetChildren() do
        -- The facility screen switches itself off and on, see Feeding.client.
        if o:IsA("LayerCollector") and o.Name ~= "Research" and o.Name ~= "TouchGui" and not o.Name:find("^Reveal") and not o.Name:find("^Tag") then off(o, "Enabled") end
    end
    local titans = workspace:FindFirstChild("Titans")
    for _, o in titans and titans:GetDescendants() or {} do if o:IsA("BillboardGui") then off(o, "Enabled") end end
    -- The stick only becomes invisible. Switched off, Roblox would let go of a thumb that rests on it, and after
    -- the film the player could not walk until they lifted it. Until then they are anchored.
    local touch = player.PlayerGui:FindFirstChild("TouchGui")
    for _, o in touch and touch:GetDescendants() or {} do
        if o:IsA("GuiObject") or o:IsA("UIStroke") then
            local clear = Instance.new("UIGradient")
            clear.Transparency = NumberSequence.new(1)
            clear.Parent = o
            table.insert(undo, function() clear:Destroy() end)
        end
    end
    for _, kind in {Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Chat, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.EmotesMenu} do
        local ok, on = pcall(Starter.GetCoreGuiEnabled, Starter, kind)
        if ok and on then
            pcall(Starter.SetCoreGuiEnabled, Starter, kind, false)
            table.insert(undo, function() pcall(Starter.SetCoreGuiEnabled, Starter, kind, true) end)
        end
    end
    return function() for _, back in undo do back() end end
end

-- Builds the whole scene, one frame after the change, when every attribute of the new form has arrived.
local function open(r)
    local origin = plot:GetAttribute("Origin")
    local look = r.look or plot:GetAttribute("Look") or "Tide/Wild"
    local strain, coat = L.read(look)
    -- The rarity decides what happens around the Kaiju, a mutation what its body looks like.
    local rarity, species = rare(r.rarity), plot:GetAttribute("Species")
    local root = player.Character.HumanoidRootPart
    local calm = r.calm or Gui.ReducedMotionEnabled
    local level = r.level or island and island.ctx.level or 1
    local xp = plot:GetAttribute("XP") or 0
    r.folder = Instance.new("Folder")
    r.folder.Name = "Reveal"
    r.folder.Parent = workspace
    local height = r.height or heightNow(r.stage)
    local frame = r.stage <= 2 and origin * Layout.Egg or deck(origin, height, r.stage)
    -- The player stands still and looks at the Kaiju.
    r.humanoid = player.Character.Humanoid
    if not r.first then
        r.root, r.anchored = root, root.Anchored
        root.Anchored = true
    end
    local at = frame.Position * v(1, 0, 1) + v(0, root.Position.Y, 0)
    if (at - root.Position).Magnitude > 2 and r.stage > 2 then root.CFrame = CFrame.lookAt(root.Position, at) end
    local foot = root.Position - v(0, root.Size.Y / 2 + (player.Character.Humanoid.HipHeight or 2), 0)

    r.light = Light.new(calm or soft())
    r.draw = Draw(r.folder, ({1, .6, .34})[level])
    local s = {
        plot = plot, origin = origin, frame = frame, height = height, before = r.before or heightNow(math.max(2, r.stage - 1)), look = look, oldLook = r.oldLook or look,
        strain = strain, finish = coat, body = L.Finish[coat].Order, rarity = rarity, order = L.Finish[rarity.Film].Order, species = species, generation = r.generation or MyPlot.value("Generation") or 1, xp = xp,
        color = Looks.energy(look, species), avatar = frame:PointToObjectSpace(foot), motion = calm and .3 or 1, calm = calm, level = level,
        draw = r.draw, light = r.light, lamps = Light.lamps(MyPlot.folder(plot, "Modules"), frame.Position), island = island, folder = r.folder,
        face = r.face or 0,
    }
    s.actor = function(stage, tall, dress) return Actor.new(r.folder, stage, tall, dress, species) end
    r.s = s
    -- Before the sequence is built: that one keeps its own things in s, also under the name body.
    r.brief = r.short == nil and brief(r.kind, s) or r.short == true
    r.seq = sequences[r.kind](s)
    local world = workspace:FindFirstChild("Facilities")
    r.rig = Camera.new(frame, r.seq.shots, {world and world:FindFirstChild(plot.Name)}, calm, r.seq.lens)
    r.draw.near = r.seq.near or r.draw.near
    r.back = r.seq.back or RETURN
    r.score = Score.new(r.seq.cues, table.unpack(sounds(r.stage, strain, rarity.Film)))
    -- The Titan Log has the settings. Before the first Titan it is closed, so then the film offers them itself.
    r.card = Card.new(function() finish("skip") end, r.s.generation == 1 and not soft() and not calm and function()
        r.light.gentle()
        plot.Interaction:FireServer("Film", false, "Film", true)
    end or nil)
    if not r.seq.silent then r.card.fill(card(s, r.kind)) end
    if not r.first then
        r.undo = clearScreen()
        r.inputs = shared.Inputs.Facility
        r.inputs.Enabled = false
    end
    local context = Instance.new("InputContext")
    context.Name = "Reveal"
    context.Priority = 2000
    local action = Instance.new("InputAction")
    action.Name, action.Type = "Skip", Enum.InputActionType.Bool
    for _, key in {Enum.KeyCode.X, Enum.KeyCode.ButtonB} do
        local binding = Instance.new("InputBinding")
        binding.KeyCode = key
        binding.Parent = action
    end
    action.Parent = context
    context.Parent = r.folder
    -- Pressed only fires for a new press: a button that was already down does nothing.
    action.Pressed:Connect(function() if os.clock() - r.born > .35 then finish("skip") end end)
    r.camera = workspace.CurrentCamera
    r.fov = r.camera.FieldOfView
    r.view = r.camera.CFrame
    r.camera.CameraType = Enum.CameraType.Scriptable
    Now.Cover = true
end

local function step(r, dt)
    if not r.seq then
        r.wait += 1
        if r.wait < 2 then return end
        open(r)
    end
    -- A new player who wants to walk may walk.
    if r.first and r.humanoid.MoveDirection.Magnitude > .1 then finish("walk") return end
    local seq = r.seq
    local from, leap = r.t, false
    if Reveal.Freeze then r.t = Reveal.Freeze else r.t += math.min(dt, .1) * Reveal.Rate end
    if r.brief and not Reveal.Freeze then
        for _, cut in seq.cuts or {} do
            if from < cut[2] and r.t >= cut[1] and r.t < cut[2] then
                from, r.t = cut[2] - .001, cut[2] + (r.t - cut[1])
                leap = true
            end
        end
    end
    local t = r.t
    r.score.step(from, t, leap)
    r.rig.prepare()
    r.draw.eye = r.eye
    r.draw.start()
    r.light.start()
    local back = Ease.ramp(t, seq.length, seq.length + r.back)
    r.draw.veil = back
    seq.step(math.min(t, seq.length), dt)
    if back > 0 then
        local stage = r.stage
        local height = heightNow(stage)
        if seq.land then seq.land(back, height, if stage > 2 then deck(r.s.origin, height, stage) else r.s.frame, t) end
        r.light.release(back)
    end
    r.light.apply()
    r.parts = r.draw.stop()
    Now.Hush = if seq.hush then seq.hush(t) else .3
    local shown = if seq.silent or not seq.T.Card then 0 else Ease.window(t, seq.T.Card, seq.T.Card + .3, seq.length + r.back - .2, seq.length + r.back)
    r.card.step(Ease.window(t, 0, .4, seq.length - .1, seq.length + .5), shown, t > .3 and back <= 0)
    if t >= seq.length + r.back and not Reveal.Freeze then finish("end") end
end

-- The normal view of the player at this moment, so the film can hand over without a jump.
local function normal(r)
    if r.stage > 2 and Now.feedView then return Now.feedView(r.view, heightNow(r.stage)) end
    return r.view
end
-- Hides the own avatar: 1 is gone, 0 gives it back the transparency it had.
local function veil(r, much)
    if much > 0 and not r.hidden then
        r.hidden = {}
        for _, part in player.Character:GetDescendants() do
            if part:IsA("BasePart") or part:IsA("Decal") then r.hidden[part] = part.LocalTransparencyModifier end
        end
    end
    for part, old in r.hidden or {} do part.LocalTransparencyModifier = math.max(old, much) end
    if much <= 0 then r.hidden = nil end
end
local function film()
    local r = active
    if not r or not r.seq or r.done then return end
    local camera = workspace.CurrentCamera
    if not r.seen then
        -- Before this frame Roblox put its own view back, without the feeding view on top of it.
        r.seen, r.view = true, camera.CFrame
    end
    if camera.CameraType ~= Enum.CameraType.Scriptable then camera.CameraType = Enum.CameraType.Scriptable end
    local at, fov = r.rig.look(math.min(r.t, r.seq.length))
    local k = Ease.ramp(r.t, r.seq.length, r.seq.length + r.back)
    if k > 0 then at, fov = Camera.blend(at, normal(r), k), Ease.mix(fov, r.fov, k) end
    camera.CFrame, camera.FieldOfView = at, fov
    camera.Focus = at * CFrame.new(0, 0, -30)
    r.eye = at.Position
    -- The player is not in their own film, except where a shot measures the Kaiju by them. The way back can start
    -- inside their jacket, so there they only appear once the camera has some distance.
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if root then
        local near = 1 - Ease.ramp((root.Position - at.Position).Magnitude, 6.5, 9.5)
        veil(r, math.max(near, r.rig.player() and 0 or 1 - Ease.ramp(k, .3, .8)))
    end
end

-- The only way out of a reveal, safe to call twice. reason: end, skip, next, death, attack, owner, error, late.
finish = function(reason)
    local r = active
    if not r or r.done then return end
    r.done = true
    active = nil
    local function try(f) local ok, message = pcall(f) if not ok then warn("Reveal cleanup: " .. message) end end
    try(function() if r.rig then r.rig.restore() end end)
    try(function() veil(r, 0) end)
    try(function() if r.s then r.s.lamps.out(0) end end)
    try(function() if r.light then r.light.restore() end end)
    try(function() if r.inputs then r.inputs.Enabled = true end end)
    try(function() if r.undo then r.undo() end end)
    -- During an attack the server holds the character still.
    local attack = player:GetAttribute("Deployed") or reason == "attack"
    try(function() if r.root and r.root.Parent and not attack then r.root.Anchored = r.anchored end end)
    try(function()
        local camera = r.camera
        if not camera then return end
        camera.FieldOfView = r.fov
        camera.CFrame = r.view
        camera.CameraType = Enum.CameraType.Custom
        if r.stage > 2 and Now.feedView and not attack then Now.feedView(r.view, heightNow(r.stage), true) end
    end)
    try(function() if r.score then r.score.stop(reason == "end" and 2.4 or .3) end end)
    try(function() if r.card then r.card.destroy(reason ~= "end" and .3 or nil) end end)
    try(function() if r.folder then r.folder:Destroy() end end)
    -- The live Kaiju breathes on from the moment at which the film stopped.
    Now.Plot, Now.Cover, Now.Hush, Now.Age = nil, false, 1, math.max(1, r.t)
    Reveal.Last = {kind = r.kind, reason = reason, t = r.t, real = os.clock() - r.born}
    -- Cut off before the card could be read: then the game says it in words.
    local unread = not r.first and (not r.seq or r.t < (r.seq.T.Card or 0) + 1)
    if unread and reason ~= "owner" and Now.missed then try(function() Now.missed(r.stage) end) end
    ready()
end

local function begin(stage, options)
    finish("next")
    local character = player.Character
    local humanoid = character and character:FindFirstChild("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if mode() == "Off" or not humanoid or humanoid.Health <= 0 or not root or player:GetAttribute("Deployed") then return end
    if (root.Position - plot:GetAttribute("Origin").Position).Magnitude > 220 then return end
    active = {kind = KINDS[stage], stage = stage, t = 0, wait = 0, born = os.clock()}
    for key, value in options or {} do active[key] = value end
    Now.Plot, Now.Cover = plot, false
end

local function hold(state)
    if state ~= plot then return false end
    local stage = plot:GetAttribute("Stage")
    if stage ~= last then
        local before = last
        last = stage
        -- One step up, or a new egg after a Titan. Anything else is a save being loaded.
        if before and stage and (stage == before + 1 or stage == 1 and before == 4) then begin(stage) else finish("next") end
    end
    return active ~= nil
end

-- Shows a reveal without the change behind it. Only for tests: nothing in the game calls it.
function Reveal.play(stage, options) begin(stage, options) end
function Reveal.stop() finish("skip") end
function Reveal.now() return active end
Reveal.film = film

function Reveal.start(state, handle)
    plot, island = state, handle
    last = plot:GetAttribute("Stage")
    Now.hold = hold
    Now.leave = function() finish("attack") end
    Now.first = function() if not active then begin(1, {first = true, generation = 1, short = false}) end end
    Run.PreSimulation:Connect(function(dt)
        local r = active
        if not r then return end
        debug.profilebegin("Reveal")
        local ok, message = xpcall(step, function(m) return m .. "\n" .. debug.traceback() end, r, dt)
        debug.profileend()
        if not ok then
            warn("Reveal stopped: " .. message)
            finish("error")
        elseif os.clock() - r.born > LIMIT and not Reveal.Freeze then finish("late") end
    end)
    Run:BindToRenderStep("Reveal", Enum.RenderPriority.Camera.Value + 10, film)
    player:GetAttributeChangedSignal("Deployed"):Connect(function() if player:GetAttribute("Deployed") then finish("attack") end end)
    plot:GetAttributeChangedSignal("OwnerId"):Connect(function() if plot:GetAttribute("OwnerId") ~= player.UserId then finish("owner") end end)
    local function alive(character)
        local humanoid = character:WaitForChild("Humanoid", 10)
        if humanoid then humanoid.Died:Connect(function() finish("death") end) end
    end
    player.CharacterAdded:Connect(alive)
    player.CharacterRemoving:Connect(function() finish("death") end)
    if player.Character then task.spawn(alive, player.Character) end
    -- What it eats can still change its strain, and with it the sound of its last moment.
    plot:GetAttributeChangedSignal("Look"):Connect(function() if not active then ready() end end)
    task.delay(4, function() if not active then ready() end end)
end

return Reveal
