-- Small construction vocabulary shared by all facility modules. Positions are plot-local.
-- Style: Cinematic Stylized Low-Poly (design/ART_DIRECTION.md). Colours come from ArtTokens.
local Kit = require(script.Parent.Kit)
local shared = game.ReplicatedStorage.FeedYourKaijuShared
local Art = require(shared.ArtTokens)
-- Top of a palm's trunk per kind, in mesh studs: the crown is a separate mesh that sways around it.
local Crown = require(shared.Archipelago).Crown
local v, cf = Vector3.new, CFrame.new
local Build = {}

-- Token name -> hex. Green = biology, amber = loot and engineering, purple = research, cyan = energy.
Build.Colors = {}
for name, color in Art.Color do Build.Colors[name] = color:ToHex():upper() end
local C = Build.Colors
C.Stone, C.StoneDeep = "A3A69E", "888280"
-- Neon adds its own light. These deeper versions keep their hue instead of glowing to white.
local glow = {
    [C.Lab] = "6A2BF0", [C.Build] = "F08A00", [C.Feed] = "F05A00", [C.Charge] = "00BFDC", [C.Bio] = "4FA814", [C.Ice] = "4FD6EE",
    [C.Bloom] = "B02CC0", [C.Danger] = "E8243A",
}

-- Anything that rises above a player's waist and is wide enough to cover them. Being found by
-- queries lets the Invisicam camera mode (Feeding.server) fade it while it stands between the
-- camera and the avatar. Game code only looks at parts that collide, so this blocks nobody.
local function hides(part)
    local c, s = part.CFrame, part.Size
    local function extent(axis)
        return math.abs(c.RightVector[axis]) * s.X + math.abs(c.UpVector[axis]) * s.Y + math.abs(c.LookVector[axis]) * s.Z
    end
    local rise = extent("Y")
    return part.Transparency < 1 and rise >= 1.5 and c.Y + rise / 2 >= 3.4 and math.max(extent("X"), extent("Z")) >= .8
end

