--!nocheck
-- (Too many small closures for the type checker: it gives up on this file. Names and syntax are still checked.)
-- The fight as you see, hear and feel it: muzzle fire, tracers and rockets, wrecks, and above all what a hit does to the
-- Kaiju. It only draws what the server has decided. Nothing here moves a body, changes a number or delays a hit.
--   start(s)            when a raid begins, s is the round of Rampage.client
--   event(s, op, ...)   the same messages the round gets
--   step(s, dt)         once a frame, before the pose. Returns true while the body should hold its pose for an instant
--   flinch(s, pose)     adds the stagger to the pose; place(s) the push to where the body is drawn
--   camera(s, cam, dt)  shake and punch, after the camera has its place
--   unit(s, u)          where DefenseView should draw an enemy: a CFrame on top of its place
-- With "reduce motion" on there is no shake, no push of the lens, no held pose and no flash over the body.
local Gui, Input = game:GetService("GuiService"), game:GetService("UserInputService")
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local C = require(shared.RampageConfig)
local D = require(shared.DefenseConfig)
local Art = require(shared.ArtTokens).Color
local debris = require(script.Parent.Breakage)
local Pool, Sound, Arms = require(script.Pool), require(script.Sound), require(script.Arms)
local Army, Troops, Sky = require(script.Parent.Army), require(script.Troops), require(script.Sky)
local v, cf, rot = Vector3.new, CFrame.new, CFrame.Angles
local up = Vector3.yAxis
-- Speed: of the clock of all this. A test sets it to 0 to look at one moment. Current: the round that is drawn.
-- Calm: true tries out "reduce motion" without changing the setting of the device.
local Battle = {Speed = 1, Calm = false}

local white, amber, orange, ember = Art.Paper, Art.LavaCore, Art.Feed, Art.Lava
local soot, smoke, ash = Art.Ink, Art.Hull, Art.Shelf
local dust, clay = Art.Sand:Lerp(Art.Shelf, .35), Art.Clay
local rng = Random.new()
local function around(r) return rng:NextUnitVector() * r end

function Battle.start(s)
    local folder = Instance.new("Folder")
    folder.Name = "Battle"
    folder.Parent = s.world
    local b = {now = 0, queue = {}, rockets = {}, marks = {}, wrecks = {}, meshes = {}, trauma = 0, punch = 0, pain = 0, hold = 0,
        lean = Vector3.zero, leaning = Vector3.zero, push = Vector3.zero, pushing = Vector3.zero, step = 0, smoke = 0, voice = 0, growl = 0}
    b.density = if Input.TouchEnabled and not Input.MouseEnabled then .55 else 1
    b.pool, b.sound = Pool.new(folder, b.density), Sound.new(folder)
    b.k = math.sqrt(s.form.Height / 26)
    -- The plates a hit can land on: large and visible ones.
    for _, part in s.actor:GetDescendants() do
        if part:IsA("MeshPart") and part.Transparency < 1 and part.Size.Magnitude > s.form.Height * .09 then table.insert(b.meshes, part) end
    end
    b.flash = Instance.new("Highlight")
    b.flash.FillColor, b.flash.OutlineColor = amber, white
    b.flash.FillTransparency, b.flash.OutlineTransparency = 1, 1
    b.flash.DepthMode, b.flash.Enabled = Enum.HighlightDepthMode.Occluded, false
    b.flash.Adornee, b.flash.Parent = s.actor, folder
    s.battle, Battle.Current = b, s
    b.troops, b.sky = Troops.new(s, folder), Sky.new(s, folder)
end
local function after(b, wait, act) table.insert(b.queue, {at = b.now + wait, act = act}) end
local function shake(s, amount, at)
    local b = s.battle
    if at then amount *= math.clamp(1.25 - (at - C.Origin - s.pos).Magnitude / 110, .15, 1) end
    b.trauma = math.min(1, b.trauma + amount)
end
local function center(s) return C.Origin + s.pos + v(0, s.form.Height * .5, 0) end

-- ---- pieces that several effects share --------------------------------------------------------------------------
local function sparks(b, at, dir, n, size, color, reach)
    for _ = 1, b.pool.count(n) do
        local way = (dir + around(.85)).Unit
        b.pool.add("Streak", {at = at + way * size, size = v(.26, .26, 2.1) * size, grow = .3, life = rng:NextNumber(.16, .42), speed = way * rng:NextNumber(.5, 1) * reach,
            drag = 3, fall = 22, color = rng:NextNumber() < .3 and white or color, cool = orange, face = way, stay = .45})
    end
end
local function plume(b, at, n, size, color, rise, life, wait)
    for _ = 1, b.pool.count(n) do
        b.pool.add("Puff", {at = at + around(size * .45), size = size * rng:NextNumber(.35, .6), grow = 2.1, life = life * rng:NextNumber(.75, 1.2), wait = (wait or 0) * rng:NextNumber(),
            speed = around(size * .7) * v(1, .3, 1) + up * rise * rng:NextNumber(.7, 1.3), drag = 1.5, color = color, cool = color:Lerp(ash, .35), clear = .12, stay = .25, spin = .8})
    end
