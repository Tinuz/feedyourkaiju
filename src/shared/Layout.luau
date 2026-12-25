-- Floor plan of one facility, in plot-local studs.
-- Origin = centre of the Kaiju Habitat at floor level, +X east, +Z south.
-- Nothing here is a world position: multiply by the plot's Origin CFrame.
-- The four islands lie around a lagoon whose middle is the world origin, see Layout.slot.
local v = Vector3.new
local Layout = {
    -- One server holds four islands. Ring = distance from the middle of the lagoon to the centre of an
    -- island: the shallow water of two neighbours just stays apart. compose_island.py uses the same number.
    Slots = 4,
    Ring = 240,
    -- The landmark each slot is known by: north-west, north-east, south-west, south-east.
    Coasts = {"Peaks", "Bay", "Falls", "Arch"},

    Pads = {
        Hatch = v(15.5, .2, 19.5),
        Supply = v(-78, .2, 7),
        Charge = v(-40.5, .2, 14),
        Console = v(-64, .2, 25),
        Deploy = v(0, .2, -37),
        Upgrade = v(54, .2, 0),
        Research = v(55.5, .2, 24.5),
    },
    -- A new player stands eleven studs from the egg, which fills a quarter of the opening view.
    -- The heading is the camera's: egg right of the middle, open sea beyond it.
    FirstSpawn = CFrame.lookAt(v(13.5, 0, 22.6), v(77.5, 0, -54.2)),
    -- Later visits start at the entrance with a view across the habitat.
    Spawn = CFrame.lookAt(v(5, 0, 41), v(-8, 0, 12)),
    Egg = CFrame.new(24, 1.3, 19.5),

    -- The press line: hopper -> press -> belt -> energy rack. From there a pipe runs overhead to the station.
    Hopper = v(-78, 5.1, 14),
    PressIn = v(-67.5, 2, 14),
    PressRest = v(-62.9, 4.3, 14),
    PressDown = v(-62.9, 2.9, 14),
    BeltStart = v(-62.6, 1.95, 14),
    BeltEnd = v(-57.4, 1.95, 14),

    -- The pipe from the energy rack to the north pylon of the station. High enough to walk under, and never between
    -- the player on the pad and the Kaiju.
    Pipe = {v(-54.6, 4.6, 14), v(-54.6, 9.6, 14), v(-54.6, 9.6, 6), v(-37.4, 9.6, 6), v(-37.4, 7.4, 6)},
    -- Per tier of the station: the charging plate in the lawn (x, radius, z) and the height of the pylons.
    Plates = {v(-30.4, 5, 14), v(-27, 8.6, 14), v(-22, 13, 14)},
    Pylon = {7.4, 12.5, 19},
    -- Where the training mech stands: beside the young Kaiju, so the player on the pad sees both from the side. On the
    -- south side, because the pipe and its pylon would hide it on the other one. Its front looks at the Kaiju.
    Mech = CFrame.new(-26, .2, 24.6) * CFrame.Angles(0, math.rad(202.5), 0),

    -- Where a harvest slot can grow. A field tier uses the first Count entries.
    Crops = {
        v(-81, .9, -9.5), v(-73, .9, -9.5), v(-65, .9, -9.5),
        v(-81, .9, -17.5), v(-73, .9, -17.5), v(-65, .9, -17.5),
        v(-57, .9, -9.5), v(-57, .9, -17.5),
        v(-73, .9, -25.5), v(-65, .9, -25.5),
    },
    CropJitter = 1.2,

    -- Fixed marks of the island. The sea, the archipelago and everything that moves are placed from these.
    Anchors = {
        Hangar = v(76, 0, -1),
        Beach = v(15.4, -4.5, 64.2),
        Jetty = v(7, -1.2, 66.5),
        Falls = CFrame.new(70, .4, -68) * CFrame.Angles(0, math.rad(10), 0),
        Arch = CFrame.new(128, -6, -18) * CFrame.Angles(0, math.rad(-58), 0),
        Observatory = v(44, 4, -54),
        DronePad = v(38, 6.9, -48),
    },
    -- Heights of the water: the lagoon over the shelf, the faceted sea around it, the ocean to the horizon.
    Water = {Lagoon = -4.45, Sea = -5.3, Ocean = -5.8},
    -- The Titan on guard wades in the lagoon beside the own coast, up to its thighs and turned to the neighbours.
    -- Far enough out to keep the tail off the beach, and deep enough not to look as if it floats. check_routes.py measures the boat and the birds against it.
    Guard = CFrame.new(-66, -12.5, 104) * CFrame.Angles(0, math.rad(32), 0),
    -- Where the arch of the fourth island frames the horizon. Reachable once the quay stands.
    Lookout = {Eye = v(93, 7.5, 32), Focus = v(120, 9, -6.5)},

    -- Usable habitat for the Kaiju per Habitat tier: north and south limits (z).
    HabitatNorth = {-6, -29, -29},
    HabitatSouth = 29,

    -- Camera marks for the future hatching, maturation and evolution reveals.
    Reveals = {
        Hatch = {Eye = v(8, 7, 33), Focus = v(24, 4, 19.5)},
        Mature = {Eye = v(-46, 9, 34), Focus = v(-24, 10, 9)},
        Evolve = {Eye = v(-60, 16, 52), Focus = v(-17, 18, 4)},
    },
    -- Fixed viewpoint for before/after comparisons of a whole facility.
    Overview = {Eye = v(0, 84, 96), Focus = v(0, 0, 4)},
}

-- The code of the Kaiju at home works in the frame it was tuned in: the pad at (5, 0, 3)
-- with the Kaiju towards -Z. This maps that frame onto the charging station.
Layout.FeedFrame = CFrame.new(Layout.Pads.Charge * v(1, 0, 1))
    * CFrame.Angles(0, -math.pi / 2, 0) * CFrame.new(-5, 0, -3)

-- Rack position of energy i (1-based), two columns of five, stacked.
function Layout.rack(i)
    i -= 1
    return v(-55.6 + 1.92 * (math.floor(i / 5) % 2), 1.42 + 1.24 * math.floor(i / 10), 11 + 1.5 * (i % 5))
end

-- Waiting raw material n (1-based) heaped in the hopper.
function Layout.buffer(n)
    n -= 1
    return Layout.Hopper + v(-1.5 + n % 4, .1 + math.floor(n / 16) * .8, -1.5 + math.floor(n / 4) % 4)
end

-- Slot n (1-based): 1 north-west, 2 north-east, 3 south-west, 4 south-east; north is -Z. Every island is
-- turned until its south side, with quay and jetty, faces the lagoon. So all four bases are the same.
function Layout.slot(n)
    if n < 1 or n > Layout.Slots then return end
    local east, south = n % 2 == 0, n > 2
    local d = Layout.Ring / math.sqrt(2)
    local turn = (south and 135 or 45) * (east and -1 or 1)
    return CFrame.new(east and d or -d, 0, south and d or -d) * CFrame.Angles(0, math.rad(turn), 0)
end

-- Nearest interaction pad within reach of a plot-local position.
function Layout.nearest(point, radius, active)
    local best, distance = nil, radius
    for name, pad in Layout.Pads do
        local d = (point - pad).Magnitude
        if d <= distance and (not active or active[name]) then best, distance = name, d end
    end
    return best
end

return Layout
