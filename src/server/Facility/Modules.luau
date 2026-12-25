-- The masterplan as code: one builder per module, one call per tier. See Layout for the plan.
-- The coast (ground, peaks, planting) is data in Scenery.json. It belongs to the slot and stands before anybody
-- arrives; everything people made belongs to the owner and leaves with them.
-- A hand-made model in ServerStorage.FacilityModules.<Id>.T<tier> takes precedence.
local Layout = require(game.ReplicatedStorage.FeedYourKaijuShared.Layout)
local Build = require(script.Parent.Build)
local Scenery = require(script.Parent.Scenery)
local Resources = require(game.ReplicatedStorage.FeedYourKaijuShared.FeedingConfig).Resources
local C = Build.Colors
local v, cf, rot = Vector3.new, CFrame.new, CFrame.Angles
local pi, rad = math.pi, math.rad
local Pads = Layout.Pads
local Modules = {}

-- Natural coast of a slot and the ground under it. It is never replaced, so nobody loses the floor.
-- landmark: one of Layout.Coasts, the only difference between the four islands.
function Modules.coast(b, landmark)
    b.scenery(Scenery.Island)
    b.scenery(Scenery[landmark])
    b.floor(-118, -60, 48, 54)
    b.floor(48, -60, 118, -4)
    if landmark ~= "Falls" then return end
    local falls = Layout.Anchors.Falls
    b.fall(falls * cf(0, 34.4, 1.6), 7, 16.4, 6)
    b.fall(falls * cf(1.9, 17.2, 6.8), 9, 16.4, 7)
    local mist = b.steam(v(72, 1.5, -58.6), C.Foam, 6, 2.4)
    mist.Speed = NumberRange.new(1, 2)
    b.steam(v(71, 18, -62.6), C.Foam, 4, 1.6)
    local pool = falls * v(1.9, 0, 9.6)
    b.set("Pool", pool.X, -.1, pool.Z, 20, 1.05)
end

-- What grows where the base will stand, as long as the slot has no owner.
function Modules.wild(b) b.scenery(Scenery.Wild) end

-- The first things an owner gets: a garden, the jetty to the lagoon and the observatory.
function Modules.foundation(b)
    b.scenery(Scenery.Garden)
    b.set("Dock", 7, -1.2, 52.5, -90)
    b.set("ObservatoryBase", 44, 4, -54)
    -- The antenna on the observatory looks around, and the inspection drone charges on its terrace.
    local dome, pad = Layout.Anchors.Observatory, Layout.Anchors.DronePad
    local mast = dome + v(-4.6, 11.6, -1.6)
    b.moves(b.set("Dish", mast.X, mast.Y, mast.Z, 200, .7), "FacilitySearch", mast)
    b.set("DronePad", pad.X, pad.Y, pad.Z, 0, .62)
end

-- Traces of research where the boat comes in: crates that wait for their scan, a drum and a line ashore.
local function loading(b, dock, boat, crates, drum, lines)
    for _, p in crates do b.set("Crate", p[1], p[2], p[3], p[4], .86, {solid = true}) end
    b.set("Drum", drum.X, drum.Y, drum.Z, 0, .9, {solid = true})
    for _, line in lines do b.rope(dock, line[1], boat, line[2], 1.1) end
end

