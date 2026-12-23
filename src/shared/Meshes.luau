-- How an uploaded mesh is sized and placed. Server and clients draw from the same sets, so both use this.
-- Shapes.json is written by tools/facility-art/compose_island.py.
local Shapes = require(script.Parent.Shapes)
local v = Vector3.new
local Meshes = {}

-- Size of a mesh and the offset from its foot to the part's centre. scale is a number or a Vector3.
-- Studio's importer turns a glTF mesh half a circle around its centre; the offset turns it back.
function Meshes.fit(name, scale)
    local shape = assert(Shapes[name], name)
    local s = if typeof(scale) == "Vector3" then scale else Vector3.one * (scale or 1)
    return v(table.unpack(shape.Size)) * s, CFrame.new(v(table.unpack(shape.Center)) * s) * CFrame.Angles(0, math.pi, 0)
end

-- Rock, soil, plants and clouds are matte: on SmoothPlastic the sun turns whole facets white.
local matte = {"^Palm", "Fern", "Leaf", "Bush", "Tuft", "Vines", "Tree", "Agave", "Bromelia", "Crag", "Rock", "^Arch$", "Pinnacle", "SeaStack", "Island", "Flag",
    "Cloud", "Soil", "Dune", "Volcano", "LavaBed", "Isle", "Spire", "Ridge", "^City", "^Reef[SF]", "Puff"}
function Meshes.matte(name)
    for _, word in matte do
        if name:find(word) then return true end
    end
    return false
end

return Meshes
