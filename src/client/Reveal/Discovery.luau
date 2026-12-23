-- Discovery: a new egg. Quiet and mysterious. Its heart tells how rare it is: one beat for every step, and
-- with every beat more of the island answers. It never beats once more than what is really inside.
local Ease = require(script.Parent.Ease)
local Genes = require(script.Parent.Genes)
local v, cf, angles = Vector3.new, CFrame.new, CFrame.Angles
local ramp, hit, out, mix, window, spread = Ease.ramp, Ease.hit, Ease.out, Ease.mix, Ease.window, Ease.spread
local PAUSE = {0, .42, .36, .3, .26}

return function(s)
    local gene = s.order
    local first = s.generation == 1
    local T = {}
    local beats, moment = {}, first and .65 or .75
    for i = 1, gene do
        moment += PAUSE[i]
        beats[i] = moment
    end
    T.Marks = moment + .22
    T.Still = moment + .56
    T.E = moment + .74
    T.Card = not first and T.E + .4 or nil
    T.End = T.E + (first and .5 or 1.5)
    s.T = T
    local F, draw, light = s.frame, s.draw, s.light
    local egg = s.actor(1, 6.38, s.look)
    local tint = Color3.fromHex(s.rarity.Color)
    -- From Rare on the light has the colour of the rarity alone: mixed with the energy it would turn muddy.
    local glow = gene == 1 and s.color or gene == 2 and s.color:Lerp(tint, .6) or tint
    local seq = {length = T.End, T = T, main = egg, silent = first, back = .5, near = 1, lens = 2}
    seq.shots = {
        {from = 0, to = T.E, clear = {v(0, 3, 0), v(0, 5.6, 0)}, view = function(t, u)
            local shake = 0
            for i, b in beats do shake = math.max(shake, (.06 + .05 * i) * hit(t, b, .3)) end
            local k = Ease.smooth(u)
            return v(mix(-12, -6.6, k), mix(1.2, 2.6, k), mix(8.6, 4.6, k)), v(0, mix(3, 3.4, k), 0), mix(48, 40, k), .04 * (1 - k), shake
        end},
        {from = T.E, to = T.End, still = .5, clear = {v(0, 3, 0), v(0, 5.6, 0), v(0, 1, 0)}, view = function(t, u)
            local turn = mix(-.98, -.72, out(u))
            local r = 11.6 - .9 * u
            return v(math.sin(turn) * r, -.2, math.cos(turn) * r), v(0, 3.5, 0), 52 - 2 * u, 0, .5 * hit(t, T.E, .5)
        end},
    }
    seq.cues = {{.02, "Hum", .8, .9}, {.15, "Tone", .7, 1.3, 1.2}}
    for i, b in beats do
        table.insert(seq.cues, {b - .03, "Heart", .9 + .12 * i, .92 + .07 * i})
        table.insert(seq.cues, {b, ({"Glow", "Glow2", "Bell", "Ice", "Magic"})[i], ({.8, 1.1, .7, .8, 1})[i], ({1, 1.1, 1, 1, 1})[i], ({0, 0, .7, 0, 7.6})[i]})
    end
    for _, cue in {{T.Marks, "Shimmer", 1, 1.3, 1.1}, {T.E - .02, "Bass", .6 + .1 * gene, 1.1}, {T.E, "Bell", 1.1, .85, .85}, {T.E, "Heaven2", .9, 1, .9}} do table.insert(seq.cues, cue) end
    if gene >= 3 then table.insert(seq.cues, {T.E, "Hit2", .5 + .12 * gene, 1, .35}) end
    if gene >= 4 then table.insert(seq.cues, {T.E + .02, "SubBoom", .9, 1, .5}) end
    if gene == 4 then table.insert(seq.cues, {T.E, "IceBreak", 1, 1, .55}) elseif gene == 5 then table.insert(seq.cues, {T.E + .1, "HeroChoir", .9, 1, 2.2}) end
    table.insert(seq.cues, {T.Still, "-", .14})
    seq.cuts = {}
    seq.hush = function(t) return if t < T.E then .3 * (1 - ramp(t, 0, .8)) else .6 end

    function seq.step(t)
        local age = t - T.E
        local still = window(t, T.Still, T.Still + .06, T.E - .01, T.E)
        light.mood("Dim", ramp(t, 0, .75) * (1 - .85 * ramp(t, T.E, T.E + .3)))
        light.mood("Dark", .45 * window(t, .2, .9, T.E - .02, T.E))
        local beat = 0
        for i, b in beats do
            beat = math.max(beat, hit(t, b, .4))
            -- The beat runs outwards over the stones.
            local u = (t - b) / .9
            if u > 0 and u < 1 then draw.ring(F * cf(0, -.95, 0), 2.6 + (5 + 3 * i) * out(u), .28 * (1 - u) + .06, .12, glow, .15 + .85 * u, 34) end
            light.flash((.1 + .05 * i) * hit(t, b, .3))
        end
        -- The egg sleeps, its heart lights it from inside, then the marks fill from the foot to the top.
        local marks = ramp(t, T.Marks, T.Still)
        egg.show(true)
        egg.place(F)
        egg.pose(t, {}, .22 * beat * s.motion, 1 - .5 * beat)
        egg.energy(if t < T.E then mix(.1 + 1.2 * beat + .9 * marks, .06, still) else 1.15 + .85 * (1 - ramp(age, .05, .6)))
        if marks > 0 and marks < 1 then
            local y = mix(.3, 6.2, marks)
            -- Close around the shell: straight in the middle, narrower at the foot and towards the tip.
            local r = if y < 1.4 then 1.45 + .6 * y / 1.4 elseif y < 2.65 then 2.05 elseif y < 3.9 then 2.05 - .3 * (y - 2.65) else math.max(.2, 1.67 - .575 * (y - 3.9))
            draw.ring(F * cf(0, y, 0), r + .2, .05, .06, glow:Lerp(Color3.new(1, 1, 1), .45), .1, 20)
        end
        draw.light(F * v(-2.4, 3, 2.4), glow, 20, 2.6 * beat * (1 - still) + 1.2 * marks * (1 - still) * (1 - ramp(age, 0, .4)) + (age > 0 and .6 * hit(t, T.E, .9) + .2 or 0))
        draw.light(F * v(3.4, 6, -4), glow, 24, 1.1 * ramp(t, .2, 1) * (1 - still) * (1 - .8 * ramp(age, 0, .4)))

        -- What this rarity wakes, step by step. Each only from its own beat on.
        local after = 1 - .92 * still
        if gene >= 2 then Genes.fireflies(s, t, ramp(t, beats[2], beats[2] + .3) * after, 16, gene == 2 and glow or tint) end
        if gene >= 3 then
            Genes.shafts(s, t, (.45 * ramp(t, beats[3], beats[3] + .3) * after + .35 * ramp(t, T.E, T.E + .4)) * (gene >= 4 and .45 or 1), 7, nil, tint:Lerp(Color3.new(1, 1, 1), .5))
            light.mood("Gold", .2 * ramp(t, T.E, T.E + .4))
        end
        if gene >= 4 then Genes.crystals({draw = draw, frame = F * cf(0, -1, 0)}, t - beats[4], 5.8, 3.4 + 1.6 * ramp(t, T.E, T.E + .2), 15, -.9) end
        if gene >= 5 then
            local k = ramp(t, beats[5], beats[5] + .35)
            light.mood("Night", k)
            Genes.stars(s, t, k * after, 34, 36)
            Genes.meteors(s, age - .2, 7)
        end

        -- The blow: a pillar of light, and the egg stands there as if it had always been king here.
        if age > 0 then
            light.flash((.2 + .04 * gene) * hit(t, T.E, .5))
            local k = 1 - ramp(age, .25, 1.1)
            local wide = (1.6 + .5 * gene) * (.3 + .7 * out(age / .18))
            if k > .02 then
                -- Out of its tip, so the egg itself stays in the picture.
                draw.part("Rod", F * cf(0, 47, 0) * angles(0, 0, math.pi / 2), v(84, wide * k, wide * k), Color3.new(1, 1, 1), 1 - .7 * k)
                draw.part("Rod", F * cf(0, 46, 0) * angles(0, 0, math.pi / 2), v(84, wide * 2.1 * k, wide * 2.1 * k), glow, 1 - .32 * k)
            end
            for i = 0, gene >= 3 and 1 or 0 do
                local u = (age - i * .14) / .9
                if u > 0 and u < 1 then draw.ring(F * cf(0, -.8, 0), 3 + (14 + 5 * gene) * out(u), .8 * (1 - u) + .1, .9 * (1 - u) + .06, i == 0 and glow or tint, .1 + .9 * u, 40) end
            end
            draw.burst(12, F * v(0, 3, 0), age, 1.2, 14 + gene * 7, {"Block", v(.2, .2, .2), glow}, {5, 13 + 2 * gene}, 1.3, 9)
            draw.dust(6, F * v(0, -1, 0), age, 1, 8, 7 + gene, .5, Color3.fromHex("C9BFAC"))
            -- Slow sparks keep rising around it.
            for i = 1, 12 do
                local u = (t * .45 + i / 12) % 1
                local turn = i * 2.4 + t * .5
                local size = .2 * math.sin(u * math.pi)
                draw.part("Block", F * cf(math.sin(turn) * 3.1, -.6 + 7.6 * u, math.cos(turn) * 3.1) * angles(t, i, 0), v(size, size, size), glow)
            end
        end
        egg.paint()
    end
    function seq.land() egg.energy(1) egg.paint() end
    return seq
end
