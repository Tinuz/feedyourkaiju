-- One wind over the whole map. Gusts travel along: you see the corn bend first, then the trees behind it, then the flags
-- on the square. A roar or a slam sends its own gust outwards. Only what stands near the camera is moved.
local Wind = {}
Wind.__index = Wind

local sin, cos, sqrt, max, min, exp = math.sin, math.cos, math.sqrt, math.max, math.min, math.exp
local new, turn = CFrame.new, CFrame.fromAxisAngle
local rng = Random.new()
local PARK = new(0, -500, 0)
local NEAR, MOST = 165, 300
local BREEZE = 1 -- strength of the everyday wind, a soft breeze. A roar or a slam comes on top of it.

-- Pattern, how far it bends (radians at full wind), how fast it shivers.
local BEND = {
    {"^Palm", .075, 1.9}, {"^TreeBig", .03, 1.2}, {"^Tree", .045, 1.7}, {"^AppleTree", .05, 1.8}, {"^Cypress", .06, 1.5}, {"^Grove", .012, 1.1}, {"^Corn", .16, 2.6}, {"^Wheat", .2, 3},
    {"^Sunflowers", .13, 2.2}, {"^Bush", .06, 2.4}, {"^Hedge", .02, 2}, {"^Flowers", .15, 3.1}, {"^Tuft", .24, 3.6}, {"^Fern", .13, 2.6}, {"^Agave", .07, 2.8}, {"^Bougain", .05, 2.2}, {"^VegRows", .08, 3},
    {"Parasol", .045, 2.3}, {"^Washing", .1, 2.9}, {"^TaxiSign", .012, 4}, {"^MedianBed", .03, 2.6},
}

local function footOf(p: BasePart): Vector3
    return p.Position - Vector3.yAxis * p.Size.Y / 2
end

function Wind.new(stage)
    local self = setmetatable({Stage = stage, List = {}, Of = {}, Active = {}, Waves = {}, Flags = {}, Strings = {}, Banners = {}, Kites = {}, Torn = {}, Drift = {}, Time = rng:NextNumber(0, 60), Since = 9, Tick = 0, Now = .4, Lines = {}}, Wind)
    local a = stage.Data.Wind or .7
    self.DX, self.DZ = cos(a), sin(a)
    for _, thing in stage.World.Props:GetChildren() do
        for _, b in BEND do
            if not thing.Name:find(b[1]) then continue end
            local crown = thing:FindFirstChild("Crown")
            local entry
            if crown then
                local trunk = thing.Trunk
                local foot = thing:GetPivot().Position
                entry = {Parts = {trunk, crown}, Frames = {trunk.CFrame, crown.CFrame}, Foot = foot, Top = Vector3.new(crown.Position.X, crown.Position.Y - crown.Size.Y * .42, crown.Position.Z), Bend = b[2] * .55, Crown = b[2] * 2.8}
            elseif thing:IsA("BasePart") then
                entry = {Parts = {thing}, Frames = {thing.CFrame}, Foot = footOf(thing), Bend = b[2]}
            end
            if entry then
                entry.Fast, entry.Seed = b[3], rng:NextNumber(0, 6.28)
                entry.Object = thing
                table.insert(self.List, entry)
                self.Of[thing] = entry
            end
            break
        end
    end
    local folder = Instance.new("Folder")
    folder.Name = "Wind"
    self.Folder = folder
    self:Dress()
    self:Hang()
    self:Stream()
    self:Fly()
    self:Scatter()
    self:Steam()
    -- White strokes that show where a gust runs.
    for i = 1, 5 do
        local p = Instance.new("Part")
        p.Name = "Stroke"
        p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size, p.CFrame = true, false, false, false, 1, Vector3.one * .2, PARK
        local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
        a0.Position, a1.Position = Vector3.new(0, .1, 0), Vector3.new(0, -.1, 0)
        a0.Parent, a1.Parent = p, p
        local t = Instance.new("Trail")
        t.Attachment0, t.Attachment1, t.FaceCamera = a0, a1, true
        t.Color = ColorSequence.new(stage.Tokens.Color.Paper)
        t.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.25, .55), NumberSequenceKeypoint.new(1, 1)})
        t.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, .3), NumberSequenceKeypoint.new(.4, 1), NumberSequenceKeypoint.new(1, 0)})
        t.Lifetime, t.LightInfluence, t.Enabled = .5, 0, false
        t.Parent = p
        p.Parent = folder
        self.Lines[i] = {Part = p, Trail = t, Left = 0, Wait = rng:NextNumber(0, 4)}
    end
    folder.Parent = stage.Folder
    return self
end

