-- The light of the island (art pass P-V01): a low sun over the sea and a cool sky. It belongs to the place, so the films and
-- the attacks, which take it away for a while, give back exactly this.
local Lighting = game:GetService("Lighting")
local a = require(game.ReplicatedStorage.FeedYourKaijuShared.ArtTokens).Color
local old = {}
local function set(thing, key, value)
    local now = thing[key]
    if type(now) == "number" and math.abs(now - value) < 1e-4 then return end
    if now ~= value then
        table.insert(old, ("%s.%s was %s"):format(thing.Name, key, tostring(now)))
        thing[key] = value
    end
end
for key, value in {
    LightingStyle = Enum.LightingStyle.Realistic,
    ClockTime = 15.3, GeographicLatitude = 49, Brightness = 2.58, ExposureCompensation = -.015,
    Ambient = a.Basalt:Lerp(a.Dusk, .25), OutdoorAmbient = a.Shelf:Lerp(a.Haze, .34),
    ColorShift_Top = a.Clay:Lerp(Color3.new(), .6), ColorShift_Bottom = Color3.new(),
    GlobalShadows = true, ShadowSoftness = .24, EnvironmentDiffuseScale = .61, EnvironmentSpecularScale = .6,
} do set(Lighting, key, value) end
for class, values in {
    Atmosphere = {Density = .282, Offset = .13, Color = a.Haze:Lerp(a.Foam, .27), Decay = a.Sky:Lerp(a.Rim, .65), Haze = 1.18, Glare = .14},
    BloomEffect = {Enabled = true, Threshold = 1.49, Intensity = .19, Size = 24},
    ColorCorrectionEffect = {Enabled = true, Contrast = .07, Saturation = .038, Brightness = .008, TintColor = a.Paper:Lerp(a.Ceramic, .38)},
    SunRaysEffect = {Enabled = true, Intensity = .045, Spread = .73},
} do
    local thing = Lighting:FindFirstChildOfClass(class)
    if not thing then
        thing = Instance.new(class)
        thing.Name = class:gsub("Effect$", "")
        thing.Parent = Lighting
    end
    for key, value in values do set(thing, key, value) end
end
return #old == 0 and "light is right" or "light set: " .. table.concat(old, "; ")
