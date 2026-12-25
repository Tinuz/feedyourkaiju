-- Timings in seconds. All creature poses use the same local joint axes as Riftbreaker.
-- Its rest is made here and its attacks in RiftbreakerMoves. Its walk is a clip from Blender (tools/kaiju-species/voltide.py):
-- the Hatchling and the Adult step on two legs, the Evolved goes on its fists as well.
local kaiju = game:GetService("ReplicatedStorage"):WaitForChild("FeedYourKaijuShared"):WaitForChild("Kaiju")
local Clips = require(kaiju:WaitForChild("Clips"))
local Strides = require(script.Parent:WaitForChild("Strides"))
local folder = kaiju:WaitForChild("Motion"):WaitForChild("Voltide")
local Body = require(folder:WaitForChild("Body"))
local names = {[2] = "Hatchling", [3] = "Adult", [4] = "Evolved"}
local sin, cos, pi = math.sin, math.cos, math.pi
local function smooth(x)
    x = math.clamp(x, 0, 1)
    return x * x * (3 - 2 * x)
end

local function pose(stage, seconds, charge, reveal)
    if stage == 1 then
        local pulse = math.max(0, sin(seconds * pi)) ^ 8
        local roll = 0.045 * sin(seconds * pi * 2) + pulse * 0.105 + charge * 0.23 * sin(39 * seconds)
        local jump = 0.19 * pulse + charge * 0.42 * math.abs(sin(18 * seconds))
        return { Shell = CFrame.new(0, jump, 0) * CFrame.Angles(roll * 0.6, roll, roll) }
    end

    local young = stage == 2
    local cycle = seconds * 2 * pi / (if young then 3 else 6)
    local breath = sin(2 * cycle)
    local look = sin(cycle)
    local chirp = math.max(0, cos(cycle * 2)) ^ 12
    local roar = reveal + (if young then 0.44 * chirp else 0.35 * math.max(0, -cos(cycle)) ^ 10)
    local spread = 0.06 + 0.035 * breath + 0.44 * reveal
    local swing = (if young then 0.17 else 0.08) * look
    return {
        Chest = CFrame.Angles(0.055 * breath + 0.34 * charge - 0.18 * reveal, 0.08 * look, 0),
        Neck = CFrame.Angles(-0.087 * breath + 0.19 * charge - 0.27 * roar, 0.18 * look, 0),
        Head = CFrame.Angles(-0.15 * roar + 0.05 * cos(cycle), -0.07 * look, (if young then 0.19 else 0.05) * look),
        Jaw = CFrame.Angles(0.06 + 0.045 * breath + 0.44 * math.min(1, roar), 0, 0),
        Tail = CFrame.Angles(0.08 * breath, (if young then 0.49 else 0.3) * sin(cycle - 0.8), 0),
        ArmL = CFrame.Angles(swing - 0.24 * charge, 0, -spread),
        ArmR = CFrame.Angles(-swing - 0.24 * charge, 0, spread),
        ClawL = CFrame.Angles(-0.13 * breath - 0.23 * reveal, -0.08 * look, 0),
        ClawR = CFrame.Angles(0.1 * breath - 0.23 * reveal, 0.08 * look, 0),
    }
end

local clips = {}
-- Its feet follow the ground: metres is how far it has walked, scale how large the model is drawn. way: the angle from
-- its nose to where it is going, for when it walks sideways or back. Gives how many strides it has made; the left foot
-- lands at every whole one and the right foot half a stride later.
local function walk(result, stage, metres, amount, scale, way)
    local clip = clips[stage]
    if not clip then
        clip = Clips.load(require(folder:WaitForChild(names[stage]))).Walk
        clips[stage] = clip
    end
    local strides = metres / (clip.Speed * scale * clip.Length)
    if amount < .002 then return strides end
    local steps = Clips.pose(clip, strides * clip.Length)
    Strides.turn(Body[names[stage]], steps, way or 0)
    for joint, value in steps do result[joint] = (result[joint] or CFrame.identity):Lerp(value, amount) end
    return strides
end

-- The joints of its legs belong to the lower body in the films.
local regions = {Hips = "Base"}
for _, side in {"L", "R"} do
    for _, joint in {"Leg", "Shin", "Foot"} do regions[joint .. side] = "Base" end
end
-- Whole: the walk moves the whole body, so nothing else has to sway along with it.
return { pose = pose, smooth = smooth, walk = walk, short = Strides.short, Whole = true, Regions = regions }
