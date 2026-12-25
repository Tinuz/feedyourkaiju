-- Source meshes for the facility, kept outside Workspace.
--   ServerStorage.FacilityLowPoly  the island and research station set. All meshes share one palette
--                                  texture made from ArtTokens and are authored in studs.
--   ServerStorage.FacilityArchipelago  sea, reef, palms in two parts and everything around the island.
--   ServerStorage.FacilityStation  the charging station: pylons, plates, pipe and converter.
--   ServerStorage.FacilityKit      six plain shapes that take a colour.
-- See tools/facility-art. A missing mesh becomes a plain part with the same bounding box, so the
-- game also runs in a place without the art.
local ServerStorage = game:GetService("ServerStorage")
local Meshes = require(game.ReplicatedStorage.FeedYourKaijuShared.Meshes)
local Sand = require(game.ReplicatedStorage.FeedYourKaijuShared.ArtTokens).Color.Sand
local v = Vector3.new
local Kit = {}

-- Plain shapes in FacilityKit, with their size at scale 1. They have no texture and take a colour.
local nominal = {
    Ring = v(8, .5, 8), TankGlass = v(3.86, 6, 3.86), Gear = v(3.98, 3.97, .7), Sign = v(10, 3.6, .5), SignRim = v(10.7, 4.3, .35),
    Coral01 = v(.26, .28, .26),
}
local round = {Ring = true, TankGlass = true}
local green = {"Palm", "Fern", "Leaf", "Bush", "Tuft", "Vines", "Tree"}
local function isGreen(name)
    for _, word in green do
        if name:find(word) then return true end
    end
    return false
end

local function finish(part, size, at)
    part.Anchored = true
    part.Size = size
    part.CFrame = at
    return part
end
local function source(folder, name)
    local found = ServerStorage:FindFirstChild(folder)
    found = found and found:FindFirstChild(name)
    return found and found:Clone()
end

-- Palette mesh with its foot at `at`. scale is a number or a Vector3.
function Kit.place(name, at, scale)
    local size, offset = Meshes.fit(name, scale)
    -- A sandbank is a flat rock in the colour of sand.
    local part = source("FacilityLowPoly", name == "Dune" and "RockC" or name) or source("FacilityArchipelago", name) or source("FacilityStation", name)
    if not part then
        part = Instance.new("Part")
        part.Name = name
        part.Material = Enum.Material.SmoothPlastic
        part.Color = Color3.fromHex(if isGreen(name) then "65AC3F" else "526A80")
    end
    if Meshes.matte(name) then part.Material = Enum.Material.Plaster end
    if name == "Dune" then
        if part:IsA("MeshPart") then part.TextureID = "" end
        part.Name, part.Color = name, Sand
    end
    return finish(part, size, at * offset)
end

-- Plain shape around its own centre. size is a scale factor or a Vector3 in studs.
function Kit.new(name, size, at, color)
    local final = if typeof(size) == "Vector3" then size else assert(nominal[name], name) * size
    local part = source("FacilityKit", name)
    if part then
        part.Material = Enum.Material.SmoothPlastic
        part.Color = Color3.fromHex(color or "526A80")
        return finish(part, final, at)
    end
    part = Instance.new("Part")
    part.Name = name
    part.Material = Enum.Material.SmoothPlastic
    part.Color = Color3.fromHex(color or "526A80")
    if round[name] then
        part.Shape = Enum.PartType.Cylinder
        return finish(part, v(final.Y, final.X, final.Z), at * CFrame.Angles(0, 0, math.pi / 2))
    end
    return finish(part, final, at)
end

function Kit.size(name) return nominal[name] end
function Kit.loaded() return ServerStorage:FindFirstChild("FacilityLowPoly") ~= nil end
return Kit
