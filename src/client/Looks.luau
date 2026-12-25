-- Colours of a Kaiju: its strain sets the scales and the energy, its mutation the finish on top. The models are
-- built from flat-coloured parts, so one set of four models carries every look. Tide/Wild is the model as it
-- was made. Species with colours of their own keep most of them in every strain. A new strain or finish needs a row here and in Lineage; a mutation points at one, see MutationRegistry.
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
-- The colours of a species that was not painted in the blue of Tide. As Tide it wears these; another strain takes over its
-- energy and tints the rest, so that a crab stays a crab.
local own = {
    Voltide = {Deep = "0A131A", Skin = "173B46", Limb = "285967", Back = "17242F", Plate = "3A5163", Light = "82939E", Pale = "93A4AF", Energy = "00D9FF", Bone = "E6DECB", Accent = "1FB4DE", Spark = "BFFFFF"},
    Basalgor = {Deep = "120C0A", Skin = "3A241B", Limb = "573626", Back = "211512", Plate = "5B5F6B", Light = "8A7A68", Pale = "A89A86", Energy = "FF8A1E", Bone = "E3D5BC", Accent = "FF8A1E", Spark = "FFE9C0"},
    Scarabrax = {Deep = "09060F", Skin = "2B1D3D", Limb = "402C54", Back = "160F20", Plate = "6A5280", Light = "9A86A0", Pale = "CBBAD0", Energy = "B4FF2E", Bone = "CBBAD0", Accent = "41631A", Spark = "F6FFD2"},
    Lanthorn = {Deep = "050A12", Skin = "12273D", Limb = "1F465C", Back = "0B1626", Plate = "3D6072", Light = "6C8E94", Pale = "A7C6C0", Energy = "2BFF9E", Bone = "DDE6DC", Accent = "17806F", Spark = "E9FFF8"},
    Razorok = {Deep = "120A0E", Skin = "2D242C", Limb = "5E2433", Back = "2D242C", Plate = "575364", Light = "8C7458", Pale = "B9A78C", Energy = "FF3355", Bone = "E3D3B4", Accent = "A81F45", Spark = "FFE3DC"},
    Krakshell = {Deep = "12070A", Skin = "38161D", Limb = "5E2428", Back = "38161D", Plate = "94504A", Light = "B59A7E", Pale = "CDB596", Energy = "2FE6D0", Bone = "E4D2B4", Accent = "2FE6D0", Spark = "E6FFFB"},
    Eldroot = {Deep = "0D0906", Skin = "382A1F", Limb = "584331", Back = "382A1F", Plate = "71604A", Light = "2C4423", Pale = "BBA87F", Energy = "FFC93A", Bone = "BBA87F", Accent = "5B8538", Spark = "FFF3C8"},
    Oculon = {Deep = "070B12", Skin = "1E383D", Limb = "37595A", Back = "1E383D", Plate = "8A93A0", Light = "6E9A8E", Pale = "C9CFCB", Energy = "E05CFF", Bone = "C9CFCB", Accent = "7B2E9E", Spark = "FBE3FF"},
    Cyberox = {Deep = "080A0E", Skin = "35242C", Limb = "573B40", Back = "171C23", Plate = "4E5A66", Light = "87939C", Pale = "C6BCA6", Energy = "2F7DFF", Bone = "D9CEB4", Accent = "A5683A", Spark = "DCEBFF"},
}
local TINT, KEEP = .42, {Bone = true, Pale = true}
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
local function palette(look, species)
    look = look or "Tide/Wild"
    local key = if own[species] then look .. "/" .. species else look
    if cache[key] then return cache[key] end
    local strain, name = L.read(look)
    local base = strains[strain or "Tide"] or strains.Tide
    if own[species] then
        local tint = if base == strains.Tide then nil else base
        base = table.clone(own[species])
        if tint then
            for role, hex in base do
                base[role] = if role == "Energy" or role == "Accent" or role == "Spark" then tint[role]
                    elseif KEEP[role] then hex else Color3.fromHex(hex):Lerp(Color3.fromHex(tint[role]), TINT):ToHex()
            end
        end
    end
    local finish = finishes[name or "Wild"] or finishes.Wild
    local set = {Shine = finish.Shine or 0, Stars = finish.Stars, Glow = finish.Glow or {}, Color = {}}
    for role, hex in base do
        local mix = finish.Mix and finish.Mix[role]
        local color = Color3.fromHex(hex)
        if mix then color = color:Lerp(Color3.fromHex(base[mix[1]] or mix[1]), mix[2]) end
        set.Color[role] = Color3.new():Lerp(color, set.Glow[role] or 1)
    end
    cache[key] = set
    return set
end
-- species: without one it is Voltide, as in every save from before there were more.
function Looks.energy(look, species) return palette(look, species or "Voltide").Color.Energy end
function Looks.plate(look, species) return palette(look, species or "Voltide").Color.Plate end

-- Dresses a clone of a model. Its attribute Species, set by the installer, says whose colours it has. fade: seconds,
-- for a Kaiju that changes while you watch.
function Looks.apply(actor, look, fade)
    look = look or "Tide/Wild"
    local species = actor:GetAttribute("Species")
    local set = palette(look, species)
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
        stars.Color = ColorSequence.new(Color3.new(1, 1, 1), Looks.energy(look, species))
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
