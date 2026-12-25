-- Dust, smoke, sparks, glass, leaves and water. Dust and smoke are soft clouds in the colour of the ground they come
-- from; water and leaves are small models.
local Fx = {}
Fx.__index = Fx

local rng = Random.new()
local PARK = CFrame.new(0, -480, 0)
local PUFFS, LEAVES = 40, 34
-- Clouds come in fixed sizes, because the size curve of an emitter also changes what already hangs in the air.
local CLOUD = {Small = {1.3, 18}, Middle = {2.9, 20}, Large = {6.2, 16}, Huge = {11.5, 12}}

local function emitter(parent: Instance, set: {[string]: any}): {any}
    local at = Instance.new("Attachment")
    at.Parent = parent
    local e = Instance.new("ParticleEmitter")
    e.Rate, e.Enabled = 0, false
    for k, v in set do (e :: any)[k] = v end
    e.Parent = at
    return {at, e}
end

function Fx.new(stage)
    local C = stage.Tokens.Color
    local self = setmetatable({Stage = stage, Puffs = {}, Next = 0, Leafs = {}, NextLeaf = 0, Pools = {}, Turn = {}, Lamps = {}, Jets = {}, Clock = 0}, Fx)
    self.Ground = stage.DustColor:Lerp(C.Sand, .3)
    self.Dark = C.Hull:Lerp(C.Steel, .45)
    self.Water = C.Foam
    local folder = Instance.new("Folder")
    folder.Name = "Fx"
    local source = stage.Cast.Pieces.Puff
    for i = 1, PUFFS do
        local p = source:Clone()
        if p:IsA("MeshPart") then p.TextureID = "" else p.Shape = Enum.PartType.Ball end
        p.CastShadow, p.CFrame = false, PARK
        p.Material, p.MaterialVariant = Enum.Material.SmoothPlastic, ""
        p.Parent = folder
        self.Puffs[i] = {Part = p, Age = 1, Life = 0}
    end
    for i = 1, LEAVES do
        local p = stage.Cast.Pieces.Leaf:Clone()
        if p:IsA("MeshPart") then p.TextureID = "" end
        p.CastShadow, p.CFrame, p.Color = false, PARK, if i % 3 == 0 then C.Sunleaf else C.Leaf
        p.Parent = folder
        self.Leafs[i] = {Part = p, Age = 1, Life = 0}
    end
    local anchor = Instance.new("Part")
    anchor.Name = "Grains"
    anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch, anchor.Transparency = true, false, false, false, 1
    anchor.Size, anchor.CFrame = Vector3.one, CFrame.new(stage.Origin.Position)
    anchor.Parent = folder
    local spark = {Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(C.Rail, C.Feed), LightEmission = 1, Size = NumberSequence.new(.55, .1), Lifetime = NumberRange.new(.25, .7),
        Speed = NumberRange.new(14, 34), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, -60, 0), Drag = 1.5}
    local glass = {Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(C.Paper, C.Ice), LightEmission = .3, Size = NumberSequence.new(.4, .15), Lifetime = NumberRange.new(.5, 1.1),
        Speed = NumberRange.new(8, 22), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, -80, 0), Rotation = NumberRange.new(0, 360)}
    self.Pools.Spark, self.Pools.Glass = {}, {}
    for i = 1, 7 do self.Pools.Spark[i] = emitter(anchor, spark); self.Pools.Glass[i] = emitter(anchor, glass) end
    local drift = stage.Wind:Push()
    local function cloud(size: number, color: Color3, thin: number)
        return {Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(color), LightEmission = 0, LightInfluence = .9,
            Size = NumberSequence.new({NumberSequenceKeypoint.new(0, size * .5), NumberSequenceKeypoint.new(.3, size * 1.15), NumberSequenceKeypoint.new(1, size * 1.9)}),
            Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, thin), NumberSequenceKeypoint.new(.45, thin + .2), NumberSequenceKeypoint.new(1, 1)}),
            Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-50, 50), Drag = 3, Acceleration = drift * 5 + Vector3.yAxis * 1.2, EmissionDirection = Enum.NormalId.Top}
    end
    for name, c in CLOUD do
        self.Pools[name] = {}
        for i = 1, c[2] do self.Pools[name][i] = emitter(anchor, cloud(c[1], self.Ground, .12)) end
    end
    self.Pools.Smoke = {}
    for i = 1, 14 do self.Pools.Smoke[i] = emitter(anchor, cloud(1.9, self.Dark, .3)) end
    -- Hazard lights for cars that have stopped for good.
    for i = 1, 16 do
        local lamp = Instance.new("Part")
        lamp.Name = "Hazard"
        lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.CanTouch, lamp.CastShadow = true, false, false, false, false
        lamp.Size, lamp.Material, lamp.Color, lamp.CFrame = Vector3.new(.3, .22, .16), Enum.Material.Neon, C.Feed, PARK
        lamp.Parent = folder
        self.Lamps[i] = lamp
    end
    folder.Parent = stage.Folder
    return self
