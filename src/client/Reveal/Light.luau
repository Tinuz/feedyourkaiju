-- Light of a reveal, on this player's screen only: moods that replace the day, short flashes, and the lamps
-- of the base that go out. Everything is put back by restore(), whatever happened in between.
local Lighting = game:GetService("Lighting")
local hex = Color3.fromHex
local Light = {}

-- Moods only name what differs from the day the game has.
local moods = {
    -- The light sinks away, shapes stay readable.
    Dim = {Brightness = 1.5, Ambient = hex("4C5678"), OutdoorAmbient = hex("5C6A92"), ExposureCompensation = -.5, Density = .42, Color = hex("7C92B0"), Decay = hex("586C90"), Haze = 3.6, Glare = 0,
        Tint = hex("DEE6FA"), Contrast = .12, Saturation = -.16, Bright = -.01},
    -- Grey and heavy, so that lightning has the only colour.
    Storm = {Brightness = 1.4, Ambient = hex("4A5260"), OutdoorAmbient = hex("66707E"), ExposureCompensation = -.35, Density = .52, Color = hex("7A8694"), Decay = hex("3A4656"), Haze = 6, Glare = 0,
        Tint = hex("DCE8F2"), Contrast = .16, Saturation = -.26, Bright = -.02},
    -- No colour left but the energy.
    Void = {Brightness = 1.35, Ambient = hex("5A5074"), OutdoorAmbient = hex("6C628A"), ExposureCompensation = -.4, Density = .5, Color = hex("8A7EA8"), Decay = hex("5A4A78"), Haze = 5, Glare = 0,
        Tint = hex("E8E0FF"), Contrast = .2, Saturation = -.5, Bright = -.02},
    Ember = {Brightness = 1.6, Ambient = hex("745244"), OutdoorAmbient = hex("8A6654"), ExposureCompensation = -.35, Density = .5, Color = hex("B87E5E"), Decay = hex("8C5038"), Haze = 5, Glare = 0,
        Tint = hex("FFE2CC"), Contrast = .16, Saturation = -.04, Bright = -.02},
    Night = {ClockTime = 0, Brightness = .8, Ambient = hex("323E5E"), OutdoorAmbient = hex("3C4C72"), ExposureCompensation = -.1, Density = .34, Color = hex("34507E"), Decay = hex("22305A"), Haze = 1.8, Glare = 0,
        Tint = hex("DCE8FF"), Contrast = .1, Saturation = -.04, Bright = 0},
    -- A night with every star out: the sky stays black, what stands under it can be seen.
    Starlit = {ClockTime = 0, Brightness = 2, Ambient = hex("8580B4"), OutdoorAmbient = hex("9A96CC"), ExposureCompensation = .2, Density = .3, Color = hex("4A5A96"), Decay = hex("2C3468"), Haze = 1.4, Glare = 0,
        Tint = hex("ECE8FF"), Contrast = .08, Saturation = .04, Bright = .01},
    Dark = {Brightness = .4, Ambient = hex("20263A"), OutdoorAmbient = hex("283048"), ExposureCompensation = -1, Density = .5, Color = hex("323E58"), Decay = hex("242E48"), Haze = 4, Glare = 0,
        Tint = hex("CCDAFF"), Contrast = .18, Saturation = -.14, Bright = -.03},
    -- The day itself, only fuller: for hero shots.
    Hero = {Brightness = 3, ExposureCompensation = .02, Density = .3, Haze = .9, Tint = hex("FFF8EC"), Contrast = .12, Saturation = .12, Bright = 0},
    Gold = {Brightness = 2.7, Ambient = hex("7A6448"), OutdoorAmbient = hex("A88A62"), ExposureCompensation = -.18, Density = .36, Color = hex("F0D49A"), Decay = hex("D8963C"), Haze = 1.9, Glare = .4,
        Tint = hex("FFEFCC"), Contrast = .14, Saturation = .12, Bright = 0},
}
local LIGHT = {"ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "ExposureCompensation"}
local AIR = {"Density", "Color", "Decay", "Haze", "Glare"}

local function mix(a, b, k)
    if typeof(a) == "Color3" then return a:Lerp(b, k) end
    return a + (b - a) * k
end

-- calm: fewer and softer flashes.
function Light.new(calm)
    local air = Lighting:FindFirstChildOfClass("Atmosphere")
    local day = {Tint = Color3.new(1, 1, 1), Contrast = 0, Saturation = 0, Bright = 0}
    for _, key in LIGHT do day[key] = Lighting[key] end
    for _, key in AIR do day[key] = air and air[key] end
    local grade = Instance.new("ColorCorrectionEffect")
    grade.Name = "RevealGrade"
    grade.Parent = workspace.CurrentCamera
    local blur = Instance.new("BlurEffect")
    blur.Name = "RevealBlur"
    blur.Size = 0
    blur.Parent = workspace.CurrentCamera
    local set = table.clone(day)
    local goal, flash, soft, gone = table.clone(day), 0, 0, false
    local rig = {}

    -- Goes from one mood to another. Calls add up: later ones start from what is there already.
    function rig.start()
        for key, value in day do goal[key] = value end
        flash, soft = 0, 0
    end
    function rig.mood(name, k)
        if k <= 0 then return end
        for key, value in day do
            local to = moods[name][key]
            if to == nil then to = value end
            if to == nil then continue end
            -- The sun sets in the west and never runs backwards over the sky.
            if key == "ClockTime" and to < value then to += 24 end
            goal[key] = mix(goal[key], to, k)
        end
    end
    function rig.flash(k) flash = math.max(flash, k) end
    function rig.blur(size) soft = math.max(soft, size) end
    function rig.saturate(x) goal.Saturation += x end
    function rig.expose(x) goal.ExposureCompensation += x end
    -- k: how far the real day is back. A night made by the reveal ends in a quick sunrise.
    function rig.release(k)
        for key, value in day do
            if key == "ClockTime" and goal[key] > value then value += 24 end
            goal[key] = mix(goal[key], value, k)
        end
        flash, soft = flash * (1 - k), soft * (1 - k)
    end
    function rig.gentle() calm = true end
    function rig.apply()
        if gone then return end
        for _, key in LIGHT do
            local value = if key == "ClockTime" then goal[key] % 24 else goal[key]
            if set[key] ~= value then set[key] = value Lighting[key] = value end
        end
        if air then
            for _, key in AIR do
                if set[key] ~= goal[key] then set[key] = goal[key] air[key] = goal[key] end
            end
        end
        grade.TintColor, grade.Contrast, grade.Saturation = goal.Tint, goal.Contrast, goal.Saturation
        -- Never a full white screen: the shapes stay visible in every flash.
        grade.Brightness = goal.Bright + flash * (calm and .07 or .3)
        blur.Size = soft
    end
    function rig.restore()
        if gone then return end
        gone = true
        for _, key in LIGHT do Lighting[key] = day[key] end
        if air then for _, key in AIR do air[key] = day[key] end end
        grade:Destroy()
        blur:Destroy()
    end
    return rig
end

-- Neon and lamps of the own base, nearest to a point last, so they can go out one after the other.
function Light.lamps(modules, center)
    local list = {}
    for _, o in modules and modules:GetDescendants() or {} do
        local part = o:IsA("BasePart") and o or o:IsA("Light") and o.Parent
        if not part or not part:IsA("BasePart") then continue end
        if o:IsA("BasePart") and (o.Material ~= Enum.Material.Neon or o.Transparency > .9) then continue end
        table.insert(list, {o = o, lamp = o:IsA("Light"), color = o.Color, d = (part.Position - center).Magnitude, off = false})
    end
    table.sort(list, function(a, b) return a.d > b.d end)
    local lamps = {}
    -- k: 0 all on, 1 all out.
    function lamps.out(k)
        for i, item in list do
            local off = i <= k * #list
            if off ~= item.off then
                item.off = off
                if item.lamp then item.o.Enabled = not off else item.o.Color = off and item.color:Lerp(Color3.new(.02, .03, .05), .9) or item.color end
            end
        end
    end
    return lamps
end

return Light
