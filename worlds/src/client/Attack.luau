-- Play the attack yourself: Voltide with the walk, the blows, the speed and the camera of the game, in a street that
-- panics. It opens with a short shot between the people. A visitor who has seen that shot goes straight to the game.
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("AttackWorlds")
local Titan = require(Shared:WaitForChild("Panic"):WaitForChild("Titan"))
local Tokens = require(Shared:WaitForChild("ArtTokens"))

local Attack = {}
Attack.__index = Attack

local FOV, PITCH, ZOOM = 62, .76, 2.42 -- RampageConfig
local ACCELERATE, BRAKE, TURN = 112, 151, 6.4
local OPEN = 4.6 -- seconds of the opening shot
local rng = Random.new()

local function forward(a: number): Vector3
    return Vector3.new(math.sin(a), 0, -math.cos(a))
end

local function soft(x: number): number
    x = math.clamp(x, 0, 1)
    return x * x * (3 - 2 * x)
end

local function turned(a: number, b: number): number
    return (b - a + math.pi) % (2 * math.pi) - math.pi
end

-- gui: where the buttons go. player, camera: whose. button: makes a button in the style of the tour.
function Attack.new(gui: ScreenGui, player: Player, camera: Camera, button)
    local self = setmetatable({Gui = gui, Player = player, Camera = camera, On = false, Seen = {}, Links = {}}, Attack)
    local bar = Instance.new("Frame")
    bar.Name, bar.BackgroundTransparency, bar.Visible = "Moves", 1, false
    bar.AutomaticSize, bar.AnchorPoint = Enum.AutomaticSize.XY, Vector2.new(1, 1)
    local layout = Instance.new("UIListLayout")
    layout.FillDirection, layout.Padding, layout.SortOrder = Enum.FillDirection.Horizontal, UDim.new(0, 8), Enum.SortOrder.LayoutOrder
    layout.Parent = bar
    self.Buttons = {}
    for i, def in Titan.Attacks do
        local b = button(bar, def.Name, 104, function() self:Strike(i) end)
        b.LayoutOrder, b.Size = i, UDim2.fromOffset(104, 56)
        b.BackgroundColor3 = Tokens.Color.Hull
        local wait = Instance.new("Frame")
        wait.Name, wait.BackgroundColor3, wait.BackgroundTransparency, wait.BorderSizePixel = "Wait", Tokens.Color.Ink, .35, 0
        wait.AnchorPoint, wait.Position, wait.Size = Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.fromScale(1, 0)
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 10)
        corner.Parent = wait
        wait.Parent = b
        self.Buttons[i] = {Button = b, Wait = wait}
    end
    bar.Parent = gui
    self.Bar = bar
    self.Skip = button(gui, "SKIP", 96, function() self:Play() end)
    self.Skip.AnchorPoint, self.Skip.Position, self.Skip.Visible = Vector2.new(1, 1), UDim2.new(1, -16, 1, -72), false
    -- Every attack opens from dark: the body and the street have a moment to appear.
    local over = Instance.new("ScreenGui")
    over.Name, over.ResetOnSpawn, over.ScreenInsets, over.DisplayOrder, over.Enabled = "AttackVeil", false, Enum.ScreenInsets.None, -1, false
    self.Veil = Instance.new("Frame")
    self.Veil.BackgroundColor3, self.Veil.BorderSizePixel, self.Veil.Size = Tokens.Color.Ink, 0, UDim2.fromScale(1, 1)
    self.Veil.Parent = over
    over.Parent = player:WaitForChild("PlayerGui")
    -- The key bindings of the game.
    local inputs = Shared:WaitForChild("Inputs"):WaitForChild("Combat"):Clone()
    inputs.Enabled = false
    inputs.Parent = player:WaitForChild("PlayerGui")
    self.Inputs = inputs
    for i, name in {"Claw", "Slam", "Storm"} do
        inputs:WaitForChild(name).Pressed:Connect(function() self:Strike(i) end)
    end
    return self
end