function Modules.Grounds(b, tier)
    -- The path between field, processor, habitat and spawn.
    b.pave(-88, -3.6, -52, 3.6)
    b.pave(-51, -3.6, -38, 30)
    if tier == 1 then
        local bay = b.scenery(Scenery.First)
        loading(b, bay.Dock, bay.Boat, {{66.4, -1.15, 11.4, 6}, {71.6, -1.15, 11.4, -8}}, v(69, -1.15, 11.2), {{v(73.5, .5, 10.1), v(76.2, -2, 5.1)}})
        local high = {height = 12, kind = "tall"}
        local low = {height = 12, kind = "low"}
        b.hedge(-91.4, 46.4, -1, 46.4, {height = 12, kind = "low", step = 8})
        b.collider(-1, 46.4, 39.4, 46.4, 12, 1.4)
        b.hedge(-91.4, -40.4, -91.4, 46.4, high)
        b.hedge(-91.4, -40.4, -44.6, -40.4, high)
        b.hedge(-44.6, -40.4, -44.6, -9, high)
        b.hedge(-44.6, -9, -37.6, -9, low)
        b.collider(39.4, -9, 39.4, 46.4, 12, 1.4)
        b.collider(37, -9, 39.4, -9, 12, 1.4)
        return
    end
    -- Operations: the east side opens and a stone quay covers the lagoon.
    b.set("Quay", 0, 0, 0)
    b.floor(40, -9, 107.6, 50)
    b.pave(39.4, -37, 47, -9)
    -- The boat ties up at the jetty of the foundation.
    local dock = b.part("Mooring", v(1, 1, 1), v(9.9, .5, 75), C.Paper, {alpha = 1, shadow = false})
    local boat = b.set("Boat", 19, -4.7, 74, -80)
    boat:SetAttribute("Bob", .22)
    boat:AddTag("FacilityBob")
    loading(b, dock, boat, {{69, -.05, 44, 6}, {75.4, -.05, 44, -8}}, v(72.3, -.05, 44.6),
        {{v(9.9, .5, 72.75), v(15.1, -2.1, 68.6)}, {v(9.9, .5, 79), v(18.6, -2, 82.2)}})
    b.pave(-36, 33, 36, 41)
    local edge = {height = 12, kind = "tall", step = 7}
    b.hedge(-104.4, 46.4, -1, 46.4, {height = 12, kind = "low", step = 8})
    b.hedge(-104.4, -40.4, -104.4, 46.4, edge)
    b.hedge(-104.4, -40.4, -31, -40.4, edge)
    b.hedge(31, -40.4, 104.4, -40.4, {height = 12, kind = "low", step = 8})
    b.hedge(104.4, -40.4, 104.4, -9, {height = 12, kind = "low"})
    b.rail(104.4, -7, 104.4, 46.4, {height = 12})
    b.rail(41, 46.4, 104.4, 46.4, {height = 12})
    b.hedge(18, 46.4, 41, 46.4, {height = 12, kind = "low"})
    b.collider(-1, 46.4, 18, 46.4, 12, 1)
    for _, x in {-1, 16} do
        b.corner(x, 45.6, 1.2)
        b.part("Beacon", v(1.3, 1, 1.3), v(x, 6.3, 45.6), C.Build, {neon = true, shadow = false})
    end
    for _, p in {{44, 43}, {61, 43}, {82, 43}, {101, 40}, {101, 8}} do
        b.set("Palm", p[1], -.1, p[2], p[1] * 23 % 360, .82)
        b.plant("Agave", p[1] + 2.6, p[2] + .8, .9)
        b.plant("Fern", p[1] - 2.4, p[2] - .6, .8)
        b.plant("RockB", p[1] + .6, p[2] - 1.6, .5)
    end
    if tier == 2 then
        for _, p in {{-30, 43.6}, {27, 43.6}, {49, -13}, {49, 11.4}} do b.lamp(p[1], p[2]) end
        return
    end
    -- Research complex: lit promenade, corner posts and marked expansion lots.
    for _, p in {{-84, 41}, {-60, 41}, {-36, 43.6}, {-14, 43.6}, {27, 43.6}, {49, -13}, {49, 11.4}, {49, 38}, {88, 38}, {88, 11.4}, {88, -13}, {-47, -13}} do b.lamp(p[1], p[2]) end
    b.pave(-88, 38.6, -52, 45)
    for _, p in {{-101, 43}, {-101, -37}, {101.5, -37}, {101.5, 44}} do
        b.corner(p[1], p[2], 1.7)
        b.part("Beacon", v(1.8, 1.4, 1.8), v(p[1], 8.9, p[2]), C.Charge, {neon = true, shadow = false})
    end
    for _, p in {{-97, -16}, {-97, 23}, {96, -23}, {96, 24}} do
        local x, z = p[1], p[2]
        b.block(x - 4.6, -.4, z - 9, x + 4.6, .16, z + 9, C.StoneDeep, {name = "Expansion", solid = true, floor = true, shadow = false})
        for _, side in {-1, 1} do
            for i = 0, 3 do b.block(x + side * 4.1 - .2, .1, z - 8 + i * 4.4, x + side * 4.1 + .2, .24, z - 5.4 + i * 4.4, C.Build, {name = "Dash", shadow = false}) end
            b.block(x - 2.6, .1, z + side * 8.4 - .2, x + 2.6, .24, z + side * 8.4 + .2, C.Build, {name = "Dash", shadow = false})
        end
        b.block(x - 1.4, .1, z - .3, x + 1.4, .25, z + .3, C.Build, {name = "Plus", shadow = false})
        b.block(x - .3, .1, z - 1.4, x + .3, .26, z + 1.4, C.Build, {name = "Plus", shadow = false})
    end
    for _, p in {{-46, 42}, {40, 37}} do b.set("PalmLean", p[1], -.1, p[2], p[1] * 7 % 360, .8) end
end

