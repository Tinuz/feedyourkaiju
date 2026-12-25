-- Turns the steps of a walk clip. A clip walks straight ahead, but at home a Kaiju keeps its eyes on the deck while it
-- goes sideways or back. Without this its feet would slide over the ground there. Every foot keeps its rhythm and only
-- the way it goes is turned; knee and hip follow from where the foot is, so it stands exactly where it should.
--   Strides.turn(body, pose, way)
-- body: one stage of Motion/<Name>/Body.json. Joints: place of Hips and Chest. Limbs: Chain (two joints, or three with a
-- foot), At (their places), Tip (what stands on the ground), Mid (how far in front of its place at rest the middle of its
-- step lies), Up (the joint it hangs on). All in studs at scale 1.
-- pose: joint -> CFrame of the clip, changed in place. way: angle in radians from its nose to where it is going.
local Strides = {}
local cf, identity = CFrame.new, CFrame.identity
local function v(list) return Vector3.new(list[1], list[2], list[3]) end

-- The shortest turn that brings direction a to direction b.
local function between(a, b)
    a, b = a.Unit, b.Unit
    local axis = a:Cross(b)
    if axis.Magnitude < 1e-6 then return identity end
    return CFrame.fromAxisAngle(axis.Unit, math.atan2(axis.Magnitude, a:Dot(b)))
end
-- What a joint does to the points of the rest pose, and back to what its motor needs.
local function world(up, at, turn) return up * cf(at) * turn * cf(-at) end
local function motor(up, at, now) return cf(-at) * up:Inverse() * now * cf(at) end

-- How long a step is in that direction: sideways it takes shorter ones, or its feet would cross. Who counts the metres
-- divides by this, so that it takes more of them.
function Strides.short(way) return 1 - .55 * math.abs(math.sin(way)) end

function Strides.turn(body, pose, way)
    if math.abs(way) < .02 then return end
    local up = {Hips = world(identity, v(body.Joints.Hips), pose.Hips or identity)}
    up.Chest = world(up.Hips, v(body.Joints.Chest), pose.Chest or identity)
    local turn, short = CFrame.Angles(0, way, 0), Strides.short(way)
    for _, limb in body.Limbs do
        local from, chain = up[limb.Up], limb.Chain
        local hip, knee, tip = v(limb.At[1]), v(limb.At[2]), v(limb.Tip)
        local upper = world(from, hip, pose[chain[1]] or identity)
        local lower = world(upper, knee, pose[chain[2]] or identity)
        local h, k, a = from * hip, upper * knee, lower * tip
        local move = a - tip
        local mid = Vector3.zAxis * limb.Mid
        local goal = tip + mid + turn * ((move - mid) * Vector3.new(1, 0, 1) * short) + Vector3.yAxis * move.Y
        local l1, l2 = (k - h).Magnitude, (a - k).Magnitude
        local line = goal - h
        local far = math.clamp(line.Magnitude, math.abs(l1 - l2) * 1.02 + .001, (l1 + l2) * .9995)
        local e = line.Unit
        -- The knee stays on the side where the clip has it.
        local out = (k - h) - e * (k - h):Dot(e)
        local x = (l1 * l1 - l2 * l2 + far * far) / (2 * far)
        local k2, a2 = h + e * x + out.Unit * math.sqrt(math.max(0, l1 * l1 - x * x)), h + e * far
        local up2 = cf(h) * between(k - h, k2 - h) * cf(-h) * upper
        local low2 = cf(k2) * between(a - k, a2 - k2) * cf(-k) * lower
        pose[chain[1]], pose[chain[2]] = motor(from, hip, up2), motor(up2, knee, low2)
        if chain[3] then
            local ankle = v(limb.At[3])
            -- The foot stays as flat as it was and only moves along.
            pose[chain[3]] = motor(low2, ankle, cf(a2 - a) * world(lower, ankle, pose[chain[3]] or identity))
        end
    end
end

return Strides