function Attack:Fit()
    local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
    local low = self.Gui.AbsoluteSize.Y < 500
    self.Bar.Position = if touch then UDim2.new(1, -14, 1, -14) else UDim2.new(1, -16, 1, if low then -14 else -72)
    for i, b in self.Buttons do
        b.Button.Text = if touch then Titan.Attacks[i].Name else ("%d  %s"):format(i, Titan.Attacks[i].Name)
        b.Button.Size = UDim2.fromOffset(if touch then 96 else 128, if touch then 60 else 48)
        b.Button.TextSize = if touch then 14 else 15
        b.Button.TextWrapped = true
    end
end

local function character(player: Player): BasePart?
    return player.Character and player.Character.PrimaryPart
end

-- stage: the Panic of this world. sight: keeps Voltide in view. form: "Adult" or "Evolved".
function Attack:Start(stage, sight, form: string, now: number)
    self:Stop()
    local veil = self.Veil
    veil.BackgroundTransparency, veil.Parent.Enabled = 0, true
    local fade = TweenService:Create(veil, TweenInfo.new(.45, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, .3), {BackgroundTransparency = 1})
    fade.Completed:Once(function(state) if state == Enum.PlaybackState.Completed then veil.Parent.Enabled = false end end)
    fade:Play()
    self.On, self.Stage, self.Sight, self.Now = true, stage, sight, now
    self.Titan = Titan.new(stage.Cast, form, stage.Folder)
    local o, pts = stage.Origin.Position, stage.Data.Routes[1].Points
    local line = {}
    for i = 1, #pts, 2 do table.insert(line, Vector3.new(pts[i] + o.X, 0, pts[i + 1] + o.Z)) end
    self.Line = line
    local a, b = self:Along(0), self:Along(12)
    local t = self.Titan
    t.X, t.Z, t.Yaw = a.X, a.Z, math.atan2(b.X - a.X, -(b.Z - a.Z))
    t.Y = stage:Step0(t.X, t.Z)
    self.V, self.Orbit, self.Pitch, self.Zoom, self.Clock, self.Cool, self.Count = Vector3.zero, t.Yaw, PITCH, ZOOM, 0, {0, 0, 0}, {0, 0}
    self.Scrape, self.Hold, self.Kick = 0, false, 0
    stage:SetKaiju(t.X, t.Y, t.Z, t.Yaw, t.Form.Radius, 0)
    stage.Eye, stage.Ahead = Vector3.new(a.X, 30, a.Z), t:Ahead()
    -- The visitor is lifted out of the way: a body in the street would stop the ones that fly.
    local root = character(self.Player)
    if root then
        root.Anchored = true
        -- A Kaiju does not jump: without a jump the touch button goes, and the blows take its place under the thumb.
        local human = self.Player.Character:FindFirstChildOfClass("Humanoid")
        if human then
            self.Jump = {human, human.JumpHeight, human.JumpPower}
            human.JumpHeight, human.JumpPower = 0, 0
        end
        self.Player.Character:PivotTo(CFrame.new(o + Vector3.yAxis * 420))
    end
    self.Camera.CameraType, self.Camera.FieldOfView = Enum.CameraType.Scriptable, FOV
    self:Crew()
    stage:Begin(now)
    self:Listen()
    self:Fit()
    if self.Seen[stage.Data.Id .. form] then self:Play() else self:Open() end
    self.Seen[stage.Data.Id .. form] = true
end

-- A point on the main route, d studs from its start.
function Attack:Along(d: number): (Vector3, Vector3)
    local line = self.Line
    for i = 2, #line do
        local step = line[i] - line[i - 1]
        if d <= step.Magnitude or i == #line then return line[i - 1] + step.Unit * math.min(d, step.Magnitude), step.Unit end
        d -= step.Magnitude
    end
    return line[1], Vector3.zAxis
end

