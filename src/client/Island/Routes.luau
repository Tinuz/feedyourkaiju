-- Fixed routes of everything that travels around the islands, {x, y, z} in studs. Plot-local, except the boat's.
-- tools/facility-art/check_routes.py measures their distance to every mesh. Run it after a change.
local Data = require(game.ReplicatedStorage.FeedYourKaijuShared.Archipelago)
local Routes = {
    -- World coordinates: in from the east, around the buoy in the lagoon and out to the south.
    Skiff = {{980, -5.1, 40}, {760, -5.1, 60}, {560, -5.1, 30}, {380, -5.1, 4}, {210, -5.1, 0}, {130, -5.1, -22}, {68, -5.1, -66}, {0, -5.1, -86},
        {-64, -5.1, -62}, {-88, -5.1, 0}, {-66, -5.1, 60}, {-14, -5.1, 104}, {0, -5.1, 170}, {-6, -5.1, 300}, {-60, -5.1, 470}, {-180, -5.1, 660}, {-330, -5.1, 860}},
    -- Along the own coast from west to east, over the head of the Titan on guard, then out to sea.
    Gulls = {{-470, 62, -60}, {-300, 57, 10}, {-170, 55, 66}, {-66, 56, 100}, {8, 30, 98}, {60, 18, 84}, {128, 27, 52}, {182, 31, -30}, {290, 40, -150}, {430, 60, -260}},
    -- Up from the west coast when the crater wakes.
    Startled = {{-150, 8, -58}, {-128, 24, -36}, {-92, 40, -8}, {-40, 52, 40}, {40, 60, 100}, {170, 80, 130}, {360, 100, 120}},
    -- Inspection rounds. Every round starts and ends above the charging pad.
    Drone = {
        Falls = {{38, 8.2, -48}, {38.5, 15, -43}, {47, 21, -40}, {59, 20, -46}},
        FallsHome = {{59, 20, -46}, {47, 21, -40}, {38.5, 15, -43}, {38, 8.2, -48}},
        Quay = {{38, 8.2, -48}, {38, 15, -43}, {46, 21, -24}, {48, 19, 4}, {42, 16, 34}, {28, 11, 56}},
        QuayHome = {{28, 11, 56}, {42, 17, 32}, {46, 20, 2}, {46, 21, -24}, {38, 15, -43}, {38, 8.2, -48}},
    },
    Fish = {{-24, -6.3, 66}, {-8, -6.6, 80}, {8, -6.4, 90}, {26, -6.9, 84}, {34, -6.6, 74}, {25, -6.1, 71}, {12, -6.8, 86}, {-8, -7, 86}, {-32, -6.8, 80}},
}

-- Leads the eye towards the far city when somebody is about to leave: up from the pad, then straight there.
function Routes.toCity(origin)
    local rise = {{38, 8.2, -48}, {38, 16, -43}, {52, 27, -38}}
    local from = Vector3.new(60, 40, -24)
    local city = origin:PointToObjectSpace(Vector3.new(Data.City[1], 0, Data.City[2]))
    local way = ((city - from) * Vector3.new(1, 0, 1)).Unit
    local out = table.clone(rise)
    for _, step in {{0, 40}, {60, 62}, {150, 82}, {320, 96}} do
        local at = from + way * step[1]
        table.insert(out, {at.X, step[2], at.Z})
    end
    local back = {}
    for i = #out, 1, -1 do table.insert(back, out[i]) end
    return out, back
end

return Routes