function Build.new(name, tier)
    local model = Instance.new("Model")
    model.Name = name
    model:SetAttribute("Tier", tier)
    local b = {model = model, tier = tier}

    local function finish(part, opt)
        opt = opt or {}
        if opt.color then part.Color = Color3.fromHex(opt.color) end
        part.CanCollide = opt.solid == true
        part.CanTouch = false
        part.CastShadow = opt.shadow ~= false and not opt.neon and part.Size.X * part.Size.Y * part.Size.Z > 14
        if opt.neon then
            part.Material = Enum.Material.Neon
            part.Color = Color3.fromHex(glow[part.Color:ToHex():upper()] or part.Color:ToHex())
        end
        if opt.material then part.Material = opt.material end
        if opt.alpha then part.Transparency = opt.alpha end
        part.CanQuery = opt.solid == true or hides(part)
        if opt.floor then part:SetAttribute("Floor", true) end
        if opt.spin then
            part:SetAttribute("Spin", opt.spin)
            -- work: only turns while the processor really produces.
            if opt.work then part:SetAttribute("Work", true) end
            part:AddTag("FacilitySpin")
        end
        if opt.name then part.Name = opt.name end
        part.Parent = opt.parent or model
        return part
    end

    -- Low-poly mesh standing at (x, y, z). turn in degrees, scale a number or a Vector3.
    function b.set(name, x, y, z, turn, scale, opt)
        local at = cf(x, y, z) * CFrame.Angles(0, math.rad(turn or 0), 0)
        scale = scale or 1
        local hinge = Crown[name]
        if hinge then
            local top = at * cf(v(table.unpack(hinge)) * scale)
            b.moves(finish(Kit.place(name .. "Crown", top, scale), opt), "FacilityPalm", top.Position)
            name ..= "Trunk"
        end
        return finish(Kit.place(name, at, scale), opt)
    end
    -- Hands a part to the client's island animation. hinge = the point it turns around.
    function b.moves(part, tag, hinge)
        part:SetAttribute("Hinge", part.CFrame:PointToObjectSpace(hinge))
        part:AddTag(tag)
        return part
    end
    -- Slack line between two parts, in plot coordinates. It follows either end.
    function b.rope(fromPart, from, toPart, to, sag)
        local rope = Instance.new("Beam")
        for i, hook in {{fromPart, from}, {toPart, to}} do
            local a = Instance.new("Attachment")
            a.Name = "Mooring"
            a.CFrame = hook[1].CFrame:ToObjectSpace(CFrame.fromMatrix(hook[2], Vector3.yAxis * (i == 1 and -1 or 1), Vector3.xAxis))
            a.Parent = hook[1]
            rope["Attachment" .. i - 1] = a
        end
        rope.CurveSize0, rope.CurveSize1 = sag, sag
        rope.Width0, rope.Width1 = .2, .2
        rope.Segments = 12
        rope.FaceCamera = true
        rope.LightInfluence = 1
        rope.Transparency = NumberSequence.new(0)
        rope.Color = ColorSequence.new(Color3.fromHex(C.Sand))
        rope.Name = "MooringLine"
        rope.Parent = fromPart
    end
    -- A list from Scenery.json: {mesh, x, y, z, turn, scale or {x, y, z}}.
    -- Returns the last part of every mesh by name.
    local water = {Shallows = .14, ReefWater = .14}
    local flat = {Tuft = true, ReefFloor = true, Dune = true}
    function b.scenery(list)
        local parts = {}
        for _, e in list do
            local scale = if type(e[6]) == "table" then v(table.unpack(e[6])) else e[6]
            local boulder = e[1] == "RockA" or e[1] == "RockB" or e[1] == "RockC"
            local part = b.set(e[1], e[2], e[3], e[4], e[5], scale, {solid = boulder, shadow = not flat[e[1]] and not water[e[1]], alpha = e[1] == "ReefWater" and .27 or nil})
            parts[e[1]] = part
            -- Deep water takes the warmth out of the sand, so the reef melts into the lagoon around it.
            if e[1] == "ReefFloor" then part.Color = Color3.fromRGB(200, 235, 235) end
            if water[e[1]] then
                part:SetAttribute("Tide", water[e[1]])
                part:AddTag("FacilityTide")
            end
            if e[1] == "Boat" then
                part:SetAttribute("Bob", .22)
                part:AddTag("FacilityBob")
            end
        end
        return parts
    end
    function b.plant(name, x, z, scale, y)
        return b.set(name, x, y or -.05, z, (x * 53 + z * 31) % 360, scale, {solid = name:sub(1, 4) == "Rock"})
    end

    function b.part(name, size, at, color, opt)
        local part = Instance.new("Part")
        part.Name = name
        part.Anchored = true
        part.Size = size
        part.CFrame = if typeof(at) == "Vector3" then cf(at) else at
        part.Color = Color3.fromHex(color)
        part.Material = Enum.Material.SmoothPlastic
        return finish(part, opt)
    end
    -- Upright cylinder.
    function b.disc(name, at, radius, height, color, opt)
        local part = b.part(name, v(height, radius * 2, radius * 2), cf(at) * CFrame.Angles(0, 0, math.pi / 2), color, opt)
        part.Shape = Enum.PartType.Cylinder
        return part
    end
    function b.mesh(name, size, at, color, opt)
        return finish(Kit.new(name, size, if typeof(at) == "Vector3" then cf(at) else at, color), opt)
    end
    -- Loose mesh standing on the floor: at.Y is the height of its underside.
    function b.stand(name, size, at, color, opt)
        local h = if typeof(size) == "Vector3" then size.Y else Kit.size(name).Y * size
        local turn = opt and opt.turn or 0
        return b.mesh(name, size, cf(at + v(0, h / 2, 0)) * CFrame.Angles(0, turn, 0), color, opt)
    end
    function b.block(x1, y1, z1, x2, y2, z2, color, opt)
        return b.part(opt and opt.name or "Block", v(x2 - x1, y2 - y1, z2 - z1), v((x1 + x2) / 2, (y1 + y2) / 2, (z1 + z2) / 2), color, opt)
    end

    -- Simple shapes that carry the gameplay; the art on top never collides on its own.
    function b.collider(x1, z1, x2, z2, height, thick)
        local a, z = v(x1, 0, z1), v(x2, 0, z2)
        local length = (z - a).Magnitude
        if length < .1 then return end
        return b.part("Collider", v(thick or 2, height, length), CFrame.lookAt((a + z) / 2 + v(0, height / 2, 0), z + v(0, height / 2, 0)),
            C.Hull, {solid = true, alpha = 1, shadow = false})
    end
    function b.hull(x1, y1, z1, x2, y2, z2)
        return b.block(x1, y1, z1, x2, y2, z2, C.Hull, {name = "Collider", solid = true, alpha = 1, shadow = false})
    end
    function b.floor(x1, z1, x2, z2, top)
        return b.block(x1, -1, z1, x2, top or 0, z2, C.Leaf, {name = "Deck", solid = true, floor = true, alpha = 1, shadow = false})
    end

    -- Repeats a mesh of the given length between two points.
    local function along(name, unit, x1, z1, x2, z2, height, opt)
        local a, z = v(x1, 0, z1), v(x2, 0, z2)
        local length = (z - a).Magnitude
        local frame = CFrame.fromMatrix(a, (z - a).Unit, Vector3.yAxis)
        local count = math.max(1, math.round(length / unit))
        local each = length / count
        for i = 1, count do
            finish(Kit.place(name, frame * cf((i - .5) * each, opt and opt.y or 0, 0), v(each / unit, height, 1)), opt)
        end
        return frame, count, each
    end
    -- Station wall: long ceramic panels in a dark frame. panels = colour of the narrow light line.
    function b.wall(x1, z1, x2, z2, opt)
        opt = opt or {}
        local length = (v(x2, 0, z2) - v(x1, 0, z1)).Magnitude
        if length < 1 then return end
        local short = length < 9
        local frame, count, each = along(short and "Wall6" or "Wall12", short and 6 or 12, x1, z1, x2, z2, 1)
        for i = 1, count do
            if opt.panels then b.part("Panel", v(each * (short and .34 or .3), .26, 2.24), frame * cf((i - .5) * each, 1.85, 0), opt.panels, {neon = true}) end
            if i > 1 and opt.posts ~= false then finish(Kit.place("Pillar", frame * cf((i - 1) * each, 0, 0), v(.74, .96, .74))) end
        end
        b.collider(x1, z1, x2, z2, opt.height or 4.6, 2)
    end
    -- Yellow pipe railing.
    function b.rail(x1, z1, x2, z2, opt)
        opt = opt or {}
        if (v(x2, 0, z2) - v(x1, 0, z1)).Magnitude < 1 then return end
        along("Rail12", 12, x1, z1, x2, z2, opt.scale or 1)
        b.collider(x1, z1, x2, z2, opt.height or 3, opt.thick or 1.4)
    end
    -- Natural edge: uneven groups of rock and leaves, pushed away from the plot centre.
    local sets = {
        low = {"RockB", "Fern", "Tuft", "Agave", "RockC", "Tuft", "Fern"},
        -- Nothing higher than the knee: for places a camera or a sign looks across.
        soft = {"Fern", "Tuft", "Agave", "Tuft", "Fern"},
        tall = {"RockA", "BigLeaf", "Bush", "RockC", "Agave", "BigLeaf", "Bush", "RockB"},
    }
    function b.hedge(x1, z1, x2, z2, opt)
        opt = opt or {}
        local a, z = v(x1, 0, z1), v(x2, 0, z2)
        local length = (z - a).Magnitude
        if length < 1 then return end
        local set = sets[opt.kind or "low"]
        local rng = Random.new(math.floor(x1 * 7 + z1 * 13 + x2 * 3))
        local normal = (z - a).Unit:Cross(Vector3.yAxis)
        if normal:Dot((a + z) / 2) < 0 then normal = -normal end
        local count = math.max(1, math.round(length / (opt.step or 6)))
        local first = rng:NextInteger(0, #set - 1)
        for i = 1, count do
            local name = set[(first + i * (i % 2 == 0 and 1 or 3)) % #set + 1]
            local at = a:Lerp(z, (i - .5) / count) + normal * ((opt.out or 2.2) + rng:NextNumber(-.6, 1.2)) + (z - a).Unit * rng:NextNumber(-1.2, 1.2)
            b.set(name, at.X, -.15, at.Z, rng:NextInteger(0, 359), rng:NextNumber(.75, 1.15) * (opt.scale or 1))
        end
        b.collider(x1, z1, x2, z2, opt.height or 3, 1.4)
    end
    function b.corner(x, z, scale)
        scale = scale or 1
        return b.set("Pillar", x, 0, z, 0, v(.92, .92, .92) * scale, {solid = true})
    end
    -- Irregular paving, 12 x 8 per tile. Grass shows through the joints.
    function b.pave(x1, z1, x2, z2, y)
        local nx, nz = math.max(1, math.round((x2 - x1) / 12)), math.max(1, math.round((z2 - z1) / 8))
        local ex, ez = (x2 - x1) / nx, (z2 - z1) / nz
        for i = 0, nx - 1 do
            for j = 0, nz - 1 do
                b.set("Paving", x1 + (i + .5) * ex, y or .03, z1 + (j + .5) * ez, (i + j) % 2 * 180, v(ex / 12, 1, ez / 8), {shadow = false, floor = true})
            end
        end
    end
    -- Work area. gaps.N/S are x ranges and gaps.W/E z ranges that stay open. look = side -> "wall", "rail", "hedge" or false.
    function b.room(x1, z1, x2, z2, gaps, look, opt)
        gaps, opt = gaps or {}, opt or {}
        b.pave(x1, z1, x2, z2)
        local function run(side, fixed, from, to, horizontal)
            local kind, gap = look[side], gaps[side]
            if not kind then return end
            local function piece(p, q)
                if q - p < 1 then return end
                if horizontal then b[kind](p, fixed, q, fixed, opt) else b[kind](fixed, p, fixed, q, opt) end
            end
            if gap then
                piece(from + 1.6, gap[1] - 1.3)
                piece(gap[2] + 1.3, to - 1.6)
                for _, p in gap do b.corner(if horizontal then p else fixed, if horizontal then fixed else p, .68) end
            else
                piece(from + 1.6, to - 1.6)
            end
        end
        run("N", z1, x1, x2, true)
        run("S", z2, x1, x2, true)
        run("W", x1, z1, z2, false)
        run("E", x2, z1, z2, false)
        for _, x in {x1, x2} do
            for _, z in {z1, z2} do b.corner(x, z) end
        end
    end

    -- Dark plate with a coloured rim. The text reads from the side that at's +Z points to.
    function b.sign(text, at, width, color, opt)
        opt = opt or {}
        local height = opt.height or width * .24
        local rim = b.mesh("SignRim", v(width + .5, height + .5, .35), at, color or C.Build, {shadow = false})
        local plate = b.mesh("Sign", v(width, height, .6), at, C.Ink, {name = opt.both and "Plate" or opt.name or "Sign", shadow = false})
        -- Studio draws text on the +Z side of this mesh only, so a sign for both sides gets a clear plain plate.
        if opt.both then plate = b.part(opt.name or "Sign", v(width, height, .64), at, C.Ink, {alpha = 1, shadow = false}) end
        plate:AddTag("FacilitySign")
        for _, face in opt.both and {Enum.NormalId.Back, Enum.NormalId.Front} or {Enum.NormalId.Back} do
            local gui = Instance.new("SurfaceGui")
            gui.Face = face
            gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
            gui.PixelsPerStud = 32
            gui.LightInfluence = 0
            gui.MaxDistance = 170
            gui.Parent = plate
            local label = Instance.new("TextLabel")
            label.Name = "Display"
            label.Size = UDim2.fromScale(.9, .8)
            label.Position = UDim2.fromScale(.05, .1)
            label.BackgroundTransparency = 1
            label.TextScaled = true
            label.Font = Enum.Font.GothamBlack
            label.TextColor3 = Color3.fromHex(opt.ink or C.Paper)
            label.Text = text
            label.Parent = gui
        end
        return plate, rim
    end
    -- Sign on two dark poles, standing on the ground and readable from both sides.
    function b.board(text, x, z, turn, width, color, opt)
        opt = opt or {}
        opt.both = opt.both ~= false
        local at = cf(x, 0, z) * CFrame.Angles(0, math.rad(turn), 0)
        local y = opt.y or 5.4
        for _, side in {-1, 1} do
            b.part("Pole", v(.5, y, .5), at * cf(side * width * .36, y / 2, 0), C.Hull, {shadow = false})
            b.part("Foot", v(1.3, .5, 1.3), at * cf(side * width * .36, .25, 0), C.Basalt, {shadow = false})
        end
        return b.sign(text, at * cf(0, y, 0), width, color, opt)
    end
    function b.hazard(at, length, width)
        b.part("Hazard", v(length, .12, width or 1.6), at, C.Hull, {shadow = false})
        local count = math.max(1, math.floor(length / 2.4))
        for i = 1, count do
            b.part("Hazard", v(1, .14, (width or 1.6) * .8), at * cf((i - .5) * length / count - length / 2, .01, 0) * CFrame.Angles(0, .5, 0), C.Build, {shadow = false})
        end
    end
    -- Interaction pad. The coloured disc keeps the pad name for tools and tests.
    function b.pad(name, at, color, radius)
        radius = radius or 3.1
        at = v(at.X, 0, at.Z)
        b.disc("PadRim", at + v(0, .2, 0), radius + .4, .3, C.Hull, {shadow = false})
        b.disc(name, at + v(0, .25, 0), radius, .3, color, {shadow = false})
        b.disc("PadInset", at + v(0, .29, 0), radius - .42, .3, C.Shadow, {shadow = false})
        b.disc("PadCore", at + v(0, .33, 0), radius * .26, .3, color, {neon = true, shadow = false})
    end
    -- Glass vessel. inside = a mesh that grows in the liquid.
    function b.vat(x, y, z, scale, color, opt)
        opt = opt or {}
        b.set("Vat", x, y, z, opt.turn, scale * .9)
        if opt.inside then b.set(opt.inside, x, y + 1.5 * scale, z, 40, .55 * scale * (opt.grow or 1), {shadow = false}) end
        b.stand("TankGlass", v(3.7, 5.2, 3.7) * scale, v(x, y + 1.3 * scale, z), color, {name = "Liquid", alpha = opt.inside and .55 or .3, shadow = false})
        b.disc("Glow", v(x, y + 1.45 * scale, z), 1.9 * scale, .16, color, {neon = true, shadow = false})
        b.part("Collider", v(4.4, 8, 4.4) * scale, v(x, y + 4 * scale, z), C.Hull, {solid = true, alpha = 1, shadow = false})
    end
    function b.lamp(x, z, color)
        b.set("Bollard", x, 0, z)
        b.part("Light", v(.8, .34, .8), v(x, 2.74, z), color or C.Charge, {neon = true, shadow = false})
    end
    function b.crystals(x, z, scale, color, y)
        b.stand("Coral01", 13 * scale, v(x, (y or 0) - .1, z), color or C.Lab, {turn = x + z, name = "Crystal", neon = true})
        b.set("RockB", x, (y or 0) - .3, z, x * 40 % 360, .62 * scale)
    end
    function b.light(part, color, range, brightness)
        local light = Instance.new("PointLight")
        light.Color = Color3.fromHex(color)
        light.Range = range
        light.Brightness = brightness or 1
        light.Shadows = false
        light.Parent = part
    end
    function b.steam(at, color, rate, size)
        local anchor = b.part("Steam", v(1, .2, 1), at, C.Paper, {alpha = 1, shadow = false})
        local p = Instance.new("ParticleEmitter")
        size = size or 1
        p.Color = ColorSequence.new(Color3.fromHex(color or C.Paper))
        p.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, .8 * size), NumberSequenceKeypoint.new(1, 2.6 * size)})
        p.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, .55), NumberSequenceKeypoint.new(1, 1)})
        p.Lifetime = NumberRange.new(1, 1.8)
        p.Rate = rate or 4
        p.Speed = NumberRange.new(2, 3.5)
        p.SpreadAngle = Vector2.new(12, 12)
        p.Parent = anchor
        return p
    end
    -- Water that keeps moving: pale streaks run down a fall on the client.
    function b.fall(at, width, height, count)
        for i = 1, count do
            local streak = b.part("Streak", v(.22 + i % 3 * .1, height * .26, .2), at * cf((i - .5) / count * width - width / 2, -(i * .37 % 1) * height, .5), C.Foam, {alpha = .35, shadow = false})
            streak:SetAttribute("Top", at.Y)
            streak:SetAttribute("Drop", height)
            streak:SetAttribute("Phase", i * .37 % 1)
            streak:AddTag("FacilityFall")
        end
    end
    return b
end

return Build