-- People for the opening: walking, standing and talking round the camera.
function Attack:Crew()
    local stage, h = self.Stage, self.Titan.Form.Height
    local places = {}
    local o = stage.Origin.Position
    local at = 46 + h * 1.6
    for i = 1, 60 do
        if #places >= 20 then break end
        local p, dir = self:Along(at + rng:NextNumber(-34, 12))
        local side = Vector3.new(-dir.Z, 0, dir.X)
        local w = rng:NextNumber(-stage.Pavement - 1, stage.Pavement + 1)
        -- Nobody walks through the camera.
        if math.abs(w - math.min(5, stage.Pavement * .45)) < 1.7 then continue end
        local q = p + side * w
        if not stage.Ground:Free(q.X, q.Z) then continue end
        local where = nil
        if i % 2 == 0 then
            local way = if rng:NextNumber() < .5 then 1 else -1
            local from = q - dir * way * 5 - o
            local till = q + dir * way * 22 - o
            local y = stage:Step0(q.X, q.Z) - o.Y
            where = stage.Path({pts = {from.X, from.Z, till.X, till.Z}, speed = rng:NextNumber(1.3, 2), y = y, Model = "Person", start = -(self.Now % 27) / 27})
        end
        table.insert(places, {X = q.X, Z = q.Z, H = rng:NextNumber(0, 6.28), Where = where})
    end
    stage.Crowd:Gather(places, self.Titan.X, self.Titan.Z)
end

function Attack:Listen()
    local function link(signal, fn) table.insert(self.Links, signal:Connect(fn)) end
    link(UserInputService.InputBegan, function(key, used)
        if self.Opening and self.Clock > .4 and (key.UserInputType == Enum.UserInputType.Touch or key.UserInputType == Enum.UserInputType.MouseButton1 or key.KeyCode == Enum.KeyCode.Space or key.KeyCode == Enum.KeyCode.ButtonA) then self:Play() return end
        if used or self.Opening then return end
        if key.UserInputType == Enum.UserInputType.MouseButton1 then self.Hold = true; self:Strike(1) end
    end)
    link(UserInputService.InputEnded, function(key)
        if key.UserInputType == Enum.UserInputType.MouseButton1 then self.Hold = false end
    end)
    link(UserInputService.InputChanged, function(key, used)
        if self.Opening then return end
        if key.UserInputType == Enum.UserInputType.MouseWheel then
            self.Zoom = math.clamp(self.Zoom - key.Position.Z * .16, 1.45, 3.3)
        elseif key.UserInputType == Enum.UserInputType.MouseMovement and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
            or not used and key.UserInputType == Enum.UserInputType.Touch and key.Position.X > self.Camera.ViewportSize.X * .45 then
            self.Orbit += key.Delta.X * .006
            self.Pitch = math.clamp(self.Pitch + key.Delta.Y * .004, .22, .93)
        end
    end)
    link(UserInputService:GetPropertyChangedSignal("PreferredInput"), function() self:Fit() end)
end

function Attack:Open()
    self.Opening, self.Clock = true, 0
    self.Skip.Visible, self.Bar.Visible = true, false
    self.Roared = false
    local h = self.Titan.Form.Height
    local p, dir = self:Along(46 + h * 1.6)
    local side = Vector3.new(-dir.Z, 0, dir.X)
    self.Spot = p + side * math.min(5, self.Stage.Pavement * .45)
    self.Spot = Vector3.new(self.Spot.X, self.Stage:Step0(self.Spot.X, self.Spot.Z) + 1.9, self.Spot.Z)
    self.Way = dir
    self.Stage.Traffic:Part(self.Spot, dir)
end

-- Hands over the controls.
function Attack:Play()
    if not self.On or self.Playing then return end
    self.Opening, self.Playing = false, true
    self.Stage.Traffic:Free()
    self.Skip.Visible, self.Bar.Visible = false, true
    self.Inputs.Enabled = true
    if not self.Stage.Alarm then
        self.Titan.Roar = 1.3
        self.Stage:Roar(self.Titan:Ahead() * 4 + Vector3.new(self.Titan.X, self.Titan.Form.Height, self.Titan.Z))
        self.Stage:Sound()
        self.Stage.Reach = 70
    end
end

function Attack:Strike(index: number)
    local t = self.Titan
    if not self.Playing or not t or t.Attack or self.Clock < self.Cool[index] then return end
    self.Cool[index] = self.Clock + Titan.Attacks[index].Cool
    t:Swing(index)
end

