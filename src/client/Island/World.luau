-- The one world around the four islands: ocean, volcano, city, far islands, clouds and the buoy in the lagoon.
-- Drawn once per client in world coordinates (the middle of the lagoon is the origin, north is -Z), so it never
-- streams out, costs the server nothing and exists only once however many players there are.
-- The coasts themselves are built by the server; the corals in the own reef are drawn here.
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local Meshes = require(shared.Meshes)
local Layout = require(shared.Layout)
local Data = require(shared.Archipelago)
local Art = require(shared.ArtTokens).Color
local v, cf = Vector3.new, CFrame.new
local flat = v(1, 0, 1)
local World = {}

local clouds = {
    {"CloudC", 505, 205, -665, -54, 5}, {"CloudB", 840, 135, -70, -84, 4.6}, {"CloudC", 740, 88, -545, -62, 2.6}, {"CloudA", 860, 62, 270, -78, 2.4},
    {"CloudC", 60, 215, -890, 0, 5.4}, {"CloudB", -380, 190, -760, 35, 5}, {"CloudA", -840, 130, 60, 95, 5}, {"CloudC", -500, 190, 720, 205, 5},
    {"CloudA", 360, 160, 800, 150, 5},
}
-- Low graphics levels stop drawing at some 500 studs, so a phone would lose the city and the far islands. Whatever
-- stands far away is therefore drawn nearer to the camera and smaller by the same factor, which looks exactly the
-- same. Where another player's island lies in that direction it goes just behind that island instead.
local NEAR, BEHIND, ISLAND = 430, 190, 175
local MARGIN = .16 -- radians between two outlines in which the distance changes gradually
local RIM = 1846 -- no slab may be longer than 2048
-- These glow by themselves. Neon ignores a texture's light, so they get one plain colour.
local glow = {LavaCore = Art.LavaCore, LavaGlow = Art.LavaCore}

-- A mesh this client owns. Returns the part and the offset from its foot to its centre.
function World.mesh(parent, name, scale)
    local art = game.ReplicatedStorage:FindFirstChild("FacilityArt")
    local source = art and art:FindFirstChild(name)
    local size, offset = Meshes.fit(name, scale)
    local part
    if source then part = source:Clone()
    else
        -- Without the uploaded set the island still works, only this detail is missing.
        part = Instance.new("Part")
        part.Name = name
        part.Transparency = 1
    end
    part.Size = size
    part.Anchored = true
    part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
    part.Material = if Meshes.matte(name) then Enum.Material.Plaster else Enum.Material.SmoothPlastic
    if glow[name] and source then
        part.TextureID = ""
        part.Color = glow[name]
        part.Material = Enum.Material.Neon
    end
    part.Parent = parent
    return part, offset
end

local function shape(parent, name, class, size, at, color)
    local part = Instance.new("Part")
    part.Name = name
    part.Anchored = true
    part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
    part.Shape = class
    part.Size, part.CFrame, part.Color = size, at, color
    part.Material = Enum.Material.SmoothPlastic
    part.Parent = parent
    return part
end

