local FX = require(script.Parent.KaijuFX)
local smooth = require(script.Parent.VoltideMotion).smooth
local cyan = Color3.fromRGB(25, 235, 255)
local gold = Color3.fromRGB(255, 183, 41)
local violet = Color3.fromRGB(154, 83, 255)
local white = Color3.fromRGB(228, 254, 255)
local colors = {gold, cyan, violet}
local cues = {
    Crack = {9113959343, 0.51, 1.16},
    Split = {9113959332, 0.53, 0.76},
    Shimmer = {9125635426, 0.25, 1.45},
    Hatch = {820661880, 0.34, 1.31},
    Rise = {94077390731779, 0.32, 1.55},
    Tier = {134821092416328, 0.31, 1.1},
    Stones = {78104881843447, 0.49, 0.8},
    Blast = {133571008896378, 0.42, 1.18},
    Arc = {9125980435, 0.35, 0.92},
    Roar = {9113980319, 0.41, 1},
    Thunder = {6734393210, 0.35, 1.34},
    Ascend = {101937236820642, 0.39, 1.58},
}

-- Reveal time, end time, then the audio cues relative to the reveal.
local events = {
    { hit = 2.15, duration = 4.85, beats = {
        {-1.85, "Crack"}, {-1.18, "Crack"}, {-0.63, "Split"}, {0, "Shimmer"}, {0.25, "Hatch"},
    }},
    { hit = 2.25, duration = 5.1, beats = {
        {-2, "Rise"}, {-1.41, "Arc"}, {-0.15, "Stones"}, {0, "Tier"}, {0.32, "Blast"},
    }},
    { hit = 2.9, duration = 6.45, beats = {
        {-2.6, "Ascend"}, {-1.52, "Arc"}, {-0.12, "Thunder"}, {0, "Blast"}, {0.24, "Roar"}, {0.84, "Shimmer"},
    }},
}

local function bolt(parent, a, b, color, size)
    local prev = a
    for i = 1, 12 do
        local point = a:Lerp(b, i / 12)
        if i < 12 then
            point += Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * size * 0.32
        end
        local segment = FX.makePart(parent, color)
        FX.line(segment, prev, point, size * 0.014)
        FX.fade(segment, 0.32, {Size = Vector3.new(0.02, 0.02, segment.Size.Z)})
        prev = point
    end
end

local function crown(parent, center, radius, color)
    local towardCamera = workspace.CurrentCamera.CFrame.Position - center
    local frame = CFrame.lookAt(center - towardCamera.Unit * radius * 0.62, center)
    for i = 1, 36 do
        local spoke = frame * CFrame.Angles(0, 0, i * math.pi / 18)
        local ray = FX.makePart(parent, if i % 3 == 0 then white else color)
        local length = radius * (if i % 3 == 0 then 0.62 else 0.22)
        ray.Size = Vector3.new(radius * 0.013, length, radius * 0.012)
        ray.CFrame = spoke * CFrame.new(0, radius * 0.49, 0)
        FX.fade(ray, 0.91, {
            CFrame = spoke * CFrame.new(0, radius * 1.49, 0),
            Size = Vector3.new(0.02, length * 0.3, 0.02),
        })
        local band = FX.makePart(parent, color)
        band.Size = Vector3.new(radius * 0.08, radius * 0.021, 0.12)
        band.CFrame = spoke * CFrame.new(0, radius * 0.55, 0)
        FX.fade(band, 1.13, {
            CFrame = spoke * CFrame.new(0, radius, 0),
            Size = Vector3.new(radius * 0.16, 0.03, 0.05),
        })
    end
end