end

function Fx:Puff(at: Vector3, v: Vector3, size: number, life: number, color: Color3?)
    self.Next = self.Next % PUFFS + 1
    local p = self.Puffs[self.Next]
    p.P, p.V, p.Full, p.Life, p.Age = at, v, size, life, 0
    p.R = CFrame.Angles(rng:NextNumber(-.3, .3), rng:NextNumber(0, 6), rng:NextNumber(-.3, .3))
    p.Part.Color = (color or self.Ground):Lerp(Color3.new(1, 1, 1), rng:NextNumber(0, .16))
end

-- count wisps from one place, blown along dir.
function Fx:Cloud(name: string, at: Vector3, dir: Vector3, slow: number, fast: number, spread: number, life: number, count: number)
    local pool = self.Pools[name]
    self.Turn[name] = (self.Turn[name] or 0) % #pool + 1
    local pair = pool[self.Turn[name]]
    local up = dir.Unit
    pair[1].WorldCFrame = CFrame.fromMatrix(at, up:Cross(if math.abs(up.Y) < .9 then Vector3.yAxis else Vector3.xAxis).Unit, up)
    pair[2].Speed, pair[2].SpreadAngle = NumberRange.new(slow, fast), Vector2.new(spread, spread)
    pair[2].Lifetime = NumberRange.new(life * .6, life * 1.3)
    pair[2]:Emit(count)
end

local function sizeOf(size: number): string
    return if size < 1.7 then "Small" elseif size < 3.9 then "Middle" elseif size < 9.5 then "Large" else "Huge"
end

function Fx:Dust(at: Vector3, size: number, count: number)
    if not self:Seen(at) then return end
    local k = math.sqrt(size)
    self:Cloud(sizeOf(size), at, Vector3.yAxis, 1 * k, 5 * k, 78, .75 + size * .08, count + 1)
end

-- A low ring of dust that runs outwards over the ground.
function Fx:Ring(at: Vector3, radius: number, count: number, size: number)
    if not self:Seen(at) then return end
    local shift, spots = rng:NextNumber(0, 6), math.min(12, count)
    for i = 1, spots do
        local a = shift + (i + rng:NextNumber(-.35, .35)) / spots * 2 * math.pi
        local out = Vector3.new(math.cos(a), 0, math.sin(a))
        self:Cloud(sizeOf(size), at + out * radius * rng:NextNumber(.2, .45) + Vector3.yAxis * size * .12, out + Vector3.yAxis * rng:NextNumber(.08, .35), radius * .9, radius * 3.1, 20, .85, if count > 14 then 3 else 2)
    end
end

-- One big wisp of a falling house.
function Fx:Billow(at: Vector3, v: Vector3, size: number)
    if self:Seen(at) then self:Cloud(sizeOf(size), at, v, v.Magnitude * .5, v.Magnitude * 1.3, 25, 1.9, 2) end
end

function Fx:Smoke(at: Vector3, size: number)
    if self:Seen(at) then self:Cloud("Smoke", at, Vector3.yAxis, 4, 8, 14, 1.9, 1) end
end

function Fx:Splash(at: Vector3)
    for i = 1, 9 do
        local a = i / 9 * 6.28
        self:Puff(at, Vector3.new(math.cos(a) * 7, rng:NextNumber(10, 22), math.sin(a) * 7), rng:NextNumber(.6, 1.3), .8, self.Water)
    end
end

-- A broken hydrant.
function Fx:Fountain(at: Vector3)
    table.insert(self.Jets, {At = at, Left = 16, Next = 0})
end

function Fx:Seen(at: Vector3): boolean
    local d = at - self.Stage.Eye
    return d.Magnitude < 210 and d:Dot(self.Stage.Ahead) > -14
end

local function burst(self, name: string, at: Vector3, count: number)
    if not self:Seen(at) then return end
    self.Turn[name] = (self.Turn[name] or 0) % 7 + 1
    local pair = self.Pools[name][self.Turn[name]]
    pair[1].WorldPosition = at
    pair[2]:Emit(math.floor(count))
