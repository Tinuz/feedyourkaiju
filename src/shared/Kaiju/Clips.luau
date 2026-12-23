-- Plays the clips that tools/kaiju-base makes in Blender. A clip holds, per joint, a turn and sometimes a move for a
-- number of moments a second; in between it is blended. The joints are the Motor6Ds named Motor in a model's Rig.
--   local set = Clips.load(raw)                       raw: the JSON of one body
--   local player = Clips.player(model, set)
--   player:play("Walk", .25)                          fades over from what it was doing
--   RunService.PreSimulation:Connect(function(dt) player:step(dt) end)
-- Clip.Speed is the ground speed in studs a second at scale 1 at which the feet do not slide; Clip.Hit is the
-- moment in seconds at which an attack lands.
local Clips = {}
local identity = CFrame.identity

local function vector(list, i) return Vector3.new(list[i * 3 + 1], list[i * 3 + 2], list[i * 3 + 3]) end
function Clips.load(raw)
    local set = {}
    for name, data in raw do
        local last = math.round(data.Length * data.Rate)
        local clip = {Name = name, Length = data.Length, Loop = data.Loop, Speed = data.Speed, Hit = data.Hit, Rate = data.Rate, Last = last, Joints = {}}
        for _, source in {data.Turn, data.Move} do
            for joint in source do
                if clip.Joints[joint] then continue end
                local turn, move, list = data.Turn[joint], data.Move[joint], {}
                for i = 0, if data.Loop then last - 1 else last do
                    local axis = if turn then vector(turn, i) else Vector3.zero
                    local at = if axis.Magnitude > 1e-6 then CFrame.fromAxisAngle(axis.Unit, axis.Magnitude) else identity
                    list[i + 1] = if move then at + vector(move, i) else at
                end
                clip.Joints[joint] = list
            end
        end
        set[name] = clip
    end
    return set
end

-- Joint -> CFrame at `time` seconds. A joint that is not in it stands as in the rest pose.
function Clips.pose(clip, time, pose)
    pose = pose or {}
    local x = (if clip.Loop then time % clip.Length else math.clamp(time, 0, clip.Length)) * clip.Rate
    local i = math.floor(x)
    local a, b = i, i + 1
    if clip.Loop then a, b = a % clip.Last, b % clip.Last else b = math.min(b, clip.Last) end
    for joint, list in clip.Joints do pose[joint] = list[a + 1]:Lerp(list[b + 1], x - i) end
    return pose
end

local Player = {}
Player.__index = Player
function Clips.player(model, set)
    local motors = {}
    for _, part in model.Rig:GetChildren() do
        local motor = part:FindFirstChild("Motor")
        if motor then motors[part.Name] = motor end
    end
    return setmetatable({Model = model, Set = set, Motors = motors, Time = 0, Rate = 1, Fade = 1, FadeTime = 0, From = {}, Now = {}}, Player)
end
function Player:play(name, fade)
    local clip = assert(self.Set[name], name)
    if self.Clip and fade and fade > 0 then
        self.From, self.Fade, self.FadeTime = table.clone(self.Now), 0, fade
    else
        self.Fade = 1
    end
    self.Clip, self.Time = clip, 0
end
-- Moves on by `dt` seconds. Returns true once an attack has played to its end; it then holds its last pose.
function Player:step(dt)
    local clip = self.Clip
    if not clip then return false end
    self.Time += dt * self.Rate
    if self.Fade < 1 then self.Fade = math.min(1, self.Fade + dt / self.FadeTime) end
    local pose, scale = Clips.pose(clip, self.Time), self.Model:GetScale()
    for joint, motor in self.Motors do
        local at = pose[joint] or identity
        if self.Fade < 1 then
            at = (self.From[joint] or identity):Lerp(at, self.Fade * self.Fade * (3 - 2 * self.Fade))
        end
        pose[joint] = at
        motor.Transform = if scale == 1 then at else at.Rotation + at.Position * scale
    end
    self.Now = pose
    return not clip.Loop and self.Time >= clip.Length
end

return Clips
