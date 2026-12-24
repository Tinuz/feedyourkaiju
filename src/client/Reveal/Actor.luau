-- A copy of the Kaiju that plays in a reveal. The sequence decides every frame where it stands, how it holds
-- itself, how much energy each part of its body has and which parts are there. Sizes are always the real ones.
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local C = require(shared:WaitForChild("FeedingConfig"))
local Bodies = require(script.Parent.Parent.Bodies)
local Looks = require(script.Parent.Parent.Looks)
local angles = CFrame.Angles
local black = Color3.new()
local white = Color3.new(1, 1, 1)
local Actor = {}
-- The parts of a body as the films name them.
local regions = {"Base", "Tail", "Chest", "Neck", "Head", "Jaw", "ArmL", "ArmR", "ClawL", "ClawR"}

-- Extra angles on top of the ordinary motion, per joint. Positive x bends forward and down.
Actor.Poses = {
    Roar = {Chest = {-.24}, Neck = {-.3}, Head = {-.24}, Jaw = {.6}, Tail = {-.12}, ArmL = {-.1, 0, -.62}, ArmR = {-.1, 0, .62}, ClawL = {-.35}, ClawR = {-.35}},
    Hunch = {Chest = {.4}, Neck = {.32}, Head = {.34}, Jaw = {-.08}, ArmL = {.2, 0, .2}, ArmR = {.2, 0, -.2}, Tail = {.12}},
    Sky = {Chest = {-.16}, Neck = {-.4}, Head = {-.34}, Jaw = {.1}},
    Power = {Chest = {-.1, .14}, Neck = {.17, -.06}, Head = {.38, -.05}, Jaw = {.1}, ArmL = {-.12, 0, -.42}, ArmR = {-.2, 0, .42}, ClawL = {-.2}, ClawR = {-.2}, Tail = {-.05, .25}},
    Down = {Neck = {.22}, Head = {.3}},
    -- Small things a newborn does.
    Left = {Neck = {0, .42}, Head = {0, .3, -.16}},
    Tilt = {Head = {-.05, 0, .42}, Neck = {0, 0, .14}},
    Peep = {Neck = {-.24}, Head = {-.3}, Jaw = {.62}, Chest = {-.14}, ArmL = {-.2, 0, -.5}, ArmR = {-.2, 0, .5}},
    ClawOut = {ArmR = {-.55, 0, .28}, ClawR = {-.4}, ArmL = {-.2, 0, -.18}},
}

