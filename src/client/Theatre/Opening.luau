-- The first seconds of the first attack on a place, seen from between its people: a thud, they stop, a second thud, and the
-- camera looks up along the street. The Kaiju really walks there, over the same messages as under the hand of the player.
-- One tap ends it. Whoever has seen the place in this session goes straight on.
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local C = require(shared.RampageConfig)
local Color = require(shared.ArtTokens).Color
local Opening = {}
Opening.__index = Opening

local LONG = 4.6
local WALK, PACE = NumberRange.new(.5, 2.35), .62 -- when it walks, and how fast
local up, flat = Vector3.yAxis, Vector3.new(1, 0, 1)
local rng = Random.new()
Opening.Seen = {}

local function soft(x: number): number
    x = math.clamp(x, 0, 1)
    return x * x * (3 - 2 * x)
end

-- The street the round starts in, as a line that begins under the Kaiju and runs the way it looks.
local function street(s, stage)
    local points, line = stage.Data.Routes[1].Points, {}
    for i = 1, #points, 2 do table.insert(line, Vector3.new(points[i], 0, points[i + 1])) end
    local here, best, at = s.pos * flat, math.huge, 1
    for i, p in line do
        local far = (p - here).Magnitude
        if far < best then best, at = far, i end
    end
    local ahead = C.forward(s.yaw)
    local next_ = line[math.min(#line, at + 1)] - line[math.max(1, at - 1)]
    local way = if next_:Dot(ahead) >= 0 then 1 else -1
    local out, i = {here}, at + way
    while line[i] do
        if (line[i] - here):Dot(ahead) > 0 then table.insert(out, line[i]) end
        i += way
    end
    return out
end
-- A point d studs along the street, in the world, and the way the street runs there.
function Opening:Along(d: number): (Vector3, Vector3)
    local line = self.Line
    for i = 2, #line do
        local step = line[i] - line[i - 1]
        if step.Magnitude < .01 then continue end
        if d <= step.Magnitude or i == #line then return C.Origin + line[i - 1] + step.Unit * math.min(d, step.Magnitude), step.Unit end
        d -= step.Magnitude
    end
    return C.Origin + line[1], C.forward(self.Round.yaw)
end

function Opening.new(s, stage)
    local self = setmetatable({Round = s, Stage = stage, Clock = 0, Line = street(s, stage), Far = 46 + s.form.Height * 1.6}, Opening)
    if #self.Line < 2 then return nil end
    self:Crew()
    return self
end

-- People round the camera: walking, standing and talking.
function Opening:Crew()
    local panic = self.Stage.Panic
    local places, now, o = {}, workspace:GetServerTimeNow(), C.Origin
    for i = 1, 60 do
        if #places >= 20 then break end
        local p, dir = self:Along(self.Far + rng:NextNumber(-34, 12))
        local side = Vector3.new(-dir.Z, 0, dir.X)
        local w = rng:NextNumber(-panic.Pavement - 1, panic.Pavement + 1)
        if math.abs(w - math.min(5, panic.Pavement * .45)) < 1.7 then continue end -- nobody walks through the camera
        local q = p + side * w
        if not panic.Ground:Free(q.X, q.Z) then continue end
        local where = nil
        if i % 2 == 0 then
            local way = if rng:NextNumber() < .5 then 1 else -1
            local from, till = q - dir * way * 5 - o, q + dir * way * 22 - o
            where = panic.Path({pts = {from.X, from.Z, till.X, till.Z}, speed = rng:NextNumber(1.3, 2), y = panic:Step0(q.X, q.Z) - o.Y, Model = "Person", start = -(now % 27) / 27})
        end
        table.insert(places, {X = q.X, Z = q.Z, H = rng:NextNumber(0, 6.28), Where = where})
    end
    local at = o + self.Round.pos
    panic.Crowd:Gather(places, at.X, at.Z)
end

-- After stage:Attack(): the cars that would drive into the camera go round it.
function Opening:Start()
    local panic = self.Stage.Panic
    local p, dir = self:Along(self.Far)
    local side = Vector3.new(-dir.Z, 0, dir.X)
    self.Way = dir
    local spot = p + side * math.min(5, panic.Pavement * .45)
    self.Spot = Vector3.new(spot.X, panic:Step0(spot.X, spot.Z) + 1.9, spot.Z)
    panic.Traffic:Part(self.Spot, dir)
    self.Links = {UserInputService.InputBegan:Connect(function(key)
        if self.Clock > .4 and (key.UserInputType == Enum.UserInputType.Touch or key.UserInputType == Enum.UserInputType.MouseButton1 or key.KeyCode == Enum.KeyCode.Space or key.KeyCode == Enum.KeyCode.ButtonA) then
            self.Clock = math.max(self.Clock, LONG)
        end
    end)}
    -- What to tap, for whoever does not want to wait.
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.ScreenInsets = "RaidOpening", false, 20, Enum.ScreenInsets.DeviceSafeInsets
    local skip = Instance.new("TextLabel")
    skip.Name, skip.Text, skip.Font, skip.TextSize, skip.TextColor3 = "Skip", "Tap to skip", Enum.Font.GothamBold, 16, Color.Paper
    skip.AnchorPoint, skip.Position, skip.Size = Vector2.new(.5, 1), UDim2.new(.5, 0, 1, -16), UDim2.fromOffset(124, 40)
    skip.BackgroundColor3, skip.BackgroundTransparency = Color.Ink, .35
    Instance.new("UICorner", skip).CornerRadius = UDim.new(0, 10)
    skip.Parent = gui
    gui.Parent = game.Players.LocalPlayer.PlayerGui
    self.Gui = gui
end

-- Where the Kaiju goes now, for the message to the server.
function Opening:Wish(): Vector3
    if self.Clock < WALK.Min or self.Clock > WALK.Max then return Vector3.zero end
    local _, dir = self:Along(6)
    return dir * PACE
end

-- Returns false when it is over.
function Opening:Step(dt: number, camera: Camera): boolean
    self.Clock += dt
    local c, s, stage = self.Clock, self.Round, self.Stage
    if c >= LONG then return false end
    if c > .95 and not stage.Panic.Alarm then stage:Alarm(s) end
    if c > 2.3 and not self.Roared then
        self.Roared, s.roar = true, 1.7
        stage:Roar(s)
    end
    local at, h = C.Origin + s.pos, s.form.Height
    local rise = soft((c - 1.15) / 1.15)
    local low, high = self.Spot - self.Way * 14 - up * .2, at + up * h * .74
    local eye = self.Spot + self.Way * (soft(c / LONG) * 5 + soft((c - 2.7) / 1.6) * 7) + up * (.25 * math.sin(c * 1.3) + soft((c - 2.7) / 1.6) * 1.6)
    stage.Panic.Traffic.Eye = {At = eye, Way = self.Way}
    camera.CFrame = CFrame.lookAt(eye, low:Lerp(high, rise))
    self.Fov = 60 - 6 * soft((c - 2.1) / .8)
    return true
end

function Opening:Stop()
    for _, link in self.Links or {} do link:Disconnect() end
    if self.Gui then self.Gui:Destroy() end
    self.Stage.Panic.Traffic:Free()
end

return Opening