function Modules.Habitat(b, tier)
    local north, south = Layout.HabitatNorth[tier], Layout.HabitatSouth
    local edge = north - 1
    if tier == 1 then
        -- A natural clearing. Nothing stands between a new player and the egg.
        b.scenery(Scenery.Meadow)
        b.hedge(-37, edge, 37, edge, {kind = "low", step = 7})
        b.hedge(-37, 23.4, -37, south, {kind = "soft", step = 3.4, out = 1, scale = .8})
        b.hedge(37, edge, 37, south, {kind = "low", step = 8})
        b.hedge(-37, south, -10, south, {kind = "soft", step = 4})
        b.collider(31, south, 37, south, 3, 1.4)
        return
    end

    -- The way out to the Attack Gate in the north and to the yard in the east stay open.
    local style, gap = {panels = C.Charge}, 9
    b.wall(-33, edge, -gap - 2, edge, style)
    b.wall(gap + 2, edge, 33, edge, style)
    for _, x in {-gap - .6, gap + .6} do b.corner(x, edge, 1.25) end
    b.hazard(cf(0, .16, edge), gap * 2 - 2, 1.8)
    b.wall(37, edge + 3.4, 37, -6, style)
    b.wall(37, 6, 37, south - 3, style)
    for _, z in {-4.8, 4.8} do b.corner(37, z) end
    b.wall(-37, edge + 2.4, -37, -6, style)
    b.wall(-37, 23.4, -37, south - 2.4, style)
    for _, z in {-4.8, 21.8} do b.corner(-37, z) end
    b.wall(-34.6, south, -11.6, south, style)
    b.wall(14.6, south, 34.6, south, style)
    for _, x in {-10, 13} do b.corner(x, south) end
    for _, x in {-37, 37} do
        for _, z in {edge, south} do b.corner(x, z, 1.25) end
    end

    -- Planting stays along the walls. The middle belongs to the Kaiju, and the south-west
    -- corner stays low because the camera of the charging station looks across it.
    b.set("Palm", -14, -.1, north + 4, 200, .85)
    b.set("Palm", 31, -.1, north + 6, 40, .9)
    b.plant("Fern", -26, 26.4, .8)
    b.plant("Tuft", -21, 26, 1)
    b.plant("Agave", -33.4, 25.4, .8)
    b.plant("Tuft", -29, 24.6, 1)
    b.plant("Fern", 26, north + 4, 1.1)
    b.plant("Bush", -31, north + 4, 1.2)
    b.plant("RockA", -25.6, north + 3.6, .95)
    b.plant("Agave", -21, north + 3.4, 1)
    b.plant("Tuft", 5, north + 4, 1.2)
    b.crystals(-33.6, north + 9.5, .8, C.Charge)
    b.plant("BigLeaf", -34, -13, .75)
    b.plant("Agave", -34, -8.6, .9)
    b.plant("RockA", -33.6, -18, .9)
    b.plant("Bush", 34, -8, .9)
    b.plant("BigLeaf", 34.4, 8.6, .6)
    b.plant("Fern", 15, -26, 1)
    b.plant("Agave", 9.4, 26.4, .8)
    b.plant("RockB", 33.4, -11.4, .8)
    b.plant("Tuft", -14, -20, 1.3)
    b.plant("Tuft", 10, -6, 1.3)
    -- Pool in the north-east corner; the last stage turns it into a waterfall.
    b.disc("Pool", v(25, .08, -19.6), 7.8, .18, C.Lagoon, {shadow = false})
    b.disc("Pool", v(26, .1, -20.6), 5, .2, C.Charge, {shadow = false, alpha = .55})
    for i, p in {{16.8, -23, .7}, {16.6, -18.4, .5}, {19.4, -13.4, .65}, {25, -11.4, .5}, {31, -13.4, .7}} do
        b.set(i % 2 == 0 and "RockB" or "RockC", p[1], -.3, p[2], i * 77, p[3], {solid = true})
    end
    if tier == 2 then
        b.set("RockC", 30, -.3, -24.6, 20, 1.5, {solid = true})
        return
    end
    for i, p in {{"CragB", 23.4, -27, 1}, {"CragC", 31.6, -26, 1.12}, {"CragB", 34, -19.6, .8}} do
        b.set(p[1], p[2], -.6, p[3], i * 80, p[4])
    end
    b.hull(18.6, 0, -30, 36, 10, -23)
    b.set("Falls", 27.6, -.2, -23, 0, v(.55, .27, .6))
    b.fall(cf(27.6, 10.4, -22), 3.2, 5.2, 4)
    b.fall(cf(28.4, 5.2, -20.4), 4, 5.2, 4)
    local mist = b.steam(v(28, .6, -19), C.Foam, 5, 1.2)
    mist.Speed = NumberRange.new(1, 2)
    b.set("PalmLean", 17, -.1, -27, 200, .85)
    b.set("Palm", -31, -.1, -21.4, 120, 1)
    b.crystals(33.6, 14, 1.1, C.Charge)
    b.crystals(-14, -26, 1, C.Charge)
    b.plant("Agave", -22, -25.4, 1.2)
    b.set("Vines", 23, 9.4, -23.4, 0, .5)
    for _, x in {-37, 37} do
        for _, z in {edge, south} do b.part("Beacon", v(1.4, 1, 1.4), v(x, 6.5, z), C.Charge, {neon = true, shadow = false}) end
    end
end