function Actor.new(parent, stage, height, look, species)
    local body = Bodies.of(species)
    local spec, motion = body.Stages[stage], body.Motion
    local model = body.Models[spec.Model]:Clone()
    model.Name = "RevealKaiju"
    model:ScaleTo(height / spec.Height)
    Looks.apply(model, look)
    local rig = model.Rig
    local motors, items = {}, {}
    for _, p in rig:GetChildren() do motors[p.Name] = p:FindFirstChild("Motor") end
    for _, part in model:GetDescendants() do
        if not part:IsA("MeshPart") then continue end
        part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
        local joint = part.Name:match("_(%w+)$")
        local root = rig:FindFirstChild(joint)
        -- The films name the joints of Voltide. A joint that only another body has goes along with one of those.
        joint = body.Regions[joint] or joint
        table.insert(items, {part = part, joint = joint, role = part:GetAttribute("Role"), color = part.Color, material = part.Material,
            root = root, size = part.Size, rest = root and root.CFrame:ToObjectSpace(part.CFrame), grown = 1, shine = part.Reflectance})
    end
    local actor = {kind = body, model = model, stage = stage, height = height, look = look, rig = rig, items = items}
    local energy, dark, tone = {}, {}, nil
    local dirty = true

    function actor.place(at) model:PivotTo(at) end
    -- poses: {{pose, how much}, ...} on top of breathing at moment `time`.
    function actor.pose(time, poses, charge, stiff)
        local pose = motion.pose(stage, time, charge or 0, 0)
        -- A body with joints of its own: its clip comes to rest here, the poses of the film go on top.
        if stiff and pose.Base then
            for key, value in pose.Base do pose.Base[key] = CFrame.identity:Lerp(value, 1 - stiff) end
        end
        for key, value in pose do
            if typeof(value) ~= "CFrame" then continue end
            if stiff then value = CFrame.identity:Lerp(value, 1 - stiff) end
            for _, p in poses or {} do
                local a = p[1][key]
                if a and p[2] ~= 0 then value *= angles((a[1] or 0) * p[2], (a[2] or 0) * p[2], (a[3] or 0) * p[2]) end
            end
            pose[key] = value
        end
        Bodies.apply(motors, pose, model:GetScale())
    end
    -- Energy of one joint, or of the whole body: 0 is out, 1 is normal, 2 is white-hot.
    function actor.energy(level, joint)
        if joint then
            if energy[joint] ~= level then energy[joint] = level dirty = true end
        else
            for name in motors do actor.energy(level, name) end
            for _, name in regions do actor.energy(level, name) end
        end
    end
    -- Darkens the body: 1 leaves only an outline and the energy. color: into stone or light instead of black.
    -- joints: only these, so a change can climb up the body.
    function actor.body(k, color, joints)
        for _, joint in joints or regions do
            if dark[joint] ~= k or tone ~= color then dark[joint], tone, dirty = k, color, true end
        end
    end
    -- Shows or hides joints. No joint: everything.
    function actor.show(on, joints)
        for _, item in items do
            if not joints or table.find(joints, item.joint) then
                local a = on and 0 or 1
                if item.part.LocalTransparencyModifier ~= a then item.part.LocalTransparencyModifier = a end
            end
        end
    end
    function actor.ghost(alpha)
        for _, item in items do item.part.Transparency = alpha end
    end
    -- Lets the plates, horns and claws of these joints grow out of the body. k: 0 to 1, more is allowed.
    -- all: the whole limb instead of only the hard parts.
    local hard = {Plate = true, Light = true, Pale = true, Energy = true, Accent = true, Spark = true, Bone = true}
    function actor.grow(k, joints, all)
        k = math.max(k, .02)
        for _, item in items do
            if not item.root or joints and not table.find(joints, item.joint) or not all and not hard[item.role] then continue end
            if math.abs(item.grown - k) < .004 and not (k == 1 and item.grown ~= 1) then continue end
            item.grown = k
            item.part.Size = item.size * k
            -- Only Position moves a welded part by itself. Setting its CFrame would drag the whole body along.
            item.part.Position = item.root.CFrame * (item.rest.Position * k)
        end
    end
    -- Takes one part off the model and puts it anywhere in the world, for a shell that opens.
    function actor.move(name, place, big)
        for _, item in items do
            if item.part.Name ~= name then continue end
            if not item.free then
                item.free = true
                for _, weld in item.part:GetDescendants() do if weld:IsA("WeldConstraint") then weld:Destroy() end end
                item.part.Anchored = true
            end
            item.part.Size = item.size * (big or 1)
            item.part.CFrame = place
        end
    end
    -- Where a part sits within its joint, and its colour.
    function actor.rest(name)
        for _, item in items do if item.part.Name == name then return item.rest, item.color end end
    end
    -- The outermost point of a joint in a direction of the world: the end of a tail, the points of the horns.
    function actor.tip(joint, way)
        local best, far
        for _, item in items do
            if item.joint ~= joint then continue end
            local at, half = item.part.CFrame, item.part.Size / 2
            local point = at.Position
            for axis, size in {[at.XVector] = half.X, [at.YVector] = half.Y, [at.ZVector] = half.Z} do
                point += axis * (size * .75 * math.sign(axis:Dot(way)))
            end
            if not far or point:Dot(way) > far then best, far = point, point:Dot(way) end
        end
        return best or rig[joint].Position
    end
    function actor.only(names)
        for _, item in items do
            local a = table.find(names, item.part.Name) and 0 or 1
            if item.part.LocalTransparencyModifier ~= a then item.part.LocalTransparencyModifier = a end
        end
    end
    -- A whole other size, for the moment it reaches its real height.
    function actor.scale(to)
        if math.abs(to - actor.height) < .001 then return end
        local ratio = to / actor.height
        actor.height = to
        model:ScaleTo(to / spec.Height)
        for _, item in items do
            item.size *= ratio
            if item.rest then item.rest = CFrame.new(item.rest.Position * ratio) * item.rest.Rotation end
        end
    end
    function actor.at(joint, x, y, z) return rig[joint].CFrame * Vector3.new(x or 0, y or 0, z or 0) end
    local glow
    function actor.outline(color, alpha)
        if alpha >= 1 then if glow then glow.Enabled = false end return end
        if not glow then
            glow = Instance.new("Highlight")
            glow.FillTransparency = 1
            glow.DepthMode = Enum.HighlightDepthMode.Occluded
            glow.Parent = model
        end
        glow.Enabled = true
        glow.OutlineColor, glow.OutlineTransparency = color, alpha
    end
    -- Writes energy and body colours, only when they changed.
    function actor.paint()
        if not dirty then return end
        dirty = false
        for _, item in items do
            local color, material, shine = item.color, item.material, item.shine
            if item.role == "Energy" or item.material == Enum.Material.Neon then
                local x = energy[item.joint] or 1
                if x < .06 then color, material = item.color:Lerp(black, .86), Enum.Material.SmoothPlastic
                elseif x <= 1 then color = black:Lerp(item.color, x)
                else color = item.color:Lerp(white, math.min(1, x - 1)) end
            else
                local k = dark[item.joint] or 0
                if k > 0 then color, shine = item.color:Lerp(tone or black, k), item.shine * (1 - k) end
            end
            if item.now ~= color then item.now = color item.part.Color = color end
            if item.stuff ~= material then item.stuff = material item.part.Material = material end
            if item.gloss ~= shine then item.gloss = shine item.part.Reflectance = shine end
        end
    end
    function actor.destroy() model:Destroy() end
    model.Parent = parent
    return actor
end

return Actor
