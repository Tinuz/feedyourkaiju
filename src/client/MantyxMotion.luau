-- How Mantyx moves. It stands on six legs that really step, so its rest, its walk and its attacks are clips made in
-- Blender with the model (tools/kaiju-species/mantyx.py). On top of those come the same small turns that Voltide gets:
-- the joints that both have carry the same names. See Bodies for what a motion module may give.
local kaiju = game:GetService("ReplicatedStorage"):WaitForChild("FeedYourKaijuShared"):WaitForChild("Kaiju")
local Clips = require(kaiju:WaitForChild("Clips"))
local folder = kaiju:WaitForChild("Motion"):WaitForChild("Mantyx")
local Body = require(folder:WaitForChild("Body"))
local sin, pi, rot = math.sin, math.pi, CFrame.Angles
local names = {[2] = "Hatchling", [3] = "Adult", [4] = "Evolved"}
local Motion = {}

local function smooth(x)
    x = math.clamp(x, 0, 1)
    return x * x * (3 - 2 * x)
end
Motion.smooth = smooth

local sets = {}
local function clip(stage, name)
    local set = sets[stage]
    if not set then
        set = Clips.load(require(folder:WaitForChild(names[stage])))
        sets[stage] = set
    end
    return set[name]
end

-- Joints that other code turns, whether a clip moves them or not.
local shared = {"Chest", "Neck", "Head", "Jaw", "Tail", "ArmL", "ArmR", "ClawL", "ClawR"}
function Motion.pose(stage, seconds, charge, reveal)
    if stage == 1 then
        -- Something with many legs turns around in there: two short twitches, then it lies still again.
        local beat = seconds % 2.6
        local twitch = math.max(0, sin(beat * pi / .42)) * (if beat < .84 then 1 else 0)
        local roll = .03 * sin(seconds * pi * 1.4) + twitch * .09 * sin(seconds * 31) + charge * .23 * sin(39 * seconds)
        return {Shell = CFrame.new(0, .1 * twitch + charge * .42 * math.abs(sin(18 * seconds)), 0) * rot(roll, twitch * .16 + roll, roll * .7)}
    end
    local pose = Clips.pose(clip(stage, "Idle"), seconds * (if stage == 2 then 1.35 elseif stage == 3 then 1 else .8))
    for _, joint in shared do pose[joint] = pose[joint] or CFrame.identity end
    if charge ~= 0 or reveal ~= 0 then
        pose.Chest *= rot(.24 * charge - .18 * reveal, 0, 0)
        pose.Neck *= rot(.14 * charge - .2 * reveal, 0, 0)
        pose.Head *= rot(-.12 * reveal, 0, 0)
        pose.Jaw *= rot(.5 * reveal, 0, 0)
        pose.ArmL *= rot(-.3 * reveal, 0, -.4 * reveal)
        pose.ArmR *= rot(-.3 * reveal, 0, .4 * reveal)
    end
    return pose
end

-- Its feet follow the ground: metres is how far it has walked, scale how large the model is drawn, so no foot slides
-- at any speed or size. amount: 0 stands, 1 walks.
function Motion.walk(pose, stage, metres, amount, scale)
    if amount < .002 then return end
    local walk = clip(stage, "Walk")
    for joint, value in Clips.pose(walk, metres / (walk.Speed * scale) * walk.Length) do
        pose[joint] = (pose[joint] or CFrame.identity):Lerp(value, amount)
    end
end

-- The three attacks of RampageConfig. The blow of a clip lands at the moment the server counts it. moving: how much it
-- still walks; then the legs go on with that and only the upper body strikes.
local attacks = {"Attack", "Slam", "Storm"}
local legs = {Hips = true}
for n = 1, 3 do for _, side in {"L", "R"} do legs["Leg" .. n .. side], legs["Shin" .. n .. side] = true, true end end
function Motion.attack(pose, stage, index, t, def, moving)
    local blow = clip(stage, attacks[index])
    local at = if t < def.Wind then blow.Hit * math.max(0, t) / def.Wind
        else blow.Hit + (blow.Length - blow.Hit) * (t - def.Wind) / (def.Duration - def.Wind)
    local weight = smooth(t / .06) * (1 - smooth((t - def.Duration + .1) / .1))
    for joint, value in Clips.pose(blow, at) do
        pose[joint] = (pose[joint] or CFrame.identity):Lerp(value, if legs[joint] then weight * (1 - moving) else weight)
    end
end

-- Which part of the body a joint belongs to for the films, that think in the joints both species have.
Motion.Regions = {Hips = "Base", Tail2 = "Tail", JawL = "Jaw", JawR = "Jaw"}
for joint in legs do Motion.Regions[joint] = "Base" end
-- In the habitat: how far its middle stays from the deck and from the side walls, in heights. Its head and blades reach
-- further forward than those of Voltide, and its legs stand wider.
Motion.Stand, Motion.Side = .5, .46
-- Skeleton of the Evolved next to that of the Adult, for the film in which one grows out of the other.
Motion.Fit = Body.Evolved.Hips / Body.Adult.Hips
-- Where the last shot of that film looks, in heights: high enough for the whole crown.
Motion.Aim = .55
-- The label of a Titan hangs above its horns.
Motion.Label = .82
-- Knee and foot of every leg of a stage, to know where they go through the water.
Motion.Legs = Body

-- The egg: ten sides, three ribs and a lid that comes off at Edge. Radius of the flat sides at a height.
local rings = {{0, 1.35}, {.45, 1.6}, {.95, 2.02}, {1.5, 1.86}, {2.05, 2.16}, {2.7, 1.92}, {3.15, 2.08}, {3.9, 1.78}, {4.3, 1.78}, {4.85, 1.34}, {5.1, 1.26}, {5.62, .5}, {6.4, .4}}
Motion.Shell = {Radius = function(y)
    for i = 2, #rings do
        local a, b = rings[i - 1], rings[i]
        if y <= b[1] then return a[2] + (b[2] - a[2]) * math.clamp((y - a[1]) / (b[1] - a[1]), 0, 1) end
    end
    return .4
end}

return Motion