function Modules.Hatchery(b, tier)
    local x, z = Layout.Egg.X, Layout.Egg.Z
    -- The console side of the pedestal faces a new player.
    local look = Layout.FirstSpawn.Position - Layout.Egg.Position
    local turn = math.deg(math.atan2(look.X, look.Z))
    b.set("Dais", x, 0, z, 20, v(.95, 1, .95))
    b.set("Pedestal", x, .1, z, turn, v(.84, 1, .84))
    b.disc("Collider", v(x, .7, z), 5.3, 1.4, C.Hull, {solid = true, alpha = 1, shadow = false})
    -- The crack in the egg stays the brightest small light, so the rest here only reflects.
    b.disc("Bowl", v(x, 1.24, z), 2.9, .24, C.Lagoon, {shadow = false})
    local front = cf(x, 0, z) * rot(0, rad(turn), 0)
    b.part("Screen", v(1.7, .55, .2), front * cf(0, .98, 5.75) * rot(-.1, 0, 0), C.Charge, {shadow = false})
    if tier == 1 then return end
    local style = {panels = C.Lab, posts = false}
    -- Its west side stays open: Voltide's tail sweeps over the lawn up to the edge of the dais.
    b.wall(23, 8.6, 35.6, 8.6, style)
    b.corner(22, 8.6, .9)
    b.vat(33, .1, 13.4, .72, C.Lab, {inside = "Fern"})
    b.vat(33, .1, 25.6, .72, C.Charge, {inside = "Agave"})
    if tier == 2 then
        b.board("HATCHERY", 24, 29.4, 0, 11, C.Lab, {y = 6.4})
        return
    end
    -- From here on full-grown Kaiju leave for the lagoon and the pedestal holds the next egg.
    b.board("TITAN HATCHERY", 24, 29.4, 0, 13, C.Lab, {name = "TitanScreen", height = 3.2, y = 6.8})
    b.pad("Hatch", Pads.Hatch, C.Lab, 2.6)
    b.stand("Ring", v(12.4, .4, 12.4), v(x, .25, z), C.Lab, {neon = true, spin = .4, shadow = false})
    for _, p in {{29.6, 27}, {29.6, 11.6}} do b.lamp(p[1], p[2], C.Lab) end
end

function Modules.Field(b, tier)
    b.room(-89, -37, -49, -4, {S = {-85, -53}}, {N = "wall", W = "wall", E = "rail", S = "rail"},
        {panels = tier == 3 and C.Charge or tier == 2 and C.Bio or nil})
    for i = 1, ({6, 8, 10})[tier] do
        local p = Layout.Crops[i]
        b.set("Bed", p.X, .05, p.Z, 0, v(.95, .62, .97), {solid = true, floor = true, shadow = false})
    end
    -- Behind the beds, so it never stands between the player and the camera.
    b.board("PLANT FIELD", -69, -35.4, 0, 13, C.Bio, {y = 6.2})
    -- Growth tank and planting along the north wall.
    b.vat(-84.4, .05, -32.6, 1.05, C.Bio, {inside = "Bush"})
    b.set("PipeArch", -81.8, 0, -34.4, 0, v(1, 1.5, 1))
    b.set("Drum", -54, .05, -33.6, 0, 1, {solid = true})
    b.plant("BigLeaf", -86, -26.6, .7)
    b.plant("Fern", -52.4, -28.4, .8)
    if tier == 1 then
        b.plant("RockC", -61, -32, 1)
        b.plant("BigLeaf", -68, -33, .8)
        b.plant("Agave", -72, -31.4, .8)
        return
    end
    -- Second terrace: irrigation arches over the rows and glowing plants. Purple and orange light stay away from
    -- here: those colours belong to the elements of the charging station.
    local glow = tier == 3 and C.Charge or C.Bio
    for _, z in {-13.5, -21.6} do
        for i, x in {-85, -69} do b.set("PipeArch", x, 0, z, 0, v(16 / 6, 3, 1.1), {solid = false}) end
        b.part("GrowLight", v(30, .22, .4), v(-69, 7.7, z), glow, {neon = true, shadow = false})
        if tier == 2 then b.steam(v(-69, 7.4, z), C.Foam, 5, .7).Speed = NumberRange.new(-2, -1) end
    end
    b.set("PowerBank", -65.5, .05, -33.4, 0, 1, {solid = true})
    b.crystals(-58.6, -33, .9, C.Bio)
    b.plant("Agave", -72, -32.4, 1.1)
    b.plant("Agave", -86.4, -21.6, .8)
    if tier == 2 then
        b.crystals(-76, -32.8, .8, C.Bio)
        return
    end
    -- Power garden: growth tanks between the rows and light in the floor.
    for i, x in {-81, -57} do b.vat(x, .05, -26.6, .8, i == 1 and C.Bio or C.Charge, {inside = i == 1 and "Agave" or "Fern"}) end
    for _, x in {-69, -61, -77} do b.part("LightLine", v(.4, .4, 19), v(x, .32, -17.5), C.Bio, {neon = true, shadow = false}) end
    b.set("PowerBank", -76, .05, -33.4, 0, 1, {solid = true})
end