local function cloth(size: Vector3, color: Color3, parent: Instance): BasePart
    local p = Instance.new("Part")
    p.Name = "Cloth"
    p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
    p.Material, p.Size, p.Color = Enum.Material.SmoothPlastic, size, color
    p.Parent = parent
    return p
end

-- Flags round the square and strings of pennants over the street. Both show the wind better than any tree.
function Wind:Dress()
    local stage = self.Stage
    local C, ground, data, o = stage.Tokens.Color, stage.Ground, stage.Data, stage.Origin.Position
    local colors = stage.FlagColors
    local pole = stage.Cast.Pieces.FlagPole
    local offset = pole:GetAttribute("Offset") :: CFrame
    local function clear(x: number, z: number, r: number): boolean
        if not (ground:Free(x, z) and ground:Free(x + r, z) and ground:Free(x - r, z) and ground:Free(x, z + r) and ground:Free(x, z - r)) then return false end
        for _, route in data.Routes do
            local pts = route.Points
            for i = 1, #pts, 2 do if (pts[i] + o.X - x) ^ 2 + (pts[i + 1] + o.Z - z) ^ 2 < 8.5 ^ 2 then return false end end
        end
        for _, prop in stage.World.Props:GetChildren() do
            local p = if prop:IsA("Model") then prop:GetPivot().Position else (prop :: BasePart).Position
            if (p.X - x) ^ 2 + (p.Z - z) ^ 2 < 3.2 ^ 2 then return false end
        end
        return true
    end
    local function flag(x: number, z: number, n: number)
        local model = Instance.new("Model")
        model.Name = "FlagPole"
        local y = stage:Step0(x, z)
        local stick = pole:Clone()
        stick.CFrame = new(x, y, z) * offset
        stick.Parent = model
        local f = {Object = model, X = x, Y = y + 6.1, Z = z, Seed = rng:NextNumber(0, 6), Parts = {}}
        for i = 1, 6 do f.Parts[i] = cloth(Vector3.new(.06, 1.7 - i * .05, .56), colors[(n + (if i < 3 then 0 elseif i < 5 then 1 else 2)) % #colors + 1], model); f.Parts[i].CFrame = new(x, y + 6, z + .3 + .54 * (i - 1)) end
        model.WorldPivot = new(x, y, z)
        model.Parent = stage.World.Props
        table.insert(self.Flags, f)
        self.Of[model] = f
    end
    local s, made = data.Square, 0
    for i = 0, 15 do
        local a = i * 2.4
        local r = (s[3] or 40) * (.45 + .5 * (i % 3) / 2)
        local x, z = o.X + s[1] + cos(a) * r, o.Z + s[2] + sin(a) * r
        if made < 6 and clear(x, z, 1.5) then made += 1; flag(x, z, made) end
    end
    -- Pennants between two lamps across the street.
    local lamps, used = {}, {}
    for _, prop in stage.World.Props:GetChildren() do if prop.Name == "Lamp" or prop.Name == "LampTall" then table.insert(lamps, prop) end end
    if not stage.Pennants then return end
    -- Always the same strings, whatever order the lamps come in, and none in the face of someone who arrives.
    table.sort(lamps, function(p, q) return if p.Position.Z == q.Position.Z then p.Position.X < q.Position.X else p.Position.Z > q.Position.Z end)
    local start = Vector3.new(o.X + data.Spawn[1], 0, o.Z + data.Spawn[2])
    for _, a in lamps do
        for _, b in lamps do
            if a == b or used[a] or used[b] or #self.Strings >= stage.Pennants then continue end
            local d = (a.Position - b.Position) * Vector3.new(1, 0, 1)
            if d.Magnitude < 17 or d.Magnitude > (stage.Set.Long or 33) then continue end
            local mid = (a.Position + b.Position) / 2
            if (mid * Vector3.new(1, 0, 1) - start).Magnitude < 16 then continue end
            local onto, close = nil, 30
            local pts = data.Routes[1].Points
            for i = 1, #pts - 2, 2 do
                local q = (Vector3.new(pts[i] + o.X, 0, pts[i + 1] + o.Z) - mid * Vector3.new(1, 0, 1)).Magnitude
                if q < close then close, onto = q, Vector3.new(pts[i + 2] - pts[i], 0, pts[i + 3] - pts[i + 1]).Unit end
            end
            if not onto or close > 6 or math.abs(onto:Dot(d.Unit)) > (if stage.Set.Long then .65 else .3) then continue end
            local near = false
            for _, st in self.Strings do if (st.Middle - mid).Magnitude < 26 then near = true end end
            if near then continue end
            used[a], used[b] = true, true
            local top = min(a.Size.Y, 6.4) * .96
            local pa, pb = footOf(a) + Vector3.yAxis * top, footOf(b) + Vector3.yAxis * top
            local st = {A = pa, B = pb, Middle = mid, Flags = {}, Cord = {}, Lamps = {a, b}, Seed = rng:NextNumber(0, 6)}
            local count = math.floor((pa - pb).Magnitude / 1.5)
            for i = 1, count do
                st.Flags[i] = cloth(Vector3.new(.7, .95, .05), colors[i % #colors + 1], self.Folder)
                st.Cord[i] = cloth(Vector3.new(.05, .05, 1), C.Hull, self.Folder)
            end
            table.insert(self.Strings, st)
        end
    end
end

-- Banners on the lamps along the main street: four strips under an arm that points at the road.
function Wind:Hang()
    local stage = self.Stage
    local want = stage.Set.Banners or 0
    if want == 0 then return end
    -- Banners of light in the metropolis, and larger: its boulevard is three times as wide.
    local C, neon = stage.Tokens.Color, stage.Bands ~= nil
    local s = if neon then 2 else 1
    local found = {}
    local o, pts = stage.Origin.Position, stage.Data.Routes[1].Points
    for _, prop in stage.World.Props:GetChildren() do
        if prop.Name ~= "Lamp" and prop.Name ~= "LampTall" and prop.Name ~= "NovaMast" then continue end
        local p = if prop:IsA("Model") then prop:GetPivot().Position else footOf(prop)
        local close, along = math.huge, 0
        for i = 1, #pts, 2 do
            local d = (pts[i] + o.X - p.X) ^ 2 + (pts[i + 1] + o.Z - p.Z) ^ 2
            if d < close then close, along = d, i end
        end
        if close < 50 ^ 2 then table.insert(found, {Object = prop, At = p, Along = along}) end
    end
    table.sort(found, function(a, b) return a.Along < b.Along end)
    for n, f in found do
        if n > want then break end
        local dx, dz, ox, oz = stage:Street(f.At.X, f.At.Z)
        local top = Vector3.new(f.At.X, stage:Step0(f.At.X, f.At.Z) + (if neon then 6.4 else 5), f.At.Z)
        local out = Vector3.new(ox, 0, oz)
        out = (out - Vector3.new(dx, 0, dz) * out:Dot(Vector3.new(dx, 0, dz))).Unit
        local b = {Object = f.Object, Frame = CFrame.fromMatrix(top + out * (.24 + .58 * s), out, Vector3.yAxis), Parts = {}, Drop = .3 * s, Seed = rng:NextNumber(0, 6)}
        local color = stage.FlagColors[n % #stage.FlagColors + 1]
        local stripe = if color == C.Paper then stage.FlagColors[1] else C.Paper
        for i = 1, 4 do
            local p = cloth(Vector3.new(1.15, .62, .05 / s) * s, if i == 3 then stripe else color, self.Folder)
            if neon then p.Material, p.Transparency = Enum.Material.Neon, .45 end
            b.Parts[i] = p
        end
        local arm = cloth(Vector3.new(.35 + 1.15 * s, .09 * s, .09 * s), C.Hull, self.Folder)
        arm.CFrame = b.Frame * new(-.12, 0, 0)
        b.Arm = arm
        table.insert(self.Banners, b)
    end
end

-- Long ribbons of light on the masts of the metropolis. They lie on the wind like a flag, only ten studs long.
function Wind:Stream()
    local stage = self.Stage
    local want = stage.Set.Ribbons or 0
    if want == 0 then return end
    for n, m in self:Beside({"^NovaMast"}, 75) do
        if n > want then break end
        local top = m.Top
        local f = {Object = m.Object, X = top.X, Y = top.Y - .3, Z = top.Z, S = 2, Ribbon = true, Seed = rng:NextNumber(0, 6), Parts = {}}
        for i = 1, 9 do
            local p = cloth(Vector3.new(.06, .62 - i * .03, 1.12), stage.FlagColors[(n + i // 4) % #stage.FlagColors + 1], self.Folder)
            p.Material, p.Transparency, p.CFrame = Enum.Material.Neon, .1 + i * .07, new(top)
            f.Parts[i] = p
        end
        table.insert(self.Flags, f)
    end
end

-- Things of one kind along the main street, in the order in which you meet them.
function Wind:Beside(names: {string}, far: number)
    local stage, found = self.Stage, {}
    local o, pts = stage.Origin.Position, stage.Data.Routes[1].Points
    for _, prop in stage.World.Props:GetChildren() do
        local wanted = false
        for _, name in names do if prop.Name:find(name) then wanted = true end end
        if not wanted then continue end
        local box, size
        if prop:IsA("Model") then box, size = prop:GetBoundingBox() else box, size = (prop :: BasePart).CFrame, (prop :: BasePart).Size end
        local p = box.Position
        local close, along = math.huge, 0
        for i = 1, #pts, 2 do
            local d = (pts[i] + o.X - p.X) ^ 2 + (pts[i + 1] + o.Z - p.Z) ^ 2
            if d < close then close, along = d, i end
        end
        if close < far * far then table.insert(found, {Object = prop, Along = along, Top = p + Vector3.yAxis * size.Y * .48}) end
    end
    table.sort(found, function(a, b) return a.Along < b.Along end)
    return found
end

-- Kites, tied to a fence or a railing. In the metropolis they are made of light.
function Wind:Fly()
    local stage = self.Stage
    local set = stage.Set.Kites
    if not set then return end
    local look = RaycastParams.new()
    look.FilterType = Enum.RaycastFilterType.Include
    look.FilterDescendantsInstances = {stage.World.Collision}
    local colors, s = {}, set.Size
    for i, name in set.Colors do colors[i] = stage.Tokens.Color[name] end
    for _, m in self:Beside(set.On, 75) do
        if #self.Kites >= set.Count then break end
        local foot, near = m.Top, false
        for _, k in self.Kites do if (k.Foot - foot).Magnitude < set.Apart then near = true end end
        if near then continue end
        -- Room to swing: nothing may stand where it flies.
        local yaw, free = math.atan2(self.DX, self.DZ), true
        for _, side in {-.35, 0, .35} do
            for _, lift in {.7, 1.05} do
                local d = Vector3.new(sin(yaw + side) * cos(lift), sin(lift), cos(yaw + side) * cos(lift))
                if workspace:Raycast(foot + Vector3.yAxis * .3, d * (set.Long + 4), look) then free = false end
            end
        end
        if not free then continue end
        local n = #self.Kites
        local k = {Foot = foot, Yaw = yaw, Long = set.Long, S = s, Seed = n * 1.9 + rng:NextNumber(0, 1), Tail = {}}
        local function sheet(size: Vector3, i: number): BasePart
            local p = cloth(size * s, colors[(n + i) % #colors + 1], self.Folder)
            if set.Light then p.Material = Enum.Material.Neon end
            p.CFrame = PARK
            return p
        end
        k.Sail, k.Patch = sheet(Vector3.new(2, 2, .06), 0), sheet(Vector3.new(1, 1, .1), 1)
        for i = 1, 7 do k.Tail[i] = sheet(Vector3.new(.42, .24, .05), i) end
        k.Line = cloth(Vector3.new(.05, .05, set.Long), stage.Tokens.Color.Paper, self.Folder)
        k.Line.Transparency, k.Line.CFrame = .35, PARK
        table.insert(self.Kites, k)
    end
end

-- What the wind plays with: leaves, petals, sheets of paper, sparks of light. They lie down when it drops.
function Wind:Scatter()
    local stage = self.Stage
    local C, set = stage.Tokens.Color, stage.Set.Drift
    for i = 1, 18 do
        local kind = set[(i - 1) % #set + 1]
        local p
        if kind[1] == "leaf" then
            p = stage.Cast.Pieces.Leaf:Clone()
            if p:IsA("MeshPart") then p.TextureID = "" end
            p.Size *= kind[3]
            p.CastShadow, p.Color, p.CFrame = false, C[kind[2]], PARK
            p.Parent = self.Folder
        else
            p = cloth(if kind[1] == "paper" then Vector3.new(.4, .02, .54) else Vector3.new(.17, .05, .17), C[kind[2]], self.Folder)
            if kind[1] == "light" then p.Material = Enum.Material.Neon end
            p.CFrame = PARK
        end
        self.Drift[i] = {Part = p, P = Vector3.new(0, -500, 0), V = Vector3.zero, High = rng:NextNumber(.5, 6), Seed = rng:NextNumber(0, 6), Yaw = rng:NextNumber(0, 6), Flat = 0}
    end
end

-- Steam from under the street, in the cities. It shows at a glance which way the wind blows.
function Wind:Steam()
    local stage = self.Stage
    if not stage.Set.Steam then return end
    local C, o, pts = stage.Tokens.Color, stage.Origin.Position, stage.Data.Routes[1].Points
    local anchor = cloth(Vector3.one, C.Paper, self.Folder)
    anchor.Name, anchor.Transparency, anchor.CFrame = "Steam", 1, new(o)
    local run, next, made = 0, 24, 0
    for i = 1, #pts - 3, 2 do
        local a, b = Vector3.new(pts[i], 0, pts[i + 1]), Vector3.new(pts[i + 2], 0, pts[i + 3])
        local d = (b - a).Magnitude
        while run + d > next and made < 7 do
            local dir = (b - a).Unit
            local p = a + dir * (next - run) + Vector3.new(-dir.Z, 0, dir.X) * (if made % 2 == 0 then 6.5 else -7.5) + o * Vector3.new(1, 0, 1)
            next += 46
            made += 1
            local at = Instance.new("Attachment")
            at.WorldPosition = Vector3.new(p.X, stage:Step0(p.X, p.Z) + .1, p.Z)
            at.Parent = anchor
            at.WorldPosition = Vector3.new(p.X, stage:Step0(p.X, p.Z) + .1, p.Z)
            local e = Instance.new("ParticleEmitter")
            e.Texture = "rbxasset://textures/particles/smoke_main.dds"
            e.Color = ColorSequence.new(stage.DustColor:Lerp(C.Paper, .6))
            e.LightEmission, e.LightInfluence = .1, .9
            e.Rate, e.Lifetime, e.Speed, e.SpreadAngle = 3.2, NumberRange.new(2.2, 3.8), NumberRange.new(2.4, 4), Vector2.new(9, 9)
            e.Size = NumberSequence.new(.7, 4.2)
            e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.12, .58), NumberSequenceKeypoint.new(1, 1)})
            e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-35, 35)
            e.Acceleration = Vector3.new(self.DX, 0, self.DZ) * 1.3
            e.Parent = at
        end
        run += d
    end
end

-- The wind at a place: how strong, and which way.
function Wind:At(x: number, z: number): (number, number, number)
    local t = self.Time
    local along, across = x * self.DX + z * self.DZ, x * self.DZ - z * self.DX
    local gust = max(0, sin(along / 58 - t * .38 + sin(across / 70) * .8))
    local g = .15 + .05 * sin(along / 23 - t * .7) + .24 * gust * gust * gust
    g *= BREEZE
    local wx, wz = self.DX * g, self.DZ * g
    for _, w in self.Waves do
        local dx, dz = x - w.X, z - w.Z
        local d = sqrt(dx * dx + dz * dz)
        local front = (d - w.Age * 85) / 16
        if front > -4 and front < 1.5 then
            local k = w.Power * exp(-front * front * .8) * max(0, 1 - d / 190)
            wx += dx / max(d, 1) * k
            wz += dz / max(d, 1) * k
        end
    end
    return sqrt(wx * wx + wz * wz), wx, wz
end

function Wind:Push(): Vector3
    return Vector3.new(self.DX, 0, self.DZ) * (.3 + self.Now * .7)
end

-- A roar, a slam, a falling building.
function Wind:Gust(at: Vector3, power: number)
    table.insert(self.Waves, {X = at.X, Z = at.Z, Age = 0, Power = power})
end

-- Something else moves this thing from now on.
function Wind:Drop(object: Instance)
    local e = self.Of[object]
    if e then e.Off = true end
    for _, st in self.Strings do
        if not st.Off and (st.Lamps[1] == object or st.Lamps[2] == object) then self:Snap(st) end
    end
    for _, f in self.Flags do
        if f.Ribbon and not f.Off and f.Object == object then
            f.Off = true
            for _, p in f.Parts do
                table.insert(self.Torn, {Part = p, P = p.CFrame, V = Vector3.new(rng:NextNumber(-6, 6), rng:NextNumber(6, 16), rng:NextNumber(-6, 6)) + self:Push() * 12, Age = 0})
            end
        end
    end
    for _, b in self.Banners do
        if not b.Off and b.Object == object then
            -- The lamp falls: its banner sails away.
            b.Off = true
            b.Arm.CFrame = PARK
            for _, p in b.Parts do
                table.insert(self.Torn, {Part = p, P = p.CFrame, V = Vector3.new(rng:NextNumber(-6, 6), rng:NextNumber(6, 16), rng:NextNumber(-6, 6)) + self:Push() * 12, Age = 0})
            end
        end
    end
end

-- The string breaks and the pennants blow away.
function Wind:Snap(st)
    st.Off, st.Age = true, 0
    st.P, st.V = {}, {}
    for i, f in st.Flags do
        st.P[i] = f.CFrame
        st.V[i] = Vector3.new(rng:NextNumber(-9, 9), rng:NextNumber(3, 16), rng:NextNumber(-9, 9)) + self:Push() * 10
    end
    for _, c in st.Cord do c.CFrame = PARK end
end

function Wind:Step(dt: number)
    self.Time += dt
    self.Tick += 1
    self.Since += dt
    local stage = self.Stage
    local eye, ahead = stage.Eye, stage.Ahead
    for i = #self.Waves, 1, -1 do
        self.Waves[i].Age += dt
        if self.Waves[i].Age > 2.6 then table.remove(self.Waves, i) end
    end
    local focus = eye + ahead * 45
    if self.Since > .6 then
        self.Since = 0
        table.clear(self.Active)
        for _, e in self.List do
            if e.Off then continue end
            local d = e.Foot - focus
            if d.X * d.X + d.Z * d.Z < NEAR * NEAR and (e.Foot - eye):Dot(ahead) > -10 then table.insert(self.Active, e) end
            if #self.Active >= MOST then break end
        end
    end
    self.Now = self:At(focus.X, focus.Z)
    local t = self.Time
    local parts, frames = {}, {}
    for i, e in self.Active do
        if (i + self.Tick) % 2 == 0 or e.Off then continue end
        local foot = e.Foot
        local g, wx, wz = self:At(foot.X, foot.Z)
        if g < .01 then continue end
        local shiver = sin(t * e.Fast * 1.1 + e.Seed) * (.05 + .24 * g)
        local bend = min(1.9, g) + shiver
        local axis = Vector3.new(wz / g, 0, -wx / g)
        local swing = new(foot) * turn(axis, e.Bend * bend) * new(-foot)
        if e.Top then
            local top = swing * e.Top
            table.insert(parts, e.Parts[1]); table.insert(frames, swing * e.Frames[1])
            local lag = min(1.7, g) + sin(t * e.Fast * .8 + e.Seed + 1) * (.1 + .4 * g)
            table.insert(parts, e.Parts[2])
            table.insert(frames, new(top) * turn(axis, e.Crown * lag) * CFrame.Angles(0, sin(t * e.Fast * .6 + e.Seed) * .012, 0) * new(-top) * swing * e.Frames[2])
        else
            table.insert(parts, e.Parts[1]); table.insert(frames, swing * e.Frames[1])
        end
    end
    for _, f in self.Flags do
        if f.Off or (f.X - eye.X) ^ 2 + (f.Z - eye.Z) ^ 2 > 210 ^ 2 then continue end
        local g, wx, wz = self:At(f.X, f.Z)
        local h = math.atan2(wx, wz)
        local at = new(f.X, f.Y, f.Z) * CFrame.Angles(0, h, 0) * CFrame.Angles(max(0, if f.Ribbon then .5 - g * .5 else 1.05 - g), 0, 0) * new(0, -.1, .08)
        local s = f.S or 1
        f.Beat = (f.Beat or f.Seed) + dt * (1.7 + g * 3.4)
        for i, p in f.Parts do
            at *= CFrame.Angles(0, sin(f.Beat - i * .95) * (.16 + .07 * i) * min(1, .16 + g * .85), 0) * new(0, 0, .28 * s)
            table.insert(parts, p); table.insert(frames, at)
            at *= new(0, 0, .26 * s)
        end
    end
    for _, k in self.Kites do
        if k.Away == 0 or (k.Foot.X - eye.X) ^ 2 + (k.Foot.Z - eye.Z) ^ 2 > 260 ^ 2 then continue end
        local s, yaw, foot = k.S, k.Yaw, k.Foot
        -- At the first siren somebody lets go, and the kite sails off.
        if stage.Alarm and not k.Away then k.Away = 6; k.Gone = Vector3.zero; k.Line.CFrame = PARK end
        if k.Away then
            k.Away = max(0, k.Away - dt)
            k.Gone += (Vector3.new(self.DX, 0, self.DZ) * (6 + (6 - k.Away) * 5) + Vector3.yAxis * 7) * dt
            foot += k.Gone
        end
        local ahead2 = Vector3.new(sin(yaw), 0, cos(yaw)) * k.Long * .6
        local g = self:At(k.Foot.X + ahead2.X, k.Foot.Z + ahead2.Z)
        local lift = .74 + .15 * min(1.6, g) + sin(t * .45 + k.Seed) * .03
        local a = yaw + sin(t * .28 + k.Seed) * .12 + sin(t * .8 + k.Seed * 2) * .025
        local flat = Vector3.new(sin(a), 0, cos(a))
        local p = foot + (flat * cos(lift) + Vector3.yAxis * sin(lift)) * k.Long
        local sail = CFrame.lookAt(p, foot) * CFrame.Angles(.38, 0, sin(t * .9 + k.Seed) * .1 + (if k.Away then (6 - k.Away) * 1.4 else 0))
        if k.Away == 0 then sail, p = PARK, PARK.Position end
        table.insert(parts, k.Sail); table.insert(frames, sail * CFrame.Angles(0, 0, .785))
        table.insert(parts, k.Patch); table.insert(frames, sail * new(0, .35 * s, 0) * CFrame.Angles(0, 0, .785))
        if not k.Away then table.insert(parts, k.Line); table.insert(frames, CFrame.lookAt((foot + p) / 2, p)) end
        local q = sail * Vector3.new(0, -1.45 * s, 0)
        local cross = Vector3.new(flat.Z, 0, -flat.X)
        for i, c in k.Tail do
            local step = (flat * (.35 + .5 * g) - Vector3.yAxis * .75 + cross * sin(t * 1.9 - i * .8 + k.Seed) * (.24 + .3 * g)).Unit * .52 * s
            table.insert(parts, c); table.insert(frames, CFrame.lookAt(q + step / 2, q + step, flat) * CFrame.Angles(0, 1.571, 0))
            q += step
        end
    end
    for _, b in self.Banners do
        local at = b.Frame.Position
        if b.Off or (at.X - eye.X) ^ 2 + (at.Z - eye.Z) ^ 2 > 150 ^ 2 then continue end
        local g, wx, wz = self:At(at.X, at.Z)
        local back = b.Frame.ZVector
        local blow = wx * back.X + wz * back.Z
        local at2 = b.Frame
        b.Beat = (b.Beat or b.Seed) + dt * (1.3 + g * 2.4)
        for i, p in b.Parts do
            -- Every strip hangs on the one above it and follows it a moment later.
            local a = (if i == 1 then -blow * .55 else -blow * .12) + sin(b.Beat - i * .9) * (.018 + .13 * g) * (.6 + i * .25)
            at2 *= CFrame.Angles(a, 0, 0) * new(0, -b.Drop, 0)
            table.insert(parts, p); table.insert(frames, at2)
            at2 *= new(0, -b.Drop * .97, 0)
        end
    end
    for i = #self.Torn, 1, -1 do
        local c = self.Torn[i]
        c.Age += dt
        local a = c.Age * 6 + i
        c.V += (Vector3.new(sin(a) * 4, -6, cos(a) * 4) + self:Push() * 11 - c.V) * min(1, dt * 1.7)
        c.P = if c.Age > 5 then PARK else (c.P + c.V * dt) * CFrame.Angles(dt * 5, dt * 3, 0)
        table.insert(parts, c.Part); table.insert(frames, c.P)
        if c.Age > 5 then table.remove(self.Torn, i) end
    end
    -- Loose leaves and paper run along the street with the gusts.
    local high = eye.Y - stage.Origin.Y
    local middle, wide = eye + ahead * (if high > 30 then high * 1.05 else 20), if high > 30 then 44 else 27
    for i, d in self.Drift do
        if i > 7 and not stage.Attack then continue end
        local dx, dz = d.P.X - middle.X, d.P.Z - middle.Z
        if dx * dx + dz * dz > wide * wide * 1.5 or d.P.Y < stage.Origin.Y - 20 then
            local x, z = middle.X + rng:NextNumber(-1, 1) * wide - self.DX * wide * .4, middle.Z + rng:NextNumber(-1, 1) * wide - self.DZ * wide * .4
            local floor = stage.Ground:Free(x, z) and stage.Ground:Height(x, z)
            if not floor then continue end
            d.P, d.V, d.Flat = Vector3.new(x, floor + rng:NextNumber(0, d.High), z), Vector3.zero, 0
        end
        local g, wx, wz = self:At(d.P.X, d.P.Z)
        local floor = stage.Ground:Height(d.P.X, d.P.Z) or stage.Origin.Y - 2
        local up = d.P.Y - floor
        local lift = if g > .31 then (floor + d.High * min(1.3, g) - d.P.Y) * 1.6 + 2 else -2.2
        local a = t * 1.7 + d.Seed
        local grip = if up < .12 and g < .31 then 9 else 1.8
        local goal = if grip > 5 then Vector3.zero else Vector3.new(wx * 14 + sin(a) * 1.1, lift + sin(a * 1.7) * .8, wz * 14 + cos(a * .8) * 1.1)
        d.V += (goal - d.V) * min(1, dt * grip)
        local p = d.P + d.V * dt
        if p.Y < floor + .05 then p = Vector3.new(p.X, floor + .05, p.Z) end
        if up < 9 and not stage.Ground:Free(p.X, p.Z) and stage.Ground:Free(d.P.X, d.P.Z) then
            -- A wall: it slides up along it.
            p = Vector3.new(d.P.X, p.Y + dt * 3, d.P.Z)
        end
        d.P = p
        local air = min(1, max(0, p.Y - floor - .1) * 2)
        d.Flat += (air - d.Flat) * min(1, dt * 6)
        d.Yaw += d.Flat * dt * 1.3
        table.insert(parts, d.Part)
        table.insert(frames, new(p) * CFrame.Angles(sin(a * 1.3) * 1.3 * d.Flat, d.Yaw, cos(a) * 1.1 * d.Flat))
    end
    for _, st in self.Strings do
        if st.Off then
            if st.Age and st.Age < 5 then
                st.Age += dt
                for i, f in st.Flags do
                    local a = st.Age * 6 + i
                    st.V[i] += (Vector3.new(sin(a) * 4, -6, cos(a) * 4) + self:Push() * 11 - st.V[i]) * min(1, dt * 1.7)
                    st.P[i] = (st.P[i] + st.V[i] * dt) * CFrame.Angles(dt * 5, dt * 3, 0)
                    if st.Age >= 5 then st.P[i] = PARK end
                    table.insert(parts, f); table.insert(frames, st.P[i])
                end
            end
            continue
        end
        if (st.Middle - eye).Magnitude > 230 then continue end
        local g, wx, wz = self:At(st.Middle.X, st.Middle.Z)
        st.Beat = (st.Beat or st.Seed) + dt * (1.9 + g * 4)
        local n = #st.Flags
        local prev = st.A
        for i = 1, n do
            local k = i / (n + 1)
            local sag = 4 * k * (1 - k)
            local p = st.A:Lerp(st.B, k) + Vector3.new(wx * sag * .7, -sag * 1.15 + sin(t * 1.4 + st.Seed + k * 5) * .08 * g, wz * sag * .7)
            local run = (p - prev)
            table.insert(parts, st.Cord[i]); table.insert(frames, CFrame.lookAt((p + prev) / 2, p))
            if self.Tick < 3 then st.Cord[i].Size = Vector3.new(.05, .05, run.Magnitude * 1.05) end
            local flat = Vector3.new(run.X, 0, run.Z).Unit
            local side = Vector3.new(flat.Z, 0, -flat.X)
            local swing = (side.X * wx + side.Z * wz) * .9 + sin(st.Beat + i * 1.7) * (.035 + .26 * g)
            table.insert(parts, st.Flags[i])
            table.insert(frames, CFrame.fromMatrix(p, flat, Vector3.yAxis) * CFrame.Angles(swing, 0, 0) * new(0, -.48, 0))
            prev = p
        end
    end
    for i, l in self.Lines do
        if l.Left <= 0 and i > 1 and not stage.Attack then continue end
        if l.Left > 0 then
            l.Left -= dt
            l.Age += dt
            local v = if stage.Attack then 26 + 14 * self.Now else 15
            local loop = max(0, 1 - math.abs(l.Age - l.Curl) * 2.2)
            l.P += Vector3.new(self.DX * v, sin(l.Age * 3 + l.Seed) * 2.2, self.DZ * v) * dt
            local a = l.Age * 11
            table.insert(parts, l.Part)
            table.insert(frames, new(l.P + Vector3.new(self.DX * cos(a), 1 + sin(a), self.DZ * cos(a)) * loop * 1.5))
            if l.Left <= 0 then l.Trail.Enabled = false; l.Wait = if stage.Attack then rng:NextNumber(.8, 3.2) else rng:NextNumber(9, 18) end
        else
            l.Wait -= dt
            if l.Wait <= 0 then
                local side = Vector3.new(-ahead.Z, 0, ahead.X)
                l.P = eye + ahead * rng:NextNumber(30, 70) + side * rng:NextNumber(-26, 26) - Vector3.new(self.DX, 0, self.DZ) * 18
                l.P = Vector3.new(l.P.X, stage.Origin.Y + rng:NextNumber(3, 15), l.P.Z)
                l.Part.CFrame = new(l.P)
                l.Trail:Clear()
                l.Trail.Enabled = true
                l.Left, l.Age, l.Seed, l.Curl = rng:NextNumber(1.3, 2.2), 0, rng:NextNumber(0, 6), rng:NextNumber(.5, 1.2)
                if stage:Gone(l.P) then l.Left, l.Wait = 0, .5; l.Trail.Enabled = false end
            end
        end
    end
    if #parts > 0 then workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged) end
end

function Wind:Reset()
    for _, e in self.List do
        e.Off = nil
        for i, p in e.Parts do p.CFrame = e.Frames[i] end
    end
    for _, f in self.Flags do f.Off = nil end
    for _, st in self.Strings do st.Off = nil end
    for _, k in self.Kites do k.Away = nil end
    for _, b in self.Banners do
        b.Off = nil
        b.Arm.CFrame = b.Frame * new(-.12, 0, 0)
    end
    for _, d in self.Drift do d.P = PARK.Position; d.Part.CFrame = PARK end
    table.clear(self.Torn)
    self.Since = 9
end

return Wind