end
-- Fire that turns into smoke. The heart glows longest; the flames around it glow while they are small and then show their
-- facets, and dark smoke is already between them, so it reads as a blast and not as one orange lump.
local function fireball(b, at, n, size, life)
    n = b.pool.count(n * 1.5)
    for i = 1, n do
        local way = around(1) * v(1, .8, 1) + up * .3
        local heart, dark = i % 3 == 1, i % 4 == 0
        b.pool.add("Puff", {at = at + way * size * (heart and .08 or .26), size = size * (heart and rng:NextNumber(.3, .42) or rng:NextNumber(.24, .46)), grow = heart and 1.5 or 1.9,
            life = life * (heart and .6 or rng:NextNumber(.8, 1.35)), speed = way * size * (heart and 1.2 or rng:NextNumber(2.4, 4.4)), drag = 5.5, spin = 3,
            color = heart and white or dark and smoke or i % 2 == 0 and orange or amber, cool = heart and amber or dark and soot or i % 2 == 0 and soot or ember,
            hot = heart and .75 or not dark and rng:NextNumber(.26, .42) or nil, stay = .4})
    end
end
local function ring(b, at, radius, color, life)
    b.pool.add("Ring", {at = v(at.X, C.Origin.Y + .45, at.Z), size = v(radius * .4, .35, radius * .4), grow = 5, life = life, color = color, cool = color, clear = color == dust and .62 or .1, stay = .1})
end
local function chips(b, at, dir, n, size, color, reach)
    for _ = 1, b.pool.count(n) do
        local way = (dir + around(.8) + up * .5).Unit
        b.pool.add("Chip", {at = at, size = v(rng:NextNumber(.5, 1.2), rng:NextNumber(.25, .6), rng:NextNumber(.6, 1.5)) * size, grow = .8, life = rng:NextNumber(.7, 1.25),
            speed = way * reach * rng:NextNumber(.5, 1.1), fall = 70, color = color, stay = .7, spin = 11})
    end
end
local function zigzag(b, from, to, color, width, life, wild)
    local last = from
    local n = math.clamp(math.floor((to - from).Magnitude / 6), 3, 9)
    for i = 1, n do
        local at = i == n and to or from:Lerp(to, i / n) + around(wild)
        b.pool.add("Streak", {at = (last + at) / 2, size = v(width, width, (at - last).Magnitude + width), life = life, color = color, cool = color, face = at - last, stay = .35})
        last = at
    end
end
-- A blast on the ground or in the air. size: studs of its fire.
local function blast(s, at, size, loud)
    local b = s.battle
    b.pool.add("Glow", {at = at, size = size * .7, grow = 1.6, life = .12, color = white, cool = amber})
    b.pool.light(at + up * 2, amber, size * 5, .4)
    fireball(b, at, 5 + size * .7, size * .8, .62)
    plume(b, at + up * size * .3, 2 + size * .35, size * .75, smoke, size * .8, 1.15, .16)
    sparks(b, at, up * .6, 5 + size, .35 + size * .05, amber, 26 + size * 4)
    ring(b, at, size * 1.7, amber, .4)
    b.sound.play(size > 11 and "BoomBig" or size > 5 and "Boom" or "Pop", at, loud or 1)
end

-- ---- what a hit does to the Kaiju -------------------------------------------------------------------------------
-- The plate that stands in the way of a shot, and the spot where it lands on it. The camera looks at the back of the
-- Kaiju, so a shot at the middle of its chest would never be seen: it goes for the edge of the body on the side of the shooter.
local function plate(s, from, high)
    local aim = C.Origin + s.pos + v(0, s.form.Height * high, 0)
    local right = workspace.CurrentCamera.CFrame.RightVector
    local side = (from - aim):Dot(right)
    if math.abs(side) < s.form.Height * .2 then side = rng:NextNumber() < .5 and -1 or 1 end
    aim += right * math.sign(side) * s.form.Height * .2
    local way = (aim - from).Unit
    local best, spot, score = nil, aim, math.huge
    for _, part in s.battle.meshes do
        if not part.Parent then continue end
        local half = part.Size * .42
        local near = part.CFrame:PointToObjectSpace(from + way * (part.Position - from):Dot(way))
        local at = part.CFrame * v(math.clamp(near.X, -half.X, half.X), math.clamp(near.Y, -half.Y, half.Y), math.clamp(near.Z, -half.Z, half.Z))
        local along = (at - from):Dot(way)
        local miss = (at - from - way * along).Magnitude
        if miss + along * .22 < score then best, spot, score = part, at, miss + along * .22 end
    end
    return best, spot - way * .3, way
