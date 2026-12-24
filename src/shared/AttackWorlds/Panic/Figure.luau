-- A person with loose limbs: ten parts and a mouth, posed by code.
-- A pose is a list of angles. Bones are the frames of the joints; the parts hang on them. There is no Humanoid and no
-- joint object, so sixty people cost no more than their pictures.
local Figure = {}

local cos, sin, abs, max, min = math.cos, math.sin, math.abs, math.max, math.min
local angles, new = CFrame.Angles, CFrame.new

-- The order of bones and parts.
Figure.Bones = {"Torso", "Head", "ArmL", "ForeL", "ArmR", "ForeR", "ThighL", "ShinL", "ThighR", "ShinR"}
local PIECE = {"Torso", "Head", "Arm", "Fore", "Arm", "Fore", "Thigh", "Shin", "Thigh", "Shin"}
Figure.Types = 10
-- Measures of the skeleton of the kit people (tools/world-art/kitpeople.py), for a person of 1.7 studs.
local HIP = .79

-- Numbers of a pose. Angles in radians: a leg or arm swings forward with a negative number, a knee bends with a
-- positive one and an elbow with a negative one.
local BOB, LEAN, ROLL, TWIST, NOD, LOOK, TILT = 1, 2, 3, 4, 5, 6, 7
local AL, OL, EL, AR, OR, ER, TL, KL, TR, KR = 8, 9, 10, 11, 12, 13, 14, 15, 16, 17
Figure.Size = 17

function Figure.empty(): {number}
    return table.create(17, 0)
end

-- Poses ---------------------------------------------------------------------------------------------------------------
local Pose = {}

function Pose.stand(p, t, seed)
    local w = sin(t * 1.3 + seed)
    p[BOB], p[LEAN], p[ROLL], p[TWIST] = -.012 + .006 * sin(t * 2.6 + seed), .02, .035 * w, .1 * sin(t * .5 + seed)
    p[NOD], p[LOOK], p[TILT] = .05 * sin(t * .9 + seed * 2), .75 * sin(t * .42 + seed * 3) * sin(t * .23 + seed), .04 * w
    p[AL], p[OL], p[EL] = .05 * w, -.09, -.18
    p[AR], p[OR], p[ER] = -.05 * w, .09, -.18
    p[TL], p[KL], p[TR], p[KR] = -.04 - .05 * w, .06 + .05 * w, -.04 + .05 * w, .06 - .05 * w
end

-- Talks with the hands.
function Pose.chat(p, t, seed)
    Pose.stand(p, t, seed)
    local turn = max(0, sin(t * .55 + seed * 2))
    local a, b = sin(t * 4.1 + seed), sin(t * 3.3 + seed * 1.7)
    p[AL], p[OL], p[EL] = -.55 * turn + .12 * a * turn, -.16 - .1 * turn, -.35 - 1.1 * turn - .25 * b * turn
    local other = max(0, -sin(t * .55 + seed * 2)) * .8
    p[AR], p[OR], p[ER] = -.5 * other, .14 + .1 * other, -.3 - 1.2 * other + .3 * a * other
    p[NOD], p[LOOK] = .1 * sin(t * 2.2 + seed) * turn, .22 * sin(t * .7 + seed)
end

function Pose.walk(p, phase, seed)
    local s, c = sin(phase), cos(phase)
    p[BOB], p[LEAN], p[ROLL], p[TWIST] = -.02 + .035 * abs(c), .05, .035 * s, .14 * s
    p[NOD], p[LOOK], p[TILT] = -.03, .3 * sin(phase * .11 + seed), -.02 * s
    p[AL], p[OL], p[EL] = .55 * s, -.08, -.3 - .16 * (1 - s)
    p[AR], p[OR], p[ER] = -.55 * s, .08, -.3 - .16 * (1 + s)
    p[TL], p[KL] = -.52 * s, .1 + .75 * max(0, c)
    p[TR], p[KR] = .52 * s, .1 + .75 * max(0, -c)
end

