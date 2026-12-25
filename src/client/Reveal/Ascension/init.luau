-- Ascension: an Adult becomes its final form. Phases that every element shares:
--   A disturbance, B charge, C change, D breaking point, E ascension, F hero.
-- The element decides what fills them: its own world, its own camera, its own way to change and to break out.
local Ease = require(script.Parent.Ease)
local Genes = require(script.Parent.Genes)
local Poses = require(script.Parent.Actor).Poses
local Camera = require(script.Parent.Camera)
local v, cf, angles = Vector3.new, CFrame.new, CFrame.Angles
local ramp, hit, out, mix, window = Ease.ramp, Ease.hit, Ease.out, Ease.mix, Ease.window
local styles = {Tide = require(script.Tide)}
for _, name in {"Rift", "Magma", "Aurora"} do
    local module = script:FindFirstChild(name)
    styles[name] = module and require(module) or styles.Tide
end

-- Claws and arms change first, then back and tail, the head last.
local PARTS = {{"ArmL", "ArmR", "ClawL", "ClawR"}, {"Chest", "Tail", "Base"}, {"Neck", "Head", "Jaw"}}
-- The order in which the body fills with energy.
local RISE = {{"Tail", "Base"}, {"Chest"}, {"Neck"}, {"ArmL", "ArmR", "ClawL", "ClawR"}, {"Head", "Jaw"}}