end

function Fx:Sparks(at: Vector3, count: number) burst(self, "Spark", at, count) end
function Fx:Glass(at: Vector3, count: number) burst(self, "Glass", at, count) end

function Fx:Leaves(at: Vector3, count: number, wide: number)
    if not self:Seen(at) then return end
    for _ = 1, count do
        self.NextLeaf = self.NextLeaf % LEAVES + 1
        local p = self.Leafs[self.NextLeaf]
        p.P, p.Age, p.Life = at + Vector3.new(rng:NextNumber(-wide, wide), rng:NextNumber(-wide, wide) * .6, rng:NextNumber(-wide, wide)), 0, rng:NextNumber(2.2, 4.4)
        p.V = Vector3.new(rng:NextNumber(-6, 6), rng:NextNumber(1, 9), rng:NextNumber(-6, 6))
        p.Seed = rng:NextNumber(0, 6)
        p.Part.Size = self.Stage.Cast.Pieces.Leaf.Size * rng:NextNumber(.8, 1.5)
    end
end

function Fx:Blink(cars)
    local on = os.clock() % .8 < .42 or game:GetService("GuiService").ReducedMotionEnabled
    local n = 0
    for _, car in cars do
        if not car.Hazard or car.Mode == "off" or n + 2 > #self.Lamps then continue end
        if (car.X - self.Stage.Eye.X) ^ 2 + (car.Z - self.Stage.Eye.Z) ^ 2 > 150 ^ 2 then continue end
        local frame = car.Main.CFrame
        for side = -1, 1, 2 do
            n += 1
            local s = car.Main.Size
            self.Lamps[n].CFrame = if on then frame * CFrame.new(side * s.X * .4, -s.Y * .08, if n % 4 < 2 then s.Z * .5 else -s.Z * .5) else PARK
        end
    end
    for i = n + 1, self.Lit or 0 do self.Lamps[i].CFrame = PARK end
    self.Lit = n
end

function Fx:Step(dt: number)
    local parts, frames = {}, {}
    local drift = self.Stage.Wind:Push()
    for _, p in self.Puffs do
        if p.Age >= p.Life then continue end
        p.Age += dt
        local t = p.Age / p.Life
        if t >= 1 then
            p.Part.Size = Vector3.one * .05
            table.insert(parts, p.Part); table.insert(frames, PARK)
            continue
        end
        p.V = p.V * math.exp(-dt * 2.6) + drift * dt * 3 + Vector3.yAxis * dt * .8
        p.P += p.V * dt
        local grow = if t < .28 then 1 - (1 - t / .28) ^ 3 else (1 - (t - .28) / .72) ^ .7
        p.Part.Size = Vector3.new(1, .74, 1) * math.max(.05, p.Full * grow)
        table.insert(parts, p.Part); table.insert(frames, CFrame.new(p.P) * p.R)
    end
    for _, p in self.Leafs do
        if p.Age >= p.Life then continue end
        p.Age += dt
        if p.Age >= p.Life then table.insert(parts, p.Part); table.insert(frames, PARK) continue end
        local a = p.Age * 5 + p.Seed
        p.V += (Vector3.new(math.sin(a) * 5, -7, math.cos(a * .8) * 5) + drift * 14 - p.V) * math.min(1, dt * 2)
        p.P += p.V * dt
        table.insert(parts, p.Part)
        table.insert(frames, CFrame.new(p.P) * CFrame.Angles(math.sin(a) * 1.2, a, math.cos(a * 1.3)))
    end
    for i = #self.Jets, 1, -1 do
        local jet = self.Jets[i]
        jet.Left -= dt
        jet.Next -= dt
        if jet.Left <= 0 then table.remove(self.Jets, i)
        elseif jet.Next <= 0 and self:Seen(jet.At) then
            jet.Next = .07
            self:Puff(jet.At, Vector3.new(rng:NextNumber(-3, 3), rng:NextNumber(22, 34), rng:NextNumber(-3, 3)), rng:NextNumber(.7, 1.4), rng:NextNumber(.7, 1.1), self.Water)
        end
    end
    if #parts > 0 then workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged) end
end

function Fx:Reset()
    for _, list in {self.Puffs, self.Leafs} do
        for _, p in list do p.Age, p.Life, p.Part.CFrame = 1, 0, PARK end
    end
    for _, lamp in self.Lamps do lamp.CFrame = PARK end
    table.clear(self.Jets)
end

return Fx