-- Four ways to run for your life: arms in the air, elbows pumping, hands on the head, reaching ahead.
function Pose.run(p, phase, seed, style)
    local s, c = sin(phase), cos(phase)
    p[BOB], p[LEAN], p[ROLL], p[TWIST] = -.05 + .11 * abs(c), .3, .06 * s, .2 * s
    p[NOD], p[LOOK], p[TILT] = -.16, 0, .05 * s
    p[TL], p[KL] = -.25 - .95 * s, .35 + 1.35 * max(0, c)
    p[TR], p[KR] = -.25 + .95 * s, .35 + 1.35 * max(0, -c)
    if style == 1 then
        local w = phase * 1.35 + seed
        p[AL], p[OL], p[EL] = -2.75 + .45 * sin(w), -.3 - .25 * cos(w * .8), -.35 - .35 * sin(w * 1.3)
        p[AR], p[OR], p[ER] = -2.75 + .45 * sin(w + 2.1), .3 + .25 * cos(w * .8 + 1), -.35 - .35 * sin(w * 1.3 + 2)
        p[LEAN] = .16
    elseif style == 2 then
        p[AL], p[OL], p[EL] = 1.15 * s, -.12, -1.55
        p[AR], p[OR], p[ER] = -1.15 * s, .12, -1.55
        p[LEAN] = .38
    elseif style == 3 then
        p[AL], p[OL], p[EL] = -2.35 + .08 * s, -.42, -2.15
        p[AR], p[OR], p[ER] = -2.35 - .08 * s, .42, -2.15
        p[LEAN], p[NOD] = .42, .2
    else
        p[AL], p[OL], p[EL] = -1.45 + .3 * s, -.1, -.25 - .2 * s
        p[AR], p[OR], p[ER] = -1.45 - .3 * s, .1, -.25 + .2 * s
        p[LEAN] = .3
    end
end

-- Frozen, head up, one arm pointing. raise runs from 0 to 1.
function Pose.gape(p, t, seed, raise)
    Pose.stand(p, t * .4, seed)
    p[LEAN], p[NOD], p[LOOK], p[TWIST] = -.1 * raise, -.55 * raise, 0, 0
    if seed % 3 < 1.2 then
        p[AR], p[OR], p[ER] = -1.75 * raise + .05 * sin(t * 11), .1, -.1
    elseif seed % 3 < 2 then
        p[AL], p[OL], p[EL] = -2.2 * raise, -.35 * raise, -2.2 * raise
        p[AR], p[OR], p[ER] = -2.2 * raise, .35 * raise, -2.2 * raise
    else
        p[TL], p[TR] = p[TL] + .3 * raise, p[TR] - .2 * raise
        p[AL], p[AR], p[EL], p[ER] = -.5 * raise, -.5 * raise, -1.4 * raise, -1.4 * raise
    end
end

-- Down on the haunches with the arms over the head, shaking.
function Pose.cower(p, t, seed)
    local w = sin(t * 23 + seed) * .025
    p[BOB], p[LEAN], p[ROLL], p[TWIST] = -.36, .75 + w, w, 0
    p[NOD], p[LOOK], p[TILT] = .35, .25 * sin(t * 1.7 + seed), w
    p[AL], p[OL], p[EL] = -2.5, -.35, -2.05 + w
    p[AR], p[OR], p[ER] = -2.5, .35, -2.05 - w
    p[TL], p[KL], p[TR], p[KR] = -1.75, 2.35, -1.55, 2.3
end

-- Half up again after a fall. up runs from 0 (all fours) to 1 (standing, dizzy).
function Pose.rise(p, t, seed, up)
    local k = 1 - up
    local w = sin(t * 5 + seed) * .16 * up
    p[BOB], p[LEAN], p[ROLL], p[TWIST] = -.42 * k, 1.15 * k + .1, w, w
    p[NOD], p[LOOK], p[TILT] = -.4 * k + .1, sin(t * 6 + seed) * .4 * up, w
    p[AL], p[OL], p[EL] = -1.3 * k, -.15 - .5 * up, -.2
    p[AR], p[OR], p[ER] = -1.1 * k, .15 + .5 * up, -.2
    p[TL], p[KL], p[TR], p[KR] = -1.5 * k, 1.9 * k + .1, -.7 * k, 1.7 * k + .1
end

