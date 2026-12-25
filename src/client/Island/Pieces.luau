-- The shapes of the island scenery (art pass P-V01): stones, plants, water, equipment, the volcano and the waterfront.
-- tools/island-art puts them in ReplicatedStorage.IslandArt; IslandShapes.json holds the size and the middle of each.
-- Without that set the island still works, only bare.
local shapes = require(game.ReplicatedStorage.FeedYourKaijuShared.IslandShapes)
local v = Vector3.new
local LEAST = v(.012, .012, .012)
local Pieces = {}
local art

function Pieces.ready()
    art = art or game.ReplicatedStorage:FindFirstChild("IslandArt")
    return art ~= nil
end

-- A part this client owns, without a parent, and the way from its foot to its middle. scale is a number or a Vector3.
function Pieces.make(name, scale)
    local shape = assert(shapes[name], name)
    scale = if typeof(scale) == "Vector3" then scale else Vector3.one * (scale or 1)
    local source = Pieces.ready() and art:FindFirstChild(name)
    local part
    if source then part = source:Clone()
    else
        part = Instance.new("Part")
        part.Name = name
        part.Transparency = 1
        part.Anchored = true
        part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
    end
    part.Size = (v(table.unpack(shape.Size)) * scale):Max(LEAST)
    return part, v(table.unpack(shape.Center)) * scale
end

-- Neon ignores the light in a picture, so what glows gets one plain colour.
function Pieces.glow(part, color)
    if part:IsA("MeshPart") then part.TextureID = "" end
    part.Material = Enum.Material.Neon
    part.Color = color
end

return Pieces
