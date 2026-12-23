-- Tide: the storm chooses him. Lightning strikes the tail, the back, the neck and the horns one after the
-- other. The lagoon rises, closes over him, and the last strike turns it into rain.
local Ease = require(script.Parent.Parent.Ease)
local v, cf, angles = Vector3.new, CFrame.new, CFrame.Angles
local ramp, hit, out, mix, window, spread, rand = Ease.ramp, Ease.hit, Ease.out, Ease.mix, Ease.window, Ease.spread, Ease.rand
local cyan, foam, water, deep, slate = Color3.fromHex("28E4F2"), Color3.fromHex("D9FAF1"), Color3.fromHex("18BBC4"), Color3.fromHex("105896"), Color3.fromHex("3A4A60")
local white = Color3.new(1, 1, 1)

return function(s)
    local T, a, H, draw, light = s.T, s.a, s.height, s.draw, s.light
    local F = s.frame
    -- Moment, joint, on which side of it the bolt lands, where the bolt comes from.
    local strikes = {
        {T.B + .15, "Tail", v(.35, .3, -1), v(-14, 70, -34)}, {T.B + .72, "Chest", v(0, 1, -.5), v(20, 72, 6)},
        {T.B + 1.27, "Neck", v(0, 1, -.4), v(-18, 72, 14)}, {T.B + 1.8, "ClawR", v(.5, .6, .6), v(22, 70, 20)}, {T.B + 2.2, "Head", v(0, 1, 0), v(4, 78, -4)},
    }
    local style = {rise = {}}
    for i, strike in strikes do style.rise[i] = strike[1] end

    -- A camera that is thrown at its subject by every strike.
    local function whip(u, x, y) return v(x * (1 - out(u * 5)), y * (1 - out(u * 5)), 0) end
    style.shots = {
        {from = 0, to = T.B, clear = s.body, view = function(t, u)
            return v(mix(-22, -19, u), mix(5.5, 3, u), mix(30, 25, u)) * a, v(1, mix(12.5, 16.5, u), -1) * a, 60, 0, .1 * ramp(t, .8, 2)
        end},
        {from = T.B, to = T.B + .6, clear = {v(3, 6, -14), v(0, 14, -3), v(0, 20, 0)}, view = function(t, u)
            return v(-11, 2.4, -27) * a, (v(2, 10, -9) + whip(u, 9, 6)) * a, 62 - 4 * u, 0, .8 * hit(t, T.B + .15, .4)
        end},
        {from = T.B + .6, to = T.B + 1.15, clear = {v(0, 16, 0), v(0, 22, 2)}, view = function(t, u)
            return v(20, 9, -9) * a, (v(0, 18, 0) + whip(u, -10, -6)) * a, 54 - 4 * u, .06, .8 * hit(t, T.B + .72, .4)
        end},
        {from = T.B + 1.15, to = T.B + 1.7, clear = {v(0, 20, 2), v(0, 24, 5)}, view = function(t, u)
            return v(-12, 15, 14) * a, (v(0, 21.5, 2) + whip(u, 9, 7)) * a, 48 - 4 * u, -.06, .8 * hit(t, T.B + 1.27, .4)
        end},
        {from = T.B + 1.7, to = T.C, clear = {v(0, 20, 4), v(0, 25, 6)}, view = function(t, u)
            return v(9, 11, 23) * a, (v(0, 21, 4) + whip(u, 0, -9)) * a, 50 - 6 * u, 0, .8 * math.max(hit(t, T.B + 1.8, .4), hit(t, T.B + 2.2, .5))
        end},
        {from = T.C, to = T.C2, clear = {v(8.7, 14.9, 9), v(6, 14, 4), v(0, 22, 6), v(4, 18, 6)}, view = function(t, u)
            return v(15, 13.6 + u, 25.5 - 2.2 * u) * a, v(4.6, 17.4, 6) * a, 52 - 4 * u, .05, .35 * hit(t, T.C + .3, .4)
        end},
        {from = T.C2, to = T.C3, clear = {v(0, 17, -4), v(0, 21, -2), v(2, 9, -8)}, view = function(t, u)
            return v(-9 + 2 * u, 6.5, -21) * a, v(0, 18.5 + 2 * u, -3) * a, 50 - 3 * u, -.05, .35 * hit(t, T.C2 + .22, .4)
        end},
        {from = T.C3, to = T.D, clear = {v(0, 23, 7), v(0, 26, 6)}, view = function(t, u)
            return v(8, 15, 25 - 2 * u) * a, v(-.6, 21.6 + u, 8.5) * a, 46 - 5 * u, .04, .35 * hit(t, T.C3 + .25, .4)
        end},
        {from = T.D, to = T.S, clear = s.body, view = function(t, u)
            return v(-17, 8.5, 39) * a, v(0, 14, 0) * a, 60 + 3 * u, 0, .3 * ramp(t, T.D, T.S)
        end},
        {from = T.S, to = T.E, clear = s.bust, view = function(_, u)
            return v(-4, 10, 36 - 3 * u) * a, v(0, 15.6, 11) * a, 34 - 3 * u, 0, 0
        end},
        {from = T.E, to = T.F, still = 1, lens = 12, clear = s.body, view = function(t)
            local k = out(s.since(t) / 1.15)
            return v(mix(1, 13, k), mix(12, 9, k), mix(32, 64, k)) * a, v(0, mix(18, 19, k), 0) * a, mix(48, 72, k), .05 * (1 - k), 2.2 * hit(t, T.E, 1.2)
        end},
    }
    style.cues = {
        {.05, "Wave", .5, .8}, {.3, "Thunder2", .5, .8}, {.2, "Rumble", .5}, {.1, "Rise", .5, 1, 5.5}, {.9, "Rain", .8},
        {T.B + .1, "Zap", 1}, {T.B + .13, "Bass", .7}, {T.B + .68, "Zap2", 1}, {T.B + .7, "Bass", .75, 1.06}, {T.B + 1.22, "Zap", 1.1, 1.1}, {T.B + 1.25, "Bass", .8, 1.12},
        {T.B + 1.75, "Zap2", 1.1, 1.15}, {T.B + 2.15, "Zap", 1.2, 1.2}, {T.B + 2.18, "Thunder", .9, 1, 1}, {T.B + .3, "Arc", .7},
        {T.C + .25, "Bone", .9}, {T.C + .3, "Arc2", .8}, {T.C2 + .2, "Crack3", .9, .7}, {T.C2 + .3, "Bone", .8, .9}, {T.C3 + .2, "Crack3", 1, .6}, {T.C3 + .1, "Growl", .9},
        {T.D, "Splash", .8, .8}, {T.D + .1, "Suck2", .8},
        {T.E, "Boom", 1}, {T.E, "BassLoud", 1}, {T.E + .02, "Thunder2", 1.2, 1, .7}, {T.E + .1, "RoarBig", 1.2, 1, 2.6}, {T.E + .15, "Splash", 1}, {T.E + .05, "Hit", 1, 1, .2},
        {T.F, "Step", .9}, {T.F + .1, "HeroSea", 1, 1, 1.6}, {T.F + 1.2, "Thunder", .35, .8, .6},
    }

    -- The dome: tiles of water in rings around him. up: how far it has risen. burst: seconds since it broke.
    local ROWS, COLS = 6, 15
    local function dome(t, up, burst)
        -- In the silence the water is open on the side of the lens.
        local gap = t >= T.S and t < T.E and draw.eye and (F:PointToObjectSpace(draw.eye) * v(1, 0, 1)).Unit
        for row = 1, ROWS do
            local lat = (row - .5) / ROWS * math.pi * .5
            local r, y = H * .66 * math.cos(lat), H * 1.12 * math.sin(lat)
            local wide = 2 * math.pi * r / COLS * 1.02
            local tall = H * 1.12 / ROWS * 1.75 * math.max(.55, math.cos(lat))
            for col = 1, COLS do
                local seed = row * 31 + col
                local k = math.clamp(up * 1.7 - (row - 1) / ROWS - rand(seed) * .12, 0, 1)
                if k <= 0 then continue end
                local turn = (col + (row % 2) * .5) / COLS * math.pi * 2 + t * .5
                local at = angles(0, turn, 0) * cf(0, y * (.3 + .7 * Ease.back(k, 1.2)) + math.sin(t * 5 + seed) * .25, -r) * angles(lat, 0, 0)
                if gap and -math.sin(turn) * gap.X - math.cos(turn) * gap.Z > .45 and lat < 1.1 then continue end
                local alpha = .34 + .16 * rand(seed)
                if burst then
                    local way = spread(seed, 26, 52)
                    at = cf(0, 9 * burst - 26 * burst * burst, 0) * angles(0, turn, 0) * cf(0, y + lat * way * .5 * burst, -r - way * burst) * angles(lat + burst * spread(seed, -6, 6), burst * 4, 0)
                    local left = 1 - burst / .95
                    if left <= 0 then continue end
                    wide *= left tall *= left
                end
                -- Foam on the edge that is still climbing, light in one tile out of five.
                local edge = not burst and k < .97
                local bright = seed % 5 == 0
                draw.part("Block", F * at, v(wide * (burst and .5 or 1), tall * (burst and .5 or 1), .5), edge and foam or bright and cyan or seed % 2 == 0 and water or deep,
                    edge and .1 or bright and .55 or alpha, bright and not edge and draw.Neon or draw.Flat)
            end
        end
    end

    function style.step(t, age)
        local calm = 1 - ramp(t, T.F, T.F + 1.6)
        light.mood("Storm", ramp(t, 0, 1.6) * mix(.42, 1, calm))
        light.mood("Dark", .55 * window(t, T.S - .1, T.S + .1, T.E - .02, T.E))
        -- Clouds roll in low over the island.
        local over = ramp(t, .1, 1.7) * mix(.6, 1, calm)
        for i, name in {"CloudB", "CloudC", "CloudA", "CloudB", "CloudC"} do
            local turn = i * 1.26 + t * .05
            local reach = mix(95, 40 + i * 5, over)
            draw.part(name, F * cf(math.sin(turn) * reach, 58 + i * 3, math.cos(turn) * reach - 14) * angles(0, i * 2, 0), 1.5, slate, 1 - .95 * over, draw.Flat)
        end
        -- Rain, looped in a box around the scene.
        local rain = window(t, .9, 1.8, T.F, T.F + 1.8)
        for i = 1, math.floor(70 * draw.share) do
            if rand(i * 3) > rain then continue end
            local u = (t * spread(i, 1.5, 2.1) + rand(i)) % 1
            local x, z = spread(i * 5, -34, 34), spread(i * 7, -30, 40)
            draw.part("Block", F * cf(x + u * 3, 40 * (1 - u), z) * angles(0, 0, -.075), v(.07, 3.4, .07), foam, .45)
        end
        -- The strikes. Each leaves a ring on the ground and a rim of light.
        for i, strike in strikes do
            local life = (t - strike[1]) / .34
            if life < 0 or life > 2.2 then continue end
            local actor = s.old
            local goal = actor.tip(strike[2], F:VectorToWorldSpace(strike[3]).Unit)
            draw.bolt(i * 13 + math.floor(life * 4), F * (strike[4] * a), goal, 1.5, cyan, life, true)
            light.flash(.75 * hit(t, strike[1], .3))
            draw.light(goal, cyan, 44, 4.5 * hit(t, strike[1], .5))
            draw.burst(i * 50, goal, t - strike[1], .55, 14, {"Block", v(.3, .3, .3), cyan}, {10, 26}, .7, 34)
        end
        draw.light(F * (v(-9, 26, -16) * a), cyan, 50, 2.6 * window(t, .8, 2, T.D, T.S) + 2.2 * ramp(t, T.F, T.F + .4))
        -- Far lightning behind him while his back and horns grow.
        for i, at in {T.C + .3, T.C2 + .22, T.C3 + .25} do
            draw.bolt(i * 77, F * v(-30 + i * 18, 78, -70), F * v(-20 + i * 14, 0, -84), 2, cyan, (t - at) / .4, true)
            light.flash(.55 * hit(t, at, .3))
            draw.light(F * (v(i == 2 and 10 or -12, 22, i == 2 and 12 or -14) * a), cyan, 46, 1.9 * hit(t, at, .7) + .8 * window(t, at - .3, at, at + .6, at + .7))
            local where = s.new.tip(({"ClawR", "Chest", "Head"})[i], F:VectorToWorldSpace(i == 1 and v(0, 0, 1) or v(0, 1, 0)))
            draw.burst(i * 90, where, t - at, .7, 16, {"Block", v(.34, .34, .34), cyan}, {8, 22}, .9, 30)
        end
        -- The lagoon climbs up around him.
        local up = ramp(t, T.D - .25, T.S)
        if t < T.E then
            if up > 0 then dome(t, up) end
            for i = 1, 3 do draw.ring(F * cf(0, .3, 0), H * .66 + i * 2.4 * up, .8, .4 + up, i % 2 == 0 and foam or cyan, 1 - .6 * up, 30) end
        else
            dome(t, 1, age)
            draw.bolt(5 + math.floor(age * 12), F * v(3, 120, -8), F * v(0, H * .8, 0), 5.5, cyan, age / .5, true)
            light.flash(1.1 * hit(t, T.E, .55))
            for i = 0, 2 do
                local u = (age - i * .12) / 1.05
                if u > 0 and u < 1 then draw.ring(F * cf(0, .5, 0), 6 + 74 * out(u), 2.4 * (1 - u) + .3, 4.6 * (1 - u) + .1, i == 1 and white or cyan, .15 + .8 * u, 44) end
            end
            draw.burst(400, F * v(0, H * .5, 0), age, 1.6, 60, {"Block", v(.4, 1.3, .4), foam}, {30, 64}, 1.1, 46, F.Y)
            draw.dust(9, F * v(0, 0, 0), age, 1.5, 16, 44, 1.5, foam)
            draw.light(F * v(0, H * .6, 12), cyan, 60, 4.5 * hit(t, T.E, 1.2))
        end
        -- The storm lets him go: rings of water on the ground, thunder far away.
        if t > T.F then
            for i = 1, 3 do
                local u = ((t - T.F) * .5 + i / 3) % 1
                draw.ring(F * cf(0, .25, 0), 9 + 24 * u, .5, .14, cyan, .35 + .65 * u, 40)
            end
            draw.bolt(210, F * v(46, 90, -120), F * v(38, 0, -140), 2.4, cyan, (t - T.F - 1.15) / .45, true)
        end
    end
    return style
end
