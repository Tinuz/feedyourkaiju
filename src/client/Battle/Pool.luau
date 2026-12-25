-- Everything that flies, burns or smokes in a battle, out of a fixed number of parts that are used again and again. So a
-- big fight never costs more than a set amount, and leaving the raid clears it all with one folder.
-- Smoke and fire are faceted puffs, as the rest of the world, and not blurred pictures.
local v, cf, rot = Vector3.new, CFrame.new, CFrame.Angles
local AWAY = cf(0, -4000, 0)
local LIMIT = {Puff = 72, Glow = 26, Streak = 60, Chip = 64, Ring = 9, Scorch = 9}
local LIGHTS = 4
local Pool = {}

local function blank(kind)
    local art = game.ReplicatedStorage:FindFirstChild("FacilityArt")
    local source = art and art:FindFirstChild(kind == "Puff" and "Puff" or kind == "Ring" and "Ripple" or "")
    local part
    if source then
        part = source:Clone()
        part.TextureID = ""
    elseif kind == "Chip" then part = Instance.new("WedgePart")
    else
        part = Instance.new("Part")
        if kind == "Puff" or kind == "Glow" then part.Shape = Enum.PartType.Ball
        elseif kind == "Ring" or kind == "Scorch" then part.Shape = Enum.PartType.Cylinder end
    end
    part.Name = kind
    part.Anchored = true
    part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
    part.Material = if kind == "Puff" or kind == "Scorch" then Enum.Material.Plaster elseif kind == "Chip" then Enum.Material.SmoothPlastic else Enum.Material.Neon
    part.CFrame = AWAY
    -- A cylinder lies on its side.
    return part, not source and (kind == "Ring" or kind == "Scorch")
end

-- density: 1, or less on a phone. floor(at): how high the ground lies under a place in the world.
function Pool.new(folder, density, floor)
    local rng = Random.new()
    local sets, lights = {}, {}
    local self = {folder = folder, live = 0, peak = 0}
    for kind, limit in LIMIT do sets[kind] = {limit = math.max(3, math.ceil(limit * density)), all = {}, free = {}} end
    for i = 1, LIGHTS do
        local part = blank("Glow")
        part.Name, part.Transparency, part.Size, part.Parent = "Light", 1, Vector3.one, folder
        local light = Instance.new("PointLight")
        light.Enabled, light.Shadows, light.Parent = false, false, part
        lights[i] = {part = part, light = light, left = 0}
    end
    -- How many of n to make on this device: never none.
    function self.count(n) return math.max(1, math.floor(n * density + .5)) end

    -- spec: at, size (number or Vector3), grow (size at the end, 1 = same), life, speed (Vector3), drag, fall, color, cool
    -- (colour at the end), hot (part of its life in which it glows), clear (transparency at the start), face (direction).
    function self.add(kind, spec)
        local set = sets[kind]
        local one = table.remove(set.free)
        if not one then
            if #set.all < set.limit then
                one = {set = set, kind = kind}
                one.part, one.flat = blank(kind)
                one.part.Parent = folder
                table.insert(set.all, one)
            else
                -- All are in use: the one that is nearest to its end gives way.
                for _, other in set.all do
                    if not one or other.age / other.life > one.age / one.life then one = other end
                end
            end
        end
        local size = spec.size
        one.size = if typeof(size) == "Vector3" then size else Vector3.one * size
        one.at, one.age, one.life, one.live = spec.at, -(spec.wait or 0), spec.life, true
        one.speed, one.drag, one.fall, one.grow = spec.speed or Vector3.zero, spec.drag or 0, spec.fall or 0, spec.grow or 1
        one.color, one.cool, one.hot, one.clear = spec.color, spec.cool or spec.color, spec.hot, spec.clear or 0
        one.follow, one.stay = spec.follow, spec.stay or 0
        one.ground = if one.fall > 0 then floor(spec.at) + .3 else nil
        one.turn = if spec.face then CFrame.lookAt(Vector3.zero, spec.face) elseif kind == "Ring" or kind == "Scorch" then rot(0, rng:NextNumber(0, 6), 0)
            else rot(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0)
        one.spin = if spec.face or kind == "Ring" or kind == "Scorch" then nil else rng:NextUnitVector() * (spec.spin or 1)
        if one.hot ~= nil or one.glowing then
            one.glowing = one.hot ~= nil
            one.part.Material = if one.glowing then Enum.Material.Neon else Enum.Material.Plaster
        end
        one.part.CFrame = AWAY
        return one
    end
    function self.light(at, color, range, seconds)
        local pick = lights[1]
        for _, one in lights do if one.left < pick.left then pick = one end end
        pick.left, pick.long, pick.range = seconds, seconds, math.min(60, range)
        pick.light.Color, pick.light.Range, pick.light.Enabled, pick.part.Position = color, pick.range, true, at
    end

    function self.step(dt)
        local live = 0
        for _, set in sets do
            for _, one in set.all do
                if not one.live then continue end
                one.age += dt
                if one.age < 0 then continue end
                local u = one.age / one.life
                if u >= 1 then
                    one.live, one.follow = false, nil
                    one.part.CFrame = AWAY
                    table.insert(set.free, one)
                    continue
                end
                live += 1
                local part = one.part
                one.speed = one.speed * math.exp(-one.drag * dt) - v(0, one.fall * dt, 0)
                one.at += one.speed * dt
                if one.ground and one.at.Y < one.ground then
                    one.at = v(one.at.X, one.ground, one.at.Z)
                    one.speed *= v(.55, -.3, .55)
                    if one.spin then one.spin *= .5 end
                end
                if one.spin then one.turn *= rot(one.spin.X * dt, one.spin.Y * dt, one.spin.Z * dt) end
                -- Out fast and then slowly on: a blast and not a balloon.
                local open = 1 - (1 - u) ^ 3
                local size = one.size * (1 + (one.grow - 1) * open)
                if one.kind == "Ring" or one.kind == "Scorch" then
                    part.Size = if one.flat then v(one.size.Y, size.X, size.Z) else v(size.X, one.size.Y, size.Z)
                elseif one.kind == "Streak" then part.Size = v(size.X * (1 - u * .8), size.Y * (1 - u * .8), one.size.Z * (1 + (one.grow - 1) * open))
                elseif one.kind == "Chip" then part.Size = size
                else part.Size = part.Name == "Puff" and size * v(1.08, .86, 1) or size end
                local at = one.at
                local turn = one.turn
                if one.follow then
                    local home = one.follow.CFrame
                    at, turn = home * one.at, home.Rotation * one.turn
                end
                part.CFrame = (if one.flat then turn * rot(0, 0, math.pi / 2) else turn) + at
                if one.glowing and u > one.hot then
                    one.glowing = false
                    part.Material = Enum.Material.Plaster
                end
                part.Color = one.color:Lerp(one.cool, if one.hot then math.clamp(u / one.hot, 0, 1) else u)
                part.Transparency = one.clear + (1 - one.clear) * math.clamp((u - one.stay) / (1 - one.stay), 0, 1) ^ 1.6
            end
        end
        for _, one in lights do
            if one.left <= 0 then continue end
            one.left -= dt
            one.light.Enabled = one.left > 0
            one.light.Brightness = 1.6 * math.max(0, one.left / one.long) ^ 2
        end
        self.live = live
        self.peak = math.max(self.peak, live)
    end
    return self
end
return Pool
