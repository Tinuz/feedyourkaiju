-- What a long-time player's island shows besides the Kaiju at home, for everybody on the server:
-- the Titan that stands guard in the lagoon, and the Harvest Drone over the field.
-- Drawn from the public state of a plot; both belong to one stay and go when the owner leaves.
local Run = game:GetService("RunService")
local Players = game:GetService("Players")
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local L = require(shared:WaitForChild("Lineage"))
local Layout = require(shared:WaitForChild("Layout"))
local Art = require(shared:WaitForChild("ArtTokens")).Color
local food = require(shared:WaitForChild("Biomass"))
local Bodies = require(script.Parent.Bodies)
local Rarity = require(shared:WaitForChild("Kaiju"):WaitForChild("RarityConfig"))
local smooth = Bodies.of().Motion.smooth
local KaijuFX = require(script.Parent.KaijuFX)
local Looks = require(script.Parent.Looks)
local World = require(script.Parent.Island.World)
local states = require(script.Parent.MyPlot).states
local v, cf = Vector3.new, CFrame.new
local Titans = {}

local folder = Instance.new("Folder")
folder.Name = "Titans"
folder.Parent = workspace
-- Like the Kaiju at home: nothing is drawn or animated further off, and far away it moves less often.
local VIEW, SMALL = 700, 260
local SPOT, DEEP, RISE = Layout.Guard, 38, 2.6
-- Where the hind legs of Voltide break the surface, seen from the Titan. Two thin rings of foam widen around each of them.
local LEGS, THIN, WIDE, SPREAD = {v(5.6, 0, .8), v(-5.6, 0, .8)}, 4.3, 7.6, 4.4
-- Its front paws shift with every breath, so their rings go along: where a paw is, seen from its joint at size 1.
local PAWS, PAW = {ClawL = v(1.96, 0, 7.3), ClawR = v(-1.96, 0, 7.3)}, {2.6, 5.4}
-- Thin legs, such as the six of an insect, make small rings: one each.
local NARROW = {Thin = .9, Wide = 3.4}
-- The places on the legs of this body where the water stands, at size 1.
local function legs(body)
    if not body.Legs then return LEGS, 2, THIN, WIDE end
    local spec, list = body.Stages[4], {}
    for _, leg in body.Legs[spec.Model].Legs do
        local knee, foot = v(table.unpack(leg[1])) * spec.Max, v(table.unpack(leg[2])) * spec.Max
        local at = foot:Lerp(knee, math.clamp((Layout.Water.Lagoon - SPOT.Position.Y) / knee.Y, 0, 1))
        table.insert(list, v(at.X, 0, at.Z))
    end
    local ring = body.Ring or {NARROW.Thin, NARROW.Wide}
    return list, 1, ring[1], ring[2]
end

-- text: the public Guard value of the plot, see Lineage.guard.
local function guard(plot, text, arriving)
    local origin = plot:GetAttribute("Origin")
    local info = L.guard(text)
    local look, size = info.Look, info.Size
    local body = Bodies.of(info.Species)
    local motion, spec = body.Motion, body.Stages[4]
    local actor = body.Models[spec.Model]:Clone()
    actor.Name = "Guardian"
    actor:ScaleTo(spec.Max * size)
    -- A smaller Titan stands higher, so the water always comes to the same place on its legs.
    local lift = (Layout.Water.Lagoon - SPOT.Position.Y) * (1 - size)
    Looks.apply(actor, look)
    local motors = {}
    for _, p in actor.Rig:GetChildren() do motors[p.Name] = p:FindFirstChild("Motor") end
    local board = Instance.new("BillboardGui")
    board.Size = UDim2.fromOffset(240, 44)
    board.StudsOffsetWorldSpace = v(0, spec.Height * body.Label * size, 0)
    board.MaxDistance = 230
    board.Adornee = actor.Rig:FindFirstChild("Chest")
    board.Parent = actor
    local label = Instance.new("TextLabel")
    -- The same dark plate as the signs of the base: a rarity's colour alone does not stand out against the sky.
    label.BackgroundColor3 = Art.Ink
    label.BorderSizePixel = 0
    label.AnchorPoint, label.Position = Vector2.new(.5, .5), UDim2.fromScale(.5, .5)
    label.Size, label.AutomaticSize = UDim2.fromOffset(0, 30), Enum.AutomaticSize.X
    label.Font = Enum.Font.GothamBold
    label.TextSize = 17
    local corner, pad = Instance.new("UICorner"), Instance.new("UIPadding")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = label
    pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 11), UDim.new(0, 11)
    pad.Parent = label
    label.Text = Rarity.marks(info.Rarity) .. " " .. L.title(look, info.Species) .. " Titan"
    label.TextColor3 = Rarity.ink(info.Rarity)
    label.Parent = board
    local rings = {}
    local feet, count, thin, wide = legs(body)
    for i, leg in feet do
        for n = 1, count do
            local part, foot = World.mesh(actor, "Ripple", 1)
            local at = (SPOT * cf(leg * size)).Position * v(1, 0, 1) + v(0, Layout.Water.Lagoon + .08, 0)
            table.insert(rings, {part = part, size = part.Size, at = origin * cf(at) * CFrame.Angles(0, i * 2 + n, 0) * foot, phase = n / 2 + i * .2, thin = thin, wide = wide})
        end
    end
    if not body.Legs then
        for name, reach in PAWS do
            for n = 1, 2 do
                local part, foot = World.mesh(actor, "Ripple", 1)
                table.insert(rings, {part = part, size = part.Size, joint = actor.Rig[name], reach = reach * spec.Max * size, turn = CFrame.Angles(0, n + reach.X, 0) * foot,
                    phase = n / 2 + reach.X * .1, thin = PAW[1], wide = PAW[2]})
            end
        end
    end
    local begun, offset, skipped = os.clock(), math.random() * 6, 0
    local view = {text = text}
    function view.step()
        local owner = Players:GetPlayerByUserId(plot:GetAttribute("OwnerId") or 0)
        local far = (workspace.CurrentCamera.CFrame.Position - origin.Position).Magnitude
        if not owner or far > VIEW or owner:GetAttribute("Deployed") and owner:GetAttribute("Fighter") == "Guard" then
            actor.Parent = nil
            return
        end
        if actor.Parent ~= folder then actor.Parent = folder end
        skipped += 1
        if skipped < (far > SMALL and 6 or 2) then return end
        skipped = 0
        local t = os.clock() - begun
        local up = arriving and smooth(t / RISE) or 1
        actor:PivotTo(origin * SPOT * cf(0, lift - DEEP * (1 - up) + .25 * math.sin(t * .8), 0))
        Bodies.apply(motors, motion.pose(4, t + offset, 0, arriving and t < RISE + 1.4 and smooth((t - RISE + .9) / .6) * (1 - smooth((t - RISE - .7) / .7)) or 0), spec.Max * size)
        for _, ring in rings do
            local u = (t / SPREAD + ring.phase) % 1
            local r = (ring.thin + (ring.wide - ring.thin) * u) * size
            ring.part.Size = v(ring.size.X * r, ring.size.Y, ring.size.Z * r)
            if ring.joint then
                local p = ring.joint.CFrame * ring.reach
                ring.at = cf(p.X, origin.Y + Layout.Water.Lagoon + .08, p.Z) * ring.turn
            end
            ring.part.CFrame = ring.at
            ring.part.Transparency = if far > SMALL then 1 else 1 - .9 * (1 - u) * up
        end
    end
    function view.destroy() actor:Destroy() end
    if arriving then
        local at = (origin * SPOT).Position * v(1, 0, 1) + v(0, Layout.Water.Lagoon + .6, 0)
        for i = 0, 3 do task.delay(i * .5, KaijuFX.shockwave, folder, at, 22 + i * 5, Color3.fromHex("D9FAF1")) end
    end
    return view
