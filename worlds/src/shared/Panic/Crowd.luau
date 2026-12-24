-- Everybody in the streets. On a normal day they walk, chat and look around. When the Kaiju comes they look up, scream,
-- run, stumble, dive away and fly through the air; then they scramble up and run on. Nobody gets hurt and nobody is worth
-- anything: there is no counter, no marker and no reward on a person.
local Figure = require(script.Parent.Figure)

local Crowd = {}
Crowd.__index = Crowd

local HIDDEN = CFrame.new(0, -430, 0)
local Pose = Figure.Pose
local sin, sqrt, atan2 = math.sin, math.sqrt, math.atan2
local rng = Random.new()

local function turned(a: number, b: number): number
    return (b - a + math.pi) % (2 * math.pi) - math.pi
end

-- The line of a route, moved sideways: a pavement.
local function beside(points: {number}, shift: number, from: number, to: number): {number}
    local out = {}
    local n = #points // 2
    for i = math.max(1, math.floor(from * n)), math.min(n, math.ceil(to * n)) do
        local a, b = math.max(1, i - 1), math.min(n, i + 1)
        local dx, dz = points[b * 2 - 1] - points[a * 2 - 1], points[b * 2] - points[a * 2]
        local m = math.max(1e-3, sqrt(dx * dx + dz * dz))
        table.insert(out, points[i * 2 - 1] + dz / m * shift)
        table.insert(out, points[i * 2] - dx / m * shift)
    end
    return out
end

