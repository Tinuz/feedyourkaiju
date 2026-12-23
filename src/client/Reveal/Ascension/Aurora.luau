-- Aurora: night comes to him. Curtains of light hang down from the sky and lift him off the ground. A bud of
-- light closes around him, breathes twice, and opens. One wave wakes everything that grows on the island.
local Ease = require(script.Parent.Parent.Ease)
local Camera = require(script.Parent.Parent.Camera)
local v, cf, angles = Vector3.new, CFrame.new, CFrame.Angles
local ramp, hit, out, into, mix, window, spread, rand = Ease.ramp, Ease.hit, Ease.out, Ease.into, Ease.mix, Ease.window, Ease.spread, Ease.rand
local night = Color3.fromHex("1A2A4E")
local mint, leaf, rose, lilac, pearl = Color3.fromHex("7DFFB4"), Color3.fromHex("3CF07A"), Color3.fromHex("FF9AD8"), Color3.fromHex("B981FF"), Color3.fromHex("E9FFF2")
local tones = {mint, leaf, rose, mint, lilac}
local tau = math.pi * 2
-- Chest back, chin down, arms close: he fits inside the bud.
local Asleep = {Chest = {-.3}, Neck = {.3}, Head = {.62}, Jaw = {-.06}, ArmL = {.1, 0, .22}, ArmR = {.1, 0, -.22}, Tail = {.1, .2}}