end

-- One flight: from its place above the path to a ripe plant, and on to the hopper of the processor.
local HOVER, OUT, BACK = v(-70, 13, .4), .6, 1.25
local function drone(plot)
    local origin = plot:GetAttribute("Origin")
    local part, foot = World.mesh(folder, "Drone", .8)
    local at, from, target, cargo, began = HOVER, HOVER, nil, nil, 0
    local view = {}
    local function drop() if cargo then cargo:Destroy() cargo = nil end end
    function view.fetch(kind, position)
        drop()
        from, target, began = at, origin:PointToObjectSpace(position), os.clock()
        cargo = food(kind)
        cargo:ScaleTo(.62)
        cargo:PivotTo(cf(position))
        cargo.Parent = folder
    end
    function view.step(dt)
        local far = (workspace.CurrentCamera.CFrame.Position - origin.Position).Magnitude > 320
        part.Parent = if far then nil else folder
        if far then drop() return end
        local t = os.clock()
        local goal = HOVER + v(math.sin(t * .7) * 3, math.sin(t * 1.9) * .5, math.cos(t * .5) * 1.6)
        local last = at
        if target then
            local u = t - began
            local over = target + v(0, 4.4, 0)
            if u < OUT then at = from:Lerp(over, smooth(u / OUT))
            elseif u < OUT + BACK then
                local k = smooth((u - OUT) / BACK)
                at = over:Lerp(Layout.Hopper + v(0, 7, 0), k) + v(0, math.sin(k * math.pi) * 3, 0)
                if cargo then cargo:PivotTo(origin * cf(at - v(0, 2.6, 0))) end
            else target = nil drop() end
        else at = at:Lerp(goal, 1 - math.exp(-1.6 * dt)) end
        local way = (at - last) / math.max(dt, .001)
        part.CFrame = origin * cf(at) * CFrame.Angles(math.clamp(way.Z * .02, -.35, .35), 0, math.clamp(-way.X * .02, -.35, .35)) * foot
    end
    function view.destroy() drop() part:Destroy() end
    return view
end

local shown = {}
local function watch(plot)
    if shown[plot] then return end
    local entry = {id = 0}
    shown[plot] = entry
    local function clear()
        for _, key in {"guard", "drone"} do
            if entry[key] then entry[key].destroy() entry[key] = nil end
        end
    end
    local function follow()
        local id = if (plot:GetAttribute("OwnerId") or 0) ~= 0 then plot:GetAttribute("Occupancy") else 0
        if id ~= entry.id then clear() end
        local text = plot:GetAttribute("Guard")
        local stay = id == entry.id
        entry.id = id
        if id == 0 or not L.guard(text) then return end
        if entry.guard and entry.guard.text == text then return end
        if entry.guard then entry.guard.destroy() end
        entry.guard = guard(plot, text, stay)
    end
    for _, key in {"OwnerId", "Occupancy", "Guard"} do plot:GetAttributeChangedSignal(key):Connect(follow) end
    plot:WaitForChild("Interaction").OnClientEvent:Connect(function(event, kind, position)
        if event ~= "Harvest" or entry.id == 0 then return end
        entry.drone = entry.drone or drone(plot)
        entry.drone.fetch(kind, position)
    end)
    follow()
end

function Titans.start()
    states.ChildAdded:Connect(watch)
    for _, state in states:GetChildren() do task.spawn(watch, state) end
    Run.PreSimulation:Connect(function(dt)
        for _, entry in shown do
            if entry.guard then entry.guard.step() end
            if entry.drone then entry.drone.step(dt) end
        end
    end)
end

return Titans
