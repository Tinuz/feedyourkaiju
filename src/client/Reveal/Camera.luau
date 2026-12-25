-- The camera of a reveal: hard cuts between shots, every shot a function of story time. What stands between
-- the lens and the Kaiju is taken out of the picture for as long as the shot lasts.
local Ease = require(script.Parent.Ease)
local Now = require(script.Parent.Now)
local v = Vector3.new
local Camera = {}
local NORMAL = 62
local MACHINES = {Station = true, Processor = true, Storage = true, Turbo = true}

local function noise(t, seed) return math.noise(t * 9.7, seed, .37) + .5 * math.noise(t * 23.1, seed, 1.9) end

-- Parts of the own base with their boxes. Ground and water stay: only what stands up can be in the way.
-- What belongs together goes together: a sign with its rim, its beam, its posts and their lamps, a palm with
-- its crown. Otherwise a lamp or a sign without letters would hang in the air.
local function obstacles(folders, middle)
    local list, signs, trunks, crowns, lamps, posts = {}, {}, {}, {}, {}, {}
    local machines = {}
    for _, folder in folders do
        for _, part in folder and folder:GetDescendants() or {} do
            if not part:IsA("BasePart") or part:GetAttribute("Floor") then continue end
            -- The letters of a sign for two sides stand on a plate that is itself invisible.
            local sign = part:FindFirstChildOfClass("SurfaceGui") ~= nil
            if part.Transparency > .95 and not sign then continue end
            local size = part.Size
            -- Pads and rims lie on the ground: they are never in the way.
            local f = part.CFrame
            local tall = math.abs(f.RightVector.Y) * size.X + math.abs(f.UpVector.Y) * size.Y + math.abs(f.LookVector.Y) * size.Z
            if tall < .75 and part.Position.Y < middle.Y + 1.6 then continue end
            if math.max(size.X, size.Y, size.Z) > 70 or (part.Position - middle).Magnitude > 110 then continue end
            local o = {part = part, frame = part.CFrame, half = size / 2, radius = size.Magnitude / 2, at = part.Position}
            o.group = {o}
            table.insert(list, o)
            -- A machine leaves as a whole: the pylons, pipe and converter of the station, the caps of a tank.
            if MACHINES[part.Parent.Name] then
                local first = machines[part.Parent.Name]
                if first then
                    table.insert(first.group, o)
                    o.group = first.group
                else machines[part.Parent.Name] = o end
                continue
            end
            if sign then table.insert(signs, o)
            elseif part.Name:find("Palm") then table.insert(part.Name:find("Trunk") and trunks or crowns, o)
            elseif part.Name == "Beacon" then table.insert(lamps, o)
            elseif part.Name == "Tower" or part.Name == "Pillar" then table.insert(posts, o) end
        end
    end
    local flat = v(1, 0, 1)
    local function join(a, b)
        if a.group == b.group then return end
        for _, o in b.group do table.insert(a.group, o) o.group = a.group end
    end
    for _, sign in signs do
        for _, o in list do
            if (o.part.Name == "SignRim" or o.part.Name == "Plate") and (o.at - sign.at).Magnitude < 1 then join(sign, o) end
        end
    end
    for _, post in posts do
        for _, lamp in lamps do if ((lamp.at - post.at) * flat).Magnitude < .8 and lamp.at.Y > post.at.Y and lamp.at.Y - post.at.Y < 6 then join(post, lamp) end end
    end
    -- A tank and what glows in it.
    for _, tank in list do
        if tank.part.Name ~= "Vat" then continue end
        for _, o in list do if (o.part.Name == "Liquid" or o.part.Name == "Glow") and ((o.at - tank.at) * flat).Magnitude < tank.half.X then join(tank, o) end end
    end
    for _, trunk in trunks do
        for _, crown in crowns do
            local way = crown.at - trunk.at
            if way.Y > 0 and way.Y < 12 and (way * flat).Magnitude < 6 then join(trunk, crown) end
        end
    end
    return list
end