return function(s)
    local gene = s.order
    local T = {A = 0, B = 2, C = 4.6, C2 = 5.6, C3 = 6.5, D = 7.4, S = 8.2}
    -- Cosmic: his stars appear in the silence. Crystal: time almost stops in the blow.
    T.E = 8.9 + (gene == 5 and 2.3 or 0)
    T.F = T.E + (gene == 4 and 3.1 or 1.35)
    T.Card = T.F + 1.2
    T.End = T.F + 3.7 + (gene == 3 and .2 or gene == 5 and 1.2 or 0)
    s.T = T
    -- Seconds since the blow, for everything that flies. With Crystal they pass slower for a moment.
    function s.since(t)
        local u = t - T.E
        if gene ~= 4 or u <= .3 then return u end
        if u < 2.1 then return .3 + (u - .3) * .13 end
        return .534 + (u - 2.1)
    end

    local H = s.height
    local old = s.actor(3, s.before, s.oldLook)
    local new = s.actor(4, H, s.look)
    -- Both forms have the same joints. Until the blow the new parts sit on the old skeleton.
    local kind = new.kind
    local fit = s.before / kind.Stages[3].Height / kind.Fit * kind.Stages[4].Height
    new.scale(fit)
    new.show(false)
    s.old, s.new, s.a = old, new, H / 29.1
    s.body = Camera.body(H)
    -- Head, shoulders and arms, for the silence.
    s.bust = {v(0, 15, 13) * s.a, v(0, 20, 9) * s.a, v(-7, 12, 8) * s.a, v(7, 12, 8) * s.a, v(-3, 10, 11) * s.a, v(3, 10, 11) * s.a}

    local style = styles[s.strain](s)
    local rise = style.rise or {T.B + .15, T.B + .7, T.B + 1.2, T.B + 1.7, T.B + 2.15}

    local function energy(t)
        local levels = {}
        for i, joints in RISE do
            local x = 1 - .88 * ramp(t, .2, 1.7)
            x += ramp(t, rise[i], rise[i] + .12) * (.95 + 1.1 * (1 - ramp(t, rise[i], rise[i] + .5)))
            -- In the silence only the eyes are left.
            if i < 5 then x *= 1 - ramp(t, T.S - .1, T.S + .12) else x = mix(x, style.eyes and style.eyes(t) or 1.15, ramp(t, T.S, T.S + .2)) end
            if t >= T.E then x = 1 + 1 * (1 - ramp(s.since(t), .15, 1.1)) end
            if t >= T.F then x = 1 + .1 * math.sin(t * 2.6) end
            for _, joint in joints do levels[joint] = x end
        end
        return levels
    end

    local seq = {length = T.End, T = T, main = new}
    seq.shots = {}
    s.draw.heart, s.draw.body = s.frame * v(0, H * .6, 0), H * .3
    for _, shot in style.shots do
        -- Cosmic: back from his face, so that all of him fits in the sky while the stars draw him.
        if gene == 5 and shot.from == T.E then
            table.insert(seq.shots, {from = T.S + .4, to = T.E, still = .9, clear = s.body, view = function(t, u)
                -- From the side, where his outline says the most.
                local up = v(0, style.lift and style.lift(t) or 0, 0)
                return v(41 - 3 * u, 6, 15) * s.a + up * .6, v(0, 13, 1.5) * s.a + up, 54, 0, 0
            end})
        end
        table.insert(seq.shots, shot)
    end

    -- The hero shot: from the ground behind the player, up the finished Kaiju. The player stands on the right
    -- as the measure of its size. Every element ends here, so four roads lead to the same proud picture.
    local A = s.avatar
    table.insert(seq.shots, {from = T.F, to = T.End, player = true, still = .5, clear = s.body, view = function(_, u)
        local back = 14.5 - u * 2
        return v(Camera.beside(A, back, mix(9.5, 7.6, out(u * .9)), H * .01), 1 + u * .5, A.Z + back), v(H * .01, H * kind.Aim, 0), 55 - 3 * u, (style.tilt or 0) * (1 - u * .6), .05
    end})

    seq.cues = Genes.cues(gene, {night = T.S + .05, blow = T.E, thaw = T.E + 2.1, hero = T.F}, style.cues)
    table.insert(seq.cues, {T.S - .06, "-", .3})
    if gene == 5 then for i = 0, 6 do table.insert(seq.cues, {T.S + .45 + i * .21, "Glow", .7, 1 + i * .12}) end end
    -- The short version: a sign, the charge, the last change, silence, blow, hero.
    seq.cuts = {{.9, T.B + .1}, {T.C, T.C3}, {T.F + 2.7, T.End}}
    seq.hush = function(t) return t < T.F and .25 * (1 - ramp(t, 0, 1.2)) or .5 * ramp(t, T.F, T.F + 2) end

    -- Cosmic: his figure as a constellation. It hangs halfway between the lens and him, exactly over his outline,
    -- so nothing around him can hide it.
    local function constellation(t, alive)
        local a, F, eye = s.a, s.frame, s.draw.eye
        local up = v(0, style.lift and style.lift(t) or 0, 0)
        local function way(x, y, z) return F:VectorToWorldSpace(v(x, y, z)).Unit end
        local hip, chest, neck, crown = new.at("Tail"), new.at("Chest", 0, 7 * a, -3 * a), new.at("Neck", 0, 2 * a, 0), new.at("Head", 0, 3 * a, 0)
        local lines = {{new.tip("Tail", way(0, 0, -1)), hip}, {hip, F * (v(-6.5, .8, 3) * a + up)}, {hip, F * (v(6.5, .8, 3) * a + up)}, {hip, chest}, {chest, neck}}
        for _, side in {"L", "R"} do
            local elbow = new.at("Claw" .. side)
            table.insert(lines, {chest, elbow})
            table.insert(lines, {elbow, new.tip("Claw" .. side, way(0, -1, .3))})
        end
        for _, more in {{neck, crown}, {crown, new.tip("Head", way(0, -.3, 1))}, {crown, new.tip("Head", way(-.5, 1, 0))}, {crown, new.tip("Head", way(.5, 1, 0))}} do table.insert(lines, more) end
        local function star(point, big)
            s.draw.part("Block", cf(eye:Lerp(point, .5)) * angles(.78, t, .78), v(big, big, big), Color3.new(1, 1, 1))
        end
        for i, line in lines do
            local on = (t - T.S - .5 - i * .15) / .2
            if on <= 0 then break end
            local u = math.min(1, on)
            s.draw.line(eye:Lerp(line[1], .5), eye:Lerp(line[1]:Lerp(line[2], u), .5), .11, Color3.fromHex("CDB4FF"), 1 - .8 * alive)
            star(line[1], .46 * u * alive)
            if on > 1 then star(line[2], (.46 + .3 * math.max(0, 2 - on)) * alive) end
        end
    end

    function seq.step(t, dt)
        local age = s.since(t)
        local blown = t >= T.E
        -- The body.
        local gone = style.gone and style.gone(t)
        old.show(not blown and not gone)
        if gone then new.show(false)
        elseif blown then
            new.show(true)
            new.scale(mix(fit, H, Ease.back(age / .3, 1.4)))
            new.grow(1)
        else
            for i, joints in PARTS do
                local from = ({T.C + .3, T.C2 + .22, T.C3 + .25})[i]
                local on = t >= from
                old.show(not on, joints)
                new.show(on, joints)
                if on then new.grow(mix(.55, 1, Ease.back((t - from) / .42, 3)), joints) end
            end
        end
        local lift = style.lift and style.lift(t) or 0
        local strain = window(t, T.B, T.C, T.E - .05, T.E)
        local tremble = strain * (.35 + .65 * ramp(t, T.C, T.D)) * (1 - ramp(t, T.S, T.S + .1))
        local shiver = v(math.noise(t * 31, 1) * .16, math.noise(t * 27, 2) * .08, math.noise(t * 29, 3) * .16) * tremble * s.motion
        local at = s.frame * cf(shiver + v(0, lift, 0)) * angles(0, s.face * (1 - ramp(t, .5, 2)), 0)
        local roar = blown and window(age, .02, .16, 1.25, 1.75) or 0
        local poses = {
            {Poses.Sky, window(t, .5, 1.6, T.B, T.B + .5) * .8},
            {Poses.Hunch, window(t, T.B, T.B + .6, T.C - .1, T.C + .2) * .55 + window(t, T.D, T.S, T.E - .02, T.E) * 1.05},
            {Poses.ClawOut, window(t, T.C, T.C + .3, T.C2 - .1, T.C2 + .1)},
            -- He looks at what his own hand has become.
            {Poses.Left, (style.look or 1) * .95 * window(t, T.C + .34, T.C + .56, T.C2 - .04, T.C2 + .12)},
            {Poses.Down, .55 * math.abs(style.look or 1) * window(t, T.C + .34, T.C + .56, T.C2 - .04, T.C2 + .12)},
            {Poses.Down, window(t, T.C3, T.C3 + .2, T.D, T.D + .3) * .5},
            {Poses.Roar, roar},
            {Poses.Power, ramp(t, T.F, T.F + .45)},
        }
        for _, p in style.poses and style.poses(t, Poses) or {} do table.insert(poses, p) end
        for _, actor in {old, new} do
            if actor == old and blown or actor == new and t < T.C then continue end
            actor.place(at)
            actor.pose(t * (1 + .5 * tremble), poses, .3 * tremble, if blown then .6 * (1 - ramp(age, .6, 1.3)) else ramp(t, T.S - .2, T.S) * .85)
            for joint, level in energy(t) do actor.energy(level, joint) end
        end
        s.lamps.out(blown and 1 - ramp(age, .3, 1.5) or ramp(t, .35, 1.75))
        style.step(t, age, dt)

        -- The event of this gene.
        local center = Vector3.zero
        if gene == 2 then
            Genes.fireflies(s, t, ramp(t, T.E, T.E + .5), 34, s.color)
        elseif gene == 3 then
            Genes.shafts(s, t, ramp(t, T.E + .5, T.E + 1.3), 26, center)
            s.light.mood("Gold", .75 * ramp(t, T.E + .4, T.E + 1.4))
        elseif gene == 4 then
            Genes.crystals(s, t - T.E - .22, H * .58, H * .42, 22)
            local still = window(t, T.E + .3, T.E + .5, T.E + 1.9, T.E + 2.2)
            s.light.mood("Dim", .28 * still)
            -- While time stands still the crystals light him from the front.
            s.draw.light(s.frame * v(-7 * s.a, H * .55, H * .55), Color3.fromHex("CBE9FF"), 60, 2.6 * still)
        elseif gene == 5 then
            local k = ramp(t, T.S, T.S + .7)
            -- The night stays, but he has to be seen in it.
            s.light.mood("Night", k * (1 - .4 * ramp(t, T.E, T.F + .4)))
            s.draw.light(s.frame * v(H * .3, H * .5, H * .7), Color3.fromHex("D8CCFF"), 60, 2.8 * ramp(t, T.F - .2, T.F + .4))
            Genes.stars(s, t, k, 62, 52)
            Genes.meteors(s, t - T.F + .5, 11)
            -- The stars find each other and draw him, from the tail to the horns.
            local alive = 1 - ramp(t, T.E, T.E + .25)
            if t > T.S + .4 and alive > 0 and s.draw.eye then constellation(t, alive) end
        end
        old.paint()
        new.paint()
    end
    -- The end of the film: the real Kaiju may have eaten on in the meantime.
    function seq.land(k, height, at, t)
        new.scale(mix(H, height, k))
        new.place(s.frame:Lerp(at, k))
        new.pose(t, {{Poses.Power, 1 - k}})
    end
    return seq
end