function Crowd.new(stage, count: number)
    local self = setmetatable({Stage = stage, List = {}, Parts = {}, Frames = {}, Tick = 0, Loud = 0}, Crowd)
    local folder = Instance.new("Folder")
    folder.Name = "Crowd"
    for i = 1, count do
        local kind = (i - 1) % Figure.Types + 1
        local rig = Figure.new(stage.Cast.People, kind, 1, folder, stage.Bands and stage.Bands[i % #stage.Bands + 1])
        self.List[i] = {
            Rig = rig, Bones = table.create(10, HIDDEN), From = table.create(10, HIDDEN), Pose = Figure.empty(), Old = Figure.empty(), Goal = Figure.empty(),
            State = "off", X = 0, Y = 0, Z = 0, H = 0, Speed = 0, Phase = rng:NextNumber(0, 6), Seed = rng:NextNumber(0, 40), Style = 1, T = 0, Blend = 1, Shown = true,
        }
    end
    self.Folder = folder
    folder.Parent = stage.Folder
    self:Settle()
    return self
end

-- Gives everybody a place in normal life: the walkers of the plan, people on the pavements, chatting pairs.
function Crowd:Settle()
    local stage = self.Stage
    local life, data, ground, origin = stage.Life, stage.Data, stage.Ground, stage.Origin
    local homes = {}
    for _, w in life.Walkers do table.insert(homes, {Where = w.Where, Car = w.Car}) end
    for _, part in life.Standing do
        local look = part.CFrame.LookVector
        table.insert(homes, {X = part.Position.X, Y = part.Position.Y - .85, Z = part.Position.Z, H = atan2(look.X, look.Z), Chat = rng:NextNumber() < .5})
    end
    -- Pairs that talk, next to a table, a bench or a stall.
    local spots = {}
    for _, prop in stage.World.Props:GetChildren() do
        local n = prop.Name
        if n:find("Table") or n:find("Bench") or n == "Lounger" or n == "Mailbox" or n == "FarmStand" or n == "BusStop" or n == "NewsStand" then
            table.insert(spots, if prop:IsA("Model") then prop:GetPivot().Position else (prop :: BasePart).Position)
        end
    end
    rng:Shuffle(spots)
    local wanted = math.min(#self.List, stage.People)
    for i = 1, math.min(#spots, math.max(4, (wanted - #homes) // 5)) do
        local a = rng:NextNumber(0, 6.28)
        local x, z = spots[i].X + math.cos(a) * 2.5, spots[i].Z + math.sin(a) * 2.5
        if not ground:Free(x, z) then continue end
        local y = stage:Step0(x, z)
        for k = -1, 1, 2 do
            table.insert(homes, {X = x + math.cos(a * 2) * .55 * k, Y = y, Z = z + math.sin(a * 2) * .55 * k, H = atan2(-math.cos(a * 2) * k, -math.sin(a * 2) * k), Chat = true})
        end
    end
    -- The rest strolls along the routes.
    local tries = 0
    while #homes < wanted and tries < 200 do
        tries += 1
        local route = data.Routes[rng:NextInteger(1, #data.Routes)]
        local side = (stage.Pavement + rng:NextNumber(-1.2, 1.2)) * (if rng:NextNumber() < .5 then 1 else -1)
        local from = rng:NextNumber(0, .75)
        local pts = beside(route.Points, side, from, from + rng:NextNumber(.12, .25))
        local clear = #pts >= 6
        for j = 1, #pts, 2 do
            if clear and not ground:Free(origin.X + pts[j], origin.Z + pts[j + 1]) then clear = false end
        end
        if clear then
            local where = stage.Path({pts = pts, speed = rng:NextNumber(1.2, 1.9), start = rng:NextNumber(), y = stage:Step0(origin.X + pts[1], origin.Z + pts[2]) - origin.Y, Model = "Person"})
            table.insert(homes, {Where = where, Car = 1})
        end
    end
    for i, a in self.List do
        a.Home = homes[i]
        a.Doll, a.Blend, a.T = nil, 1, 0
        a.State = if a.Home then "life" else "off"
        a.Shown = true
        if a.Home and not a.Home.Where then a.X, a.Y, a.Z, a.H = a.Home.X, a.Home.Y, a.Home.Z, a.Home.H end
    end
end

-- Moves the people who are farthest away to these places, for the opening shot. Settle undoes it.
function Crowd:Gather(places: {{X: number, Z: number, H: number, Where: any}}, x: number, z: number)
    local order = table.clone(self.List)
    table.sort(order, function(a, b) return (a.X - x) ^ 2 + (a.Z - z) ^ 2 > (b.X - x) ^ 2 + (b.Z - z) ^ 2 end)
    for i, p in places do
        local a = order[i]
        if not a then return end
        a.State, a.T, a.Blend, a.Speed = "life", 0, 1, 0
        a.Home = {X = p.X, Y = self.Stage:Step0(p.X, p.Z), Z = p.Z, H = p.H, Chat = i % 3 ~= 0, Where = p.Where, Car = 1}
        a.X, a.Y, a.Z, a.H = a.Home.X, a.Home.Y, a.Home.Z, a.Home.H
    end
end

local function to(a, state: string)
    if a.State == state then return end
    a.State, a.T = state, 0
    a.Old, a.Pose = a.Pose, a.Old
    a.Blend = 0
end

-- Comes out of a door, already running.
function Crowd:Appear(x: number, z: number, h: number): boolean
    local a = self:Idle()
    if not a then return false end
    a.X, a.Z, a.Y, a.H = x, z, self.Stage:Step0(x, z), h
    a.Speed, a.Style, a.Top = 5, rng:NextInteger(1, 4), rng:NextNumber(8.5, 12.5)
    a.State, a.T, a.Blend, a.Shown, a.Lying, a.Lost, a.Out = "run", 0, 1, true, nil, 0, .45
    a.Street, a.Plan = rng:NextNumber() < .75, 0
    return true
end

-- Somebody who does not know yet what is coming: far down the street, looking or talking.
function Crowd:Stand(a, x: number, z: number, h: number, knows: boolean)
    a.X, a.Y, a.Z, a.H = x, self.Stage:Step0(x, z), z, h
    a.Home = {X = x, Y = a.Y, Z = z, H = h, Chat = rng:NextNumber() < .5}
    a.State, a.T, a.Blend, a.Shown, a.Speed, a.Lying, a.Lost, a.Out = "life", 0, 1, true, 0, nil, 0, nil
    if knows then self:See(a, rng:NextNumber(1.5, 7)) end
end

-- A body that nobody can see any more, or one that never was in the street.
function Crowd:Idle(): any
    local stage, spare = self.Stage, nil
    local k = stage.Kaiju
    for _, a in self.List do
        if a.State == "off" then return a end
        if not spare and a.State ~= "doll" and a.State ~= "tumble" and stage:Behind(a.X, a.Z) and (a.X - k.X) ^ 2 + (a.Z - k.Z) ^ 2 > 40 ^ 2 then spare = a end
    end
    return spare
end

-- Looks up and points. The legs take over after wait seconds, or when it comes closer than the nerves can bear.
function Crowd:See(a, wait: number)
    to(a, "gape")
    a.Wait, a.Nerve = wait, rng:NextNumber(24, 62)
end

function Crowd:Flee(a)
    a.Style, a.Top = rng:NextInteger(1, 4), rng:NextNumber(8.5, 13)
    a.Street, a.Plan = rng:NextNumber() < .68, 0
    to(a, "run")
end

-- Up into the air. A free doll makes it real; when all are taken the person tumbles by the clock.
function Crowd:Throw(a, velocity: Vector3)
    local stage = self.Stage
    if a.State == "doll" then
        if a.T > .35 then stage.Dolls:Push(a.Doll, velocity); a.T = 0 end
        return
    elseif a.State == "tumble" or a.State == "off" then
        return
    end
    local spin = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-.4, .4), rng:NextNumber(-1, 1)).Unit * rng:NextNumber(5, 13)
    local doll = if a.Shown then stage.Dolls:Take(a, a.Bones, velocity, spin) else nil
    if doll then
        a.Doll, a.State, a.T, a.Blend = doll, "doll", 0, 1
    else
        a.State, a.T, a.Blend = "tumble", 0, 1
        a.V, a.Turn, a.Rot = velocity, spin, CFrame.Angles(0, a.H, 0)
        a.Y += .9
        a.Hops = 0
    end
    stage.Tally.Thrown += 1
    stage.Noise:Yell(Vector3.new(a.X, a.Y, a.Z))
    stage.Fx:Dust(Vector3.new(a.X, a.Y + .2, a.Z), 1.1, 2)
end

-- Something heavy hits the ground or sweeps by. push(a, dx, dz, d) gives the speed a person gets.
function Crowd:Blast(at: Vector3, radius: number, push)
    for _, a in self.List do
        if a.State == "off" or a.State == "tumble" then continue end
        local dx, dz = a.X - at.X, a.Z - at.Z
        local d = sqrt(dx * dx + dz * dz)
        if d < radius then
            local v = push(dx / math.max(d, .1), dz / math.max(d, .1), d, a)
            if v then self:Throw(a, v) end
        end
    end
end

function Crowd:Calm()
    for _, a in self.List do if a.Doll then self.Stage.Dolls:Free(a.Doll); a.Doll = nil end end
    self:Settle()
end

-- What one person does in dt seconds. Returns whether the mouth is open.
function Crowd:Live(a, dt: number, now: number): boolean
    local stage = self.Stage
    local pose, seed, state = a.Goal, a.Seed, a.State
    a.T += dt
    if state == "life" then
        local home = a.Home
        if home.Where then
            local frame = stage.Origin * home.Where(now, home.Car)
            local dx, dz = frame.X - a.X, frame.Z - a.Z
            local moved = sqrt(dx * dx + dz * dz)
            if moved > 4 then moved = 0 end
            local ahead = -frame.LookVector
            a.X, a.Y, a.Z = frame.X, frame.Y, frame.Z
            a.H = atan2(ahead.X, ahead.Z)
            a.Speed += (moved / math.max(dt, 1e-3) - a.Speed) * math.min(1, dt * 6)
            a.Phase += moved * 3.7
            local go = math.clamp(a.Speed / 1.1, 0, 1)
            if go > .98 then
                Pose.walk(pose, a.Phase, seed)
            else
                Pose.stand(pose, now, seed)
                a.Walk = a.Walk or Figure.empty()
                Pose.walk(a.Walk, a.Phase, seed)
                Figure.mix(pose, pose, a.Walk, go)
            end
        elseif home.Chat then
            Pose.chat(pose, now, seed)
        else
            Pose.stand(pose, now, seed)
        end
        return false
    end
    local kaiju = stage.Kaiju
    local kx, kz = a.X - kaiju.X, a.Z - kaiju.Z
    local far = math.max(.1, sqrt(kx * kx + kz * kz))
    if state == "gape" then
        local want = atan2(-kx, -kz)
        a.H += turned(a.H, want) * math.min(1, dt * 7)
        Pose.gape(pose, now, seed, math.min(1, a.T * 4))
        if a.T > a.Wait and far < 95 or far < a.Nerve and a.T > .35 or far < 20 then self:Flee(a) end
        if far > 60 and stage:Behind(a.X, a.Z) then a.State = "off" end
        return a.T > .35
    elseif state == "run" then
        local ground = stage.Ground
        local sx, sz = math.sin(a.H), math.cos(a.H)
        local wx, wz
        if a.Out and a.Out > 0 then
            a.Out -= dt
            wx, wz = sx, sz
        else
            local gx, gz = ground:Away(a.X, a.Z)
            local wave = now * 1.7 + seed * 5
            -- Most of them run down the street, out in front of the Kaiju; the others scatter over the grass.
            local rx, rz = 0, 0
            if a.Street then
                a.Plan -= dt
                if a.Plan <= 0 then
                    a.Plan = .3 + seed % .3
                    local dx, dz, ox, oz, off = stage:Street(a.X, a.Z)
                    local s = (dx * kx + dz * kz) / far + (dx * kaiju.DX + dz * kaiju.DZ) * .7
                    if s < 0 then dx, dz = -dx, -dz end
                    local pull = math.clamp((off - 5) / 11, 0, 1.15)
                    a.RX, a.RZ = dx * 1.5 + ox * pull, dz * 1.5 + oz * pull
                end
                rx, rz = a.RX, a.RZ
            end
            wx = gx * .8 + kx / far * .5 + rx + sin(wave) * .42
            wz = gz * .8 + kz / far * .5 + rz + sin(wave * 1.13 + 2) * .42
            if gx == 0 and gz == 0 and far < 150 and a.T > 1 then a.Lost = (a.Lost or 0) + dt else a.Lost = 0 end
        end
        a.H += math.clamp(turned(a.H, atan2(wx, wz)), -dt * 9, dt * 9)
        a.Speed += (a.Top * (if far < 45 then 1.12 else .9) - a.Speed) * math.min(1, dt * 4)
        local step = a.Speed * dt
        sx, sz = math.sin(a.H), math.cos(a.H)
        local x, z = a.X + sx * step, a.Z + sz * step
        if a.Out and a.Out > 0 or ground:Free(x, z) then
            a.X, a.Z = x, z
        elseif ground:Free(x, a.Z) then
            a.X = x
        elseif ground:Free(a.X, z) then
            a.Z = z
        else
            a.H += dt * 8 * (if seed % 2 < 1 then 1 else -1)
            a.Lost = (a.Lost or 0) + dt
        end
        a.Y += (stage:Step0(a.X, a.Z) - a.Y) * math.min(1, dt * 14)
        a.Phase += step * 1.75
        Pose.run(pose, a.Phase, seed, a.Style)
        -- A look over the shoulder.
        if sin(now * 1.1 + seed * 3) > .55 then pose[6] = math.clamp(turned(a.H, atan2(-kx, -kz)), -1.25, 1.25) end
        if (a.Lost or 0) > .9 and far > 16 then a.Lost = 0; to(a, "cower"); a.Wait = rng:NextNumber(2, 5) end
        -- Haste: now and then somebody trips and rolls over.
        if a.Shown and far < 70 and a.T > .8 and rng:NextNumber() < dt * .055 then
            self:Throw(a, Vector3.new(sx * a.Speed * 1.15, 11, sz * a.Speed * 1.15))
        end
        -- The foot comes down right behind: dive away.
        local near = kaiju.Radius + 9
        if kaiju.Speed > 6 and far < near and a.T > .3 and rng:NextNumber() < dt * 2.2 then
            local side = if kx * kaiju.DZ - kz * kaiju.DX > 0 then 1 else -1
            self:Throw(a, Vector3.new(kaiju.DZ * side * 17 + sx * 6, 19, -kaiju.DX * side * 17 + sz * 6))
        end
        if far > 170 or far > 45 and stage:Behind(a.X, a.Z) then a.State = "off" end
        -- Out of breath and at a distance: turn round and look again.
        if far > 78 and a.T > 2 and rng:NextNumber() < dt * .3 then self:See(a, rng:NextNumber(2, 6)) end
        return true
    elseif state == "cower" then
        Pose.cower(pose, now, seed)
        if a.T > a.Wait or far < 13 then self:Flee(a) end
        if far > 50 and stage:Behind(a.X, a.Z) then a.State = "off" end
        return seed % 2 < 1
    elseif state == "rise" then
        local up = math.clamp((a.T - .15) / 1.05, 0, 1)
        Pose.rise(pose, now, seed, up * up * (3 - 2 * up))
        if a.T > 1.35 + seed % .8 or far < 22 and a.T > .7 then
            if stage.Alarm then self:Flee(a) else to(a, "gape"); a.Wait = 1 end
        end
        return false
    end
    return false
end

local FLAT = 1.25 -- seconds a body lies still before it moves again

function Crowd:Step(dt: number, now: number)
    local stage = self.Stage
    self.Tick += 1
    local tick, eye = self.Tick, stage.Eye
    local parts, frames, n = self.Parts, self.Frames, 0
    local loud = 0
    local slow = if (stage.Tally.Many or 1) < .7 then 2 else 1
    for i, a in self.List do
        if a.State == "off" then
            if a.Shown then
                a.Shown = false
                for k, part in a.Rig.Parts do parts[n + k], frames[n + k] = part, HIDDEN end
                n += #a.Rig.Parts
            end
            continue
        end
        -- Far away people move in larger steps, on a slow device sooner.
        local ex, ez = a.X - eye.X, a.Z - eye.Z
        local away = ex * ex + ez * ez
        local every = if a.State == "doll" then 1 elseif away > 260 ^ 2 then 5 elseif away > 130 ^ 2 then slow + 1 elseif away > 55 ^ 2 then slow else 1
        a.Debt = (a.Debt or 0) + dt
        if (tick + i) % every ~= 0 then continue end
        local step = a.Debt
        a.Debt = 0
        local scream = false
        if a.State == "doll" then
            local doll = a.Doll
            a.T += step
            stage.Dolls:Read(doll, a.Bones)
            local torso = doll.Parts[1]
            local p, v = torso.Position, torso.AssemblyLinearVelocity
            a.X, a.Z = p.X, p.Z
            local floor = stage:Step0(p.X, p.Z)
            if a.Fast and v.Magnitude < a.Fast * .55 and a.T > .25 then stage.Fx:Dust(p, 1.3, 3) end
            a.Fast = if v.Magnitude > 12 then v.Magnitude else nil
            scream = a.T < 1.6
            a.Rest = if v.Magnitude < 1.6 then (a.Rest or 0) + step else 0
            if p.Y < floor - 8 or a.T > 9 then
                -- Fell in the water or off the map: gone, somebody else comes out of a door.
                stage.Dolls:Free(doll)
                a.Doll, a.State = nil, "off"
                if p.Y < floor - 8 then stage.Fx:Splash(Vector3.new(p.X, floor, p.Z)) end
                continue
            elseif a.Rest > FLAT * (.6 + a.Seed % 1) or a.T > 6 then
                for k = 1, 10 do a.From[k] = a.Bones[k] end
                stage.Dolls:Free(doll)
                a.Doll, a.State, a.T, a.Blend, a.Lying = nil, "rise", 0, 1, true
                a.Y = floor
                local up = a.From[1].UpVector
                a.H = if math.abs(up.X) + math.abs(up.Z) > .2 then atan2(up.X, up.Z) else a.H
            end
        elseif a.State == "tumble" then
            a.T += step
            a.V -= Vector3.yAxis * workspace.Gravity * step
            a.X += a.V.X * step; a.Y += a.V.Y * step; a.Z += a.V.Z * step
            a.Rot = CFrame.fromAxisAngle(a.Turn.Unit, a.Turn.Magnitude * step) * a.Rot
            Pose.flail(a.Goal, now, a.Seed)
            Figure.bones(a.Bones, CFrame.new(a.X, a.Y, a.Z) * a.Rot * CFrame.new(0, -.9, 0), a.Goal, 1)
            local floor = stage:Step0(a.X, a.Z)
            scream = true
            if a.Y < floor + .35 and a.V.Y < 0 then
                a.Y = floor + .35
                a.V = Vector3.new(a.V.X * .5, -a.V.Y * .3, a.V.Z * .5)
                a.Turn *= .5
                a.Hops += 1
                stage.Fx:Dust(Vector3.new(a.X, floor, a.Z), 1.2, 2)
                if a.Hops >= 3 or a.V.Magnitude < 4 then
                    for k = 1, 10 do a.From[k] = a.Bones[k] end
                    a.State, a.T, a.Blend, a.Lying, a.Y = "rise", 0, 1, true, floor
                end
            end
        else
            scream = self:Live(a, step, now)
            if a.State == "doll" or a.State == "off" then
                -- Thrown in this very step: the bones of the last picture are the start.
                if a.State == "off" then continue end
            else
                a.Blend = math.min(1, a.Blend + step * 6)
                if a.Blend < 1 then Figure.mix(a.Pose, a.Old, a.Goal, a.Blend) else a.Pose, a.Goal = a.Goal, a.Pose end
                Figure.bones(a.Bones, CFrame.new(a.X, a.Y, a.Z) * CFrame.Angles(0, a.H, 0), a.Pose, 1)
                if a.Lying then
                    local t = math.clamp(a.T / .55, 0, 1)
                    t = t * t * (3 - 2 * t)
                    for k = 1, 10 do a.Bones[k] = a.From[k]:Lerp(a.Bones[k], t) end
                    if t >= 1 then a.Lying = nil end
                end
                if a.State == "run" and ex * ex + ez * ez < 120 ^ 2 then loud += 1 end
            end
        end
        a.Shown = true
        for k, part in a.Rig.Parts do parts[n + k] = part end
        Figure.dress(a.Rig, a.Bones, frames, n + 1, scream)
        n += #a.Rig.Parts
    end
    for i = #parts, n + 1, -1 do parts[i], frames[i] = nil, nil end
    if n > 0 then workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged) end
    self.Loud = loud
end

return Crowd