-- Distance from a point to a box.
local function away(o, point)
    if (point - o.at).Magnitude - o.radius > 12 then return 12 end
    local p = o.frame:PointToObjectSpace(point)
    return v(math.max(math.abs(p.X) - o.half.X, 0), math.max(math.abs(p.Y) - o.half.Y, 0), math.max(math.abs(p.Z) - o.half.Z, 0)).Magnitude
end

-- Does the line from a to b pass through this box, grown by `room`?
local function crosses(o, a, b, room)
    local way = b - a
    local long = way.Magnitude
    local unit = way / long
    local along = math.clamp((o.at - a):Dot(unit), 0, long)
    if (a + unit * along - o.at).Magnitude > o.radius + room then return false end
    local p, d = o.frame:PointToObjectSpace(a), o.frame:VectorToObjectSpace(way)
    local low, high = 0, 1
    for _, axis in {"X", "Y", "Z"} do
        local half = o.half[axis] + room
        if math.abs(d[axis]) < 1e-5 then
            if math.abs(p[axis]) > half then return false end
        else
            local t1, t2 = (-half - p[axis]) / d[axis], (half - p[axis]) / d[axis]
            if t1 > t2 then t1, t2 = t2, t1 end
            low, high = math.max(low, t1), math.min(high, t2)
            if low > high then return false end
        end
    end
    return true
end

-- shots: {from, to, view = function(t, u) -> eye, focus, fov, roll, shake; clear = {points that must be visible}, still,
-- player = true: the player stays in this shot, as the measure of the Kaiju. In every other one they are left out}
-- Everything in the frame of the reveal. calm: fixed camera, no shaking.
-- lens: how much room there is around the camera, so nothing of the base stands right in front of it.
function Camera.new(frame, shots, folders, calm, lens)
    local rig = {}
    local walls = obstacles(folders, frame.Position)
    lens = lens or 7
    local hidden = {}
    local current

    local function reveal()
        for part, old in hidden do
            -- A half value belongs to the game camera, which fades what stands before the player. It sets it again itself.
            part.LocalTransparencyModifier = old < 1 and 0 or old
            if Now.veil then Now.veil(part, false) end
        end
        table.clear(hidden)
    end
    local function hide(o)
        local part = o.part
        if hidden[part] or not part.Parent then return end
        hidden[part] = part.LocalTransparencyModifier
        part.LocalTransparencyModifier = 1
        -- The leaves and stones that the island puts on it leave with it.
        if Now.veil then Now.veil(part, true) end
    end
    -- What one shot hides, found moment by moment. This is done ahead of time, a little every frame.
    local plans = {}
    local function plan()
        for _, shot in shots do
            local long = shot.to - shot.from
            plans[shot] = {next = 1, gone = {}, moments = calm and {shot.still or .75} or {}}
            if not calm then
                local n = math.max(3, math.ceil(long / .45))
                for k = 0, n do table.insert(plans[shot].moments, k / n) end
            end
        end
    end
    plan()
    -- The base grows along with the Kaiju, often while the film is running: a larger station, a larger habitat.
    -- What arrives then has to leave the picture like the rest.
    local grown, watching = false, {}
    for _, folder in folders do
        table.insert(watching, folder.DescendantAdded:Connect(function(new) if new:IsA("BasePart") then grown = true end end))
    end
    local function look(shot)
        local plan = plans[shot]
        local u = plan.moments[plan.next]
        if not u then return false end
        plan.next += 1
        local eye, focus = shot.view(shot.from + (shot.to - shot.from) * u, u)
        local from = frame:PointToWorldSpace(eye)
        local gone = plan.gone
        local function take(o) for _, mate in o.group do gone[mate] = true end end
        for _, o in walls do if not gone[o] and away(o, from) < (shot.lens or lens) then take(o) end end
        for _, point in shot.clear or {focus} do
            local stop = from:Lerp(frame:PointToWorldSpace(point), .93)
            for _, o in walls do if not gone[o] and crosses(o, from, stop, .35) then take(o) end end
        end
        return true
    end
    -- Call once a frame: looks ahead at the shots that are still to come.
    function rig.prepare()
        for _, shot in shots do if look(shot) then return end end
    end
    local function clear(shot)
        while look(shot) do end
        reveal()
        for o in plans[shot].gone do hide(o) end
    end

    -- The camera for this moment: CFrame and field of view.
    function rig.look(t)
        local shot
        for _, s in shots do if t >= s.from then shot = s end end
        shot = shot or shots[1]
        if grown then
            grown = false
            walls = obstacles(folders, frame.Position)
            plan()
            current = nil
        end
        if shot ~= current then
            current = shot
            clear(shot)
        end
        -- The game camera may still give back something it had faded.
        for part in hidden do if part.LocalTransparencyModifier ~= 1 then part.LocalTransparencyModifier = 1 end end
        local u = math.clamp((t - shot.from) / math.max(.01, shot.to - shot.from), 0, 1)
        if calm then u = shot.still or .75 end
        local eye, focus, fov, roll, shake = shot.view(calm and shot.from + (shot.to - shot.from) * u or t, u)
        local at = CFrame.lookAt(frame:PointToWorldSpace(eye), frame:PointToWorldSpace(focus))
        if calm then roll, shake = 0, 0 end
        if roll and roll ~= 0 then at *= CFrame.Angles(0, 0, roll) end
        if shake and shake > .001 then
            at *= CFrame.new(noise(t, 1) * shake, noise(t, 2) * shake, 0) * CFrame.Angles(noise(t, 3) * shake * .035, noise(t, 4) * shake * .035, noise(t, 5) * shake * .05)
        end
        return at, fov or NORMAL
    end
    -- Whether the player is in this shot.
    function rig.player() return current ~= nil and current.player == true end
    function rig.restore()
        for _, link in watching do link:Disconnect() end
        reveal()
    end
    return rig
