-- Magma: the mountain answers him. A crack runs from the volcano to his feet and lava climbs into his body
-- until he sets to stone. A statue stands on the lawn. Then the crust bursts, and six fountains stand around him.
local Ease = require(script.Parent.Parent.Ease)
local Data = require(game.ReplicatedStorage.FeedYourKaijuShared.Archipelago)
local v, cf, angles = Vector3.new, CFrame.new, CFrame.Angles
local ramp, hit, out, into, mix, window, spread, rand = Ease.ramp, Ease.hit, Ease.out, Ease.into, Ease.mix, Ease.window, Ease.spread, Ease.rand
local lava, core, ember, stone, crust = Color3.fromHex("FF5A14"), Color3.fromHex("FFC25A"), Color3.fromHex("FF8A2E"), Color3.fromHex("645650"), Color3.fromHex("3E322E")
local steam = Color3.fromHex("B09C90")

return function(s)
    local T, a, H, draw, light = s.T, s.a, s.height, s.draw, s.light
    local F = s.frame
    -- The volcano stands somewhere else for every island: everything here turns towards it.
    local peak = F:PointToObjectSpace(v(table.unpack(Data.Crater)))
    local way = (peak * v(1, 0, 1)).Unit
    local side = way:Cross(Vector3.yAxis)
    -- Of the two sides, the one that keeps the camera over the lawn and the lagoon.
    if side.X < 0 then side = -side end
    -- The first picture: from above, over his back, to the mountain. What it throws up is drawn close by, on the
    -- line from the camera to the real crater, so it stands above whatever is in between.
    local lookout = (-way * 50 + side * 15 + v(0, 27, 0)) * a
    local crater = lookout + (peak - lookout).Unit * 260
    local style = {}
    function style.eyes(t) return .05 + 1.35 * ramp(t, T.S + .38, T.S + .46) end

    style.shots = {
        {from = 0, to = 1.15, clear = s.body, view = function(t, u)
            return lookout + way * 4 * u * a, way * 60 + side * 3 + v(0, 27 + 9 * u, 0), 58, 0, .5 * ramp(t, .4, .9)
        end},
        -- With the crack to his feet.
        {from = 1.15, to = T.B, lens = 14, clear = {v(0, 4, 0), v(0, 12, 0), v(0, 20, 0), way * 14 * a + v(0, 1, 0), way * 24 * a + v(0, 1, 0)}, view = function(_, u)
            return (way * mix(50, 40, Ease.smooth(u)) + side * 9 + v(0, 9, 0)) * a, (way * mix(16, 4, u) + v(0, mix(6, 12, u), 0)) * a, 60, .05, .7
        end},
        -- One slow look upwards, as heavy as he is.
        {from = T.B, to = T.C, still = 1, clear = s.body, view = function(t, u)
            local shake = 0
            for i = 0, 4 do shake += .7 * hit(t, T.B + .15 + i * .5, .35) end
            return v(7, 2.2, 33 - 5 * u) * a, v(0, mix(4, 19, Ease.smooth(u)), 2) * a, 56, 0, .25 + shake
        end},
        {from = T.C, to = T.C2, clear = {v(8.7, 14.9, 9), v(6, 14, 4), v(0, 22, 6), v(4, 18, 6)}, view = function(t, u)
            return v(14, 8, 27 - 2 * u) * a, v(4.6, 17, 6) * a, 54 - 3 * u, 0, .3 + .6 * hit(t, T.C + .3, .4)
        end},
        {from = T.C2, to = T.C3, clear = {v(0, 17, -4), v(0, 21, -2), v(2, 9, -8)}, view = function(t, u)
            return v(12, 3.5, -23 + 2 * u) * a, v(0, 17 + 2 * u, -2) * a, 50, 0, .3 + .6 * hit(t, T.C2 + .22, .4)
        end},
        {from = T.C3, to = T.D, clear = {v(0, 23, 7), v(0, 26, 6)}, view = function(t, u)
            return v(-8, 13, 25 - u) * a, v(-.6, 21.8, 8.5) * a, 46 - 3 * u, 0, .3 + .6 * hit(t, T.C3 + .25, .4)
        end},
        {from = T.D, to = T.S, clear = s.body, view = function(_, u)
            return v(-16, 7.5, 38) * a, v(0, 13.5, 0) * a, 58 - 2 * u, 0, .3 * (1 - u)
        end},
        {from = T.S, to = T.E, clear = s.bust, view = function(t, u)
            return v(-7, 9.5, 34 - 2 * u) * a, v(0, 15.8, 11) * a, 34, 0, .5 * ramp(t, T.E - .2, T.E)
        end},
        {from = T.E, to = T.F, still = 1, lens = 12, clear = s.body, view = function(t)
            local k = out(s.since(t) / 1.15)
            return v(mix(3, 11, k), mix(5, 7, k), mix(34, 64, k)) * a, v(0, mix(16, 20, k), 0) * a, mix(52, 72, k), 0, 3 * hit(t, T.E, 1.3)
        end},
    }
    style.cues = {
        {.05, "Rumble", 1.1, .8}, {.35, "BassFar", 1, .7}, {.4, "Boom", .7, .8}, {1.1, "Rocks", 1, .8, .5}, {1.15, "Slide", 1, 1, .2}, {.2, "Styx", 1, 1, 7},
        {T.B + .15, "Step", .9, .9}, {T.B + .65, "Step", .95, .86}, {T.B + 1.15, "Step", 1, .82}, {T.B + 1.65, "Step", 1.05, .78}, {T.B + 2.15, "Step", 1.1, .74}, {T.B + .2, "Fire", .8}, {T.B + 1.2, "Fire", .9, .9}, {T.B + 2, "Growl", .9, .8},
        {T.C + .26, "Crack3", 1.2, .6}, {T.C + .3, "Fire", 1, 1}, {T.C2 + .18, "Crack3", 1.2, .5}, {T.C2 + .22, "Rocks", 1, 1, .7}, {T.C3 + .2, "Crack3", 1.3, .45}, {T.C3 + .25, "Fire", 1, .8},
        {T.D, "Slide", .9, .7, .2}, {T.D + .2, "Bone", .8, .6}, {T.D + .45, "Groan", .8, .6}, {T.S + .36, "Tick", 1.4, .6}, {T.S + .4, "Crack1", .7, .7},
        {T.E, "Boom", 1.2, .9}, {T.E, "BassLoud", 1.1, .8}, {T.E, "SubBoom", 1, 1, .5}, {T.E + .05, "RoarBig", 1.2, .85, 2.6}, {T.E + .1, "Rocks", 1.2, .9, .6}, {T.E + .1, "Fire", 1.3, .7}, {T.E + .45, "Slide", 1},
        {T.F, "Step", 1, .85}, {T.F + .05, "HeroEmber", 1.1}, {T.F + 1, "Rumble", .5},
    }

    -- What sets first, from the ground up.
    local SET = {{"Base", "Tail"}, {"ClawL", "ClawR", "ArmL", "ArmR"}, {"Chest"}, {"Neck", "Head", "Jaw"}}
    local answered, again = false, false

    function style.step(t, age)
        if t > .3 and not answered then answered = true if s.island then s.island.react("Crater") end end
        local calm = 1 - ramp(t, T.F, T.F + 1.6)
        light.mood("Ember", ramp(t, .1, 1.6) * mix(.4, 1, calm))
        light.mood("Dark", .5 * window(t, T.S - .1, T.S + .1, T.E - .03, T.E))
        -- Fire over the mountain, with ash above it.
        if t < T.B + .1 then
            local tall = 62 * Ease.back((t - .34) / .4, 1.1) * (1 - ramp(t, 1.5, T.B))
            if t > .34 and tall > 1 then
                for j = 0, 3 do
                    local h, w = tall * (1 - j * .2), 4 + j * 5
                    draw.part("Block", F * cf(crater + v(0, h / 2 - 4, 0)) * angles(0, j * .7 + t, 0), v(w, h, w), j == 0 and core or lava:Lerp(core, .5 - j * .16), j * .14)
                end
            end
            draw.burst(1300, F * (crater + v(0, 40, 0)), t - .4, 1.5, 26, {"Block", v(5, 5, 5), ember}, {34, 74}, 1.6, 60)
            for i = 1, 9 do
                local u = math.clamp((t - .34 - i * .07) / 1.5, 0, 1)
                if u <= 0 then continue end
                draw.part("Puff", F * cf(crater + v(spread(i, -26, 26) * u, 30 + 52 * out(u) + spread(i * 3, -8, 8), spread(i * 5, -18, 18) * u)) * angles(i, i * 2, 0), spread(i * 7, 8, 15) * (.3 + .7 * out(u)), i % 2 == 0 and crust or stone, 0, draw.Flat)
            end
        end
        -- The crack from the mountain, and the web it makes under him.
        local run = math.clamp((t - 1.12) / .72, 0, 1) ^ 1.4
        local cool = 1 - .75 * window(t, T.D, T.S, T.E - .05, T.E) - .55 * ramp(t, T.F + .4, T.F + 3)
        local heat = lava:Lerp(core, .3 + .3 * math.sin(t * 6)):Lerp(crust, 1 - cool)
        if t > 1.1 then
            local n, last = 13, way * 56 * a
            for i = 1, n do
                local u = math.clamp(run * n - i + 1, 0, 1)
                if u <= 0 then break end
                local r = 56 * (1 - i / n) * a
                local point = way * r + side * spread(i * 3, -3.4, 3.4) * math.sin(i / n * math.pi) * a
                local stop = last:Lerp(point, u)
                draw.strip(F * (last + v(0, .1, 0)), F * (stop + v(0, .1, 0)), 2.6, crust, 0, draw.Flat)
                draw.strip(F * (last + v(0, .16, 0)), F * (stop + v(0, .16, 0)), 1.2, heat)
                if u < 1 then draw.light(F * (stop + v(0, 2, 0)), lava, 26, 2.4) end
                -- Sods are pushed up beside it.
                for j = -1, 1, 2 do draw.part("CragB", F * cf(point + side * j * 1.7 * a) * angles(j * .5, i, .4), .11 * u * a, stone, 0, draw.Flat) end
                last = point
            end
        end
        draw.cracks(3, F * cf(0, .12, 0), 25 * a, 9, ramp(t, 1.85, T.B + 1.4), .9, heat, crust)
        local pool = ramp(t, T.B, T.B + 1.2)
        if pool > 0 then draw.part("Rod", F * cf(0, .1, .5 * a) * angles(0, 0, math.pi / 2), v(.24, 17 * pool * a, 17 * pool * a), heat) end
        -- Glow from below while it climbs into him.
        local level = mix(3, 20, ramp(t, T.B, T.C))
        draw.light(F * (v(3, level * .6, 11) * a), lava, 48, (2.6 + .8 * math.sin(t * 13)) * window(t, T.B, T.B + .4, T.D, T.S - .1) + 1.8 * ramp(t, T.F, T.F + .4))
        for i = 0, 4 do
            local moment = T.B + .15 + i * .5
            draw.dust(i * 9, F * Vector3.zero, t - moment, 1.3, 7, (7 + i) * a, .85, steam)
            draw.burst(i * 31, F * (v(0, 4 + i * 4.6, 2) * a), t - moment, .8, 12, {"Block", v(.4, .4, .4), ember}, {7, 17}, 1.2, 26, F.Y)
            light.flash(.2 * hit(t, moment, .3))
        end
        -- Each new part breaks through hot stone.
        for i, at in {T.C + .3, T.C2 + .22, T.C3 + .25} do
            local where = s.new.at(({"ClawR", "Chest", "Head"})[i], 0, i == 3 and 6 or 4, i == 2 and -3 or 2)
            draw.burst(i * 70, where, t - at, 1, 18, {"CragB", .16 * a, stone, draw.Flat}, {10, 24}, 1, 44, F.Y)
            draw.burst(i * 80, where, t - at, .8, 18, {"Block", v(.36, .36, .36), core}, {9, 22}, 1, 30)
            light.flash(.42 * hit(t, at, .3))
            draw.light(F * (v(i == 2 and 9 or -9, ({9, 19, 25})[i], i == 2 and -13 or 13) * a), ember, 40, 1.7 * hit(t, at, .7) + .8 * window(t, at - .3, at, at + .6, at + .7))
        end
        -- He sets to stone, from his feet to his horns.
        for i, joints in SET do
            local k = t < T.E and ramp(t, T.D - .1 + (i - 1) * .17, T.D + .22 + (i - 1) * .17) or 0
            s.new.body(k * .96, stone, joints)
        end
        local set = window(t, T.D, T.S - .05, T.E, T.E + .01)
        if set > 0 then
            for i, p in {{"Chest", 4, 6, 3}, {"Chest", -5, 3, 2}, {"Chest", 0, 8, -4}, {"Neck", 2.6, 1, -2, .3}, {"ArmL", -1, 0, 1}, {"ArmR", 1, 0, 1}, {"ClawL", 0, -3, 2}, {"ClawR", 0, -4, 2}, {"Head", -2.2, 3.4, -2.6, .2}, {"Tail", 1, 0, -5}, {"Tail", 5, -2, -13}, {"Chest", 0, -1, 4}} do
                local u = Ease.back(set * 1.6 - i * .05, 1)
                if u > 0 and set * 1.6 > i * .05 then draw.part(i % 2 == 0 and "CragC" or "CragB", cf(s.new.at(p[1], p[2] * a, p[3] * a, p[4] * a)) * angles(i, i * 2, i * 3), (p[5] or .42) * u * a, i % 3 == 0 and crust or stone, 0, draw.Flat) end
            end
        end
        -- Ash drifts down in the silence.
        local ash = window(t, T.D, T.S, T.E, T.E + .1)
        for i = 1, math.floor(26 * draw.share) do
            local u = (t * .12 + rand(i)) % 1
            draw.part("Block", F * cf(spread(i * 3, -12, 12) * a, 34 * (1 - u) * a, spread(i * 5, 0, 20) * a) * angles(t + i, i, t), v(.26, .06, .26), steam, 1 - .8 * ash, draw.Flat)
        end
        if t > T.S + .36 and t < T.E then
            local k = ramp(t, T.S + .36, T.E)
            draw.light(s.new.at("Head", 0, 3 * a, 9 * a), lava, 24, 1 + 3 * k)
            draw.burst(900, s.new.at("Head", 0, 3 * a, 5 * a), t - T.S - .38, .5, 8, {"CragB", .06 * a, stone, draw.Flat}, {3, 8}, .6, 30)
        end
        if age > 0 then
            if not again then again = true if s.island then s.island.react("Crater") s.island.react("Gulls") s.island.react("Gust") end end
            light.flash(1 * hit(t, T.E, .55))
            draw.burst(1000, F * v(0, H * .5, 0), age, 1.9, 46, {"CragB", .34 * a, crust, draw.Flat}, {26, 58}, 1, 50, F.Y)
            draw.burst(1100, F * v(0, H * .5, 0), age, 1.5, 40, {"Block", v(.7, .7, .7), core}, {22, 54}, 1.1, 40, F.Y)
            draw.dust(33, F * Vector3.zero, age, 1.7, 20, 32, 2.1, steam)
            local u = age / 1.1
            if u < 1 then draw.ring(F * cf(0, .5, 0), 7 + 70 * out(u), 3 * (1 - u) + .3, 3.4 * (1 - u) + .1, ember, .1 + .85 * u, 44) end
            -- Six fountains, one after the other around him.
            for i = 1, 6 do
                -- The player stands between two of them.
                local turn = (i + .5) / 6 * math.pi * 2
                local foot = v(math.sin(turn), 0, math.cos(turn)) * 19 * a
                local mine = age - .06 * i
                local tall = 30 * a * Ease.back(mine / .3, 1.2) * (1 - ramp(mine, .75, 1.5))
                if mine > 0 and tall > .5 then
                    for j = 0, 3 do
                        local h = tall * (1 - j * .2)
                        local w = (1.1 + j * 1.15) * a * (.9 + .1 * math.sin(t * 31 + j + i))
                        draw.part("Block", F * cf(foot + v(0, h / 2, 0)) * angles(0, j * .7 + t * 2, 0), v(w, h, w), j == 0 and core or lava:Lerp(core, .5 - j * .16), j * .16)
                    end
                    draw.burst(i * 200, F * (foot + v(0, tall * .9, 0)), mine - .2, 1.1, 9, {"Block", v(.8, .8, .8), ember}, {8, 18}, 1.4, 42, F.Y)
                end
            end
            draw.light(F * v(0, H * .55, 12), ember, 46, 3.4 * hit(t, T.E, 1.3))
            draw.light(F * v(0, 9, -16), lava, 60, 3.5 * hit(t, T.E, 1.6))
        end
        -- Embers rise around the finished one.
        if t > T.F - .4 then
            for i = 1, math.floor(44 * draw.share) do
                local u = (t * spread(i, .16, .3) + rand(i * 3)) % 1
                local turn, r = i * 2.4 + u * 1.2, spread(i * 5, 6, 26) * a
                local size = .34 * math.sin(u * math.pi)
                draw.part("Block", F * cf(math.sin(turn) * r, u * 32 * a, math.cos(turn) * r) * angles(t * 2 + i, i, 0), v(size, size, size), i % 3 == 0 and core or ember)
            end
        end
    end
    return style
end
