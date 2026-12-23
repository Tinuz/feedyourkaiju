-- Rift: he is cut out of space. Colour drains away, stones lose their weight, tears open in the air. His new
-- shape appears behind every cut. Then he is gone. Three claws tear the world open and he steps back through.
local Ease = require(script.Parent.Parent.Ease)
local v, cf, angles = Vector3.new, CFrame.new, CFrame.Angles
local ramp, hit, out, into, mix, window, spread, rand = Ease.ramp, Ease.hit, Ease.out, Ease.into, Ease.mix, Ease.window, Ease.spread, Ease.rand
local violet, lilac, deep = Color3.fromHex("9C1CF0"), Color3.fromHex("EBDCFF"), Color3.fromHex("12061E")
local white, black = Color3.new(1, 1, 1), Color3.new(.012, .004, .02)

return function(s)
    local T, a, H, draw, light = s.T, s.a, s.height, s.draw, s.light
    local F = s.frame
    local heart = v(0, H * .5, 0)
    local style = {tilt = .11, look = -1}
    -- Swallowed by the dark just before the silence, back with the first claw.
    function style.gone(t) return t > T.S - .16 and t < T.E end

    style.shots = {
        {from = 0, to = T.B, clear = s.body, view = function(_, u)
            return v(17, 4.5, 27 + 3 * u) * a, v(0, 13 + 2 * u, 0) * a, 58, -.32 * Ease.smooth(u), 0
        end},
        -- The world stretches behind him while he stays as large as he was.
        {from = T.B, to = T.B + 1.65, still = 1, clear = s.body, view = function(_, u)
            local d = mix(66, 22, into(u) * .6 + u * .4)
            return v(-3, 9, d) * a, v(0, 14.5, 0) * a, 2 * math.deg(math.atan(17.5 / d)), .1 * u, 0
        end},
        {from = T.B + 1.65, to = T.C, clear = {v(0, 24, 4), v(0, 14, 0)}, view = function(_, u)
            return v(.5, 58 - 8 * u, 7) * a, v(0, 12, 1) * a, 56, .5 + 1.3 * u, 0
        end},
        {from = T.C, to = T.C2, lens = 16, clear = {v(-8.4, 12, 9.5), v(-6, 13, 4), v(0, 22, 6), v(-3, 18, 6)}, view = function(t, u)
            return v(-16, 11.4, 26 - 2 * u) * a, v(-4, 16.4, 6) * a, 52 - 4 * u, -.2 + .1 * u, .3 * hit(t, T.C + .3, .3)
        end},
        {from = T.C2, to = T.C3, clear = {v(0, 17, -4), v(0, 21, -2), v(0, 24, 4)}, view = function(t, u)
            return v(-31, 17, -9 + 3 * u) * a, v(0, 18.5, -2) * a, 42, .16, .3 * hit(t, T.C2 + .22, .3)
        end},
        {from = T.C3, to = T.D, clear = {v(0, 23, 7), v(0, 26, 6)}, view = function(t, u)
            return v(1, 18.5, 30 - 2 * u) * a, v(-.6, 22.2, 8) * a, 40 - 5 * u, .42 * (1 - Ease.smooth(u)), .3 * hit(t, T.C3 + .25, .3)
        end},
        -- One shot for the vanishing and the emptiness after it. The camera does not know where to look either.
        {from = T.D, to = T.E, clear = s.body, view = function(t)
            return v(17, 7, 38) * a, v(0, 14, 0) * a, 60, 0, .25 * hit(t, T.S + .02, .3)
        end},
        {from = T.E, to = T.F, still = 1, lens = 12, clear = s.body, view = function(t)
            local k = out(s.since(t) / 1.1)
            return v(mix(2, -13, k), mix(8, 9, k), mix(32, 62, k)) * a, v(0, mix(16, 19, k), 0) * a, mix(46, 72, k), .38 * (1 - k), 1.9 * hit(t, T.E, 1.1)
        end},
    }
    style.cues = {
        {.05, "Suck", .8, .7}, {.2, "Hum", 1, .7}, {.4, "Tone", 1, .7}, {.3, "Groan", .7, .8},
        {T.B, "Swell", .9, .9, .8}, {T.B + .1, "Blade", .8, .8}, {T.B + .65, "Blade", .9, .7}, {T.B + 1.15, "Blade", 1, .65}, {T.B + 1.65, "Whoosh", 1, .7}, {T.B + 1.7, "Blade", 1, .6}, {T.B + 2.1, "Blade", 1.1, .5},
        {T.C + .26, "Blade", 1.2, 1}, {T.C + .3, "BassFar", .7}, {T.C2 + .18, "Blade", 1.2, .9}, {T.C2 + .22, "BassFar", .8, .9}, {T.C3 + .2, "Blade", 1.2, .8}, {T.C3 + .25, "BassFar", .9, .8}, {T.C3 + .2, "Growl", .8, .8},
        {T.D - .5, "Suck2", 1.2, .9}, {T.S - .02, "Tick", 1, .5},
        {T.E - .3, "Blade", 1.3, .9}, {T.E - .19, "Blade", 1.4, .8}, {T.E - .08, "Blade", 1.5, .7},
        {T.E, "Drop", 1.1, 1, .7}, {T.E, "BassLoud", 1, .85}, {T.E, "Warp", 1, 1, .1}, {T.E + .08, "RoarDeep", 1.2, 1, .9}, {T.E + .1, "RoarBig", .8, .8, 2.6}, {T.E + .42, "Rocks", 1.1, .9, .5}, {T.E + .45, "Bass", .9},
        {T.F, "Step", .9}, {T.F + .05, "HeroVoid", 1.1}, {T.F + 1.4, "Shimmer", .5, .7},
    }

    -- A tear in the air: a dark slit with a bright edge. open: 0 to 1.
    local function tear(at, tall, open, glow)
        if open <= .01 then return end
        local wide = tall * .13 * open
        for i = -1, 1, 2 do
            draw.part("Wedge", at * cf(0, i * tall * .25, 0) * (i < 0 and angles(math.pi, 0, 0) or CFrame.identity), v(.16, tall * .5, wide), violet, 1 - math.min(1, open * 3) * (.4 + .5 * glow))
        end
        draw.part("Block", at, v(.24, tall * .8, wide * .34), black, 0, draw.Flat)
        draw.part("Block", at, v(.3, tall * .96, .16), lilac, 1 - glow * math.min(1, open * 3))
    end
    -- A cut that runs over the picture: long, thin, gone at once.
    local function slash(from, to, age, thick)
        if age < 0 or age > .5 then return end
        local run, gone = math.clamp(age / .1, 0, 1), ramp(age, .14, .5)
        local tip = from:Lerp(to, run)
        draw.line(from, tip, thick * (1 - gone), violet, gone)
        draw.line(from, tip, thick * .4 * (1 - gone), white, gone)
    end

    local cuts = {
        {T.C + .3, v(-13, 15, 9), v(-3, 3, 9)}, {T.C2 + .22, v(-2, 31, -11), v(-2, 7, 6)}, {T.C3 + .25, v(-8, 30, 9), v(8, 19, 9)},
    }
    local tears = {{T.B + .15, v(-13, 9, -15), .3}, {T.B + .7, v(14, 15, -8), -.35}, {T.B + 1.2, v(-15, 20, 2), .5}, {T.B + 1.7, v(13, 8, 13), -.2}, {T.B + 2.15, v(3, 31, -13), 1.2}}

    function style.step(t, age)
        local calm = 1 - ramp(t, T.F, T.F + 1.5)
        light.mood("Void", ramp(t, .1, 1.7) * mix(.35, 1, calm))
        light.saturate(-.2 * window(t, .6, 1.8, T.E, T.E + .1) + .3 * hit(t, T.E, 1.4))
        light.mood("Dark", .4 * window(t, T.S - .1, T.S + .15, T.E - .3, T.E))
        -- Stones forget their weight, stand still in the silence and remember everything at once.
        local n = math.floor(30 * draw.share) + 8
        for i = 1, n do
            local turn, far = i * 2.399, spread(i, 13, 38) * a
            -- None of them between him and the camera.
            if math.cos(turn) > .45 then turn = math.pi - turn end
            local rise = ramp(t, .5 + rand(i * 3) * 1.1, T.D + rand(i * 5))
            local tall = spread(i * 7, 3, 25) * rise
            local spin = math.min(t, T.S) * spread(i * 9, -.8, .8)
            local alpha = 1 - ramp(t, .4 + rand(i * 3) * 1.1, .8 + rand(i * 3) * 1.1)
            if age > 0 then
                tall = math.max(0, tall - 60 * age * age)
                alpha = ramp(t, T.F + .4 + rand(i), T.F + 1.8 + rand(i))
                if tall <= 0 and age < 1.4 then
                    local land = age - math.sqrt(spread(i * 7, 3, 25) * rise / 60)
                    draw.dust(i * 11, F * v(math.sin(turn) * far, 0, math.cos(turn) * far), land, .7, 2, 2.4, .5)
                end
            end
            local size = spread(i * 13, .16, .5) * a
            size *= draw.free(F * v(math.sin(turn) * far, tall, math.cos(turn) * far), size * 7)
            if size > .02 then draw.part(i % 3 == 0 and "CragC" or "CragB", F * cf(math.sin(turn) * far, tall, math.cos(turn) * far) * angles(spin * (tall > 0 and 1 or 0), turn, spin * .7 * (tall > 0 and 1 or 0)), size, Color3.fromHex("5A4E70"), alpha, draw.Flat) end
        end
        -- Tears open around him, one for every step of the charge, and slam shut when he goes.
        for i, one in tears do
            local open = Ease.back((t - one[1]) / .3, 2) * (1 - ramp(t, T.S - .3, T.S - .12))
            if t < one[1] or open <= 0 then continue end
            local at = F * cf(one[2] * a) * angles(0, i * 1.3 + .1 * t, one[3])
            open *= draw.free(at.Position, 5)
            tear(at, (15 + i) * a, open * (1 + .12 * math.sin(t * 9 + i)), .4 + .6 * hit(t, one[1], .6))
            draw.light(at.Position, violet, 34, 4 * hit(t, one[1], .5))
            light.flash(.22 * hit(t, one[1], .25))
        end
        draw.light(F * (v(8, 24, -14) * a), violet, 54, 3 * window(t, 1, 2, T.S - .2, T.S) + 2.4 * ramp(t, T.F, T.F + .4))
        -- Every cut leaves the new shape behind it.
        for i, cut in cuts do
            slash(F * (cut[2] * a), F * (cut[3] * a), t - cut[1] + .06, .55)
            light.flash(.4 * hit(t, cut[1], .28))
            draw.light(F * (cut[2] * a), lilac, 40, 1.3 * hit(t, cut[1], .5) + .7 * window(t, cut[1], cut[1] + .1, cut[1] + .6, cut[1] + .75))
            draw.burst(i * 60, F * (cut[2]:Lerp(cut[3], .5) * a), t - cut[1], .6, 14, {"Wedge", v(.12, .7, .4), violet}, {6, 18}, .8, 6)
        end
        -- The dark closes over him and falls into a single point.
        local ball = into((t - T.D - .05) / (T.S - .16 - T.D - .05)) * (1 - ramp(t, T.S - .14, T.S + .06))
        if ball > .01 and t < T.E then
            local size = H * 1.5 * ball
            draw.part("Ball", F * cf(heart), v(size, size, size), black, 0, draw.Neon)
            draw.part("Ball", F * cf(heart), v(size, size, size) * 1.05, violet, .72)
            for i = 1, 3 do draw.ring(F * cf(heart) * angles(i * 1.1 + t * 2, t * 3, i), size * (.6 + i * .07), .22, .22, i == 2 and white or violet, .25, 30) end
        end
        if t > T.S and t < T.E then
            local spark = .4 + .16 * math.sin(t * 40)
            draw.part("Ball", F * cf(heart), v(spark, spark, spark), white)
        end
        -- Three claws from the other side.
        for i = 1, 3 do
            slash(F * (v(-13 + i * 5, 33, 7) * a), F * (v(-1 + i * 5, -1, 7) * a), t - (T.E - .3 + (i - 1) * .11), 1.5)
        end
        light.flash(1 * hit(t, T.E, .5))
        if age > 0 then
            for i = 0, 1 do
                local u = (age - i * .16) / 1
                if u > 0 and u < 1 then
                    draw.ring(F * cf(heart) * angles(.5 - i, 0, .35), 6 + 62 * out(u), 1.6 * (1 - u) + .2, 1.6 * (1 - u) + .2, i == 0 and violet or white, .1 + .85 * u, 44)
                end
            end
            draw.burst(500, F * heart, age, 1.3, 46, {"Wedge", v(.3, 2.2, 1.1), violet}, {24, 60}, .9, 12)
            draw.burst(620, F * heart, age, 1.1, 20, {"Wedge", v(.3, 2.6, 1.3), deep, draw.Flat}, {20, 48}, .9, 12)
            draw.dust(77, F * Vector3.zero, age - .42, 1.4, 18, 34, 1.6)
            draw.light(F * v(0, H * .6, 9), violet, 60, 5 * hit(t, T.E, 1.2))
        end
        -- What is left of the tears glows behind him.
        if t > T.F then
            for i = 1, 3 do
                tear(F * cf(v(-24 + i * 12, 20 + i * 3, -20) * a) * angles(0, .2 * i, -.5 + i * .25), 19 * a, .7 * ramp(t, T.F, T.F + .5) * (1 + .1 * math.sin(t * 3 + i)), .5)
            end
            for i = 1, 14 do
                local u = ((t - T.F) * .22 + rand(i)) % 1
                local r = spread(i * 3, 12, 22) * a
                draw.part("Wedge", F * cf(math.sin(i * 2.4 + t * .3) * r, u * 26, math.cos(i * 2.4 + t * .3) * r) * angles(t + i, i, t), v(.12, .8, .5) * math.sin(u * math.pi), lilac, .2)
            end
        end
    end
    return style
end