end
-- power: of this blow. first: the one of a burst that carries the weight.
local function struck(s, from, power, first, high)
    local b = s.battle
    local part, at, way = plate(s, from, high or rng:NextNumber(.52, .78))
    local back = -way
    local size = b.k * (1.5 + power * 5.6)
    b.pool.add("Glow", {at = at + back * .6, size = size * .9, grow = 1.7, life = .1, color = white, cool = amber})
    sparks(b, at, back + up * .5, 5 + power * 17, (.7 + power * 1.3) * b.k, amber, 34 + power * 56)
    fireball(b, at + back * size * .35, 1 + power * 8, size * (.6 + power * .5), .55)
    chips(b, at, back, 1 + power * 11, (.7 + power * 1.3) * b.k, part and part.Color or smoke, 24 + power * 30)
    if part then
        -- A glowing dent that cools down and stays with the plate while the body moves.
        local spot = part.CFrame:PointToObjectSpace(at)
        b.pool.add("Chip", {at = spot, follow = part, size = v(.9, .45, .9) * size * .62, grow = .7, life = 1.6 + power * 1.8, color = amber, cool = soot, hot = .45, stay = .75, spin = 0})
        if power > .4 then table.insert(b.marks, {part = part, at = spot, till = b.now + 1 + power * 2.4, next = 0, size = size}) end
        if #b.marks > 5 then table.remove(b.marks, 1) end
    end
    if power < .5 then b.sound.play(first and "Pop" or "Ricochet", at, .6 + power) end
    if not first then return end
    b.pool.light(at + back * 3, amber, 20 + power * 40, .3)
    -- Stagger: the blow turns the body away from where it came from.
    local yaw = C.forward(s.yaw)
    local side = v(-yaw.Z, 0, yaw.X)
    local f = v(way:Dot(side), 0, way:Dot(yaw))
    b.leaning += v(f.Z, f.X * rng:NextNumber(.5, 1.1), -f.X) * power * 14
    b.pushing += v(way.X, 0, way.Z) * power * s.form.Height * 2
    b.pain = math.max(b.pain, power)
    b.heat = math.max(b.heat or 0, power)
    shake(s, .16 + power * .5)
    b.punch = math.max(b.punch, power * 4.5)
    if power >= .5 then
        b.sound.play("Clang", at, .8 + power * .4, 1.1 - power * .3)
        b.sound.play(power > .9 and "BoomBig" or "Boom", at, .7 + power * .4)
        -- Its own energy breaks out for a moment.
        for _ = 1, b.pool.count(1 + power * 3) do
            zigzag(b, at, at + (around(1) + back * .4).Unit * s.form.Height * rng:NextNumber(.22, .42), s.energy, .5 * b.k, rng:NextNumber(.14, .3), 1.6 * b.k)
        end
        after(b, .05, function() plume(b, at + back * 2, 2 + power * 3, size * .9, smoke, 5, 1.1) end)
    end
    if power >= .7 then
        b.hold = .055
        b.sound.play("Sub", at, .6 + power * .5)
        -- The feet brace: dust from under them.
        after(b, .09, function()
            local feet = C.Origin + s.pos + v(way.X, 0, way.Z) * s.form.Radius
            plume(b, feet, 4, 4 * b.k, dust, 2, .8)
            ring(b, feet, 8 * b.k, dust, .5)
        end)
    end
    if b.now > b.voice then
        b.voice = b.now + (power > .6 and 1.5 or 1.1)
        local big = power >= .95
        after(b, .08, function() b.sound.play(big and "Roar" or "Hurt", center(s), big and 1 or .5 + power * .6, 1.25 - s.form.Height * .01) end)
    end
end
-- It got away: the ground takes the blow.
local function missed(s, at, power, first)
    local b = s.battle
    local size = 1.4 + power * 4.6
    at = v(at.X, C.Origin.Y + .4, at.Z)
    chips(b, at, up * 1.4, 2 + power * 9, .5 + power * .9, clay, 18 + power * 22)
    plume(b, at, 1 + power * 4, size, dust, 5 + power * 5, .75)
    if not first then return end
    -- A fountain of earth: a narrow column that shoots up, slows down and falls back. The lowest clods are the biggest.
    local high = b.pool.count(3 + power * 6)
    for i = 1, high do
        local k = i / high
        b.pool.add("Puff", {at = at + around(size * .18) * v(1, 0, 1), size = size * (.72 - .34 * k), grow = 1.5, life = rng:NextNumber(.75, 1.05), speed = up * size * (1.5 + 7.5 * k) + around(size * .9) * v(1, 0, 1),
            fall = size * 11, drag = .6, color = i % 3 == 0 and dust or clay, cool = dust, stay = .6, spin = 4})
    end
    b.pool.add("Scorch", {at = at - up * .16, size = v(size * 1.5, .1, size * 1.5), life = 4, color = soot, clear = .35, stay = .5})
    ring(b, at, size * 1.8, dust, .4)
    if power >= .5 then
        fireball(b, at + up * size * .3, 2 + power * 3, size * .7, .45)
        b.pool.light(at + up * 3, amber, 18 + power * 30, .25)
    end
    b.sound.play(power > .6 and "Boom" or "Pop", at, .45 + power * .4)
    b.sound.play("Rocks", at, .3 + power * .4)
    shake(s, power * .3, at)
end

-- ---- enemies ----------------------------------------------------------------------------------------------------
local function muzzle(s, at, dir, power, color)
    local b = s.battle
    local size = 1 + power * 4
    b.pool.add("Glow", {at = at + dir * size * .3, size = size * .8, grow = 1.4, life = .075, color = white, cool = color})
    for i = 1, b.pool.count(3 + power * 4) do
        local way = i == 1 and dir or (dir * .7 + around(.75)).Unit
        local long = size * (i == 1 and 2.6 or rng:NextNumber(.9, 1.6))
        b.pool.add("Streak", {at = at + way * long / 2, size = v(size * .3, size * .3, long), life = .09, color = i == 1 and white or color, cool = orange, face = way})
    end
    if power > .3 then
        for i = 1, b.pool.count(2 + power * 5) do
            b.pool.add("Puff", {at = at, size = size * .5, grow = 2.4, life = rng:NextNumber(.5, .9), speed = (dir + around(.35)).Unit * size * (3 + i * 1.6), drag = 4, color = ash, clear = .25, stay = .15})
        end
        b.pool.light(at + dir, color, 14 + power * 34, .16)
    end
end
local function tracer(b, from, to, width, color, life)
    local way = to - from
    local long = math.min(way.Magnitude, 9 + width * 14)
    b.pool.add("Streak", {at = from + way.Unit * long / 2, size = v(width, width, long), life = life, speed = way.Unit * (way.Magnitude - long) / life, color = color, cool = color, face = way, stay = .9})
end
local function muzzles(u)
    local list, place = {}, u.m:GetPivot()
    if u.army then
        for i, at in u.army.muzzles do list[i] = if at.Parent then at.WorldPosition else place.Position + up * u.tall * .7 end
        return list
    end
    for i, at in u.arms.Muzzles do list[i] = place * at end
    return list
