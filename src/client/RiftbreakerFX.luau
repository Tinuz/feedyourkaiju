local FX = require(script.Parent.KaijuFX)
local makePart, line = FX.makePart, FX.line
local burst, shockwave = FX.burst, FX.shockwave

local cyan = Color3.fromRGB(17, 211, 255)
local white = Color3.fromRGB(220, 254, 255)
local blue = Color3.fromRGB(45, 80, 255)
local spark = Color3.fromRGB(255, 195, 91)
local sounds = {
    Swing = {6241709963, 0.53, 0.72},
    Impact = {82235785832022, 0.67, 0.76},
    Crunch = {9125467298, 0.75, 0.65},
    Growl = {9113980319, 0.36, 1.16},
    Charge = {9125980435, 0.55, 0.94},
    Blast = {77174423806230, 0.54, 1},
    Thunder = {6734393210, 0.38, 1.12},
}


local function trail(folder, part, p, q)
    local ribbon = Instance.new("Trail")
    local function attach(position)
        local a = Instance.new("Attachment")
        a.Position = position
        a.Parent = part
        folder.Destroying:Once(function() a:Destroy() end)
        return a
    end
    ribbon.Attachment0 = attach(p)
    ribbon.Attachment1 = attach(q)
    ribbon.Color = ColorSequence.new(white, cyan)
    ribbon.Transparency = NumberSequence.new(0.12, 1)
    ribbon.LightEmission = 1
    ribbon.Lifetime = 0.23
    ribbon.FaceCamera = true
    ribbon.Enabled = false
    ribbon.Parent = folder
    return ribbon
end

local function create(rig)
    local folder = Instance.new("Folder")
    folder.Name = "RiftbreakerFX"
    folder.Parent = workspace
    local play = FX.soundBank(folder, sounds)

    local left = trail(folder, rig.ClawL, Vector3.new(-1, -3, 7), Vector3.new(-1, -8, 11))
    local right = trail(folder, rig.ClawR, Vector3.new(1, -3, 4), Vector3.new(1, -8, 6))
    local jaws = trail(folder, rig.Jaw, Vector3.new(-1, -1.6, 4), Vector3.new(1, -1.6, 4))
    local transient = Instance.new("Folder")
    transient.Name = "Lightning"
    transient.Parent = folder
    local pool = {}
    local used = 0
    local function segment(a, b, width, color, transparency)
        used += 1
        local part = pool[used]
        if not part then
            part = makePart(transient, color)
            pool[used] = part
        end
        line(part, a, b, width)
        part.Color = color
        part.Transparency = transparency
    end
    local function arc(a, b, amplitude, width, color, seed)
        local prev = a
        for i = 1, 10 do
            local point = a:Lerp(b, i / 10)
            if i < 10 then
                point += Vector3.new(math.noise(seed, i), math.noise(seed, i + 13), math.noise(seed, i + 30)) * amplitude
            end
            segment(prev, point, width, color, 0.04)
            prev = point
        end
    end
    local orb = makePart(transient, white)
    orb.Shape = Enum.PartType.Ball
    orb.Transparency = 1
    local light = Instance.new("PointLight")
    light.Color = cyan
    light.Range = 35
    light.Brightness = 0
    light.Parent = orb

    local function storm(time, mouth, target, impact)
        local charge = math.min(1, time / impact)
        local seed = math.floor(time * 20) * 0.43
        local radius = charge * (4 + 0.38 * math.sin(time * 44))
        orb.Transparency = 0.08
        orb.Size = Vector3.one * math.max(0.1, radius)
        orb.Position = mouth
        light.Brightness = charge * 2.4
        for i = 1, 3 do
            local spine = rig.Chest.CFrame:PointToWorldSpace(Vector3.new(0, 14 - 2 * i, -3 * i))
            arc(spine, mouth, 5, 0.16 * charge, if i == 2 then white else cyan, seed + i)
        end
        if time < impact then
            for i = 1, 3 do
                local angle = time * 8 + i * math.pi * 2 / 3
                local offset = Vector3.new(math.cos(angle), math.sin(angle), 0.35) * (9 - 5 * charge)
                arc(mouth + offset, mouth, 2, 0.11, cyan, seed + i * 3)
            end
        else
            local width = math.min(1, (2.65 - time) * 4)
            segment(mouth, target, 1.48 * width, white, 0)
            segment(mouth, target, 2.7 * width, cyan, 0.57)
            segment(mouth, target, 4.1 * width, blue, 0.84)
            for i = 1, 3 do
                arc(mouth, target, 10, 0.25 * width, if i == 1 then white else cyan, seed + 2.3 * i)
            end
            local fork = target + Vector3.new(4, 21, -2)
            arc(target + Vector3.new(9, 54, -3), fork, 13, 0.55, cyan, seed)
            arc(fork, target, 8, 0.68, white, seed + 0.5)
            for i = 1, 3 do
                local theta = i * 2.094 + math.floor(time * 6)
                local offset = Vector3.new(math.cos(theta), 0, math.sin(theta)) * 13
                arc(fork, target + offset, 6, 0.16, cyan, seed + i)
            end
        end
    end

    local function update(index, previous, time, hit)
        local function crossed(at)
            return previous < at and time >= at
        end
        local function ground(point)
            return Vector3.new(point.X, rig.Base.Position.Y + 0.28, point.Z)
        end
        local mouth = rig.Head.CFrame:PointToWorldSpace(Vector3.new(0, -2, 7.6))
        local target = ground(rig.Base.CFrame:PointToWorldSpace(Vector3.new(0, 0, 53)))
        left.Enabled = index == 3 and time > 0.5 and time < hit + 0.05
        right.Enabled = left.Enabled or (index == 1 and time > 0.23 and time < 0.65)
        jaws.Enabled = index == 2 and time > 0.31 and time < 0.57
        if crossed(0) then
            if index == 4 then play("Charge") end
            if index == 2 or index == 4 then play("Growl") end
        end
        if (index == 1 or index == 3) and crossed(hit - 0.22) then play("Swing") end
        if crossed(hit) then
            if index == 1 then
                play("Impact")
                burst(folder, rig.ClawR.CFrame:PointToWorldSpace(Vector3.new(1, -7, 6)), 5, cyan)
            elseif index == 2 then
                play("Crunch")
                burst(folder, mouth, 4, spark)
            elseif index == 3 then
                play("Impact")
                play("Thunder")
                for side, claw in {[-1] = rig.ClawL, [1] = rig.ClawR} do
                    local tip = Vector3.new(0.075 * side, -2.47, 2.33 - 0.58 * side) / 0.28
                    local point = ground(claw.CFrame:PointToWorldSpace(tip))
                    burst(folder, point, 9, cyan)
                    shockwave(folder, point, 18, cyan)
                end
            else
                play("Blast")
                play("Thunder")
                burst(folder, mouth, 9, white)
                burst(folder, target, 16, cyan)
                shockwave(folder, target, 32, cyan)
            end
        end
        if index == 4 then
            used = 0
            if time < 2.65 then
                storm(time, mouth, target, hit)
                if crossed(1.94) or crossed(2.42) then
                    burst(folder, target, 12, white)
                    shockwave(folder, target, 24, blue)
                end
            else
                orb.Transparency = 1
                light.Brightness = 0
            end
            for i = used + 1, #pool do pool[i].Transparency = 1 end
        end
    end
    return update, folder
end

return create
