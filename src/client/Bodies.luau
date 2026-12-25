-- The body of a species: its models, its growth stages and how it moves. Everything that draws a Kaiju asks
-- here, so a new species is a row in Kaiju/SpeciesRegistry, a folder of models and a motion module beside this one.
-- A motion module gives pose(stage, seconds, charge, reveal) for the joints of its rig, and smooth(x). A joint may also
-- move: those moves are in studs of the model at scale 1, and apply makes them fit the size it is drawn at.
-- What it may give besides, when its body is built another way than Voltide:
--   walk(pose, stage, metres, amount, scale, way)  legs that step instead of a body that sways. way: the angle from its
--                                                  nose to where it goes. May give how many strides it has made.
--   short(way)  how long its steps are in that direction, next to those straight ahead; who counts the metres divides by it
--   Whole     true when that walk moves the whole body, so nothing else has to sway
--   attack(pose, stage, index, t, def, moving)     its own attacks instead of RiftbreakerMoves
--   Regions   joint -> the joint of Voltide it belongs to, for the films
--   Stand, Side, Fit, Label, Aim, Legs, Ring, Shell      measures, see below; Stand and Side may differ per stage
-- One module may move several species: then it gives of(name) and the row in SpeciesRegistry says which Clips.
-- A rig may have a part Mouth, where food goes in, Crown, the top of its head, and Beam, where its storm comes out.
local storage = game:GetService("ReplicatedStorage")
local Content = game:GetService("ContentProvider")
local shared = storage:WaitForChild("FeedYourKaijuShared")
local C = require(shared:WaitForChild("FeedingConfig"))
local Species = require(shared:WaitForChild("Kaiju"):WaitForChild("SpeciesRegistry"))
local Bodies = {}
Bodies.Default = Species.List[1].Id

-- The measures of Voltide. Shell: radius of the flat sides of its egg at a height, measured on the model.
local plain = {Regions = {}, Stand = .42, Side = .4, Fit = 1.469, Label = 33 / 35.9, Aim = .49,
    Shell = {Radius = function(y) return if y < 1.4 then 1.45 + .6 * y / 1.4 elseif y < 2.65 then 2.05 elseif y < 3.9 then 2.05 - .3 * (y - 2.65) else 1.67 - .575 * (y - 3.9) end}}

local cache = {}
function Bodies.of(id)
    local species = Species.ById[id] or Species.ById[Bodies.Default]
    local body = cache[species.Id]
    if not body then
        local motion = require(script.Parent:WaitForChild(species.AnimationSet))
        if motion.of then motion = motion.of(species.Clips) end
        body = {Id = species.Id, Name = species.Name, Stages = species.Stages, Models = storage:WaitForChild(species.Models), Motion = motion, Legs = motion.Legs, Ring = motion.Ring}
        for key, value in plain do body[key] = motion[key] or value end
        cache[species.Id] = body
    end
    return body
end
-- How this body walks, or nothing: a model that was made before its species had legs with joints still sways along.
function Bodies.walk(motion, motors) return if motors.Hips then motion.walk else nil end

-- Height in studs at this growth. size: what its genetics make of it, 1 for a plain one.
function Bodies.height(body, stage, xp, size)
    local spec = body.Stages[stage]
    if stage == 1 then return spec.Height end
    return spec.Height * select(2, C.growth(stage, xp, body.Stages)) * (size or 1)
end

-- Stand or Side of this stage: how far its middle stays from the deck and from the walls, in heights.
function Bodies.room(body, key: string, stage: number): number
    local value = body[key]
    return if type(value) == "table" then value[stage] or plain[key] else value
end

-- A body with joints of its own: puts the turns that the game makes in the joints of Voltide on top of its clip.
local order = {"Chest", "Neck", "Head", "Jaw", "Tail", "ArmL", "ArmR", "ClawL", "ClawR"}
local function own(motors, pose)
    local full, map, down = table.clone(pose.Base), pose.Map, pose.Down
    for _, joint in order do
        local turn = pose[joint]
        if not turn or turn == CFrame.identity then continue end
        local x, y, z = turn:ToEulerAnglesXYZ()
        if joint == "Jaw" and not motors.Jaw then
            -- Jaws that open to the sides, like pliers.
            for side, way in {L = 1, R = -1} do
                if motors["Jaw" .. side] then full["Jaw" .. side] = (full["Jaw" .. side] or CFrame.identity) * CFrame.Angles(0, way * .7 * x, 0) end
            end
            continue
        end
        if x > 0 and joint ~= "Jaw" then x *= down end
        for to, k in map[joint] or {[joint] = 1} do
            if motors[to] then full[to] = (full[to] or CFrame.identity) * CFrame.Angles(x * k, y * k, z * k) end
        end
    end
    return full
end

-- Puts a pose on a rig. motors: joint -> Motor6D. scale: of the model.
function Bodies.apply(motors, pose, scale)
    if pose.Base then pose = own(motors, pose) end
    for joint, value in pose do
        local motor = motors[joint]
        if motor then motor.Transform = if scale == 1 or value.Position == Vector3.zero then value else value.Rotation + value.Position * scale end
    end
end
-- Where food goes in, and lightning comes out unless it has a Beam. offset: from the head in heights, for a rig without a mouth of its own.
function Bodies.mouth(rig, height, offset)
    local mouth = rig:FindFirstChild("Mouth")
    return if mouth then mouth.Position else rig.Head.CFrame:PointToWorldSpace(offset * height)
end

-- The places its storm comes from: an eye, two cannons, or just its mouth.
function Bodies.beams(rig, height, offset)
    local list = {}
    for _, name in {"Beam", "BeamL", "BeamR"} do
        local at = rig:FindFirstChild(name)
        if at then table.insert(list, at.Position) end
    end
    if #list == 0 then list[1] = Bodies.mouth(rig, height, offset) end
    return list
end

-- Fetches the meshes of every species before one is in sight. Without this the first one appears in pieces. first: the
-- species this player sees at once. A species whose models are not in the place is never drawn, so it is skipped.
function Bodies.preload(first)
    local list = {}
    for _, species in Species.List do
        if #Species.missing(species, storage) == 0 then table.insert(list, if species.Id == first then 1 else #list + 1, storage[species.Models]) end
    end
    task.spawn(function() for _, models in list do pcall(Content.PreloadAsync, Content, {models}) end end)
end

return Bodies