end
-- Fire of those who are only there to be seen: it sparkles on the hide of the Kaiju and does not hurt or shake it.
local function pepper(s, from, rocket, loud)
    local b = s.battle
    local to = center(s) + around(s.form.Height * .13)
    local way = (to - from).Unit
    to -= way * s.form.Radius * .8
    muzzle(s, from, way, rocket and .3 or .06, amber)
    tracer(b, from, to, rocket and .34 or .16, amber, rocket and .16 or .08)
    after(b, rocket and .15 or .07, function()
        sparks(b, to, -way, rocket and 5 or 2, rocket and .7 or .4, amber, 22)
        if rocket then
            fireball(b, to, 2, 2.4, .3)
            b.sound.play("Pop", to, .3, 1.2)
        end
    end)
    if rocket then b.sound.play("Launch", from, .3, 1.4) elseif loud ~= false then b.sound.play("Burst", from, .22, 1.5, .2) end
end
Troops.fire, Sky.fire, Sky.after = pepper, pepper, after
-- target: where it lands on the ground. hit: true when the server says it did damage.
local styles = {}
function styles.Burst(s, u, target, hit)
    local b, power = s.battle, u.arms.Power
    local n = u.arms.Rounds or 5
    for i = 1, n do
        after(b, (i - 1) * .042, function()
            if not u.m.Parent then return end
            local list = muzzles(u)
            local from = list[i % #list + 1]
            local to = hit and center(s) + around(s.form.Height * .1) or target + around(3) * v(1, 0, 1)
            muzzle(s, from, (to - from).Unit, .22 + power * .3, amber)
            tracer(b, from, to, .3 + power * .25, amber, .06)
            after(b, .05, function()
                if hit then struck(s, from, i == 1 and power or power * .4, i == 1) else missed(s, to, i == 1 and power or power * .4, i == 1) end
            end)
        end)
    end
    b.sound.play("Burst", muzzles(u)[1], .8 + power * .4, 1.1 - power * .3, .15 + n * .042)
end
function styles.Shell(s, u, target, hit)
    local b, power = s.battle, u.arms.Power
    for i, from in muzzles(u) do
        local to = hit and center(s) or target
        local way = (to - from).Unit
        muzzle(s, from, way, power, amber)
        tracer(b, from, to, .5 + power * .5, white, .06)
        if i == 1 then after(b, .05, function() if hit then struck(s, from, power, true) else missed(s, target, power, true) end end) end
        b.sound.play("Cannon", from, .7 + power * .3, 1.15 - power * .3)
    end
    -- The gun throws the vehicle back.
    u.kick = (u.kick or 0) + 2.2 * power
    plume(b, u.m:GetPivot().Position, 3, 3, dust, 1.5, .7)
end
function styles.Beam(s, u, target, hit)
    local b, power = s.battle, u.arms.Power
    local from = muzzles(u)[1]
    local to = hit and center(s) or target
    for i = 1, 3 do
        after(b, (i - 1) * .06, function()
            zigzag(b, from, to, i == 2 and white or Art.Lab, i == 2 and .35 or .8, .16, 3.4)
        end)
    end
    b.pool.add("Glow", {at = from, size = 2.4 + power * 3, grow = 1.6, life = .16, color = white, cool = Art.Lab})
    b.pool.light(from, Art.Lab, 34, .3)
    b.sound.play("Beam", from, .8 + power * .3)
    b.sound.play("Zap", to, .7)
    if hit then struck(s, from, power, true) else missed(s, target, power, true) end
end
-- The salvo left the tubes during the wind-up. Here it lands.
function styles.Rockets(s, u, target, hit)
    local b, power = s.battle, u.arms.Power
    local flying = u.salvo or {}
    u.salvo = nil
    for _, rocket in flying do rocket.claimed = true end
    local n = math.max(1, #flying)
    for i = 1, n do
        local rocket = flying[i]
        after(b, (i - 1) * .05, function()
            local from = rocket and rocket.at or muzzles(u)[1]
            if rocket then rocket.done = true end
            if hit then struck(s, from, i == 1 and power or power * .45, i == 1, rng:NextNumber(.35, .75))
            else missed(s, target + around(5) * v(1, 0, 1), i == 1 and power or power * .5, i == 1) end
        end)
    end
end
local FLIGHT = .62
local function launch(s, u, left)
    local b = s.battle
    local n = b.pool.count(u.arms.Salvo or 6)
    local list = muzzles(u)
    u.salvo = {}
    for i = 1, n do
        local from = list[i % #list + 1]
        local wait = (i - 1) * .035
        local rocket = {from = from, at = from, born = b.now + wait, lands = b.now + left, u = u,
            bend = up * rng:NextNumber(16, 26) + around(11) * v(1, .3, 1), trail = 0}
        table.insert(u.salvo, rocket)
        table.insert(b.rockets, rocket)
        after(b, wait, function()
            muzzle(s, from, (rocket.bend + around(1)).Unit, .5, amber)
            if i <= 2 then b.sound.play("Launch", from, .9) end
        end)
    end
end
local function fly(s, dt)
    local b = s.battle
    for i = #b.rockets, 1, -1 do
        local r = b.rockets[i]
        -- Its launcher is gone or changed its mind: it burns out in the air.
        local lost = not r.done and not r.claimed and (b.now > r.lands + .5 or not r.u.m.Parent or r.u.salvo == nil and b.now > r.lands)
        if r.done or lost then
            if r.part then r.part:Destroy() end
            if lost and b.now > r.born then plume(b, r.at, 2, 2, smoke, 2, .6) end
            table.remove(b.rockets, i)
            continue
        end
        if b.now < r.born then continue end
        if not r.part then
            r.part = Instance.new("Part")
            r.part.Name, r.part.Anchored, r.part.Size = "Rocket", true, v(.9, .9, 3.6)
            r.part.CanCollide, r.part.CanTouch, r.part.CanQuery, r.part.CastShadow = false, false, false, false
            r.part.Color, r.part.Material, r.part.Parent = Art.Rim, Enum.Material.SmoothPlastic, b.pool.folder
        end
        local e = r.u.data
        local to = e.target and (s.pos - e.target).Magnitude <= (e.radius or 0) and center(s) or C.Origin + (e.target or s.pos)
        local u = math.min(.94, (b.now - r.born) / math.max(.1, r.lands - r.born)) ^ 1.35
        local at = r.from:Lerp(to, u) + r.bend * math.sin(u * math.pi) * (1 - u * .4)
        local way = at - r.at
        if way.Magnitude > .02 then r.part.CFrame = CFrame.lookAt(at, at + way) end
        r.trail += dt
        if r.trail > .03 then
            r.trail = 0
            b.pool.add("Puff", {at = r.at, size = 1.5, grow = 2, life = .62, color = amber, cool = white, hot = .2, clear = .06, stay = .25, speed = around(1.5)})
            b.pool.add("Glow", {at = r.at, size = 2, grow = .5, life = .07, color = white, cool = orange})
        end
        r.at = at
    end
end

-- Takes an enemy that has just been destroyed away from DefenseView and lets it go out with a bang.
local function wreck(s, u)
    local b, weight = s.battle, u.arms.Weight
    local m = u.m
    s.tags[u.label] = nil
    u.label:Destroy()
    u.disk:Destroy()
    u.line:Destroy()
    local edge = u.m:FindFirstChildOfClass("Highlight")
    if edge then edge:Destroy() end
    u.salvo = nil
    local place = m:GetPivot()
    local at = place.Position
    local away = (u.pos - s.pos) * v(1, 0, 1)
    away = away.Magnitude > .1 and away.Unit or C.forward(s.yaw)
    local parts = {}
    local function fallen()
        if u.army then Army.loosen(m) end
        b.troops:blow(at, 6 + weight * 12, 24 + weight * 22)
    end
    for _, p in m:GetDescendants() do if p:IsA("BasePart") and p.Transparency < 1 then table.insert(parts, p) end end
    local function burst()
        fallen()
        -- The upper half flies off, the rest stays behind as a burning wreck.
        table.sort(parts, function(x, y) return x.Position.Y > y.Position.Y end)
        local loose = math.min(weight >= 1 and 14 or 5, math.ceil(#parts * .55))
        for i, p in parts do
            if not p.Parent then continue end
            p.Color = p.Color:Lerp(soot, .72)
            p.Material = Enum.Material.SmoothPlastic
            if i <= loose then debris.scatter(s, p, away * rng:NextNumber(6, 20) + around(10) * v(1, 0, 1), 14 + weight * 16)
            else p.CFrame = p.CFrame * rot(rng:NextNumber(-.14, .14), 0, rng:NextNumber(-.14, .14)) - v(0, .25, 0) end
        end
        table.insert(b.wrecks, {m = m, at = at, till = b.now + 2 + weight, next = 0, size = 2 + weight * 3})
    end
    if weight < 1 then
        blast(s, at + up * math.min(2.4, u.tall * .5), 5 + weight * 7, 1)
        if u.arms.Style == "Beam" then
            for _ = 1, 5 do zigzag(b, at + up * 6, at + around(15) * v(1, .4, 1) + up * 6, Art.Lab, .5, .3, 3) end
            b.sound.play("Zap", at, 1)
        end
        b.pool.add("Scorch", {at = at + up * .1, size = v(11, .1, 11), life = 4.5, color = soot, clear = .3, stay = .6})
        b.sound.play("Crash", at, 1)
        after(b, .35, function() b.sound.play("Scrap", at, .8) end)
        shake(s, .2 + weight * .35, at)
        if weight > .4 then b.hold = .04 end
        burst()
        return
    end
    -- A Guardian does not just fall over: it shorts out, sinks to its knees and then goes up.
    -- A modelled mech has a fall of its own; blocks only sag.
    local long = 1.15
    if u.army then
        long = u.army.clips.Defeat.Length - .1
        u.army.player:play("Defeat", .12)
        u.army.player.Rate = 1
        Army.tint(u.army, soot)
    end
    b.falling = {m = m, place = place, from = b.now, long = long, away = away, army = u.army}
    b.hold = .09
    shake(s, .35, at)
    b.sound.play("Clang", at, 1.2, .7)
    b.sound.play("Servo", at, 1.2, .6)
    for i = 0, 5 do
        after(b, i * long / 6, function()
            local spot = at + around(6) * v(1, .8, 1) + up * u.tall * rng:NextNumber(.3, .8) * (1 - i * .08)
            blast(s, spot, rng:NextNumber(3, 5.2), .8)
            zigzag(b, spot, at + up * 10 + around(7), Art.Build, .4, .22, 2)
            shake(s, .1, at)
        end)
    end
    after(b, long - .25, function() b.sound.play("Charge", at, 1.1, .9, .5) end)
    after(b, long, function()
        local heart = at + up * 7
        blast(s, heart, 19, 1.2)
        fireball(b, heart + up * 5, 9, 12, .95)
        plume(b, heart + up * 4, 9, 9, soot, 15, 1.9, .3)
        for i = 1, 3 do after(b, i * .07, function() ring(b, at, 15 + i * 13, i == 1 and white or amber, .55) end) end
        b.sound.play("Sub", at, 1.2, .8)
        b.sound.play("Collapse", at, 1.1)
        b.sound.play("Crash", at, 1.1, .8)
        after(b, .5, function() b.sound.play("Scrap", at, 1, .8) end)
        b.punch = 9
        shake(s, .95)
        b.pool.add("Scorch", {at = at + up * .1, size = v(26, .1, 26), life = 6, color = soot, clear = .25, stay = .6})
        b.falling = nil
        burst()
        after(b, .9, function() b.sound.play("Roar", center(s), 1.1, 1.2 - s.form.Height * .01) end)
    end)
end

-- A new enemy is dropped in from the air instead of being there all of a sudden.
local function arrive(s, u)
    local b, weight = s.battle, u.arms.Weight
    local long = weight >= 1 and .5 or .34
    u.drop = {from = b.now, long = long, height = weight >= 1 and 150 or 34}
    if weight >= 1 then b.sound.play("Launch", C.Origin + u.pos + up * 40, 1.2, .55) end
    after(b, long, function()
        if not u.m.Parent then return end
        local at = C.Origin + u.pos
        plume(b, at, 4 + weight * 9, 3 + weight * 6, dust, 2 + weight * 4, .8 + weight * .5)
        ring(b, at, 7 + weight * 22, dust, .5)
        chips(b, at, up, 3 + weight * 14, .5 + weight * .9, clay, 18 + weight * 22)
        b.sound.play("Crash", at, .3 + weight * .7, 1.1 - weight * .3)
        shake(s, .05 + weight * .65, at)
        if weight >= 1 then
            ring(b, at, 46, amber, .7)
            b.sound.play("Sub", at, 1.2)
            b.sound.play("BoomBig", at, 1.1)
            b.sound.play("Servo", at + up * 10, 1.2, .7)
            b.punch = 7
            shake(s, .2)
        end
    end)
end

function Battle.unit(s, u)
    local b = s.battle
    local lift, back = 0, -(u.kick or 0)
    local drop = u.drop
    if drop then
        local k = math.clamp((b.now - drop.from) / drop.long, 0, 1)
        if k >= 1 then u.drop = nil else lift = drop.height * (1 - k * k) end
    end
    local hurt = u.hurt or 0
    -- It rocks when it is hit and squats when it fires.
    return cf(math.sin(b.now * 70) * hurt * .5, lift, -back) * rot(-(u.kick or 0) * .06, 0, math.sin(b.now * 55) * hurt * .07)
end

-- ---- messages ---------------------------------------------------------------------------------------------------
function Battle.event(s, op, a, d, c, name)
    local b = s.battle
    if op == "Shot" then
        local u = s.foes[a]
        if not u then return end
        local target, damage = C.Origin + d, c
        if u.data.kind == "Guardian" and u.punching then
            -- The fist comes down.
            local at = damage > 0 and center(s):Lerp(C.Origin + u.pos + up * 12, .3) or target
            u.kick = -2.6
            ring(b, target, 20, amber, .45)
            plume(b, target, 6, 5, dust, 4, .9)
            b.sound.play("Clang", at, 1.3, .6)
            b.sound.play("Rocks", target, .8)
            if damage > 0 then struck(s, C.Origin + u.pos + up * u.tall * .75, .95, true, .6) else missed(s, target, .9, true) end
            return
        end
        styles[u.arms.Style](s, u, target, damage > 0)
    elseif op == "Strike" then
        local u = s.foes[a]
        if not u or d == 0 then return end
        local at = u.m:GetPivot().Position + up * u.tall * .6
        local back = (at - center(s)) * v(1, 0, 1)
        back = back.Magnitude > .1 and back.Unit or up
        u.hurt = 1
        if u.data.guarded then
            -- The shield takes most of it: that has to be seen.
            b.pool.add("Glow", {at = at, size = 9 + u.arms.Weight * 6, grow = 1.35, life = .26, color = Art.Lab, cool = Art.Lab, clear = .55})
            for _ = 1, 3 do zigzag(b, at + around(5), at + around(6), Art.Lab, .3, .18, 2) end
            b.sound.play("Zap", at, .8)
            return
        end
        sparks(b, at, back + up * .4, 12, .8, amber, 46)
        chips(b, at, back + up * .3, 4, .7, Art.Steel, 26)
        fireball(b, at, 2, 2.6, .35)
        b.sound.play("Clang", at, .9)
        shake(s, .1, at)
    elseif op == "Impact" then
        b.troops:strike(a, C.Origin + (name or s.pos))
        -- a: which attack, d: what it did to buildings, name: where the Kaiju stood.
        local at = C.Origin + (name or s.pos)
        if a == 2 then
            local spot = at + C.forward(s.angle) * C.Attacks[2].Range * s.form.Reach
            local wide = C.Attacks[2].Width * s.form.Reach
            ring(b, spot, wide * 1.15, dust, .6)
            for i = 1, b.pool.count(9) do
                local way = C.forward(i * .7 + rng:NextNumber(0, .4))
                b.pool.add("Puff", {at = spot + way * wide * .5 + up, size = 3 * b.k, grow = 2, life = rng:NextNumber(.5, .85), speed = way * wide * 1.7 + up * 3, drag = 3.4, color = dust, clear = .15, stay = .2})
            end
            chips(b, spot, up, 14, 1.1, clay, 40)
            b.sound.play("Sub", spot, .8)
            b.sound.play("Rocks", spot, .7)
            shake(s, .5)
            b.punch = math.max(b.punch, 3)
        elseif a == 3 then
            shake(s, .32)
            b.punch = math.max(b.punch, 3)
        elseif #d > 0 then shake(s, .1) end
        for i, hit in d do
            if hit.shield or i > 4 then continue end
            local site = s.zone.Sites[hit.id]
            local class = C.Classes[site[1]]
            local foot = C.Origin + v(site[2], 0, site[3])
            if hit.hp == 0 then
                plume(b, foot + up * 2, 3 + class[2] * .3, 3 + class[2] * .35, dust, 5, 1.3, .15)
                if class[4] > 5 then
                    b.sound.play("Collapse", foot, .5 + math.min(.5, class[4] * .03))
                    shake(s, math.min(.35, class[4] * .018), foot)
                end
            else plume(b, foot + up * class[4] * .5, 2, 2.6, dust, 3, .7) end
        end
    elseif op == "Level" and a >= 2 then
        local far = C.Origin + s.pos + C.forward(rng:NextNumber(0, 6)) * 120 + up * 20
        b.sound.play("Siren", far, .9, 1, 6.5)
        b.sky:alarm(a)
        if a >= 3 then after(b, 1.6, function() b.sound.play("Distant", far, 1) end) end
    end
end
-- DefenseView tells when an enemy is new and when it is gone.
function Battle.arrive(s, u, kind)
    u.arms = if u.army then Arms.Army[u.army.Name] else Arms[kind]
    u.walked, u.last = 0, u.pos
    arrive(s, u)
    if kind == "Light" or kind == "Heavy" then after(s.battle, .7, function() if u.m.Parent and s.foes[u.data.id] == u then s.battle.troops:land(u) end end) end
end
Battle.wreck = wreck

-- ---- every frame ------------------------------------------------------------------------------------------------
local function foes(s, dt)
    local b = s.battle
    for _, u in s.foes do
        local e, weight = u.data, u.arms.Weight
        if e.state ~= u.state then
            u.state = e.state
            if e.state == "Aim" then
                -- Its fist reaches less far than its rockets: that is how the message tells them apart.
                local wide = s.rules.Twist and s.rules.Twist.Radius or 1
                u.punching = e.kind == "Guardian" and (e.radius or 99) < (D.Kinds.Guardian.Punch.Radius + D.Kinds.Guardian.Radius) / 2 * wide
                u.launched = false
                if weight >= .5 then b.sound.play("Servo", u.m:GetPivot().Position, .5 + weight * .5, 1.2 - weight * .4) end
                if weight >= 1 and not u.punching then b.sound.play("Charge", u.m:GetPivot().Position, .8, .7, 1.7) end
            else u.salvo = e.state == "Recover" and u.salvo or nil end
        end
        u.kick = (u.kick or 0) * math.exp(-9 * dt)
        u.hurt = math.max(0, (u.hurt or 0) - dt * 5)
        if e.state == "Aim" and not u.punching then
            local left = math.max(0, e.remaining - (b.now - (u.seen or b.now)))
            if u.arms.Style == "Rockets" then
                if not u.launched and left <= FLIGHT then
                    u.launched = true
                    launch(s, u, left)
                end
            elseif weight >= .4 then
                -- Its muzzle heats up, more and more as the shot comes nearer.
                u.glow = (u.glow or 0) + dt
                if u.glow > .07 then
                    u.glow = 0
                    local color = u.arms.Style == "Beam" and Art.Lab or amber
                    local at = muzzles(u)[1]
                    b.pool.add("Glow", {at = at, size = .5 + 2.2 * math.clamp(1 - left / 1.4, 0, 1), grow = .6, life = .12, color = color, cool = white, clear = .15})
                    local way = around(5)
                    b.pool.add("Streak", {at = at + way, size = v(.14, .14, 1.4), life = .16, speed = -way / .17, color = color, face = way, stay = .6})
                end
            end
        end
        local moved = (u.pos - u.last).Magnitude
        if u.army then
            Army.step(u.army, dt, e.state, math.max(0, e.remaining - (b.now - (u.seen or b.now))), u.punching, if moved > 20 then 0 else moved)
        end
        u.last = u.pos
        if u.drop or moved > 20 then continue end
        u.walked += moved
        local pace = weight >= 1 and 6 or 3.4
        if u.walked > pace then
            u.walked = 0
            local at = C.Origin + u.pos
            if weight >= 1 then
                plume(b, at + around(2.5) * v(1, 0, 1), 3, 3.4, dust, 2, .7)
                b.sound.play("Step", at, .75, 1.05)
                shake(s, .13, at)
            else plume(b, at + around(1.5) * v(1, 0, 1), 1, 2, dust, 1.4, .6) end
        end
        -- Half gone: it trails smoke, so you see which one is nearly done.
        if e.hp < e.max * .5 then
            u.fume = (u.fume or 0) + dt
            if u.fume > .16 / b.density then
                u.fume = 0
                b.pool.add("Puff", {at = u.m:GetPivot().Position + up * u.tall * .75, size = 1.5 + weight * 1.8, grow = 2, life = .9, speed = up * 8 + around(1.5), color = soot, cool = ash, clear = .2, stay = .1})
            end
        end
    end
end
local function spring(at, speed, stiff, damp, dt)
    speed += (-at * stiff - speed * damp) * dt
    return at + speed * dt, speed
end
function Battle.step(s, dt)
    local b = s.battle
    dt = math.min(dt, .05) * Battle.Speed
    b.calm = Gui.ReducedMotionEnabled or Battle.Calm
    b.now += dt
    -- In order of time; an effect may add new ones.
    table.sort(b.queue, function(x, y) return x.at < y.at end)
    while b.queue[1] and b.queue[1].at <= b.now do table.remove(b.queue, 1).act() end
    b.lean, b.leaning = spring(b.lean, b.leaning, 190, 11, dt)
    b.push, b.pushing = spring(b.push, b.pushing, 120, 15, dt)
    b.pain = math.max(0, b.pain - dt * 1.9)
    b.heat = math.max(0, (b.heat or 0) - dt * 8)
    b.flash.Enabled = b.heat > .02 and not b.calm
    b.flash.FillTransparency, b.flash.OutlineTransparency = 1 - b.heat * .2, 1 - b.heat * .75
    foes(s, dt)
    fly(s, dt)
    b.troops:step(dt)
    b.sky:step(dt)
    for i = #b.marks, 1, -1 do
        local mark = b.marks[i]
        if b.now > mark.till or not mark.part.Parent then
            table.remove(b.marks, i)
            continue
        end
        if b.now >= mark.next then
            mark.next = b.now + .13 / b.density
            b.pool.add("Puff", {at = mark.part.CFrame * mark.at, size = mark.size * .22, grow = 2.4, life = .8, speed = up * 7 + around(1.4), color = amber, cool = smoke, hot = .14, clear = .2, stay = .1})
        end
    end
    if b.falling then
        local f = b.falling
        local k = math.clamp((b.now - f.from) / f.long, 0, 1)
        if f.army then
            f.army.player:step(dt)
            f.m:PivotTo(f.place * cf(math.sin(b.now * 60) * .2 * k, 0, 0))
        else f.m:PivotTo(f.place * cf(math.sin(b.now * 60) * .35 * k, -3.4 * k * k, 0) * rot(-.3 * k * k, 0, math.sin(b.now * 47) * .05)) end
    end
    for i = #b.wrecks, 1, -1 do
        local w = b.wrecks[i]
        if b.now > w.till + .8 then
            w.m:Destroy()
            table.remove(b.wrecks, i)
            continue
        end
        if b.now > w.till then w.m:PivotTo(w.m:GetPivot() - up * dt * 5)
        elseif b.now >= w.next then
            w.next = b.now + .1 / b.density
            b.pool.add("Puff", {at = w.at + around(w.size * .5) * v(1, .2, 1) + up * w.size * .5, size = w.size * .42, grow = 1.9, life = 1.1, speed = up * 9 + around(1), color = amber, cool = soot, hot = .3, clear = .08, stay = .15})
        end
    end
    -- Footsteps of the Kaiju: it has to weigh something.
    local step = math.floor(s.stride / math.pi)
    if step ~= b.step then
        b.step = step
        if s.walk > .45 then
            local ahead = C.forward(s.yaw)
            local foot = C.Origin + s.pos + v(-ahead.Z, 0, ahead.X) * s.form.Radius * .55 * (step % 2 * 2 - 1)
            plume(b, foot, 2, 2.4 * b.k, dust, 1.6, .65)
            b.sound.play("Step", foot, .28 + s.form.Height * .011, 1.35 - s.form.Height * .011)
            shake(s, .02 + s.form.Height * .0022)
        end
    end
    -- Badly hurt: smoke from its back.
    if s.hp and s.hp > 0 and s.hp < s.maxHP * .3 then
        b.smoke += dt
        if b.smoke > .2 / b.density then
            b.smoke = 0
            -- On the side of the camera, outside the body: from its heart the smoke would stay hidden in it.
            local toward = (workspace.CurrentCamera.CFrame.Position - center(s)) * v(1, 0, 1)
            local at = center(s) + up * s.form.Height * rng:NextNumber(.12, .36) + (toward.Magnitude > .1 and toward.Unit or up) * s.form.Radius * 1.05 + around(s.form.Radius * .5)
            b.pool.add("Puff", {at = at, size = 2.2 * b.k, grow = 2.4, life = 1.9, speed = up * 13 * b.k + around(1.5), drag = .5, color = ember, cool = ash:Lerp(white, .3), hot = .12, clear = .1, stay = .45, spin = 1})
            sparks(b, at, up, 2, .7 * b.k, amber, 16)
        end
        if b.now > b.growl then
            b.growl = b.now + rng:NextNumber(5, 7)
            b.sound.play("Hurt", center(s), .55, .85)
        end
    end
    b.pool.step(dt)
    b.sound.step(dt, s.warning ~= nil)
    b.hold -= dt
    return b.hold > 0 and not b.calm
end
function Battle.flinch(s, pose)
    local b = s.battle
    local x, y, z = b.lean.X, b.lean.Y, b.lean.Z
    if b.calm then x, y, z = x * .35, y * .35, z * .35 end
    local pain = b.pain * (b.calm and .4 or 1)
    local function add(joint, turn) if pose[joint] then pose[joint] *= turn end end
    add("Chest", rot(x * .55, y * .5, z * .55))
    add("Neck", rot(x * .7 - pain * .12, y * .7, z * .4))
    add("Head", rot(x * .5 - pain * .16, y * .5, z * .3))
    add("Jaw", rot(pain * .5, 0, 0))
    add("Tail", rot(-x * .5, -y * 1.3, 0))
    add("ArmL", rot(-pain * .3, 0, -pain * .32))
    add("ArmR", rot(-pain * .3, 0, pain * .32))
end
function Battle.place(s)
    local b = s.battle
    return if b.calm then Vector3.zero else b.push
end
function Battle.camera(s, cam, dt)
    local b = s.battle
    dt *= Battle.Speed
    b.trauma = math.max(0, b.trauma - dt * 1.55)
    b.punch *= math.exp(-6.5 * dt)
    if b.calm then b.trauma, b.punch = 0, 0 end
    local x, t = b.trauma ^ 2, b.now * 21
    if x > .0004 then
        cam.CFrame *= rot(math.noise(t, 3.1) * .062 * x, math.noise(t, 9.7) * .052 * x, math.noise(t, 17.3) * .075 * x)
    end
    cam.FieldOfView = C.Fov + (b.punch > .05 and b.punch or 0)
end
return Battle
