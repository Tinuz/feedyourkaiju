-- Colours of a Kaiju: its strain sets the scales and the energy, its mutation the finish on top. The models are
-- built from flat-coloured parts, so one set of four models carries every look. Tide/Wild is the model as it
-- was made. A new strain or finish needs a row here and in Lineage; a mutation points at one, see MutationRegistry.
local Tween = game:GetService("TweenService")
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local L = require(shared:WaitForChild("Lineage"))
local Looks = {}

-- Colour in the model file -> what that part is.
local roles = {
    ["10172D"] = "Deep", ["19223A"] = "Skin", ["304064"] = "Limb", ["466086"] = "Back", ["4D6CA8"] = "Plate",
    ["8EADE1"] = "Light", ["D5E9FF"] = "Pale", ["00EBFF"] = "Energy", ["FFF6DF"] = "Bone", ["086BFF"] = "Accent", ["A4FFFF"] = "Spark",
}
local strains = {
    Tide = {Deep = "10172D", Skin = "19223A", Limb = "304064", Back = "466086", Plate = "4D6CA8", Light = "8EADE1", Pale = "D5E9FF",
        Energy = "00EBFF", Bone = "FFF6DF", Accent = "086BFF", Spark = "A4FFFF"},
    Rift = {Deep = "1C0F2E", Skin = "2E1846", Limb = "4E3174", Back = "6A47A0", Plate = "8652C8", Light = "BE98F0", Pale = "EBDCFF",
        Energy = "9C1CF0", Bone = "FFF0FA", Accent = "9A3CFF", Spark = "F0C8FF"},
    -- The sky light is blue: a dark brown turns navy, so this skin is redder than it looks in the game.
    Magma = {Deep = "2E1210", Skin = "4E211A", Limb = "6E3526", Back = "8E4630", Plate = "B94C2A", Light = "EE9A66", Pale = "FFDDBE",
        Energy = "FF6414", Bone = "FFF1D8", Accent = "E8401C", Spark = "FFD27A"},
    -- Neon adds blue as well: a mint green would read as Tide.
    Aurora = {Deep = "10261A", Skin = "1A3A26", Limb = "2C5C3A", Back = "3E7E4C", Plate = "4AA45C", Light = "A4E4A0", Pale = "E4FFDC",
        Energy = "3CF03C", Bone = "F8FFE8", Accent = "14C85A", Spark = "CCFFC0"},
}
-- A finish lies over the strain, so the strain stays readable, and a rarer one is louder than a common one.
-- Mix: {colour, how much of it}. Glow: parts that turn neon, and how bright.
local finishes = {
    Wild = {},
    Glowing = {Glow = {Light = .55, Spark = 1}, Mix = {Limb = {"Energy", .12}, Back = {"Energy", .3}, Plate = {"Energy", .45}, Light = {"Energy", 1},
        Pale = {"Energy", .35}, Accent = {"Energy", .35}}},
    Golden = {Mix = {Deep = {"4A2C00", .35}, Skin = {"6A4200", .45}, Limb = {"A86C00", .7}, Back = {"DC9400", .85}, Plate = {"FFB400", .95}, Light = {"FFC820", .95},
        Pale = {"FFDC60", .95}, Bone = {"FFD850", .8}, Accent = {"FFB400", .9}, Spark = {"FFF3C4", .9}}},
    Crystal = {Shine = .28, Mix = {Skin = {"6FA4CE", .3}, Limb = {"9CCBEA", .55}, Back = {"C4E6FA", .74}, Plate = {"DDF4FF", .8}, Light = {"F2FCFF", .85},
        Pale = {"FFFFFF", .9}, Bone = {"E6F8FF", .9}, Accent = {"BFE3FF", .75}, Spark = {"FFFFFF", .9}}},
    Cosmic = {Stars = true, Glow = {Light = 1, Spark = 1}, Mix = {Deep = {"040208", .95}, Skin = {"08040F", .95}, Limb = {"120822", .92},
        Back = {"241040", .9}, Plate = {"3A1C70", .85}, Light = {"Energy", 1}, Pale = {"F0E8FF", .8}, Bone = {"F0E8FF", .8}, Accent = {"7A38FF", .5}, Spark = {"FFFFFF", .8}}},
}

local cache = {}
local function palette(look)
    look = look or "Tide/Wild"
    if cache[look] then return cache[look] end
    local strain, name = L.read(look)
    local base, finish = strains[strain or "Tide"] or strains.Tide, finishes[name or "Wild"] or finishes.Wild
    local set = {Shine = finish.Shine or 0, Stars = finish.Stars, Glow = finish.Glow or {}, Color = {}}
    for role, hex in base do
        local mix = finish.Mix and finish.Mix[role]
        local color = Color3.fromHex(hex)
        if mix then color = color:Lerp(Color3.fromHex(base[mix[1]] or mix[1]), mix[2]) end
        set.Color[role] = Color3.new():Lerp(color, set.Glow[role] or 1)
    end
    cache[look] = set
    return set
end
function Looks.energy(look) return palette(look).Color.Energy end
function Looks.plate(look) return palette(look).Color.Plate end

-- Dresses a clone of one of the Voltide models. fade: seconds, for a Kaiju that changes while you watch.
function Looks.apply(actor, look, fade)
    look = look or "Tide/Wild"
    local set = palette(look)
    for _, part in actor:GetDescendants() do
        if not part:IsA("MeshPart") then continue end
        local role = part:GetAttribute("Role")
        if not role then
            role = roles[part.Color:ToHex():upper()] or ""
            part:SetAttribute("Role", role)
        end
        local color = set.Color[role]
        if not color then continue end
        part.Material = if role == "Energy" or set.Glow[role] then Enum.Material.Neon else Enum.Material.SmoothPlastic
        part.Reflectance = if role == "Energy" or set.Glow[role] then 0 else set.Shine
        if fade then Tween:Create(part, TweenInfo.new(fade, Enum.EasingStyle.Sine), {Color = color}):Play() else part.Color = color end
    end
    -- A Cosmic Kaiju sheds a few slow stars.
    local rig = actor:FindFirstChild("Rig")
    local chest = rig and (rig:FindFirstChild("Chest") or rig:FindFirstChild("Shell"))
    local stars = chest and chest:FindFirstChild("Stars")
    if set.Stars and chest and not stars then
        stars = Instance.new("ParticleEmitter")
        stars.Name = "Stars"
        stars.Shape = Enum.ParticleEmitterShape.Sphere
        stars.Rate = 9
        stars.Lifetime = NumberRange.new(1.6, 2.8)
        stars.Speed = NumberRange.new(.6, 2)
        stars.Rotation = NumberRange.new(0, 90)
        stars.LightEmission = 1
        stars.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.3, 0), NumberSequenceKeypoint.new(1, 1)})
        stars.Color = ColorSequence.new(Color3.new(1, 1, 1), Looks.energy(look))
        stars.Parent = chest
    elseif stars and not set.Stars then
        stars:Destroy()
        stars = nil
    end
    if stars then
        local size = actor:GetExtentsSize()
        stars.Size = NumberSequence.new(math.clamp(size.Y * .03, .2, 1.1))
        stars.Speed = NumberRange.new(size.Y * .06, size.Y * .16)
    end
    actor:SetAttribute("Look", look)
end

return Looks
