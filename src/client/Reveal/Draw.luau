-- Everything a reveal shows besides the Kaiju. A sequence says every frame what is there; what it no longer
-- mentions disappears. Parts are kept and used again, so nothing is created or destroyed while the film runs.
local shared = game.ReplicatedStorage:WaitForChild("FeedYourKaijuShared")
local Meshes = require(shared:WaitForChild("Meshes"))
local Ease = require(script.Parent.Ease)
local v, cf, angles = Vector3.new, CFrame.new, CFrame.Angles
local rand, spread = Ease.rand, Ease.spread
local NEON, FLAT, GLASS = Enum.Material.Neon, Enum.Material.SmoothPlastic, Enum.Material.Glass
local shapes = {Block = Enum.PartType.Block, Ball = Enum.PartType.Ball, Rod = Enum.PartType.Cylinder, Wedge = Enum.PartType.Wedge, Corner = Enum.PartType.CornerWedge}
local HIDDEN = cf(0, -900, 0)
local BANKS = {"CloudA", "CloudB", "CloudC"}

-- share: how much of the small stuff this device can draw, 0 to 1.
return function(parent, share)
    local limit = math.floor(200 + 390 * share)
    local pools, lights = {}, {}
    local used, lit, count = 0, 0, 0
    local moved, frames = {}, {}
    -- veil: how far everything drawn here has faded, 0 to 1.
    -- eye: where the camera is. Small things that fly closer to it than `near` are left out.
    local draw = {share = share, veil = 0, eye = nil, near = 5, heart = nil, body = 0}

    local function create(kind)
        local part
        if shapes[kind] then
            part = Instance.new("Part")
            part.Shape = shapes[kind]
        else
            local art = game.ReplicatedStorage:FindFirstChild("FacilityArt")
            local source = art and art:FindFirstChild(kind)
            part = source and source:Clone() or Instance.new("Part")
        end
        part.Name = kind
        part.Anchored = true
        part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
        part.CFrame = HIDDEN
        part.Parent = parent
        return part
    end
    -- One part. size is a Vector3, or for a mesh its scale. Without a colour a mesh keeps its own.
    function draw.part(kind, at, size, color, alpha, material, dull)
        alpha = 1 - (1 - (alpha or 0)) * (1 - draw.veil)
        if alpha > .985 or used >= limit then return end
        local eye = draw.eye
        if eye then
            local wide = if typeof(size) == "Vector3" then math.max(size.X, size.Y, size.Z) else 3 * (size or 1)
            if wide < 9 and (at.Position - eye).Magnitude < draw.near + wide * .5 then return end
        end
        used += 1
        local pool = pools[kind]
        if not pool then
            pool = {n = 0}
            pools[kind] = pool
        end
        pool.n += 1
        local item = pool[pool.n]
        if not item then
            item = {part = create(kind), at = HIDDEN}
            pool[pool.n] = item
        end
        local part = item.part
        if not shapes[kind] then
            local offset
            size, offset = Meshes.fit(kind, size)
            at *= offset
        end
        if item.size ~= size then item.size = size part.Size = size end
        if color and item.color ~= color then
            if not item.color and part:IsA("MeshPart") then part.TextureID = "" end
            item.color = color
            part.Color = color
        end
        material = material or (color and NEON or Enum.Material.Plaster)
        if item.material ~= material then item.material = material part.Material = material end
        alpha = math.round(alpha * 50) / 50
        if item.alpha ~= alpha then item.alpha = alpha part.Transparency = alpha end
        local shine = dull or 0
        if item.shine ~= shine then item.shine = shine part.Reflectance = shine end
        item.at = at
        count += 1
        moved[count], frames[count] = part, at
    end
    local put = draw.part

    -- How free the view on the Kaiju stays with something this large at this point: 0 in the way, 1 out of it.
    function draw.free(point, room)
        local eye, heart = draw.eye, draw.heart
        if not eye or not heart then return 1 end
        local way = heart - eye
        local u = (point - eye):Dot(way) / way:Dot(way)
        if u <= 0 or u >= .95 then return 1 end
        return math.clamp(((eye + way * u - point).Magnitude - room - draw.body * u) / 3, 0, 1)
    end
    -- A bar between two points.
    function draw.line(a, b, width, color, alpha, material)
        local d = (b - a).Magnitude
        if d < .02 then return end
        put("Block", CFrame.lookAt((a + b) / 2, b, math.abs((b - a).Unit.Y) > .98 and Vector3.xAxis or Vector3.yAxis), v(width, width, d + width * .5), color, alpha, material)
    end
    -- A flat strip on the ground between two points.
    function draw.strip(a, b, width, color, alpha, material)
        local d = (b - a).Magnitude
        if d < .02 then return end
        put("Block", CFrame.lookAt((a + b) / 2, b), v(width, .1, d + width * .4), color, alpha, material)
    end
    -- A flat ring of bars, lying in the XZ plane of `at`.
    function draw.ring(at, radius, width, height, color, alpha, n, material)
        n = math.max(10, math.floor((n or 32) * (.5 + .5 * share)))
        local long = 2 * math.pi * radius / n * 1.06
        for i = 1, n do
            put("Block", at * angles(0, i * 2 * math.pi / n, 0) * cf(0, 0, -radius), v(long, height, width), color, alpha, material)
        end
    end
    -- Lightning. life runs from 0 to 1: it is thick at first and burns out. The shape changes with the seed.
    function draw.bolt(seed, a, b, width, color, life, twigs)
        if life < 0 or life >= 1 then return end
        local way = b - a
        local long = way.Magnitude
        local n = math.clamp(math.floor(long / 5), 4, 13)
        local frame = CFrame.lookAt(a, b, math.abs(way.Unit.Y) > .98 and Vector3.xAxis or Vector3.yAxis)
        local thick = width * (1 - life) ^ .7
        local last = a
        for i = 1, n do
            local u = i / n
            local sway = i == n and 0 or long * .055
            local point = frame:PointToWorldSpace(v(spread(seed + i, -sway, sway), spread(seed + i * 3.3, -sway, sway), -long * u))
            draw.line(last, point, thick, color, life * .5)
            draw.line(last, point, thick * .42, Color3.new(1, 1, 1), life * .3)
            if twigs and i % 3 == 1 and i < n then
                local out = point + frame:VectorToWorldSpace(v(spread(seed + i * 7, -1, 1), spread(seed + i * 9, -1, 1), -1.1)).Unit * long * .15
                draw.line(point, out, thick * .45, color, life * .6)
            end
            last = point
        end
    end
    -- Things thrown from one point. age: seconds since the throw. Falls with gravity and shrinks away.
    -- look: {kind, size, colour, material}. speed: {slowest, fastest}. up: how steep, 0 to 1.
    function draw.burst(seed, at, age, life, n, look, speed, up, gravity, floor)
        if age < 0 or age > life * 1.4 then return end
        n = math.ceil(n * (.35 + .65 * share))
        for i = 1, n do
            local s = seed + i * 1.37
            local mine = life * spread(s, .65, 1.4)
            if age > mine then continue end
            local a = rand(s + 1) * math.pi * 2
            local lift = up * spread(s + 2, .35, 1.25)
            local way = v(math.cos(a), lift * 1.6, math.sin(a)).Unit * spread(s + 3, speed[1], speed[2])
            local point = at + way * age - v(0, (gravity or 40) * age * age / 2, 0)
            if floor and point.Y < floor then point = v(point.X, floor, point.Z) end
            local k = 1 - (age / mine) ^ 2
            put(look[1], cf(point) * angles(age * spread(s + 4, -9, 9), a, age * spread(s + 5, -7, 7)), look[2] * (k * spread(s + 6, .6, 1.3)), look[3], 0, look[4])
        end
    end
    -- Dust or steam that rolls outwards over the ground: banks of low clouds that swell, thin out and settle.
    -- The same shapes as the clouds over the island. Single lumps look like boulders.
    function draw.dust(seed, at, age, life, n, radius, size, color)
        if age < 0 or age > life then return end
        n = math.ceil(n * (.4 + .6 * share))
        local u = age / life
        local eye = draw.eye
        for i = 1, n do
            local a = i / n * math.pi * 2 + rand(seed + i) * .6
            local r = radius * Ease.out(u) * spread(seed + i * 2, .75, 1.1)
            local s = size * spread(seed + i * 3, .7, 1.3) * (.3 + .7 * Ease.out(u * 2.4)) * (1 - u * u * u)
            local bank = at + v(math.cos(a) * r, u * .8, math.sin(a) * r)
            -- It rolls past the lens, not over what the picture is about.
            s *= draw.free(bank + v(0, s, 0), s * 2)
            if s > .04 and not (eye and (bank - eye).Magnitude < draw.near + s * 4) then
                local tone = (color or Color3.fromRGB(214, 206, 190)):Lerp(Color3.new(1, 1, 1), .3 * rand(seed + i * 5))
                put(BANKS[i % 3 + 1], cf(bank) * angles(0, -a - math.pi / 2, 0), v(.14, .24, .2) * s, tone, .12 + .5 * u * u, FLAT)
            end
        end
    end
    -- Cracks in the ground around `at`. k: how far they have run. With an edge they glow inside it.
    -- way: angle of the arms, all around when left out.
    function draw.cracks(seed, at, reach, arms, k, width, color, edge, alpha)
        if k <= 0 or (alpha or 0) >= 1 then return end
        for arm = 1, arms do
            local a = arm / arms * math.pi * 2 + rand(seed + arm) * .5
            local long = reach * spread(seed + arm * 3, .7, 1.15)
            local n = 6
            local last = v(math.sin(a) * reach * .06, 0, math.cos(a) * reach * .06)
            for i = 1, n do
                local u = math.clamp(k * n - i + 1, 0, 1)
                if u <= 0 then break end
                local r = long * i / n
                local b = a + spread(seed + arm * 7 + i, -.16, .16) * (1 + i * .15)
                local point = v(math.sin(b) * r, 0, math.cos(b) * r)
                local stop = last:Lerp(point, u)
                local thick = width * (1.15 - i / n) + .12
                if edge then
                    draw.strip(at * last, at * stop, thick * 2.1, edge, alpha, FLAT)
                    draw.strip(at * (last + v(0, .05, 0)), at * (stop + v(0, .05, 0)), thick, color, alpha)
                else draw.strip(at * last, at * stop, thick, color, alpha, FLAT) end
                last = point
            end
        end
    end
    -- A soft light that belongs to no lamp.
    function draw.light(at, color, range, brightness)
        brightness *= 1 - draw.veil
        if brightness <= .02 or lit >= (share < .5 and 2 or 4) then return end
        lit += 1
        local item = lights[lit]
        if not item then
            local holder = create("Block")
            holder.Name = "Light"
            holder.Transparency = 1
            holder.Size = Vector3.one
            local lamp = Instance.new("PointLight")
            lamp.Shadows = false
            lamp.Parent = holder
            item = {holder = holder, lamp = lamp}
            lights[lit] = item
        end
        item.holder.CFrame = cf(at)
        item.lamp.Color, item.lamp.Range, item.lamp.Brightness = color, range, brightness
        item.lamp.Enabled = true
    end

    function draw.start()
        used, lit, count = 0, 0, 0
        for _, pool in pools do pool.n = 0 end
    end
    function draw.stop()
        for _, pool in pools do
            for i = pool.n + 1, #pool do
                local item = pool[i]
                if item.at == HIDDEN then break end
                item.at = HIDDEN
                count += 1
                moved[count], frames[count] = item.part, HIDDEN
            end
        end
        for i = lit + 1, #lights do lights[i].lamp.Enabled = false end
        for i = #moved, count + 1, -1 do moved[i], frames[i] = nil, nil end
        if count > 0 then workspace:BulkMoveTo(moved, frames, Enum.BulkMoveMode.FireCFrameChanged) end
        return used
    end
    draw.Neon, draw.Flat, draw.Glass = NEON, FLAT, GLASS
    return draw
end
