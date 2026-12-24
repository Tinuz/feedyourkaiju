-- How the eight Kaiju of the redesign move: horned ape, scarab, angler, bird, crab, tree, watcher and machine. Their
-- rest, walk and attacks are clips made in Blender (tools/kaiju-species/strikes.py and the <name>kaiju.py beside it).
-- The game and the films turn the joints of Voltide on top of that. These bodies are built in other ways: a crab has no
-- neck, an ape walks on its arms. So a pose here comes in two parts: Base, what the clip does to its own joints, and next
-- to it the small turns under the names of Voltide. Map says where each of those goes; Bodies.apply puts them together.
local kaiju = game:GetService("ReplicatedStorage"):WaitForChild("FeedYourKaijuShared"):WaitForChild("Kaiju")
local Clips = require(kaiju:WaitForChild("Clips"))
local Voltide = require(script.Parent:WaitForChild("VoltideMotion"))
local rot = CFrame.Angles
local names = {[2] = "Hatchling", [3] = "Adult", [4] = "Evolved"}
local pace = {[2] = 1.35, [3] = 1, [4] = .8}
local attacks = {"Attack", "Slam", "Storm"}
local joints = {"Chest", "Neck", "Head", "Jaw", "Tail", "ArmL", "ArmR", "ClawL", "ClawR"}
local none = {}

-- Map: joint of Voltide -> {own joint = how much of the turn}. Left out: the joint of the same name, if it has one.
-- Down: how much is left of a turn that bends down, for a body that carries its head low.
-- Ring: a leg in the lagoon, from thin to wide, when it stands guard.
local kinds = {
    Mammalian = {Map = {Chest = {Neck = .5}, ArmL = none, ArmR = none, ClawL = none, ClawR = none, Tail = none}, Down = .7, Ring = {2.4, 6}},
    Insectoid = {Map = {}, Down = .6, Ring = {.9, 3.4}},
    Aquatic = {Map = {Chest = {Neck = .4}, ArmL = {FinL = .5}, ArmR = {FinR = .5}, ClawL = none, ClawR = none}, Down = .35, Ring = {2.4, 6}},
    Avian = {Map = {ArmL = {WingL = .6}, ArmR = {WingR = .6}, ClawL = none, ClawR = none}, Ring = {1.6, 5}},
    Crustacean = {Map = {Neck = {Chest = .35}, Head = {Chest = .3, EyeL = .5, EyeR = .5}}, Down = .3, Ring = {.9, 3.4}},
    Botanical = {Map = {Tail = none}, Ring = {2.2, 5.6}},
    Alien = {Map = {Chest = {Head = .6}, Neck = {Head = .5}, Head = {Head = .3, Eye = .6}}, Ring = {1.8, 5}},
    Biomechanical = {Map = {Neck = {Head = .6}}, Ring = {2.4, 6}},
}

-- Which part of Voltide a joint belongs to, for the films.
local parts = {{"^Hips$", "Base"}, {"^Leg", "Base"}, {"^Shin", "Base"}, {"^Foot", "Base"}, {"^Tail%d", "Tail"}, {"^Whip", "Tail"}, {"^Jaw[LR]$", "Jaw"},
    {"^Eye", "Head"}, {"^Lure$", "Head"}, {"^Petal", "Neck"}, {"^Cannon", "Chest"}, {"^Fin", "Chest"},
    {"^Hand([LR])$", "Claw"}, {"^Pinch([LR])$", "Claw"}, {"^Wing([LR])$", "Arm"}, {"^Wing%d([LR])$", "Claw"}}
local regions = setmetatable({}, {__index = function(self, joint)
    local found = joint
    for _, part in parts do
        local side = string.match(joint, part[1])
        if side then
            found = part[2] .. (if side == "L" or side == "R" then side else "")
            break
        end
    end
    self[joint] = found
    return found
end})

return {of = function(name)
    local kind, folder = kinds[name], kaiju:WaitForChild("Motion"):WaitForChild(name)
    local Body = require(folder:WaitForChild("Body"))
    local Motion = {smooth = Voltide.smooth, Regions = regions, Legs = Body, Ring = kind.Ring}
    local smooth = Voltide.smooth

    local sets = {}
    local function clip(stage, id)
        local set = sets[stage]
        if not set then
            set = Clips.load(require(folder:WaitForChild(names[stage])))
            sets[stage] = set
        end
        return set[id]
    end
    -- Its feet and hips. They go on walking when it strikes on the move.
    local function leg(joint) return regions[joint] == "Base" end

    function Motion.pose(stage, seconds, charge, reveal)
        if stage == 1 then return Voltide.pose(1, seconds, charge, reveal) end
        local pose = {Base = Clips.pose(clip(stage, "Idle"), seconds * pace[stage]), Map = kind.Map, Down = kind.Down or 1}
        for _, joint in joints do pose[joint] = CFrame.identity end
        if charge ~= 0 or reveal ~= 0 then
            pose.Chest = rot(.24 * charge - .18 * reveal, 0, 0)
            pose.Neck = rot(.14 * charge - .2 * reveal, 0, 0)
            pose.Head = rot(-.12 * reveal, 0, 0)
            pose.Jaw = rot(.5 * reveal, 0, 0)
            pose.ArmL, pose.ArmR = rot(-.2 * reveal, 0, -.4 * reveal), rot(-.2 * reveal, 0, .4 * reveal)
        end
        return pose
    end

    -- Its feet follow the ground: metres is how far it has walked, scale how large the model is drawn.
    function Motion.walk(pose, stage, metres, amount, scale)
        if amount < .002 then return end
        local walk, base = clip(stage, "Walk"), pose.Base
        for joint, value in Clips.pose(walk, metres / (walk.Speed * scale) * walk.Length) do
            base[joint] = (base[joint] or CFrame.identity):Lerp(value, amount)
        end
    end

    -- The three attacks of RampageConfig. The blow of a clip lands at the moment the server counts it.
    function Motion.attack(pose, stage, index, t, def, moving)
        local blow, base = clip(stage, attacks[index]), pose.Base
        local at = if t < def.Wind then blow.Hit * math.max(0, t) / def.Wind
            else blow.Hit + (blow.Length - blow.Hit) * (t - def.Wind) / (def.Duration - def.Wind)
        local weight = smooth(t / .06) * (1 - smooth((t - def.Duration + .1) / .1))
        for joint, value in Clips.pose(blow, at) do
            base[joint] = (base[joint] or CFrame.identity):Lerp(value, if leg(joint) then weight * (1 - moving) else weight)
        end
    end

    -- Its room in the habitat per stage, in heights: a long animal stands further from the deck, a wide one from the walls.
    -- Its nose may reach over the lawn in front of the deck as far as that of Voltide does.
    Motion.Stand, Motion.Side = {}, {}
    for stage, id in names do
        local size = Body[id]
        Motion.Stand[stage] = math.max(.36, size.Front / size.Height - .19)
        Motion.Side[stage] = size.Side / size.Height + .04
    end
    -- Skeleton of the Evolved next to that of the Adult, for the film in which one grows out of the other.
    Motion.Fit = Body.Evolved.Hips / Body.Adult.Hips
    return Motion
end}