-- In the air without a body of its own: everything trails and flaps.
function Pose.flail(p, t, seed)
    local a, b = sin(t * 13 + seed), sin(t * 11 + seed * 2)
    p[BOB], p[LEAN], p[ROLL], p[TWIST] = 0, -.2, 0, 0
    p[NOD], p[LOOK], p[TILT] = -.4, .4 * a, .2 * b
    p[AL], p[OL], p[EL] = -2.2 + .8 * a, -.6, -.4 - .4 * b
    p[AR], p[OR], p[ER] = -2.2 + .8 * b, .6, -.4 - .4 * a
    p[TL], p[KL], p[TR], p[KR] = -.6 + .7 * b, .6 + .4 * a, -.4 - .7 * b, .6 - .4 * a
end

Figure.Pose = Pose

function Figure.mix(into: {number}, from: {number}, to: {number}, t: number)
    for i = 1, 17 do into[i] = from[i] + (to[i] - from[i]) * t end
end

-- Bones ---------------------------------------------------------------------------------------------------------------
-- root: the ground between the feet, +Z is ahead. Writes ten joint frames into bones.
function Figure.bones(bones: {CFrame}, root: CFrame, p: {number}, scale: number)
    local s = scale
    local hip = root * new(0, (HIP + p[BOB]) * s, 0)
    local torso = hip * angles(p[LEAN], p[TWIST], p[ROLL])
    bones[1] = torso
    bones[2] = torso * new(0, .586 * s, 0) * angles(p[NOD], p[LOOK], p[TILT])
    local arm = torso * new(-.181 * s, .53 * s, 0) * angles(p[AL], 0, p[OL])
    bones[3] = arm
    bones[4] = arm * new(0, -.321 * s, 0) * angles(p[EL], 0, 0)
    arm = torso * new(.181 * s, .53 * s, 0) * angles(p[AR], 0, p[OR])
    bones[5] = arm
    bones[6] = arm * new(0, -.321 * s, 0) * angles(p[ER], 0, 0)
    local lean = p[LEAN] * .25
    local leg = hip * new(-.1 * s, 0, 0) * angles(p[TL] + lean, 0, 0)
    bones[7] = leg
    bones[8] = leg * new(0, -.38 * s, 0) * angles(p[KL], 0, 0)
    leg = hip * new(.1 * s, 0, 0) * angles(p[TR] + lean, 0, 0)
    bones[9] = leg
    bones[10] = leg * new(0, -.38 * s, 0) * angles(p[KR], 0, 0)
end

local MOUTH, SHUT = new(0, .125, .13), new(0, .15, .02)

-- Eleven parts of one type of person, and where each hangs on its bone. glow: colour of a band of light round the chest,
-- for a city where it is always night.
function Figure.new(people: Instance, kind: number, scale: number, parent: Instance, glow: Color3?)
    local parts, offsets = {}, {}
    local function add(name: string, bone: CFrame)
        local source = people:FindFirstChild(name) :: BasePart
        local part = source:Clone()
        local offset = source:GetAttribute("Offset") :: CFrame
        part.Size *= scale
        table.insert(parts, part)
        table.insert(offsets, bone * (new(offset.Position * scale) * offset.Rotation))
        part.Parent = parent
    end
    for _, piece in PIECE do add(("P%d_%s"):format(kind, piece), CFrame.identity) end
    add("Mouth", CFrame.identity)
    if glow then
        for _, b in {{Vector3.new(.44, .1, .34), Vector3.new(0, .4, 0)}, {Vector3.new(.26, .07, .3), Vector3.new(0, .79, .03)}} do
            local band = Instance.new("Part")
            band.Name = "Band"
            band.Anchored, band.CanCollide, band.CanQuery, band.CanTouch, band.CastShadow = true, false, false, false, false
            band.Material, band.Color, band.Size = Enum.Material.Neon, glow, b[1] * scale
            band.Parent = parent
            table.insert(parts, band)
            table.insert(offsets, new(b[2] * scale))
        end
    end
    return {Parts = parts, Offsets = offsets, Scale = scale, Kind = kind,
        Open = new(MOUTH.Position * scale) * offsets[11], Shut = new(SHUT.Position * scale) * offsets[11]}
end

-- Writes the frames of all parts into frames, from place first on.
function Figure.dress(rig, bones: {CFrame}, frames: {CFrame}, first: number, scream: boolean)
    local offsets = rig.Offsets
    for i = 1, 10 do frames[first + i - 1] = bones[i] * offsets[i] end
    frames[first + 10] = bones[2] * (if scream then rig.Open else rig.Shut)
    for i = 12, #offsets do frames[first + i - 1] = bones[1] * offsets[i] end
end

return Figure