-- The light of a blow: short, with one clear shape for each.
function Attack:Flash(index: number)
    if GuiService.ReducedMotionEnabled and index == 3 then return end
    local t, stage = self.Titan, self.Stage
    local reach, dir = t.Form.Reach, t:Ahead()
    local side = Vector3.new(-dir.Z, 0, dir.X)
    local from = Vector3.new(t.X, t.Y, t.Z)
    local function stroke(a: Vector3, b: Vector3, wide: number, color: Color3, time: number)
        local p = Instance.new("Part")
        p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
        p.Material, p.Color, p.Size, p.CFrame = Enum.Material.Neon, color, Vector3.new(wide, wide, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b)
        p.Parent = stage.Folder
        TweenService:Create(p, TweenInfo.new(time), {Transparency = 1, Size = Vector3.new(.03, .03, p.Size.Z)}):Play()
        task.delay(time, p.Destroy, p)
    end
    if index == 1 then
        for line = 0, 2 do
            local last = nil
            for k = 0, 8 do
                local a = -.95 + k * .24
                local p = from + (dir * math.cos(a) - side * math.sin(a)) * (12.5 - line * 1.1) * reach + Vector3.yAxis * (8.5 - k * .75 - line * 1.5) * reach
                if last then stroke(last, p, (.5 - math.abs(k - 4) * .07) * reach, Tokens.Color.Ice, .2) end
                last = p
            end
        end
    elseif index == 2 then
        local at = from + dir * 6 * reach + Vector3.yAxis * .5
        for k = 0, 23 do
            local a, b = k * math.pi / 12, (k + 1) * math.pi / 12
            stroke(at + forward(a) * 20 * reach, at + forward(b) * 20 * reach, .8, Tokens.Color.Rail, .32)
        end
    else
        local a = t:Mouth()
        local long = 68 * reach
        for n = 1, 14 do
            local b = from + dir * long * n / 14 + Vector3.yAxis * math.max(1.6, (a.Y - t.Y) * (1 - n / 5)) + side * rng:NextNumber(-2, 2)
            stroke(a, b, 1.7 * reach, Tokens.Color.Charge, .34)
            stroke(a, b, .7 * reach, Tokens.Color.Ice, .26)
            a = b
        end
    end
end

-- Where the player wants to go, seen from the camera.
function Attack:Wish(): Vector3
    local ahead, right = forward(self.Orbit), forward(self.Orbit + math.pi / 2)
    if self.Player:GetAttribute("AutoWalk") then
        -- For tests and demonstrations: follows the route by itself.
        local t = self.Titan
        if self.Player:GetAttribute("AutoWalk") == "wreck" then
            -- Or goes from house to house.
            local best, close = nil, math.huge
            for _, b in self.Stage.Wreck.Buildings do
                local d = (b.Base.Position - Vector3.new(t.X, b.Base.Y, t.Z)).Magnitude
                if not b.Down and b.Falls and d < close then best, close = b, d end
            end
            self.Orbit += turned(self.Orbit, t.Yaw) * .03
            local way = best and (best.Base.Position - Vector3.new(t.X, best.Base.Y, t.Z)) or Vector3.zero
            return if way.Magnitude > 1 then way.Unit else Vector3.zero
        end
        if not self.Trail then
            local close = math.huge
            for d = 0, 600, 4 do
                local m = (self:Along(d) - Vector3.new(t.X, 0, t.Z)).Magnitude
                if m < close then close, self.Trail = m, d end
            end
        end
        local goal = self:Along(self.Trail)
        while (goal - Vector3.new(t.X, 0, t.Z)).Magnitude < 9 and self.Trail < 5000 do self.Trail += 4; goal = self:Along(self.Trail) end
        local d = goal - Vector3.new(t.X, 0, t.Z)
        self.Orbit += turned(self.Orbit, t.Yaw) * .03
        return if d.Magnitude > 1 then d.Unit else Vector3.zero
    end
    if UserInputService:GetFocusedTextBox() then return Vector3.zero end
    local function down(k) return if UserInputService:IsKeyDown(k) then 1 else 0 end
    local wish = ahead * (down(Enum.KeyCode.W) - down(Enum.KeyCode.S)) + right * (down(Enum.KeyCode.D) - down(Enum.KeyCode.A))
    if wish.Magnitude == 0 then
        local human = self.Player.Character and self.Player.Character:FindFirstChildOfClass("Humanoid")
        if human then
            -- The stick is measured against the camera, which looks the way the player does.
            wish = human.MoveDirection * Vector3.new(1, 0, 1)
        end
    end
    return if wish.Magnitude > 1 then wish.Unit else wish
end