function Modules.Processor(b, tier)
    b.room(-89, 4, -51, 37, {N = {-83, -73}, E = {9, 21}}, {N = "wall", W = "rail", S = "rail", E = "rail"},
        {panels = tier >= 2 and C.Charge or nil})
    -- Raw material hopper, open at the top so the load stays visible.
    b.set("Hopper", -78, .05, 14, 0, v(.95, 1, .95))
    b.hull(-81.5, 0, 10.5, -74.5, 6, 17.5)
    b.sign("INPUT", cf(-78, 3.7, 10.3) * rot(0, pi, 0), 5, C.Bio, {name = "InputScreen", height = 1.4, ink = C.Sunleaf})
    -- Press: heavy middle part with the moving stamp in its outlet.
    b.set("Press", -67.6, .05, 14)
    b.hull(-72.2, 0, 10.4, -63.2, 7.4, 17.6)
    b.part("Press", v(1.8, .7, 4.4), Layout.PressRest, C.Build)
    b.part("Lamp", v(.4, .4, 4.4), v(-62.9, 5.2, 14), C.Charge, {neon = true})
    b.sign(({"BASIC", "STRONG", "POWER"})[tier], cf(-62.75, 6.5, 14) * rot(0, pi / 2, 0), 5.6, ({C.Build, C.Charge, C.Bio})[tier], {height = 1.3})
    -- Off here: the client releases one burst each time the press really finishes a portion.
    local burst = b.steam(v(-70, 8.4, 14), C.Paper, 3)
    burst.Enabled = false
    burst.Parent.Name = "PressSteam"
    -- Belt and energy rack, low and aimed at the charging station. The pipe of the station starts above the rack.
    b.set("Belt", -59.6, .05, 14)
    b.hull(-62.4, 0, 11.8, -56.8, 1.2, 16.2)
    b.set("Tray", -54.5, .05, 14, 0, v(.95, 1, .95))
    b.hull(-56.7, 0, 10, -52.4, .9, 18)
    -- One tank behind the press from the first second.
    b.vat(-68.4, .05, 23.6, .95, C.Charge)
    b.set("PipeArch", -68.4, 7.4, 23.6, 90, v(1.02, .7, 1))
    -- Terminal for the two machine add-ons.
    b.set("Kiosk", -64, .05, 32.4, 90, v(.9, .9, 1.15))
    b.hull(-68, 0, 30.6, -60, 4.6, 34.6)
    b.sign("MACHINE ADD-ONS", cf(-64, 4.9, 31.7) * rot(0, pi, 0), 6.2, C.Charge, {name = "ConsoleScreen", height = 2.4})
    b.pad("Supply", Pads.Supply, C.Bio)
    b.pad("Console", Pads.Console, C.Charge, 2.8)
    b.board("ENERGY PRESS", -72, 37.6, 0, 14, C.Charge, {both = true, y = 6.4})
    b.set("Crate", -85.4, .05, 33, 0, 1, {solid = true})
    if tier == 1 then
        b.set("Drum", -86, .05, 8, 0, 1, {solid = true})
        b.plant("Fern", -86, 26, .9)
        return
    end
    -- Reactor bank built into the north wall. The aisle between input and output stays open.
    b.set("PressTwo", -67.6, 7.3, 14)
    for i, x in {-68.4, -62.6, -56.8} do
        b.vat(x, .05, 4, .85, tier == 3 and i == 2 and C.Bio or C.Charge)
        if i < 3 then b.set("PipeArch", x, 6.6, 4, 0, v(5.8 / 6, .75, .85)) end
    end
    b.set("PowerBank", -85.4, .05, 21, 90, .94, {solid = true})
    b.set("PowerBank", -85.4, .05, 27, 90, .95, {solid = true})
    if tier == 2 then return end
    -- Power core next to the press.
    b.set("PressThree", -77, .4, 27, 0, 1.15)
    b.hull(-81, 0, 23.6, -73.6, 8, 30.4)
    b.part("PowerPipe", v(.6, .6, 8), v(-76, 2.2, 20.4), C.Bio, {neon = true, shadow = false})
    b.steam(v(-78.2, 9.4, 27), C.Paper, 5, 1.3).Parent.Name = "CoreSteam"
end

function Modules.Storage(b)
    -- Raised tray walls, a wider hopper and a silo: the capacity is something you can see.
    for _, z in {9.8, 18.2} do
        b.block(-56.7, .9, z - .22, -52.3, 5, z + .22, C.Ceramic, {name = "RackWall"})
        b.block(-56.9, 4.8, z - .4, -52.1, 5.4, z + .4, C.Build, {name = "RackTop"})
    end
    b.vat(-55.6, .05, 31.4, 1.25, C.Bio)
    b.set("Crate", -56, .05, 24.8, 0, 1.06, {solid = true})
    for _, side in {-1, 1} do
        b.block(-78 + side * 4 - .3, 6.4, 9.7, -78 + side * 4 + .3, 8, 18.3, C.Build, {name = "HopperExtension"})
        b.block(-82.3, 6.4, 14 + side * 4 - .3, -73.7, 8, 14 + side * 4 + .3, C.Build, {name = "HopperExtension"})
    end
end

function Modules.Turbo(b)
    b.set("Vent", -67.6, 1.5, 9.4, 180)
    b.set("Vent", -67.6, 1.5, 18.6)
    b.stand("Ring", v(7, .45, 7), v(-59.6, 6.4, 14), C.Charge, {neon = true, spin = 2, work = true})
    for _, z in {10.9, 17.1} do b.block(-60.2, 0, z - .5, -59, 6.4, z + .5, C.Build, {name = "CoilPost"}) end
    for _, z in {12, 16} do b.part("Coil", v(5.4, .22, .22), v(-59.6, 1.95, z), C.Charge, {neon = true, shadow = false}) end
end

-- Light of the station that takes the colour of whatever flows through it. The client does the colouring.
local function lit(part)
    part:AddTag("StationGlow")
    return part