local function create(parent, origin, play)
    local folder = Instance.new("Folder")
    folder.Name = "StageEffects"
    folder.Parent = parent
    local glow = FX.makePart(folder, white)
    glow.Transparency = 1
    glow.Position = origin
    local light = Instance.new("PointLight")
    light.Brightness = 0
    light.Parent = glow
    local stream = {}
    local pieces = {}
    for i = 1, 54 do
        local part = FX.makePart(folder, white)
        part.Transparency = 1
        stream[i] = part
    end

    local function update(index, previous, time, height, finalHeight)
        local event = events[index]
        local t = time - event.hit
        local function crossed(moment)
            return previous - event.hit < moment and t >= moment
        end
        local color = colors[index]
        local center = origin + Vector3.yAxis * height * 0.47
        local charge = smooth(time / event.hit)
        local release = smooth(t / 0.92)
        local strength = charge * (1 - release)
        for _, beat in event.beats do
            if crossed(beat[1]) then play(beat[2]) end
        end
        glow.Position = center
        light.Range = math.min(60, height * 1.6)
        light.Color = color
        light.Brightness = strength * (2 + 5 * math.exp(-math.abs(t) * 7))
        if index == 1 then
            for _, crack in {-1.85, -1.18, -0.63} do
                if crossed(crack) then FX.burst(folder, center, 1.45, gold) end
            end
        elseif index == 2 then
            for _, beat in {-1.52, -0.92, -0.41} do
                if crossed(beat) then
                    FX.shockwave(folder, origin + Vector3.yAxis * 0.25, height, cyan)
                end
            end
        else
            for i = 1, 6 do
                if crossed(-1.85 + i * 0.27) then
                    local strike = origin + Vector3.new(math.cos(i * 2.4), 0, math.sin(i * 2.4)) * 14
                    bolt(folder, strike + Vector3.yAxis * 58, strike, if i % 2 == 0 then violet else cyan, height)
                end
            end
        end

        -- Incoming sparks, double helix or orbiting fragments depending on the event.
        for i, part in stream do
            if strength < 0.01 then
                part.Transparency = 1
                continue
            end
            local progress = (i / 54 + time * 0.65) % 1
            local theta = i * 2.4 + time * (2 + charge * 4)
            local radius = 0.37 + 0.32 * progress
            if index == 2 then
                theta = i * math.pi + progress * 8 + time * 3
                radius = 0.49
            elseif index == 3 then
                theta = i * 2.4 - time * 3
                radius = 0.71 - charge * 0.22
            end
            local offset = Vector3.new(math.cos(theta) * radius, progress - 0.45, math.sin(theta) * radius)
            local length = height * (0.025 + 0.058 * charge)
            local tangent = Vector3.new(-math.sin(theta), if index == 1 then 2 else 0.42, math.cos(theta)).Unit
            local a = center + offset * height * (1 + release)
            FX.line(part, a, a + tangent * length, height * 0.009)
            part.Color = if i % 4 == 0 then white else color
            part.Transparency = 1 - strength * math.sin(progress * math.pi)
        end
        if crossed(0) then
            FX.burst(folder, center, finalHeight * 0.95, color)
            FX.shockwave(folder, origin + Vector3.yAxis * 0.25, finalHeight * 1.15, white)
            if index == 3 then
                bolt(folder, origin + Vector3.yAxis * 87, origin, white, finalHeight)
            end
            for i = 1, 32 do
                local piece = FX.makePart(folder, if i % 3 == 0 then color else cyan)
                if i % 3 ~= 0 and index ~= 3 then
                    piece.Color = Color3.fromRGB(49, 76, 125)
                    piece.Material = Enum.Material.Slate
                end
                local size = finalHeight * (0.024 + 0.04 * math.random())
                piece.Size = Vector3.new(size, size * 1.7, size * 0.47)
                pieces[i] = piece
            end
        end
        if t >= 0 then
            for i, piece in pieces do
                local u = math.clamp(t / (0.9 + (i % 6) * 0.11), 0, 1)
                local dir = Vector3.new(math.cos(i * 2.4), 0, math.sin(i * 2.4))
                local y = (1 - u) * (0.37 + u * (1.7 + i % 4 * 0.42))
                local p = origin + (dir * (0.15 + u * (0.5 + i % 5 * 0.16)) + Vector3.yAxis * y) * finalHeight
                piece.CFrame = CFrame.new(p) * CFrame.Angles(i + 8 * u, i * u, i - 5 * u)
                piece.Transparency = smooth((u - 0.62) / 0.38)
                if u == 1 then
                    piece:Destroy()
                    pieces[i] = nil
                end
            end
        end
        if crossed(0.31) then
            crown(folder, origin + Vector3.yAxis * finalHeight * 0.57, finalHeight * 0.78, color)
            FX.shockwave(folder, origin + Vector3.yAxis * 0.27, finalHeight * 0.93, color)
        end
        if index == 3 and crossed(0.85) then
            FX.burst(folder, center, finalHeight * 0.55, cyan)
            FX.shockwave(folder, origin + Vector3.yAxis * 0.31, finalHeight * 1.4, cyan)
        end
    end
    return update, folder
end

return { create = create, events = events, colors = colors, cues = cues }