function Attack:Step(dt: number)
    local stage, t = self.Stage, self.Titan
    local form = t.Form
    dt = math.min(dt, .1)
    self.Clock += dt
    local wish = Vector3.zero
    local top = form.Speed
    if self.Playing then
        wish = self:Wish()
        if self.Hold and not t.Attack then self:Strike(1) end
        local auto = self.Player:GetAttribute("AutoWalk")
        if auto and self.Clock > 2 then
            if self.Clock > self.Cool[3] + 4 and self.Clock > 9 then self:Strike(3) elseif self.Clock > self.Cool[2] + 3 then self:Strike(2) elseif self.Clock > self.Cool[1] + 1.4 then self:Strike(1) end
        end
    elseif self.Opening and self.Clock > .5 and self.Clock < 2.35 then
        wish, top = self.Way, form.Speed * .62
    end
    if t.Attack then top *= Titan.Attacks[t.Attack.Index].Slow end
    -- Speed builds up and drops off as in the game.
    local want = wish * top
    local change = want - self.V
    local rate = (if want.Magnitude < self.V.Magnitude then BRAKE else ACCELERATE) * dt
    self.V = if change.Magnitude <= rate then want else self.V + change.Unit * rate
    local spin = 0
    if wish.Magnitude > .1 then
        spin = math.clamp(turned(t.Yaw, math.atan2(wish.X, -wish.Z)), -TURN * dt, TURN * dt)
        t.Yaw += spin
    end
    local x, z = t.X + self.V.X * dt, t.Z + self.V.Z * dt
    local ground = stage.Ground
    if not ground:Height(x, z) then
        if ground:Height(x, t.Z) then z = t.Z elseif ground:Height(t.X, z) then x = t.X else x, z = t.X, t.Z end
    end
    local wall
    x, z, wall = ground:Push(x, z, form.Radius * .92)
    -- Head and claws reach further than the feet: they stop at the front of a building as well.
    local nose = t:Ahead() * form.Radius * 1.05
    local nx, nz, front = ground:Push(x + nose.X, z + nose.Z, form.Radius * .72)
    if front and ground:Height(nx - nose.X, nz - nose.Z) then x, z, wall = nx - nose.X, nz - nose.Z, wall or front end
    self.Scrape -= dt
    if wall and wall.Part.Name == "Wall" and self.Scrape <= 0 and self.V.Magnitude > 8 then
        self.Scrape = .32
        stage.Wreck:Bump(wall.Part, Vector3.new(x, t.Y + form.Height * .3, z), 22)
        stage.Fx:Dust(Vector3.new(x, t.Y + 2, z), 2.4, 2)
    end
    local moved = math.sqrt((x - t.X) ^ 2 + (z - t.Z) ^ 2)
    t.X, t.Z = x, z
    t.Y += (stage:Step0(x, z) - t.Y) * math.min(1, dt * 8)
    local speed = moved / dt
    stage:SetKaiju(x, t.Y, z, t.Yaw, form.Radius, speed)
    local landed, hit = t:Step(dt, moved, spin)
    local dir = t:Ahead()
    if landed then
        self.Foot = -(self.Foot or 1)
        local side = Vector3.new(-dir.Z, 0, dir.X)
        stage:Stomp(x + side.X * self.Foot * form.Radius * .7 + dir.X * 2, z + side.Z * self.Foot * form.Radius * .7 + dir.Z * 2, form.Height)
    end
    if hit > 0 then
        self:Flash(hit)
        stage:Impact(hit, Vector3.new(x, t.Y, z), dir, form.Reach, Titan.Attacks[hit].Damage * form.Damage)
        self.Kick = if hit == 2 then 1 elseif hit == 3 then .7 else .25
    end
    self.Kick = math.max(0, self.Kick - dt * 2.4)
    if self.Opening then self:Shot() else self:Follow(dt, dir) end
    for i, b in self.Buttons do
        local left = math.clamp((self.Cool[i] - self.Clock) / Titan.Attacks[i].Cool, 0, 1)
        b.Wait.Size = UDim2.fromScale(1, left)
    end
end

function Attack:Quiver(frame: CFrame): CFrame
    local q = if GuiService.ReducedMotionEnabled then 0 else self.Stage.Quake
    if q < .01 then return frame end
    local c = os.clock()
    local s = q * q * .03 + q * .008
    return frame * CFrame.Angles(math.noise(c * 19, 1) * s * 2, math.noise(c * 17, 7) * s * 2, math.noise(c * 15, 3) * s * 2)
