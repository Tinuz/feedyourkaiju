-- Sea, wind, falls, lava and machines: everything that moves without a will of its own. Beach, palms and machines
-- only on the own island; the sea, the waterfall and the volcano belong to the shared world.
-- One step per frame for all of it. ctx.set collects the moves; the manager applies them together.
local Collection = game:GetService("CollectionService")
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local Layout = require(shared.Layout)
local Data = require(shared.Archipelago)
local Art = require(shared.ArtTokens).Color
local C = require(shared.FeedingConfig)
local World = require(script.Parent.World)
local Pieces = require(script.Parent.Pieces)
local Flows = require(script.Parent.Flows)
local MyPlot = require(script.Parent.Parent.MyPlot)
local v, cf = Vector3.new, CFrame.new
local tau = math.pi * 2
local LAGOON = Layout.Water.Lagoon

local function smooth(u)
    u = math.clamp(u, 0, 1)
    return u * u * (3 - 2 * u)
end
-- Steps of a twentieth: a mesh is only touched when the eye can see a difference.
local function fade(part, alpha)
    alpha = math.round(math.clamp(alpha, 0, 1) * 20) / 20
    if part.Transparency ~= alpha then part.Transparency = alpha end
end

return function(ctx)
    local plot, origin, folder, refs, rng = ctx.plot, ctx.origin, ctx.folder, ctx.refs, ctx.rng
    local wind = ctx.Wind
    local tilt = Vector3.yAxis:Cross(wind)

    -- Tagged parts of the own island, with the place where the server put them. They stream in and out.
    -- everywhere: of all islands. Parts of a neighbour's machines never follow the own production.
    local coast = plot.Name:gsub("Plot", "Coast")
    local function track(tag, add, everywhere)
        local list = {}
        local function added(part)
            if not part:IsDescendantOf(workspace) then return end
            if everywhere or part:FindFirstAncestor(plot.Name) or part:FindFirstAncestor(coast) then list[part] = add(part, origin:ToObjectSpace(part.CFrame)) end
        end
        ctx.keep(Collection:GetInstanceAddedSignal(tag):Connect(added))
        ctx.keep(Collection:GetInstanceRemovedSignal(tag):Connect(function(part) list[part] = nil end))
        for _, part in Collection:GetTagged(tag) do added(part) end
        return list
    end
    local function hinge(part, rest) return rest * part:GetAttribute("Hinge") end
    local tides = track("FacilityTide", function(part, rest) return {rest = rest, reach = part:GetAttribute("Tide")} end)
    local boats = track("FacilityBob", function(part, rest) return {rest = rest, reach = part:GetAttribute("Bob")} end)
    local streaks = track("FacilityFall", function(part, rest)
        return {turn = rest.Rotation, x = rest.X, z = rest.Z, top = part:GetAttribute("Top"), drop = part:GetAttribute("Drop"), phase = part:GetAttribute("Phase")}
    end, true)
    local wheels = track("FacilitySpin", function(part, rest)
        return {rest = rest, speed = part:GetAttribute("Spin"), work = part:GetAttribute("Work"), flat = part.Name:find("Ring") ~= nil, a = 0}
    end)
    local palms = track("FacilityPalm", function(part, rest)
        local top = hinge(part, rest)
        return {top = top, rest = cf(-top) * rest, phase = (top.X * 7 + top.Z * 13) % tau}
    end)
    local dishes = track("FacilitySearch", function(part, rest)
        local foot = hinge(part, rest)
        return {foot = foot, rest = cf(-foot) * rest, from = 0, to = 0, start = 0, turn = 1, hold = rng:NextNumber(1, 7)}
    end)

    -- Waves on the sand: every second mark of the beach carries one arc with its own rhythm.
    local waves = {}
    local function wave(name, scale, x, z, turn, run, out, splash)
        local part, offset = World.mesh(folder, name, scale)
        local at = cf(x, LAGOON + .06, z) * CFrame.Angles(0, math.rad(turn), 0)
        local w = {part = part, offset = offset, at = at, run = run, out = out, period = rng:NextNumber(5, 7), phase = rng:NextNumber()}
        if splash then
            w.splash, w.splashOffset = World.mesh(folder, "Splash", v(2, 2.6, 2))
            w.splashAt = at * cf(0, -.2, -.6)
        end
        table.insert(waves, w)
        return w
    end
    for i, e in Data.Beach do
        if i % 2 == 0 then
            local w = wave(if e[4] >= 4 then "FoamB" elseif e[4] >= 2 then "FoamA" else "FoamC", 1, e[1], e[2], e[3], -.6 - .25 * e[4], 2.6 + .5 * e[4])
            -- The quay covers the eastern beach.
            w.bay = e[1] > 50 and e[2] < 20
        end
    end
    for i, e in ctx.coast == "Arch" and Data.Rocks or {} do
        if i % 2 == 1 then wave("FoamC", .62, e[1], e[2], e[3], -.3, 4.2, true) end
    end
    local function stepWaves(t)
        local tide = ctx.tide
        local covered = (plot:GetAttribute("ModuleGrounds") or 1) >= 2
        for _, w in waves do
            if w.bay and covered then fade(w.part, 1) continue end
            local u = (t / w.period + w.phase) % 1
            -- Comes in, reaches its highest point, slides back and dissolves.
            local reach = if u < .45 then 1 - (1 - u / .45) ^ 2.2 else 1 - smooth((u - .5) / .5) * .8
            ctx.set(w.part, w.at * cf(0, tide, w.out + (w.run - w.out) * reach) * w.offset)
            fade(w.part, if u < .15 then 1 - u / .15 else smooth((u - .62) / .38))
            if w.splash then
                local s = math.clamp((u - .36) / .26, 0, 1)
                local show = s > 0 and s < 1 and ctx.level < 3
                fade(w.splash, show and .1 + .8 * s * s or 1)
                if show then ctx.set(w.splash, w.splashAt * cf(0, tide + 2.2 * math.sin(s * math.pi) - 1, 0) * CFrame.Angles(0, w.phase * tau, 0) * w.splashOffset) end
            end
        end
    end

    -- White crests that drift on open water, most of them where the player looks.
    local crests = {}
    for i = 1, 14 do
        local scale = rng:NextNumber(.9, 1.9)
        local part, offset = World.mesh(folder, "Crest", v(scale, 1, scale * 1.2))
        part.Transparency = 1
        crests[i] = {part = part, offset = offset, life = 0, age = i * .7}
    end
    local breeze = ctx.WorldWind
    local shelves = {}
    for i = 1, Layout.Slots do shelves[i] = Layout.slot(i) end
    local function open(x, z)
        for _, frame in shelves do
            local p = frame:PointToObjectSpace(v(x, 0, z))
            if (p.X / 192) ^ 2 + ((p.Z + 6) / 142) ^ 2 < 1 then return false end
        end
        return x * x + z * z > 100
    end
    local heading = math.atan2(-breeze.X, -breeze.Z)
    local function stepCrests(dt)
        for i, c in crests do
            if i > ({14, 8, 4})[ctx.level] then fade(c.part, 1) continue end
            c.age += dt
            if c.age >= c.life then
                local look = ctx.view
                local a = if rng:NextNumber() < .75 then math.atan2(look.X, look.Z) + rng:NextNumber(-.9, .9) else rng:NextNumber(0, tau)
                local d = rng:NextNumber(60, 420)
                local x, z = ctx.camera.X + math.sin(a) * d, ctx.camera.Z + math.cos(a) * d
                if not open(x, z) or not open(x + breeze.X * 40, z + breeze.Z * 40) then c.life, c.age = .4, 0 fade(c.part, 1) c.at = nil continue end
                c.at, c.age, c.life = cf(x, Layout.Water.Sea + .5, z) * CFrame.Angles(0, heading + rng:NextNumber(-.25, .25), 0), 0, rng:NextNumber(6, 11)
            end
            if not c.at then continue end
            local u = c.age / c.life
            fade(c.part, 1 - .85 * math.sin(u * math.pi))
            ctx.put(c.part, c.at * cf(0, .12 * math.sin(u * tau), -c.age * 3.4) * c.offset)
        end
    end

    -- The falls: water that lands makes spray, and rings that widen in the pool.
    local falls = Layout.slot(table.find(Layout.Coasts, "Falls")) * Layout.Anchors.Falls
    local sprays, rings = {}, {}
    for i, p in {{0, 17.3, 2.6, 1.5}, {-2, 17.3, 3.2, 1.1}, {2.3, 17.3, 3, 1.2}, {1.9, .5, 8.7, 2}, {-1, .5, 8.4, 1.4}, {4.6, .5, 8.5, 1.5}} do
        local part, offset = World.mesh(folder, "Splash", v(p[4], p[4] * 1.3, p[4]))
        sprays[i] = {part = part, offset = offset, at = falls * cf(p[1], p[2], p[3]), phase = i * .37, height = p[4]}
    end
    for i = 1, 3 do
        local part, offset = World.mesh(folder, "Ripple", 1)
        rings[i] = {part = part, size = part.Size, offset = offset, phase = i / 3}
    end
    local function stepFalls(t)
        for part, s in streaks do
            if (s.x - ctx.eye.X) ^ 2 + (s.z - ctx.eye.Z) ^ 2 > 300 ^ 2 then continue end
            ctx.set(part, s.turn + v(s.x, s.top - (t * 9 / s.drop + s.phase) % 1 * s.drop, s.z))
        end
        if (falls.Position - ctx.camera).Magnitude > 300 then return end
        for _, s in sprays do
            local u = t / .85 + s.phase
            local k = u % 1
            ctx.put(s.part, s.at * cf(0, s.height * (.75 * math.sin(k * math.pi) - .55), 0) * CFrame.Angles(0, math.floor(u) * 2.4, 0) * s.offset)
            fade(s.part, .15 + .6 * k * k)
        end
        for _, r in rings do
            local u = (t / 3.6 + r.phase) % 1
            local size = 1.2 + 3.4 * u
            r.part.Size = v(r.size.X * size, r.size.Y, r.size.Z * size)
            fade(r.part, .25 + .75 * u)
            ctx.put(r.part, falls * cf(1.9, .02, 9.6) * r.offset)
        end
    end

    -- Lava: glints ride down the two streams, a plume leans with the wind and now and then the crater throws sparks.
    -- All of it hangs on the volcano, which is drawn nearer and smaller than it is: far() does the same to a point.
    local foot, grown, peak = refs.foot, Data.Grown, refs.peak
    local function far(point) return ctx.camera + (point - ctx.camera) * peak.k end
    local glints = {}
    for i = 1, 5 do
        local part = Pieces.make("Jet", 1)
        part.Name = "LavaGlint"
        Pieces.glow(part, Art.LavaCore)
        part.Parent = folder
        glints[i] = {part = part, row = Flows[if i <= 2 then 1 else 2], phase = i * .377}
    end
    local mouth = Instance.new("Attachment")
    mouth.Parent = refs.caldera
    local plume = Instance.new("ParticleEmitter")
    plume.Texture = "rbxasset://textures/particles/smoke_main.dds"
    plume.Color = ColorSequence.new(Art.Basalt, Art.Mist)
    plume.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, .72), NumberSequenceKeypoint.new(.2, .5), NumberSequenceKeypoint.new(.54, .69), NumberSequenceKeypoint.new(1, 1)})
    plume.LightInfluence = .3
    plume.LockedToPart = true
    plume.Acceleration = v(2.29, .21, -.54)
    plume.SpreadAngle = Vector2.new(9, 9)
    plume.Lifetime = NumberRange.new(4.4, 7.3)
    plume.RotSpeed = NumberRange.new(-20, 25)
    plume.Rate = 4.1
    plume.Parent = mouth
    local sparks = Instance.new("ParticleEmitter")
    sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    sparks.LightEmission = 1
    sparks.LockedToPart = true
    sparks.Color = ColorSequence.new(Art.Window, Art.Feed)
    sparks.Transparency = NumberSequence.new(.2, 1)
    sparks.Size = NumberSequence.new(2.4, .4)
    sparks.Lifetime = NumberRange.new(1.1, 2.1)
    sparks.SpreadAngle = Vector2.new(32, 32)
    sparks.Acceleration = v(3, -6, 0)
    sparks.Rate = 0
    sparks.Parent = mouth
    local pale = Color3.fromRGB(255, 214, 138)
    local lastHeat, lastScale, burst, awake = nil, 0, 4, false
    local function stepLava(t)
        local scale = grown * peak.k
        if math.abs(scale / lastScale - 1) > .004 then
            lastScale = scale
            mouth.Position = v(0, 84, 0) * scale - refs.home * peak.k
            plume.Size = NumberSequence.new(14 * scale, 43 * scale)
            plume.Speed = NumberRange.new(9 * scale, 13 * scale)
            sparks.Speed = NumberRange.new(12 * scale, 21 * scale)
        end
        for _, g in glints do
            local u = (t * .046 + g.phase) % 1 * (#g.row - 1)
            local j = math.floor(u) + 1
            local from, to = g.row[j], g.row[j + 1]
            local start = v(from[1], from[2], from[3])
            local way = v(to[1], to[2], to[3]) - start
            local wide = math.min(1.2, from[4] * .5) * scale
            g.part.Size = v(wide, math.min(3.1, way.Magnitude * .78) * scale, wide * .72)
            g.part.Transparency = 1 - .65 * math.sin(math.pi * u / (#g.row - 1)) ^ .43
            local at = foot * ((start + way * (u % 1) + v(0, .14, 0)) * grown)
            ctx.put(g.part, cf(far(at)) * foot.Rotation * CFrame.lookAlong(Vector3.zero, way) * CFrame.Angles(-math.pi / 2, 0, 0))
        end
        ctx.put(refs.crater, cf(far(v(table.unpack(Data.Crater)) + v(0, 6 * grown, 0))))
        local heat = ctx.pulse
        -- A pulse of the crater throws a real burst, together with the birds and the low sound.
        if heat > .5 and not awake then
            sparks:Emit(ctx.level == 3 and 8 or 26)
            plume:Emit(9)
        elseif t > burst then
            burst = t + 11 + 4 * math.sin(t)
            sparks:Emit(9)
            plume:Emit(4)
        end
        awake = heat > .5
        local level = math.round((.12 * math.sin(t * .7) + heat) * 24) / 24
        if level ~= lastHeat then
            lastHeat = level
            refs.lava.Color = Art.Feed:Lerp(Art.LavaCore, math.clamp(.52 + 1.2 * level, 0, 1)):Lerp(pale, math.clamp(heat, 0, 1))
            refs.light.Brightness = 2 + 3 * level
            refs.light.Range = 60
        end
    end

    -- Palms: a gust passes over the island and takes one crown after the other along.
    local function stepPalms(t)
        local reach = ({260, 170, 90})[ctx.level]
        for part, p in palms do
            local away = (p.top - ctx.eye).Magnitude
            if away > reach then continue end
            local g = ctx.gust(p.top)
            local lean = (.02 + .018 * math.sin(t * .9 + p.phase) + g * (.16 + .035 * math.sin(t * 6.3 + p.phase))) * ctx.calm
            local twist = (.02 * math.sin(t * .6 + p.phase * 2) + g * .05 * math.sin(t * 4.1 + p.phase)) * ctx.calm
            ctx.set(part, cf(p.top) * CFrame.fromAxisAngle(tilt, lean) * CFrame.Angles(0, twist, 0) * p.rest)
        end
    end

    local work, core
    local slats = {}
    for i = 1, 4 do
        local slat = Instance.new("Part")
        slat.Name = "BeltSlat"
        slat.Anchored = true
        slat.CanCollide, slat.CanTouch, slat.CanQuery, slat.CastShadow = false, false, false, false
        slat.Size = v(.34, .12, 3.3)
        slat.Color = Art.Build
        slat.Material = Enum.Material.SmoothPlastic
        slat.Transparency = 1
        slat.Parent = folder
        slats[i] = slat
    end
    local burst = 0
    local travel = 0
    -- Belt, press and steam follow the real batch: NextAt is the moment the portion lands on the tray.
    local function stepMachine(dt)
        local busy = MyPlot.value("Status") == "Processing"
        local due = MyPlot.value("NextAt") or 0
        local left = due - workspace:GetServerTimeNow()
        local belt = C.belt(MyPlot.value("Speed") == true)
        local onBelt = busy and left > 0 and left <= belt
        work = busy
        local modules = ctx.modules()
        local processor = modules and modules:FindFirstChild("Processor")
        if onBelt then
            travel += dt * 5.2 / belt
            if burst ~= due then
                burst = due
                local vent = processor and processor:FindFirstChild("PressSteam")
                local emitter = vent and vent:FindFirstChildOfClass("ParticleEmitter")
                if emitter and (vent.Position - ctx.camera).Magnitude < 160 then emitter:Emit(ctx.level == 3 and 5 or 11) end
            end
        end
        local vent = processor and processor:FindFirstChild("CoreSteam")
        core = vent and vent:FindFirstChildOfClass("ParticleEmitter")
        if core and core.Enabled ~= busy then core.Enabled = busy end
        for i, slat in slats do
            slat.Transparency = processor and 0 or 1
            ctx.set(slat, cf(-62.2 + (travel + i * 1.3) % 5.2, 1.5, 14))
        end
    end

    -- Horizon: far decor stands nearer and smaller, on the line between the camera and its real place.
    local arranged = -1
    local function stepFar(t)
        local eye = ctx.camera
        if t - arranged > .12 or arranged < 0 then
            World.arrange(refs.far, eye, arranged < 0 and 1 or .3)
            arranged = t
        end
        for _, g in refs.far do
            local shift = if g.drift then breeze * 46 * math.sin(t * .012 + g.drift) else Vector3.zero
            local k = World.shrink(g, ((g.at + shift - eye) * v(1, 0, 1)).Magnitude)
            local resize = math.abs(k / g.k - 1) > .004
            -- Size and place change together, so nothing drifts from its outline.
            if resize then g.k = k end
            for _, f in g.parts do
                if resize then f.part.Size = f.size * k end
                ctx.put(f.part, f.home.Rotation + eye + (f.home.Position + shift - eye) * g.k)
            end
        end
    end
    local function stepBuoy(t)
        local float = cf(0, Layout.Water.Sea + .16 * math.sin(t * 1.1), 0) * CFrame.Angles(math.sin(t * .8) * .05, 0, math.sin(t * 1.3) * .04)
        for _, p in refs.buoy do ctx.put(p.part, float * p.at) end
    end

    local function step(t, dt)
        for part, p in tides do ctx.set(part, p.rest + v(0, p.reach * math.sin(t * .55), 0)) end
        for part, p in boats do
            ctx.set(part, p.rest * cf(0, ctx.tide + math.sin(t * 1.1) * p.reach, 0) * CFrame.Angles(math.sin(t * .8) * .03, math.sin(t * .37) * .018, math.sin(t * 1.3) * .016))
        end
        stepFar(t)
        stepBuoy(t)
        stepWaves(t)
        stepCrests(dt)
        stepFalls(t)
        stepLava(t)
        stepPalms(t)
        stepMachine(dt)
        for part, p in wheels do
            if p.work and not work then continue end
            if (p.rest.Position - ctx.eye).Magnitude > 150 then continue end
            p.a = (p.a + p.speed * dt) % tau
            ctx.set(part, p.rest * if p.flat then CFrame.Angles(0, p.a, 0) else CFrame.Angles(0, 0, p.a))
        end
        -- Antennas look for another heading, each at its own pace, and stand still in between.
        for part, p in dishes do
            local u = (t - p.start) / p.turn
            if u > 1 + p.hold / p.turn then
                p.from, p.to = p.to, math.rad(rng:NextNumber(-65, 65))
                p.turn = 1.2 + math.abs(p.to - p.from) * 2.4
                p.start, p.hold, u = t, rng:NextNumber(3, 9), 0
            end
            ctx.set(part, cf(p.foot) * CFrame.Angles(0, p.from + (p.to - p.from) * smooth(u), 0) * p.rest)
        end
    end
    return step
end