-- origin: the own plot, for the corals in its reef.
function World.build(origin)
    local old = workspace:FindFirstChild("Archipelago")
    if old then old:Destroy() end
    local folder = Instance.new("Folder")
    folder.Name = "Archipelago"
    local refs = {far = {}}

    -- One flat ocean, turning around the four reefs. Its far edge dissolves in the haze.
    -- Keep the slabs broad and close: low graphics levels drop long thin ones and far ones.
    local function slab(frame, x1, z1, x2, z2)
        shape(folder, "Ocean", Enum.PartType.Block, v(x2 - x1, 1, z2 - z1), frame * cf((x1 + x2) / 2, Layout.Water.Ocean - .5, (z1 + z2) / 2), Art.Ocean)
    end
    local x1, x2, z1, z2 = table.unpack(Data.Hole)
    local near, far = Data.Ring - z2, Data.Ring - z1
    for n = 1, Layout.Slots do
        local frame = Layout.slot(n)
        slab(frame, -RIM, Data.Ring - RIM, far, z1)
        slab(frame, x2, z1, far, z2)
        slab(frame, -near, z1, x1, z2)
    end
    -- The reefs lie along the axes of a world turned by an eighth.
    local turned = CFrame.Angles(0, math.rad(45), 0)
    slab(turned, -near, -near, near, near)

    local function size(scale) return if type(scale) == "table" then v(table.unpack(scale)) else scale end
    local function put(frame, e)
        local part, offset = World.mesh(folder, e[1], size(e[6]))
        local home = frame * cf(e[2], e[3], e[4]) * CFrame.Angles(0, math.rad(e[5]), 0) * offset
        part.CFrame = home
        return part, home
    end
    for _, e in Data.Sea do put(turned, e) end
    for _, e in Data.Reef do put(origin, e) end

    -- Parts of one landmark share an anchor, so they always shrink together.
    local groups = {}
    local function distant(e, key, drift)
        local part, home = put(CFrame.identity, e)
        local group = groups[key]
        if not group then
            group = {at = v(e[2], 0, e[4]), wide = 0, parts = {}, reach = NEAR, k = 1, drift = drift}
            groups[key] = group
            table.insert(refs.far, group)
        end
        local to = (home.Position - group.at) * flat
        group.wide = math.max(group.wide, to.Magnitude + math.max(part.Size.X, part.Size.Z) / 2)
        table.insert(group.parts, {part = part, home = home, size = part.Size})
        return part
    end
    for i, e in Data.Far do
        local lava = e[1] == "Volcano" or e[1]:sub(1, 4) == "Lava" or i <= Data.Terraces
        local part = distant(e, if lava then "Volcano" elseif e[1]:sub(1, 4) == "City" then "City" else i)
        if e[1] == "LavaCore" then refs.lava = part end
    end
    -- The mesh's own origin lies beside the mountain; the crater is its middle.
    refs.peak = groups.Volcano
    refs.peak.at, refs.peak.wide = v(Data.Crater[1], 0, Data.Crater[3]), 130 * Data.Grown
    for i, e in clouds do distant(e, "Cloud" .. i, i) end

    -- Yellow buoy in the middle of the lagoon: {part, place in the buoy's own frame}.
    local up = CFrame.Angles(0, 0, math.pi / 2)
    local cylinder = Enum.PartType.Cylinder
    refs.buoy = {}
    for _, p in {{"BuoyFloat", cylinder, v(1.5, 6, 6), .3, Art.Build}, {"BuoyRim", cylinder, v(.5, 6.6, 6.6), .2, Art.Hull}, {"BuoyMast", cylinder, v(4.6, 1.5, 1.5), 3.2, Art.Hull},
        {"BuoyBand", cylinder, v(1.1, 1.8, 1.8), 3.4, Art.Build}, {"BuoyCap", cylinder, v(.5, 2.3, 2.3), 5.5, Art.Build}, {"BuoyLight", Enum.PartType.Ball, v(1.5, 1.5, 1.5), 6.4, Art.Charge}} do
        local at = cf(0, p[4], 0) * (p[2] == cylinder and up or CFrame.identity)
        table.insert(refs.buoy, {part = shape(folder, p[1], p[2], p[3], cf(0, Layout.Water.Sea, 0) * at, p[5]), at = at})
    end
    refs.buoy[#refs.buoy].part.Material = Enum.Material.Neon

    local crater = shape(folder, "CraterLight", Enum.PartType.Block, Vector3.one, cf(table.unpack(Data.Crater)), Art.LavaCore)
    crater.Transparency = 1
    local light = Instance.new("PointLight")
    light.Color = Art.LavaCore
    light.Range = 60
    light.Brightness = 2
    light.Shadows = false
    light.Parent = crater
    refs.crater, refs.light = crater, light
    folder.Parent = workspace
    return folder, refs
end

local islands = {}
for n = 1, Layout.Slots do islands[n] = Layout.slot(n).Position end

-- How near everything far away may be drawn from this viewpoint. Changes slowly, so a few times a second is enough.
local list = {}
function World.arrange(far, eye, ease)
    for i, g in far do
        local to = (g.at - eye) * flat
        g.distance, g.heading, g.half = to.Magnitude, math.atan2(to.X, to.Z), math.atan2(g.wide, to.Magnitude)
        list[i] = g
    end
    table.sort(list, function(a, b) return a.distance < b.distance end)
    local function overlap(a, half, b, other)
        local gap = math.abs(math.atan2(math.sin(a - b), math.cos(a - b))) - half - other
        return 1 - math.clamp(gap / MARGIN, 0, 1)
    end
    for i, g in list do
        local want = NEAR
        for _, at in islands do
            local to = (at - eye) * flat
            local distance = to.Magnitude
            -- The island the camera stands on is closer than anything far away.
            if distance < ISLAND + 60 or distance > g.distance then continue end
            local share = overlap(g.heading, g.half, math.atan2(to.X, to.Z), math.atan2(ISLAND, distance))
            want = math.max(want, NEAR + math.max(0, distance + BEHIND - NEAR) * share)
        end
        -- What stands further away stays behind what stands nearer.
        for k = 1, i - 1 do
            local other = list[k]
            if other.want > want then want += (other.want - want) * overlap(g.heading, g.half, other.heading, other.half) end
        end
        g.want = want
        g.reach += (want - g.reach) * ease
    end
end

-- Scale at which a group is drawn from this distance.
function World.shrink(g, distance)
    return if distance > g.reach then (g.reach - 15 + (distance - g.reach) * .018) / distance else 1
end

return World