end
-- What goes into the converter, from left to right.
local Flasks = {{-.95, "Cell"}, {0, "Core"}, {.95, "Module"}}
local function converter(b, x, z, turn)
    local at = cf(x, .1, z) * rot(0, rad(turn), 0)
    b.set("StationConverter", x, .1, z, turn, 1, {name = "Converter"})
    b.set("StationRack", x, .1, z, turn)
    b.hull(x - 1.9, 0, z - 1.9, x + 1.9, 6, z + 1.9)
    for _, e in Flasks do
        local p = at * v(1.86 * math.cos(e[1]), .72, 1.86 * math.sin(e[1]))
        b.set("StationFlask", p.X, p.Y, p.Z, 0, 1, {color = Resources[e[2]].Color, neon = true, shadow = false})
        b.set("StationCork", p.X, p.Y + 1.28, p.Z)
    end
end
-- Open platform where the Kaiju charges: a plate in the lawn, two pylons at the edge of the deck and the pipe that
-- brings the energy from the rack. Nothing stands around the Kaiju itself, so it walks off whenever it likes.
-- The shapes come from tools/facility-art/build_station.py.
function Modules.Station(b, tier)
    b.pave(-47, 6, -37.6, 22, .06)
    -- No rail on the north side: that is the way in from the Attack Gate and the field.
    b.rail(-44.6, 22, -38.8, 22, {thick = .6})
    -- Low front rail: the Kaiju stays visible, and the light in it links the two pylons.
    b.rail(-37, 7.4, -37, 20.6, {scale = .66, height = 2.2, thick = .6})
    lit(b.part("Link", v(.24, .24, 13.2), v(-37.5, 2.05, 14), C.Bio, {neon = true, shadow = false}))
    b.pad("Charge", Pads.Charge, C.Charge, 3)
    local plate = Layout.Plates[tier]
    b.set("StationPlate" .. tier, plate.X, .02, plate.Z, 0, 1, {floor = true, shadow = false})
    lit(b.set("StationHalo" .. tier, plate.X, .23, plate.Z, 0, 1, {name = "Ring", color = C.Bio, neon = true, shadow = false}))
    -- The pylons lean towards the Kaiju and grow along with it. The client draws the energy from their tips.
    local tall, knob = Layout.Pylon[tier], ({1, 1.35, 1.9})[tier]
    for i, z in {6, 22} do
        local turn = i == 1 and -34 or 34
        b.set("StationPylon" .. tier, -37.4, 0, z, turn)
        b.hull(-38.3 - .3 * tier, 0, z - .7 - .3 * tier, -36.5 + .3 * tier, math.min(tall, 11), z + .7 + .3 * tier)
        local tip = cf(-37.4, 0, z) * rot(0, rad(turn), 0) * v(tall * .13, tall - .4, 0)
        lit(b.set("StationTip", tip.X, tip.Y, tip.Z, 0, knob, {color = C.Bio, neon = true, shadow = false, name = i == 1 and "TipNorth" or "TipSouth"}))
    end
    -- The pipe: a glass tube with bands, and a joint in every corner. The pylon carries one end, a post under the corner
    -- beside the press the other. Between those two everybody walks to the pad, so nothing stands there.
    local line = Layout.Pipe
    for i = 1, #line - 1 do
        local from, to = line[i], line[i + 1]
        local long = (to - from).Magnitude
        local flat = math.abs((to - from).Unit.Y) < .5
        local at = CFrame.lookAt(from, to, if flat then Vector3.yAxis else Vector3.xAxis) * cf(0, 0, -long / 2) * rot(0, pi / 2, 0)
        local tube = b.part("Tube", v(long, 1.1, 1.1), at, C.Ice, {alpha = .5, shadow = false})
        tube.Shape = Enum.PartType.Cylinder
        if i > 1 then b.set("PipeJoint", from.X, from.Y - 1, from.Z, 0, 1, {shadow = false}) end
        local bands = flat and math.floor(long / 5) or 0
        for k = 1, bands do
            local p = from:Lerp(to, k / (bands + 1))
            b.set("PipeBand", p.X, p.Y, p.Z, math.abs((to - from).Unit.X) > .5 and 0 or 90, 1, {shadow = false})
        end
    end
    b.set("PipeMouth", line[1].X, line[1].Y - .4, line[1].Z, 0, 1, {shadow = false})
    b.set("PipePost", line[3].X, 0, line[3].Z)
    b.hull(line[3].X - .5, 0, line[3].Z - .5, line[3].X + .5, 9, line[3].Z + .5)
    -- On the low rail, beside the Kaiju and never in front of it.
    b.sign("CHARGE", cf(-37, 3, 17.6) * rot(0, -pi / 2, 0), 3.8, C.Charge, {height = 1.1})
    -- The converter comes with the first element: what goes in on one side comes out in another colour.
    if tier == 1 then return end
    converter(b, -43.6, 19.4, 95)
    b.sign("CONVERTER", cf(-43.6, 6.9, 19.4) * rot(0, pi / 2, 0), 3.2, C.Lab, {height = .8, both = true})
end