end

-- The camera of the game.
function Attack:Follow(dt: number, dir: Vector3)
    local t, camera = self.Titan, self.Camera
    local stick = self.Inputs.Look:GetState()
    if typeof(stick) == "Vector2" and stick.Magnitude > .12 then
        self.Orbit += stick.X * dt * 2.6
        self.Pitch = math.clamp(self.Pitch - stick.Y * dt * 1.4, .22, .93)
    end
    local h = t.Form.Height
    local ahead, right = forward(self.Orbit), forward(self.Orbit + math.pi / 2)
    local at = Vector3.new(t.X, t.Y, t.Z)
    local focus = at + Vector3.yAxis * h * .42 + ahead * h * .33
    local eye = focus + (Vector3.yAxis * math.sin(self.Pitch) - ahead * math.cos(self.Pitch)) * h * self.Zoom
    camera.FieldOfView = FOV + (if GuiService.ReducedMotionEnabled then 0 else self.Kick * 5)
    camera.CFrame = self:Quiver(CFrame.lookAt(eye + right * h * .66, focus + right * h * .29))
    self.Sight:Step(dt, camera.CFrame.Position, CFrame.lookAlong(at + Vector3.yAxis * t.Form.Size.Y / 2, dir), t.Form.Size)
    -- For looking at the work from close by: Watch = "street" stands in front of the Kaiju, "doll" follows a flying person.
    local watch = self.Player:GetAttribute("Watch")
    if watch == "street" then
        local side = Vector3.new(-dir.Z, 0, dir.X)
        camera.CFrame = CFrame.lookAt(at + dir * h * 1.9 + side * 7 + Vector3.yAxis * 5, at + dir * h * .5 + Vector3.yAxis * h * .3)
    elseif watch == "doll" then
        for _, d in self.Stage.Dolls.List do
            if not d.Owner then continue end
            local p = d.Parts[1].Position
            camera.CFrame = CFrame.lookAt(p + dir * 6 + Vector3.new(0, 1.6, 0), p)
            break
        end
    end
end

-- The opening: at the height of the people. A thud. They stop. A second thud. The camera looks up along the street.
function Attack:Shot()
    local c, t, stage = self.Clock, self.Titan, self.Stage
    local h = t.Form.Height
    if c > 2.3 and not self.Roared then
        self.Roared = true
        t.Roar = 1.7
        stage:Roar(Vector3.new(t.X, h, t.Z))
    end
    if c > .95 and not stage.Alarm then stage:Sound() end
    local rise = soft((c - 1.15) / 1.15)
    local low = self.Spot - self.Way * 14 + Vector3.yAxis * -.2
    local high = Vector3.new(t.X, t.Y + h * .74, t.Z)
    local back = self.Way * (soft(c / OPEN) * 5 + soft((c - 2.7) / 1.6) * 7)
    local eye = self.Spot + back + Vector3.yAxis * (.25 * math.sin(c * 1.3) + soft((c - 2.7) / 1.6) * 1.6)
    stage.Traffic.Eye = {At = eye, Way = self.Way}
    self.Camera.FieldOfView = 60 - 6 * soft((c - 2.1) / .8)
    self.Camera.CFrame = self:Quiver(CFrame.lookAt(eye, low:Lerp(high, rise)))
    if c >= OPEN then self:Play() end
end

function Attack:Stop()
    if not self.On then return end
    self.On, self.Playing, self.Opening, self.Trail = false, false, false, nil
    self.Stage.Traffic:Free()
    for _, l in self.Links do l:Disconnect() end
    table.clear(self.Links)
    self.Inputs.Enabled = false
    self.Skip.Visible, self.Bar.Visible = false, false
    self.Sight:Clear()
    self.Titan:Destroy()
    self.Titan = nil
    self.Stage:Reset()
    local root = character(self.Player)
    if root then root.Anchored = false end
    if self.Jump then
        self.Jump[1].JumpHeight, self.Jump[1].JumpPower = self.Jump[2], self.Jump[3]
        self.Jump = nil
    end
end

return Attack
