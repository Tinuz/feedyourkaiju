-- Keeps the light of the island while an attacked world has its own (AttackWorlds/Look), and gives it back afterwards.
local Lighting = game:GetService("Lighting")
local Daylight = {}
local KEEP = {"ClockTime", "GeographicLatitude", "Brightness", "ExposureCompensation", "Ambient", "OutdoorAmbient", "ColorShift_Top", "ColorShift_Bottom",
    "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "GlobalShadows", "ShadowSoftness", "FogEnd", "FogStart", "FogColor"}

function Daylight.take()
    local day = {Set = {}, Away = {}}
    for _, key in KEEP do day.Set[key] = (Lighting :: any)[key] end
    -- Only one sky and one atmosphere can hang at a time, and the glow of the island is not that of a city.
    for _, thing in Lighting:GetChildren() do
        if thing:IsA("PostEffect") or thing:IsA("Sky") or thing:IsA("Atmosphere") then
            table.insert(day.Away, thing)
            thing.Parent = nil
        end
    end
    return day
end

function Daylight.give(day)
    for _, thing in Lighting:GetChildren() do if thing.Name:find("^World") then thing:Destroy() end end
    for key, value in day.Set do (Lighting :: any)[key] = value end
    for _, thing in day.Away do thing.Parent = Lighting end
end

return Daylight