function Modules.Gate(b, tier)
    -- Opening for the Kaiju: 26 x 28 for an Adult, 38 x 43 for an evolved one.
    local w, h, p = 26, 28, 7
    if tier == 2 then w, h, p = 38, 43, 9 end
    local side = tier == 1 and 22 or 30
    b.pave(-14, -48, 14, -31)
    b.set(tier == 1 and "GateOne" or "GateTwo", 0, 0, -53)
    for _, s in {-1, 1} do
        local x = s * (w / 2 + p / 2)
        b.hull(x - p * .7, 0, -58.6, x + p * .7, h, -48)
        b.wall(s * side, -47.6, s * side, -33.6, {panels = C.Charge})
        b.corner(s * side, -32, 1.3)
        b.hazard(cf(s * (w / 2 - 1.4), .2, -40) * rot(0, pi / 2, 0), 15, 1.6)
        b.part("Rail", v(.4, h * .5, .4), v(s * (w / 2 + .3), h * .4, -48.6), tier == 1 and C.Charge or C.Lab, {neon = true, shadow = false})
        if tier == 1 then b.rail(s * 22, -40.4, s * 31, -40.4, {height = 12}) end
        b.set("RockA", s * (side + 5), -.4, -47, s * 40, 1.7, {solid = true})
        b.plant("BigLeaf", s * (side + 3.4), -41, .8)
    end
    -- Closed blast door. Light only shows in the seam between the leaves and along the sill.
    local color = tier == 1 and C.Charge or C.Lab
    b.set("BlastDoor", 0, 0, -54.6, 0, v(w / 26, h / 28, 1))
    local seam = b.part("Seam", v(.5, h * .94, .5), v(0, h * .47, -54), color, {neon = true, shadow = false})
    b.part("Sill", v(w - 1, .24, .5), v(0, .24, -52.6), color, {neon = true, shadow = false})
    b.light(seam, color, 26, .8)
    b.collider(-side, -52, side, -52, 14, 1)
    b.sign("ATTACK GATE", cf(0, h + p * .5, tier == 1 and -48 or -46.9), tier == 1 and 14 or 20, C.Build, {height = tier == 1 and 2.6 or 3.6})
    b.set("Kiosk", 12, .05, -38, 0, .9, {solid = true})
    b.sign("CITIES", cf(11.1, 4.5, -38) * rot(0, -pi / 2, 0), 5, C.Charge, {height = 2})
    b.pad("Deploy", Pads.Deploy, C.Build, 3.6)
    if tier == 1 then return end
    for _, s in {-1, 1} do
        b.lamp(s * 17, -34, C.Lab)
        b.set("PowerBank", s * 26, .05, -44, 0, 1.11, {solid = true})
    end
    b.stand("Ring", v(17, .5, 17), v(0, .1, -44), C.Lab, {neon = true, spin = .5})
end

function Modules.Intake(b, tier)
    b.pave(47, -37, 86, -13)
    b.wall(48, -37.6, 58, -37.6, {panels = tier >= 2 and C.Feed or nil})
    b.wall(72, -37.6, 85, -37.6, {panels = tier >= 2 and C.Feed or nil})
    b.rail(86, -36, 86, -14)
    for _, p in {{46.6, -37.6}, {86, -37.6}, {86, -13}} do b.corner(p[1], p[2]) end
    b.hazard(cf(65, .2, -23.4), 9, 1.4)
    -- Arrival tunnel and belt.
    b.set("IntakeHouse", 65, .05, -34.6)
    b.hull(59, 0, -37, 71, 6.4, -32.6)
    b.hull(61.6, 0, -32.6, 68.4, 1.2, -25)
    b.block(62.4, 1.3, -32.5, 67.6, 1.6, -32.3, C.Feed, {name = "ChuteLight", neon = true, shadow = false})
    b.sign("LOOT INTAKE", cf(65, 7.9, -32), 9.4, C.Build)
    -- One bay per combat material. Facility fills these with crates from the player's stock.
    for _, x in {49.6, 55.4, 74.6, 80.4} do b.block(x - 2.5, 0, -35.6, x + 2.5, .16, -28, C.StoneDeep, {name = "Bay", shadow = false, floor = true}) end
    b.board("LOOT INTAKE", 75.4, -14.6, 0, 12, C.Build, {name = "LootBoard", height = 1.8, ink = C.Window, both = true, y = 4.8})
    b.set("Cart", 82, .05, -19, 57, 1, {solid = true})
    if tier == 1 then return end
    -- Tower crane over the belt.
    b.set("Crane", 80, 0, -41, 158, .95)
    b.hull(77, 0, -44, 83, 12, -38)
    b.set("Crate", 69, 8.6, -36.6, 0, .89)
    b.set("PowerBank", 49.4, .05, -17, 0, 1.05, {solid = true})
end

