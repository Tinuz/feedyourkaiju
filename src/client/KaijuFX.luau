local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local white = Color3.fromRGB(220, 254, 255)

local function makePart(parent, color)
    local part = Instance.new("Part")
    part.Anchored = true
    part.CanQuery = false
    part.CanCollide = false
    part.CanTouch = false
    part.CastShadow = false
    part.Material = Enum.Material.Neon
    part.Color = color
    part.Parent = parent
    return part
end

local function line(part, a, b, width)
    part.Size = Vector3.new(width, width, (b - a).Magnitude + width * 0.45)
    part.CFrame = CFrame.lookAt((a + b) / 2, b)
end

local function fade(part, duration, goal)
    goal.Transparency = 1
    TweenService:Create(part, TweenInfo.new(duration, Enum.EasingStyle.Quad), goal):Play()
    Debris:AddItem(part, duration + 0.05)
end

local function burst(parent, pos, radius, color)
    local flash = makePart(parent, white)
    flash.Shape = Enum.PartType.Ball
    flash.Size = Vector3.one
    flash.Position = pos
    fade(flash, 0.32, {Size = Vector3.one * radius})
    for i = 1, 21 do
        local angle = i * 2.4
        local dir = Vector3.new(math.cos(angle), math.random() * 1.5, math.sin(angle)).Unit
        local ray = makePart(parent, if i % 3 == 0 then white else color)
        line(ray, pos, pos + dir * radius * 0.45, 0.16)
        fade(ray, 0.26 + math.random() * 0.32, {
            CFrame = ray.CFrame + dir * radius * (0.5 + math.random()),
            Size = Vector3.new(0.03, 0.03, 0.4),
        })
    end
end

local function shockwave(parent, center, radius, color)
    for i = 1, 32 do
        local frame = CFrame.new(center) * CFrame.Angles(0, i * math.pi / 16, 0)
        local part = makePart(parent, color)
        part.Size = Vector3.new(0.45, 0.65, 0.6)
        part.CFrame = frame * CFrame.new(0, 0, -2)
        fade(part, 0.63, {
            Size = Vector3.new(radius * 0.202, 0.08, 0.18),
            CFrame = frame * CFrame.new(0, 0, -radius),
        })
    end
end

local function soundBank(folder, sounds)
    local output = Instance.new("AudioDeviceOutput")
    output.Parent = folder
    local audio = {}
    for name, cue in sounds do
        local player = Instance.new("AudioPlayer")
        player.Name = name
        player.Asset = "rbxassetid://" .. cue[1]
        player.Volume = cue[2]
        player.PlaybackSpeed = cue[3]
        player.Parent = folder
        local wire = Instance.new("Wire")
        wire.SourceInstance = player
        wire.TargetInstance = output
        wire.Parent = player
        audio[name] = player
    end
    local function play(name)
        local player = audio[name]
        player.TimePosition = 0
        player:Play()
    end
    return play
end

return {
    makePart = makePart, line = line, fade = fade,
    burst = burst, shockwave = shockwave, soundBank = soundBank,
}