end

-- One flowing move through several framings. keys: {{moment, eye, focus, fov}, ...}. Returns a shot's view.
function Camera.path(keys, scale)
    local function point(i, k) return keys[math.clamp(i, 1, #keys)][k] end
    return function(t)
        local i = 1
        while i < #keys - 1 and t >= keys[i + 1][1] do i += 1 end
        local a, b = keys[i], keys[i + 1]
        local u = math.clamp((t - a[1]) / (b[1] - a[1]), 0, 1)
        -- Catmull-Rom: passes through every framing without a corner.
        local function flow(k)
            local p0, p1, p2, p3 = point(i - 1, k), a[k], b[k], point(i + 2, k)
            return (p1 * 2 + (p2 - p0) * u + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * (u * u) + (p1 * 3 - p0 - p2 * 3 + p3) * (u * u * u)) * .5
        end
        return flow(2) * scale, flow(3) * scale, flow(4), 0, 0
    end
end

-- Points all over a body of this height, for shots that must show all of it.
function Camera.body(height)
    local points = {}
    for _, p in {{0, .95, .25}, {0, .8, .2}, {-.18, .72, 0}, {.18, .72, 0}, {0, .5, .1}, {-.3, .45, .2}, {.3, .45, .2}, {-.2, .22, 0}, {.2, .22, 0}, {-.24, .03, .1}, {0, .05, 0}, {.24, .03, .1}} do
        table.insert(points, v(p[1], p[2], p[3]) * height)
    end
    return points
end

-- Where the camera stands sideways, so that the player comes out `room` studs right of the line to the Kaiju. At the
-- charging station the player stands straight in front of it: from anywhere else they would cover it.
-- player: their feet in the frame of the reveal, back: how far the camera is behind them, aim: where on the Kaiju it looks.
function Camera.beside(player, back, room, aim)
    local deep = math.max(player.Z, 4)
    local k = back / (back + deep)
    return math.clamp((player.X - room - aim * k) / (1 - k), -34, 34)
end

-- From one framing to another, turning along the way.
function Camera.blend(a, b, k) return a:Lerp(b, Ease.smooth(k)) end

return Camera