function Modules.Workshop(b, tier)
    b.pave(47, -13, 65, 12)
    -- Upgrade terminal faces the habitat gate.
    b.set("Kiosk", 60.6, .05, 0, 0, 1, {solid = true})
    b.sign("UPGRADES", cf(58.2, 5, 0) * rot(0, -pi / 2, 0), 6, C.Build, {name = "UpgradeScreen", height = 2.8, ink = C.Ice})
    b.pad("Upgrade", Pads.Upgrade, C.Build, 3.4)
    b.set("Shed", 76, 0, -1, 0, v(1, 1, 1))
    b.hull(66.6, 0, -10.4, 85.6, 9, 8.4)
    b.sign("WORKSHOP", cf(65.8, 8.4, -1) * rot(0, -pi / 2, 0), 12.4, C.Build, {height = 1.9})
    b.set("Drum", 62.6, .05, -8.6, 0, 1, {solid = true})
    b.set("Crate", 63, .05, 8, 0, .94, {solid = true})
    if tier == 1 then return end
    -- Machine annex on the roof side and a turning gear.
    b.set("PressTwo", 73, 9.6, -1, 90, 1.1)
    b.stand("Gear", 1.3, v(66.2, 1, -9), C.Build, {spin = .8, name = "BigGear"})
    b.set("PowerBank", 63.4, .05, -12, 0, 1, {solid = true})
    if tier == 2 then return end
    -- Power core and a second crane.
    b.set("PressThree", 80.6, 9.6, -1, 0, .9)
    b.vat(91, .02, -6, .9, C.Build)
    b.vat(91, .02, 2, .9, C.Charge)
    b.set("PipeArch", 91, 7, -6, -90, v(8 / 6, .8, .9))
    b.set("Dish", 76, 9.4, 5.4, 210, .5)
end

function Modules.Lab(b, tier)
    local x, z = 74, 24.5
    b.set("LabBase", x, 0, z)
    for i = 0, 2 do b.part("Collider", v(20.6, 8, 8.6), cf(x, 4, z) * rot(0, i * pi / 3, 0), C.Hull, {solid = true, alpha = 1, shadow = false}) end
    b.hull(x - 12.4, 0, z - 3, x - 8, 6.4, z + 3)
    b.sign("LABORATORY", cf(x - 12.7, 8.2, z) * rot(0, -pi / 2, 0), 9.6, C.Lab, {height = 2})
    b.vat(52, .02, 17, .95, C.Lab, {inside = "Agave"})
    b.vat(52, .02, 32, .95, C.Charge, {inside = "Fern"})
    b.set("Desk", 58.6, .02, 33.6, 180, 1, {solid = true})
    b.crystals(61, 14.8, .8, C.Lab)
    b.pad("Research", Pads.Research, C.Lab, 3)
    for _, p in {{58.4, 15}, {63.6, 36}} do b.plant("Agave", p[1], p[2], .9) end
    if tier == 1 then return end
    -- Second storey with the big dish: the crown of the base.
    b.set("LabTop", x, 8.1, z)
    b.moves(b.set("Dish", x, 15.8, z, 225, 1.2), "FacilitySearch", v(x, 15.8, z))
    b.part("LabLight", v(.5, .5, 5), v(x - 8.6, 9, z), C.Lab, {neon = true, shadow = false})
    b.vat(90, .02, 18, 1.05, C.Lab, {inside = "Bush"})
    b.vat(90, .02, 31, 1.05, C.Bloom, {inside = "Agave"})
    b.crystals(66, 37.4, 1.1, C.Lab)
end

-- Marked lots for the next building. They say what opens them, not how it works.
local function lot(b, x1, z1, x2, z2)
    b.block(x1, -.5, z1, x2, .12, z2, C.StoneDeep, {name = "Lot", solid = true, floor = true, shadow = false})
    for _, z in {z1 + .8, z2 - .8} do
        for x = x1 + 1, x2 - 4, 6 do b.block(x, .1, z - .22, x + 3.4, .2, z + .22, C.Build, {name = "Dash", shadow = false}) end
    end
    for _, x in {x1 + .8, x2 - .8} do
        for z = z1 + 2, z2 - 4, 6 do b.block(x - .22, .1, z, x + .22, .2, z + 3.4, C.Build, {name = "Dash", shadow = false}) end
    end
end
Modules.Site = {
    Gate = function(b, text)
        lot(b, -17, -47, 17, -28)
        for _, x in {-13, 13} do
            b.corner(x, -38)
            b.part("Beacon", v(1.2, .9, 1.2), v(x, 5.4, -38), C.Build, {neon = true, shadow = false})
        end
        b.board(text, 0, -37, 0, 20, C.Build, {height = 3, y = 5.6})
    end,
    Lab = function(b, text)
        lot(b, 56, 13, 87, 36)
        b.set("Crate", 76, .05, 29, 0, 1.11, {solid = true})
        b.set("Crate", 69, .05, 31, 34, .94, {solid = true})
        b.board(text, 58, 24.5, -90, 14, C.Lab, {height = 3, y = 5.6, both = true})
    end,
}

-- Pivot of each module: templates keep it, so a hand-made replacement lands on the same spot.
Modules.Anchors = {
    Grounds = v(0, 0, 0), Habitat = v(0, 0, 0), Hatchery = v(24, 0, 19.5), Field = v(-69, 0, -20.5), Processor = v(-70, 0, 20.5),
    Storage = v(-55.6, 0, 14), Turbo = v(-67.5, 0, 14), Station = v(-42, 0, 14), Gate = v(0, 0, -40), Intake = v(65, 0, -26),
    Workshop = v(65, 0, -1.5), Lab = v(65, 0, 23.5),
}
return Modules
