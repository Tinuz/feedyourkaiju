-- Local rotations in degrees, relative to each Motor6D's bind pose.
local function pose(pitch, yaw, roll)
    return CFrame.Angles(math.rad(pitch), math.rad(yaw or 0), math.rad(roll or 0))
end

local function lift(angle, spread, elbow, rightAngle)
    return {
        ArmL = pose(angle, 0, -spread), ArmR = pose(rightAngle or angle, 0, spread),
        ClawL = pose(elbow), ClawR = pose(elbow),
    }
end

local function stance(chest, neck, head, jaw, tail, arms)
    arms.Chest = chest
    arms.Neck = neck
    arms.Head = head
    arms.Jaw = pose(jaw)
    arms.Tail = pose(0, tail)
    return arms
end

local moves = {
    {
        name = "Claw Rift", impact = 0.43, duration = 1.12,
        frames = {
            {0.26, stance(pose(-8, 24), pose(8, -17), pose(-6), 13, -24, {
                ArmR = pose(-48, 30, 43), ClawR = pose(-19),
                ArmL = pose(12, 4, -11), ClawL = pose(-18),
            })},
            {0.43, stance(pose(15, -16), pose(-6, 9), pose(4), 22, 8, {
                ArmR = pose(-54, -24, 5), ClawR = pose(-15, -16),
                ArmL = pose(14, 0, -22), ClawL = pose(7),
            })},
            {0.58, stance(pose(21, -32), pose(-10, 17), pose(-5), 6, 27, {
                ArmR = pose(-22, -53, -8), ClawR = pose(-4, -20),
                ArmL = pose(18, 0, -30), ClawL = pose(-12),
            })},
        },
    },
    {
        name = "Fang Snap", impact = 0.52, duration = 1.22,
        frames = {
            {0.29, stance(pose(-10), pose(-17), pose(11), 38, 17, lift(8, 16, -14))},
            {0.45, stance(pose(25), pose(18), pose(-25), 36, -7, lift(10, 24, 8))},
            {0.52, stance(pose(31), pose(12), pose(-23), -5, -12, lift(6, 23, 12))},
            {0.66, stance(pose(28, -9), pose(9), pose(-21, -12), -4, -19, lift(0, 20, 7))},
        },
    },
    {
        name = "Quake Slam", impact = 0.82, duration = 1.87,
        frames = {
            {0.49, stance(pose(-17), pose(5), pose(-9), 23, 15, lift(-100, 24, -23))},
            {0.61, stance(pose(-13), pose(13), pose(8), 27, 11, lift(-98, 21, -16))},
            -- The left claw extends farther forward, so both hands need different contact angles.
            {0.82, stance(pose(48), pose(-16), pose(-13), 12, -6, lift(-36, 2, -4, -28))},
            {1.01, stance(pose(45), pose(-12), pose(-16), 6, -8, lift(-33, 2, -6, -25))},
        },
    },
    {
        name = "Stormbreuk", impact = 1.45, duration = 3.85,
        frames = {
            {0.44, stance(pose(13), pose(12), pose(8), 4, -16, lift(-17, 4, -25))},
            {1.24, stance(pose(-13), pose(-18), pose(-12), 32, 24, lift(-18, 38, -7))},
            {1.45, stance(pose(20), pose(9), pose(-14), 28, 4, lift(8, 33, 12))},
            {1.61, stance(pose(15), pose(4), pose(-5), 31, -8, lift(14, 39, 9))},
            {2.54, stance(pose(21), pose(5), pose(-12), 29, -17, lift(11, 33, 11))},
            {2.81, stance(pose(26), pose(10), pose(-11), 12, -6, lift(4, 17, 2))},
        },
    },
}

-- The redesigned Adult and Evolved carry their claws lower and further forward than the first Riftbreaker, for which the
-- angles above were made. With these on top their claws strike the ground and do not sink into it. In degrees, from the
-- frame of the blow on; measured in tools/kaiju-species/voltide.py.
local less = {
    [3] = {["Quake Slam"] = {Chest = -7}},
    [4] = {
        ["Claw Rift"] = {Chest = -12, Neck = 8, ArmL = -22, ClawL = -11},
        ["Quake Slam"] = {Chest = -28, Neck = 2, Head = 1, ArmL = 10, ArmR = 2, ClawL = -4, ClawR = -4},
        ["Stormbreuk"] = {Chest = -12, Neck = -10, ArmL = -20, ArmR = -20, ClawL = -7, ClawR = -7},
    },
}
local stages = {}
-- The moves of one growth stage, in the same order.
local function of(stage)
    if not less[stage] then return moves end
    if stages[stage] then return stages[stage] end
    local list = {}
    for i, move in moves do
        local own, change = table.clone(move), less[stage][move.name]
        if change then
            own.frames = {}
            for n, key in move.frames do
                local joints = table.clone(key[2])
                if key[1] >= move.impact then
                    for joint, pitch in change do joints[joint] = pose(pitch) * joints[joint] end
                end
                own.frames[n] = {key[1], joints}
            end
        end
        list[i] = own
    end
    stages[stage] = list
    return list
end

local function apply(move, motors, time)
    local previousTime, previous = 0, {}
    local nextTime, target = move.duration, {}
    for _, key in move.frames do
        if key[1] > time then
            nextTime, target = key[1], key[2]
            break
        end
        previousTime, previous = key[1], key[2]
    end
    local alpha = math.clamp((time - previousTime) / (nextTime - previousTime), 0, 1)
    alpha = alpha * alpha * (3 - 2 * alpha)
    for name, motor in motors do
        local idle = motor.Transform
        motor.Transform = (previous[name] or idle):Lerp(target[name] or idle, alpha)
    end
end

return { moves = moves, apply = apply, of = of }
