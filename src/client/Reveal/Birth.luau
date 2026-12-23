-- Birth: something small and alive comes out of the egg. Close, warm and a little funny. The energy of its
-- eyes is all it has to act with, so it blinks with them.
local Ease = require(script.Parent.Ease)
local Genes = require(script.Parent.Genes)
local Poses = require(script.Parent.Actor).Poses
local Bodies = require(script.Parent.Parent.Bodies)
local Layout = require(game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared"):WaitForChild("Layout"))
local v, cf, angles = Vector3.new, CFrame.new, CFrame.Angles
local ramp, hit, out, into, mix, window, spread, rand = Ease.ramp, Ease.hit, Ease.out, Ease.into, Ease.mix, Ease.window, Ease.spread, Ease.rand
local warm, white, gold, ice = Color3.fromHex("FFE3A8"), Color3.new(1, 1, 1), Color3.fromHex("FFC63A"), Color3.fromHex("DDF4FF")

return function(s)
    -- gene: what its rarity does to the world. body: the colours its mutation gives the shell and the baby.
    local gene, body = s.order, s.body
    local T = {Crack = 1.3, Peek = 2.1, Still = 2.85, E = 3.2}
    T.Look = T.E + (gene == 4 and .85 or .5)
    T.Roar = T.Look + 1.15
    T.Card = T.Roar + .35
    T.End = T.Roar + (s.generation == 1 and 1.1 or gene == 4 and 1.7 or gene >= 3 and 2 or 1.5)
    s.T = T
    local function since(t)
        local u = t - T.E
        if gene ~= 4 or u <= .12 then return u end
        if u < .8 then return .12 + (u - .12) * .16 end
        return .229 + (u - .8)
    end
    local F, draw, light = s.frame, s.draw, s.light
    -- The egg still keeps its mutation to itself; the cracks let it out.
    local egg, baby = s.actor(1, 6.38, s.strain .. "/" .. (s.finish == "Glowing" and s.finish or "Wild")), s.actor(2, s.height, s.look)
    baby.show(false)
    -- It hatches facing the player, on the spot from where it will run.
    local home = s.origin * cf(Layout.Egg.X, .22, Layout.Egg.Z) * angles(0, -math.pi / 2, 0)
    local seq = {length = T.End, T = T, main = baby, near = 1, lens = 2}
    draw.heart, draw.body = F * v(0, 4.4, 0), 2.6
    -- The lid: the crown of the shell on a cone of plates. `at` is the middle of its lower edge, big its scale.
    local EDGE = 3.9
    local crown = egg.rest("E03_Shell")
    local _, hull = egg.rest("E00_Shell")
    local _, band = egg.rest("E02_Shell")
    if body == 3 then hull, band = hull:Lerp(gold, .85), band:Lerp(gold, .85) elseif body == 4 then hull, band = hull:Lerp(ice, .85), band:Lerp(ice, .85) end
    local function lid(at, big)
        for i = 1, 10 do
            draw.part("Block", at * angles(0, i * math.pi / 5, 0) * cf(0, .5 * big, -1.34 * big) * angles(.57, 0, 0), v(1.1, 1.2, .14) * big, hull, 0, draw.Flat)
        end
        draw.part("Rod", at * cf(0, 1 * big, 0) * angles(0, 0, math.pi / 2), v(.2, 2, 2) * big, hull, 0, draw.Flat)
        egg.move("E03_Shell", at * cf((crown.Position - v(0, EDGE, 0)) * big) * crown.Rotation, big)
    end

    seq.shots = {
        {from = 0, to = T.Crack, lens = 4.5, clear = {v(0, 3, 0), v(0, 5, 0)}, view = function(t, u)
            return v(-8.4 + 1.5 * u, 3.5, 5.6 - 1 * u), v(0, 3.4, 0), 42 - 4 * u, .03, .05 * math.max(hit(t, .2, .2), hit(t, .7, .2), hit(t, 1.1, .2))
        end},
        {from = T.Crack, to = T.Peek, lens = 4.5, clear = {v(0, 4.5, 0), v(0, 2.5, 0)}, view = function(t, u)
            return v(-5.8, 4.6 + .3 * u, 5), v(-.4, 3.8, .4), 42 - 4 * u, .07 + .03 * u, .12 * math.max(hit(t, T.Crack + .06, .2), hit(t, T.Crack + .4, .2), hit(t, T.Crack + .64, .2))
        end},
        {from = T.Peek, to = T.E, lens = 4.5, clear = {v(0, 4.4, 0), v(0, 2, 0)}, view = function(_, u)
            return v(-9.4 + .5 * u, 3.1, 4.8), v(0, 3.7, 0), 38, 0, 0
        end},
        {from = T.E, to = T.Look, still = 1, clear = {v(0, 4, 0), v(0, 6, 0), v(0, 2, 0)}, view = function(t)
            local k = out(since(t) / .45)
            return v(mix(-8, -13.5, k), mix(3, 4.6, k), mix(4.6, 7.4, k)), v(0, 4, 0), mix(40, 54, k), 0, .5 * hit(t, T.E, .5)
        end},
        {from = T.Look, to = T.Roar, lens = 4.5, clear = {v(0, 5, 0), v(0, 3, 0), v(-2, 6, 0)}, view = function(_, u)
            return v(-11 + .5 * u, 5, 3.8), v(-.6, 5, 0), 42, 0, 0
        end},
        {from = T.Roar, to = T.End, lens = 7, clear = {v(0, 5, 0), v(0, 3, 0), v(-2, 6, 0)}, view = function(t, u)
            return v(-11.4 + .9 * out(u), 2.6, 4.8 - 1 * u), v(-.4, 3.7, 0), 46 - 2 * u, -.03, .14 * window(t, T.Roar + .05, T.Roar + .1, T.Roar + .5, T.Roar + .6)
        end},
    }
    seq.cues = {
        {.18, "Heart", .9}, {.68, "Heart", 1}, {1.08, "Heart", 1.1, 1.06}, {.1, "Hum", .5},
        {T.Crack + .04, "Crack1", 1, 1.2, .15}, {T.Crack + .22, "Chirp1", 1}, {T.Crack + .38, "Crack2", 1, 1.15, .15}, {T.Crack + .62, "Shell", 1, 1.1, .1}, {T.Crack + .66, "Heart", 1, 1.15},
        {T.Peek + .1, "Loose", .5, 1.4, .8}, {T.Peek + .3, "Chirp2", 1, 1.05}, {T.Still - .05, "Knock", 1, 1.3, .1},
        {T.E - .02, "Shell", 1.4, .9, .1}, {T.E, "Crack3", 1.2, 1}, {T.E, "BassFar", .55, 1.2}, {T.E + .02, "Glow", 1.4, 1}, {T.E + .04, "Heaven", 1, 1.15, 1.2}, {T.E + .1, "Glow2", 1.2, 1.26},
        {T.Look + .06, "Knock", 1, 1.7, .1}, {T.Look + .3, "Chirp1", 1, 1.1}, {T.Look + .86, "Loose", .4, 1.7, .9}, {T.Look + 1, "Knock", .7, 1.4, .1},
        {T.Roar + .02, "Baby", 1.2, 1, 1.05}, {T.Roar + .5, "Spark", 1.2, 1, .35}, {T.Roar + .1, "Shimmer", 1, 1.2, 1.3},
    }
    table.insert(seq.cues, {T.Still - .06, "-", .16})
    Genes.cues(gene, {night = T.Peek + .4, blow = T.E, thaw = T.E + .8, hero = T.Roar}, seq.cues)
    seq.cuts = {{.35, T.Crack + .3}, {T.Peek + .5, T.Still + .1}, {T.Look + .35, T.Roar - .35}}
    seq.hush = function(t) return if t < T.E then .22 else .7 end

    -- The cracks: points on the shell as {turn, height}. Every egg has ten flat sides; how far they lie from the
    -- middle at a height is measured on the model of the species.
    local SIDE = math.pi / 5
    local function skin(turn, y, above)
        local r = egg.kind.Shell.Radius(y) / math.cos((turn % SIDE) - SIDE / 2) + (above or 0)
        return v(math.sin(turn) * r, y, math.cos(turn) * r)
    end
    -- Turn 0 looks at the lagoon, -pi/2 at the player.
    local cracks = {
        {T.Crack + .05, {{-1.2, 3.9}, {-1.02, 3.55}, {-1.16, 3.2}, {-.92, 2.85}, {-1.02, 2.4}, {-.8, 2.1}}},
        {T.Crack + .4, {{-1.2, 3.9}, {-1.42, 4.2}, {-1.26, 4.6}, {-1.5, 4.95}, {-1.35, 5.4}}},
        {T.Crack + .63, {{-1.02, 3.55}, {-.7, 3.7}, {-.48, 3.45}, {-.2, 3.75}, {.06, 3.5}, {.3, 3.8}}},
        {T.Crack + .63, {{-1.2, 3.9}, {-1.6, 3.65}, {-1.86, 3.85}, {-2.15, 3.55}, {-2.4, 3.8}}},
    }

    local shell = {}
    for i = 1, 16 do shell[i] = ({"086BFF", "19223A", "304064"})[i % 3 + 1] end
    function seq.step(t)
        local age = since(t)
        local blown = t >= T.E
        local beat = math.max(hit(t, .2, .34), hit(t, .7, .34), hit(t, 1.1, .34), hit(t, T.Crack + .68, .3))
        local tick = math.max(hit(t, T.Crack + .06, .2), hit(t, T.Crack + .4, .2), hit(t, T.Crack + .64, .24))
        light.mood("Dim", .82 * ramp(t, 0, .7) * (1 - ramp(t, T.E, T.E + .12)))
        light.mood("Hero", .35 * window(t, T.E, T.E + .2, T.End - .3, T.End))
        light.flash(.24 * hit(t, T.E, .5))
        local still = window(t, T.Still, T.Still + .06, T.E - .02, T.E)

        -- The egg.
        local peek = window(t, T.Peek + .12, T.Peek + .32, T.Still - .16, T.Still - .04)
        if not blown then
            egg.show(true)
            local wobble = (.035 * math.sin(t * 34) * tick + .05 * beat * math.sin(t * 9)) * s.motion * (1 - still)
            egg.place(F * angles(wobble, 0, wobble * .8))
            egg.pose(0, nil, 0, 1)
            egg.energy(mix(.18 + 1.05 * beat, 0, still) * (1 - .75 * ramp(t, T.Crack, T.Peek)))
            -- The marks go out, and the light is in its eyes: from now on the lid is loose.
            if t >= T.Peek then
                egg.only({"E01_Shell", "E02_Shell", "E03_Shell"})
                lid(F * angles(wobble, 0, wobble * .8) * cf(0, EDGE + .85 * peek, 0) * angles(.02 * math.sin(t * 30) * peek, 0, -.1 * peek), 1)
                draw.part("Rod", F * cf(0, 3.7 + .42 * peek, 0) * angles(0, 0, math.pi / 2), v(.9 + .84 * peek, 2.7, 2.7), Color3.fromHex("060A16"), 0, draw.Flat)
            end
            if body == 3 then egg.body(.85 * ramp(t, T.Crack, T.Still), gold) elseif body == 4 then egg.body(.85 * ramp(t, T.Crack, T.Still), ice) end
        elseif age < 2.4 and t < T.Look + .95 then
            -- The lower half stays around it like a pair of trousers until it shakes itself.
            egg.only({"E02_Shell"})
            local loose = F * angles(0, 0, .02 * math.sin(t * 22) * hit(t, T.E, .8))
            egg.place(loose)
            draw.part("Rod", loose * cf(0, .8, 0) * angles(0, 0, math.pi / 2), v(.9, 3.9, 3.9), hull, 0, draw.Flat)
            draw.part("Rod", loose * cf(0, .25, 0) * angles(0, 0, math.pi / 2), v(.5, 3.2, 3.2), hull, 0, draw.Flat)
            for i = 1, 9 do
                local tall = spread(i * 3, .35, .95)
                draw.part("Wedge", loose * angles(0, i * .698, 0) * cf(0, 2.55 + tall / 2, -1.98) * angles(0, i % 2 == 0 and math.pi / 2 or -math.pi / 2, 0), v(.18, tall, 1.1), band, 0, draw.Flat)
            end
        else egg.only({}) end
        for _, one in cracks do
            local k = (t - one[1]) / .16
            if k <= 0 or blown then continue end
            local glow = .55 + .45 * beat + .8 * tick
            for i = 1, #one[2] - 1 do
                local u = math.clamp(k * (#one[2] - 1) - i + 1, 0, 1)
                if u <= 0 then break end
                local p, q = one[2][i], one[2][i + 1]
                -- What was cracked above the edge has gone up with the lid.
                if t >= T.Peek and math.max(p[2], q[2]) > EDGE then continue end
                local above = math.max(p[2], q[2]) > EDGE and .08 or 0
                -- Thin at the ends. The light inside lies on top of the dark edge.
                local wide = .085 + .075 * math.sin(i / #one[2] * math.pi)
                local from, to = skin(p[1], p[2], above), skin(q[1], q[2], above)
                draw.line(F * from, F * from:Lerp(to, u), wide, Color3.fromHex("060A16"), 0, draw.Flat)
                from, to = skin(p[1], p[2], above + .05), skin(q[1], q[2], above + .05)
                draw.line(F * from, F * from:Lerp(to, u), wide * .5, warm:Lerp(s.color, .2 * (1 - math.min(1, glow))), .55 * still)
            end
            draw.burst(one[1] * 40, F * skin(one[2][1][1], one[2][1][2]), t - one[1], .7, 6, {"Wedge", v(.1, .22, .26), Color3.fromHex("0A56C8"), draw.Flat}, {1.5, 5}, .8, 22, F.Y - 1)
        end
        draw.light(F * v(-1, 3.4, 1), warm, 14, 1.6 * beat * (1 - still) + 1.4 * peek)
        -- Two lights look out from under the lid. They blink once.
        if peek > .3 then
            local blink = 1 - window(t, T.Peek + .44, T.Peek + .47, T.Peek + .5, T.Peek + .54)
            local look = .16 * math.sin((t - T.Peek) * 5)
            for i = -1, 1, 2 do
                draw.part("Block", F * angles(0, .47, 0) * cf(-1.42, EDGE + .42 * peek, i * .44 + look), v(.12, .34 * blink * peek + .02, .42), s.color)
            end
        end

        if blown then
            baby.show(true)
            local hop = .55 * math.sin(math.clamp(age / .4, 0, 1) * math.pi) + .3 * math.abs(math.sin((t - T.Roar) * 9)) * window(t, T.Roar + .75, T.Roar + .8, T.Roar + 1.1, T.Roar + 1.15)
            local shake = window(t, T.Look + .66, T.Look + .72, T.Look + .94, T.Look + 1.02) * math.sin(t * 46)
            -- It stays on the stand until the film is over, where everybody can see it.
            baby.place(home * cf(0, 1.08 + hop, 0) * angles(0, .12 * shake, .06 * shake))
            local left = math.sin(math.clamp((t - T.Look - .16) / .5, 0, 1) * math.pi * 2)
            local peep = window(t, T.Roar, T.Roar + .1, T.Roar + .48, T.Roar + .62)
            baby.pose(t, {
                {Poses.Hunch, .9 * (1 - ramp(age, .05, .4))}, {Poses.Left, -.9 * left * (1 - ramp(t, T.Look + .62, T.Look + .7))}, {Poses.Left, .55 * shake},
                {Poses.Tilt, window(t, T.Look + 1, T.Look + 1.08, T.Roar - .04, T.Roar) + .9 * ramp(t, T.Roar + .8, T.Roar + 1)}, {Poses.Peep, 1.05 * peep},
            }, 0, .25)
            local blink = math.max(window(t, T.E + .16, T.E + .18, T.E + .26, T.E + .3), window(t, T.Look + .48, T.Look + .5, T.Look + .54, T.Look + .57), window(t, T.Roar + .7, T.Roar + .72, T.Roar + .76, T.Roar + .8))
            baby.energy(1.1 + .7 * peep)
            baby.energy(1.1 * (1 - blink) + .7 * peep, "Head")
            -- The cap comes down on its head, and flies off again.
            local size = 1
            local big = mix(1, .72, ramp(t, T.E, T.Look))
            local crowned = baby.rig:FindFirstChild("Crown")
            local top = if crowned then crowned.CFrame else baby.rig.Head.CFrame * cf(0, .62, .5)
            local land = T.Look + .05
            local off = T.Look + .86
            local place
            if t < land then
                local u = math.clamp((t - T.E) / (land - T.E), 0, 1)
                place = cf((F * v(0, EDGE, 0)):Lerp(top.Position, u) + v(0, 13 * u * (1 - u), 0)) * angles(u * 6.28, u * 3, 0) * top.Rotation
            elseif t < off then place = top * angles(.12 * math.sin(t * 7), 0, .1 + .05 * math.sin(t * 5))
            else
                local u = t - off
                place = cf(top.Position + home:VectorToWorldSpace(v(9 * u, 7 * u - 26 * u * u, -2 * u))) * angles(-u * 9, 0, u * 5) * top.Rotation
                if u > .75 then size = 0 end
            end
            if size > 0 then
                egg.only(t < T.Look + .95 and age < 2.4 and {"E02_Shell", "E03_Shell"} or {"E03_Shell"})
                lid(place, big)
            end
            -- The shell bursts: plates, dust and warm light. Cosmic keeps its plates and makes stars of them.
            for i, hex in shell do
                local turn, lift = i * 2.399, spread(i * 3, .5, 1.3)
                local wide = spread(i * 5, .7, 1.3)
                local color = if body == 3 then gold elseif body == 4 then ice elseif body == 5 then Color3.fromHex("3A1C70") else Color3.fromHex(hex)
                if gene == 5 then
                    local fly = into((age - 1.1) / 1.3)
                    local r = mix(2, 6.4, out(age / .6)) * (1 - .4 * fly)
                    local spin = turn + age * 1.9
                    local small = wide * .62 * (1 - fly) + .12
                    local at = F * cf(math.sin(spin) * r, 3 + 2 * lift + 46 * fly, math.cos(spin) * r) * angles(age * 2 + i, spin, i)
                    -- They circle around it, but not between it and the lens.
                    small *= draw.free(at.Position, small)
                    if small > .02 then draw.part("Wedge", at, v(.18, small, small * 1.2), color:Lerp(white, .25 + .75 * fly), 0, i % 2 == 0 and draw.Neon or fly > .1 and draw.Neon or draw.Flat) end
                else
                    local point = v(math.sin(turn) * (2 + 11 * age), 3.6 + 13 * lift * age - 24 * age * age, math.cos(turn) * (2 + 11 * age))
                    local rest = point.Y < -.9
                    if rest then point = v(point.X, -.9, point.Z) end
                    draw.part("Wedge", F * cf(point) * angles(rest and 1.57 or age * 9 + i, turn, rest and i or age * 6), v(.18, wide, wide * 1.25), color, gene == 4 and .15 or ramp(age, 1.6, 2.2), gene == 4 and draw.Glass or draw.Flat)
                end
            end
            draw.dust(5, F * v(0, -1, 0), age, 1, 10, 8, .6, Color3.fromHex("D9C8A8"))
            draw.burst(90, F * v(0, 3.6, 0), age, .9, 26, {"Block", v(.18, .18, .18), warm}, {6, 17}, 1, 15)
            local u = age / .7
            if u < 1 then draw.ring(F * cf(0, -.8, 0), 2.5 + 13 * out(u), .5 * (1 - u) + .08, .5 * (1 - u) + .05, warm, .1 + .9 * u, 32) end
            draw.light(F * v(-3, 5, 2), warm, 22, .9 * hit(t, T.E, 1) + .2)
            -- Its trousers fall apart, and the first roar ends in a spark.
            draw.burst(140, F * v(0, 1.8, 0), t - T.Look - .92, .8, 12, {"Wedge", v(.16, .8, .9), Color3.fromHex("19223A"), draw.Flat}, {5, 10}, .7, 30, F.Y - 1)
            local mouth = Bodies.mouth(baby.rig, 1, v(0, -.1, 2.2))
            draw.burst(170, mouth, t - T.Roar - .46, .6, 16, {"Block", v(.13, .13, .13), s.color}, {3, 9}, .7, 12)
            draw.bolt(31, mouth, mouth + home:VectorToWorldSpace(v(.8, .5, 2.6)), .16, s.color, (t - T.Roar - .46) / .24)
        end

        if gene == 2 then Genes.fireflies(s, t, ramp(t, T.E, T.E + .4), 17, s.color)
        elseif gene == 3 then
            Genes.shafts(s, t, .75 * ramp(t, T.E, T.E + .5), 7)
            light.mood("Gold", .6 * ramp(t, T.E, T.E + .4))
        elseif gene == 4 then Genes.crystals({draw = draw, frame = F * cf(0, -1, 0)}, t - T.E - .05, 5.4, 4.2, 14, -1.1)
        elseif gene == 5 then
            local k = ramp(t, T.Peek + .4, T.E)
            light.mood("Night", k)
            light.mood("Starlit", ramp(t, T.E, T.E + .15))
            draw.light(F * v(-7, 6, 3), Color3.fromHex("D8CCFF"), 20, 1.1 * ramp(t, T.E, T.E + .15))
            -- Its body is as black as the sky: a rim of light keeps the two apart.
            baby.outline(Color3.fromHex("9A7CFF"), 1 - .85 * window(t, T.E, T.E + .2, T.End - .4, T.End))
            Genes.stars(s, t, k, 36, 34)
            Genes.meteors(s, t - T.Roar, 6)
        end
        egg.paint()
        baby.paint()
    end
    function seq.land(k, height, _, t)
        egg.only({})
        baby.scale(mix(s.height, height, k))
        -- Down from the stand with a little jump. The very first one stays on it and waits for its first bite.
        local stand = if s.plot:GetAttribute("Nest") then 1.08 else 1.08 * (1 - k)
        baby.place(home * cf(0, stand + .9 * math.sin(k * math.pi), 0))
        baby.pose(t, {{Poses.Tilt, .9 * (1 - k)}}, 0, .25 * (1 - k))
    end
    return seq
end