return function(s)
    local T, a, H, draw, light = s.T, s.a, s.height, s.draw, s.light
    local F = s.frame
    local style = {look = 0}
    local FLOAT = 5.5 * a
    -- He leaves the ground, and comes back to it with all his weight.
    function style.lift(t)
        if t >= T.E then return FLOAT * (1 - into(s.since(t) / .34)) end
        return FLOAT * ramp(t, T.B + .5, T.C + .4) + .5 * math.sin(t * 2.1) * ramp(t, T.B + .5, T.C)
    end
    function style.eyes(t) return .2 + .9 * math.max(hit(t, T.S + .1, .3), hit(t, T.S + .42, .3)) end
    function style.poses(t, Poses)
        -- He does not brace himself like the others: he hangs in the light, and sleeps upright in the bud.
        return {{Poses.Power, .45 * window(t, T.B + .6, T.C, T.D, T.S)}, {Poses.Hunch, -.55 * window(t, T.B, T.B + .6, T.C - .1, T.C + .2) - 1.05 * window(t, T.D, T.S, T.E - .02, T.E)},
            {Asleep, window(t, T.D, T.S - .1, T.E - .02, T.E + .1)}}
    end

    -- One long arc without a single cut until the bud has closed.
    local flight = Camera.path({
        {0, v(22, 5, 32), v(0, 13, 0), 58}, {1.4, v(7, 5, 40), v(0, 17, 0), 58}, {T.B + 1.1, v(-26, 11, 31), v(0, 18, 0), 56},
        {T.C + .35, v(-25, 18, 27), v(-5, 18.5, 6), 46}, {T.C2 + .35, v(-32, 25, -4), v(0, 24, -2), 46}, {T.C3 + .35, v(-14, 26, 30), v(0, 27.5, 6), 44},
        {T.D + .5, v(9, 14, 46), v(0, 19, 0), 54}, {T.E, v(8, 12, 41), v(0, 18, 0), 48},
    }, a)
    style.shots = {
        {from = 0, to = T.E, still = .62, clear = s.body, view = flight},
        {from = T.E, to = T.F, still = 1, lens = 12, clear = s.body, view = function(t)
            local k = out(s.since(t) / 1.3)
            return v(mix(8, -10, k), mix(12, 21, k), mix(41, 62, k)) * a, v(0, mix(18, 14, k), 0) * a, mix(48, 68, k), 0, 1.5 * hit(t, T.E + .34, .7)
        end},
    }
    style.cues = {
        {.1, "Heaven", .9, .8, .6}, {.2, "Choir", .9}, {.5, "Glow", 1}, {1, "Glow2", 1, 1.1}, {1.6, "Bell2", .7, 1, 1},
        {T.B + .15, "Glow", 1.2, 1}, {T.B + .7, "Glow", 1.2, 1.12}, {T.B + 1.2, "Glow", 1.3, 1.26}, {T.B + 1.7, "Glow", 1.3, 1.34}, {T.B + 2.15, "Glow", 1.4, 1.5}, {T.B + .5, "Magic", 1, 1, 2.2},
        {T.C + .2, "Shimmer", 1, 1.1, .8}, {T.C + .3, "Bell", .8, 1, .6}, {T.C2 + .2, "Bell", .85, 1.12, .6}, {T.C3 + .2, "Bell", .9, 1.26, .6}, {T.C3 + .2, "Fall", .8},
        {T.D, "Heaven2", 1, .9}, {T.S + .1, "Heart", .8, .8}, {T.S + .42, "Heart", .9, .8},
        {T.E, "Bell", 1.3, .75, .8}, {T.E, "SubBoom", 1, 1, .5}, {T.E + .02, "Hit2", 1, 1, .3}, {T.E + .05, "Heaven", 1.2, 1, 1}, {T.E + .34, "BassLoud", 1, .9}, {T.E + .34, "Step", 1.1, .8}, {T.E + .38, "RoarBig", 1, 1.05, 2.6},
        {T.F, "HeroChoir", 1.1, 1, 1.9}, {T.F + .4, "Shimmer", .7}, {T.F + 1.5, "Gulls", .6},
    }

    -- A curtain of light: panels side by side that wave like cloth.
    local function curtain(seed, n, k, place, tall, color)
        if k <= .01 then return end
        for i = 1, n do
            local u = (i - .5) / n
            local at = place(u)
            local nextTo = place(u + 1 / n)
            local wide = (nextTo - at).Magnitude * 1.08
            local h = tall * (.7 + .3 * math.sin(u * 9 + seed)) * k
            draw.part("Block", F * CFrame.lookAt(at + v(0, h / 2, 0), nextTo + v(0, h / 2, 0)) * angles(0, math.pi / 2, 0), v(wide, h, .12), color:Lerp(lilac, u * .5), 1 - .36 * k * (.55 + .45 * math.sin(u * 14 + seed + s.now * 1.3)))
        end
    end
    -- The bud: petals of three leaves that bend shut. close: 0 flat on the ground, 1 a closed bud.
    local PETALS = 9
    local function bud(close, k, glow)
        if k <= .01 then return end
        for i = 1, PETALS do
            local inner = i % 2
            local turn = i / PETALS * tau
            local at = F * angles(0, turn, 0) * cf(0, .2, -(9.4 + inner) * a)
            local glass, rib = (inner == 1 and mint or rose):Lerp(night, .68 - .26 * glow), pearl:Lerp(night, .42 - .3 * glow)
            for j = 1, 4 do
                local long = ({11.5, 13, 12, 10.5})[j] * a
                local wide = ({7.8, 10.6, 9.6, 5})[j] * a
                at *= angles(if j == 1 then -mix(1.5, .35, close) else mix(.08, .42, close), 0, 0)
                draw.part("Block", at * cf(0, long / 2, 0), v(wide, long * 1.04, .3), glass, 1 - k * (.4 + .12 * glow))
                draw.part("Block", at * cf(0, long / 2, .2), v(.3, long * 1.02, .1), rib, 1 - k * .8)
                at *= cf(0, long, 0)
            end
        end
    end

    function style.step(t, age)
        s.now = t
        local dusk = ramp(t, 0, 1.9)
        light.mood("Night", dusk * (1 - .35 * ramp(t, T.F + .5, T.F + 3)))
        light.mood("Dark", .3 * window(t, T.S - .1, T.S + .1, T.E - .03, T.E))
        -- High curtains over the island, and one that winds down around him.
        local high = ramp(t, .5, 2.4)
        curtain(1, math.floor(20 * draw.share) + 6, high, function(u) return v(-58 + 116 * u, 46 + 5 * math.sin(u * 6 + t * .5), -58 + 12 * math.sin(u * 5 + t * .35)) end, 34, mint)
        curtain(4, math.floor(16 * draw.share) + 5, high, function(u) return v(-66 + 40 * u, 40 + 4 * math.sin(u * 7 + t * .6), 24 - 74 * u + 8 * math.sin(u * 4 + t * .4)) end, 28, rose)
        local wind = window(t, T.B, T.B + 1, T.D + .3, T.S)
        curtain(7, math.floor(34 * draw.share) + 10, wind, function(u)
            local turn = u * tau * 1.7 + t * 1.5
            local r = mix(16, 10.5, u) * a
            return v(math.sin(turn) * r, (1 + u * 31) * a, math.cos(turn) * r)
        end, 4.2 * a, leaf)
        -- Light that falls like petals.
        for i = 1, math.floor(46 * draw.share) do
            local u = (t * spread(i, .07, .15) + rand(i * 3)) % 1
            local turn, r = i * 2.4 + u * 2, spread(i * 5, 6, 30) * a
            local size = spread(i * 7, .3, .75) * math.sin(u * math.pi) * dusk
            draw.part("Block", F * cf(math.sin(turn) * r, 36 * (1 - u) * a, math.cos(turn) * r) * angles(t + i, i, t * .7), v(size, .08, size * .6), tones[i % 5 + 1], .15)
        end
        -- Every change is a wave of the curtain.
        for i, at in {T.C + .3, T.C2 + .22, T.C3 + .25} do
            local where = s.new.at(({"ClawL", "Chest", "Head"})[i], 0, i == 3 and 5 or 3, 1)
            draw.burst(i * 40, where, t - at, 1.2, 16, {"Block", v(.6, .1, .4), tones[i]}, {4, 11}, .8, 3)
            light.flash(.26 * hit(t, at, .45))
            draw.light(F * (v(i == 2 and -14 or -10, ({12, 24, 28})[i], i == 2 and -6 or 12) * a), tones[i], 42, 1.3 * hit(t, at, .8))
        end
        draw.light(F * (v(-10, 26, -14) * a), mint, 56, 1.2 * window(t, 1, 2.4, T.S - .1, T.S) + 1.7 * ramp(t, T.F, T.F + .5))
        draw.light(F * (v(12, 10, 12) * a), rose, 46, 1.2 * window(t, 1.6, 3, T.S - .1, T.S) + 1.1 * ramp(t, T.F, T.F + .5))
        -- The bud.
        local beat = math.max(hit(t, T.S + .1, .3), hit(t, T.S + .42, .3))
        if t < T.E then
            local close = ramp(t, T.D - .2, T.S - .02)
            bud(close + .015 * beat, ramp(t, T.D - .4, T.D + .1), .25 + .75 * beat)
            draw.light(F * v(0, H * .5, 0), pearl, 40, 1.1 * beat)
        else
            -- The petals stay curled at their tips, like a flower and not like a carpet.
            bud(1 - .8 * Ease.back(age / .55, 1.5), 1 - ramp(age, .45, 1.25), 1 - ramp(age, 0, .8))
            light.flash(.8 * hit(t, T.E, .7))
            -- The wave, and everything it wakes.
            local reach = 8 + 104 * out(age / 1.7)
            local u = age / 1.7
            if u < 1 then
                draw.ring(F * cf(0, .5, 0), reach, 2.6 * (1 - u) + .3, 2.8 * (1 - u) + .2, mint, .1 + .85 * u, 46)
                draw.ring(F * cf(0, .4, 0), reach * .86, 1.2, .3, rose, .25 + .75 * u, 40)
            end
            for i = 1, math.floor(64 * draw.share) do
                local turn, r = i * 2.399, 8 + 58 * math.sqrt(rand(i * 3))
                if reach < r then continue end
                local up = Ease.back((reach - r) / 14, 2.4)
                local bloom = v(math.sin(turn) * r, 0, math.cos(turn) * r)
                local size = spread(i, .5, 1.1) * up
                draw.part("Block", F * cf(bloom + v(0, size * .9, 0)), v(.1, size * 1.8, .1), leaf)
                draw.part("Ball", F * cf(bloom + v(0, size * 1.9, 0)), v(size, size, size) * .8, tones[i % 5 + 1], .05 + .1 * math.sin(t * 3 + i))
            end
            draw.burst(700, F * v(0, H * .5, 0), age, 2, 44, {"Block", v(1.3, .14, .8), rose}, {14, 34}, .8, 7)
            draw.burst(760, F * v(0, H * .5, 0), age, 2, 40, {"Block", v(1.2, .14, .8), mint}, {14, 34}, .9, 6)
            draw.dust(20, F * Vector3.zero, age - .34, 1.4, 16, 32, 1.5, Color3.fromHex("BFD8C8"))
            draw.light(F * v(0, H * .55, 11), pearl, 60, 3.5 * hit(t, T.E, 1.4))
        end
    end
    return style
end
