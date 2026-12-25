-- Who lives and works on the island: two researchers, an inspection drone, a research boat, gulls and
-- a school of fish. They follow fixed routes, never touch the player and never carry real portions.
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local Layout = require(shared.Layout)
local Data = require(shared.Archipelago)
local Art = require(shared.ArtTokens).Color
local World = require(script.Parent.World)
local Pieces = require(script.Parent.Pieces)
local Path = require(script.Parent.Path)
local Routes = require(script.Parent.Routes)
local v, cf, rot = Vector3.new, CFrame.new, CFrame.Angles
local tau = math.pi * 2

local function smooth(u)
    u = math.clamp(u, 0, 1)
    return u * u * (3 - 2 * u)
end
local function wrap(a) return (a + math.pi) % tau - math.pi end
-- Heading for a mesh whose nose is its -Z.
local function heading(way) return math.atan2(-way.X, -way.Z) end
local function show(parts, visible)
    local alpha = visible and 0 or 1
    for _, p in parts do
        if p.part.Transparency ~= alpha then p.part.Transparency = alpha end
    end
end

return function(ctx)
    local folder, plot, rng = ctx.folder, ctx.plot, ctx.rng
    local Cast = {}
    local function piece(name, scale)
        local part, offset = World.mesh(folder, name, scale)
        return {part = part, offset = offset}
    end
    local function set(p, at) ctx.set(p.part, at * p.offset) end

    -- Researchers ----------------------------------------------------------------
    -- People from the same kit as the residents of the attacked places. A piece hangs on the joint it turns around and
    -- knows the way from there to its own middle. The kit looks along +Z, everything here along -Z.
    local HIP, NECK, SHOULDER, ELBOW = v(0, 2.448, .06), v(0, 4.266, .071), v(.562, 4.094, .143), v(-.052, -.999, .014)
    local LEFT = v(-1, 1, 1)
    local about = rot(0, math.pi, 0)
    local function limb(name)
        local art = game.ReplicatedStorage:FindFirstChild("FacilityArt")
        local source = art and art:FindFirstChild(name)
        local part = if source then source:Clone() else Instance.new("Part")
        part.Name = name
        part.Anchored = true
        part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
        if not source then part.Transparency = 1 end
        part.Parent = folder
        return {part = part, offset = about * (part:GetAttribute("Offset") or CFrame.identity)}
    end
    local function bone(name)
        local part, offset = Pieces.make(name, 1)
        part.Parent = folder
        return {part = part, offset = about * cf(offset)}
    end
    -- arms: how the hands hold what they carry. {lift of the upper arm, bend of the elbow, turn of the lower arm inwards}, right and left.
    local function person(name, item, arms)
        local p = {body = limb(name .. "_Body"), head = limb(name .. "_Head"), item = piece(item), arms = {}, yaw = nil, nod = 0, turn = 0, reach = 0}
        for i, side in {"R", "L"} do
            p.arms[i] = {upper = bone(name .. "_Upper_" .. side), fore = bone(name .. "_Fore_" .. side), hold = arms[i], side = i == 1 and Vector3.one or LEFT}
        end
        return p
    end
    -- Eases towards the wished pose; the wish may change at any moment.
    local function pose(p, dt, at, yaw, headYaw, nod, reach, sway)
        local k = 1 - math.exp(-5 * dt)
        p.yaw = p.yaw and p.yaw + wrap(yaw - p.yaw) * k or yaw
        p.turn += (math.clamp(wrap(headYaw), -1.2, 1.2) - p.turn) * k
        p.nod += (nod - p.nod) * k
        p.reach += (reach - p.reach) * k
        local body = cf(at) * rot(0, p.yaw, 0) * rot(0, 0, sway or 0)
        set(p.body, body * cf(HIP))
        set(p.head, body * cf(NECK) * rot(0, p.turn, 0) * rot(p.nod, 0, 0))
        local hands = {}
        for i, a in p.arms do
            local lift, bend, inward = table.unpack(a.hold)
            local move = i == 1 and p.reach or p.reach * a.hold[4]
            local upper = body * cf(SHOULDER * a.side) * rot(lift + move, 0, 0)
            local fore = upper * cf(ELBOW * a.side) * rot(0, inward * a.side.X, 0) * rot(bend, 0, 0)
            set(a.upper, upper)
            set(a.fore, fore)
            hands[i] = fore * cf(0, -1.28, 0)
        end
        return body, hands[1], hands[2]
    end
    local function toward(from, to) return heading(to - from) end

    -- One scans the crates of the last boat, first on the jetty of the bay and later on the quay.
    local keeper = person("LabKeeper", "Scanner", {{.25, 1.15, .1}, {.06, .22, 0, -.3}})
    local line = Instance.new("Part")
    line.Name = "ScanLine"
    line.Anchored = true
    line.CanCollide, line.CanTouch, line.CanQuery, line.CastShadow = false, false, false, false
    line.Material = Enum.Material.Neon
    line.Color = Color3.fromRGB(0, 191, 220)
    line.Size = v(.1, 2.3, 2.7)
    line.Transparency = 1
    line.Parent = folder
    local spots = {
        {crates = {v(66.4, -1.15, 11.4), v(71.6, -1.15, 11.4)}, stand = v(0, 0, 3.2), sea = v(110, 0, 60)},
        {crates = {v(69, 0, 44), v(75.4, 0, 44)}, stand = v(0, 0, -3), sea = v(96, 0, 120)},
    }
    local job = {crate = 1, start = 0, at = nil, spot = nil}
    local WALK, SCAN, REST = 2.6, 6.4, 5.5
    local function stepKeeper(t, dt)
        local spot = spots[(plot:GetAttribute("ModuleGrounds") or 1) >= 2 and 2 or 1]
        local crate = spot.crates[job.crate]
        local goal = crate + spot.stand
        if job.spot ~= spot then job.spot, job.at, job.from, job.start = spot, goal, goal, t end
        local u = t - job.start
        local walking = (goal - job.from).Magnitude > .1 and u < WALK
        job.at = job.from:Lerp(goal, smooth(u / WALK))
        local yaw = if walking then toward(job.from, goal) else toward(goal, crate)
        local headYaw, nod, reach, sway = 0, -.28, -.15, 0
        local scan = u - WALK
        local sweep
        if walking then
            nod, sway = 0, math.sin(t * 9) * .045
        elseif scan < SCAN then
            reach = .5 + .12 * math.sin(scan * 2.2)
            nod = -.45
            sweep = scan > .5 and scan < SCAN - .4 and (.5 - .5 * math.cos((scan - .5) / (SCAN - .9) * tau * 2)) or nil
        else
            -- Done: looks up at whatever passes, or out to sea.
            local look = ctx.passing or spot.sea
            headYaw, nod = toward(job.at, look) - yaw, ctx.passing and .3 or .05
            if scan > SCAN + REST then job.crate, job.from, job.start = job.crate % #spot.crates + 1, goal, t end
        end
        local _, hand = pose(keeper, dt, job.at, yaw, headYaw, nod, reach, sway)
        set(keeper.item, hand * rot(-1.45, 0, 0) * cf(0, .12, .1))
        line.Transparency = sweep and .35 or 1
        if sweep then ctx.set(line, cf(crate + v(-1.95 + 3.9 * sweep, 1.05, 0))) end
    end

    -- The other one keeps an eye on the nest, tablet in hand, east of the egg and off the feeding route.
    local nurse = person("LabScientist", "Tablet", {{.06, 1.5, .22}, {.12, 1.35, .35, .2}})
    local HERE = v(29.6, 0, 12.4)
    local surprise = -100
    local nextLook, lookUntil = 6, 0
    function Cast.hatched() surprise = ctx.t end
    local function stepNurse(t, dt)
        local egg = Layout.Egg.Position
        local kaiju = ctx.kaiju()
        local yaw = toward(HERE, egg) + .12 * math.sin(t * .23)
        local headYaw, nod, reach = 0, -.42, .16
        local typing = math.sin(t * 5.2) > .2 and math.sin(t * .8) > -.3
        if t - surprise < 9 then
            -- The egg really opened: up from the tablet, and follow the hatchling.
            local target = kaiju or egg
            yaw = toward(HERE, target)
            nod, reach = .02, .5
        elseif t < lookUntil then
            local target = ctx.passing or kaiju or egg
            headYaw, nod = toward(HERE, target) - yaw, if ctx.passing then .35 else .08
        else
            if typing then reach += .07 * math.sin(t * 13) end
            if t > nextLook then nextLook, lookUntil = t + rng:NextNumber(6, 11), t + rng:NextNumber(1.8, 3) end
        end
        local body, _, palm = pose(nurse, dt, HERE, yaw, headYaw, nod, reach, .012 * math.sin(t * .9))
        -- It lies on the left palm, the right hand types.
        set(nurse.item, body.Rotation * rot(.4, 0, 0) + palm.Position + body:VectorToWorldSpace(v(.06, .16, -.08)))
    end

    -- Inspection drone --------------------------------------------------------------
    local drone = piece("Drone", .7)
    local rotors = {}
    for i, p in Data.Rotors do rotors[i] = {piece = piece("Rotor", .7), at = v(table.unpack(p)) * .7} end
    local home = Layout.Anchors.DronePad + v(0, 1.3, 0)
    local paths = {}
    for name, points in Routes.Drone do paths[name] = Path.new(points) end
    -- The city lies in another direction from every island: the last stretch follows from the slot.
    local out, back = Routes.toCity(ctx.origin)
    paths.City, paths.CityHome = Path.new(out), Path.new(back)
    -- {path, studs per second, seconds to hover at the end, what it looks at there}
    local rounds = {
        Falls = {{"Falls", 11, 4, v(71, 14, -62)}, {"FallsHome", 11, 0}},
        Quay = {{"Quay", 15, 3.4, v(19, -3, 74)}, {"QuayHome", 15, 0}},
        City = {{"City", 27, 1}, {"CityHome", 27, 0}},
    }
    local flight
    local fly = {at = home, yaw = math.pi, pitch = 0, roll = 0, power = 0, spin = 0}
    function Cast.launch(name)
        if flight then return false end
        flight = {name = name, legs = rounds[name], leg = 1, start = ctx.t, pre = 1.1}
        return true
    end
    function Cast.flying() return flight ~= nil end
    -- Once an attack starts nobody follows the drone to the city any more: it is simply back on its pad.
    function Cast.land()
        if flight and flight.name == "City" then flight = nil end
    end
    local function stepDrone(t, dt)
        local target, yaw, speed = home, fly.yaw, 0
        if flight then
            local leg = flight.legs[flight.leg]
            local path = paths[leg[1]]
            local time = path.length / leg[2] * 1.4
            local u = (t - flight.start - (flight.pre or 0)) / time
            target = path:at(path.length * smooth(u))
            if u > 0 and u < 1 then
                local _, way = path:at(path.length * smooth(u))
                speed = 6 * u * (1 - u) / 1.5
                if speed > .1 then yaw = heading(way) end
            elseif u >= 1 then
                if leg[4] then yaw = toward(target, leg[4]) end
                if t - flight.start - (flight.pre or 0) > time + leg[3] then
                    if flight.legs[flight.leg + 1] then flight.leg, flight.start, flight.pre = flight.leg + 1, t, nil
                    else flight = nil end
                end
            end
        end
        local k = 1 - math.exp(-3.2 * dt)
        local swing = wrap(yaw - fly.yaw)
        fly.yaw += swing * k
        fly.pitch += (-.2 * speed - fly.pitch) * k
        fly.roll += (math.clamp(swing, -.35, .35) * speed - fly.roll) * k
        fly.power += ((flight and 1 or 0) - fly.power) * (1 - math.exp(-2.4 * dt))
        fly.spin += dt * 34 * fly.power
        local hover = flight and v(math.sin(t * 1.3) * .16, math.sin(t * 2.1) * .2, math.cos(t * 1.1) * .16) or Vector3.zero
        fly.at = target + hover * math.min(1, (target - home).Magnitude / 6)
        local at = cf(fly.at) * rot(0, fly.yaw, 0) * rot(fly.pitch, 0, fly.roll)
        set(drone, at)
        for i, r in rotors do set(r.piece, at * cf(r.at) * rot(0, fly.spin * (i % 2 == 0 and 1 or -1) + i, 0)) end
        ctx.drone = flight and fly.at or nil
    end

    -- Research boat ----------------------------------------------------------------
    local skiff = piece("Skiff")
    local sea = Path.new(Routes.Skiff)
    local wake = Instance.new("Trail")
    for i, x in {-1.9, 1.9} do
        local hook = Instance.new("Attachment")
        hook.Position = skiff.offset:PointToObjectSpace(v(x, .36, 6.4))
        hook.Parent = skiff.part
        wake["Attachment" .. i - 1] = hook
    end
    wake.Color = ColorSequence.new(Art.Foam)
    wake.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, .25), NumberSequenceKeypoint.new(.35, .55), NumberSequenceKeypoint.new(1, 1)})
    wake.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, .9), NumberSequenceKeypoint.new(1, 3.4)})
    wake.Lifetime = 5.5
    wake.MinLength = 1.5
    wake.LightInfluence = 1
    wake.Enabled = false
    wake.Parent = skiff.part
    show({skiff}, false)
    local trip
    function Cast.sail()
        if trip then return false end
        trip = 0
        return true
    end
    function Cast.sailing() return trip ~= nil end
    ctx.skiff = skiff.part
    local function stepSkiff(t, dt)
        if not trip then return end
        trip += dt * 27
        if trip >= sea.length then
            trip = nil
            wake.Enabled = false
            ctx.sailor = nil
            show({skiff}, false)
            return
        end
        local at, way = sea:at(trip)
        local _, later = sea:at(trip + 14)
        local lean = math.clamp(wrap(heading(later) - heading(way)), -.5, .5)
        ctx.put(skiff.part, cf(at + v(0, .1 * math.sin(t * 1.7), 0)) * rot(0, heading(way), 0) * rot(.035 + .03 * math.sin(t * 2.3), 0, lean * .28) * skiff.offset)
        show({skiff}, trip > 20 and trip < sea.length - 12)
        wake.Enabled = trip > 24 and trip < sea.length - 40
        ctx.sailor = at
    end

    -- Gulls ----------------------------------------------------------------------------
    local flock = {}
    for i = 1, 5 do
        flock[i] = {body = piece("Gull", 1.35), left = piece("GullWing", 1.35), right = piece("GullWing", 1.35), delay = (i - 1) * 9 + rng:NextNumber(0, 5),
            side = v(rng:NextNumber(-5, 5), rng:NextNumber(-2.4, 2.4), rng:NextNumber(-5, 5)), beat = rng:NextNumber(0, tau)}
        show({flock[i].body, flock[i].left, flock[i].right}, false)
    end
    local coast, startled = Path.new(Routes.Gulls), Path.new(Routes.Startled)
    local pass
    function Cast.gulls(scared)
        if pass and not scared then return false end
        pass = {path = scared and startled or coast, start = ctx.t, speed = scared and 30 or 25, scared = scared, count = ({5, 3, 0})[ctx.level]}
        return true
    end
    function Cast.gliding() return pass ~= nil end
    local function stepGulls(t)
        if not pass then return end
        local active = false
        for i, g in flock do
            local s = (t - pass.start) * pass.speed - g.delay * (pass.scared and .8 or 2.4)
            local alive = i <= pass.count and s > 0 and s < pass.path.length
            show({g.body, g.left, g.right}, alive)
            active = active or (i <= pass.count and s < pass.path.length)
            if not alive then continue end
            local at, way = pass.path:at(s)
            local _, later = pass.path:at(s + 10)
            local lean = math.clamp(wrap(heading(later) - heading(way)), -.6, .6)
            local body = cf(at + g.side + v(0, .5 * math.sin(t * .9 + g.beat), 0)) * rot(0, heading(way), 0) * rot(0, 0, lean)
            -- A few beats, then a glide.
            local beating = pass.scared or math.sin(t * .8 + g.beat) > -.1
            local flap = if beating then .62 * math.sin(t * 9.5 + g.beat) + .12 else .16 + .03 * math.sin(t * 2)
            set(g.body, body)
            set(g.right, body * cf(.18, .16, 0) * rot(0, 0, flap))
            -- The left wing is the right one turned over its own length.
            set(g.left, body * cf(-.18, .16, 0) * rot(0, 0, -flap) * rot(0, 0, math.pi))
            if i == 1 then ctx.gull = at end
        end
        if not active then pass, ctx.gull = nil, nil end
    end

    -- Fish --------------------------------------------------------------------------------
    local school = {}
    for i = 1, 9 do
        school[i] = {fish = piece("Fish", rng:NextNumber(1.2, 1.7)), back = (i - 1) * 1.5 + rng:NextNumber(0, 1), side = rng:NextNumber(-2, 2), deep = rng:NextNumber(-.4, .4), beat = rng:NextNumber(0, tau)}
    end
    local round = Path.new(Routes.Fish, true)
    local function stepFish(t)
        local count = if (ctx.eye - v(0, 0, 76)).Magnitude > 150 then 0 else ({9, 5, 0})[ctx.level]
        for i, f in school do
            show({f.fish}, i <= count)
            if i > count then continue end
            local s = t * 3.1 + 2.2 * math.sin(t * .21) - f.back
            local at, way = round:at(s)
            local across = v(way.Z, 0, -way.X) * (f.side + .6 * math.sin(t * .7 + f.beat))
            set(f.fish, cf(at + across + v(0, f.deep, 0)) * rot(0, heading(way) + .22 * math.sin(t * 7 + f.beat), 0))
        end
    end

    function Cast.step(t, dt)
        stepDrone(t, dt)
        stepSkiff(t, dt)
        stepGulls(t)
        stepFish(t)
        -- Something worth looking at, for researchers and for Voltide.
        ctx.passing = ctx.drone or ctx.gull
        stepKeeper(t, dt)
        stepNurse(t, dt)
    end
    return Cast
end
