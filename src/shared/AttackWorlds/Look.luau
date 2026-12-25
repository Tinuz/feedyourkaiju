-- The light of each world. Clock and Latitude put the sun where it stands in the approved Blender previews.
local Lighting = game:GetService("Lighting")
local rgb = Color3.fromRGB

local Look = {}

-- Air is the haze towards the sun, Decay the haze away from it. A Haze above 2 hides the photo clouds of the sky.
Look.Worlds = {
    Village = {Clock = 15.56, Latitude = 56.6, Brightness = 2.8, Ambient = rgb(118, 130, 152), OutdoorAmbient = rgb(148, 164, 190), ColorShift = rgb(60, 38, 14), Exposure = .04,
        Density = .28, Air = rgb(255, 246, 226), Decay = rgb(190, 226, 250), Haze = 2.2, Glare = .2, Bloom = .25, Saturation = 0, Contrast = .05, Tint = rgb(255, 251, 244)},
    Town = {Clock = 16, Latitude = 58, Brightness = 2.8, Ambient = rgb(120, 128, 152), OutdoorAmbient = rgb(150, 160, 188), ColorShift = rgb(74, 40, 14), Exposure = .05,
        Density = .29, Air = rgb(255, 214, 180), Decay = rgb(255, 190, 176), Haze = 1.7, Glare = .4, Bloom = .25, Saturation = 0, Contrast = .05, Tint = rgb(255, 249, 240)},
    Palmshore = {Clock = 9.83, Latitude = 55, Brightness = 2.8, Ambient = rgb(124, 140, 160), OutdoorAmbient = rgb(152, 172, 198), ColorShift = rgb(44, 32, 14), Exposure = .03,
        Density = .27, Air = rgb(236, 246, 250), Decay = rgb(184, 226, 255), Haze = 2.2, Glare = .1, Bloom = .25, Saturation = 0, Contrast = .05, Tint = rgb(255, 253, 249)},
    Ironhaven = {Clock = 15.83, Latitude = 48.4, Brightness = 2.8, Ambient = rgb(116, 124, 152), OutdoorAmbient = rgb(146, 158, 192), ColorShift = rgb(70, 38, 14), Exposure = .05,
        Density = .27, Air = rgb(255, 206, 176), Decay = rgb(255, 186, 170), Haze = 1.8, Glare = .2, Bloom = .25, Saturation = 0, Contrast = .06, Tint = rgb(255, 249, 241)},
    -- The blue hour: a low violet light, the sky glows pink behind the city.
    NovaPrime = {Clock = 14.42, Latitude = 73.4, Brightness = 1.6, Ambient = rgb(112, 100, 168), OutdoorAmbient = rgb(134, 116, 192), ColorShift = rgb(70, 20, 50), Exposure = .05,
        Density = .33, Air = rgb(255, 130, 190), Decay = rgb(255, 88, 170), Haze = 2.75, Glare = 0, Bloom = .4, Saturation = .06, Contrast = .05, Tint = rgb(248, 228, 255)},
}

local function effect(class: string): any
    local found = Lighting:FindFirstChild("World" .. class)
    if found then return found end
    local made = Instance.new(class)
    made.Name = "World" .. class
    made.Parent = Lighting
    return made
end

function Look.apply(id: string)
    local L = Look.Worlds[id]
    Lighting.ClockTime, Lighting.GeographicLatitude = L.Clock, L.Latitude
    Lighting.Brightness, Lighting.ExposureCompensation = L.Brightness, L.Exposure
    Lighting.Ambient, Lighting.OutdoorAmbient = L.Ambient, L.OutdoorAmbient
    Lighting.ColorShift_Top, Lighting.ColorShift_Bottom = L.ColorShift, Color3.new()
    Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = .35, .1
    Lighting.GlobalShadows, Lighting.ShadowSoftness = true, .15
    Lighting.FogEnd = 100000
    -- Without a Sky object the Atmosphere is not drawn at all.
    local sky = effect("Sky")
    sky.CelestialBodiesShown = false
    local air = effect("Atmosphere")
    air.Density, air.Offset, air.Color, air.Decay, air.Haze, air.Glare = L.Density, 0, L.Air, L.Decay, L.Haze, L.Glare
    local grade = effect("ColorCorrectionEffect")
    grade.Saturation, grade.Contrast, grade.TintColor = L.Saturation, L.Contrast, L.Tint
    local bloom = effect("BloomEffect")
    bloom.Intensity, bloom.Size, bloom.Threshold = L.Bloom, 24, 1.6
end

return Look
