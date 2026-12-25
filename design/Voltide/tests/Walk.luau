-- Does Voltide walk, or does it slide? Runs the real VoltideMotion on the joints of the model, at home and in a raid, in
-- every direction, and measures how far a foot that stands moves over the ground. The first and last 4 percent of a stride do
-- not count: there the foot is on its way down or up. tools/kaiju-species/walk_check.py puts
-- Motion, Bodies and Model in front of this and runs it in an open Studio window. It only calculates: the place stays as it is.
local out, bad = {}, 0
local rad, deg = math.rad, math.deg
local names = {[2] = "Hatchling", [3] = "Adult", [4] = "Evolved"}
-- Speeds: raid at scale 1 (RampageConfig), home (FeedingConfig.Behaviour).
local home, raid = {[2] = 5.8, [3] = 4.4, [4] = 3}, {[3] = 26, [4] = 29}

local function frames(joints, pose)
    local D = {}
    for _, j in joints do
        local at = CFrame.new(table.unpack(j.At))
        local up = if j.Parent then D[j.Parent] else CFrame.identity
        D[j.Name] = up * at * (pose[j.Name] or CFrame.identity) * at:Inverse()
    end
    return D
end

local function run(stage, speed, way, blend)
    local name = names[stage]
    local limbs, joints = Body[name].Limbs, Model[name].Joints
    local heading, dt, metres, short = rad(way), 1 / 60, 0, Motion.short(rad(way))
    local along = CFrame.Angles(0, heading, 0) * Vector3.zAxis
    local slip, low, high, stood, off, before, worst, path = 0, 0, 0, {}, 0, {}, 0, {{}, {}, {}, {}}
    local seconds = 6
    for i = 0, seconds * 60 do
        local place = along * speed * dt * i
        metres = speed * dt * i / short
        local pose = Motion.pose(stage, i * dt, 0, 0)
        local strides = Motion.walk(pose, stage, metres, blend, 1, heading)
        local D = frames(joints, pose)
        for n, limb in limbs do
            local tip = Vector3.new(table.unpack(limb.Tip))
            local last = limb.Chain[#limb.Chain]
            local p = D[last] * tip + place
            -- A foot stands on the height of its ankle at rest, a fist with its lowest point on the ground.
            local floor = if limb.Chain[3] then tip.Y else 0
            local stands = p.Y - floor < .012 * tip.Y + .02
            low, high = math.min(low, p.Y - floor), math.max(high, p.Y - floor)
            if stands then
                stood[n] = (stood[n] or 0) + 1
                table.insert(path[n], {At = p, Stride = strides})
            end
            if not stands or i == seconds * 60 then
                -- One step is over: how fast did it go over the ground while it stood?
                local list = path[n]
                for k = 2, #list do
                    if list[k - 1].Stride > list[1].Stride + .04 and list[k].Stride < list[#list].Stride - .04 then
                        slip = math.max(slip, ((list[k].At - list[k - 1].At) * Vector3.new(1, 0, 1)).Magnitude / dt)
                    end
                end
                path[n] = {}
            end
            if stands and not before[n] and limb.Chain[3] and i > 5 then
                local want = if n == 1 then 0 else .5
                off = math.max(off, math.abs((strides - want + .5) % 1 - .5))
            end
            before[n] = if stands then p else nil
        end
        for _, turn in pose do if turn ~= turn then worst += 1 end end
    end
    local share = 1
    for n in limbs do share = math.min(share, (stood[n] or 0) / (seconds * 60)) end
    return {Slip = slip, Low = low, High = high, Share = share, Off = off, NaN = worst}
end

for stage = 2, 4 do
    for _, case in {{"home", home[stage]}, {"raid", raid[stage]}} do
        if not case[2] then continue end
        local slip, low, high, share, off, broken = 0, 0, math.huge, 1, 0, 0
        for way = -180, 180, 15 do
            local r = run(stage, case[2], way, 1)
            slip, low, high, share, off, broken = math.max(slip, r.Slip), math.min(low, r.Low), math.min(high, r.High), math.min(share, r.Share), math.max(off, r.Off), broken + r.NaN
        end
        -- A few percent of its own speed: nobody sees that. High: every foot really leaves the ground.
        local ok = slip < case[2] * .04 and low > -.05 and high > .03 * Model[names[stage]].Joints[2].At[2] and share > .3 and off < .12 and broken == 0
        if not ok then bad += 1 end
        table.insert(out, ("%s  %-9s %s  %4.1f studs/s in 25 directions: a standing foot moves at most %.3f studs/s, %.3f under the ground, lifts %.2f, stands %d%% of the time, lands %.3f of a stride from the beat")
            :format(if ok then "PASS" else "FAIL", names[stage], case[1], case[2], slip, -low, high, share * 100, off))
    end
end
-- Without the turned steps the same measurement has to fail, or it proves nothing.
local real = Motion.walk
Motion.walk = function(pose, stage, metres, amount, scale) return real(pose, stage, metres * Motion.short(rad(90)), amount, scale, 0) end
local control = run(3, home[3], 90, 1).Slip
Motion.walk = real
if control < 1 then bad += 1 end
table.insert(out, ("%s  control: without turned steps a foot slides %.1f studs/s when it goes sideways"):format(if control < 1 then "FAIL" else "PASS", control))
-- A model from before the legs has no Hips: it must sway as before, and its metres must count as they did.
local old = Bodies.walk(Motion, {Base = true, Chest = true}) == nil and Bodies.walk(Motion, {Hips = true}) == Motion.walk
    and Bodies.walk({}, {Hips = true}) == nil and math.abs(Motion.short(0) - 1) < 1e-6
if not old then bad += 1 end
table.insert(out, (if old then "PASS" else "FAIL") .. "  a model without legs keeps the old way of moving")
-- Standing still changes nothing.
local rest, same = Motion.pose(3, 2, 0, 0), true
local pose = Motion.pose(3, 2, 0, 0)
Motion.walk(pose, 3, 12, 0, 1, 0)
for joint, value in pose do if rest[joint] ~= value then same = false end end
if not same then bad += 1 end
table.insert(out, (if same then "PASS" else "FAIL") .. "  standing still leaves the pose alone")
table.insert(out, 1, if bad == 0 then "ALL PASS" else bad .. " FAILED")
return table.concat(out, "\n")
