-- Awakening: the hatchling becomes an Adult. No fireworks: this one is about weight. Feet that sink into the
-- lawn, a claw, a back that rises plate by plate, and then the same picture as at the start with another
-- animal in it. Its shape stays dark until the roar.
local Ease = require(script.Parent.Ease)
local Genes = require(script.Parent.Genes)
local Poses = require(script.Parent.Actor).Poses
local Camera = require(script.Parent.Camera)
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local Bodies = require(script.Parent.Parent.Bodies)
local Art = require(shared:WaitForChild("ArtTokens")).Color
local v, cf, angles = Vector3.new, CFrame.new, CFrame.Angles
local ramp, hit, out, mix, window, spread, rand = Ease.ramp, Ease.hit, Ease.out, Ease.mix, Ease.window, Ease.spread, Ease.rand
local dust, soil = Color3.fromHex("DACFBA"), Color3.fromHex("4A3C2C")

return function(s)
    local gene = s.order
    local T = {Feet = 1.3, Claw = 2.15, Back = 2.95, Shape = 3.95, Still = 4.75, E = 5.2}
    T.F = T.E + (gene == 4 and 1.6 or 1.15)
    T.Card = T.F + (gene == 4 and .8 or 1)
    T.End = T.F + (gene == 4 and 2.4 or 2.8)
    s.T = T
    local function since(t)
        local u = t - T.E
        if gene ~= 4 or u <= .25 then return u end
        if u < 1.3 then return .25 + (u - .25) * .14 end
        return .397 + (u - 1.3)
    end

    local H, h = s.height, s.before
    local a = H / 15.1
    local F, draw, light, A = s.frame, s.draw, s.light, s.avatar
    local old, new = s.actor(2, h, s.oldLook), s.actor(3, H, s.look)
    -- How large it was on the day it hatched, for one look back.
    local birth = Bodies.height(old.kind, 2, 0)
    local baby = s.actor(2, birth, s.oldLook)
    baby.ghost(.72)
    baby.show(false)
    new.show(false)
    draw.heart, draw.body = F * v(0, H * .6, 0), H * .3

    local seq = {length = T.End, T = T, main = new}
    -- The match cut: exactly the same framing before and after, with the player as the measure on the right.
    -- A big meal can make it larger than the smallest Adult: then the camera steps back.
    local more = a - 1
    local function shoulder(u)
        local back = 11 + 10 * more - .8 * u
        return v(Camera.beside(A, back, 5.2, .4), 4.4, A.Z + back), v(.4, 7.2 * a + 1.5 * more, 0), 46 + 11 * more
    end
    local body = Camera.body(H)
    seq.shots = {
        {from = 0, to = T.Feet, player = true, clear = body, view = function(t, u)
            local eye, focus, fov = shoulder(u)
            return eye, focus, fov, 0, .2 * hit(t, .55, .4)
        end},
        {from = T.Feet, to = T.Claw, clear = {v(2, 1.4, 1), v(1, 4, 0), v(-2, 2, 0)}, view = function(t, u)
            return v(6.4, 1.1, 10 - u) * a, v(.9, 2.3, .6) * a, 48, .03, .9 * math.max(hit(t, T.Feet + .16, .35), 1.2 * hit(t, T.Feet + .56, .4))
        end},
        {from = T.Claw, to = T.Back, clear = {v(4.8, 8, 5) * a, v(3.6, 9, 2) * a, v(0, 12, 5) * a, v(0, 8, 2) * a}, view = function(t, u)
            return v(8.6, 6.8 + .4 * u, 17 - 1.2 * u) * a, v(2.2, 9.1, 3.6) * a, 50 - 4 * u, -.04, .25 * hit(t, T.Claw + .22, .3)
        end},
        {from = T.Back, to = T.Shape, clear = {v(0, 9, -3), v(0, 12, 0), v(1.5, 4, -7), v(0, 14, 0), v(-3, 9, -1), v(3, 9, -1)}, view = function(t, u)
            local shake = 0
            for i = 0, 3 do shake = math.max(shake, (.4 + .12 * i) * hit(t, T.Back + .14 + i * .2, .22)) end
            return v(-6.4, 2.2, -18 + u) * a, v(.6, mix(5.4, 8.8, Ease.smooth(u)), -2) * a, 50 - 3 * u, .05, shake
        end},
        {from = T.Shape, to = T.Still, player = true, clear = body, view = function(_, u)
            local eye, focus, fov = shoulder(1 - u * .2)
            return eye, focus, fov, 0, 0
        end},
        {from = T.Still, to = T.E, clear = {v(0, 11, 8) * a, v(0, 13.5, 5) * a, v(-1.6, 11, 6) * a, v(1.6, 11, 6) * a}, view = function(_, u)
            return v(2.2, 8, 21 - 1.4 * u) * a, v(0, 10.8, 6.5) * a, 36 - 2 * u, 0, 0
        end},
        {from = T.E, to = T.F, still = 1, lens = 12, clear = body, view = function(t)
            local k = out(since(t) / 1)
            return v(mix(2, 12, k), mix(8, 13, k), mix(20, 42, k)) * a, v(0, mix(11, 8, k), 0) * a, mix(44, 60, k), .04 * (1 - k), 2 * hit(t, T.E, 1)
        end},
        {from = T.F, to = T.End, player = true, still = .5, clear = body, view = function(t, u)
            local back = 13 - 1.6 * u
            return v(Camera.beside(A, back, mix(7.4, 6, out(u * .9)), H * .02), .95 + .3 * u, A.Z + back), v(H * .02, H * .47, 0), 46 - 2 * u, 0, .04 + 1.2 * hit(t, T.F + .3, .55)
        end},
    }
    seq.cues = {
        {.1, "HeartLow", .8}, {.55, "HeartLow", 1}, {1, "HeartLow", 1.2}, {.15, "Rumble", .6},
        {T.Feet + .14, "Step", 1.1}, {T.Feet + .5, "Step", 1.3, .88}, {T.Feet + .56, "Loose", 1}, {T.Feet + .16, "Groan", .7, .8},
        {T.Claw + .16, "Bone", 1}, {T.Claw + .22, "Crack2", .9, .6}, {T.Claw + .3, "Growl", .7, .9},
        {T.Back + .13, "Crack3", 1, .8}, {T.Back + .33, "Crack3", 1.1, .7}, {T.Back + .53, "Crack3", 1.2, .6}, {T.Back + .73, "Crack3", 1.3, .5}, {T.Back + .2, "Whoosh", .7},
        {T.Shape - .6, "Rise", 1.1, 1.1, 8.4},
        {T.Still + .16, "Zap2", .4, .7},
        {T.E, "BassLoud", 1.1, .85}, {T.E, "Bass", 1}, {T.E, "Roar", 1.3, .95, .5}, {T.E + .02, "RoarBig", 1, 1.05, 2.7}, {T.E + .1, "Slide", .8}, {T.E + .2, "Gulls", 1},
        {T.F + .28, "Step", 1.4, .8}, {T.F + .3, "BassFar", 1, .8}, {T.F + .05, "Hero2", 1.1, .9, .5},
    }
    table.insert(seq.cues, {T.Still, "-", .14})
    Genes.cues(gene, {night = T.Shape, blow = T.E, thaw = T.E + 1.3, hero = T.F}, seq.cues)
    seq.cuts = {{.75, T.Claw}, {T.Shape - .1, T.Still}, {T.F + 2, T.End}}
    seq.hush = function(t) return if t < T.E then .3 * (1 - ramp(t, 0, .9)) else .6 * ramp(t, T.F, T.F + 1.5) end

    local answered = false
    local RISE = {{"Tail", "Base"}, {"Chest"}, {"Neck"}, {"Head", "Jaw"}}
    function seq.step(t)
        local age = since(t)
        local blown = t >= T.E
        light.mood("Dim", ramp(t, 0, 1) * (1 - ramp(t, T.E, T.E + .25)))
        light.mood("Dark", .5 * window(t, T.Shape - .05, T.Shape + .02, T.E - .02, T.E))
        light.mood("Hero", ramp(t, T.F - .2, T.F + .3))
        light.saturate(-.12 * window(t, .2, 1, T.E, T.E + .2))
        light.flash(.8 * hit(t, T.E, .45))

        -- Until the claw it is still the young one, but heavier than it can bear.
        local young = t < T.Claw
        old.show(young)
        new.show(not young)
        local sink = .28 * (Ease.back((t - T.Feet - .1) / .12, 1) + Ease.back((t - T.Feet - .5) / .12, 1)) * (1 - ramp(t, T.Claw, T.Claw + .1))
        local at = F
        if young then
            old.place(at * cf(math.noise(t * 23, 1) * .1 * s.motion, -.12 * sink * a, 0) * angles(0, s.face * (1 - ramp(t, .1, .5)), 0))
            old.pose(t, {{Poses.Hunch, ramp(t, .3, 1.2) * .9}, {Poses.Down, .4}}, .25 * ramp(t, .4, 1.3))
            old.energy(1 - .7 * ramp(t, .1, 1) + .9 * math.max(hit(t, .1, .3), hit(t, .55, .3), hit(t, 1, .3)))
        else
            local roar = window(age, .02, .14, 1, 1.4)
            local step = hit(t, T.F + .28, .5)
            local tailTime = (t - T.Back) / 1
            local sweep = {Tail = {-.24 * window(t, T.Back, T.Back + .3, T.Shape - .2, T.Shape), mix(.7, -.7, Ease.smooth(tailTime))}}
            new.place(at * cf(0, (blown and 0 or -.1) - .1 * step, .3 * a * ramp(t, T.F + .1, T.F + .3)))
            new.pose(t, {
                {Poses.ClawOut, window(t, T.Claw - .1, T.Claw + .15, T.Back - .1, T.Back)},
                -- It looks at what its own hand has become.
                {Poses.Left, .95 * window(t, T.Claw + .2, T.Claw + .42, T.Back - .04, T.Back)}, {Poses.Down, .6 * window(t, T.Claw + .2, T.Claw + .42, T.Back - .04, T.Back)},
                {Poses.Hunch, .5 * window(t, T.Back - .1, T.Back, T.Back + .5, T.Shape)},
                {Poses.Hunch, .42 * window(t, T.Shape, T.Shape + .02, T.E - .06, T.E)}, {Poses.Down, .4 * window(t, T.Shape, T.Shape + .02, T.E - .1, T.E)},
                {sweep, t < T.Shape and 1 or 0}, {Poses.Roar, roar * 1.05}, {Poses.Power, ramp(t, T.F, T.F + .35)}, {Poses.Down, .3 * step},
            }, 0, if t < T.Shape then 0 else .7 * (1 - ramp(t, T.E, T.E + .1)))
            -- The parts that were not there before.
            new.grow(mix(.5, 1, Ease.back((t - T.Claw - .18) / .3, 3)), {"ClawL", "ClawR", "ArmL", "ArmR"})
            for i, joints in RISE do new.grow(mix(.3, 1, Ease.back((t - T.Back - .13 - (i - 1) * .2) / .2, 3)), joints) end
            -- Only an outline until it opens its eyes.
            local shape = window(t, T.Shape - .02, T.Shape, T.E - .01, T.E)
            new.body(.93 * shape)
            local eyes = Ease.back((t - T.Still - .16) / .12, 2)
            for _, joint in {"Base", "Tail", "Chest", "Neck", "ArmL", "ArmR", "ClawL", "ClawR", "Head", "Jaw"} do
                local x = joint == "Head" and t > T.Still + .16 and math.min(1.2, eyes) or (t < T.Shape and .22 or 0)
                if blown then x = 1 + .9 * (1 - ramp(age, .1, .8)) end
                new.energy(x, joint)
            end
            new.outline(s.color:Lerp(Color3.new(1, 1, 1), .5), 1 - .75 * window(t, T.Shape, T.Shape + .3, T.E - .05, T.E))
        end

        -- Its weight on the ground.
        for i, moment in {T.Feet + .16, T.Feet + .56} do
            draw.dust(i * 7, F * (v(i == 1 and 2.4 or -2, 0, .6) * a), t - moment, .9, 8, 5.4 * a, .55, dust)
            draw.burst(i * 19, F * (v(i == 1 and 2.4 or -2, .3, 1.6) * a), t - moment, .7, 9, {"Wedge", v(.34, .3, .5) * a, soil, draw.Flat}, {5, 11}, 1, 34, F.Y)
            draw.cracks(i * 5, F * cf((i == 1 and 2.4 or -2) * a, .1, .8 * a), 4.6 * a, 6, ramp(t, moment, moment + .12), .3, soil, nil, ramp(t, T.F + 1, T.F + 2))
        end
        for i = 0, 3 do
            local moment = T.Back + .13 + i * .2
            local where = new.at(({"Tail", "Chest", "Neck", "Head"})[i + 1], 0, i == 0 and 1 or 2.4 * a, -1.6 * a)
            draw.burst(i * 23 + 60, where, t - moment, .5, 9, {"Block", v(.2, .2, .2), s.color}, {4, 11}, 1, 26)
        end
        -- Light from behind makes the outline.
        draw.light(F * (v(-6, 13, -11) * a), s.color:Lerp(Color3.new(1, 1, 1), .35), 40, 3.4 * window(t, T.Shape, T.Shape + .25, T.E, T.E + .2) + 1.2 * window(t, T.Back, T.Back + .1, T.Shape - .05, T.Shape) + 1.2 * ramp(t, T.F, T.F + .3))
        draw.light(F * (v(7, 5, 8) * a), Color3.fromHex("FFE2B8"), 26, 1.6 * window(t, T.Claw, T.Claw + .1, T.Back - .05, T.Back))

        if age > 0 then
            if not answered then
                answered = true
                if s.island then s.island.react("Gust") s.island.react("Gulls") end
            end
            -- The roar as a wall of air: dust, leaves and grass, hardly any light.
            draw.dust(40, F * Vector3.zero, age, 1.6, 22, 38, 1.7, dust)
            local u = age / 1.1
            if u < 1 then
                draw.ring(F * cf(0, .6, 0), 4 + 58 * out(u), 1.4 * (1 - u) + .2, 2.2 * (1 - u) + .1, Color3.new(1, 1, 1), .35 + .65 * u, 44, draw.Flat)
                draw.ring(F * cf(0, H * .6, 0) * angles(.3, 0, 0), 3 + 44 * out(u), .5, .5, s.color, .3 + .7 * u, 40)
            end
            for i = 1, math.floor(70 * draw.share) + 10 do
                local mine = age - rand(i) * .12
                if mine < 0 or mine > 2.2 then continue end
                local turn = i * 2.399
                local r = 7 + 46 * out(mine / 2.2) * spread(i * 3, .5, 1.1)
                local up = 1 + spread(i * 5, 3, 13) * math.sin(math.min(1, mine / 2.2) * math.pi)
                local size = spread(i * 7, .35, .8) * (1 - (mine / 2.2) ^ 3)
                draw.part("Block", F * cf(math.sin(turn) * r, up, math.cos(turn) * r) * angles(mine * 7 + i, turn, mine * 5), v(size, .06, size * .55), i % 3 == 0 and Art.Sunleaf or i % 3 == 1 and Art.Leaf or Art.Canopy, 0, draw.Flat)
            end
        end
        -- One heavy step towards the player.
        draw.dust(80, F * (v(2, 0, 3) * a), t - T.F - .3, 1.1, 12, 9 * a, .9, dust)
        -- The newborn beside it, at its real size.
        local memory = window(t, T.F + .55, T.F + .85, T.End - .5, T.End)
        baby.show(memory > .02)
        if memory > .02 then
            baby.place(F * cf(-6.8 * a, 0, 4.4 * a) * angles(0, .3, 0))
            baby.pose(t, {})
            baby.body(.75, s.color)
            baby.ghost(1 - .3 * memory)
            baby.energy(1)
            baby.outline(Art.Ice, 1 - memory)
        end

        if gene == 2 then Genes.fireflies(s, t, ramp(t, T.Still + .1, T.E + .3), 26, s.color)
        elseif gene == 3 then
            -- The sun finds it while it is still an outline.
            Genes.shafts(s, t, .8 * ramp(t, T.Shape, T.Shape + .4) * (1 - .3 * ramp(t, T.F, T.F + 1)), 13)
            light.mood("Gold", .7 * ramp(t, T.E, T.E + .6))
        elseif gene == 4 then Genes.crystals(s, t - T.E - .16, 9.5 * a, 7 * a, 18)
        elseif gene == 5 then
            local k = ramp(t, T.Shape - .1, T.Still)
            light.mood("Night", k * (1 - .4 * ramp(t, T.E, T.E + .4)))
            draw.light(F * v(6 * a, 8 * a, 12 * a), Color3.fromHex("D8CCFF"), 46, 2.6 * ramp(t, T.E, T.E + .15))
            Genes.stars(s, t, k, 44, 40)
            Genes.meteors(s, t - T.F + .3, 7)
        end
        old.paint()
        new.paint()
        baby.paint()
    end
    function seq.land(k, height, at, t)
        baby.show(false)
        new.pose(t, {{Poses.Power, 1 - k}})
        new.scale(mix(H, height, k))
        new.place(s.frame:Lerp(at, k))
    end
    return seq
end
